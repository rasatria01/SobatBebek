// P-07 (T3-07): the farmer's documents in the app database: add, list, switch
// off, delete (soft, as every row) and the embedding queue. Their text is never
// logged. Only chunks that may be answered from are sent to the embedding model.
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../core/result.dart';
import '../../domain/kb/library.dart';
import '../../domain/kb/params.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../../llm/llm_provider.dart';
import '../../llm/quota_guard.dart';
import '../database.dart';

const _minute = Duration(seconds: 61);

/// What was sent to the embedding model since its last quiet minute. One is
/// kept across runs of the queue.
class EmbedPace {
  DateTime? last;
  int texts = 0;
  int chars = 0;
}

/// A document and how many of its parts may be answered from.
/// [embedded] of the [ready] parts have their vector for the smart search.
typedef LibraryDocument = ({
  KbUserSource source,
  int ready,
  int excluded,
  int embedded,
});

class LibraryStore {
  LibraryStore(this._db, {required this.farmId});

  final AppDatabase _db;
  final String farmId;

  /// Stores a document and its chunks in one transaction; the full-text index
  /// fills itself. Returns its id. [fields] must have passed [fieldsFit].
  Future<String> add(
    SourceFields fields,
    KbOrigin origin,
    List<PlannedChunk> chunks,
  ) => _db.transaction(() async {
    String? given(String? text) =>
        text == null || text.trim().isEmpty ? null : text.trim();
    final id = await _db.kbUserSourceDao.add(
      RawValuesInsertable({
        'farm_id': Variable(farmId),
        'title': Variable(fields.title.trim()),
        'publisher': Variable(given(fields.publisher)),
        'year': Variable(given(fields.year)),
        'origin': Variable(origin.code),
      }),
    );
    for (final (i, planned) in chunks.indexed) {
      final c = planned.chunk;
      await _db.kbUserChunkDao.add(
        RawValuesInsertable({
          'farm_id': Variable(farmId),
          'source_id': Variable(id),
          'ordinal': Variable(i + 1),
          'title': Variable(c.title),
          'heading': Variable(c.heading),
          'text': Variable(c.text),
          'topics': Variable(c.topics.join(' ')),
          'synonyms': Variable(c.synonyms),
          'hash': Variable(c.hash),
          'excluded_from_answers': Variable(planned.excluded),
        }),
      );
    }
    return id;
  });

  /// Newest first.
  Future<List<LibraryDocument>> documents() async {
    final chunks =
        await (_db.kbUserChunkDao.selectLive()
              ..where((t) => t.farmId.equals(farmId)))
            .get();
    final sources = await _db.kbUserSourceDao.all();
    int count(String id, bool excluded) => chunks
        .where((c) => c.sourceId == id && c.excludedFromAnswers == excluded)
        .length;
    return [
      for (final s in sources.reversed)
        if (s.farmId == farmId)
          (
            source: s,
            ready: count(s.id, false),
            excluded: count(s.id, true),
            embedded: chunks
                .where(
                  (c) =>
                      c.sourceId == s.id &&
                      !c.excludedFromAnswers &&
                      c.embedding != null,
                )
                .length,
          ),
    ];
  }

  Future<List<KbUserChunk>> chunks(String sourceId) =>
      (_db.kbUserChunkDao.selectLive()
            ..where(
              (t) => t.farmId.equals(farmId) & t.sourceId.equals(sourceId),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.ordinal)]))
          .get();

  /// Gives the document another name, also on its parts, which are searched
  /// under it. [title] must have passed [fieldsFit]. False if there is no such
  /// document any more (it was deleted), and nothing is written.
  Future<bool> rename(String sourceId, String title) async {
    final done = await _db.transaction(() async {
      final source =
          await (_db.kbUserSourceDao.selectLive()
                ..where((t) => t.farmId.equals(farmId) & t.id.equals(sourceId)))
              .getSingleOrNull();
      if (source == null) return false;
      final name = title.trim();
      for (final chunk in await chunks(sourceId)) {
        await _db.kbUserChunkDao.edit(
          chunk.id,
          KbUserChunksCompanion(title: Value(name)),
        );
      }
      await _db.kbUserSourceDao.edit(
        sourceId,
        KbUserSourcesCompanion(title: Value(name)),
      );
      return true;
    });
    if (done) await _forgetOld();
    return done;
  }

  /// The search index keeps the words of what it held in its own pages until it
  /// is merged, and a copy of the file would carry them: merge them away now, so
  /// that a deleted or renamed document leaves nothing to read.
  Future<void> _forgetOld() => _db.customStatement(
    "INSERT INTO kb_user_fts(kb_user_fts) VALUES('optimize')",
  );

  Future<void> setEnabled(String sourceId, bool enabled) => _db.kbUserSourceDao
      .edit(sourceId, KbUserSourcesCompanion(enabled: Value(enabled)));

  /// Soft delete: the document leaves search at once, and what it held is
  /// blanked; only the empty rows stay.
  Future<void> delete(String sourceId) async {
    await _delete(sourceId);
    await _forgetOld();
  }

  Future<void> _delete(String sourceId) => _db.transaction(() async {
    for (final chunk in await chunks(sourceId)) {
      await _db.kbUserChunkDao.edit(
        chunk.id,
        const KbUserChunksCompanion(
          title: Value(''),
          heading: Value(''),
          body: Value(''),
          topics: Value(''),
          synonyms: Value(''),
          hash: Value(''),
          embedding: Value(null),
          embedModel: Value(null),
        ),
      );
      await _db.kbUserChunkDao.softDelete(chunk.id);
    }
    await _db.kbUserSourceDao.edit(
      sourceId,
      const KbUserSourcesCompanion(
        title: Value(''),
        publisher: Value(null),
        year: Value(null),
      ),
    );
    await _db.kbUserSourceDao.softDelete(sourceId);
  });

  /// Whether any chunk that may be answered from exists.
  Future<bool> hasText() async =>
      (await (_db.kbUserChunkDao.selectLive()
                ..where(
                  (t) =>
                      t.farmId.equals(farmId) &
                      t.excludedFromAnswers.equals(false),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  /// Chunks without a vector of [model], of documents that are switched on,
  /// each with its document's title.
  Future<List<({KbUserChunk chunk, String title})>> pending(
    String model,
  ) async {
    final sources = {
      for (final s in await _db.kbUserSourceDao.all())
        if (s.farmId == farmId && s.enabled) s.id: s.title,
    };
    final chunks =
        await (_db.kbUserChunkDao.selectLive()
              ..where(
                (t) =>
                    t.farmId.equals(farmId) &
                    t.excludedFromAnswers.equals(false) &
                    (t.embedModel.isNull() | t.embedModel.equals(model).not()),
              )
              ..orderBy([
                (t) => OrderingTerm(expression: t.sourceId),
                (t) => OrderingTerm(expression: t.ordinal),
              ]))
            .get();
    return [
      for (final c in chunks)
        if (sources[c.sourceId] case final title?) (chunk: c, title: title),
    ];
  }

  /// When an embedding request was last sent, by the app or the background job.
  Future<DateTime?> _lastSend(String model) async =>
      (await (_db.select(_db.auditEntries)
                ..where(
                  (t) =>
                      t.farmId.equals(farmId) &
                      t.kind.equals(llmSendKind) &
                      t.model.equals(model),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.ts)])
                ..limit(1))
              .getSingleOrNull())
          ?.ts;

  /// Waits, if need be, until [count] texts of [size] characters fit the minute.
  /// A request [pace] does not know of, as of the other isolate, is waited out.
  Future<void> _paced(
    EmbedPace pace,
    String model,
    int count,
    int size,
    KbParams kb,
    Future<void> Function(Duration) wait,
  ) async {
    // ponytail: two isolates that look at the same instant can both send; a
    // claim on the rows would close that, if it is ever seen.
    final sent = await _lastSend(model);
    final other =
        sent != null && (pace.last == null || sent.isAfter(pace.last!));
    final last = other ? sent : pace.last;
    if (last == null) return;
    final left = _minute - _db.clock.nowUtc().difference(last);
    if (left > Duration.zero) {
      if (!other &&
          pace.texts + count <= kb.embedTextsPerMinute &&
          (pace.chars + size) ~/ kb.charsPerToken <= kb.embedTokensPerMinute) {
        return;
      }
      await wait(left > _minute ? _minute : left);
    }
    pace.texts = pace.chars = 0;
  }

  /// Embeds what is waiting, one document per request, keeping under the free
  /// limits by the minute, in at most [maxRequests] requests. A request that is
  /// refused, or answered with nothing usable, leaves its document for a later
  /// run and goes on with the next. Any other failure stops the run, a 429
  /// included: nothing is retried. Returns that failure, or null. What is left
  /// waits for the next run, and keyword search finds it meanwhile.
  Future<LlmFailure?> embedPending({
    required LlmProvider llm,
    required String model,
    required KbParams kb,
    required Blocklist blocklist,
    required int maxRequests,
    EmbedPace? pace,
    Future<void> Function(Duration) wait = Future<void>.delayed,
  }) async {
    final window = pace ?? EmbedPace();
    // The list may be newer than the one the text passed at import.
    final waiting = [
      for (final row in await pending(model))
        if (![
          row.title,
          row.chunk.title,
          row.chunk.heading,
          row.chunk.body,
        ].any(blocklist.refusesImported))
          row,
    ];
    final bySource = <String, List<({KbUserChunk chunk, String title})>>{};
    for (final row in waiting) {
      (bySource[row.chunk.sourceId] ??= []).add(row);
    }
    final batches = [
      for (final rows in bySource.values)
        ...embedBatches(
          rows,
          chars: (r) => r.chunk.body.length + r.title.length,
          kb: kb,
          maxTexts: maxEmbedTexts,
        ),
    ];
    var sent = 0;
    final skipped = <String>{};
    for (final batch in batches) {
      if (sent >= maxRequests) break;
      final source = batch.first.chunk.sourceId;
      if (skipped.contains(source)) continue;
      final size = batch.fold(0, (n, r) => n + r.chunk.body.length);
      await _paced(window, model, batch.length, size, kb, wait);
      // What was switched off, deleted or embedded meanwhile is not sent.
      final still = {for (final r in await pending(model)) r.chunk.id};
      final rows = [
        for (final r in batch)
          if (still.contains(r.chunk.id)) r,
      ];
      if (rows.isEmpty) continue;
      sent++;
      final reply = await llm.embed(
        [for (final r in rows) r.chunk.body],
        use: EmbedUse.document,
        title: rows.first.title,
      );
      window
        ..last = _db.clock.nowUtc()
        ..texts += rows.length
        ..chars += size;
      final LlmFailure failure;
      switch (reply) {
        case Err(:final error):
          failure = error is LlmFailure ? error : LlmFailure.internal;
        case Ok(:final value):
          if (value.model == model && value.value.length == rows.length) {
            await _store(rows, value.value, model);
            continue;
          }
          failure = LlmFailure.invalidResponse;
      }
      if (failure != LlmFailure.rejected &&
          failure != LlmFailure.blocked &&
          failure != LlmFailure.invalidResponse) {
        return failure;
      }
      skipped.add(source);
    }
    return null;
  }

  Future<void> _store(
    List<({KbUserChunk chunk, String title})> rows,
    List<List<double>> vectors,
    String model,
  ) => _db.transaction(() async {
    for (final (i, r) in rows.indexed) {
      await (_db.update(_db.kbUserChunks)..where(
            (t) =>
                t.id.equals(r.chunk.id) &
                t.deletedAt.isNull() &
                t.excludedFromAnswers.equals(false),
          ))
          .write(
            KbUserChunksCompanion(
              embedding: Value(_float32(vectors[i])),
              embedModel: Value(model),
              updatedAt: Value(_db.clock.nowUtc()),
            ),
          );
    }
  });
}

/// Little-endian float32, as the search reads it.
Uint8List _float32(List<double> vector) {
  final bytes = ByteData(vector.length * 4);
  for (final (i, v) in vector.indexed) {
    bytes.setFloat32(i * 4, v, Endian.little);
  }
  return bytes.buffer.asUint8List();
}
