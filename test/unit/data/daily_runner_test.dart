// O-01 on-save run (T1-10 · P1, M1): recompute, early warning and failures.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/import/history_import.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';

import '../../support/record_app.dart';

/// The shipped files; with [realCurve], the same points not marked as a
/// placeholder, so that the baseline is used.
List<ParamFile> params({bool realCurve = false}) => [
  for (final f in diskParams())
    realCurve && f.kind == ParamKind.curves
        ? (
            kind: f.kind,
            version: f.version,
            text: f.text.replaceAll(
              '"placeholder": true',
              '"placeholder": false',
            ),
          )
        : f,
];

/// 70% for three weeks, then 40%: ΔHDP7 is -4.3 on day 21 and -8.6 on day 22.
int step(int d) => d < 21 ? 70 : 40;

void main() {
  late AppDatabase db;
  late RecordStore store;
  late MovingClock clock;
  late DailyRunner runner;
  late List<AlertNotice> shown;
  late List<String> logged;

  /// Day [d] of the history; day 0 is the arrival.
  final arrival = DateTime.utc(2026, 1, 1);
  DateTime day(int d) => arrival.add(Duration(days: d));

  /// Moves the clock to 10:00 in Jakarta of day [d].
  void goTo(int d) => clock.now = day(d).add(const Duration(hours: 3));

  DailyRunner newRunner({Future<bool> Function(AlertNotice)? notify}) =>
      DailyRunner(
        db,
        farmId: store.farmId,
        notify:
            notify ??
            (n) async {
              shown.add(n);
              return true;
            },
        log: Logger(sink: logged.add),
      );

  Future<void> start({bool realCurve = false}) async {
    clock = MovingClock();
    goTo(0);
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    store = await newFarm(db, params(realCurve: realCurve));
    shown = [];
    logged = [];
    runner = newRunner();
  }

  /// A cohort of 100 birds, aged [age] weeks when it arrived on day 0.
  Future<String> cohort({int age = 30, String name = 'Kandang A'}) =>
      store.createCohort(
        name: name,
        breedId: 'placeholder',
        arrivalDate: arrival,
        ageAtArrivalWk: age,
        startCount: 100,
      );

  Future<void> eggs(String id, int d, int count) =>
      store.saveDay(id, day(d), values(eggsWhole: count, eggsCracked: 0));

  /// Saves one day at a time, as the farmer would, running after each.
  Future<void> live(
    String id,
    int from,
    int to,
    int Function(int d) count,
  ) async {
    for (var d = from; d <= to; d++) {
      goTo(d);
      await eggs(id, d, count(d));
      await runner.run();
    }
  }

  /// Days [from]..[to] saved without any run.
  Future<void> past(
    String id,
    int from,
    int to,
    int Function(int d) count,
  ) async {
    for (var d = from; d <= to; d++) {
      await eggs(id, d, count(d));
    }
  }

  Future<IndicatorDay> indicators(String id, int d) async =>
      (await db.indicatorDao.forDay(id, day(d)))!;

  Future<List<AuditEntry>> warnings() =>
      db.auditLogDao.ofKind(earlyWarningKind);

  group('O-01 recompute', () {
    test('an edited old record reaches the later days, not earlier', () async {
      await start();
      final a = await cohort();
      goTo(20);
      await past(a, 0, 20, (_) => 70);
      await runner.run();
      expect((await indicators(a, 12)).hdp7, 70);
      final before = (await indicators(a, 4)).updatedAt;
      final same = (await indicators(a, 20)).updatedAt;

      clock.now = clock.now.add(const Duration(hours: 1));
      await eggs(a, 5, 0);
      await runner.run();

      expect((await indicators(a, 5)).hdp, 0);
      for (final d in [6, 8, 11]) {
        expect((await indicators(a, d)).hdp7, closeTo(60, 1e-9), reason: '$d');
      }
      // Day 5 leaves the window on day 12, and ΔHDP7 still sees it on day 13.
      expect((await indicators(a, 12)).hdp7, 70);
      expect((await indicators(a, 13)).dHdp7, closeTo(10, 1e-9));
      expect((await indicators(a, 4)).updatedAt, before);
      expect((await indicators(a, 20)).updatedAt, same);
      expect(await db.indicatorDao.forCohort(a), hasLength(21));
    });

    test('a placeholder curve gives no baseline and no k', () async {
      await start();
      final a = await cohort();
      goTo(60);
      await past(a, 0, 60, (_) => 70);
      await runner.run();

      final row = await indicators(a, 60);
      expect(
        (row.expected, row.residual, row.ewma, row.status),
        (null, null, null, null),
      );
      expect((await db.breedProfileDao.all()).single.calibrationK, isNull);
    });

    test('a move recomputes both cohorts; closing ends the rows', () async {
      await start();
      final a = await cohort(), b = await cohort(name: 'Kandang B');
      goTo(10);
      await past(a, 0, 10, (_) => 50);
      await past(b, 0, 10, (_) => 50);
      await runner.run();

      await store.addEvent(
        cohortId: a,
        date: day(8),
        type: EventType.moved,
        count: 50,
        toCohortId: b,
      );
      await runner.run();
      expect((await indicators(a, 9)).hdp, 100);
      expect((await indicators(b, 9)).hdp, closeTo(100 / 3, 1e-9));

      await store.closeCohort(a);
      goTo(12);
      await runner.run();
      expect(await db.indicatorDao.forCohort(a), hasLength(11));
      expect(await db.indicatorDao.forCohort(b), hasLength(13));
    });
  });

  group('O-01 early warning', () {
    test('once per drop, over many saves, gaps and a restart', () async {
      await start();
      final a = await cohort();
      await live(a, 0, 21, step);
      expect(shown, isEmpty);

      await live(a, 22, 23, step);
      expect(shown.single.date, day(22));
      expect(shown.single.cohortId, a);
      expect(shown.single.drop, closeTo(60 / 7, 1e-9));
      expect((await indicators(a, 22)).status, CohortStatus.turun);

      // Day 24 is not recorded; the drop goes on after it.
      await live(a, 25, 26, step);
      // Saving the same day again, and again after a restart.
      await runner.run();
      runner = newRunner();
      await runner.run();
      expect(shown, hasLength(1));
      final entry = (await warnings()).single;
      expect(entry.refId, '$a/2026-01-23');
      expect(entry.paramVersion, 'alerts:1,bn:1,thresholds:1');
      expect(entry.model, isNull);

      // Level again at 40%, then a second drop: one more warning.
      await live(a, 27, 45, step);
      expect(shown, hasLength(1));
      await live(a, 46, 50, (_) => 10);
      expect(shown, hasLength(2));
      expect(await warnings(), hasLength(2));
    });

    test('old history stays quiet; a recent drop is raised once', () async {
      await start();
      final a = await cohort();
      goTo(60);
      Future<void> import(int from, int to, int Function(int) count) async {
        final csv = [
          'tanggal;telur_utuh;telur_retak',
          for (var d = from; d <= to; d++)
            '${day(d).toIso8601String().substring(0, 10)};${count(d)};0',
        ].join('\n');
        final report = await checkHistory(store, a, utf8.encode(csv));
        await importHistory(store, a, report);
        await runner.run();
      }

      await import(0, 40, step);
      expect((await indicators(a, 23)).status, CohortStatus.turun);
      expect(shown, isEmpty);

      await import(41, 60, (d) => d < 58 ? 40 : 5);
      expect(shown.single.date, day(60));
      await runner.run();
      expect(shown, hasLength(1));
    });

    test('a closed cohort is not warned about', () async {
      await start();
      final a = await cohort();
      goTo(23);
      await past(a, 0, 23, step);
      await store.closeCohort(a);
      await runner.run();
      expect(shown, isEmpty);
    });

    test(
      'with a real curve k is fitted once and a slow decline warns',
      () async {
        await start(realCurve: true);
        final a = await cohort(); // age 30..60 weeks: the curve is flat at 70
        Future<double?> k() async =>
            (await db.breedProfileDao.all()).single.calibrationK;

        // Four weeks must lie a clean window (14 days) in the past: day 41.
        await live(a, 0, 40, (_) => 63);
        expect(await k(), isNull);
        await live(a, 41, 41, (_) => 63);
        expect(await k(), closeTo(0.9, 1e-9));
        expect((await db.auditLogDao.ofKind(calibrationKind)), hasLength(1));
        expect((await indicators(a, 41)).status, CohortStatus.normal);

        // Half an egg less per day: never 5 points in a week.
        await live(a, 42, 90, (d) => 63 - (d - 41) ~/ 2);
        expect(shown.single.drop, isNull);
        expect(await k(), closeTo(0.9, 1e-9));
        expect((await indicators(a, 90)).status, CohortStatus.turun);
      },
    );
  });

  test('M1 D-2 a move between kandang is a disturbance for k', () async {
    await start(realCurve: true);
    final a = await cohort();
    Future<String> cage(String name) => store.cages.add((
      name: name,
      capacity: 200,
      areaM2: null,
      type: null,
      note: null,
    ));
    final from = await cage('Petak 1');
    final to = await cage('Petak 2');
    await store.cages.place(a, [
      (cageId: from, create: null, birds: 100),
    ], date: day(0));
    await live(a, 0, 19, (_) => 63);
    goTo(20);
    await store.cages.move(
      fromCageId: from,
      toCageId: to,
      birds: 1,
      date: day(20),
    );
    // Without the move k is fitted on day 41.
    await live(a, 20, 41, (_) => 63);

    expect((await db.breedProfileDao.all()).single.calibrationK, isNull);
  });

  group('O-01 failures', () {
    test('a warning that cannot be shown is tried again', () async {
      await start();
      final a = await cohort();
      goTo(22);
      await past(a, 0, 22, step);

      await newRunner(notify: (_) async => false).run();
      await newRunner(notify: (_) async => throw StateError('plugin')).run();
      expect(await warnings(), isEmpty);
      // diskParams cannot assess the case, which is logged apart.
      expect(
        logged
            .where((l) => !l.contains('case not assessed'))
            .where((l) => !l.contains('sudden deaths not checked'))
            .single,
        contains('early warning not raised'),
      );
      expect((await indicators(a, 22)).status, CohortStatus.turun);
      expect(await db.dailyRecordDao.forCohort(a), hasLength(23));

      await runner.run();
      expect(shown, hasLength(1));
    });

    test('two runs at once warn once and fit k once', () async {
      await start(realCurve: true);
      final a = await cohort();
      goTo(60);
      await past(a, 0, 60, (d) => d < 58 ? 63 : 20);
      final slow = newRunner(
        notify: (n) async {
          await Future<void>.delayed(const Duration(milliseconds: 50));
          shown.add(n);
          return true;
        },
      );

      await Future.wait([slow.run(), slow.run()]);

      expect(shown, hasLength(1));
      expect(await warnings(), hasLength(1));
      expect(await db.auditLogDao.ofKind(calibrationKind), hasLength(1));
    });

    test('a failing run neither loses nor blocks the saved record', () async {
      clock = MovingClock();
      db = AppDatabase(NativeDatabase.memory(), clock: clock);
      addTearDown(db.close);
      // No alerts file, so every run throws.
      final broken = [
        for (final f in diskParams())
          if (f.kind != ParamKind.alerts) f,
      ];
      store = await newFarm(db, broken);
      final a = await cohort();
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => broken),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          alertNotifierProvider.overrideWithValue(const NoNotifications()),
        ],
      );
      addTearDown(container.dispose);
      final controller = container.read(recordControllerProvider);

      await controller.write((s) => s.saveDay(a, day(1), values(eggsWhole: 9)));
      await controller.recompute(); // completes although the run throws

      expect((await db.dailyRecordDao.forDay(a, day(1)))!.eggsWhole, 9);
      expect(await db.indicatorDao.forCohort(a), isEmpty);
      await expectLater(
        DailyRunner(db, farmId: store.farmId, notify: (_) async => true).run(),
        throwsStateError,
      );
    });

    test('a run that fails half way leaves no partial cache', () async {
      await start();
      final a = await cohort();
      goTo(5);
      await past(a, 0, 5, (_) => 70);
      await db.customStatement(
        "CREATE TRIGGER boom BEFORE INSERT ON indicator_daily "
        "WHEN NEW.date = '2026-01-04' BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      await expectLater(runner.run(), throwsA(anything));
      expect(await db.indicatorDao.forCohort(a), isEmpty);
      expect(await db.dailyRecordDao.forCohort(a), hasLength(6));

      await db.customStatement('DROP TRIGGER boom');
      await runner.run(); // the queue is not stuck on the failed run
      expect(await db.indicatorDao.forCohort(a), hasLength(6));
    });
  });

  test('O-01 the wording carries the date and the domain number', () {
    AlertNotice notice(double? drop, [String? name = 'Kandang A']) => (
      cohortId: 'x',
      cohortName: name,
      date: DateTime.utc(2026, 3, 9),
      drop: drop,
    );

    final sudden = alertText(l10n, notice(8.5714));
    expect(sudden.title, 'Produksi telur Kandang A turun');
    expect(
      alertText(l10n, notice(null, null)).title,
      'Produksi telur kelompok ini turun',
    );
    expect(sudden.body, contains('09/03/2026'));
    expect(sudden.body, contains('8,6 poin'));
    expect(
      alertText(l10n, notice(null)).body,
      contains('di bawah perkiraan untuk kelompok ini'),
    );
  });
}
