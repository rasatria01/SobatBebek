// O-03 dashboard data (P1, M1): reads the stored indicators and events. Nothing
// is recomputed or filled in here; a value that is missing stays null.
import 'dart:convert';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/record_store.dart';
import '../../domain/curve/curve.dart';
import '../../domain/indicators/flock.dart';
import '../record/providers.dart';

/// How far back the charts go.
const chartDays = 90;

/// One calendar day of a cohort chart; percentages.
typedef ChartDay = ({
  DateTime date,
  double? hdp7,
  double? target, // T(age) of the estimated curve
  double? baseline, // k * T(age), once calibrated
  double? mort7,
});

/// Why a chart has no line to compare with.
enum NoTarget { noCurve, noAge, offCurve }

typedef CohortChart = ({
  CohortSummary summary,
  List<ChartDay> days, // every calendar day shown, oldest first
  List<FarmEvent> events, // within [days], oldest first
  NoTarget? noTarget, // null when there is a target line
  bool partlyOffCurve, // there is one, but not for every known age shown
  int minObservedDays,
});

/// One entry per day from [from] to [to]; a day without a stored row, or a
/// column without a value, is null. [curve] is null when there is none to show.
List<ChartDay> chartSeries({
  required DateTime from,
  required DateTime to,
  required Iterable<IndicatorDay> rows,
  required BreedCurve? curve,
}) {
  final byDate = {for (final r in rows) r.date: r};
  return [
    for (var d = from; !d.isAfter(to); d = d.add(const Duration(days: 1)))
      () {
        final r = byDate[d];
        final mort = r?.mort7;
        return (
          date: d,
          hdp7: r?.hdp7,
          target: curve?.targetAt(r?.ageWk),
          baseline: curve == null ? null : r?.expected,
          mort7: mort == null ? null : mort * 100,
        );
      }(),
  ];
}

/// Reads again after any write here, including the daily run that follows a
/// save, and on coming back: the day may have changed, and writes of the
/// background job (D-07) are on another connection, so they are not announced.
void _keepFresh(Ref ref, AppDatabase db) {
  final sub = db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          db.cohorts,
          db.dailyRecords,
          db.events,
          db.indicatorDays,
          db.breedProfiles,
        ]),
      )
      .listen((_) => ref.invalidateSelf());
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    sub.cancel();
    lifecycle.dispose();
  });
}

final cohortChartProvider = FutureProvider.autoDispose
    .family<CohortChart, String>((ref, cohortId) async {
      final db = ref.watch(databaseProvider);
      _keepFresh(ref, db);
      final store = await ref.watch(recordStoreProvider.future);
      final summary = (await store.summaries()).firstWhere(
        (s) => s.cohort.id == cohortId,
      );
      final cohort = summary.cohort;
      var to = store.lastDay(cohort);
      // The phone's clock may have been set back to before the arrival.
      if (to.isBefore(cohort.arrivalDate)) to = cohort.arrivalDate;
      var from = to.subtract(const Duration(days: chartDays - 1));
      if (from.isBefore(cohort.arrivalDate)) from = cohort.arrivalDate;

      final breedId = cohort.breedProfileId;
      final breed = breedId == null
          ? null
          : await db.breedProfileDao.byId(breedId);
      var curve = breed == null
          ? null
          : BreedCurve.fromJson(jsonDecode(breed.curveJson));
      if (curve?.isPlaceholder ?? false) curve = null;

      final rows = await db.indicatorDao.forCohort(
        cohortId,
        from: from,
        to: to,
      );
      final days = chartSeries(from: from, to: to, rows: rows, curve: curve);
      final noTarget = curve == null
          ? NoTarget.noCurve
          : cohort.ageAtArrivalWk == null
          ? NoTarget.noAge
          : days.every((d) => d.target == null)
          ? NoTarget.offCurve
          : null;
      return (
        summary: summary,
        days: days,
        events: [
          for (final e in await store.events(cohortId))
            if (!e.date.isBefore(from) && !e.date.isAfter(to)) e,
        ],
        noTarget: noTarget,
        partlyOffCurve:
            noTarget == null &&
            rows.any(
              (r) => r.ageWk != null && curve!.targetAt(r.ageWk) == null,
            ),
        minObservedDays: (await store.thresholds()).indicators.minObservedDays,
      );
    });

typedef FlockCohort = ({
  CohortSummary summary,
  int observedDays, // its own in the window; 0 leaves it out of the figure
});

typedef Flock = ({
  FlockHdp hdp,
  List<FlockCohort> cohorts, // the open ones
  int minObservedDays,
});

final flockProvider = FutureProvider.autoDispose<Flock>((ref) async {
  final db = ref.watch(databaseProvider);
  _keepFresh(ref, db);
  final store = await ref.watch(recordStoreProvider.future);
  final params = (await store.thresholds()).indicators;
  final today = store.today;
  final all = <FlockDay>[];
  final cohorts = <FlockCohort>[];
  for (final s in await store.summaries()) {
    if (s.cohort.closedAt != null) continue;
    final days = [
      for (final r in await db.dailyRecordDao.forCohort(s.cohort.id))
        (
          date: r.date,
          liveStart: r.liveStart,
          eggsWhole: r.eggsWhole,
          eggsCracked: r.eggsCracked,
        ),
    ];
    all.addAll(days);
    final own = flockHdp(days: days, through: today, params: params);
    cohorts.add((summary: s, observedDays: own.observedDays));
  }
  return (
    hdp: flockHdp(days: all, through: today, params: params),
    cohorts: cohorts,
    minObservedDays: params.minObservedDays,
  );
});
