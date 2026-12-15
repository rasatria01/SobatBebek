// P-07 (T3-07): the farmer's documents: what the screens read, the writes, the
// transcription of photos and the embedding queue. A photo goes to the model
// only through [LibraryController.readPhotos], which the screen calls after the
// farmer has confirmed it. Document text is never logged.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/logger.dart';
import '../../core/result.dart';
import '../../data/database.dart';
import '../../data/kb/library_store.dart';
import '../../domain/kb/library.dart';
import '../../domain/kb/params.dart';
import '../../domain/record_types.dart';
import '../../llm/app_llm.dart';
import '../../llm/llm_provider.dart';
import '../../llm/prompts/ocr_v1.dart';
import '../record/providers.dart';
import '../settings/ai/providers.dart';
import 'providers.dart';
import 'sources.dart';

/// The shipped parameters; a change is a new file named here. The chunking ones
/// are those tool/kb_builder uses.
const libraryAsset = 'assets/params/library_v2.json';
const kbParamsAsset = 'assets/params/kb_v1.json';

Future<Map<String, dynamic>> _asset(String path) async =>
    jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;

final libraryParamsProvider = FutureProvider<LibraryParams>(
  (ref) async => LibraryParams.fromJson(await _asset(libraryAsset)),
);

final kbParamsProvider = FutureProvider<KbParams>(
  (ref) async => KbParams.fromJson(await _asset(kbParamsAsset)),
);

final libraryStoreProvider = FutureProvider<LibraryStore>((ref) async {
  final db = ref.watch(databaseProvider);
  return LibraryStore(db, farmId: (await ref.watch(farmProvider.future))!.id);
});

final documentsProvider = FutureProvider.autoDispose<List<LibraryDocument>>(
  (ref) async => (await ref.watch(libraryStoreProvider.future)).documents(),
);

/// One document with its parts; null if it is gone.
final documentProvider = FutureProvider.autoDispose
    .family<({LibraryDocument document, List<KbUserChunk> parts})?, String>((
      ref,
      id,
    ) async {
      final store = await ref.watch(libraryStoreProvider.future);
      final found = (await store.documents())
          .where((d) => d.source.id == id)
          .firstOrNull;
      return found == null
          ? null
          : (document: found, parts: await store.chunks(id));
    });

/// The text of the photos read, in order; [failure] is why the next one was not.
typedef Transcription = ({List<String> pages, LlmFailure? failure});

final libraryControllerProvider = Provider<LibraryController>(
  LibraryController.new,
);

class LibraryController {
  LibraryController(this._ref);

  final Ref _ref;
  Future<void>? _running;
  final _pace = EmbedPace();
  bool _again = false;

  /// Why no photo can be read now, found without the network; null if one can.
  Future<LlmFailure?> cannotRead() async {
    try {
      if (!await const FlutterSecureStorage().containsKey(key: apiKeyName)) {
        return LlmFailure.noKey;
      }
    } catch (error) {
      Logger().error('secure storage not readable: ${error.runtimeType}');
      return LlmFailure.noKey;
    }
    final guard = await _ref.read(quotaGuardProvider.future);
    return (await guard.mode()).model == null ? LlmFailure.quota : null;
  }

  /// Sends the [photos] to the model, one request each, and stops at the first
  /// failure. Call only after the farmer has agreed to send them. [cancelled] is
  /// asked before each request: nothing more is sent once the farmer has left.
  Future<Transcription> readPhotos(
    List<Photo> photos, {
    required bool Function() cancelled,
  }) async {
    final guard = await _ref.read(quotaGuardProvider.future);
    final llm = appLlm(guard, adapter: _ref.read(llmAdapterProvider));
    final pages = <String>[];
    for (final photo in photos) {
      if (cancelled()) break;
      final reply = await llm.readImage(
        instruction: ocrInstruction,
        image: photo.bytes,
        mimeType: photo.mimeType,
        schema: ocrSchema,
      );
      switch (reply) {
        case Err(:final error):
          return (
            pages: pages,
            failure: error is LlmFailure ? error : LlmFailure.internal,
          );
        case Ok(:final value):
          final text = parseTranscription(value.value);
          if (text == null) {
            return (pages: pages, failure: LlmFailure.invalidResponse);
          }
          pages.add(cleanText(text));
      }
    }
    return (pages: pages, failure: null);
  }

  /// Saves a document, searchable by keyword at once, and starts the queue.
  Future<String> add(
    SourceFields fields,
    KbOrigin origin,
    List<PlannedChunk> chunks,
  ) async {
    final id = await (await _ref.read(libraryStoreProvider.future))
        .add(fields, origin, chunks);
    _ref.invalidate(documentsProvider);
    unawaited(embed());
    return id;
  }

  Future<void> setEnabled(String id, bool enabled) async {
    await (await _ref.read(libraryStoreProvider.future))
        .setEnabled(id, enabled);
    _changed(id);
    if (enabled) unawaited(embed());
  }

  /// False if the document is gone.
  Future<bool> rename(String id, String title) async {
    final done = await (await _ref.read(libraryStoreProvider.future))
        .rename(id, title);
    _changed(id);
    return done;
  }

  /// Whether the shipped guides are searched; off starts the library blank.
  Future<void> setBuiltin(bool on) async {
    final db = _ref.read(databaseProvider);
    final farm = (await _ref.read(farmProvider.future))!;
    await db.farmDao.edit(farm.id, FarmsCompanion(useBuiltinKb: Value(on)));
    _ref
      ..invalidate(farmProvider)
      ..invalidate(retrieverProvider);
  }

  Future<void> delete(String id) async {
    await (await _ref.read(libraryStoreProvider.future)).delete(id);
    _changed(id);
  }

  void _changed(String id) {
    _ref.invalidate(documentsProvider);
    _ref.invalidate(documentProvider(id));
  }

  /// Runs the embedding queue, one run at a time; also part of the daily job.
  /// Never throws. What is not embedded waits for the next run.
  Future<void> embed() {
    _again = true;
    return _running ??= _drain().whenComplete(() => _running = null);
  }

  Future<void> _drain() async {
    try {
      while (_again) {
        _again = false;
        final db = _ref.read(databaseProvider);
        final farm = await _ref.read(farmProvider.future);
        if (farm == null) return;
        final store = LibraryStore(db, farmId: farm.id);
        // Nothing is read, and nothing asked, if there is nothing to embed.
        if (!await store.hasText()) return;
        final guard = await _ref.read(quotaGuardProvider.future);
        final failure = await store.embedPending(
          llm: appLlm(guard, adapter: _ref.read(llmAdapterProvider)),
          model: guard.params.embeddingModel,
          kb: await _ref.read(kbParamsProvider.future),
          blocklist: await _ref.read(blocklistProvider.future),
          pace: _pace,
          maxRequests: (await _ref.read(libraryParamsProvider.future))
              .embedRequestsPerRun,
        );
        if (failure != null) return;
      }
    } catch (error) {
      // The type only: a database fault can quote a document.
      Logger().warn('documents not embedded: ${error.runtimeType}');
    }
  }
}
