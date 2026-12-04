// M4 (T3-06): keyword and vector search over the two knowledge stores, the
// shipped file (read-only) and the farmer's documents in the app database.
// Chunks excluded from answers are filtered in every query that gives a passage.
// No network.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import '../../domain/retrieval/params.dart';
import '../../domain/retrieval/query.dart';
import '../../domain/retrieval/ranking.dart';
import '../database.dart';

/// A question's vector and the model that made it.
typedef QueryVector = ({String model, List<double> values});

/// What the shipped base says of itself; [model] is null without vectors.
typedef KbMeta = ({String version, String? model, int? dimensions});

KbMeta _meta(sql.Database db) {
  final row = db.select('SELECT * FROM kb_meta').single;
  return (
    version: row['kb_version'] as String,
    model: (row['embedded_count'] as int) > 0
        ? row['embedding_model'] as String?
        : null,
    dimensions: row['dimensions'] as int?,
  );
}

T _open<T>(File file, T Function(sql.Database db) read) {
  final db = sql.sqlite3.open(file.path, mode: sql.OpenMode.readOnly);
  try {
    return read(db);
  } finally {
    db.close();
  }
}

/// Throws if [file] is not a knowledge base.
KbMeta readKbMeta(File file) => _open(file, _meta);

const _columns =
    'c.id, c.source_id, c.heading, c.text, c.hash, s.title, s.publisher, s.year';

Passage _passage(
  Map<String, Object?> row,
  KbStoreKind store,
  String? kbVersion,
) => Passage(
  chunkTitle: row['chunk_title'] as String?,
  store: store,
  chunkId: row['id'] as String,
  sourceId: row['source_id'] as String,
  title: row['title'] as String,
  publisher: row['publisher'] as String?,
  year: row['year'] as String?,
  heading: row['heading'] as String,
  text: row['text'] as String,
  hash: row['hash'] as String,
  kbVersion: kbVersion,
);

const _starterJoin =
    'JOIN kb_source s ON s.id = c.source_id '
    'WHERE c.excluded_from_answers = 0';

// ponytail: read on the calling isolate and every vector scanned; move both off
// it if a large base ever stutters.
/// What the shipped base in [file] holds for [terms], which must not be empty.
/// [vector] is compared only if the base was embedded with its model, at its
/// length.
StoreHits searchStarter(
  File file, {
  required List<QueryTerm> terms,
  required QueryVector? vector,
  required RetrievalParams params,
}) => _open(file, (db) {
  final meta = _meta(db);
  Passage passage(sql.Row row) =>
      _passage(row, KbStoreKind.starter, meta.version);
  final matched = <int, int>{};
  for (final term in terms) {
    for (final row in db.select(
      'SELECT rowid AS rid FROM kb_fts WHERE kb_fts MATCH ?',
      [matchExpression(term)],
    )) {
      matched.update(row['rid'] as int, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final keyword = db.select(
    'SELECT c.rid, $_columns FROM kb_fts '
    'JOIN kb_chunk c ON c.rid = kb_fts.rowid $_starterJoin '
    'AND kb_fts MATCH ? ORDER BY bm25(kb_fts), c.rid LIMIT ?',
    [matchExpression(terms.expand((t) => t)), params.keywordLimit],
  );
  final comparable =
      vector != null &&
      vector.model == meta.model &&
      vector.values.length == meta.dimensions;
  final cosine = !comparable
      ? const <(sql.Row, double)>[]
      : nearest(
          [
            for (final row in db.select(
              'SELECT $_columns, c.embedding FROM kb_chunk c $_starterJoin '
              'AND c.embedding IS NOT NULL ORDER BY c.rid',
            ))
              (row, row['embedding'] as Uint8List),
          ],
          vector.values,
          limit: params.cosineLimit,
        );
  return (
    store: KbStoreKind.starter,
    keyword: [
      for (final row in keyword)
        (passage: passage(row), matchedTerms: matched[row['rid']] ?? 0),
    ],
    cosine: [
      for (final (row, similarity) in cosine)
        (passage: passage(row), similarity: similarity),
    ],
  );
});

// The chunk's own title is scanned too, though the source's is the one shown.
const _userColumns = '$_columns, c.title AS chunk_title';

// ?1 is the farm. Only live chunks of its live, enabled documents.
const _userJoin =
    'JOIN kb_user_source s ON s.id = c.source_id AND s.farm_id = c.farm_id '
    'WHERE c.farm_id = ?1 AND c.excluded_from_answers = 0 '
    'AND c.deleted_at IS NULL AND s.deleted_at IS NULL AND s.enabled = 1';

/// Whether a chunk of the farmer's documents can be compared with a vector of
/// [model].
Future<bool> hasUserVectors(
  AppDatabase db, {
  required String farmId,
  required String model,
  required int dimensions,
}) async {
  final rows = await db
      .customSelect(
        'SELECT 1 FROM kb_user_chunk c $_userJoin AND c.embed_model = ?2 '
        'AND length(c.embedding) = ?3 LIMIT 1',
        variables: [
          Variable(farmId),
          Variable(model),
          Variable(dimensions * 4),
        ],
      )
      .get();
  return rows.isNotEmpty;
}

/// What the farmer's documents hold for [terms], which must not be empty.
/// [vector] is compared with the chunks embedded with its model, at its length.
Future<StoreHits> searchUser(
  AppDatabase db, {
  required String farmId,
  required List<QueryTerm> terms,
  required QueryVector? vector,
  required RetrievalParams params,
}) async {
  Passage passage(QueryRow row) => _passage(row.data, KbStoreKind.user, null);
  final matched = <Object?, int>{};
  for (final term in terms) {
    final rows = await db
        .customSelect(
          'SELECT rowid AS rid FROM kb_user_fts WHERE kb_user_fts MATCH ?',
          variables: [Variable(matchExpression(term))],
        )
        .get();
    for (final row in rows) {
      matched.update(row.data['rid'], (n) => n + 1, ifAbsent: () => 1);
    }
  }
  final keyword = await db
      .customSelect(
        'SELECT c.rid, $_userColumns FROM kb_user_fts '
        'JOIN kb_user_chunk c ON c.rid = kb_user_fts.rowid $_userJoin '
        'AND kb_user_fts MATCH ?2 ORDER BY bm25(kb_user_fts), c.id LIMIT ?3',
        variables: [
          Variable(farmId),
          Variable(matchExpression(terms.expand((t) => t))),
          Variable(params.keywordLimit),
        ],
      )
      .get();
  var cosine = const <(QueryRow, double)>[];
  if (vector != null) {
    final rows = await db
        .customSelect(
          'SELECT $_userColumns, c.embedding FROM kb_user_chunk c $_userJoin '
          'AND c.embed_model = ?2 ORDER BY c.id',
          variables: [Variable(farmId), Variable(vector.model)],
        )
        .get();
    cosine = nearest(
      [for (final row in rows) (row, row.read<Uint8List>('embedding'))],
      vector.values,
      limit: params.cosineLimit,
    );
  }
  return (
    store: KbStoreKind.user,
    keyword: [
      for (final row in keyword)
        (passage: passage(row), matchedTerms: matched[row.data['rid']] ?? 0),
    ],
    cosine: [
      for (final (row, similarity) in cosine)
        (passage: passage(row), similarity: similarity),
    ],
  );
}
