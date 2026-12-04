// O-02 R4 (T3-08) chat screen, offline and without a key unless a reply of the
// network is given.
import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show ResponseBody;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/chat/chat_screen.dart';
import 'package:sobat_bebek/features/chat/providers.dart';
import 'package:sobat_bebek/features/library/providers.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/settings/ai/providers.dart';
import 'package:sobat_bebek/llm/app_llm.dart';

import '../support/answer_seed.dart';
import '../support/case_seed.dart';
import '../support/chat_seed.dart';
import '../support/llm_fake.dart';
import '../support/record_app.dart';

void main() {
  Future<(AppDatabase, FakeAdapter)> start(
    WidgetTester tester, {
    bool exhausted = false,
    List<Reply> replies = const [],
    bool second = false,
    bool asking = false,
    bool brokenRules = false,
  }) async {
    usePhone(tester);
    FlutterSecureStorage.setMockInitialValues({
      if (replies.isNotEmpty) apiKeyName: testKey,
    });
    final seed = await seedCase(feed: !asking, switched: !asking);
    addTearDown(seed.db.close);
    if (second) await newCohort(seed.store, name: 'Kandang B');
    await addDocument(seed.db, seed.store.farmId);
    final net = FakeAdapter([...replies]);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(seed.db),
          paramFilesProvider.overrideWith(
            (ref) async => [...caseParams(), llmParamFile()],
          ),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          redFlagWordsProvider.overrideWith((ref) async => redFlagWords()),
          answerRulesProvider.overrideWith(
            (ref) async =>
                brokenRules ? throw StateError('rules') : answerRules(),
          ),
          retrievalParamsProvider.overrideWith(
            (ref) async => retrievalParams(),
          ),
          // The app's own folder is the phone's.
          kbFileProvider.overrideWith((ref) async => null),
          llmAdapterProvider.overrideWithValue(net),
          forceExhaustedProvider.overrideWithValue(exhausted),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.chatTitle));
    await tester.pumpAndSettle();
    return (seed.db, net);
  }

  Future<void> ask(WidgetTester tester, String text) async {
    await type(tester, l10n.chatInput, text);
    await tester.tap(find.byTooltip(l10n.chatSend));
    await tester.pumpAndSettle();
  }

  const question = 'Kenapa pakan diganti, telur turun?';
  final summary = find.textContaining('Dugaan utama untuk Kandang A');

  testWidgets('O-02 without a key: cause, three actions and a source', (
    tester,
  ) async {
    final (db, net) = await start(tester);
    expect(find.text(l10n.chatEmpty), findsOneWidget);

    await ask(tester, question);

    expect(summary, findsOneWidget);
    expect(find.textContaining(RegExp(r'^[123]\. ')), findsNWidgets(3));
    expect(find.text(l10n.chatTemplateNote), findsOneWidget);
    expect(find.text(l10n.chatSources), findsOneWidget);
    // P-07: a document of the farmer is told apart from the shipped guides.
    expect(
      find.text('${l10n.libraryFromYours} · Penerbit karangan · 2025 · Pakan'),
      findsOneWidget,
    );
    // No codes on screen.
    expect(find.textContaining(RegExp(r'\b[ACE][1-9]\b')), findsNothing);
    expect(find.textContaining('{{'), findsNothing);

    await tapText(tester, 'Buku catatan uji');
    expect(find.text(l10n.chatQuoteTitle), findsOneWidget);
    expect(find.text(l10n.chatQuoteNote), findsOneWidget);
    expect(find.textContaining('Catatan karangan'), findsOneWidget);
    expect(net.requests, isEmpty);
    expect(await db.messageDao.all(), hasLength(2));
  });

  testWidgets('O-02 quota used up: the badge and the whole answer', (
    tester,
  ) async {
    final (_, net) = await start(tester, exhausted: true);
    expect(find.text(l10n.aiSaving), findsOneWidget);
    await tapText(tester, l10n.chatFuller);

    await ask(tester, question);

    expect(summary, findsOneWidget);
    expect(net.requests, isEmpty);
  });

  testWidgets('R4 O-02 a sign opens the signs screen, ticked', (tester) async {
    final (db, _) = await start(tester);

    await ask(tester, 'bebek saya kejang');

    expect(find.text(l10n.signsSuggested), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, l10n.signNerve),
          )
          .value,
      isTrue,
    );
    expect((await db.caseDao.all()).single.signsJson, isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.chatSources), findsNothing);
  });

  testWidgets('R4 O-02 sudden deaths ask for the count', (tester) async {
    await start(tester);

    await ask(tester, 'banyak bebek mati mendadak');

    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.signsDeathFound), findsOneWidget);
    expect(find.text(l10n.signsRecordDeaths), findsOneWidget);
  });

  testWidgets('R4 O-02 a confirmed sign takes back the advice shown', (
    tester,
  ) async {
    await start(tester);
    await ask(tester, question);
    expect(summary, findsOneWidget);

    await ask(tester, 'bebek saya kejang');
    await tapText(tester, l10n.signsSend);

    // Back in the chat, where the advice has given way to the vet.
    expect(find.text(l10n.chatTitle), findsOneWidget);
    expect(summary, findsNothing);
    expect(find.text(l10n.chatSources), findsNothing);
    expect(find.text(l10n.referralMessage), findsWidgets);
  });

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  bool? ticked(WidgetTester tester, String sign) => tester
      .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, sign))
      .value;

  testWidgets('R4 O-02 a flag of the model holds until the signs are saved', (
    tester,
  ) async {
    final (db, _) = await start(
      tester,
      replies: [
        offline,
        // No vector search without one stored, so the next is the answer.
        offline,
        // SYNTHETIC: words the list does not know.
        synthetic({
          'intent': 'report_problem',
          'symptoms': <String>[],
          'red_flags': ['breathing'],
          'cohort': null,
          'since_days': null,
          'recent_changes': <String>[],
        }),
      ],
    );
    await ask(tester, question);
    expect(summary, findsOneWidget);

    await ask(tester, 'bebeknya aneh sekali');
    expect(ticked(tester, l10n.signBreathing), isTrue);
    await back(tester);

    // Backing out keeps the hold: the advice stays away.
    expect(summary, findsNothing);
    expect(find.text(l10n.chatHeld('Kandang A')), findsWidgets);
    final caseId = (await db.caseDao.all()).last.id;
    GoRouter.of(tester.element(find.byType(ChatScreen)))
        .push<void>('/cases/$caseId')
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text(l10n.chatHeld('Kandang A')), findsOneWidget);
    expect(find.text(l10n.caseActionsTitle), findsNothing);

    // The signs screen comes ticked however it is reached; none of them is
    // saved by unticking.
    await tapText(tester, l10n.signsReport);
    expect(ticked(tester, l10n.signBreathing), isTrue);
    await tapText(tester, l10n.signBreathing);
    await tapText(tester, l10n.signsSend);
    await back(tester);

    expect(summary, findsOneWidget);
    expect(find.text(l10n.chatHeld('Kandang A')), findsNothing);
  });

  testWidgets('R4 O-02 no cohort named: the vet reply asks which one', (
    tester,
  ) async {
    final (db, _) = await start(tester, second: true);

    await ask(tester, 'bebek saya kejang');
    await back(tester);

    expect(find.text(l10n.chatHeldAll), findsOneWidget);
    await tapText(tester, 'Kandang A');
    expect(ticked(tester, l10n.signNerve), isTrue);
    await back(tester);

    expect(find.text(l10n.chatHeld('Kandang A')), findsOneWidget);
    expect(find.text(l10n.chatHeldAll), findsNothing);
    final hold = (await db.messageDao.all()).last;
    expect((hold.heldSigns, hold.releasedAt), ('["nerve"]', null));
    expect(hold.cohortId, isNotNull);
  });

  testWidgets('R4 O-02 a hold of sudden deaths waits for the count', (
    tester,
  ) async {
    final (db, _) = await start(tester);
    await ask(tester, 'banyak bebek mati mendadak');
    final record = (await db.dailyRecordDao.all()).last;
    // Today has no count yet.
    expect(record.deaths, isNull);

    expect(find.text(l10n.signsDeathsFirst), findsOneWidget);
    expect(find.text(l10n.signsNoneHint), findsNothing);
    expect(
      tester
          .widget<ButtonStyleButton>(
            find.ancestor(
              of: find.text(l10n.signsSend),
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(find.text(l10n.signsRecordDeaths), findsOneWidget);

    await db.dailyRecordDao.edit(
      record.id,
      const DailyRecordsCompanion(deaths: Value(0)),
    );
    await tester.pumpAndSettle();
    // The test clock stands still: this save is not after the hold.
    expect(find.text(l10n.signsDeathsFirst), findsOneWidget);
    await savedLater(db);
    await tester.pumpAndSettle();
    expect(find.text(l10n.signsDeathsFirst), findsNothing);
    await tapText(tester, l10n.signsSend);

    final reply = (await db.messageDao.all()).last;
    expect(reply.releasedAt, isNotNull);
    expect(find.text(l10n.chatHeld('Kandang A')), findsNothing);
  });

  testWidgets('R4 O-02 the vet buttons wait while a message is taken', (
    tester,
  ) async {
    final waiting = Completer<ResponseBody>();
    await start(tester, replies: [() => waiting.future, offline, offline]);
    await ask(tester, 'bebek saya kejang');
    await back(tester);
    bool enabled() =>
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, l10n.signsReport).first,
            )
            .onPressed !=
        null;
    expect(enabled(), isTrue);

    await type(tester, l10n.chatInput, question);
    await tester.tap(find.byTooltip(l10n.chatSend));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(enabled(), isFalse);

    waiting.completeError(const SocketException('offline'));
    await tester.pumpAndSettle();
    expect(enabled(), isTrue);
  });

  testWidgets('R4 O-02 a vet reply after a fault is kept and holds', (
    tester,
  ) async {
    final (db, _) = await start(tester, brokenRules: true);

    await ask(tester, 'bebek saya kejang');
    await back(tester);

    expect(find.text(l10n.referralMessage), findsOneWidget);
    final reply = (await db.messageDao.all()).single;
    expect((reply.role, reply.heldSigns), (MessageRole.vet, '["nerve"]'));
    expect(
      (await db.select(db.auditEntries).get()).map((e) => e.kind),
      contains(chatReferralKind),
    );
  });

  testWidgets('O-02 answering a question keeps a waiting pick list', (
    tester,
  ) async {
    await start(tester, second: true, asking: true);
    await ask(tester, 'telur Kandang A turun');
    expect(find.text(l10n.caseQuestionTitle), findsOneWidget);
    await ask(tester, 'telur turun');
    expect(find.text(l10n.chatPickCohort), findsOneWidget);

    await tapText(tester, l10n.answerUnknown);

    expect(find.text(l10n.chatPickCohort), findsOneWidget);
  });

  testWidgets('O-02 keyboard and large text on a small phone: no overflow', (
    tester,
  ) async {
    await start(tester, second: true, exhausted: true);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await type(tester, l10n.chatInput, 'telur turun\ndan pakan\ndiganti');
    await tester.tap(find.byTooltip(l10n.chatSend));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The pick list was scrolled into view.
    expect(
      tester.getTopLeft(find.text(l10n.chatPickCohort)).dy,
      lessThan(tester.getTopLeft(find.byType(TextField)).dy),
    );
    expect(
      tester.getTopLeft(find.text(l10n.chatPickCohort)).dy,
      greaterThanOrEqualTo(0),
    );
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((s) => s.properties.liveRegion ?? false),
      isNotEmpty,
    );
  });

  testWidgets('O-02 the chat is there again after a restart', (tester) async {
    final (db, _) = await start(tester);
    await ask(tester, question);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith(
            (ref) async => [...caseParams(), llmParamFile()],
          ),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          redFlagWordsProvider.overrideWith((ref) async => redFlagWords()),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.chatTitle));
    await tester.pumpAndSettle();

    expect(find.text(question), findsOneWidget);
    expect(find.text(l10n.chatPast), findsOneWidget);
    expect(summary, findsOneWidget);
    expect(find.text(l10n.chatOpenCase), findsOneWidget);
  });
}
