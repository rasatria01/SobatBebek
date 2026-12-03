// DAOs on an in-memory database (T1-03; P1 indicator cache).
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/record_types.dart';

class _Clock implements Clock {
  DateTime now = DateTime.utc(2026, 3, 1, 10, 0, 0, 123);

  @override
  DateTime nowUtc() => now;
}

void main() {
  late _Clock clock;
  late AppDatabase db;
  late String farmId;
  late String cohortId;
  final day = DateTime.utc(2026, 3, 1);
  final nextDay = DateTime.utc(2026, 3, 2);

  setUp(() async {
    clock = _Clock();
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    farmId = await db.farmDao.add(const FarmsCompanion(name: Value('Farm')));
    cohortId = await db.cohortDao.add(
      CohortsCompanion(
        farmId: Value(farmId),
        name: const Value('A'),
        arrivalDate: Value(day),
        startCount: const Value(100),
      ),
    );
  });

  tearDown(() => db.close());

  DailyRecordsCompanion record(
    DateTime date, {
    Value<int?> eggs = const Value.absent(),
    int live = 100,
  }) => DailyRecordsCompanion(
    farmId: Value(farmId),
    cohortId: Value(cohortId),
    date: Value(date),
    liveStart: Value(live),
    eggsWhole: eggs,
  );

  test('add fills id, farm_id and UTC timestamps', () async {
    final farm = (await db.farmDao.current())!;
    expect(farm.id, farmId);
    expect(farm.farmId, farmId);
    expect(farm.createdAt, clock.now);
    expect(farm.createdAt.isUtc, isTrue);
    expect(farm.updatedAt, clock.now);
    expect(farm.deletedAt, isNull);
  });

  test('only one live farm', () async {
    await expectLater(
      db.farmDao.add(const FarmsCompanion(name: Value('Other'))),
      throwsStateError,
    );
  });

  test('unobserved values are NULL, not 0', () async {
    final saved = await db.dailyRecordDao.save(record(day));
    expect(saved.eggsWhole, isNull);
    expect(saved.feedKg, isNull);
    expect(saved.deaths, isNull);
    expect(saved.flags, '[]');
    expect((await db.farmDao.current())!.eggPriceRp, isNull);
  });

  test('edit changes only live rows and keeps identity', () async {
    final created = clock.now;
    clock.now = created.add(const Duration(hours: 1));
    expect(
      await db.cohortDao.edit(
        cohortId,
        const CohortsCompanion(farmId: Value('x'), name: Value('B')),
      ),
      isTrue,
    );
    final cohort = (await db.cohortDao.byId(cohortId))!;
    expect(cohort.name, 'B');
    expect(cohort.farmId, farmId);
    expect(cohort.createdAt, created);
    expect(cohort.updatedAt, clock.now);

    await db.cohortDao.softDelete(cohortId);
    expect(
      await db.cohortDao.edit(
        cohortId,
        const CohortsCompanion(name: Value('C')),
      ),
      isFalse,
    );
  });

  test('soft delete hides the row but keeps it', () async {
    expect(await db.cohortDao.softDelete(cohortId), isTrue);
    expect(await db.cohortDao.byId(cohortId), isNull);
    expect(await db.cohortDao.all(), isEmpty);
    expect(await db.cohortDao.active(), isEmpty);
    final stored = await db.select(db.cohorts).getSingle();
    expect(stored.deletedAt, clock.now);

    clock.now = clock.now.add(const Duration(days: 1));
    expect(await db.cohortDao.softDelete(cohortId), isFalse);
    final after = await db.select(db.cohorts).getSingle();
    expect(after.deletedAt, stored.deletedAt);
  });

  test('closed cohorts are not active; closed_at is stored in UTC', () async {
    final closed = DateTime(2026, 4, 1, 12);
    await db.cohortDao.edit(
      cohortId,
      CohortsCompanion(closedAt: Value(closed)),
    );
    expect(await db.cohortDao.active(), isEmpty);
    expect((await db.cohortDao.byId(cohortId))!.closedAt, closed.toUtc());
  });

  test('saving the same day edits the one row', () async {
    final first = await db.dailyRecordDao.save(
      record(day, eggs: const Value(60)),
    );
    final second = await db.dailyRecordDao.save(record(day, live: 99));
    expect(second.id, first.id);
    expect(second.liveStart, 99);
    expect(second.eggsWhole, 60, reason: 'a column left out is kept');
    final third = await db.dailyRecordDao.save(
      record(day, eggs: const Value(null)),
    );
    expect(third.eggsWhole, isNull);
    expect(await db.dailyRecordDao.forCohort(cohortId), hasLength(1));
  });

  test('a second live row for a cohort and date is refused', () async {
    await db.dailyRecordDao.add(record(day));
    await expectLater(
      db.dailyRecordDao.add(record(day)),
      throwsA(isA<Exception>()),
    );
  });

  test('a soft-deleted day can be entered again', () async {
    final old = await db.dailyRecordDao.save(
      record(day, eggs: const Value(60)),
    );
    await db.dailyRecordDao.softDelete(old.id);
    expect(await db.dailyRecordDao.forDay(cohortId, day), isNull);

    final fresh = await db.dailyRecordDao.save(record(day));
    expect(fresh.id, isNot(old.id));
    expect(fresh.eggsWhole, isNull);
    expect((await db.dailyRecordDao.forDay(cohortId, day))!.id, fresh.id);
    expect(await db.select(db.dailyRecords).get(), hasLength(2));
  });

  test('daily records come back by date within an inclusive range', () async {
    await db.dailyRecordDao.save(record(nextDay));
    await db.dailyRecordDao.save(record(day));
    final all = await db.dailyRecordDao.forCohort(cohortId);
    expect(all.map((r) => r.date), [day, nextDay]);
    final from = await db.dailyRecordDao.forCohort(cohortId, from: nextDay);
    expect(from.map((r) => r.date), [nextDay]);
    final to = await db.dailyRecordDao.forCohort(cohortId, to: day);
    expect(to.map((r) => r.date), [day]);
  });

  test('a moment is rejected where a local date is required', () async {
    await expectLater(
      db.dailyRecordDao.save(record(DateTime.utc(2026, 3, 1, 20))),
      throwsArgumentError,
    );
    // 20:00 UTC is already the next day in Jakarta.
    final saved = await db.dailyRecordDao.save(
      record(jakartaDate(DateTime.utc(2026, 3, 1, 20))),
    );
    expect(saved.date, nextDay);
  });

  test('negative counts and unknown cohorts are refused', () async {
    await expectLater(
      db.dailyRecordDao.save(record(day, eggs: const Value(-1))),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      db.dailyRecordDao.save(
        record(day).copyWith(cohortId: const Value('missing')),
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('P1 cache: a recompute leaves no stale indicator', () async {
    IndicatorDaysCompanion row({Value<double?> hdp = const Value.absent()}) =>
        IndicatorDaysCompanion(
          farmId: Value(farmId),
          cohortId: Value(cohortId),
          date: Value(day),
          hdp: hdp,
        );
    final first = await db.indicatorDao.save(
      row(hdp: const Value(60))
          .copyWith(status: const Value(CohortStatus.waspada)),
    );
    final second = await db.indicatorDao.save(row());
    expect(second.id, first.id);
    expect(second.hdp, isNull);
    expect(second.status, isNull);
  });

  test('events: the cohort sees its own and farm-wide ones', () async {
    EventsCompanion event(String? cohort, DateTime date, EventType type) =>
        EventsCompanion(
          farmId: Value(farmId),
          cohortId: Value(cohort),
          date: Value(date),
          type: Value(type),
        );
    await db.eventDao.add(event(cohortId, nextDay, EventType.birdsAdded));
    final gone = await db.eventDao.add(event(cohortId, day, EventType.moved));
    await db.eventDao.add(event(null, day, EventType.feedChangeSudden));
    await db.eventDao.softDelete(gone);

    final events = await db.eventDao.forCohort(cohortId);
    expect(events.map((e) => e.type), [
      EventType.feedChangeSudden,
      EventType.birdsAdded,
    ]);
    final raw = await db
        .customSelect('SELECT type FROM event ORDER BY date, id')
        .get();
    expect(raw.last.data['type'], 'birds_added');
  });

  test('weather: one live row per date and source', () async {
    WeatherDaysCompanion weather(WeatherSource source, double tMax) =>
        WeatherDaysCompanion(
          farmId: Value(farmId),
          date: Value(day),
          tMax: Value(tMax),
          source: Value(source),
          fetchedAt: Value(clock.now),
        );
    await db.weatherDao.save(weather(WeatherSource.openMeteo, 31));
    await db.weatherDao.save(weather(WeatherSource.openMeteo, 32));
    await db.weatherDao.save(weather(WeatherSource.bmkgForecast, 30));
    final rows = await db.weatherDao.between(day, day);
    expect(rows.map((r) => (r.source, r.tMax)), [
      (WeatherSource.bmkgForecast, 30),
      (WeatherSource.openMeteo, 32),
    ]);
    expect(rows.first.rainMm, isNull);
  });

  test('weather: a re-fetch replaces the whole row', () async {
    final row = WeatherDaysCompanion(
      farmId: Value(farmId),
      date: Value(day),
      source: const Value(WeatherSource.openMeteo),
      fetchedAt: Value(clock.now),
    );
    final first = await db.weatherDao.save(
      row.copyWith(
        tMax: const Value(31),
        rainMm: const Value(4),
        rhMean: const Value(80),
      ),
    );
    final second = await db.weatherDao.save(
      row.copyWith(tMax: const Value(32)),
    );
    expect(second.id, first.id);
    expect(second.tMax, 32);
    expect(second.rainMm, isNull);
    expect(second.rhMean, isNull);
  });

  test('impossible values and dates are refused', () async {
    final refused = throwsA(
      predicate((e) => '$e'.contains('CHECK constraint failed')),
    );
    Future<void> sql(String statement) => db.customStatement(statement);
    await expectLater(sql('UPDATE farm SET egg_price_rp = -1'), refused);
    await expectLater(sql("UPDATE farm SET farm_id = 'x'"), refused);
    await expectLater(sql('UPDATE cohort SET start_count = -1'), refused);
    await expectLater(sql('UPDATE cohort SET age_at_arrival_wk = -1'), refused);
    for (final date in ['2026-02-30', '2026-3-1', 'today']) {
      await expectLater(
        sql("UPDATE cohort SET arrival_date = '$date'"),
        refused,
      );
    }
    await expectLater(
      db.breedProfileDao.add(
        BreedProfilesCompanion(
          farmId: Value(farmId),
          name: const Value('P'),
          curveJson: const Value('{}'),
          calibrationK: const Value(0),
        ),
      ),
      refused,
    );
    await expectLater(
      db.weatherDao.save(
        WeatherDaysCompanion(
          farmId: Value(farmId),
          date: Value(day),
          rainMm: const Value(-0.1),
          source: const Value(WeatherSource.openMeteo),
          fetchedAt: Value(clock.now),
        ),
      ),
      refused,
    );
    await db.dailyRecordDao.save(record(day));
    await expectLater(
      sql("UPDATE daily_record SET date = '2026-13-01'"),
      refused,
    );
  });

  test('a row cannot name a farm that does not exist', () async {
    await expectLater(
      db.cohortDao.add(
        CohortsCompanion(
          farmId: const Value('missing'),
          name: const Value('B'),
          arrivalDate: Value(day),
          startCount: const Value(1),
        ),
      ),
      throwsA(predicate((e) => '$e'.contains('FOREIGN KEY constraint failed'))),
    );
  });

  group('param_set', () {
    Future<String> version(int n) => db.paramSetDao.add(
      ParamSetsCompanion(
        farmId: Value(farmId),
        kind: const Value(ParamKind.bn),
        version: Value(n),
        json: const Value('{}'),
      ),
    );

    test('activating a version deactivates the previous one', () async {
      final v1 = await version(1);
      final v2 = await version(2);
      expect(await db.paramSetDao.active(ParamKind.bn), isNull);
      expect(await db.paramSetDao.activate(v1), isTrue);
      expect(await db.paramSetDao.activate(v2), isTrue);
      expect((await db.paramSetDao.active(ParamKind.bn))!.id, v2);
      expect((await db.paramSetDao.byId(v1))!.active, isFalse);
      expect(await db.paramSetDao.activate('missing'), isFalse);
      expect((await db.paramSetDao.active(ParamKind.bn))!.id, v2);
    });

    test('content is immutable and a version number is not reused', () async {
      final v1 = await version(1);
      await expectLater(
        db.paramSetDao.edit(v1, const ParamSetsCompanion(json: Value('[]'))),
        throwsA(isA<Exception>()),
      );
      await db.paramSetDao.softDelete(v1);
      await expectLater(version(1), throwsA(isA<Exception>()));
      await expectLater(version(0), throwsA(isA<Exception>()));
    });

    test('rows cannot be deleted or replaced', () async {
      final v1 = await version(1);
      await db.paramSetDao.activate(v1);
      final before = await db.select(db.paramSets).get();
      Matcher refused(String reason) =>
          throwsA(predicate((e) => '$e'.contains(reason)));

      await expectLater(
        db.delete(db.paramSets).go(),
        refused('param_set rows are never deleted'),
      );
      // Each statement collides with the stored row in one way only.
      Future<void> replace({
        String rowid = 'NULL',
        String id = "'new'",
        int version = 9,
        int active = 0,
      }) => db.customStatement(
        'INSERT OR REPLACE INTO param_set (rowid, id, farm_id, created_at, '
        'updated_at, kind, version, json, active) '
        'SELECT $rowid, $id, farm_id, created_at, updated_at, kind, $version, '
        "'[]', $active FROM param_set WHERE id = '$v1'",
      );
      for (final attempt in [
        () => replace(id: 'id'),
        () => replace(rowid: 'rowid'),
        () => replace(version: 1),
        () => replace(active: 1),
      ]) {
        await expectLater(attempt(), refused('cannot be replaced'));
      }
      final v2 = await version(2);
      await expectLater(
        db.customStatement(
          "UPDATE OR REPLACE param_set SET active = 1 WHERE id = '$v2'",
        ),
        refused('cannot be replaced'),
      );
      await expectLater(
        db.customStatement(
          'UPDATE OR REPLACE param_set SET rowid = '
          "(SELECT rowid FROM param_set WHERE id = '$v1') WHERE id = '$v2'",
        ),
        refused('content is immutable'),
      );
      final after = await db.select(db.paramSets).get();
      expect(after.where((p) => p.id == v1), before);
      expect(after, hasLength(2));

      expect(await db.paramSetDao.activate(v2), isTrue);
      expect((await db.paramSetDao.active(ParamKind.bn))!.id, v2);
    });
  });
}
