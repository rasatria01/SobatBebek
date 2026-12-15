// P1 (D-3): the four main screens, what the daily list shows, and every main
// path at 360 dp with large text, light and dark, without overflow.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../support/case_seed.dart';
import '../support/record_app.dart';

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('P1 D-3 the daily list shows only what was entered', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase();
    addTearDown(seed.db.close);
    final b = await newCohort(seed.store, name: 'Kandang B');
    await seed.store.saveDay(b, today, values(eggsCracked: 2));
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navDaily);

    // Blank counts are left out, never written as 0.
    expect(find.text(l10n.dailyEggsCracked(2)), findsOneWidget);
    expect(find.textContaining(l10n.dailyDeaths(0)), findsNothing);
    expect(find.text(l10n.dailyDone), findsNWidgets(2));

    // The day before has its own entries, and no later day can be opened.
    final next = find.widgetWithIcon(IconButton, Icons.chevron_right);
    expect(tester.widget<IconButton>(next.first).onPressed, isNull);
    await tapAndSettle(tester, find.byTooltip(l10n.dayPrevious));
    expect(find.text(l10n.dailyEggsCracked(2)), findsNothing);
    expect(find.text(l10n.dailyDone), findsOneWidget);
    expect(find.text(l10n.dailyMissing), findsOneWidget);
  });

  testWidgets('P1 D-3 the death buttons never make an unknown count 0', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase();
    addTearDown(seed.db.close);
    final b = await newCohort(seed.store, name: 'Kandang B');
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navDaily);
    await tapText(tester, 'Kandang B');

    final less = find.widgetWithIcon(IconButton, Icons.remove);
    expect(tester.widget<IconButton>(less).onPressed, isNull);
    expect(textOf(tester, l10n.deaths), isEmpty);
    await tapAndSettle(tester, find.byTooltip(l10n.stepUp));
    expect(textOf(tester, l10n.deaths), '1');
    await tapAndSettle(tester, find.byTooltip(l10n.stepDown));
    expect(textOf(tester, l10n.deaths), '0');
    await tapText(tester, l10n.save);
    expect((await seed.db.dailyRecordDao.forDay(b, today))!.deaths, 0);
  });

  testWidgets('P1 D-3 a past day opens, shows and saves that day', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase();
    addTearDown(seed.db.close);
    final b = await newCohort(seed.store, name: 'Kandang B');
    final yesterday = today.subtract(const Duration(days: 1));
    await seed.store.saveDay(b, yesterday, values(eggsWhole: 7));
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navDaily);
    await tapAndSettle(tester, find.byTooltip(l10n.dayPrevious));
    await tapText(tester, 'Kandang B');

    expect(textOf(tester, l10n.eggsWhole), '7');
    await type(tester, l10n.eggsWhole, '9');
    await tapText(tester, l10n.save);
    final records = seed.db.dailyRecordDao;
    expect((await records.forDay(b, yesterday))!.eggsWhole, 9);
    expect(await records.forDay(b, today), isNull);
  });

  testWidgets('R4 D-3 a sick batch with a record still says to see the vet', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase(deaths: 5);
    addTearDown(seed.db.close);
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navDaily);

    expect(find.text(l10n.dailyDone), findsOneWidget);
    expect(find.textContaining(l10n.caseStatusReferred), findsOneWidget);
  });

  testWidgets('R4 D-3 unreadable cases are said once on every list', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase(deaths: 5);
    addTearDown(seed.db.close);
    await newCohort(seed.store, name: 'Kandang B');
    await seed.db.customStatement("UPDATE cases SET status = 'zzz'");
    await pumpRecordApp(tester, seed.db, params: caseParams());
    for (final tab in [l10n.cagesTitle, l10n.navFlocks, l10n.navDaily]) {
      await openTab(tester, tab);
      expect(find.text(l10n.casesNotOpened), findsOneWidget, reason: tab);
    }
  });

  testWidgets('P1 D-3 Back leaves a tab for the first one, its day kept', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase();
    addTearDown(seed.db.close);
    await pumpRecordApp(tester, seed.db, params: caseParams());
    int tab() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    await openTab(tester, l10n.navDaily);
    await tapAndSettle(tester, find.byTooltip(l10n.dayPrevious));

    await back(tester);
    expect(tab(), 0);
    await openTab(tester, l10n.navDaily);
    expect(find.text(l10n.notRecordedToday), findsNothing);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'P1 D-3 large text at 360 dp, ${brightness.name}: nothing overflows',
      (tester) async {
        usePhone(tester);
        tester.platformDispatcher
          ..textScaleFactorTestValue = 2
          ..platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final seed = await seedCase(deaths: 5);
        addTearDown(seed.db.close);
        final b = await newCohort(seed.store, name: 'Kandang B');
        await seed.store.cages.place(b, [
          (
            cageId: null,
            create: (
              name: 'Petak 1',
              capacity: 150,
              areaM2: 20,
              type: null,
              note: null,
            ),
            birds: 100,
          ),
        ], date: today);
        FlutterSecureStorage.setMockInitialValues({});
        // Assets cached by the other brightness never finish loading here.
        addTearDown(rootBundle.clear);
        await pumpRecordApp(
          tester,
          seed.db,
          params: [
            ...caseParams(),
            (
              kind: ParamKind.llm,
              version: 1,
              text: File('assets/params/llm_v1.json').readAsStringSync(),
            ),
          ],
        );

        // Kandang, its detail, the move form.
        await tapText(tester, 'Petak 1');
        await tapText(tester, l10n.cageMove);
        await back(tester);
        await back(tester);
        for (final tooltip in [l10n.dashboardTitle, l10n.settings]) {
          await tapAndSettle(tester, find.byTooltip(tooltip));
          await back(tester);
        }

        // Kelompok, a batch, its forms and the case that sends to the vet.
        await openBatch(tester, 'Kandang B');
        for (final label in [l10n.eventNew, l10n.importHistory]) {
          await tapText(tester, label);
          await back(tester);
        }
        await tapText(tester, l10n.dashboardOpen);
        await back(tester);
        await back(tester);
        await tapText(tester, l10n.caseStatusReferred);
        // R4: a case that sends to the vet offers no way to ask the assistant.
        expect(find.text(l10n.cageAskAny), findsNothing);
        await back(tester);
        await tapAndSettle(tester, find.byTooltip(l10n.cohortAdd));
        await back(tester);

        // Catatan and the day form.
        await openTab(tester, l10n.navDaily);
        await tapAndSettle(tester, find.textContaining('Petak 1'));
        await back(tester);

        // Pustaka and adding a document.
        await openTab(tester, l10n.navLibrary);
        await tapText(tester, l10n.libraryEmptyAdd);
        await tapText(tester, l10n.libraryPaste);
        await back(tester);

        // Settings and the screens behind it.
        await openTab(tester, l10n.cagesTitle);
        await tapAndSettle(tester, find.byTooltip(l10n.settings));
        for (final label in [
          l10n.aiTitle,
          l10n.backupTitle,
          l10n.expertTitle,
          l10n.weatherTitle,
          l10n.licencesTitle,
        ]) {
          await tapText(tester, label);
          await back(tester);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
