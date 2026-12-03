// O-01 on-save run (P1, M1): feeds the stored records to the daily pipeline,
// writes the indicator_daily cache and raises the early warning. Offline, no
// LLM.
//
// It runs after a write has been committed and only ever adds derived data, so
// a failure here cannot lose a record. The next run starts again from the raw
// records and catches up.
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
import '../domain/orchestrator/daily_pipeline.dart';
import '../domain/record_types.dart';
import 'converters.dart';
import 'database.dart';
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
  String cohortName,
  DateTime date,
  double? drop, // points of HDP7 lost in a week, when the drop rule holds
});

typedef _Due = ({AlertNotice notice, String payload});

const _date = LocalDateConverter();

class DailyRunner {
  DailyRunner(
    this._db, {
    required this.farmId,
    required this._notify,
    Logger? log,
  }) : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;

  /// False if the notification could not be shown.
  final Future<bool> Function(AlertNotice) _notify;
  final Logger _log;

  Future<void> _last = Future.value();

  /// Recomputes every cohort and raises what is due. Runs wait for each other,
  /// so one alert is never raised twice. Throws if the recompute fails.
  ///
  /// The queue does not span isolates: beside the background job (D-07) an
  /// alert another run has logged is skipped, and the log keeps one entry. Two
  /// runs showing it at the same moment replace one notification, silently.
  Future<void> run() {
    final next = _last.then((_) => _run());
    _last = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  Future<void> _run() async {
    final (due, version) = await _db.transaction(_recompute);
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

  Future<(List<_Due>, String)> _recompute() async {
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

    final result = runDailyPipeline(
      today: _db.clock.today(),
      cohorts: inputs,
      indicators: thresholds.indicators,
      curve: thresholds.curve,
      evidence: bn.evidence,
      alerts: alerts.alerts,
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
    for (final c in result.cohorts) {
      await _writeIndicators(c);
      final alert = c.alert;
      if (alert == null) continue;
      final i = c.days.indexWhere((d) => d.date == alert.date);
      final day = c.days[i], status = c.statuses[i];
      due.add((
        notice: (
          cohortId: c.id,
          cohortName: cohorts[c.id]!.name,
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
          'evidence': _evidenceJson(alert.evidence),
        }),
      ));
    }
    return (due, version);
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

Map<String, Object?> _evidenceJson(EvidenceSet e) => {
  for (final (name, value) in [
    ('e1', e.e1),
    ('e2', e.e2),
    ('e3', e.e3),
    ('e4', e.e4),
    ('e5', e.e5),
    ('e6', e.e6),
    ('e7', e.e7),
    ('e8', e.e8),
    ('e9', e.e9),
  ])
    name: {'abnormal': value.abnormal, 'inputs': value.inputs},
};
