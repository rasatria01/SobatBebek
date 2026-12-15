// P1 entry screens at 360 dp (T1-08 · D-02, P-01).
// One image set per operating system: glyph edges are drawn differently.
// Update with: flutter test --update-goldens test/golden (Linux images come
// from the golden-failures artifact of a CI run).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/data/database.dart';

import '../support/record_app.dart';
import 'tolerant_comparator.dart';

void main() {
  Future<void> start(WidgetTester tester) async {
    useTolerantGoldens('record_golden_test.dart');
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final store = await newFarm(db, diskParams());
    final a = await newCohort(store);
    final b = await newCohort(store, name: 'Kandang B', count: 80);
    await newCohort(store, name: 'Kandang C', count: 120);
    await store.saveDay(a, yesterday, values(eggsWhole: 60, feedKg: 16.5));
    await store.saveDay(b, today, values(eggsWhole: 50));
    await pumpRecordApp(tester, db, params: diskParams());
  }

  Future<void> matches(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/${Platform.operatingSystem}/$name.png'),
  );

  testWidgets('P1 D-01 cohort list', (tester) async {
    await start(tester);
    await openTab(tester, l10n.navFlocks);
    await matches('cohort_list_360');
  });

  testWidgets('P1 D-3 kandang list, batches not placed yet', (tester) async {
    await start(tester);
    await matches('kandang_list_360');
  });

  testWidgets('P1 D-3 daily list with one batch written down', (tester) async {
    await start(tester);
    await openTab(tester, l10n.navDaily);
    await matches('daily_list_360');
  });

  testWidgets("P1 D-02 daily entry with yesterday's feed", (tester) async {
    await start(tester);
    await openTab(tester, l10n.navDaily);
    await tapText(tester, 'Kandang A');
    await matches('day_entry_360');
  });

  testWidgets('P1 P-01 daily entry warning', (tester) async {
    await start(tester);
    await openTab(tester, l10n.navDaily);
    await tapText(tester, 'Kandang A');
    await type(tester, l10n.eggsWhole, '101');
    await tapText(tester, l10n.save);
    await matches('day_entry_warning_360');
  });
}
