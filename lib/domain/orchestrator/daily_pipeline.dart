// O-01 daily pipeline (P1, M1): indicators, calibration, status and the early
// warning for every cohort of the farm, from the raw records alone.
//
// Every run starts again from arrival (z depends on all earlier days), so a
// change to an old record reaches every later day.
//
// A breed curve marked as a placeholder is never used: no k, no baseline, no
// distance below target. Only the sudden ΔHDP7 drop, which compares the cohort
// with itself, can then say turun.

import '../curve/calibration.dart';
import '../curve/curve.dart';
import '../curve/status.dart';
import '../evidence/evidence.dart';
import '../evidence/params.dart';
import '../indicators/indicators.dart';
import '../record_types.dart';

/// The contents of alerts_v*.json.
class AlertParams {
  const AlertParams({
    required this.maxAgeDays,
    required this.maxGapDays,
    required this.minCleanWeeks,
  });

  factory AlertParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'alert_max_age_days': final int age,
          'drop_max_gap_days': final int gap,
          'calibration_min_clean_weeks': final int weeks,
        }
        when age >= 0 && gap >= 1 && weeks >= 1) {
      return AlertParams(
        maxAgeDays: age,
        maxGapDays: gap,
        minCleanWeeks: weeks,
      );
    }
    throw const FormatException(
      'alerts: needs alert_max_age_days >= 0, drop_max_gap_days >= 1 and '
      'calibration_min_clean_weeks >= 1',
    );
  }

  /// A drop on a day older than this many days before today raises no alert, so
  /// imported or corrected history stays quiet.
  final int maxAgeDays;

  /// Egg counts further apart than this many days do not belong to one drop.
  final int maxGapDays;

  /// Clean weeks, pooled over a breed's cohorts, before k is fitted.
  final int minCleanWeeks;
}

typedef PipelineCohort = ({
  String id,
  CohortInput cohort,
  List<DayInput> records,
  List<EventInput> events, // the cohort's own and the farm-wide ones
  String? breedId, // cohorts with the same one share k
  BreedCurve? curve,
  double? k, // the stored one; null until fitted
  Set<DateTime> alerted, // dates of the alerts already raised
});

typedef DropAlert = ({
  DateTime date,
  bool sudden, // the ΔHDP7 rule holds; else only the distance below baseline
  EvidenceSet evidence,
});

typedef CohortResult = ({
  String id,
  List<DayIndicators> days,
  List<DayStatus> statuses, // one per entry of days
  DropAlert? alert, // one that is due and not raised yet
  DropAlert? newCase, // a drop that has no case yet (R3)
});

typedef PipelineResult = ({
  List<CohortResult> cohorts,
  Map<String, double> fitted, // k fitted in this run, by breed id
});

/// Runs every cohort of the farm up to [today], closed ones included.
///
/// k is fitted once per breed, the first time enough clean weeks exist, and is
/// kept from then on, so that a later decline cannot become the new normal. A
/// week counts only once the whole clean window after it has passed.
///
/// [weather] is the farm's, one entry per day (D-05).
///
/// [cased] holds the alert days of the cases of each cohort id. A drop gets one
/// case, on the same terms as it gets one alert, but counted apart: a case does
/// not wait for the notification.
PipelineResult runDailyPipeline({
  required DateTime today,
  required List<PipelineCohort> cohorts,
  required IndicatorParams indicators,
  required CurveParams curve,
  required EvidenceParams evidence,
  required AlertParams alerts,
  Map<String, Set<DateTime>> cased = const {},
  List<WeatherInput>? weather,
}) {
  final days = {
    for (final c in cohorts)
      c.id: computeIndicators(
        cohort: c.cohort,
        records: c.records,
        through: today,
        params: indicators,
      ),
  };

  final ripe = today.subtract(Duration(days: curve.cleanWindowDays));
  final weeks = <String, List<CalibrationWeek>>{};
  for (final c in cohorts) {
    final breed = c.breedId, target = _usable(c.curve);
    if (breed == null || target == null || c.k != null) continue;
    (weeks[breed] ??= []).addAll(
      calibrateCohort(
        days: days[c.id]!,
        curve: target,
        eventDates: [for (final e in c.events) e.date],
        alertDates: c.alerted,
        params: curve,
      ).weeks.where((w) => !w.end.isAfter(ripe)),
    );
  }
  final fitted = <String, double>{};
  for (final MapEntry(key: breed, value: found) in weeks.entries) {
    if (found.where((w) => w.excluded == null).length < alerts.minCleanWeeks) {
      continue;
    }
    if (fitK(found) case final k?) fitted[breed] = k;
  }

  final statuses = {
    for (final c in cohorts)
      c.id: _statuses(
        days[c.id]!,
        _usable(c.curve),
        c.k ?? fitted[c.breedId],
        curve,
      ),
  };

  DropAlert? drop(PipelineCohort c, Set<DateTime> done) {
    // Nothing is left to act on in a closed cohort.
    if (c.cohort.closedDate != null) return null;
    final date = dueAlert(
      days: days[c.id]!,
      statuses: statuses[c.id]!,
      alerted: done,
      notBefore: today.subtract(Duration(days: alerts.maxAgeDays)),
      maxGapDays: alerts.maxGapDays,
    );
    if (date == null) return null;
    final day = days[c.id]!.firstWhere((d) => d.date == date);
    return (
      date: date,
      sudden: isSuddenDrop(day.dHdp7, curve),
      evidence: computeEvidence(
        date: date,
        days: days[c.id]!,
        statuses: statuses[c.id]!,
        farmCohorts: days.values,
        events: c.events,
        params: evidence,
        weather: weather,
      ),
    );
  }

  return (
    cohorts: [
      for (final c in cohorts)
        (
          id: c.id,
          days: days[c.id]!,
          statuses: statuses[c.id]!,
          alert: drop(c, c.alerted),
          newCase: drop(c, cased[c.id] ?? const {}),
        ),
    ],
    fitted: fitted,
  );
}

/// The date to raise an alert for, or null.
///
/// A drop starts on a turun day. It lasts until a day shows it is over: normal
/// with production no longer below a week earlier (ΔHDP7 >= 0, or unknown), or,
/// where no status can be given, ΔHDP7 >= 0. Waspada never ends it. Days
/// without an egg count neither start nor end it, so turun, gap, turun is one
/// drop, unless the egg counts are more than [maxGapDays] apart. Each drop is
/// alerted at most once: not if a date in [alerted] falls inside it. The date
/// returned is the latest turun day of the latest drop that has one on or after
/// [notBefore].
DateTime? dueAlert({
  required List<DayIndicators> days,
  required List<DayStatus> statuses,
  required Set<DateTime> alerted,
  required DateTime notBefore,
  required int maxGapDays,
}) {
  DateTime? due, recent; // recent: of the drop being walked
  DateTime? counted; // the last day with an egg count
  var dropping = false, raised = false;
  void end() {
    if (dropping && recent != null) due = raised ? null : recent;
    dropping = false;
    raised = false;
    recent = null;
  }

  for (var i = 0; i < days.length; i++) {
    final day = days[i];
    final observed = day.hdp != null;
    if (observed) {
      if (counted != null && day.date.difference(counted).inDays > maxGapDays) {
        end();
      }
      counted = day.date;
    }
    if (alerted.contains(day.date)) raised = true;
    if (!observed) continue;
    final status = statuses[i].status, change = day.dHdp7;
    if (status == CohortStatus.turun) {
      dropping = true;
      if (!day.date.isBefore(notBefore)) recent = day.date;
    } else if (!dropping ||
        switch (status) {
          CohortStatus.normal => change == null || change >= 0,
          null => change != null && change >= 0,
          _ => false,
        }) {
      // With no drop open, an alert remembered for a corrected day is stale.
      end();
    }
  }
  end();
  return due;
}

BreedCurve? _usable(BreedCurve? curve) =>
    curve == null || curve.isPlaceholder ? null : curve;

List<DayStatus> _statuses(
  List<DayIndicators> days,
  BreedCurve? target,
  double? k,
  CurveParams params,
) => target != null
    ? computeStatus(days: days, curve: target, k: k, params: params)
    : [
        for (final d in days)
          (
            date: d.date,
            target: null,
            expected: null,
            residual: null,
            ewma: null,
            status: statusFor(ewma: null, dHdp7: d.dHdp7, params: params),
          ),
      ];
