// O-01 on-save run (P1, M1): feeds the stored records to the daily pipeline,
// writes the indicator_daily cache and raises the early warning. Offline, no
// LLM.
//
// It runs after a write has been committed and only ever adds derived data, so
// a failure here cannot lose a record. The next run starts again from the raw
// records and catches up.
//
// Each drop, and each day of sudden deaths, also opens a case (R3). That is kept
// apart from the warning: a case that cannot be opened or assessed never holds a
// warning back. A referred case (R4) gets a warning of its own, remembered the
// same way.
//
// The same run writes the checks of the farmer's decisions that are due (O-05).
//
// An alert is remembered as an audit_log entry whose ref_id names the cohort
// and the day, written once the notification has been handed to the phone. One
// that could not be shown is tried again on the next run.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../core/logger.dart';
import '../domain/curve/curve.dart';
import '../domain/evidence/evidence.dart';
import '../domain/evidence/extraction.dart';
import '../domain/evidence/weather.dart';
import '../domain/orchestrator/case_pipeline.dart';
import '../domain/orchestrator/daily_pipeline.dart';
import '../domain/orchestrator/planner.dart';
import '../domain/orchestrator/question_pipeline.dart' show RecordsReading;
import '../domain/photo/photo_signs.dart';
import '../domain/reasoning/referral.dart';
import '../domain/record_types.dart';
import '../domain/safety/blocklist.dart';
import '../weather/weather_service.dart' show weatherRow;
import 'case_service.dart';
import 'converters.dart';
import 'database.dart';
import 'decision_service.dart';
import 'params/param_content.dart';
import 'params/param_store.dart';
import 'record_store.dart';

/// An early warning was raised; ref_id is "cohort id/YYYY-MM-DD".
const earlyWarningKind = 'early_warning';

/// k was fitted; ref_id is the breed_profile row.
const calibrationKind = 'calibration';

/// What a notification says is made from this.
typedef AlertNotice = ({
  String cohortId,
  String? cohortName, // null for a name that may not be shown
  DateTime date,
  double? drop, // points of HDP7 lost in a week, when the drop rule holds
});

/// What a referral warning (R4) says is made from this. It carries no advice
/// but to reach a vet.
typedef ReferralNotice = ({
  String caseId,
  String cohortId,
  String? cohortName, // null for a name that may not be shown
  bool sameDay, // also contact Puskeswan or Dinas Peternakan today
});

typedef _Due = ({AlertNotice notice, String payload});

typedef _EvidenceAt = EvidenceSet Function(
  String cohortId,
  DateTime date, {
  Set<Symptom> symptoms,
  bool? saysSuddenChange,
  List<SeenSign> visual,
});

typedef _Run = ({
  List<_Due> due,
  List<NewCase> cases,
  _EvidenceAt evidenceAt,
  String version,
  int maxAgeDays,
});

const _date = LocalDateConverter();

class DailyRunner {
  DailyRunner(
    this._db, {
    required this.farmId,
    required this._notify,
    this.blocklist,
    this.refer,
    Logger? log,
  }) : _log = log ?? Logger();

  /// For the action catalog of the cases (R3). Without it they stay unassessed.
  final Blocklist? blocklist;

  final AppDatabase _db;
  final String farmId;

  /// False if the notification could not be shown.
  final Future<bool> Function(AlertNotice) _notify;

  /// As for a drop warning, for a referral; null raises none.
  final Future<bool> Function(ReferralNotice)? refer;
  final Logger _log;

  Future<void> _last = Future.value();

  /// Recomputes every cohort and raises what is due. Runs wait for each other,
  /// so one alert is never raised twice. Throws if the recompute fails.
  ///
  /// The queue does not span isolates: beside the background job (D-07) an
  /// alert another run has logged is skipped, and the log keeps one entry. Two
  /// runs showing it at the same moment replace one notification, silently.
  Future<void> run() => _queued(_run);

  /// Runs, then opens and assesses the case of a question about a cohort
  /// (O-02), with what the message said and what was said before. The evidence
  /// is that of the latest day with an egg count, if it is recent enough for an
  /// alert, else of today.
  Future<String> openForQuestion(
    String cohortId, {
    Set<Symptom> symptoms = const {},
    bool? saysSuddenChange,
    List<SeenSign> visual = const [],
  }) => _queued(() async {
    await _run();
    final now = await _asked(cohortId, symptoms, saysSuddenChange, visual);
    final service = _cases();
    final id = await service.openFromQuestion(
      cohortId: cohortId,
      date: now.counted,
      evidence: now.evidence,
      paramVersion: now.version,
    );
    await service.advance();
    await _raiseReferrals();
    return id;
  });

  /// What the records of a cohort say now (O-02), beside what the farmer says
  /// in a message and said before.
  Future<RecordsReading> readingFor(
    String cohortId, {
    Set<Symptom> symptoms = const {},
    bool? saysSuddenChange,
    List<SeenSign> visual = const [],
  }) => _queued(() async {
    final now = await _asked(cohortId, symptoms, saysSuddenChange, visual);
    if (now.counted == null) return RecordsReading.missing;
    final e = now.evidence;
    // No drop: the week's change is known and not one, no warning stands, and
    // production is not below the target. A cohort without a baseline yet has
    // no "normal" status, so the change alone says it.
    if (e.e1.abnormal == true ||
        e.e1.inputs['d_hdp7'] == null ||
        e.e1.inputs['status'] == CohortStatus.waspada.code ||
        e.e2.abnormal == true) {
      return RecordsReading.dropping;
    }
    return e.e7.abnormal == true ||
            e.e8.abnormal == true ||
            e.e9.abnormal == true ||
            now.said.answers.any((a) => a.abnormal == true)
        ? RecordsReading.steadyButReported
        : RecordsReading.quiet;
  });

  Future<({DateTime? counted, EvidenceSet evidence, String version, Said said})>
  _asked(
    String cohortId,
    Set<Symptom> symptoms,
    bool? saysSuddenChange,
    List<SeenSign> visual,
  ) async {
    final run = await _db.transaction(_recompute);
    final today = _db.clock.today();
    final since = today.subtract(Duration(days: run.maxAgeDays));
    DateTime? counted;
    for (final r in await _db.dailyRecordDao.forCohort(cohortId)) {
      if (r.eggsWhole != null &&
          !r.date.isBefore(since) &&
          !r.date.isAfter(today) &&
          (counted == null || r.date.isAfter(counted))) {
        counted = r.date;
      }
    }
    final said = await _cases().said(cohortId);
    return (
      counted: counted,
      evidence: run.evidenceAt(
        cohortId,
        counted ?? today,
        symptoms: {...symptoms, ...said.symptoms},
        saysSuddenChange: saysSuddenChange ?? said.suddenChange,
        visual: mergeSeen(said.visual, visual),
      ),
      version: run.version,
      said: said,
    );
  }

  Future<T> _queued<T>(Future<T> Function() action) {
    final next = _last.then((_) => action());
    _last = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  CaseService _cases() =>
      CaseService(_db, farmId: farmId, blocklist: blocklist, log: _log);

  Future<void> _run() async {
    final (:due, :cases, :evidenceAt, :version, maxAgeDays: _) = await _db
        .transaction(_recompute);
    // Before the warnings, so that a case is there when one is tapped.
    await _runCases(cases, evidenceAt, version);
    // After the cases have taken in what could refer them.
    await _checkOutcomes();
    await _raiseReferrals();
    for (final alert in due) {
      try {
        final refId =
            '${alert.notice.cohortId}/${_date.toSql(alert.notice.date)}';
        if (await _db.auditLogDao.has(earlyWarningKind, refId)) continue;
        if (!await _notify(alert.notice)) continue;
        await AuditLogWriter(_db).appendOnce(
          farmId: farmId,
          kind: earlyWarningKind,
          refId: refId,
          paramVersion: version,
          payload: alert.payload,
        );
      } catch (error, stack) {
        _log.error('early warning not raised', error, stack);
      }
    }
  }

  Future<void> _runCases(
    List<NewCase> found,
    _EvidenceAt evidenceAt,
    String version,
  ) async {
    final service = _cases();
    for (final one in found) {
      try {
        await service.openFromAlert(one);
      } catch (error, stack) {
        _log.error('case not opened', error, stack);
      }
    }
    try {
      for (final (:cohortId, :date) in await service.uncoveredDeaths()) {
        await service.openFromDeaths(
          cohortId: cohortId,
          date: date,
          evidence: evidenceAt(cohortId, date),
          paramVersion: version,
        );
      }
    } catch (error, stack) {
      _log.error('sudden deaths not checked', error, stack);
    }
    try {
      await service.advance();
    } catch (error, stack) {
      _log.error('cases not advanced', error, stack);
    }
  }

  /// O-05: the day 7 and day 14 checks of the farmer's decisions.
  Future<void> _checkOutcomes() async {
    try {
      await DecisionService(_db, farmId: farmId, log: _log).checkOutcomes();
    } catch (error, stack) {
      _log.error('outcomes not checked', error, stack);
    }
  }

  /// Warns of every referral not warned of yet, and once more when it comes to
  /// need the same-day contact. One that cannot be shown is tried again.
  Future<void> _raiseReferrals() async {
    final send = refer;
    if (send == null) return;
    try {
      for (final referral in await _db.referralDao.all()) {
        try {
          final row = await _db.caseDao.byId(referral.caseId);
          if (row == null || row.status == CaseStatus.closed) continue;
          final rules = (jsonDecode(referral.ruleIds) as List).cast<String>();
          final sameDay = rules.contains(ReferralRule.suddenDeaths.code);
          final refId = sameDay ? '${row.id}/same_day' : row.id;
          if (await _db.auditLogDao.has(referralNoticeKind, refId)) continue;
          final name = (await _db.cohortDao.byId(row.cohortId))?.name;
          final shown = await send((
            caseId: row.id,
            cohortId: row.cohortId,
            cohortName: shownCohortName(name, blocklist),
            sameDay: sameDay,
          ));
          if (!shown) continue;
          await AuditLogWriter(_db).appendOnce(
            farmId: farmId,
            kind: referralNoticeKind,
            refId: refId,
            paramVersion: row.paramVersion,
            payload: jsonEncode({'case_id': row.id, 'rules': rules}),
          );
        } catch (error, stack) {
          _log.error('referral warning not raised', error, stack);
        }
      }
    } catch (error, stack) {
      _log.error('referrals not read', error, stack);
    }
  }

  Future<_Run> _recompute() async {
    final store = ParamStore(_db, farmId: farmId);
    final versions = <String>[];
    Future<T> params<T extends ParamContent>(ParamKind kind) async {
      final active = await store.active(kind);
      if (active == null) throw StateError('no active ${kind.code} params');
      versions.add('${kind.code}:${active.row.version}');
      return active.content as T;
    }

    final alerts = await params<AlertsContent>(ParamKind.alerts);
    final bn = await params<BnContent>(ParamKind.bn);
    final thresholds = await params<ThresholdsContent>(ParamKind.thresholds);
    final version = versions.join(',');

    final alerted = <String, Set<DateTime>>{};
    for (final e in await _db.auditLogDao.ofKind(earlyWarningKind)) {
      final [cohortId, date] = e.refId!.split('/');
      (alerted[cohortId] ??= {}).add(_date.fromSql(date));
    }
    final breeds = {for (final b in await _db.breedProfileDao.all()) b.id: b};
    final cohorts = {for (final c in await _db.cohortDao.all()) c.id: c};
    final inputs = <PipelineCohort>[];
    for (final c in cohorts.values) {
      final breed = breeds[c.breedProfileId];
      final closed = c.closedAt;
      inputs.add((
        id: c.id,
        cohort: (
          arrivalDate: c.arrivalDate,
          ageAtArrivalWk: c.ageAtArrivalWk,
          startCount: c.startCount,
          closedDate: closed == null ? null : jakartaDate(closed),
        ),
        records: [
          for (final r in await _db.dailyRecordDao.forCohort(c.id)) dayInput(r),
        ],
        events: [
          for (final e in await _db.eventDao.forCohort(c.id))
            (date: e.date, type: e.type),
        ],
        breedId: breed?.id,
        curve: breed == null
            ? null
            : BreedCurve.fromJson(jsonDecode(breed.curveJson)),
        k: breed?.calibrationK,
        alerted: alerted[c.id] ?? const {},
      ));
    }

    final cased = <String, Set<DateTime>>{};
    for (final c in await _db.caseDao.all()) {
      // A question's case takes no day from an alert.
      if (c.trigger == CaseTrigger.question) continue;
      if (c.alertDate case final date?) (cased[c.cohortId] ??= {}).add(date);
    }

    // D-05, for E6: what has been fetched; a day without a row is unobserved.
    final weather = mergeWeather((await _db.weatherDao.all()).map(weatherRow));

    final today = _db.clock.today();
    final result = runDailyPipeline(
      today: today,
      cohorts: inputs,
      indicators: thresholds.indicators,
      curve: thresholds.curve,
      evidence: bn.evidence,
      alerts: alerts.alerts,
      cased: cased,
      weather: weather,
    );

    for (final MapEntry(key: breedId, value: k) in result.fitted.entries) {
      await _db.breedProfileDao.edit(
        breedId,
        BreedProfilesCompanion(calibrationK: Value(k)),
      );
      await AuditLogWriter(_db).append(
        farmId: farmId,
        kind: calibrationKind,
        refId: breedId,
        paramVersion: version,
        payload: jsonEncode({'breed_profile_id': breedId, 'k': k}),
      );
    }

    final due = <_Due>[];
    final found = <NewCase>[];
    for (final c in result.cohorts) {
      await _writeIndicators(c);
      if (c.newCase case final drop?) {
        found.add((
          cohortId: c.id,
          date: drop.date,
          evidence: drop.evidence,
          days: c.days,
          statuses: c.statuses,
          notBefore: today.subtract(Duration(days: alerts.alerts.maxAgeDays)),
          maxGapDays: alerts.alerts.maxGapDays,
          paramVersion: version,
        ));
      }
      final alert = c.alert;
      if (alert == null) continue;
      final i = c.days.indexWhere((d) => d.date == alert.date);
      final day = c.days[i], status = c.statuses[i];
      due.add((
        notice: (
          cohortId: c.id,
          cohortName: shownCohortName(cohorts[c.id]!.name, blocklist),
          date: alert.date,
          drop: alert.sudden ? -day.dHdp7! : null,
        ),
        payload: jsonEncode({
          'cohort_id': c.id,
          'date': _date.toSql(alert.date),
          'hdp7': day.hdp7,
          'd_hdp7': day.dHdp7,
          'expected': status.expected,
          'ewma': status.ewma,
          'status': status.status?.code,
          'evidence': evidenceJson(alert.evidence),
        }),
      ));
    }
    EvidenceSet evidenceAt(
      String cohortId,
      DateTime date, {
      Set<Symptom> symptoms = const {},
      bool? saysSuddenChange,
      List<SeenSign> visual = const [],
    }) {
      final c = result.cohorts.firstWhere((c) => c.id == cohortId);
      return computeEvidence(
        date: date,
        days: c.days,
        statuses: c.statuses,
        farmCohorts: [for (final c in result.cohorts) c.days],
        events: inputs.firstWhere((i) => i.id == cohortId).events,
        params: bn.evidence,
        weather: weather,
        symptoms: symptoms,
        visual: visual,
        farmerSaysSuddenChange: saysSuddenChange,
      );
    }

    return (
      due: due,
      cases: found,
      evidenceAt: evidenceAt,
      version: version,
      maxAgeDays: alerts.alerts.maxAgeDays,
    );
  }

  /// Writes the days that differ from the cache, so the rows before the
  /// earliest change stay untouched.
  Future<void> _writeIndicators(CohortResult c) async {
    final stored = {
      for (final r in await _db.indicatorDao.forCohort(c.id)) r.date: r,
    };
    for (final (i, d) in c.days.indexed) {
      final s = c.statuses[i];
      final old = stored.remove(d.date);
      if (old != null &&
          (
                old.hdp,
                old.hdp7,
                old.dHdp7,
                old.crackPct7,
                old.feedG,
                old.mort7,
                old.ageWk,
                old.expected,
                old.residual,
                old.ewma,
                old.status,
              ) ==
              (
                d.hdp,
                d.hdp7,
                d.dHdp7,
                d.crackPct7,
                d.feedG,
                d.mort7,
                d.ageWk,
                s.expected,
                s.residual,
                s.ewma,
                s.status,
              )) {
        continue;
      }
      await _db.indicatorDao.save(
        IndicatorDaysCompanion(
          farmId: Value(farmId),
          cohortId: Value(c.id),
          date: Value(d.date),
          hdp: Value(d.hdp),
          hdp7: Value(d.hdp7),
          dHdp7: Value(d.dHdp7),
          crackPct7: Value(d.crackPct7),
          feedG: Value(d.feedG),
          mort7: Value(d.mort7),
          ageWk: Value(d.ageWk),
          expected: Value(s.expected),
          residual: Value(s.residual),
          ewma: Value(s.ewma),
          status: Value(s.status),
        ),
      );
    }
    // Days that no longer exist, such as after the phone's date was set back.
    for (final r in stored.values) {
      await _db.indicatorDao.softDelete(r.id);
    }
  }
}
