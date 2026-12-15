// O-05 K4 decision service: a decision on a ranked case, its day 7 and day 14
// checks from the stored records, the counts and the closing of the case.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/decision_service.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';

import '../../support/record_app.dart';

const _noRedFlag = (
  nerve: null,
  bleeding: true,
  breathing: null,
  asksForTreatment: null,
);

void main() {
  late AppDatabase db;
  late RecordStore store;
  late MovingClock clock;
  late List<String> logged;
  late String cohort;

  final arrival = DateTime.utc(2026, 1, 1);
  DateTime day(int d) => arrival.add(Duration(days: d));
  // 19:00 in Jakarta, after the reminder time.
  void goTo(int d) => clock.now = day(d).add(const Duration(hours: 12));

  Future<void> run() => DailyRunner(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    notify: (_) async => false,
    log: Logger(sink: logged.add),
  ).run();

  CaseService cases() => CaseService(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    log: Logger(sink: logged.add),
  );

  DecisionService service() => DecisionService(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    log: Logger(sink: logged.add),
  );

  Future<void> eggs(int d, int count, {int? deaths}) => store.saveDay(
    cohort,
    day(d),
    values(eggsWhole: count, eggsCracked: 0, deaths: deaths),
  );

  Future<CaseRecord> only() async => (await db.caseDao.all()).single;

  Future<ActionId> top() async => (await db.recommendationDao.all())
      .singleWhere((r) => r.rank == 1)
      .actionId;

  /// A cohort of 100 at 70% for three weeks, then 40%: its case on day 22, its
  /// questions answered "don't know". With [baseline] the breed curve of
  /// curves v2 is used with k = 1: 61.5% in week 33, 68.5% in week 35.
  Future<void> start({
    bool baseline = true,
    bool answered = true,
    int? price = 2000,
  }) async {
    clock = MovingClock();
    goTo(0);
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    store = await newFarm(db, [
      ...caseParams(),
      if (baseline)
        (
          kind: ParamKind.curves,
          version: 2,
          text: File('assets/params/curves_v2.json').readAsStringSync(),
        ),
    ]);
    await db.farmDao.edit(
      store.farmId,
      FarmsCompanion(eggPriceRp: Value(price)),
    );
    logged = [];
    cohort = await store.createCohort(
      name: 'Kandang A',
      breedId: baseline ? 'umum' : 'placeholder',
      arrivalDate: arrival,
      ageAtArrivalWk: 30,
      startCount: 100,
    );
    if (baseline) {
      final breed = (await db.cohortDao.byId(cohort))!.breedProfileId!;
      await db.breedProfileDao.edit(
        breed,
        const BreedProfilesCompanion(calibrationK: Value(1)),
      );
    }
    goTo(22);
    for (var d = 0; d <= 22; d++) {
      await eggs(d, d < 21 ? 70 : 40);
    }
    await run();
    while (answered && (await only()).status == CaseStatus.asked) {
      final row = await only();
      final question = assessmentFromJson(jsonDecode(row.posteriorJson!))
          .question!;
      await cases().answer(row.id, question, QuestionAnswer.unknown);
    }
  }

  Future<void> decide([
    DecisionChoice choice = DecisionChoice.accept,
    String? reason,
  ]) async => service().decide(
    (await only()).id,
    choice: choice,
    action: await top(),
    reason: reason,
  );

  /// Records days 23..[until] at [count] eggs, each followed by a run.
  Future<void> live(int until, int count) async {
    for (var d = 23; d <= until; d++) {
      goTo(d);
      await eggs(d, count);
      await run();
    }
  }

  Future<List<Outcome>> outcomes() async =>
      (await db.outcomeDao.all())..sort((a, b) => a.checkDay - b.checkDay);

  test('O-05 a decision is stored once, with its audit entry', () async {
    await start();
    expect((await only()).status, CaseStatus.recommended);
    await decide(DecisionChoice.modify, '  pakan ditambah sore saja  ');
    final d = (await db.decisionDao.all()).single;
    expect(
      (d.choice, d.actionId, d.reason),
      (DecisionChoice.modify, await top(), 'pakan ditambah sore saja'),
    );
    expect(await db.auditLogDao.ofKind(decisionKind), hasLength(1));
    await expectLater(decide(), throwsStateError);
    expect(await db.decisionDao.all(), hasLength(1));
    final view = (await service().view((await only()).id))!;
    expect(view.checks.map((c) => (c.day, c.date, c.outcome)), [
      (7, day(29), null),
      (14, day(36), null),
    ]);
  });

  test('O-05 R4 wording that may not be stored is refused', () async {
    await start();
    for (final words in [
      'beri ${blockedWord()}',
      'pakan aа',
      'pa​kan',
      'x' * (maxReasonLength + 1),
    ]) {
      await expectLater(
        decide(DecisionChoice.reject, words),
        throwsA(isA<ReasonRefused>()),
      );
    }
    expect(await db.decisionDao.all(), isEmpty);
    expect(await db.auditLogDao.ofKind(decisionKind), isEmpty);
  });

  test(
    'O-05 no decision on a question, another action or a referral',
    () async {
      await start(answered: false);
      expect((await only()).status, CaseStatus.asked);
      await expectLater(decide(), throwsStateError);
      await db.close();
      await start();
      final row = await only();
      final other = ActionId.values.firstWhere((a) => a != ActionId.a1);
      final first = await top();
      await expectLater(
        service().decide(
          row.id,
          choice: DecisionChoice.accept,
          action: first == other ? ActionId.a1 : other,
        ),
        throwsStateError,
      );
      await cases().reportSigns(row.id, _noRedFlag);
      expect(await service().takesDecision(await only()), isFalse);
      await expectLater(decide(), throwsStateError);
      expect(await db.decisionDao.all(), isEmpty);
    },
  );

  test('O-05 K4 with records: two checks, counts and a closed case', () async {
    await start();
    await decide();
    final action = await top();
    // The check day itself is not over yet, its eggs recorded or not.
    await live(29, 80);
    expect(await outcomes(), isEmpty);
    await live(30, 80);
    final first = (await outcomes()).single;
    expect((first.checkDay, first.recovered), (7, null));
    // Days 16..22: five of 70 and two of 40 over 700 bird days.
    expect(first.hdp7Before, closeTo(430 / 7, 1e-9));
    expect(first.hdp7After, closeTo(80, 1e-9));
    expect(await db.learningCountDao.all(), isEmpty);
    expect(await service().countedOutcomes(), isEmpty);

    await live(37, 80);
    final last = (await outcomes()).last;
    expect((last.checkDay, last.recovered), (14, true));
    // (80 - 68.5) - (430/7 - 61.5).
    expect(last.residualDelta, closeTo(11.5 - (430 / 7 - 61.5), 1e-9));
    final row = await only();
    expect(row.status, CaseStatus.closed);

    final causes = assessmentFromJson(jsonDecode(row.posteriorJson!)).causes;
    final utility = jsonDecode(
      File('assets/params/utility_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final counts = await db.learningCountDao.all();
    expect(counts, hasLength(Cause.values.length));
    for (final c in counts) {
      expect(c.actionId, action);
      final dh =
          ((utility['delta_h'] as Map)[action.code] as Map?)?[c.causeId.code]
              as Map?;
      final v = (dh?['v'] as num?)?.toDouble() ?? 0;
      expect(c.alpha, closeTo(10 * v / (v + 2) + causes[c.causeId]!, 1e-9));
      expect(c.beta, closeTo(10 - 10 * v / (v + 2), 1e-9));
    }

    // The same outcome is what T5-01 reads: the action, the posterior, the result.
    final counted = (await service().countedOutcomes()).single;
    expect((counted.action, counted.recovered), (action, true));
    expect(counted.causes, causes);

    // Nothing is counted twice, and the closed case reads back.
    await run();
    await live(39, 80);
    expect(await outcomes(), hasLength(2));
    expect(
      (await db.learningCountDao.all()).map((c) => (c.alpha, c.beta)),
      counts.map((c) => (c.alpha, c.beta)),
    );
    expect(await db.auditLogDao.ofKind(outcomeKind), hasLength(2));
    await cases().verify();
    expect(logged, isEmpty);
  });

  test('O-05 K4 a second outcome adds to the stored counts', () async {
    await start();
    final action = await top();
    final cause = Cause.c1;
    await db.learningCountDao.add(
      LearningCountsCompanion(
        farmId: Value(store.farmId),
        actionId: Value(action),
        causeId: Value(cause),
        alpha: const Value(3),
        beta: const Value(4),
      ),
    );
    await decide();
    // Production stays low: not recovered.
    await live(37, 40);
    final row = await only();
    final pi = assessmentFromJson(jsonDecode(row.posteriorJson!))
        .causes[cause]!;
    final count = (await db.learningCountDao.all()).singleWhere(
      (c) => c.causeId == cause,
    );
    expect(count.alpha, 3);
    expect(count.beta, closeTo(4 + pi, 1e-9));
    expect((await outcomes()).last.recovered, isFalse);
  });

  for (final choice in [DecisionChoice.modify, DecisionChoice.reject]) {
    test('O-05 K4 a plan not taken as offered (${choice.code}) is checked '
        'but not counted', () async {
      await start();
      await decide(choice);
      await live(37, 80);
      expect((await outcomes()).last.recovered, isTrue);
      expect(await db.learningCountDao.all(), isEmpty);
      expect(await service().countedOutcomes(), isEmpty);
      expect((await only()).status, CaseStatus.closed);
    });
  }

  test('O-05 K4 without a baseline the result is unknown', () async {
    await start(baseline: false);
    await decide();
    await live(37, 80);
    final last = (await outcomes()).last;
    expect(last.hdp7After, closeTo(80, 1e-9));
    expect((last.residualDelta, last.recovered), (null, null));
    expect(await db.learningCountDao.all(), isEmpty);
  });

  test('O-05 D-07 without records: a reminder, then unknown', () async {
    await start();
    await decide();
    final sent = <Reminder>[];
    Future<void> remind() => sendReminders(
      db,
      farmId: store.farmId,
      notify: (r) async {
        sent.add(r);
        return true;
      },
      backup: false,
    );
    Iterable<Reminder> checks() => sent.whereType<OutcomeReminder>();

    goTo(28);
    await run();
    await remind();
    expect(checks(), isEmpty);

    goTo(29);
    await run();
    await remind();
    await remind();
    expect(checks(), hasLength(1));
    expect(await outcomes(), isEmpty);

    // Seven days past each check it is kept as unknown.
    goTo(37);
    await run();
    final first = (await outcomes()).single;
    expect((first.checkDay, first.hdp7After, first.recovered), (7, null, null));
    expect((await only()).status, CaseStatus.recommended);

    goTo(44);
    await run();
    expect((await outcomes()).map((o) => o.recovered), [null, null]);
    expect(await db.learningCountDao.all(), isEmpty);
    expect((await only()).status, CaseStatus.closed);
    sent.clear();
    goTo(45);
    await remind();
    expect(checks(), isEmpty);
    expect(logged, isEmpty);
  });

  test('O-05 R4 a referral after the decision stops the checks', () async {
    await start();
    await decide();
    await cases().reportSigns((await only()).id, _noRedFlag);
    await live(44, 80);
    expect(await outcomes(), isEmpty);
    expect(await db.learningCountDao.all(), isEmpty);
    expect((await only()).status, CaseStatus.referred);
    expect(await service().awaitsRecords(), isFalse);
    // A referral after a decision is a state a backup may hold.
    await cases().verify();
  });

  test('O-05 R4 a closed case still takes a red flag', () async {
    await start();
    await decide();
    await live(37, 80);
    expect((await only()).status, CaseStatus.closed);
    await cases().reportSigns((await only()).id, _noRedFlag);
    expect((await only()).status, CaseStatus.referred);
    expect(await db.referralDao.all(), hasLength(1));
    // T5-01: a cohort at the vet no longer counts as evidence.
    expect(await service().countedOutcomes(), isEmpty);
    await cases().verify();
  });

  test('O-05 R4 deaths saved late still refer a closed case', () async {
    await start();
    await decide();
    await live(37, 80);
    final revisions = (await db.caseRevisionDao.all()).length;
    // Nothing new: the closed case is left as it is.
    await run();
    expect(await db.caseRevisionDao.all(), hasLength(revisions));
    await eggs(22, 40, deaths: 5);
    await run();
    expect((await only()).status, CaseStatus.referred);
    await cases().verify();
  });

  test(
    'O-05 a check day without eggs waits until they are filled in',
    () async {
      await start();
      await decide();
      await live(28, 80);
      goTo(31);
      await eggs(30, 80);
      await run();
      // The week around it has enough days, but not the check day itself.
      expect(await outcomes(), isEmpty);
      expect(await service().awaitsRecords(), isTrue);
      await eggs(29, 80);
      await run();
      final first = (await outcomes()).single;
      expect(first.checkDay, 7);
      expect(first.hdp7After, closeTo(80, 1e-9));
    },
  );

  /// A second case of the cohort with its own plan, accepted on day [d].
  Future<void> acceptAnother(int d) async {
    final row = await only();
    final action = await top();
    final id = await db.caseDao.add(
      row.toCompanion(false).copyWith(alertDate: Value(day(23))),
    );
    await db.decisionDao.add(
      DecisionsCompanion(
        farmId: Value(store.farmId),
        caseId: Value(id),
        choice: const Value(DecisionChoice.accept),
        actionId: Value(action),
        decidedAt: Value(day(d).add(const Duration(hours: 3))),
      ),
    );
  }

  for (final (second, counted) in [(25, 0), (36, 0), (37, 2)]) {
    test('O-05 K4 two accepted plans of a cohort, the second on day $second: '
        '$counted counted', () async {
      await start();
      await decide();
      final row = await only();
      await acceptAnother(second);
      await live(second + 15, 80);
      expect(await outcomes(), hasLength(4));
      final causes = assessmentFromJson(jsonDecode(row.posteriorJson!)).causes;
      final counts = await db.learningCountDao.all();
      expect(counts, counted == 0 ? isEmpty : hasLength(Cause.values.length));
      expect(await service().countedOutcomes(), hasLength(counted));
      for (final c in counts) {
        expect(
          c.alpha + c.beta,
          closeTo(10 + counted * causes[c.causeId]!, 1e-9),
        );
      }
      expect(logged, isEmpty);
    });
  }

  test('O-05 no decision for a closed or missing cohort', () async {
    await start();
    expect(await service().takesDecision(await only()), isTrue);
    await store.closeCohort(cohort);
    expect(await service().takesDecision(await only()), isFalse);
    await expectLater(decide(), throwsStateError);
    await db.cohortDao.softDelete(cohort);
    expect(await service().takesDecision(await only()), isFalse);
  });

  for (final (what, answered, price) in [
    ('a case that still asks', false, 2000),
    ('an unranked case', true, null),
  ]) {
    test('O-05 T1-13 a stored decision on $what does not verify', () async {
      await start(answered: answered, price: price);
      await cases().verify();
      await db.decisionDao.add(
        DecisionsCompanion(
          farmId: Value(store.farmId),
          caseId: Value((await only()).id),
          choice: const Value(DecisionChoice.reject),
          decidedAt: Value(clock.now),
        ),
      );
      await expectLater(cases().verify(), throwsFormatException);
    });
  }
}
