// O-06 (T3-01): the quota guard. Counts every request per model and US Pacific
// day in llm_usage, keeps under the soft budgets, marks a model that answered
// 429 as exhausted until the reset, and steps down: Flash, Flash-Lite, keyword
// search only, template answer. Every request is audited as it is counted and
// again with what came of it. The farm is read at each call, so a guard keeps
// working across a restore.
import 'package:drift/drift.dart';

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../data/database.dart';
import 'llm_params.dart';

/// audit_log kind of a request about to be sent; its hash is of the request.
const llmSendKind = 'llm_send';

/// audit_log kind of what came of a request.
const llmCallKind = 'llm_call';

/// A running token count stops here instead of wrapping around.
const _tokenCeiling = 1 << 53;

/// What the next question can use. [model] null means the template answer;
/// [embeds] false means keyword search only. [saving] is the "Mode hemat" badge.
typedef LlmMode = ({String? model, bool embeds, bool saving});

class QuotaGuard {
  QuotaGuard(
    this._db, {
    required this.params,
    required this.paramVersion,
    this.forcedExhausted = false,
    this.shippedLite,
    this.shippedFlash,
  });

  final AppDatabase _db;
  final LlmParams params;

  /// The version of the llm parameters in [params].
  final int paramVersion;

  /// Counts every model as used up, to check the app without one.
  final bool forcedExhausted;

  /// The shipped models of the two answer roles, to fall back on when a chosen
  /// one is refused (T3-08); null: no fallback.
  final String? shippedLite;
  final String? shippedFlash;

  /// The shipped model of the role [model] was chosen for, if it is another.
  String? shippedFor(String model) {
    final shipped = model == params.flashLiteModel
        ? shippedLite
        : model == params.flashModel
        ? shippedFlash
        : null;
    return shipped == model ? null : shipped;
  }

  /// The models to try for an answer, strongest first. Never upwards: the
  /// stronger model's few calls are only spent when asked for.
  List<String> chain({bool fuller = false}) => [
    if (fuller && !params.saving) params.flashModel,
    params.flashLiteModel,
  ];

  Future<LlmMode> mode({bool fuller = false}) async {
    final wanted = chain(fuller: fuller);
    String? model;
    for (final id in wanted) {
      if (await _isOpen(id)) {
        model = id;
        break;
      }
    }
    // With no model left to word an answer, a query vector is not bought either.
    final embeds = model != null && await _isOpen(params.embeddingModel);
    return (
      model: model,
      embeds: embeds,
      saving: model != wanted.first || !embeds,
    );
  }

  /// Counts a request to [model] before it is sent, so that the app and the
  /// background job cannot both take the last one, and audits the [request]
  /// about to go, so that an app killed while waiting leaves a trace. Returns
  /// the day it counts for, or null if the model has none left. A request that
  /// then fails stays counted: the service may have received it.
  Future<DateTime?> reserve(
    String model, {
    required String request,
    String? refId,
  }) => _db.transaction(() async {
    final farm = await _farm();
    final day = _today();
    final row = await _row(farm, day, model);
    if (!_hasLeft(model, row)) return null;
    if (row == null) {
      await _add(farm, day, model, calls: 1);
    } else {
      await _db.llmUsageDao.edit(
        row.id,
        LlmUsagesCompanion(calls: Value(row.calls + 1)),
      );
    }
    await _audit(farm, llmSendKind, request, model, refId);
    return day;
  });

  /// Writes what came of a request: the tokens, a 429 and the audit entry, in
  /// one transaction. [day] is what [reserve] returned; null for a request that
  /// uses no quota. Only the hash of [payload] is kept.
  Future<void> record({
    required String payload,
    String? model,
    DateTime? day,
    int? tokensIn,
    int? tokensOut,
    bool limited = false,
    String? refId,
  }) => _db.transaction(() async {
    final farm = await _farm();
    if (day != null && model != null) {
      final row = await _row(farm, day, model);
      final errors = limited ? 1 : 0;
      if (row == null) {
        // Gone while the request was out, as after a restore.
        await _add(
          farm,
          day,
          model,
          calls: 1,
          tokensIn: tokensIn,
          tokensOut: tokensOut,
          errors429: errors,
        );
      } else {
        await _db.llmUsageDao.edit(
          row.id,
          LlmUsagesCompanion(
            tokensIn: Value(_sum(row.tokensIn, tokensIn)),
            tokensOut: Value(_sum(row.tokensOut, tokensOut)),
            errors429: Value(row.errors429 + errors),
          ),
        );
      }
    }
    await _audit(farm, llmCallKind, payload, model, refId);
  });

  /// Marks [model] as used up until the reset, as a 429 does.
  Future<void> markExhausted(String model) => _db.transaction(() async {
    final farm = await _farm();
    final day = _today();
    final row = await _row(farm, day, model);
    if (row == null) {
      await _add(farm, day, model, errors429: 1);
    } else {
      await _db.llmUsageDao.edit(
        row.id,
        LlmUsagesCompanion(errors429: Value(row.errors429 + 1)),
      );
    }
  });

  /// Today's counts, for Settings.
  Future<List<LlmUsage>> today() async {
    final farm = await _farm();
    return (_db.llmUsageDao.selectLive()..where(
          (t) => t.farmId.equals(farm) & t.pacificDate.equalsValue(_today()),
        ))
        .get();
  }

  DateTime _today() => pacificDate(_db.clock.nowUtc());

  /// Throws before the farm row exists.
  Future<String> _farm() async => (await _db.farmDao.current())!.id;

  Future<bool> _isOpen(String model) async =>
      _hasLeft(model, await _row(await _farm(), _today(), model));

  bool _hasLeft(String model, LlmUsage? row) {
    final flash = model == params.flashModel || model == shippedFlash;
    final lite = model == params.flashLiteModel || model == shippedLite;
    if (forcedExhausted ||
        params.saving && (flash || model == params.embeddingModel)) {
      return false;
    }
    // ponytail: any 429 closes the model until Pacific midnight, so a
    // per-minute limit costs the rest of the day. S0-2 provoked no 429, so
    // whether its body tells the two apart is still unknown.
    if ((row?.errors429 ?? 0) > 0) return false;
    // The embedding model has no soft budget; only a 429 stops it.
    final budget = lite
        ? params.flashLiteBudget
        : flash
        ? params.flashBudget
        : null;
    return budget == null || (row?.calls ?? 0) < budget;
  }

  Future<LlmUsage?> _row(String farm, DateTime day, String model) =>
      (_db.llmUsageDao.selectLive()..where(
            (t) =>
                t.farmId.equals(farm) &
                t.pacificDate.equalsValue(day) &
                t.model.equals(model),
          ))
          .getSingleOrNull();

  Future<void> _add(
    String farm,
    DateTime day,
    String model, {
    int calls = 0,
    int? tokensIn,
    int? tokensOut,
    int errors429 = 0,
  }) => _db.llmUsageDao.add(
    LlmUsagesCompanion(
      farmId: Value(farm),
      pacificDate: Value(day),
      model: Value(model),
      calls: Value(calls),
      tokensIn: Value(tokensIn),
      tokensOut: Value(tokensOut),
      errors429: Value(errors429),
    ),
  );

  Future<void> _audit(
    String farm,
    String kind,
    String payload,
    String? model,
    String? refId,
  ) => AuditLogWriter(_db).append(
    farmId: farm,
    kind: kind,
    payload: payload,
    refId: refId,
    model: model,
    paramVersion: 'llm:$paramVersion',
  );
}

/// Null until a count is reported.
int? _sum(int? old, int? more) {
  if (more == null) return old;
  final base = old ?? 0;
  return base > _tokenCeiling - more ? _tokenCeiling : base + more;
}
