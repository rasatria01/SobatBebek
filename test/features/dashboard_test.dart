// O-03 dashboard (T1-12 · P1, M1): gaps, comparison lines and empty states.
import 'package:drift/native.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/dashboard/providers.dart';
import 'package:sobat_bebek/features/dashboard/trend_chart.dart';

import '../support/dashboard_seed.dart';
import '../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;

  Future<void> seed({bool estimate = true}) async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, estimate ? estimateParams() : diskParams());
  }

  Future<void> open(
    WidgetTester tester, {
    bool estimate = true,
    String cohort = 'Kandang A',
  }) async {
    usePhone(tester);
    await pumpRecordApp(
      tester,
      db,
      params: estimate ? estimateParams() : diskParams(),
    );
    await tester.tap(find.byTooltip(l10n.dashboardTitle));
    await tester.pumpAndSettle();
    await tapText(tester, cohort);
  }

  /// The charts, % bertelur first.
  List<LineChartData> charts(WidgetTester tester) => [
    for (final c in tester.widgetList<LineChart>(find.byType(LineChart)))
      c.data,
  ];

  test('P1 O-03 a day without a value is a break in the line, never 0', () {
    expect(spotsOf([70, null, null, 0, 50]), [
      const FlSpot(0, 70),
      FlSpot.nullSpot,
      FlSpot.nullSpot,
      const FlSpot(3, 0), // an observed zero stays a zero
      const FlSpot(4, 50),
    ]);
  });

  test('P1 O-03 every calendar day is in the series, stored or not', () {
    final days = chartSeries(
      from: yesterday,
      to: today,
      rows: const [],
      curve: null,
    );
    expect(days, [
      for (final d in [yesterday, today])
        (date: d, hdp7: null, target: null, baseline: null, mort7: null),
    ]);
  });

  testWidgets('P1 O-03 unrecorded days are gaps in both charts', (
    tester,
  ) async {
    await seed();
    await seedHistory(db, store);
    await open(tester);

    final [hdp, mortality] = charts(tester);
    for (final bar in [hdp.lineBarsData.last, mortality.lineBarsData.single]) {
      expect(bar.spots, hasLength(90));
      // Days 30 to 41 have no record. A 7-day value needs 5 observed days, so
      // it is gone from day 32 and back on day 46.
      for (var d = 0; d < 90; d++) {
        final gap = d < 4 || (d >= 32 && d < 46);
        // HDP7 needs 5 records: day 4 is the first. Mortality needs the whole
        // week inside the cohort's life: day 6.
        if (bar == mortality.lineBarsData.single && (d == 4 || d == 5)) {
          continue;
        }
        expect(bar.spots[d] == FlSpot.nullSpot, gap, reason: 'day $d');
      }
    }
    expect(
      hdp.lineBarsData.last.spots.where((s) => s != FlSpot.nullSpot),
      everyElement(predicate<FlSpot>((s) => s.y > 0)),
    );
    // One numbered marker per event date.
    expect(
      [for (final line in hdp.extraLinesData.verticalLines) line.x],
      [20, 58, 74],
    );
    expect(find.textContaining(l10n.eventFeedSudden), findsOneWidget);
  });

  testWidgets('M1 O-03 uncalibrated: estimate line, no baseline, said so', (
    tester,
  ) async {
    await seed();
    await seedHistory(db, store);
    // Too much happens in this history for a calibration of its own.
    final breed = (await db.breedProfileDao.all()).single;
    await open(tester);
    expect((await db.breedProfileDao.byId(breed.id))!.calibrationK, isNull);

    expect(charts(tester).first.lineBarsData, hasLength(2));
    expect(find.text(l10n.legendTarget), findsOneWidget);
    expect(find.text(l10n.legendBaseline), findsNothing);
    expect(find.text(l10n.targetProvisional), findsOneWidget);
    expect(find.text(l10n.noBaseline), findsOneWidget);
    // The whole history is on the curve.
    expect(find.text(l10n.partlyOffCurve), findsNothing);
  });

  testWidgets('M1 O-03 calibrated: the baseline is k times the estimate', (
    tester,
  ) async {
    await seed();
    await seedHistory(db, store, k: 0.9);
    await open(tester);

    final [target, baseline, _] = charts(tester).first.lineBarsData;
    expect(baseline.spots[50].y, closeTo(0.9 * target.spots[50].y, 1e-9));
    expect(find.text(l10n.legendBaseline), findsOneWidget);
    expect(find.text(l10n.noBaseline), findsNothing);
  });

  testWidgets('M1 O-03 a placeholder curve gives no line to compare with', (
    tester,
  ) async {
    await seed(estimate: false);
    final a = await newCohort(store);
    for (var d = 1; d <= 9; d++) {
      await store.saveDay(
        a,
        DateTime.utc(2026, 3, d),
        values(eggsWhole: 60, eggsCracked: 0),
      );
    }
    await open(tester, estimate: false);

    expect(charts(tester).single.lineBarsData, hasLength(1));
    expect(find.text(l10n.noCurve), findsOneWidget);
    expect(find.text(l10n.legendTarget), findsNothing);
    expect(find.text(l10n.targetProvisional), findsNothing);
    expect(find.text(l10n.noBaseline), findsNothing);
    // No death was ever entered: unknown, so no chart of zeros.
    expect(find.text(l10n.mortEmpty(5)), findsOneWidget);
  });

  testWidgets('P1 O-03 a new cohort has no chart yet, then gets one', (
    tester,
  ) async {
    await seed();
    final a = await store.createCohort(
      name: 'Kandang Baru',
      breedId: 'umum',
      arrivalDate: today,
      ageAtArrivalWk: null,
      startCount: 50,
    );
    await open(tester, cohort: 'Kandang Baru');

    expect(find.byType(LineChart), findsNothing);
    expect(find.text(l10n.hdpEmpty(5)), findsOneWidget);
    expect(find.text(l10n.mortEmpty(5)), findsOneWidget);
    expect(find.text(l10n.ageUnknown), findsOneWidget);

    // A write while the screen is open reaches it.
    await store.addEvent(cohortId: a, date: today, type: EventType.other);
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.eventOther), findsOneWidget);
  });

  testWidgets('P1 O-03 the flock figure is shown with the age of each cohort', (
    tester,
  ) async {
    await seed();
    await seedHistory(db, store);
    await store.createCohort(
      name: 'Kandang B',
      breedId: 'umum',
      arrivalDate: yesterday,
      ageAtArrivalWk: 18,
      startCount: 80,
    );
    usePhone(tester);
    await pumpRecordApp(tester, db, params: estimateParams());
    await tester.tap(find.byTooltip(l10n.dashboardTitle));
    await tester.pumpAndSettle();

    // All 28 days of the window have records; the empty cohort adds no birds.
    expect(find.text(l10n.flockCoverage(28, 28)), findsOneWidget);
    expect(find.textContaining(l10n.ageWeeks(42)), findsOneWidget);
    expect(find.textContaining(l10n.ageWeeks(18)), findsOneWidget);
    expect(find.textContaining(l10n.flockNotCounted), findsOneWidget);
    expect(find.textContaining(l10n.flockCohortDays(28, 28)), findsOneWidget);
  });

  testWidgets('P1 O-03 each cohort shows its own days in the flock figure', (
    tester,
  ) async {
    await seed();
    await seedHistory(db, store);
    final b = await newCohort(store, name: 'Kandang B', breed: 'umum');
    for (final d in [yesterday, today]) {
      await store.saveDay(b, d, values(eggsWhole: 10, eggsCracked: 0));
    }
    usePhone(tester);
    await pumpRecordApp(tester, db, params: estimateParams());
    await tester.tap(find.byTooltip(l10n.dashboardTitle));
    await tester.pumpAndSettle();

    expect(find.textContaining(l10n.flockCohortDays(28, 28)), findsOneWidget);
    expect(find.textContaining(l10n.flockCohortDays(2, 28)), findsOneWidget);
  });

  for (final screen in ['summary', 'cohort']) {
    testWidgets('P1 O-03 coming back on a later day rereads the $screen', (
      tester,
    ) async {
      final clock = MovingClock();
      db = AppDatabase(NativeDatabase.memory(), clock: clock);
      addTearDown(db.close);
      store = await newFarm(db, estimateParams());
      await seedHistory(db, store);
      usePhone(tester);
      await pumpRecordApp(tester, db, params: estimateParams());
      await tester.tap(find.byTooltip(l10n.dashboardTitle));
      await tester.pumpAndSettle();
      if (screen == 'cohort') await tapText(tester, 'Kandang A');
      final before = screen == 'cohort'
          ? find.text('11 Mar')
          : find.text(l10n.flockCoverage(27, 28));
      expect(before, findsNothing);

      // Nothing is written here; without "hidden" the daily run stays out.
      clock.now = clock.now.add(const Duration(days: 1));
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(before, findsWidgets);
    });
  }

  test('P1 O-03 a death is never written as 0 % mortality', () {
    expect(mortalityPercent(0), '0');
    expect(mortalityPercent(0.04), '0,04');
    expect(mortalityPercent(0.001), '<0,01');
    expect(mortalityPercent(1.5), '1,5');
  });

  testWidgets('M1 O-03 says when the curve covers only some of the ages', (
    tester,
  ) async {
    await seed();
    // 20 weeks old 29 days ago; the estimated curve starts at 22.
    final a = await store.createCohort(
      name: 'Kandang A',
      breedId: 'umum',
      arrivalDate: today.subtract(const Duration(days: 29)),
      ageAtArrivalWk: 20,
      startCount: 100,
    );
    for (var d = 0; d < 7; d++) {
      await store.saveDay(
        a,
        today.subtract(Duration(days: d)),
        values(eggsWhole: 5, eggsCracked: 0),
      );
    }
    await open(tester);

    expect(find.text(l10n.partlyOffCurve), findsOneWidget);
    expect(find.text(l10n.offCurve), findsNothing);
  });

  testWidgets('P1 O-03 without a cohort the summary says what to do', (
    tester,
  ) async {
    await seed();
    usePhone(tester);
    await pumpRecordApp(tester, db, params: estimateParams());
    await tester.tap(find.byTooltip(l10n.dashboardTitle));
    await tester.pumpAndSettle();
    expect(find.text(l10n.dashboardNoCohorts), findsOneWidget);
  });
}
