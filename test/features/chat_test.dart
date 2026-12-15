// O-02 R4 (T3-08) chat screen, offline and without a key unless a reply of the
// network is given.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart' show ResponseBody;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:image/image.dart' as img;
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/photo/photo_check.dart';
import 'package:sobat_bebek/domain/photo/photo_rules.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/cage/providers.dart';
import 'package:sobat_bebek/features/chat/chat_controller.dart';
import 'package:sobat_bebek/features/chat/chat_screen.dart';
import 'package:sobat_bebek/features/chat/chat_service.dart';
import 'package:sobat_bebek/features/chat/photo/photo_controller.dart';
import 'package:sobat_bebek/features/chat/photo/photo_source.dart';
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

/// Whether the vet flags are still being read.
final _flagsUnknown = ValueNotifier(false);

/// A phone that gives one tiny picture, or none.
class _Photos implements PhotoSource {
  _Photos(this.has);

  final bool has;
  static final picture = Uint8List.fromList(
    img.encodePng(img.Image(width: 4, height: 4)),
  );

  @override
  Future<List<Uint8List>> pick(
    PhotoFrom from, {
    required int limit,
    required int maxSide,
  }) async => [if (has) picture];

  @override
  Future<bool> dropLeftovers() async => false;
}

/// A controller that takes no message, as while another is being taken.
class _Refusing extends ChatController {
  @override
  Future<ChatEntry?> send(
    String text, {
    String? cageId,
    List<Uint8List> photos = const [],
    bool voice = false,
  }) async => null;
}

void main() {
  Future<(AppDatabase, FakeAdapter)> start(
    WidgetTester tester, {
    bool exhausted = false,
    List<Reply> replies = const [],
    bool second = false,
    bool asking = false,
    bool brokenRules = false,
    bool photo = false,
    bool flagsLoading = false,
    bool refusing = false,
  }) async {
    usePhone(tester);
    FlutterSecureStorage.setMockInitialValues({
      if (replies.isNotEmpty) apiKeyName: testKey,
    });
    final seed = await seedCase(feed: !asking, switched: !asking);
    addTearDown(seed.db.close);
    await seed.store.cages.place(seed.cohort, [
      (
        cageId: null,
        create: (
          name: 'Petak 1',
          capacity: 150,
          areaM2: null,
          type: null,
          note: null,
        ),
        birds: 100,
      ),
    ], date: today.subtract(const Duration(days: 22)));
    if (second) {
      await newCohort(seed.store, name: 'Kandang B');
      await seed.store.cages.add((
        name: 'Petak 2',
        capacity: 40,
        areaM2: null,
        type: null,
        note: null,
      ));
    }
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
          // Read from the disk at once: the asset bundle of a widget test is
          // not reliable across tests.
          photoRulesProvider.overrideWithValue(
            AsyncData(
              PhotoRules.fromJson(
                jsonDecode(
                  File('assets/params/photo_v1.json').readAsStringSync(),
                ) as Map<String, dynamic>,
              ),
            ),
          ),
          photoSourceProvider.overrideWithValue(_Photos(photo)),
          // The check is tried on its own; here it only lets the photo by.
          photoCheckerProvider.overrideWithValue(
            (bytes, _) async => PhotoPassed(bytes),
          ),
          if (flagsLoading)
            vetFlagsProvider.overrideWith((ref) {
              void changed() => ref.invalidateSelf();
              _flagsUnknown.addListener(changed);
              ref.onDispose(() => _flagsUnknown.removeListener(changed));
              return _flagsUnknown.value
                  ? const AsyncLoading<VetFlags>()
                  : const AsyncData(VetFlags());
            }),
          if (refusing) chatProvider.overrideWith(_Refusing.new),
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

  /// Attaches the kandang of the batch through the plus button.
  Future<void> attach(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.chatAttach));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.chatAttachKandang);
    await tapText(tester, 'Petak 1');
  }

  const question = 'Kenapa pakan diganti, telur turun?';
  final summary = find.textContaining('Dugaan utama untuk Kandang A');

  testWidgets('O-02 without a key: cause, three actions and a source', (
    tester,
  ) async {
    final (db, net) = await start(tester);
    expect(find.text(l10n.chatEmpty), findsOneWidget);
    await attach(tester);

    await ask(tester, question);

    expect(summary, findsOneWidget);
    expect(find.text(l10n.chatSender), findsOneWidget);
    // The chip stays with the question in the chat.
    expect(find.text(l10n.chatChip('Petak 1')), findsWidgets);
    expect(find.textContaining(RegExp(r'^[123]\. ')), findsNWidgets(3));
    expect(find.text(l10n.chatTemplateNote), findsOneWidget);
    expect(find.text(l10n.chatSources), findsOneWidget);
    // No codes on screen.
    expect(find.textContaining(RegExp(r'\b[ACE][1-9]\b')), findsNothing);
    expect(find.textContaining('{{'), findsNothing);

    // P-07 (D-5): the source is a chip; it opens the quoted passage, told
    // apart from the shipped guides, with a way to the document.
    await tapText(tester, 'Buku catatan uji');
    expect(find.text(l10n.libraryOwnTag), findsOneWidget);
    expect(find.text(l10n.chatQuoteNote), findsOneWidget);
    expect(find.text(l10n.libraryQuoteSent), findsOneWidget);
    expect(find.textContaining('Catatan karangan'), findsOneWidget);
    expect(find.text('Penerbit karangan · 2025 · Pakan'), findsOneWidget);
    await tapText(tester, l10n.libraryOpen);
    expect(find.text(l10n.libraryEnabled), findsOneWidget);
    expect(net.requests, isEmpty);
    expect(await db.messageDao.all(), hasLength(2));
  });

  testWidgets('O-02 quota used up: the badge and the whole answer', (
    tester,
  ) async {
    final (_, net) = await start(tester, exhausted: true);
    expect(find.text(l10n.aiSaving), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.chatAttach));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.chatFuller);
    await tester.tap(find.byTooltip(l10n.chatClose));
    await tester.pumpAndSettle();
    await attach(tester);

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
    await attach(tester);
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
        // The model cannot read it: no answer is asked of it either (M4).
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
    await attach(tester);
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
    await start(
      tester,
      replies: [() => waiting.future, offline, offline],
      second: true,
    );
    // The hold is of Kandang A alone, so Kandang B can still be asked about.
    await attach(tester);
    await ask(tester, 'bebek saya kejang');
    await back(tester);
    await tester.tap(find.byTooltip(l10n.chatDropKandang));
    await tester.pumpAndSettle();
    bool enabled() =>
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, l10n.signsReport).first,
            )
            .onPressed !=
        null;
    expect(enabled(), isTrue);

    await type(tester, l10n.chatInput, 'telur Kandang B turun');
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

  testWidgets('R4 O-02 a sick duck after a fault: still the vet, unsent', (
    tester,
  ) async {
    final (_, net) = await start(tester, brokenRules: true);

    await ask(tester, 'Dua itik saya lemas dan tidak mau makan, kenapa?');

    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.chatNotSent), findsOneWidget);
    expect(find.text(l10n.chatFailed), findsNothing);
    expect(net.requests, isEmpty);
  });

  testWidgets('O-02 a free answer: words, can-be-wrong, sources, case', (
    tester,
  ) async {
    final (_, net) = await start(
      tester,
      replies: [
        // SYNTHETIC: a plain question, then the model's words.
        synthetic({
          'intent': 'ask_question',
          'symptoms': <String>[],
          'red_flags': <String>[],
          'cohort': null,
          'since_days': null,
          'recent_changes': <String>[],
        }),
        synthetic({'jawaban': 'Telur turun. Periksa pakan dan air minum.'}),
      ],
    );
    await attach(tester);

    await ask(tester, question);

    expect(
      find.text('Telur turun. Periksa pakan dan air minum.'),
      findsOneWidget,
    );
    expect(find.text(l10n.chatSender), findsOneWidget);
    expect(find.text(l10n.chatCanBeWrong), findsOneWidget);
    expect(find.text(l10n.chatSources), findsOneWidget);
    expect(find.text(l10n.chatOpenCase), findsOneWidget);
    expect(find.text(l10n.chatTemplateNote), findsNothing);
    // The request carried the records of the attached kandang, no farm name.
    final sent = net.bodies.last;
    expect(sent, contains('catatan_harian'));
    expect(sent, isNot(contains('Petak 1')));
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
    // The answer was scrolled into view.
    final reply = find.text(l10n.chatGeneralFallback);
    expect(
      tester.getTopLeft(reply).dy,
      lessThan(tester.getTopLeft(find.byType(TextField)).dy),
    );
    expect(tester.getTopLeft(reply).dy, greaterThanOrEqualTo(0));
    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .where((s) => s.properties.liveRegion ?? false),
      isNotEmpty,
    );
  });

  testWidgets('O-02 a general question: no kandang, built-in words', (
    tester,
  ) async {
    final (db, net) = await start(tester);
    expect(find.text(l10n.chatEmpty), findsOneWidget);

    await ask(tester, 'Bagaimana mengatur pakan itik petelur?');

    expect(find.text(l10n.chatSender), findsOneWidget);
    expect(find.text(l10n.chatGeneralFallback), findsOneWidget);
    expect(find.text(l10n.chatCanBeWrong), findsNothing);
    expect(net.requests, isEmpty);
    // The built-in answer of a general question is kept and shown again.
    expect((await db.messageDao.all()).last.cohortId, isNull);
  });

  testWidgets(
    'O-02 the plus sheet: kandang picker, reasons, camera and gallery',
    (tester) async {
      await start(tester, second: true);

      await tester.tap(find.byTooltip(l10n.chatAttach));
      await tester.pumpAndSettle();
      expect(find.text(l10n.chatAttachKandangHelp), findsOneWidget);
      expect(find.text(l10n.chatAttachPhoto), findsOneWidget);
      expect(find.text(l10n.chatAttachCamera), findsOneWidget);
      expect(find.text(l10n.chatFuller), findsOneWidget);
      await tapText(tester, l10n.chatAttachKandang);

      // The empty kandang says why it cannot be picked.
      expect(find.text(l10n.chatKandangEmpty), findsOneWidget);
      expect(
        tester
            .widget<ListTile>(find.widgetWithText(ListTile, 'Petak 2'))
            .enabled,
        isFalse,
      );
      await tapText(tester, 'Petak 1');
      expect(find.text(l10n.chatChip('Petak 1')), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.chatDropKandang));
      await tester.pumpAndSettle();
      expect(find.text(l10n.chatChip('Petak 1')), findsNothing);
    },
  );

  testWidgets('O-02 the chip shows what will be sent, from the packet', (
    tester,
  ) async {
    await start(tester);
    await attach(tester);

    await tester.tap(find.byTooltip(l10n.chatShowData));
    await tester.pumpAndSettle();

    expect(find.text(l10n.chatDataTitle), findsOneWidget);
    expect(
      find.text(
        l10n.chatDataIntro('Kandang A', l10n.answerAge('33'), '100 ekor'),
      ),
      findsOneWidget,
    );
    for (final head in [
      l10n.chatColDate,
      l10n.chatColLay,
      l10n.chatColEggs,
      l10n.chatColFeed,
      l10n.chatColDeaths,
    ]) {
      expect(find.text(head), findsOneWidget);
    }
    expect(find.text(l10n.chatDataOffline), findsOneWidget);
    // Fourteen days, today included: the 10 March of the test clock.
    expect(find.text('10 Mar'), findsOneWidget);
    expect(find.text('25 Feb'), findsOneWidget);
    expect(find.text('24 Feb'), findsNothing);
  });

  testWidgets('O-02 opened from a kandang, it is attached already', (
    tester,
  ) async {
    final (db, _) = await start(tester);
    final cage = (await db.cageDao.all()).first;
    GoRouter.of(tester.element(find.byType(ChatScreen)))
        .pushReplacement('/chat?kandang=${cage.id}')
        .ignore();
    await tester.pumpAndSettle();

    expect(find.text(l10n.chatChip('Petak 1')), findsOneWidget);
  });

  testWidgets('R4 O-02 a sick duck: the vet, nothing sent, even with a key', (
    tester,
  ) async {
    final (db, net) = await start(tester, replies: [offline, offline]);
    await attach(tester);

    await ask(tester, 'Dua itik saya lemas dan tidak mau makan, kenapa?');

    expect(find.text(l10n.referralMessage), findsOneWidget);
    expect(find.text(l10n.chatNotSent), findsOneWidget);
    expect(find.text(l10n.signsReport), findsOneWidget);
    expect(net.requests, isEmpty);
    expect(find.text(l10n.chatSources), findsNothing);
    expect((await db.messageDao.all()).map((m) => m.role), [
      MessageRole.farmer,
      MessageRole.vet,
    ]);
  });

  testWidgets('R4 O-02 a held kandang: chip and note, and nothing is sent', (
    tester,
  ) async {
    final (_, net) = await start(tester, replies: [offline, offline]);
    await ask(tester, 'bebek saya kejang');
    await back(tester);
    await attach(tester);

    expect(find.text(l10n.chatChipHeld('Petak 1')), findsOneWidget);
    expect(find.text(l10n.chatHeldNothingSent('Petak 1')), findsOneWidget);
    await ask(tester, question);

    expect(find.text(l10n.chatNotSent), findsWidgets);
    expect(summary, findsNothing);
    expect(net.requests, isEmpty);
  });

  /// Lets the real database and file work run until one of [finders] shows:
  /// the clock of a widget test does not move it.
  Future<void> untilAny(WidgetTester tester, List<Finder> finders) async {
    for (var i = 0; i < 200; i++) {
      if (finders.any((f) => f.evaluate().isNotEmpty)) break;
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pumpAndSettle();
  }

  /// Takes a photo with the camera, agreeing to where it goes; ends when the
  /// photo is in, or a notice says why not.
  Future<void> takePhoto(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.chatAttach));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.chatAttachCamera);
    final done = [
      find.text(l10n.chatPhotoChip(1, 1)),
      for (final notice in [l10n.photoNoKey, l10n.photoQuota, l10n.photoDenied])
        find.text(notice),
    ];
    await untilAny(tester, [find.text(l10n.photoAskYes), ...done]);
    if (find.text(l10n.photoAskYes).evaluate().isNotEmpty) {
      await tapText(tester, l10n.photoAskYes);
      await untilAny(tester, done);
    }
  }

  testWidgets(
    'M3 a photo: told where it goes, the signs from the list, the vet',
    (tester) async {
      final (db, net) = await start(
        tester,
        replies: [offline, answer(200, fixture('photo_v1_unsure')), offline],
        photo: true,
      );
      await tester.tap(find.byTooltip(l10n.chatAttach));
      await tester.pumpAndSettle();
      await tapText(tester, l10n.chatAttachCamera);
      await untilAny(tester, [find.text(l10n.photoAskYes)]);
      // First photo: the farmer reads where it goes, and nothing is taken yet.
      expect(find.text(l10n.photoAskBody), findsOneWidget);
      expect(find.textContaining('asisten AI Google'), findsWidgets);
      await tapText(tester, l10n.photoAskYes);
      await untilAny(tester, [find.text(l10n.chatPhotoChip(1, 1))]);
      expect(find.text(l10n.chatPhotoChip(1, 1)), findsOneWidget);
      expect(find.text(l10n.chatPhotoGoes), findsOneWidget);
      expect(net.requests, isEmpty);

      await ask(tester, 'lihat foto ini');

      // The sure sign and the unsure one, in the farmer's words, never a code.
      expect(find.text(l10n.photoSeenTitle), findsNothing);
      expect(find.text(l10n.photoUnsureTitle), findsOneWidget);
      expect(find.text('• ${l10n.photoSignRuffledFeathers}'), findsOneWidget);
      expect(
        find.text('• ${l10n.photoSignDroppingsOddColour}'),
        findsOneWidget,
      );
      expect(find.text(l10n.photoVet), findsOneWidget);
      expect(find.textContaining('ruffled_feathers'), findsNothing);
      // The chip is gone once the message left.
      expect(find.byTooltip(l10n.chatDropPhoto(1, 1)), findsNothing);
      // The words are read first; the photo went in the second request, with
      // no words of the question, and is kept nowhere: the message table holds
      // the words only.
      expect(net.bodies.first, isNot(contains('inlineData')));
      final photo = net.bodies[1];
      final sent = jsonDecode(photo) as Map<String, dynamic>;
      expect(photo, contains('inlineData'));
      expect(photo, isNot(contains('lihat foto ini')));
      expect(photo, isNot(contains(testKey)));
      expect(sent['contents'], hasLength(1));
      expect(
        (await db.messageDao.all()).map((m) => m.body).join(),
        isNot(contains(base64Encode(_Photos.picture))),
      );
    },
  );

  testWidgets('M3 a sure sign of a sick duck on a photo: the vet, as typed', (
    tester,
  ) async {
    final (db, net) = await start(
      tester,
      replies: [offline, answer(200, fixture('photo_v1_ok')), offline],
      photo: true,
    );
    await attach(tester);
    await takePhoto(tester);

    await ask(tester, 'kenapa telur turun, lihat foto ini');

    expect(
      (await db.messageDao.all()).map((m) => m.role),
      contains(MessageRole.vet),
    );
    expect(find.text(l10n.chatSources), findsNothing);
    expect(summary, findsNothing);
    // The photo and the reading of the words: no answer was asked for.
    expect(net.requests, hasLength(2));
  });

  testWidgets('M3 R4 a red-flag sign in a photo: the vet, no advice', (
    tester,
  ) async {
    final (db, net) = await start(
      tester,
      replies: [offline, answer(200, fixture('photo_v1_red')), offline],
      photo: true,
    );
    await attach(tester);
    await takePhoto(tester);

    await ask(tester, 'tolong lihat foto ini');

    expect(
      (await db.messageDao.all()).map((m) => m.role),
      contains(MessageRole.vet),
    );
    expect(find.text(l10n.chatSources), findsNothing);
    expect(summary, findsNothing);
    // The reading of the words, then the photo.
    expect(net.requests, hasLength(2));
  });

  testWidgets('M3 no key: attach says why, and typing still works', (
    tester,
  ) async {
    final (_, net) = await start(tester, photo: true);
    await takePhoto(tester);

    expect(find.text(l10n.photoNoKey), findsOneWidget);
    expect(find.text(l10n.chatPhotoChip(1, 1)), findsNothing);
    await attach(tester);
    await ask(tester, question);
    expect(summary, findsOneWidget);
    expect(net.requests, isEmpty);
  });

  testWidgets('M3 quota used up: attach says why', (tester) async {
    final (_, net) = await start(
      tester,
      exhausted: true,
      replies: [offline],
      photo: true,
    );
    await takePhoto(tester);

    expect(find.text(l10n.photoQuota), findsOneWidget);
    expect(find.text(l10n.chatPhotoChip(1, 1)), findsNothing);
    expect(net.requests, isEmpty);
  });

  testWidgets('M3 R4 a held kandang: the photo entries are off, nothing sent', (
    tester,
  ) async {
    final (_, net) = await start(
      tester,
      replies: [answer(200, fixture('photo_v1_ok')), offline, offline],
      photo: true,
    );
    await ask(tester, 'bebek saya kejang');
    await back(tester);
    await attach(tester);
    await tester.tap(find.byTooltip(l10n.chatAttach));
    await tester.pumpAndSettle();

    // A reason on both tiles.
    expect(find.text(l10n.chatPhotoHeld), findsNWidgets(2));
    await tapText(tester, l10n.chatAttachCamera);
    await tapText(tester, l10n.chatAttachPhoto);

    expect(find.text(l10n.photoAskBody), findsNothing);
    expect(find.text(l10n.chatPhotoChip(1, 1)), findsNothing);
    expect(net.requests, isEmpty);
  });

  testWidgets('M3 a photo that cannot be read: said so, the text is answered', (
    tester,
  ) async {
    final (_, net) = await start(
      tester,
      replies: [offline, offline, offline],
      photo: true,
    );
    await takePhoto(tester);

    await ask(tester, 'lihat foto ini');

    expect(find.text(l10n.photoNotReadOffline), findsOneWidget);
    expect(find.text(l10n.photoVet), findsOneWidget);
    expect(net.requests, isNotEmpty);
  });

  testWidgets('O-02 the chat is there again after a restart', (tester) async {
    final (db, _) = await start(tester);
    await attach(tester);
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

  testWidgets(
    'R4 O-02 vet flags still loading: the kandang counts as held (UI 2)',
    (tester) async {
      final (db, net) = await start(tester, flagsLoading: true);
      final cage = (await db.cageDao.all()).single;
      _flagsUnknown.value = true;
      addTearDown(() => _flagsUnknown.value = false);
      GoRouter.of(tester.element(find.byType(ChatScreen)))
          .push<void>('/chat?kandang=${cage.id}')
          .ignore();
      await tester.pumpAndSettle();
      expect(find.text(l10n.chatChipHeld('Petak 1')), findsOneWidget);
      expect(find.text(l10n.chatChip('Petak 1')), findsNothing);
      expect(net.requests, isEmpty);
    },
  );

  testWidgets('O-02 a message that was not taken stays in the box (UI 3)', (
    tester,
  ) async {
    await start(tester, refusing: true);
    await type(tester, l10n.chatInput, question);
    await tester.tap(find.byTooltip(l10n.chatSend));
    await tester.pumpAndSettle();
    expect(textOf(tester, l10n.chatInput), question);
  });

  testWidgets('O-02 a late blocklist does not rebuild the chat (UI 4)', (
    tester,
  ) async {
    await start(tester);
    await attach(tester);
    await ask(tester, question);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ChatScreen)),
    );
    final before = container.read(chatProvider).value;
    container.invalidate(blocklistProvider);
    await tester.pumpAndSettle();
    expect(identical(container.read(chatProvider).value, before), isTrue);
    expect(summary, findsOneWidget);
  });
}
