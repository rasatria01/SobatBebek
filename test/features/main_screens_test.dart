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
        await tapText(tester, l10n.libraryAdd);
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
