// D-07 daily job and reminders: what is raised from the stored records, what is
// scheduled, and a second connection to the same file.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/background/daily_job.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/background/scheduler.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/open.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';

import '../../support/record_app.dart';

class _Phone extends NoNotifications {
  bool allowed = true;
  final reminders = <Reminder>[];

  @override
  Future<bool> remind(Reminder reminder) async {
    if (allowed) reminders.add(reminder);
    return allowed;
  }
}

class _Scheduler implements JobScheduler {
  final asked = <(DateTime, bool)>[];

  @override
  Future<void> schedule(
    DateTime at, {
    required DateTime now,
    bool replace = false,
  }) async => asked.add((at, replace));
}

void main() {
  late MovingClock clock;
  late AppDatabase db;
  late RecordStore store;
  late _Phone phone;

  /// [hour] in Jakarta, [days] days after 10 March 2026.
  void goTo(int hour, {int days = 0}) =>
      clock.now = DateTime.utc(2026, 3, 10 + days, hour - 7);

  setUp(() async {
    clock = MovingClock();
    goTo(9);
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    phone = _Phone();
  });

  Future<void> remind({bool backup = true}) => sendReminders(
    db,
    farmId: store.farmId,
    notify: phone.remind,
    backup: backup,
  );

  ProviderContainer jobContainer(JobScheduler scheduler) {
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => diskParams()),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        alertNotifierProvider.overrideWithValue(phone),
        jobSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  List<List<String>> evenings() => [
    for (final r in phone.reminders)
      if (r is EveningReminder) r.cohortNames,
  ];

  test('D-07 names the cohorts without a record for today, once', () async {
    final a = await newCohort(store);
    await newCohort(store, name: 'Kandang B');
    final closed = await newCohort(store, name: 'Kandang C');
    await store.closeCohort(closed);
    await store.saveDay(a, today, values(eggsWhole: 0));

    goTo(17);
    await remind();
    expect(phone.reminders, isEmpty);

    goTo(18);
    await remind();
    await remind();
    expect(evenings(), [
      ['Kandang B'],
    ]);
    final entry = (await db.auditLogDao.ofKind(eveningReminderKind)).single;
    expect((entry.refId, entry.paramVersion), ('2026-03-10', 'reminders:1'));
  });

  test('D-07 silent when every active cohort is recorded', () async {
    final a = await newCohort(store);
    await store.saveDay(a, today, values(deaths: 0));
    goTo(19);
    await remind();
    expect(phone.reminders, isEmpty);
  });

  test('D-07 a day holding only moved birds still lacks its record', () async {
    await newCohort(store);
    final a = (await db.cohortDao.all()).single.id;
    await store.addEvent(
      cohortId: a,
      date: today,
      type: EventType.birdsAdded,
      count: 5,
    );
    goTo(18);
    await remind();
    expect(evenings(), hasLength(1));
  });

  test('D-07 a reminder that could not be shown is tried again', () async {
    await newCohort(store);
    goTo(18);
    phone.allowed = false;
    await remind();
    expect(await db.auditLogDao.ofKind(eveningReminderKind), isEmpty);
    phone.allowed = true;
    await remind();
    expect(evenings(), hasLength(1));
  });

  test('D-07 backup: seven days after setup, then after a backup', () async {
    await newCohort(store);
    int backups() => phone.reminders.whereType<BackupReminder>().length;
    Future<void> on(int days) async {
      goTo(18, days: days);
      await remind();
    }

    await on(6);
    expect(backups(), 0);
    await on(7);
    await on(8);
    expect(backups(), 1);
    await recordBackup(db, store.farmId);
    await on(14);
    expect(backups(), 1);
    await on(15);
    expect(backups(), 2);
  });

  test('D-07 T1-13 the backup reminder is on', () async {
    await newCohort(store);
    goTo(18, days: 30);
    await sendReminders(db, farmId: store.farmId, notify: phone.remind);
    expect(phone.reminders.whereType<BackupReminder>(), hasLength(1));
  });

  test('D-07 no backup reminder before the first cohort', () async {
    goTo(18, days: 30);
    await remind();
    expect(phone.reminders, isEmpty);
  });

  test('D-07 the job asks for tomorrow, recomputes and reminds', () async {
    final a = await newCohort(store);
    await store.saveDay(a, yesterday, values(eggsWhole: 70, eggsCracked: 0));
    final scheduler = _Scheduler();
    final container = jobContainer(scheduler);

    goTo(18);
    await runDailyJob(container);

    expect(scheduler.asked.toSet(), {(DateTime.utc(2026, 3, 11, 11), false)});
    expect((await db.indicatorDao.forDay(a, yesterday))!.hdp, 70);
    expect(evenings(), hasLength(1));

    // A new time replaces what was asked for.
    scheduler.asked.clear();
    await container.read(recordControllerProvider).setReminderMinute(19 * 60);
    expect(scheduler.asked, [(DateTime.utc(2026, 3, 10, 12), true)]);
    expect(await reminderMinute(db, store.farmId), 19 * 60);
  });

  test(
    'D-07 a failed recompute still reminds, then asks for a retry',
    () async {
      final a = await newCohort(store);
      await store.saveDay(a, yesterday, values(eggsWhole: 70));
      await db.customStatement(
        "CREATE TRIGGER boom BEFORE INSERT ON indicator_daily "
        "BEGIN SELECT RAISE(ABORT, 'boom'); END",
      );
      final scheduler = _Scheduler();

      goTo(18);
      await expectLater(
        runDailyJob(jobContainer(scheduler)),
        throwsA(predicate((e) => '$e'.contains('boom'))),
      );

      expect(scheduler.asked, hasLength(1));
      expect(evenings(), hasLength(1));
    },
  );

  test(
    'D-07 app and job on one file: one warning logged, no failure',
    () async {
      final dir = Directory.systemTemp.createTempSync('sb_d07');
      final file = File('${dir.path}/db.sqlite');
      AppDatabase open() => AppDatabase(
        // Each in an isolate of its own, as on the phone.
        NativeDatabase.createInBackground(file, setup: shareDatabaseFile),
        clock: clock,
      );
      final app = open();
      final appStore = await newFarm(app, diskParams());
      // Arrived 22 February, so ΔHDP7 exists on 10 March: a sudden drop.
      final a = await appStore.createCohort(
        name: 'Kandang A',
        breedId: 'placeholder',
        arrivalDate: DateTime.utc(2026, 2, 22),
        ageAtArrivalWk: 30,
        startCount: 100,
      );
      for (var d = 22; d <= 38; d++) {
        await appStore.saveDay(
          a,
          DateTime.utc(2026, 2, d),
          values(eggsWhole: d < 38 ? 70 : 10, eggsCracked: 0),
        );
      }
      final job = open();
      addTearDown(() async {
        await app.close();
        await job.close();
        dir.deleteSync(recursive: true);
      });
      var shown = 0;
      Future<void> run(AppDatabase on) => DailyRunner(
        on,
        farmId: appStore.farmId,
        notify: (_) async {
          shown++;
          return true;
        },
      ).run();

      await Future.wait([
        run(app),
        run(job),
        appStore.saveDay(a, today, values(eggsWhole: 10, eggsCracked: 0)),
      ]);
      await run(job);

      expect(shown, greaterThanOrEqualTo(1));
      final logged = await app.auditLogDao.ofKind(earlyWarningKind);
      expect(logged.map((e) => e.refId).toSet(), hasLength(logged.length));
      final mode = await job.customSelect('PRAGMA journal_mode').getSingle();
      expect(mode.data.values.single, 'wal');
    },
  );
}
