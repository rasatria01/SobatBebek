// O-03 dashboard at 360 dp (T1-12 · P1, M1). Per operating system, as the entry
// screens; see record_golden_test.dart.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';

import '../support/dashboard_seed.dart';
import '../support/record_app.dart';
import 'tolerant_comparator.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;

  Future<void> seed() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, estimateParams());
  }

  /// Opens the summary on a 360 dp wide screen, [height] high.
  Future<void> start(WidgetTester tester, double height) async {
    useTolerantGoldens('dashboard_golden_test.dart');
    usePhone(tester);
    tester.view.physicalSize = Size(360, height);
    await pumpRecordApp(tester, db, params: estimateParams());
    await tester.tap(find.byTooltip(l10n.dashboardTitle));
    await tester.pumpAndSettle();
  }

  Future<void> matches(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/${Platform.operatingSystem}/$name.png'),
  );

  Future<void> seedTwo() async {
    await seed();
    await seedHistory(db, store, k: 0.9);
    await store.createCohort(
      name: 'Kandang B',
      breedId: 'umum',
      arrivalDate: yesterday,
      ageAtArrivalWk: 18,
      startCount: 80,
    );
  }

  testWidgets('P1 O-03 flock summary with age mix', (tester) async {
    await seedTwo();
    await start(tester, 800);
    await matches('dashboard_360');
  });

  testWidgets('M1 O-03 cohort charts with gaps and events', (tester) async {
    await seedTwo();
    await start(tester, 1240);
    await tapText(tester, 'Kandang A');
    await matches('cohort_dashboard_360');
  });

  testWidgets('P1 O-03 new cohort', (tester) async {
    await seedTwo();
    await start(tester, 800);
    await tapText(tester, 'Kandang B');
    await matches('cohort_dashboard_new_360');
  });
}
