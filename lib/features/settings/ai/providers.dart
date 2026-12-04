// O-06 (T3-02) API key setup: the quota guard on the active llm parameters, what
// the screen shows, and the writes. The key goes to flutter_secure_storage and
// is never read back here; only lib/llm reads it, to send it.
import 'dart:convert';

import 'package:dio/dio.dart' show HttpClientAdapter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/logger.dart';
import '../../../core/result.dart';
import '../../../data/database.dart';
import '../../../data/params/param_content.dart';
import '../../../data/params/param_store.dart';
import '../../../domain/reasoning/param_edit.dart';
import '../../../domain/record_types.dart';
import '../../../llm/app_llm.dart';
import '../../../llm/llm_params.dart';
import '../../../llm/llm_provider.dart';
import '../../../llm/quota_guard.dart';
import '../../expert_settings/providers.dart';
import '../../record/providers.dart';

/// To check the app with no calls left:
/// flutter run --dart-define=SOBATBEBEK_FORCE_EXHAUSTED=true
const _forceExhausted = bool.fromEnvironment('SOBATBEBEK_FORCE_EXHAUSTED');

final forceExhaustedProvider = Provider<bool>((ref) => _forceExhausted);

/// Replaces the network in tests.
final llmAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final quotaGuardProvider = FutureProvider<QuotaGuard>((ref) async {
  final db = ref.watch(databaseProvider);
  final exhausted = ref.watch(forceExhaustedProvider);
  final store = await ref.watch(paramStoreProvider.future);
  final active = (await store.active(ParamKind.llm))!;
  final shipped = await _shipped(store);
  return QuotaGuard(
    db,
    shippedLite: shipped.flashLite,
    shippedFlash: shipped.flash,
    params: (active.content as LlmContent).llm,
    paramVersion: active.row.version,
    forcedExhausted: exhausted,
  );
});

typedef AiState = ({
  /// Null if secure storage cannot be read.
  bool? hasKey,
  LlmParams params,

  /// As the app ships them, whatever the farmer chose.
  LlmChoice shipped,
  LlmMode mode,
  List<LlmUsage> usage,
});

final aiStateProvider = FutureProvider.autoDispose<AiState>((ref) async {
  final guard = await ref.watch(quotaGuardProvider.future);
  final store = await ref.watch(paramStoreProvider.future);
  bool? hasKey;
  try {
    hasKey = await const FlutterSecureStorage().containsKey(key: apiKeyName);
  } catch (error) {
    // The type only: the message of a storage fault is not trusted.
    Logger().error('secure storage not readable: ${error.runtimeType}');
  }
  return (
    hasKey: hasKey,
    params: guard.params,
    shipped: await _shipped(store),
    mode: await guard.mode(),
    usage: await guard.today(),
  );
});

Future<LlmChoice> _shipped(ParamStore store) async => llmChoiceOf(
  jsonDecode((await store.newestShipped(ParamKind.llm))!.json)
      as Map<String, dynamic>,
);

/// [chosen] with every ID that is not [offered] any more back to the [shipped]
/// one, both of them if that would leave the two the same.
LlmChoice availableChoice(
  LlmChoice chosen,
  LlmChoice shipped,
  Set<String> offered,
) {
  String keep(String mine, String theirs) =>
      offered.contains(mine) ? mine : theirs;
  var lite = keep(chosen.flashLite, shipped.flashLite);
  var flash = keep(chosen.flash, shipped.flash);
  if (lite == flash) (lite, flash) = (shipped.flashLite, shipped.flash);
  return (flashLite: lite, flash: flash, saving: chosen.saving);
}

/// The models of the live list that can word an answer, and whether a chosen one
/// was gone from it.
typedef ModelList = ({List<LlmModel> models, bool reverted});

final aiControllerProvider = Provider<AiController>(AiController.new);

class AiController {
  AiController(this._ref);

  final Ref _ref;

  /// Bumped by every test and delete: what a test brings back for an older count
  /// is dropped, so that it cannot store a key deleted or replaced since.
  int _generation = 0;

  /// Asks Google for the model list, which proves the key and costs no answer
  /// quota. [pasted] is a new key, stored only if the list comes back, after
  /// which [onStored] is called; null tests the stored one. The error is an
  /// [LlmFailure]. Null if a newer test or a delete came first.
  Future<Result<ModelList>?> test({
    String? pasted,
    void Function()? onStored,
  }) async {
    final generation = ++_generation;
    bool stale() => generation != _generation;
    final key = pasted?.trim();
    final guard = await _ref.read(quotaGuardProvider.future);
    final llm = appLlm(guard, adapter: _ref.read(llmAdapterProvider), key: key);
    final reply = await llm.listModels();
    if (stale()) return null;
    switch (reply) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        try {
          if (key != null) {
            await const FlutterSecureStorage().write(
              key: apiKeyName,
              value: key,
            );
            if (!stale()) onStored?.call();
          }
          // Read now: the choice may have changed while the list was out.
          final params = (await _ref.read(quotaGuardProvider.future)).params;
          final store = await _ref.read(paramStoreProvider.future);
          final shipped = await _shipped(store);
          if (stale()) return null;
          final models = [
            for (final m in value)
              if (m.generates && m.id != params.embeddingModel) m,
          ];
          final chosen = _choiceOf(params);
          final kept = availableChoice(chosen, shipped, {
            for (final m in models) m.id,
          });
          if (kept != chosen) await save(kept);
          return Ok((models: models, reverted: kept != chosen));
        } finally {
          // The key may be stored even if what followed failed.
          _ref.invalidate(aiStateProvider);
        }
    }
  }

  Future<void> deleteKey() async {
    _generation++;
    await const FlutterSecureStorage().delete(key: apiKeyName);
    _ref.invalidate(aiStateProvider);
  }

  Future<void> save(LlmChoice choice) async {
    await (await _ref.read(paramStoreProvider.future)).saveLlmChoice(choice);
    _ref.invalidate(quotaGuardProvider);
  }
}

LlmChoice _choiceOf(LlmParams p) =>
    (flashLite: p.flashLiteModel, flash: p.flashModel, saving: p.saving);
