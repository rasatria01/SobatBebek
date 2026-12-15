// P1 kandang (D-2): the screens, from an unplaced batch to a move.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late String cohort;

  /// The app with one batch that has no kandang, on the kandang list.
  Future<void> start(WidgetTester tester) async {
    usePhone(tester);
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store, name: 'Kelompok Uji');
    await pumpRecordApp(tester, db, params: diskParams());
    await waitFor(tester, find.byTooltip(l10n.cagesTitle));
    await tester.tap(find.byTooltip(l10n.cagesTitle));
    await waitFor(tester, find.text(l10n.cagesEmpty));
  }

  testWidgets('P1 D-2 an unplaced batch gets a new kandang, then moves', (
    tester,
  ) async {
    usePhone(tester);
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store, name: 'Kelompok Uji');
    await pumpRecordApp(tester, db, params: diskParams());
    await waitFor(tester, find.text(l10n.unplacedShort));

    await tapText(tester, l10n.placeAction);
    await waitFor(tester, find.text(l10n.placeNewCage));
    await tapText(tester, l10n.placeNewCage);
    await waitFor(tester, find.text(l10n.cageSave));
    await type(tester, l10n.cageName, 'Petak 1');
    await type(tester, l10n.cageCapacity, '150');
    await tapText(tester, l10n.cageSave);
    await waitFor(tester, find.text(l10n.placeDone));
    await tapText(tester, l10n.save);
    await waitFor(tester, find.textContaining('Petak 1'));
    expect(find.text(l10n.unplacedShort), findsNothing);

    await store.cages.add((
      name: 'Petak 2',
      capacity: 40,
      areaM2: null,
      type: null,
      note: null,
    ));
    await tester.tap(find.byTooltip(l10n.cagesTitle));
    await waitFor(tester, find.text('Petak 1'));
    await tapText(tester, 'Petak 1');
    await waitFor(tester, find.text(l10n.cageContents));
    // No area was typed, so no density is shown.
    expect(find.text(l10n.notFilled), findsWidgets);
    await tapText(tester, l10n.cageMove);
    await waitFor(tester, find.text(l10n.moveHowMany));
    await type(tester, l10n.moveCount, '50');
    await tapText(tester, 'Petak 2');
    expect(find.textContaining(l10n.moveNoFit(10)), findsOneWidget);
    await type(tester, l10n.moveCount, '30');
    await tapText(tester, l10n.moveSave);
    await waitFor(tester, find.text(l10n.moveHowMany), 0);

    final data = await store.cages.read();
    expect(data.placements.map((p) => p.birds), [70, 30]);
  });

  testWidgets('R4 D-2 no new birds are offered to a batch for the vet', (
    tester,
  ) async {
    usePhone(tester);
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store, name: 'Kelompok Uji');
    // A referred case sends to the vet.
    await db.caseDao.add(
      CasesCompanion(
        farmId: Value(store.farmId),
        cohortId: Value(cohort),
        openedAt: Value(db.clock.nowUtc()),
        trigger: const Value(CaseTrigger.alert),
        alertDate: Value(today),
        status: const Value(CaseStatus.referred),
        evidenceJson: const Value('{}'),
        paramVersion: const Value('bn:1'),
      ),
    );
    await pumpRecordApp(tester, db, params: diskParams());
    await tester.tap(find.byTooltip(l10n.cohortDetails));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.eventNew);
    await waitFor(tester, find.text(l10n.eventVaccination));
    expect(find.text(l10n.eventBirdsAdded), findsNothing);
  });

  /// The batch in kandang of 100 and 50 birds, on the day form.
  Future<void> openDay(
    WidgetTester tester, {
    required List<int> split,
    bool vet = false,
  }) async {
    usePhone(tester);
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store, name: 'Kelompok Uji');
    await store.cages.place(cohort, [
      for (final (i, birds) in split.indexed)
        (
          cageId: null,
          create: (
            name: 'Petak $i',
            capacity: birds,
            areaM2: null,
            type: null,
            note: null,
          ),
          birds: birds,
        ),
    ], date: today);
    if (vet) {
      await db.caseDao.add(
        CasesCompanion(
          farmId: Value(store.farmId),
          cohortId: Value(cohort),
          openedAt: Value(db.clock.nowUtc()),
          trigger: const Value(CaseTrigger.alert),
          alertDate: Value(today),
          status: const Value(CaseStatus.referred),
          evidenceJson: const Value('{}'),
          paramVersion: const Value('bn:1'),
        ),
      );
    }
    await pumpRecordApp(tester, db, params: diskParams());
    await tapText(tester, 'Kelompok Uji');
    await waitFor(tester, find.text(l10n.birdsAddedField));
  }

  testWidgets('R4 D-2 the day form takes no birds for the vet batch', (
    tester,
  ) async {
    await openDay(tester, split: [100], vet: true);
    expect(find.text(l10n.addedBlockedVet), findsOneWidget);
    expect(
      tester.widget<TextField>(field(l10n.birdsAddedField)).enabled,
      isFalse,
    );
  });

  testWidgets('P1 D-2 over capacity is warned about, not refused', (
    tester,
  ) async {
    await openDay(tester, split: [100]);
    await type(tester, l10n.birdsAddedField, '5');
    expect(
      find.text(l10n.addedOverCapacity('Petak 0', 100, 105)),
      findsOneWidget,
    );
    await tapText(tester, l10n.save);
    await waitFor(tester, find.text(l10n.birdsAddedField), 0);
    expect((await db.dailyRecordDao.forDay(cohort, today))!.added, 5);
  });

  testWidgets('P1 D-2 birds added to a split batch stay unassigned', (
    tester,
  ) async {
    await openDay(tester, split: [60, 40]);
    await type(tester, l10n.birdsAddedField, '5');
    expect(find.text(l10n.addedUnassigned), findsOneWidget);
  });

  testWidgets('P1 D-2 an empty kandang can be deleted after asking', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip(l10n.cageAdd));
    await waitFor(tester, find.text(l10n.cageSave));
    await type(tester, l10n.cageName, 'Petak 9');
    await type(tester, l10n.cageCapacity, '10');
    await tapText(tester, l10n.cageSave);
    await waitFor(tester, find.text('Petak 9'));

    await tapText(tester, 'Petak 9');
    await waitFor(tester, find.text(l10n.cageEmptyTitle));
    await tester.tap(find.byTooltip(l10n.cageDelete));
    await waitFor(tester, find.text(l10n.deleteCageEmpty));
    await tapText(tester, l10n.deleteAction);
    await waitFor(tester, find.text(l10n.cagesEmpty));

    expect((await store.cages.read()).cages, isEmpty);
    expect(cohort, isNotEmpty);
  });
}
