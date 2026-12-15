// P1 R3 R4 (D-6): the figures the screens work out from saved records: laying
// % of the day, birds left, the many-deaths alarm, the previous 7-day %, the
// advice sentence and the kandang chips. A missing value stays blank.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/cage/status_advice_line.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';

import '../support/case_seed.dart';
import '../support/record_app.dart';

void main() {
  group('P1 R4 D-6 the daily form', () {
    late AppDatabase db;

    Future<void> open(WidgetTester tester) async {
      usePhone(tester);
      db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
      addTearDown(db.close);
      final store = await newFarm(db, diskParams());
      await newCohort(store); // 100 birds
      await pumpRecordApp(tester, db, params: diskParams());
      await openTab(tester, l10n.navDaily);
      await tapText(tester, 'Kandang A');
    }

    testWidgets('laying % shows once both egg counts are typed', (
      tester,
    ) async {
      await open(tester);
      expect(find.textContaining('% bertelur hari ini'), findsNothing);

      await type(tester, l10n.eggsWhole, '70');
      expect(find.textContaining('% bertelur hari ini'), findsNothing);

      await type(tester, l10n.eggsCracked, '5');
      expect(find.text(l10n.layingToday('75,0')), findsOneWidget);

      await type(tester, l10n.eggsCracked, '');
      expect(find.textContaining('% bertelur hari ini'), findsNothing);
    });

    testWidgets('birds left follow deaths and culls, blank without them', (
      tester,
    ) async {
      await open(tester);
      expect(find.textContaining('Itik hidup jadi'), findsNothing);

      await type(tester, l10n.deaths, '2');
      expect(find.text(l10n.birdsLeftAfter(98)), findsOneWidget);
      await type(tester, l10n.culls, '10');
      expect(find.text(l10n.birdsLeftAfter(88)), findsOneWidget);

      await type(tester, l10n.deaths, '0');
      await type(tester, l10n.culls, '0');
      expect(find.textContaining('Itik hidup jadi'), findsNothing);
    });

    testWidgets('the alarm comes at the limit of the actions file', (
      tester,
    ) async {
      await open(tester);
      await type(tester, l10n.deaths, '2');
      expect(find.text(l10n.deathsAlarmBody), findsNothing);

      await type(tester, l10n.deaths, '3');
      expect(find.text(l10n.deathsAlarmToday(3)), findsOneWidget);
      expect(find.text(l10n.deathsAlarmBody), findsOneWidget);
      expect(find.text(l10n.deathsAlarmSigns), findsOneWidget);

      await type(tester, l10n.deaths, '');
      expect(find.text(l10n.deathsAlarmBody), findsNothing);
    });
  });

  group('P1 R3 D-6 the status card', () {
    Future<(AppDatabase, RecordStore, String)> seed(
      WidgetTester tester, {
      required bool dropped,
    }) async {
      usePhone(tester);
      final s = dropped
          ? await seedCase()
          : (
              db: AppDatabase(
                NativeDatabase.memory(),
                clock: const FixedClock(),
              ),
              store: null,
              cohort: '',
            );
      addTearDown(s.db.close);
      final store = s.store ?? await newFarm(s.db, caseParams());
      final cohort = dropped ? s.cohort : await newCohort(store);
      await store.cages.place(cohort, [
        (
          cageId: null,
          create: (
            name: 'Petak 1',
            capacity: 200,
            areaM2: null,
            type: null,
            note: null,
          ),
          birds: 100,
        ),
      ], date: DateTime.utc(2026, 3, 1));
      await pumpRecordApp(tester, s.db, params: caseParams());
      await waitFor(tester, find.text('Petak 1'));
      await tapText(tester, 'Petak 1');
      await waitFor(tester, find.text(l10n.cageContents));
      return (s.db, store, cohort);
    }

    testWidgets('a drop shows the previous %, then the advice sentence', (
      tester,
    ) async {
      await seed(tester, dropped: true);
      // 7-day % of exactly one week before (61,4% now, so the drop is 8,6).
      await waitFor(tester, find.textContaining('sebelumnya 70,0%'));
      expect(find.textContaining('Ini baru dugaan'), findsOneWidget);
    });

    testWidgets(
      'Waspada says to watch the coming days, and no other status does',
      (tester) async {
        final db = AppDatabase(
          NativeDatabase.memory(),
          clock: const FixedClock(),
        );
        addTearDown(db.close);
        final store = await newFarm(db, caseParams());
        final cohort = await newCohort(store);
        Future<void> show(CohortStatus status) async {
          await tester.pumpWidget(
            ProviderScope(
              retry: (_, _) => null,
              overrides: [databaseProvider.overrideWithValue(db)],
              child: MaterialApp(
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('id'),
                home: Scaffold(body: StatusAdviceLine(cohort, status: status)),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await show(CohortStatus.waspada);
        expect(
          find.text('Perhatikan catatan beberapa hari ke depan.'),
          findsOneWidget,
        );
        await show(CohortStatus.normal);
        expect(find.text(l10n.statusWatch), findsNothing);
        await show(CohortStatus.turun);
        expect(find.text(l10n.statusWatch), findsNothing);
      },
    );

    testWidgets('a batch with no records has no figures at all', (
      tester,
    ) async {
      await seed(tester, dropped: false);
      expect(find.textContaining('sebelumnya'), findsNothing);
      expect(find.textContaining('Ini baru dugaan'), findsNothing);
      expect(find.text(l10n.statusNothingToTry), findsNothing);
    });
  });

  group('P1 D-6 the kandang chips', () {
    /// A batch placed in Petak 1 that moved to Petak 2 when [moved]; the
    /// detail of the kandang it is in is open.
    Future<void> open(WidgetTester tester, {required bool moved}) async {
      usePhone(tester);
      final db = AppDatabase(
        NativeDatabase.memory(),
        clock: const FixedClock(),
      );
      addTearDown(db.close);
      final store = await newFarm(db, diskParams());
      final cohort = await newCohort(store);
      Future<String> cage(String name) => store.cages.add((
        name: name,
        capacity: 200,
        areaM2: null,
        type: null,
        note: null,
      ));
      final one = await cage('Petak 1');
      final two = await cage('Petak 2');
      await store.cages.place(cohort, [
        (cageId: one, create: null, birds: 100),
      ], date: DateTime.utc(2026, 3, 1));
      if (moved) {
        await store.cages.move(
          fromCageId: one,
          toCageId: two,
          date: DateTime.utc(2026, 3, 5),
        );
      }
      await pumpRecordApp(tester, db, params: diskParams());
      final name = moved ? 'Petak 2' : 'Petak 1';
      await waitFor(tester, find.text(name));
      await tapText(tester, name);
      await waitFor(tester, find.text(l10n.cageContents));
    }

    testWidgets('a move shows where the batch was and is', (tester) async {
      await open(tester, moved: true);
      expect(find.widgetWithText(Chip, 'Petak 1'), findsOneWidget);
      expect(find.widgetWithText(Chip, 'Petak 2'), findsOneWidget);
    });

    testWidgets('a batch that never moved has no chips', (tester) async {
      await open(tester, moved: false);
      expect(find.byType(Chip), findsNothing);
    });
  });
}
