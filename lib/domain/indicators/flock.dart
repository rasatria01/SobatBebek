// P1 flock indicator (O-03, G2): % bertelur of several cohorts together over the
// last 4 weeks. It depends on how old the cohorts are, so it is only shown next
// to their ages. NULL means unobserved, never 0.

import 'indicators.dart';

/// The days of the G2 window; part of the metric definition, like HDP7's 7.
const flockWindowDays = 28;

/// One cohort on one day.
typedef FlockDay = ({
  DateTime date,
  int liveStart,
  int? eggsWhole,
  int? eggsCracked,
});

typedef FlockHdp = ({
  double? hdp, // %
  int observedDays, // days of the window with eggs of at least one cohort
});

/// All eggs divided by all birds, over the cohort-days of the [windowDays] ending
/// on [through] where both egg counts and live birds exist (as for HDP7). Other
/// cohort-days add neither eggs nor birds. Null with fewer observed days than a
/// 7-day indicator needs.
FlockHdp flockHdp({
  required Iterable<FlockDay> days,
  required DateTime through,
  required IndicatorParams params,
  int windowDays = flockWindowDays,
}) {
  final from = through.subtract(Duration(days: windowDays - 1));
  final observed = <DateTime>{};
  var eggs = 0, birds = 0;
  for (final d in days) {
    final whole = d.eggsWhole, cracked = d.eggsCracked;
    if (d.date.isBefore(from) || d.date.isAfter(through)) continue;
    if (whole == null || cracked == null || d.liveStart <= 0) continue;
    observed.add(d.date);
    eggs += whole + cracked;
    birds += d.liveStart;
  }
  return (
    hdp: observed.length >= params.minObservedDays ? eggs / birds * 100 : null,
    observedDays: observed.length,
  );
}
