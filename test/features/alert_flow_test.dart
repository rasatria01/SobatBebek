// O-01 early warning in the app (T1-10): a save raises it, a tap opens the
// cohort.
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';

import '../support/record_app.dart';

class _FakeNotifications implements AlertNotifier {
  final shown = <AlertNotice>[];
  late void Function(String payload) tap;

  @override
  Future<void> start(void Function(String payload) open) async => tap = open;

  @override
  Future<bool> show(AlertNotice notice) async {
    shown.add(notice);
    return true;
  }

  @override
  Future<bool> refer(ReferralNotice notice) async => true;

  @override
  Future<bool> remind(Reminder reminder) async => true;

  @override
  Future<bool> requestPermission() async => true;
}

void main() {
  testWidgets('O-01 the run is made up at start and on coming back', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final store = await newFarm(db, diskParams());
    final a = await newCohort(store);
    await store.saveDay(a, today, values(eggsWhole: 70, eggsCracked: 0));
    expect(await db.indicatorDao.forCohort(a), isEmpty);

    await pumpRecordApp(tester, db, params: diskParams());
    expect((await db.indicatorDao.forDay(a, today))!.hdp, 70);

    await store.saveDay(a, today, values(eggsWhole: 50, eggsCracked: 0));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect((await db.indicatorDao.forDay(a, today))!.hdp, 50);
  });

  testWidgets('O-01 O-03 saving a bad day warns; the tap opens its case', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final store = await newFarm(db, diskParams());
    // Arrived on 22 February, so ΔHDP7 exists today, 10 March.
    final a = await store.createCohort(
      name: 'Kandang A',
      breedId: 'placeholder',
      arrivalDate: DateTime.utc(2026, 2, 22),
      ageAtArrivalWk: 30,
      startCount: 100,
    );
    for (var d = 22; d < 22 + 16; d++) {
      await store.saveDay(
        a,
        DateTime.utc(2026, 2, d),
        values(eggsWhole: 70, eggsCracked: 0),
      );
    }
    final phone = _FakeNotifications();
    await pumpRecordApp(tester, db, params: diskParams(), notifications: phone);

    await openTab(tester, l10n.navDaily);
    await tapText(tester, 'Kandang A');
    await type(tester, l10n.eggsWhole, '10');
    await type(tester, l10n.eggsCracked, '0');
    await tapText(tester, l10n.save);

    expect(phone.shown.single.cohortName, 'Kandang A');
    expect(find.text(l10n.chartTitle('Kandang A')), findsNothing);
    phone.tap(phone.shown.single.cohortId);
    await tester.pumpAndSettle();
    // These files cannot judge a case: it says so, and leads to the charts.
    expect(find.text(l10n.caseNotJudged), findsOneWidget);
    await tapText(tester, l10n.dashboardOpen);
    expect(find.text(l10n.chartTitle('Kandang A')), findsOneWidget);
  });

  testWidgets('O-01 O-03 a warning of a cohort without a case opens its '
      'charts', (tester) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final a = await newCohort(await newFarm(db, diskParams()));
    final phone = _FakeNotifications();
    await pumpRecordApp(tester, db, params: diskParams(), notifications: phone);
    phone.tap(a);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chartTitle('Kandang A')), findsOneWidget);
  });
}
