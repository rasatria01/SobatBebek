// M1 calibration (M-01): fits the baseline factor k on clean weeks and keeps
// the per-week data behind it for the calibration report.

import 'dart:math';

import '../indicators/indicators.dart';
import 'curve.dart';
import 'status.dart';

/// Why a week is left out of the fit; the first that applies.
enum WeekExclusion {
  unobserved, // no HDP7
  noTarget, // age unknown or off the curve, or T = 0
  nearEvent,
  nearAlert,
}

typedef CalibrationWeek = ({
  DateTime start,
  DateTime end,
  int? ageWk,
  double? hdp7, // on the week's last day, so exactly this week's records
  double? target, // T(age)
  WeekExclusion? excluded, // null for a clean week used in the fit
});

typedef CalibrationReport = ({
  List<CalibrationWeek> weeks,
  int usedWeeks,
  double? k, // null when no week is usable
  double? rmse, // points, HDP7 - k*T over the used weeks
});

/// Calibration of one cohort. [days] is the output of computeIndicators; weeks
/// are the complete 7-day blocks from arrival, so the age is constant within
/// one and no day counts twice.
///
/// A week is clean when no event and no alert falls inside it or within the
/// clean window before or after it. [eventDates] are the cohort's own and the
/// farm-wide events. [alertDates] are earlier alerts; days with a sudden ΔHDP7
/// drop count as alerts too, since they need no baseline.
CalibrationReport calibrateCohort({
  required List<DayIndicators> days,
  required BreedCurve curve,
  required Iterable<DateTime> eventDates,
  required Iterable<DateTime> alertDates,
  required CurveParams params,
}) {
  final events = eventDates.toList();
  final alerts = [
    ...alertDates,
    for (final d in days)
      if (isSuddenDrop(d.dHdp7, params)) d.date,
  ];
  final window = Duration(days: params.cleanWindowDays);

  final weeks = <CalibrationWeek>[];
  for (var i = 0; i + 7 <= days.length; i += 7) {
    final start = days[i].date;
    final last = days[i + 6];
    final from = start.subtract(window), to = last.date.add(window);
    bool near(DateTime d) => !d.isBefore(from) && !d.isAfter(to);
    final target = curve.targetAt(last.ageWk);
    weeks.add((
      start: start,
      end: last.date,
      ageWk: last.ageWk,
      hdp7: last.hdp7,
      target: target,
      excluded: last.hdp7 == null
          ? WeekExclusion.unobserved
          : target == null || target <= 0
          ? WeekExclusion.noTarget
          : events.any(near)
          ? WeekExclusion.nearEvent
          : alerts.any(near)
          ? WeekExclusion.nearAlert
          : null,
    ));
  }

  final used = weeks.where((w) => w.excluded == null).toList();
  final k = fitK(used);
  return (
    weeks: weeks,
    usedWeeks: used.length,
    k: k,
    rmse: k == null
        ? null
        : sqrt(
            used.fold(0.0, (sum, w) => sum + pow(w.hdp7! - k * w.target!, 2)) /
                used.length,
          ),
  );
}

/// Least squares of HDP7 = k * T over the clean weeks in [weeks]:
/// k = Σ(HDP7·T) / Σ(T²). Pass the weeks of several cohorts of one breed to fit
/// a shared k. Null without a clean week, or when no egg was laid in any.
double? fitK(Iterable<CalibrationWeek> weeks) {
  var cross = 0.0, square = 0.0;
  for (final w in weeks) {
    if (w.excluded != null) continue;
    cross += w.hdp7! * w.target!;
    square += w.target! * w.target!;
  }
  return square > 0 && cross > 0 ? cross / square : null;
}
