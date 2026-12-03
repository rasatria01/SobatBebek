// P1 entry screens (T1-08 · D-01, D-02, D-03, P-01): prefill, validation,
// events and closing.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/event_screen.dart';

import '../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late String a;

  Future<void> seed([Clock clock = const FixedClock()]) async {
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    store = await newFarm(db, diskParams());
    a = await newCohort(store);
  }

  Future<void> start(WidgetTester tester) async {
    usePhone(tester);
    await pumpRecordApp(tester, db, params: diskParams());
  }

  Future<DailyRecord?> todays() => db.dailyRecordDao.forDay(a, today);

  group('P1 D-02 prefill', () {
    testWidgets('feed comes from yesterday; empty fields stay null', (
      tester,
    ) async {
      await seed();
      await store.saveDay(a, yesterday, values(eggsWhole: 60, feedKg: 16.5));
      await start(tester);
      await tapText(tester, 'Kandang A');

      expect(textOf(tester, l10n.feedKg), '16,5');
      expect(find.text(l10n.feedFromYesterday), findsOneWidget);
      for (final label in [l10n.eggsWhole, l10n.deaths, l10n.birdsAddedField]) {
        expect(textOf(tester, label), isEmpty);
      }
      expect(
        tester.widget<TextField>(field(l10n.eggsWhole)).keyboardType,
        TextInputType.number,
      );

      await type(tester, l10n.eggsWhole, '61');
      await tapText(tester, l10n.save);

      final r = (await todays())!;
      expect((r.eggsWhole, r.feedKg), (61, 16.5));
      expect(
        (r.eggsCracked, r.deaths, r.culls, r.added, r.note),
        (null, null, null, null, null),
      );
    });

    testWidgets('no feed yesterday, so none is made up', (tester) async {
      await seed();
      // Two days ago does not count.
      await store.saveDay(a, DateTime.utc(2026, 3, 8), values(feedKg: 16));
      await start(tester);
      await tapText(tester, 'Kandang A');

      expect(textOf(tester, l10n.feedKg), isEmpty);
      expect(find.text(l10n.feedFromYesterday), findsNothing);
    });

    testWidgets('a saved day shows what was saved, not yesterday', (
      tester,
    ) async {
      await seed();
      await store.saveDay(a, yesterday, values(feedKg: 16.5));
      await store.saveDay(a, today, values(eggsWhole: 0));
      await start(tester);
      await tapText(tester, 'Kandang A');

      expect(textOf(tester, l10n.eggsWhole), '0');
      expect(textOf(tester, l10n.feedKg), isEmpty);
    });

    testWidgets('birds added by an event show in the day and are not doubled', (
      tester,
    ) async {
      await seed();
      await store.saveDay(a, yesterday, values(feedKg: 16.5));
      await store.addEvent(
        cohortId: a,
        date: today,
        type: EventType.birdsAdded,
        count: 20,
      );
      await start(tester);
      expect(find.textContaining(l10n.notRecordedToday), findsOneWidget);
      await tapText(tester, 'Kandang A');

      expect(textOf(tester, l10n.birdsAddedField), '20');
      expect(textOf(tester, l10n.feedKg), '16,5');
      expect(find.text(l10n.dayFlagged), findsNothing);
      // Nothing typed: yesterday's feed alone is not recorded.
      await tapText(tester, l10n.save);
      expect(find.text(l10n.dayEmpty), findsOneWidget);
      expect((await todays())!.feedKg, isNull);

      await type(tester, l10n.eggsWhole, '60');
      await tapText(tester, l10n.save);

      final r = (await todays())!;
      expect((r.added, r.feedKg, r.flags), (20, 16.5, '[]'));
      expect(find.textContaining(l10n.liveBirds(120)), findsOneWidget);
    });

    testWidgets('an untouched prefill alone is not saved', (tester) async {
      await seed();
      await store.saveDay(a, yesterday, values(feedKg: 16.5));
      await start(tester);
      await tapText(tester, 'Kandang A');
      await tapText(tester, l10n.save);

      expect(find.text(l10n.dayEmpty), findsOneWidget);
      expect(await todays(), isNull);

      // Typed by the farmer, even with the same value, it is an observation.
      await type(tester, l10n.feedKg, '16');
      await type(tester, l10n.feedKg, '16,5');
      await tapText(tester, l10n.save);
      expect((await todays())!.feedKg, 16.5);
    });

    testWidgets('a feed cleared on purpose stays cleared', (tester) async {
      await seed();
      await store.saveDay(a, yesterday, values(feedKg: 16.5));
      await store.addEvent(
        cohortId: a,
        date: today,
        type: EventType.birdsAdded,
        count: 20,
      );
      await start(tester);
      await tapText(tester, 'Kandang A');
      await type(tester, l10n.feedKg, '');
      await tapText(tester, l10n.save);
      await tapText(tester, 'Kandang A');

      expect(textOf(tester, l10n.feedKg), isEmpty);
      expect(textOf(tester, l10n.birdsAddedField), '20');
      expect(find.text(l10n.feedFromYesterday), findsNothing);
    });
  });

  testWidgets('P1 D-02 the list is read again when the app comes back', (
    tester,
  ) async {
    await seed();
    await start(tester);
    expect(find.textContaining(l10n.notRecordedToday), findsOneWidget);

    await store.saveDay(a, today, values(eggsWhole: 50));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(find.textContaining(l10n.notRecordedToday), findsNothing);
  });

  group('P1 P-01 validation', () {
    testWidgets('a warning names the field and needs a second tap', (
      tester,
    ) async {
      await seed();
      await start(tester);
      await tapText(tester, 'Kandang A');
      await type(tester, l10n.eggsWhole, '101');
      await type(tester, l10n.deaths, '102');
      await type(tester, l10n.feedKg, '40'); // 400 g per bird
      await tapText(tester, l10n.save);

      expect(find.text(l10n.warnEggs(100)), findsOneWidget);
      expect(find.text(l10n.warnDeaths(100)), findsOneWidget);
      expect(find.text(l10n.warnFeed(400, 80, 250)), findsOneWidget);
      expect(await todays(), isNull);

      await tapText(tester, l10n.saveAnyway);

      expect(
        (await todays())!.flags,
        '["eggs_over_live","deaths_over_live","feed_out_of_band"]',
      );
    });

    testWidgets('an edit after the first tap asks again', (tester) async {
      await seed();
      await start(tester);
      await tapText(tester, 'Kandang A');
      await type(tester, l10n.eggsWhole, '101');
      await tapText(tester, l10n.save);
      await type(tester, l10n.eggsWhole, '102');

      expect(find.text(l10n.warnEggs(100)), findsNothing);
      await tapText(tester, l10n.save);
      expect(await todays(), isNull);

      // Corrected: saved at once, without a flag.
      await type(tester, l10n.eggsWhole, '90');
      await tapText(tester, l10n.save);
      expect((await todays())!.flags, '[]');
    });

    testWidgets('an empty day and unreadable feed are not saved', (
      tester,
    ) async {
      await seed();
      await start(tester);
      await tapText(tester, 'Kandang A');
      await tapText(tester, l10n.save);
      expect(find.text(l10n.dayEmpty), findsOneWidget);

      await type(tester, l10n.feedKg, '1,2,3');
      await tapText(tester, l10n.save);
      expect(find.text(l10n.feedInvalid), findsOneWidget);
      expect(await todays(), isNull);
    });
  });

  group('P1 D-02 unsaved values', () {
    Future<void> openDay(WidgetTester tester) async {
      await seed();
      await start(tester);
      await tapText(tester, 'Kandang A');
    }

    testWidgets('picking the date already shown keeps them', (tester) async {
      await openDay(tester);
      await type(tester, l10n.eggsWhole, '61');
      await pickDay(tester, l10n.date, 10);

      expect(find.text(l10n.discardTitle), findsNothing);
      expect(textOf(tester, l10n.eggsWhole), '61');
    });

    testWidgets('another date asks before discarding them', (tester) async {
      await openDay(tester);
      await type(tester, l10n.eggsWhole, '61');
      await pickDay(tester, l10n.date, 9);
      await tapText(tester, 'Batal');
      expect(textOf(tester, l10n.eggsWhole), '61');

      await pickDay(tester, l10n.date, 9);
      await tapText(tester, l10n.discard);
      expect(textOf(tester, l10n.eggsWhole), isEmpty);
      expect(await db.dailyRecordDao.all(), isEmpty);
    });

    testWidgets('an unchanged form changes date and leaves at once', (
      tester,
    ) async {
      await openDay(tester);
      await pickDay(tester, l10n.date, 9);
      expect(find.text(l10n.discardTitle), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(l10n.cohortNew), findsOneWidget);
    });

    testWidgets('back asks before discarding them', (tester) async {
      await openDay(tester);
      await type(tester, l10n.note, 'hujan');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapText(tester, 'Batal');
      expect(textOf(tester, l10n.note), 'hujan');

      // The system back button.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tapText(tester, l10n.discard);
      expect(find.text(l10n.cohortNew), findsOneWidget);
      expect(await db.dailyRecordDao.all(), isEmpty);
    });
  });

  testWidgets('P1 D-02 after midnight, save names the date and asks again', (
    tester,
  ) async {
    final clock = MovingClock();
    await seed(clock);
    await start(tester);
    await tapText(tester, 'Kandang A');
    await type(tester, l10n.eggsWhole, '101');
    await tapText(tester, l10n.save);
    expect(find.text(l10n.warnEggs(100)), findsOneWidget);

    clock.now = clock.now.add(const Duration(days: 1));
    // The warnings changed, so this tap only shows them again.
    await tapText(tester, l10n.saveAnyway);
    final date = MaterialLocalizations.of(tester.element(field(l10n.eggsWhole)))
        .formatFullDate(today);
    expect(find.text(l10n.warnDayChanged(date)), findsOneWidget);
    expect(textOf(tester, l10n.eggsWhole), '101');
    expect(await db.dailyRecordDao.all(), isEmpty);

    await tapText(tester, l10n.saveAnyway);
    final r = (await db.dailyRecordDao.all()).single;
    expect((r.date, r.flags), (today, '["eggs_over_live"]'));
  });

  testWidgets('P1 P-01 an earlier day that empties a later one warns', (
    tester,
  ) async {
    await seed();
    await store.saveDay(a, today, values(deaths: 90));
    await start(tester);
    await tapText(tester, 'Kandang A');
    await pickDay(tester, l10n.date, 9);
    await type(tester, l10n.deaths, '20'); // 100 - 20 - 90 < 0
    await tapText(tester, l10n.save);

    expect(find.text(l10n.warnCulls), findsOneWidget);
    await tapText(tester, l10n.saveAnyway);
    expect(
      (await db.dailyRecordDao.forDay(a, yesterday))!.flags,
      '["culls_over_live"]',
    );
  });

  group('P1 D-01 D-03 cohorts and events', () {
    Future<void> openCohort(WidgetTester tester) async {
      await tester.tap(find.byTooltip(l10n.cohortDetails).first);
      await tester.pumpAndSettle();
    }

    Future<void> openEvent(WidgetTester tester) async {
      await openCohort(tester);
      await tapText(tester, l10n.eventNew);
    }

    testWidgets('adding birds on top of recorded ones needs a second tap', (
      tester,
    ) async {
      await seed();
      await store.saveDay(a, today, values(added: 10));
      await start(tester);
      await openEvent(tester);
      await tapText(tester, l10n.eventBirdsAdded);
      await type(tester, l10n.birdCount, '5');
      await tapText(tester, l10n.save);

      expect(find.text(l10n.warnAlreadyIn(10)), findsOneWidget);
      expect((await todays())!.added, 10);

      await tapText(tester, l10n.saveAnyway);
      expect((await todays())!.added, 15);
      expect(find.text(l10n.liveBirds(115)), findsOneWidget);
    });

    testWidgets('moving more birds than present is saved flagged', (
      tester,
    ) async {
      await seed();
      final b = await newCohort(store, name: 'Kandang B');
      await start(tester);
      await openEvent(tester);
      await tapText(tester, l10n.eventMoved);
      await type(tester, l10n.birdCount, '101');
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tapText(tester, 'Kandang B');
      await tapText(tester, l10n.save);
      expect(find.text(l10n.warnMoveOverLive), findsOneWidget);

      await tapText(tester, l10n.saveAnyway);
      expect((await todays())!.flags, '["event_only","culls_over_live"]');
      expect((await db.dailyRecordDao.forDay(b, today))!.added, 101);
    });

    testWidgets('a move says what the target already has', (tester) async {
      await seed();
      final b = await newCohort(store, name: 'Kandang B');
      await store.saveDay(b, today, values(added: 7));
      await start(tester);
      await openEvent(tester);
      await tapText(tester, l10n.eventMoved);
      await type(tester, l10n.birdCount, '3');
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tapText(tester, 'Kandang B');
      await tapText(tester, l10n.save);

      expect(find.text(l10n.warnAlreadyInTarget(7)), findsOneWidget);
    });

    testWidgets('each event type is offered; a log entry moves no birds', (
      tester,
    ) async {
      await seed();
      await start(tester);
      await openEvent(tester);
      for (final t in EventType.values) {
        expect(find.text(eventLabel(l10n, t)), findsOneWidget);
      }
      await tapText(tester, eventLabel(l10n, EventType.vaccination));
      expect(field(l10n.birdCount), findsNothing);
      await tapText(tester, l10n.save);

      expect((await db.eventDao.all()).single.type, EventType.vaccination);
      expect(await todays(), isNull);
      expect(
        find.text(eventLabel(l10n, EventType.vaccination)),
        findsOneWidget,
      );
    });

    testWidgets('closing asks first, then the cohort leaves daily entry', (
      tester,
    ) async {
      await seed();
      await start(tester);
      await openCohort(tester);
      await tapText(tester, l10n.cohortClose);
      expect(find.text(l10n.cohortCloseTitle('Kandang A')), findsOneWidget);
      await tapText(tester, l10n.cohortClose);

      expect(find.text(l10n.cohortsEmpty), findsOneWidget);
      expect(find.text(l10n.cohortsClosed), findsOneWidget);
      await tapText(tester, 'Kandang A');
      expect(find.text(l10n.cohortIsClosed), findsOneWidget);
      expect(find.text(l10n.dayEntry), findsNothing);
    });
  });
}
