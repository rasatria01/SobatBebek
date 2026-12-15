// R3 R4 case screens (T2-06 · R-01, R-02, R-04, K-02).
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/case/providers.dart';
import 'package:sobat_bebek/features/record/day_screen.dart';

import '../support/case_seed.dart';
import '../support/record_app.dart';

class _Phone implements AlertNotifier {
  late void Function(String payload) tap;

  @override
  Future<void> start(void Function(String payload) open) async => tap = open;

  @override
  Future<bool> show(AlertNotice notice) async => true;

  @override
  Future<bool> refer(ReferralNotice notice) async => true;

  @override
  Future<bool> remind(Reminder reminder) async => true;

  @override
  Future<bool> requestPermission() async => true;
}

void main() {
  /// A title of the shipped catalog, without what is filled into it.
  Finder titled(String start) => find.textContaining(start);
  final watch = titled('Pantau ');
  final vet = titled('Pisahkan itik sakit');

  Future<AppDatabase> start(
    WidgetTester tester, {
    int? eggPrice = 2000,
    bool switched = false,
    int? deaths,
    AlertNotifier? phone,
  }) async {
    usePhone(tester);
    final seed = await seedCase(
      eggPrice: eggPrice,
      feed: switched,
      switched: switched,
      deaths: deaths,
    );
    addTearDown(seed.db.close);
    await pumpRecordApp(
      tester,
      seed.db,
      params: caseParams(),
      notifications: phone,
    );
    await openTab(tester, l10n.navFlocks);
    return seed.db;
  }

  Future<CaseRecord> only(AppDatabase db) async =>
      (await db.caseDao.all()).single;

  testWidgets('R3 the cause, its signs and numbered actions', (tester) async {
    await start(tester, switched: true);
    await tapText(tester, l10n.caseStatusRecommended);
    expect(find.text(l10n.causeFeedChange), findsOneWidget);
    expect(find.text(l10n.evidenceSwitched), findsOneWidget);
    expect(titled('1. Kembali ke pakan lama'), findsOneWidget);
    expect(find.text(l10n.confidenceHigh), findsNWidgets(4));
    // No referral is not all clear.
    expect(find.text(l10n.signsUncheckedTitle), findsOneWidget);
    expect(find.text(l10n.uncheckedNerve), findsOneWidget);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      top(l10n.signsUncheckedTitle),
      greaterThan(top(l10n.caseCauseTitle)),
    );
    expect(find.textContaining(RegExp(r'\b[ACE][1-9]\b')), findsNothing);
  });

  testWidgets('R3 K-02 "Tidak tahu" answers the question shown', (
    tester,
  ) async {
    final db = await start(tester);
    await tapText(tester, l10n.caseStatusAsked);
    expect(find.text(l10n.questionSymptoms), findsOneWidget);
    await tapText(tester, l10n.answerUnknown);
    final inputs = CaseInputs.fromJson(
      jsonDecode((await only(db)).inputsJson!),
    );
    expect(inputs.answers.single.abnormal, isNull);
    expect(find.text(l10n.questionSymptoms), findsNothing);
    expect(find.text(l10n.caseCauseTitle), findsOneWidget);
  });

  testWidgets('O-05 the farmer decides on the top action', (tester) async {
    final db = await start(tester, switched: true);
    await tapText(tester, l10n.caseStatusRecommended);
    await tapText(tester, l10n.decisionOpen);
    await tapText(tester, l10n.decisionModify);
    expect(find.text(l10n.decisionChange), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'beri ${blockedWord()}');
    await tester.pumpAndSettle();
    await tapText(tester, l10n.decisionSave);
    expect(find.text(l10n.decisionRefused), findsOneWidget);
    expect(await db.decisionDao.all(), isEmpty);

    await tester.enterText(find.byType(TextField), 'sore saja');
    await tester.pumpAndSettle();
    await tapText(tester, l10n.decisionSave);
    expect((await db.decisionDao.all()).single.choice, DecisionChoice.modify);
    await tester.scrollUntilVisible(find.text(l10n.decisionTitle), 200);
    expect(find.text(l10n.decisionReasonShown('sore saja')), findsOneWidget);
    expect(find.text(l10n.outcomePending), findsNWidgets(2));
    expect(find.text(l10n.decisionOpen), findsNothing);
  });

  testWidgets('O-05 R4 no plan to accept once the cohort goes to the vet', (
    tester,
  ) async {
    final db = await start(tester, switched: true);
    await tapText(tester, l10n.caseStatusRecommended);
    await tapText(tester, l10n.decisionOpen);
    expect(find.text(l10n.decisionSave), findsOneWidget);
    // A report the app could not take in, held only while it runs.
    ProviderScope.containerOf(tester.element(find.text(l10n.decisionSave)))
        .read(unjudgedCasesProvider.notifier)
        .keep((await only(db)).id, null);
    await tester.pumpAndSettle();
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.decisionSave), findsNothing);
    expect(await db.decisionDao.all(), isEmpty);
  });

  testWidgets('R4 sudden deaths: the vet only, no watching, no ranking', (
    tester,
  ) async {
    await start(tester, deaths: 5);
    await tapText(tester, l10n.caseStatusReferred);
    expect(find.text(l10n.referralSameDay), findsOneWidget);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(vet, findsWidgets);
    expect(watch, findsNothing);
    expect(find.text(l10n.caseCauseTitle), findsNothing);
    expect(find.text(l10n.decisionOpen), findsNothing);
    expect(find.textContaining('Keyakinan'), findsNothing);
    await tester.scrollUntilVisible(find.text(l10n.referralShare), 200);
  });

  testWidgets('M-03 R4 signs from a message come ticked, and unsaved', (
    tester,
  ) async {
    final db = await start(tester, switched: true);
    final id = (await only(db)).id;
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/cases/$id/signs', extra: {RedFlag.bleeding, RedFlag.suddenDeath});
    await tester.pumpAndSettle();

    // The vet at once; the case only once the farmer saves.
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.signsSuggested), findsOneWidget);
    expect((await only(db)).status, CaseStatus.recommended);
    await tapText(tester, l10n.signsSend);
    final row = await only(db);
    expect(row.status, CaseStatus.referred);
    final signs = signsFromJson(jsonDecode(row.signsJson!));
    expect((signs.bleeding, signs.nerve), (true, null));
  });

  testWidgets('M-03 R4 a death alone ticks nothing, and asks for the count', (
    tester,
  ) async {
    final db = await start(tester, switched: true);
    final id = (await only(db)).id;
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/cases/$id/signs', extra: {RedFlag.suddenDeath});
    await tester.pumpAndSettle();

    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.signsSuggested), findsNothing);
    expect(find.text(l10n.signsDeathFound), findsOneWidget);
    await tapText(tester, l10n.signsRecordDeaths);
    expect(find.byType(DayScreen), findsOneWidget);
  });

  testWidgets('R4 a reported sign refers the case', (tester) async {
    final db = await start(tester, switched: true);
    await tapText(tester, l10n.caseStatusRecommended);
    await tapText(tester, l10n.signsReport);
    await tapText(tester, l10n.signBleeding);
    await tapText(tester, l10n.signsSend);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.referralSameDay), findsNothing);
    expect(vet, findsWidgets);
    expect(watch, findsNothing);
    expect((await only(db)).status, CaseStatus.referred);
  });

  testWidgets('R4 a case that cannot be read still sends to the vet', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final store = await newFarm(db, diskParams());
    await db.caseDao.add(
      CasesCompanion(
        farmId: Value(store.farmId),
        cohortId: Value(await newCohort(store)),
        openedAt: Value(db.clock.nowUtc()),
        trigger: const Value(CaseTrigger.alert),
        alertDate: Value(today),
        status: const Value(CaseStatus.open),
        evidenceJson: const Value('{}'),
        paramVersion: const Value('bn:1'),
      ),
    );
    await pumpRecordApp(tester, db, params: diskParams());
    await openTab(tester, l10n.navFlocks);
    await tapText(tester, l10n.caseStatusOpen);
    // The stored evidence is unreadable: still never a bare failure.
    expect(find.text(l10n.caseNotOpened), findsOneWidget);
    expect(find.text(l10n.referralMessage), findsOneWidget);
  });

  testWidgets('R4 an unassessed case: not all clear, and signs reach the vet', (
    tester,
  ) async {
    usePhone(tester);
    // Without a network the case stays unassessed.
    final seed = await seedCase(params: diskParams());
    addTearDown(seed.db.close);
    final db = seed.db;
    await pumpRecordApp(tester, db, params: diskParams());
    await openTab(tester, l10n.navFlocks);
    await tapText(tester, l10n.caseStatusOpen);
    expect(find.text(l10n.caseNotJudged), findsOneWidget);

    await tapText(tester, l10n.signsReport);
    await tapText(tester, l10n.signNerve);
    await tapText(tester, l10n.signsSend);
    expect(find.text(l10n.caseReportNotJudged), findsOneWidget);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(await db.auditLogDao.ofKind(caseUnjudgedKind), hasLength(1));

    // Back on the case, the kept sign still sends to the vet.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.caseNotJudged), findsNothing);
  });

  testWidgets('R2 R3 without a price: options, not a ranking', (tester) async {
    final db = await start(tester, eggPrice: null);
    await tapText(tester, l10n.caseStatusRecommended);
    expect(find.text(l10n.caseOptionsTitle), findsOneWidget);
    expect(find.text(l10n.caseActionsTitle), findsNothing);
    expect(titled('1. '), findsNothing);
    await tapText(tester, l10n.casePriceOpen);
    expect(find.text(l10n.settingsEggPrice), findsOneWidget);

    // A change of the stored case shows without reopening it.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await db.caseDao.edit(
      (await only(db)).id,
      const CasesCompanion(engineVersion: Value(0)),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.caseOlderEngine), findsOneWidget);
  });

  testWidgets('O-01 R4 a tapped warning opens its case', (tester) async {
    final phone = _Phone();
    final db = await start(tester, deaths: 5, phone: phone);
    final row = await only(db);

    phone.tap('$casePayload${row.id}');
    await tester.pumpAndSettle();
    expect(find.text(l10n.referralMessage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    phone.tap(row.cohortId);
    await tester.pumpAndSettle();
    expect(find.text(l10n.referralMessage), findsOneWidget);
  });

  testWidgets('R3 the cohort screen lists its cases', (tester) async {
    await start(tester, switched: true);
    await tapText(tester, 'Kandang A');
    expect(find.text(l10n.casesTitle), findsOneWidget);
    await tapText(tester, l10n.caseStatusRecommended);
    expect(find.text(l10n.caseCauseTitle), findsOneWidget);
  });

  /// Adds a newer case of the cohort that is not referred, as a later drop
  /// would, once the app is up.
  Future<String> addNewerCase(WidgetTester tester, AppDatabase db) async {
    final other = await seedCase(feed: true, switched: true);
    final row = await only(other.db);
    await other.db.close();
    final old = await only(db);
    final id = await db.caseDao.add(
      row
          .toCompanion(true)
          .copyWith(
            id: const Value.absent(),
            farmId: Value(old.farmId),
            cohortId: Value(old.cohortId),
            alertDate: Value(yesterday),
          ),
    );
    await tester.pumpAndSettle();
    return id;
  }

  testWidgets('R4 a newer case never hides a referred one', (tester) async {
    final phone = _Phone();
    final db = await start(tester, deaths: 5, phone: phone);
    final cohort = (await only(db)).cohortId;
    final newer = await addNewerCase(tester, db);
    expect(find.text(l10n.caseStatusReferred), findsOneWidget);
    expect(find.text(l10n.caseStatusRecommended), findsNothing);

    for (final payload in [cohort, '$casePayload$newer']) {
      phone.tap(payload);
      await tester.pumpAndSettle();
      expect(find.text(l10n.referralSameDay), findsOneWidget);
      expect(vet, findsWidgets);
      expect(watch, findsNothing);
      expect(find.text(l10n.caseCauseTitle), findsNothing);
      expect(
        find.text(l10n.caseOtherReferred),
        payload == cohort ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    await tapText(tester, 'Kandang A');
    await tester.ensureVisible(find.text(l10n.caseStatusRecommended));
    expect(
      tester.getTopLeft(find.text(l10n.caseStatusReferred)).dy,
      lessThan(tester.getTopLeft(find.text(l10n.caseStatusRecommended)).dy),
    );
  });

  testWidgets('R4 a closed cohort keeps its referral on home', (tester) async {
    usePhone(tester);
    final seed = await seedCase(deaths: 5);
    addTearDown(seed.db.close);
    await seed.store.closeCohort(seed.cohort);
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navFlocks);
    await tapText(tester, l10n.caseStatusReferred);
    expect(find.text(l10n.referralMessage), findsOneWidget);
  });

  testWidgets('R4 a sign that is not saved: the vet, a retry, and kept', (
    tester,
  ) async {
    final db = await start(tester, switched: true);
    await db.customStatement(
      'CREATE TRIGGER nosave BEFORE UPDATE OF signs_json ON cases '
      "BEGIN SELECT RAISE(ABORT, 'x'); END",
    );
    await tapText(tester, l10n.caseStatusRecommended);
    await tapText(tester, l10n.signsReport);
    await tapText(tester, l10n.signNerve);
    await tapText(tester, l10n.signsSend);
    expect(find.text(l10n.signsNotSaved), findsOneWidget);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(await db.auditLogDao.ofKind(caseUnjudgedKind), hasLength(1));

    // The case screen and home still send to the vet.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.signsNotSaved), findsOneWidget);
    expect(watch, findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.caseStatusReferred);
    await tapText(tester, l10n.signsRetry);
    expect(find.text(l10n.signsNotSaved), findsOneWidget);

    await db.customStatement('DROP TRIGGER nosave');
    await tapText(tester, l10n.signsRetry);
    expect(find.text(l10n.signsNotSaved), findsNothing);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    final row = await only(db);
    expect(row.status, CaseStatus.referred);
    expect(signsFromJson(jsonDecode(row.signsJson!)).nerve, isTrue);
  });

  testWidgets('R4 K-02 an answer that cannot be judged sends to the vet', (
    tester,
  ) async {
    final db = await start(tester);
    await db.customStatement(
      'CREATE TRIGGER nojudge BEFORE INSERT ON case_revision '
      "BEGIN SELECT RAISE(ABORT, 'x'); END",
    );
    await tapText(tester, l10n.caseStatusAsked);
    await tapText(tester, l10n.answerUnknown);
    expect(find.text(l10n.caseReportNotJudged), findsOneWidget);
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(await db.auditLogDao.ofKind(caseUnjudgedKind), hasLength(1));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.caseStatusReferred);
    expect(find.text(l10n.caseReportNotJudged), findsOneWidget);
    expect(find.text(l10n.questionSymptoms), findsNothing);
  });

  testWidgets('K-02 an answer to a question no longer asked just refreshes', (
    tester,
  ) async {
    final db = await start(tester);
    await tapText(tester, l10n.caseStatusAsked);
    // Changed behind the screen's back, as by the background job.
    await db.customStatement(
      'UPDATE cases SET status = ?, posterior_json = '
      "replace(posterior_json, '\"question\":\"e7\"', '\"question\":null')",
      [CaseStatus.recommended.code],
    );
    await tapText(tester, l10n.answerUnknown);
    expect(find.text(l10n.questionSymptoms), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text(l10n.caseCauseTitle), findsOneWidget);
  });

  testWidgets('R4 a cohort name that may not be shown is left out', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase(deaths: 5, name: 'Kandang ${blockedWord()}');
    addTearDown(seed.db.close);
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navFlocks);
    await tapText(tester, l10n.caseStatusReferred);
    expect(
      find.textContaining('${l10n.caseCohortFallback} · '),
      findsOneWidget,
    );
    expect(find.textContaining(blockedWord()), findsNothing);
  });

  testWidgets('R4 cases that cannot be read are said, not left out', (
    tester,
  ) async {
    usePhone(tester);
    final seed = await seedCase(deaths: 5);
    addTearDown(seed.db.close);
    await seed.db.customStatement("UPDATE cases SET status = 'zzz'");
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navFlocks);
    expect(find.text(l10n.casesNotOpened), findsOneWidget);
    await tapText(tester, 'Kandang A');
    expect(find.text(l10n.casesNotOpened), findsOneWidget);
  });

  for (final (what, deaths, entry, scroll) in [
    ('case', null, l10n.caseStatusAsked, SingleChildScrollView),
    ('referral', 5, l10n.caseStatusReferred, ListView),
  ]) {
    testWidgets('R3 R4 the $what screen stays above the bottom inset', (
      tester,
    ) async {
      tester.view.padding = const FakeViewPadding(bottom: 40);
      await start(tester, deaths: deaths);
      await tapText(tester, entry);
      expect(tester.getRect(find.byType(scroll).last).bottom, 760);
    });
  }
}
