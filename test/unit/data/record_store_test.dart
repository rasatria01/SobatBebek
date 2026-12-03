// P1 record writes (T1-08 · D-01, D-02, D-03): the bird ledger and live_start.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late String a;

  DateTime march(int d) => DateTime.utc(2026, 3, d);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    store = await newFarm(db, diskParams());
    a = await newCohort(store);
  });

  tearDown(() => db.close());

  Future<List<int>> liveStarts(String id) async => [
    for (final r in await db.dailyRecordDao.forCohort(id)) r.liveStart,
  ];

  Future<DailyRecord?> on(String id, int d) =>
      db.dailyRecordDao.forDay(id, march(d));

  test(
    'P1 changing an earlier day rewrites live_start on later rows',
    () async {
      await store.saveDay(a, march(3), values(deaths: 1));
      await store.saveDay(a, march(5), values(eggsWhole: 50));
      expect(await liveStarts(a), [100, 99]);

      // An earlier day entered late: 100 - 4 + 10 = 106, then 106 - 1.
      await store.saveDay(a, march(2), values(deaths: 4, added: 10));
      expect(await liveStarts(a), [100, 106, 105]);

      await store.saveDay(a, march(2), values(deaths: 4));
      expect(await liveStarts(a), [100, 96, 95]);
    },
  );

  test('P1 birds added by an event are counted once', () async {
    await store.saveDay(a, march(10), values(eggsWhole: 50));
    Future<void> add(int count) => store.addEvent(
      cohortId: a,
      date: march(5),
      type: EventType.birdsAdded,
      count: count,
    );
    await add(20);

    // The count lives in the day's record; the event only marks it.
    final r = (await on(a, 5))!;
    expect((r.added, r.eggsWhole, r.deaths, r.feedKg), (20, null, null, null));
    expect(hasDayData(r), isFalse);
    expect(takesDefaults(r), isTrue);
    expect(confirmedFlags(r), isEmpty);
    expect((await on(a, 10))!.liveStart, 120);
    expect((await store.summaries()).single.live, 120);

    // Saving the day again with the shown total changes nothing.
    await store.saveDay(a, march(5), values(eggsWhole: 40, added: r.added));
    expect((await on(a, 10))!.liveStart, 120);

    // A second event on the same day adds on top, and says so beforehand.
    final check = await store.checkBirds(
      type: EventType.birdsAdded,
      cohortId: a,
      date: march(5),
      count: 5,
    );
    expect(check.alreadyIn, 20);
    await add(5);
    expect((await on(a, 5))!.added, 25);
    expect((await on(a, 5))!.eggsWhole, 40);
  });

  test('P1 a move leaves one cohort and enters the other', () async {
    final b = await newCohort(store, name: 'B', count: 50);
    final check = await store.checkBirds(
      type: EventType.moved,
      cohortId: a,
      date: march(10),
      count: 101,
      toCohortId: b,
    );
    expect(check.overLive, isTrue);

    await store.addEvent(
      cohortId: a,
      date: march(8),
      type: EventType.moved,
      count: 30,
      toCohortId: b,
    );

    expect((await on(a, 8))!.culls, 30);
    expect((await on(b, 8))!.added, 30);
    expect([for (final s in await store.summaries()) s.live], [70, 80]);
    expect((await store.events(a)).single.type, EventType.moved);
    expect((await store.events(b)).single.type, EventType.moved);
  });

  test('P1 a backdated movement is checked against later days', () async {
    final b = await newCohort(store, name: 'B');
    await store.saveDay(a, march(9), values(deaths: 80));

    // 100 on the 5th covers 30, but only 70 are left for the 80 on the 9th.
    Future<bool> move(int count) async => (await store.checkBirds(
      type: EventType.moved,
      cohortId: a,
      date: march(5),
      count: count,
      toCohortId: b,
    )).overLive;
    expect(await move(20), isFalse);
    expect(await move(21), isTrue);

    Future<bool> edit(int d, DayValues v) => store.dayOverdraws(a, march(d), v);
    expect(await edit(5, values(deaths: 20)), isFalse);
    expect(await edit(5, values(culls: 21)), isTrue);
    expect(await edit(9, values(deaths: 101)), isTrue);

    // Already short: only a change that takes more birds out warns again.
    await store.saveDay(a, march(5), values(deaths: 30));
    expect(await edit(5, values(eggsWhole: 10, deaths: 30)), isFalse);
    expect(await edit(5, values(deaths: 31)), isTrue);
  });

  test('P1 a failed move writes nothing', () async {
    final b = await newCohort(store, name: 'B');
    await store.closeCohort(b);

    await expectLater(
      store.addEvent(
        cohortId: a,
        date: march(8),
        type: EventType.moved,
        count: 3,
        toCohortId: b,
      ),
      throwsStateError,
    );
    expect(await db.dailyRecordDao.all(), isEmpty);
    expect(await db.eventDao.all(), isEmpty);
  });

  test('P1 other events move no birds', () async {
    for (final type in [
      EventType.feedChangeSudden,
      EventType.feedChangeGradual,
      EventType.vaccination,
      EventType.other,
    ]) {
      await store.addEvent(cohortId: a, date: march(10), type: type);
    }
    expect(await db.dailyRecordDao.all(), isEmpty);
    expect(await store.events(a), hasLength(4));
  });

  test('D-01 a closed cohort keeps its history and takes no entry', () async {
    await store.saveDay(a, march(9), values(deaths: 2));
    await store.closeCohort(a);

    final s = (await store.summaries()).single;
    expect(s.cohort.closedAt, isNotNull);
    expect(s.live, 98);
    expect(await db.dailyRecordDao.forCohort(a), hasLength(1));
    await expectLater(
      store.saveDay(a, march(10), values(deaths: 0)),
      throwsStateError,
    );
  });

  test('D-01 age in weeks, and one breed_profile row per curve', () async {
    await newCohort(store, name: 'B');
    // Arrived 1 March at 20 weeks; 9 days later one more week is complete.
    expect((await store.summaries()).first.ageWk, 21);
    expect(await db.breedProfileDao.all(), hasLength(1));
  });

  test("P1 dates outside the cohort's life are refused", () async {
    for (final date in [DateTime.utc(2026, 2, 28), march(11)]) {
      await expectLater(
        store.saveDay(a, date, values(deaths: 0)),
        throwsArgumentError,
      );
    }
  });
}
