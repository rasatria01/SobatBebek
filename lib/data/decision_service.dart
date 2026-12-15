// O-05 decisions and outcomes, K4 counts, data side. The farmer accepts,
// changes or rejects the top action of a case; the day 7 and day 14 checks are
// read from the indicator cache; the last one closes the case and, for a plan
// accepted as offered and with a known result, updates the counts. Offline, no
// LLM.
//
// A cohort sent to a vet (R4) takes no decision, and its checks are neither
// made nor counted. Accepted plans of one cohort that ran at the same time are
// checked but not counted: their effects cannot be told apart.
//
// The checks run from the day of the decision, under the plan parameters the
// case was judged with. Wording the farmer types is stored only if it passes
// the R4 blocklist.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../core/logger.dart';
import '../domain/orchestrator/case_pipeline.dart';
import '../domain/orchestrator/planner.dart';
import '../domain/reasoning/catalog.dart';
import '../domain/reasoning/learning.dart';
import '../domain/reasoning/proposals.dart';
import '../domain/record_types.dart';
import '../domain/safety/blocklist.dart';
import 'case_service.dart';
import 'database.dart';
import 'params/param_content.dart';
import 'params/param_store.dart';

/// The farmer decided; ref_id is the case.
const decisionKind = 'decision';

/// A check of a decision was written; ref_id is the decision and the hash covers
/// the result and the counts it changed.
const outcomeKind = 'outcome';

/// The farmer's wording may not be stored (hard rule 3).
class ReasonRefused implements Exception {
  const ReasonRefused();
}

/// One check of a decision; [outcome] is null until it is written.
typedef Check = ({int day, DateTime date, Outcome? outcome});

typedef DecisionView = ({
  Decision decision,
  List<Check> checks,

  /// Null also for stored wording that may no longer be shown.
  String? reason,
});

typedef _Open = ({CaseRecord row, PlanParams plan, List<Check> checks});

class DecisionService {
  DecisionService(this._db, {required this.farmId, this.blocklist, Logger? log})
    : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;

  /// Needed to take and to show the farmer's wording.
  final Blocklist? blocklist;
  final Logger _log;

  late final _store = ParamStore(_db, farmId: farmId);

  /// Stores what the farmer does with [action], the top action they were shown.
  /// [ReasonRefused] for wording that may not be stored; StateError if the case
  /// takes no decision (any more) or ranks another action first.
  Future<void> decide(
    String caseId, {
    required DecisionChoice choice,
    required ActionId action,
    String? reason,
  }) async {
    final words = reason?.trim() ?? '';
    if (words.isNotEmpty && !reasonFits(words, blocklist!)) {
      throw const ReasonRefused();
    }
    final stored = words.isEmpty ? null : words;
    await _db.transaction(() async {
      // Asked under the write lock: the case may have been referred meanwhile.
      final row = await _db.caseDao.byId(caseId);
      if (row == null || !await takesDecision(row)) {
        throw StateError('case $caseId takes no decision');
      }
      final top =
          await (_db.recommendationDao.selectLive()
                ..where((t) => t.caseId.equals(caseId) & t.rank.equals(1)))
              .getSingleOrNull();
      if (top?.actionId != action) {
        throw StateError('case $caseId does not rank ${action.code} first');
      }
      final now = _db.clock.nowUtc();
      await _db.decisionDao.add(
        DecisionsCompanion(
          farmId: Value(farmId),
          caseId: Value(caseId),
          choice: Value(choice),
          actionId: Value(action),
          reason: Value(stored),
          decidedAt: Value(now),
        ),
      );
      await AuditLogWriter(_db).append(
        farmId: farmId,
        kind: decisionKind,
        refId: caseId,
        paramVersion: row.paramVersion,
        payload: jsonEncode({
          'case_id': caseId,
          'choice': choice.code,
          'action': action.code,
          'reason': stored,
          'decided_at': now.toIso8601String(),
        }),
      );
    });
  }

  /// Whether the farmer may decide on [row]: its advice is ranked and final, its
  /// cohort is open, nothing of it sends to the vet and nothing was decided yet.
  Future<bool> takesDecision(CaseRecord row) async {
    final posterior = row.posteriorJson;
    final cohort = await _db.cohortDao.byId(row.cohortId);
    return cohort != null &&
        cohort.closedAt == null &&
        row.status == CaseStatus.recommended &&
        posterior != null &&
        assessmentFromJson(jsonDecode(posterior)).notRanked == null &&
        !await _sentToVet(row.cohortId) &&
        await _decision(row.id) == null;
  }

  /// The decision of a case with its checks; null before one.
  Future<DecisionView?> view(String caseId) => _db.transaction(() async {
    final decision = await _decision(caseId);
    if (decision == null) return null;
    final row = (await _db.caseDao.byId(caseId))!;
    final reason = decision.reason;
    return (
      decision: decision,
      checks: await _checks(decision, await _plan(row)),
      reason: reason != null && reasonFits(reason, blocklist!) ? reason : null,
    );
  });

  /// Writes every check that is due and has its records, or has waited long
  /// enough. A failure of one decision is logged and does not stop the others.
  Future<void> checkOutcomes() async {
    for (final decision in await _db.decisionDao.all()) {
      try {
        // Looked at before the write lock: most have nothing left to check.
        final open = await _open(decision);
        if (open == null || open.checks.first.date.isAfter(_db.clock.today())) {
          continue;
        }
        await _db.transaction(() => _check(decision));
      } catch (error, stack) {
        _log.error('outcome not checked', error, stack);
      }
    }
  }

  /// Whether a due check of a plan the farmer is trying lacks records.
  Future<bool> awaitsRecords() async {
    final today = _db.clock.today();
    for (final decision in await _db.decisionDao.all()) {
      try {
        if (decision.choice == DecisionChoice.reject) continue;
        final open = await _open(decision);
        if (open == null) continue;
        final cohort = await _db.cohortDao.byId(open.row.cohortId);
        if (cohort == null || cohort.closedAt != null) continue;
        final days = await _days(open.row.cohortId);
        final before = days[jakartaDate(decision.decidedAt)] ?? noDay;
        for (final c in open.checks) {
          if (c.outcome == null &&
              !c.date.isAfter(today) &&
              !hasCheckRecords(before, days[c.date] ?? noDay)) {
            return true;
          }
        }
      } catch (error, stack) {
        _log.error('check not read', error, stack);
      }
    }
    return false;
  }

  /// A decision whose last check is still to be written and whose cohort is not
  /// with the vet; else null.
  Future<_Open?> _open(Decision decision) async {
    final row = await _db.caseDao.byId(decision.caseId);
    if (row == null) return null;
    final plan = await _plan(row);
    final checks = await _checks(decision, plan);
    return checks.last.outcome != null || await _sentToVet(row.cohortId)
        ? null
        : (row: row, plan: plan, checks: checks);
  }

  Future<void> _check(Decision decision) async {
    // Asked again under the write lock: the app and the job (D-07) both run.
    final open = await _open(decision);
    if (open == null) return;
    final (:row, :plan, :checks) = open;
    final (learning, version) = await _learning();
    final today = _db.clock.today();
    final days = await _days(row.cohortId);
    final before = days[jakartaDate(decision.decidedAt)] ?? noDay;
    CheckDay after(Check c) => days[c.date] ?? noDay;
    OutcomeValues? found(Check c) => checkOutcome(
      before: before,
      after: after(c),
      date: c.date,
      today: today,
      waitDays: learning.outcomeWaitDays,
      successPoints: c == checks.last ? plan.successResidualPoints : null,
    );

    final last = found(checks.last);
    final overlaps = await _overlaps(decision, row, checks.last.date);
    for (final c in checks) {
      if (c.outcome != null) continue;
      final isLast = c == checks.last;
      // The last check closes the case, so an earlier one still waiting is
      // then written with what is there.
      final values = isLast
          ? last
          : found(c) ?? (last == null ? null : measure(before, after(c)));
      if (values == null) continue;
      await _db.outcomeDao.add(
        OutcomesCompanion(
          farmId: Value(farmId),
          decisionId: Value(decision.id),
          checkDay: Value(c.day),
          hdp7Before: Value(values.hdp7Before),
          hdp7After: Value(values.hdp7After),
          residualDelta: Value(values.residualDelta),
          recovered: Value(values.recovered),
        ),
      );
      // A plan the farmer changed or rejected says nothing about the action.
      final recovered = values.recovered;
      final counts =
          recovered != null &&
              decision.choice == DecisionChoice.accept &&
              !overlaps
          ? await _learn(learning, row, decision.actionId!, recovered)
          : null;
      final closes = isLast && row.status == CaseStatus.recommended;
      if (closes) {
        await _db.caseDao.edit(
          row.id,
          const CasesCompanion(status: Value(CaseStatus.closed)),
        );
      }
      await AuditLogWriter(_db).append(
        farmId: farmId,
        kind: outcomeKind,
        refId: decision.id,
        paramVersion: '${row.paramVersion},$version',
        payload: jsonEncode({
          'case_id': row.id,
          'check_day': c.day,
          'hdp7_before': values.hdp7Before,
          'hdp7_after': values.hdp7After,
          'residual_delta': values.residualDelta,
          'recovered': recovered,
          'counts': counts,
          'overlaps': overlaps,
          'closed': closes,
        }),
      );
    }
  }

  /// The closed outcomes the counts took in (T5-01): an accepted plan with a known
  /// result that did not run with another one, as [_check] judged it, of a cohort
  /// not sent to the vet since. A decision
  /// whose parameters are gone is logged and left out.
  Future<List<CountedOutcome>> countedOutcomes() async {
    final outcomes = await _db.outcomeDao.all();
    final found = <CountedOutcome>[];
    for (final decision in await _db.decisionDao.all()) {
      final action = decision.actionId;
      final known = outcomes
          .where((o) => o.decisionId == decision.id && o.recovered != null)
          .firstOrNull;
      if (decision.choice != DecisionChoice.accept ||
          action == null ||
          known == null) {
        continue;
      }
      try {
        final row = await _db.caseDao.byId(decision.caseId);
        final posterior = row?.posteriorJson;
        // A cohort sent to the vet since is no evidence for a farm's own change.
        if (row == null ||
            posterior == null ||
            await _sentToVet(row.cohortId)) {
          continue;
        }
        final last = (await _checks(decision, await _plan(row))).last.date;
        if (await _overlaps(decision, row, last)) continue;
        found.add((
          action: action,
          causes: assessmentFromJson(jsonDecode(posterior)).causes,
          recovered: known.recovered!,
        ));
      } catch (error, stack) {
        _log.error('outcome not read', error, stack);
      }
    }
    return found;
  }

  /// Whether another accepted decision of the cohort ran at some time between
  /// [decision] and its last check on [end], both days included.
  Future<bool> _overlaps(
    Decision decision,
    CaseRecord row,
    DateTime end,
  ) async {
    final start = jakartaDate(decision.decidedAt);
    for (final other in await _db.decisionDao.all()) {
      if (other.id == decision.id || other.choice != DecisionChoice.accept) {
        continue;
      }
      final its = await _db.caseDao.byId(other.caseId);
      if (its == null || its.cohortId != row.cohortId) continue;
      final last = (await _checks(other, await _plan(its))).last.date;
      if (!jakartaDate(other.decidedAt).isAfter(end) && !last.isBefore(start)) {
        return true;
      }
    }
    return false;
  }

  /// Adds one outcome of [action] to the counts of every cause, weighted by the
  /// posterior of the case, and returns what it wrote. A ranked case is not
  /// judged anew after a decision except to refer it, so the stored posterior is
  /// the one decided on.
  Future<Map<String, Object>> _learn(
    LearningParams learning,
    CaseRecord row,
    ActionId action,
    bool recovered,
  ) async {
    final causes = assessmentFromJson(jsonDecode(row.posteriorJson!)).causes;
    final utility = (await _content<UtilityContent>(
      ParamKind.utility,
      row,
    )).utility;
    final stored = {
      for (final c in await _db.learningCountDao.all())
        if (c.actionId == action) c.causeId: c,
    };
    final written = <String, Object>{};
    for (final MapEntry(key: cause, value: pi) in causes.entries) {
      final old = stored[cause];
      final next = addOutcome(
        old == null
            ? priorCounts(learning, utility.deltaH[action]?[cause] ?? 0)
            : (alpha: old.alpha, beta: old.beta),
        pi,
        recovered: recovered,
      );
      final changes = LearningCountsCompanion(
        farmId: Value(farmId),
        actionId: Value(action),
        causeId: Value(cause),
        alpha: Value(next.alpha),
        beta: Value(next.beta),
      );
      if (old == null) {
        await _db.learningCountDao.add(changes);
      } else {
        await _db.learningCountDao.edit(old.id, changes);
      }
      written[cause.code] = [next.alpha, next.beta];
    }
    return written;
  }

  /// A referral is never taken back, and the screens send the whole cohort to
  /// the vet. Signs that cannot be read count as reported.
  Future<bool> _sentToVet(String cohortId) async {
    for (final c in await _db.caseDao.all()) {
      if (c.cohortId != cohortId) continue;
      if (c.status == CaseStatus.referred || redFlagReported(c.signsJson)) {
        return true;
      }
    }
    return false;
  }

  Future<Decision?> _decision(String caseId) async =>
      (await (_db.decisionDao.selectLive()
                ..where((t) => t.caseId.equals(caseId)))
              .get())
          .firstOrNull;

  Future<List<Check>> _checks(Decision decision, PlanParams plan) async {
    final written = {
      for (final o in await _db.outcomeDao.all())
        if (o.decisionId == decision.id) o.checkDay: o,
    };
    final start = jakartaDate(decision.decidedAt);
    return [
      for (final day in [plan.checkDayFirst, plan.checkDayLast])
        (day: day, date: start.add(Duration(days: day)), outcome: written[day]),
    ];
  }

  Future<Map<DateTime, CheckDay>> _days(String cohortId) async => {
    for (final d in await _db.indicatorDao.forCohort(cohortId))
      d.date: (hdp: d.hdp, hdp7: d.hdp7, residual: d.residual),
  };

  Future<PlanParams> _plan(CaseRecord row) async =>
      (await _content<PlanContent>(ParamKind.plan, row)).plan;

  /// The parameters of [kind] a case was judged with.
  Future<T> _content<T extends ParamContent>(
    ParamKind kind,
    CaseRecord row,
  ) async {
    final number = paramVersions(row.paramVersion)[kind];
    final found = number == null ? null : await _store.version(kind, number);
    if (found == null) throw StateError('no ${kind.code} params of ${row.id}');
    return found.content as T;
  }

  Future<(LearningParams, String)> _learning() async {
    final active = await _store.active(ParamKind.learning);
    if (active == null) throw StateError('no active learning params');
    return (
      (active.content as LearningContent).learning,
      'learning:${active.row.version}',
    );
  }
}
