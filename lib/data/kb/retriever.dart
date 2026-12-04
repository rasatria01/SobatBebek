// M4 (T3-06 · M-05): the passages for a question, from both knowledge stores.
// Keyword search works offline and without a key. The question's vector is
// asked of the model only when a store can be compared with it and the quota
// guard allows; otherwise, and on any failure, the search is by keyword alone.
// The question goes to the embedding call and nowhere else: it is never logged.
import 'dart:io';

import '../../core/logger.dart';
import '../../core/result.dart';
import '../../domain/retrieval/params.dart';
import '../../domain/retrieval/query.dart';
import '../../domain/retrieval/ranking.dart';
import '../../domain/safety/blocklist.dart';
import '../../llm/llm_provider.dart';
import '../../llm/quota_guard.dart';
import '../database.dart';
import 'kb_search.dart';

/// [semantic] is false if the search was by keyword only.
typedef Retrieval = ({List<Found> passages, bool semantic});

class Retriever {
  Retriever(
    this._db, {
    required this.farmId,
    required this.starter,
    required this.llm,
    required this.guard,
    required this.params,
    required this.blocklist,
    Logger? log,
  }) : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;

  /// The shipped base (kbFileProvider); null if the app ships none.
  final File? starter;
  final LlmProvider llm;
  final QuotaGuard guard;
  final RetrievalParams params;
  final Blocklist blocklist;
  final Logger _log;

  /// Never throws: a store that cannot be read gives nothing. [refId] is named
  /// in the audit log of the embedding call, which goes through [via] if given
  /// (the call budget of a question, T3-08). Without [semantic] no vector is
  /// asked for.
  Future<Retrieval> search(
    String question, {
    String? refId,
    LlmProvider? via,
    bool semantic = true,
  }) async {
    final text = String.fromCharCodes(
      question.trim().runes.take(params.maxQueryRunes),
    );
    final terms = queryTerms(text, params);
    if (terms.isEmpty) return (passages: const <Found>[], semantic: false);
    final vector = semantic ? await _vector(text, refId, via ?? llm) : null;
    final stores = [
      if (starter case final file?)
        await _guarded(
          'starter base',
          () async =>
              searchStarter(file, terms: terms, vector: vector, params: params),
        ),
      await _guarded(
        'own documents',
        () => searchUser(
          _db,
          farmId: farmId,
          terms: terms,
          vector: vector,
          params: params,
        ),
      ),
    ].nonNulls.toList();
    return (
      passages: rankPassages(
        stores,
        terms: terms.length,
        params: params,
        blocklist: blocklist,
      ),
      semantic: stores.any((s) => s.cosine.isNotEmpty),
    );
  }

  /// Null: search by keyword only.
  Future<QueryVector?> _vector(
    String text,
    String? refId,
    LlmProvider llm,
  ) async {
    final model = guard.params.embeddingModel;
    final dimensions = guard.params.embeddingDimensions;
    try {
      // Nothing is sent, and no quota spent, if nothing can be compared.
      if (!_starterHas(model, dimensions) &&
          !await hasUserVectors(
            _db,
            farmId: farmId,
            model: model,
            dimensions: dimensions,
          )) {
        return null;
      }
      if (!(await guard.mode()).embeds) return null;
      final reply = await llm.embed([text], use: EmbedUse.query, refId: refId);
      if (reply case Ok(value: final answer)
          when answer.model == model &&
              answer.value.length == 1 &&
              answer.value.single.length == dimensions) {
        return (model: model, values: answer.value.single);
      }
    } catch (error) {
      // The type only: a fault can quote the question.
      _log.warn('search by keyword only: ${error.runtimeType}');
    }
    return null;
  }

  bool _starterHas(String model, int dimensions) {
    final file = starter;
    if (file == null) return false;
    try {
      final meta = readKbMeta(file);
      return meta.model == model && meta.dimensions == dimensions;
    } catch (error) {
      _log.warn('starter base not readable: ${error.runtimeType}');
      return false;
    }
  }

  Future<StoreHits?> _guarded(
    String store,
    Future<StoreHits> Function() search,
  ) async {
    try {
      return await search();
    } catch (error) {
      // The type only: a database fault quotes the words searched for.
      _log.error('$store not searched: ${error.runtimeType}');
      return null;
    }
  }
}
