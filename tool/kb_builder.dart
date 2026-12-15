// P4 (T3-05): builds the starter knowledge base, assets/kb/kb.sqlite, from
// tool/kb_builder/sources/*.md with the chunker of lib/domain/kb.
// Run from the repo root: dart run tool/kb_builder.dart
//
// With SOBATBEBEK_DEV_GEMINI_KEY set, the chunks and their titles (and nothing
// else) are sent to the embedding model. Without it, or with --keywords-only,
// the base holds no vectors and search is by keyword only; a base with vectors
// is replaced by one without only if --keywords-only says so. Neither the sources nor the built file go into git: their
// licences are not confirmed. Only sources marked "licence_cleared: yes" in
// their front matter are built in, unless --include-uncleared is given for a
// local build that is never shipped (D-5): it is written to build/kb-uncleared.sqlite, not to assets.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/kb/chunker.dart';
import 'package:sobat_bebek/domain/kb/front_matter.dart';
import 'package:sobat_bebek/domain/kb/params.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sqlite3/sqlite3.dart';

import 'check_blocklist.dart';

const sourcesDir = 'tool/kb_builder/sources';
const kbPath = 'assets/kb/kb.sqlite';

/// Where a build with --include-uncleared goes: never into assets, so that a
/// base with an unconfirmed licence cannot be bundled by accident (D-5).
const unclearedPath = 'build/kb-uncleared.sqlite';
const keyVariable = 'SOBATBEBEK_DEV_GEMINI_KEY';
const keywordsOnlyFlag = '--keywords-only';
const unclearedFlag = '--include-uncleared';

// kb_fts holds only chunks that may be answered from; its rowid is kb_chunk.rid.
const _schema = [
  'PRAGMA user_version = 1',
  '''
CREATE TABLE kb_source (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  publisher TEXT,
  year TEXT,
  language TEXT,
  url TEXT,
  licence TEXT
)''',
  '''
CREATE TABLE kb_chunk (
  rid INTEGER PRIMARY KEY,
  id TEXT NOT NULL UNIQUE,
  source_id TEXT NOT NULL REFERENCES kb_source (id),
  ordinal INTEGER NOT NULL,
  heading TEXT NOT NULL,
  text TEXT NOT NULL,
  words INTEGER NOT NULL,
  topics TEXT NOT NULL,
  hash TEXT NOT NULL UNIQUE,
  excluded_from_answers INTEGER NOT NULL CHECK (excluded_from_answers IN (0, 1)),
  embedding BLOB,
  CHECK (excluded_from_answers = 0 OR embedding IS NULL)
)''',
  '''
CREATE VIRTUAL TABLE kb_fts USING fts5 (
  title, heading, text, synonyms, tokenize = 'unicode61 remove_diacritics 2'
)''',
  '''
CREATE TABLE kb_meta (
  kb_version TEXT NOT NULL,
  built_at TEXT NOT NULL,
  params_version INTEGER NOT NULL,
  blocklist_version INTEGER NOT NULL,
  llm_version INTEGER,
  embedding_model TEXT,
  dimensions INTEGER,
  source_count INTEGER NOT NULL,
  chunk_count INTEGER NOT NULL,
  excluded_count INTEGER NOT NULL,
  embedded_count INTEGER NOT NULL
)''',
];

class _Row {
  _Row(this.source, this.ordinal, this.chunk);

  final KbSource source;
  final int ordinal;
  final KbChunk chunk;
  List<double>? vector;

  String get id => '${source.id}#$ordinal';
}

typedef KbReport = ({
  String version,
  int sources,
  int chunks,
  int duplicates,
  int embedded,
  int calls,

  /// Where the base was written, under the root.
  String path,

  /// Ids of the sources left out, their licence not confirmed.
  List<String> skipped,

  /// Null if the base has no vectors.
  String? model,
  List<({String source, String chunk, String heading})> excluded,
});

class KbBuildException implements Exception {
  const KbBuildException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Builds [kbPath] under [root]. No [key], or [keywordsOnly], means no vectors.
/// The file is replaced only by a finished one: if any chunk cannot be embedded,
/// a stored source field is refused by the scan, or a base with vectors would
/// lose them unasked, this throws [KbBuildException] and what was there stays.
/// [adapter] and [wait] replace the network and the pauses in tests.
Future<KbReport> buildKb(
  String root, {
  String? key,
  bool keywordsOnly = false,
  bool includeUncleared = false,
  HttpClientAdapter? adapter,
  Clock clock = const SystemClock(),
  Future<void> Function(Duration) wait = Future<void>.delayed,
}) async {
  final secret = keywordsOnly || (key?.trim().isEmpty ?? true) ? null : key;
  final path = includeUncleared ? unclearedPath : kbPath;
  final target = File('$root/$path');
  if (secret == null && !keywordsOnly && _hasVectors(target)) {
    throw KbBuildException(
      '$path has embeddings and $keyVariable is not set; set it, or pass '
      '$keywordsOnlyFlag to replace it with a keyword-only base',
    );
  }
  final (_, kbJson) = _newest(root, 'kb');
  final params = KbParams.fromJson(kbJson);
  final blocklist = loadBlocklist(root);
  final blocklistVersion =
      (jsonDecode(File('$root/$blocklistPath').readAsStringSync())
              as Map<String, dynamic>)['version']
          as int;

  final folder = Directory('$root/$sourcesDir');
  final files = !folder.existsSync()
      ? <File>[]
      : (folder
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.md'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path)));
  if (files.isEmpty) {
    throw const KbBuildException('no source documents in $sourcesDir/*.md');
  }

  final sources = <String, KbSource>{};
  final skipped = <String>[];
  final rows = <_Row>[];
  final hashes = <String>{};
  var duplicates = 0;
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final KbSource source;
    final String body;
    try {
      (source, body) = parseSource(file.readAsStringSync());
    } on FormatException catch (error) {
      throw KbBuildException('$name: ${error.message}');
    }
    // What is stored of a source is shown with its answers. Only the field is
    // named: its text is not repeated.
    for (final (field, value) in [
      ('id', source.id),
      ('title', source.title),
      ('publisher', source.publisher),
      ('year', source.year),
      ('language', source.language),
      ('url', source.url),
      ('licence', source.licence),
    ]) {
      if (value != null && blocklist.isBlocked(value)) {
        throw KbBuildException(
          'the safety scan refuses the $field of source '
          '${field == 'id' ? 'file $name' : source.id}',
        );
      }
    }
    // The app ships only documents whose licence is confirmed (D-5).
    if (!source.cleared && !includeUncleared) {
      skipped.add(source.id);
      continue;
    }
    if (sources.containsKey(source.id)) {
      throw KbBuildException('$name: the id ${source.id} is used twice');
    }
    sources[source.id] = source;
    var ordinal = 0;
    for (final chunk in chunkDocument(
      body,
      title: source.title,
      params: params,
      blocklist: blocklist,
    )) {
      if (hashes.add(chunk.hash)) {
        rows.add(_Row(source, ++ordinal, chunk));
      } else {
        duplicates++;
      }
    }
  }

  if (sources.isEmpty) {
    throw KbBuildException(
      'no source is marked "licence_cleared: yes" (${skipped.length} left out); '
      'confirm a licence, or pass $unclearedFlag for a local build that is '
      'never shipped',
    );
  }

  String? model;
  int? dimensions;
  int? llmVersion;
  var calls = 0;
  if (secret != null) {
    final (newest, llmJson) = _newest(root, 'llm');
    llmVersion = newest;
    final llm = LlmParams.fromJson(llmJson);
    calls = await _embed(
      rows.where((r) => !r.chunk.excluded).toList(),
      params: params,
      llm: llm,
      llmVersion: newest,
      key: secret,
      adapter: adapter,
      clock: clock,
      wait: wait,
    );
    model = llm.embeddingModel;
    dimensions = llm.embeddingDimensions;
  }

  final builtAt = clock.nowUtc();
  // The day it was built, and a mark that changes with what is in it.
  final mark = sha256
      .convert(
        utf8.encode(
          [
            params.version,
            blocklistVersion,
            model,
            for (final r in rows) r.chunk.hash,
          ].join('\n'),
        ),
      )
      .toString()
      .substring(0, 8);
  final day = builtAt.toIso8601String().substring(0, 10).replaceAll('-', '.');
  final version = '$day-$mark';
  final embedded = rows.where((r) => r.vector != null).length;
  final excluded = [
    for (final r in rows)
      if (r.chunk.excluded)
        (
          source: r.source.id,
          chunk: r.id,
          // A heading the scan refuses is not repeated.
          heading: blocklist.isBlocked(r.chunk.heading)
              ? '(heading withheld)'
              : r.chunk.heading,
        ),
  ];

  target.parent.createSync(recursive: true);
  final draft = File('${target.path}.tmp');
  if (draft.existsSync()) draft.deleteSync();
  try {
    final db = sqlite3.open(draft.path);
    try {
      _schema.forEach(db.execute);
      db.execute('BEGIN');
      for (final s in sources.values) {
        db.execute('INSERT INTO kb_source VALUES (?, ?, ?, ?, ?, ?, ?)', [
          s.id,
          s.title,
          s.publisher,
          s.year,
          s.language,
          s.url,
          s.licence,
        ]);
      }
      for (final (i, r) in rows.indexed) {
        final c = r.chunk;
        db.execute(
          'INSERT INTO kb_chunk VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            i + 1,
            r.id,
            r.source.id,
            r.ordinal,
            // The shipped file holds no refused text; the phone's own store
            // (T3-07) keeps it, to show the farmer what is left out.
            c.excluded ? '' : c.heading,
            c.excluded ? '' : c.text,
            c.words,
            c.topics.join(' '),
            c.hash,
            c.excluded ? 1 : 0,
            if (r.vector case final v?) _float32(v) else null,
          ],
        );
        if (!c.excluded) {
          db.execute(
            'INSERT INTO kb_fts (rowid, title, heading, text, synonyms) '
            'VALUES (?, ?, ?, ?, ?)',
            [i + 1, c.title, c.heading, c.text, c.synonyms],
          );
        }
      }
      db.execute(
        'INSERT INTO kb_meta VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          version,
          builtAt.toIso8601String(),
          params.version,
          blocklistVersion,
          llmVersion,
          model,
          dimensions,
          sources.length,
          rows.length,
          excluded.length,
          embedded,
        ],
      );
      db.execute('COMMIT');
    } finally {
      db.close();
    }
    draft.renameSync(target.path);
  } catch (_) {
    if (draft.existsSync()) draft.deleteSync();
    rethrow;
  }

  return (
    version: version,
    sources: sources.length,
    chunks: rows.length,
    duplicates: duplicates,
    embedded: embedded,
    calls: calls,
    path: path,
    skipped: skipped,
    model: model,
    excluded: excluded,
  );
}

/// Whether [file] is a base that holds vectors.
bool _hasVectors(File file) {
  if (!file.existsSync()) return false;
  try {
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      return (db
                  .select('SELECT embedded_count FROM kb_meta')
                  .single
                  .values
                  .single
              as int) >
          0;
    } finally {
      db.close();
    }
  } on SqliteException {
    return false;
  }
}

/// Gives every one of [rows] its vector, a document's chunks together, keeping
/// under the free limits by the minute. Returns the calls made.
Future<int> _embed(
  List<_Row> rows, {
  required KbParams params,
  required LlmParams llm,
  required int llmVersion,
  required String key,
  required HttpClientAdapter? adapter,
  required Clock clock,
  required Future<void> Function(Duration) wait,
}) async {
  int tokens(_Row r) =>
      (r.chunk.text.length + r.source.title.length) ~/ params.charsPerToken + 1;

  // One call: chunks of one document that fit in a minute together.
  final batches = <List<_Row>>[];
  var size = 0;
  for (final row in rows) {
    final fits =
        batches.isNotEmpty &&
        batches.last.first.source.id == row.source.id &&
        batches.last.length < min(maxEmbedTexts, params.embedTextsPerMinute) &&
        size + tokens(row) <= params.embedTokensPerMinute;
    if (!fits) {
      batches.add([]);
      size = 0;
    }
    batches.last.add(row);
    size += tokens(row);
  }

  // The app's client and quota guard, counting in a database thrown away after.
  final db = AppDatabase(NativeDatabase.memory(), clock: clock);
  try {
    await db.farmDao.add(const FarmsCompanion(name: Value('kb_builder')));
    final client = GeminiClient(
      guard: QuotaGuard(db, params: llm, paramVersion: llmVersion),
      readKey: () async => key,
      adapter: adapter,
    );
    var texts = 0;
    var spent = 0;
    for (final (i, batch) in batches.indexed) {
      final cost = batch.fold(0, (sum, r) => sum + tokens(r));
      if (texts > 0 &&
          (texts + batch.length > params.embedTextsPerMinute ||
              spent + cost > params.embedTokensPerMinute)) {
        await wait(const Duration(seconds: 61));
        texts = spent = 0;
      }
      texts += batch.length;
      spent += cost;
      final reply = await client.embed(
        [for (final r in batch) r.chunk.text],
        use: EmbedUse.document,
        title: batch.first.source.title,
      );
      switch (reply) {
        case Ok(:final value):
          for (final (n, row) in batch.indexed) {
            row.vector = value.value[n];
          }
        case Err(:final error):
          throw KbBuildException(
            'embedding failed (${error is LlmFailure ? error.name : 'error'}) '
            'on call ${i + 1} of ${batches.length}; the base was not changed',
          );
      }
    }
    return batches.length;
  } finally {
    await db.close();
  }
}

/// Little-endian float32, as the phone reads it.
Uint8List _float32(List<double> vector) {
  final bytes = ByteData(vector.length * 4);
  for (final (i, v) in vector.indexed) {
    bytes.setFloat32(i * 4, v, Endian.little);
  }
  return bytes.buffer.asUint8List();
}

/// The highest version of assets/params/[kind]_v*.json.
(int, Map<String, dynamic>) _newest(String root, String kind) {
  final name = RegExp('[/\\\\]${kind}_v(\\d+)\\.json\$');
  final found = [
    for (final file in Directory('$root/assets/params').listSync())
      if (name.firstMatch(file.path) case final match?)
        (int.parse(match[1]!), file.path),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  if (found.isEmpty) throw KbBuildException('no assets/params/${kind}_v*.json');
  final (version, path) = found.last;
  return (
    version,
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>,
  );
}

Future<void> main(List<String> args) async {
  if (args.any((a) => a != keywordsOnlyFlag && a != unclearedFlag)) {
    stderr.writeln(
      'Usage: dart run tool/kb_builder.dart [$keywordsOnlyFlag] [$unclearedFlag]',
    );
    exitCode = 64;
    return;
  }
  final keywordsOnly = args.contains(keywordsOnlyFlag);
  try {
    final report = await buildKb(
      Directory.current.path,
      key: Platform.environment[keyVariable],
      keywordsOnly: keywordsOnly,
      includeUncleared: args.contains(unclearedFlag),
    );
    stdout.writeln(
      'Knowledge base ${report.version}: ${report.sources} sources, '
      '${report.chunks} chunks, ${report.excluded.length} excluded by the drug '
      'scan, ${report.duplicates} duplicates skipped.',
    );
    stdout.writeln(
      report.model == null
          ? 'No embeddings: '
                '${keywordsOnly ? '$keywordsOnlyFlag given' : '$keyVariable is not set'}'
                '. Search will be by keyword only (BM25).'
          : '${report.embedded} chunks embedded with ${report.model} in '
                '${report.calls} calls.',
    );
    if (report.skipped.isNotEmpty) {
      stdout.writeln(
        'Left out, licence not confirmed: ${report.skipped.join(', ')}',
      );
    }
    for (final e in report.excluded) {
      stdout.writeln('Excluded: ${e.source} ${e.chunk} "${e.heading}"');
    }
    stdout.writeln('Written to ${report.path}.');
  } on KbBuildException catch (error) {
    stderr.writeln('Knowledge base not built: $error');
    exitCode = 1;
  }
}
