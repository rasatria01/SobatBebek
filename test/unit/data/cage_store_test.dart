// P1 kandang (D-2): placing, moving and deleting in the database.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/cage_store.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late String cohort;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    cohort = await newCohort(store);
  });

  CageFields fields(String name, {int? capacity = 100}) =>
      (name: name, capacity: capacity, areaM2: null, type: null, note: '  ');

  CageShare share(String? id, int birds, {CageFields? create}) =>
      (cageId: id, create: create, birds: birds);

  Future<String> placeAll(String id) async {
    final cage = await store.cages.add(fields('Petak 1'));
    await store.cages.place(id, [share(cage, 100)], date: today);
    return cage;
  }

  Future<CageData> read() => store.cages.read();

  test('P1 D-2 what was not typed stays unknown', () async {
    await store.cages.add(fields('Petak 1', capacity: null));
    final cage = (await read()).cages.single;
    expect(
      (cage.capacity, cage.areaM2, cage.type, cage.note),
      (null, null, null, null),
    );
  });

  test('P1 D-2 a placement is whole or not at all', () async {
    final small = await store.cages.add(fields('Petak 1', capacity: 50));
    for (final shares in [
      [share(small, 40)], // not all birds
      [share(small, 100)], // does not fit
      [share(small, 50), share(null, 51, create: fields('Petak 2'))],
    ]) {
      await expectLater(
        store.cages.place(cohort, shares, date: today),
        throwsA(anything),
      );
    }
    final data = await read();
    expect(data.cages, hasLength(1));
    expect(data.placements, isEmpty);
    expect(data.moves, isEmpty);
  });

  test('P1 D-2 a kandang holds one batch only', () async {
    final cage = await placeAll(cohort);
    final other = await newCohort(store, name: 'Lain');
    await expectLater(
      store.cages.place(other, [share(cage, 100)], date: today),
      throwsStateError,
    );
  });

  test('P1 D-2 a new batch and its kandang are saved together', () async {
    final NewCohort draft = (
      name: 'Baru',
      breedId: 'placeholder',
      arrivalDate: today,
      ageAtArrivalWk: null,
      startCount: 30,
    );
    await expectLater(
      store.cages.placeNew(draft, [share(null, 29, create: fields('P'))]),
      throwsArgumentError,
    );
    expect(await db.cohortDao.all(), hasLength(1));

    await store.cages.placeNew(draft, [share(null, 30, create: fields('P'))]);
    expect(await db.cohortDao.all(), hasLength(2));
    expect((await read()).placements.single.birds, 30);
  });

  test('P1 D-2 a move keeps the birds, and both ends in the history', () async {
    final from = await placeAll(cohort);
    final to = await store.cages.add(fields('Petak 2'));
    await store.cages.move(
      fromCageId: from,
      toCageId: to,
      birds: 30,
      date: today,
      reason: 'Atap bocor',
    );

    var data = await read();
    expect(
      {for (final p in data.placements) p.cageId: p.birds},
      {from: 70, to: 30},
    );
    expect(data.moves.map((m) => (m.fromCageId, m.toCageId, m.birds)), [
      (null, from, 100),
      (from, to, 30),
    ]);
    // Marked in the event log; no day record is written and no bird lost.
    expect((await db.eventDao.all()).single.type, EventType.kandangMove);
    expect(await db.dailyRecordDao.all(), isEmpty);
    expect(data.cohorts[cohort]!.summary.live, 100);

    // Back together.
    await store.cages.move(fromCageId: to, toCageId: from, date: today);
    data = await read();
    expect(data.placements.single.birds, 100);
    expect(data.moves.last.merged, isTrue);
  });

  test('P1 R4 D-2 a sick batch may be separated, not added to', () async {
    final from = await placeAll(cohort);
    final to = await store.cages.add(fields('Petak 2'));
    await store.cages.move(
      fromCageId: from,
      toCageId: to,
      birds: 10,
      date: today,
      sick: {cohort},
    );
    await expectLater(
      store.cages.move(
        fromCageId: from,
        toCageId: to,
        birds: 1,
        date: today,
        sick: {cohort},
      ),
      throwsStateError,
    );
  });

  test('P1 D-2 only an empty kandang is deleted; history stays', () async {
    final from = await placeAll(cohort);
    final to = await store.cages.add(fields('Petak 2'));
    await expectLater(store.cages.delete(from), throwsStateError);
    await store.cages.move(fromCageId: from, toCageId: to, date: today);
    await store.cages.delete(from);

    final data = await read();
    expect(data.cages.single.id, to);
    expect(data.everyCage[from]!.deletedAt, isNotNull);
    expect(data.moves, hasLength(2));
  });

  test('P1 D-2 closing a batch empties its kandang', () async {
    final cage = await placeAll(cohort);
    await store.closeCohort(cohort);
    final data = await read();
    expect(data.placements, isEmpty);
    expect(
      (data.moves.last.fromCageId, data.moves.last.toCageId),
      (cage, null),
    );
  });

  test('P1 D-2 capacity is not set below the birds there', () async {
    final cage = await placeAll(cohort);
    await expectLater(
      store.cages.update(cage, fields('Petak 1', capacity: 99)),
      throwsStateError,
    );
  });

  /// The batch shared out over one kandang per number, each of [capacity].
  Future<List<String>> split(List<int> birds, {int capacity = 200}) async {
    final ids = [
      for (final (i, _) in birds.indexed)
        await store.cages.add(fields('Petak $i', capacity: capacity)),
    ];
    await store.cages.place(cohort, [
      for (final (i, n) in birds.indexed) share(ids[i], n),
    ], date: today);
    return ids;
  }

  Future<Map<String, int>> held() async => {
    for (final p in (await read()).placements) p.cageId: p.birds,
  };

  test('P1 D-2 moving all that are offered leaves the kandang empty', () async {
    final [a, b] = await split([50, 50]);
    await store.saveDay(cohort, today, values(deaths: 60));
    final c = await store.cages.add(fields('Baru'));

    await store.cages.move(fromCageId: a, toCageId: c, birds: 40, date: today);

    expect(await held(), {b: 50, c: 40});
  });

  test('P1 D-2 closing never logs more birds out than are alive', () async {
    await split([50, 50]);
    await store.saveDay(cohort, today, values(deaths: 60));
    await store.closeCohort(cohort);

    final out = (await read()).moves.where((m) => m.toCageId == null);
    expect(out.fold<int>(0, (sum, m) => sum + m.birds), 40);
  });

  test('P1 D-2 a batch back in one kandang fits with all its birds', () async {
    final [a, b] = await split([50, 50], capacity: 110);
    await store.saveDay(cohort, today, values(added: 20));
    await expectLater(
      store.cages.move(fromCageId: a, toCageId: b, date: today),
      throwsStateError,
    );

    await store.cages.update(b, fields('Petak 1', capacity: 120));
    await store.cages.move(fromCageId: a, toCageId: b, date: today);
    expect(await held(), {b: 120});
  });

  test('P1 D-2 parts merging store no more than are alive', () async {
    final [a, b, c] = await split([40, 30, 30]);
    await store.saveDay(cohort, today, values(deaths: 60));
    await store.cages.move(fromCageId: a, toCageId: b, date: today);

    expect(await held(), {b: 40, c: 30});
  });

  test(
    'P1 D-2 no move is dated before another batch left the kandang',
    () async {
      final other = await newCohort(store, name: 'Lain');
      final from = await placeAll(cohort);
      final to = await store.cages.add(fields('Petak 2'));
      await store.cages.move(fromCageId: from, toCageId: to, date: today);

      await expectLater(
        store.cages.place(other, [share(from, 100)], date: yesterday),
        throwsStateError,
      );
      await store.cages.place(other, [share(from, 100)], date: today);
      // The same for a move into it.
      await expectLater(
        store.cages.move(fromCageId: to, toCageId: from, date: today),
        throwsStateError,
      );
    },
  );

  test('P1 D-2 the move history cannot be changed or removed', () async {
    await placeAll(cohort);
    for (final statement in [
      'UPDATE kandang_move SET birds = 1',
      'DELETE FROM kandang_move',
      'INSERT OR REPLACE INTO kandang_move SELECT * FROM kandang_move',
    ]) {
      await expectLater(
        db.customStatement(statement),
        throwsA(predicate((e) => '$e'.contains('append-only'))),
      );
    }
  });
}
