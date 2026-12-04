// O-06 (T3-02) API key setup: the key is tested before it is stored and never
// shown again, the model choice is a parameter version, and the screen and the
// guard work in low-quota mode and with every model used up. No network.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/params/param_content.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/features/settings/ai/providers.dart';
import 'package:sobat_bebek/llm/app_llm.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../support/llm_fake.dart';
import '../support/record_app.dart';

const key = 'TEST-ONLY-KEY-VALUE-12345';

/// The newest shipped file, numbered [version].
String llmFile(int version) =>
    File('assets/params/llm_v2.json')
        .readAsStringSync()
        .replaceFirst('"version": 2', '"version": $version');

List<ParamFile> params() => [
  ...diskParams(),
  (
    kind: ParamKind.llm,
    version: 1,
    text: File('assets/params/llm_v1.json').readAsStringSync(),
  ),
  (kind: ParamKind.llm, version: 2, text: llmFile(2)),
];

final shipped = shippedLlmParams();

/// A list with a second model for each answer role.
Reply list([List<String>? ids]) => answer(
  200,
  '{"models": [${[
    for (final id in ids ?? [shipped.flashLiteModel, shipped.flashModel, 'gemini-3.1-flash-lite']) '{"name": "models/$id", "displayName": "Nama $id", "supportedGenerationMethods": ["generateContent"]}',
    '{"name": "models/${shipped.embeddingModel}", "supportedGenerationMethods": ["embedContent"]}',
  ].join(',')}]}',
);

void main() {
  late AppDatabase db;
  late ParamStore store;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    final record = await newFarm(db, params());
    store = ParamStore(db, farmId: record.farmId, blocklist: diskBlocklist());
  });
  tearDown(() => db.close());

  Future<String?> storedKey() =>
      const FlutterSecureStorage().read(key: apiKeyName);

  Future<LlmParams> activeLlm() async =>
      ((await store.active(ParamKind.llm))!.content as LlmContent).llm;

  Future<int> activeVersion() async =>
      (await store.active(ParamKind.llm))!.row.version;

  Future<void> open(
    WidgetTester tester,
    FakeAdapter net, {
    bool exhausted = false,
  }) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => params()),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          llmAdapterProvider.overrideWithValue(net),
          forceExhaustedProvider.overrideWithValue(exhausted),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.aiTitle);
  }

  testWidgets('O-06 a key is tested, stored and never shown again', (
    tester,
  ) async {
    final net = FakeAdapter([
      answer(400, fixture('error_bad_key')),
      () async => throw const SocketException('offline'),
      list(),
      list(),
    ]);
    await open(tester, net);
    expect(find.text(l10n.aiStatusNoKey), findsOneWidget);
    expect(find.text(l10n.aiPrivacyBody), findsOneWidget);
    expect(find.text(l10n.aiTestNote), findsOneWidget);
    expect(find.text(l10n.aiKeyDelete), findsNothing);

    final input = tester.widget<TextField>(field(l10n.aiKeyField));
    expect(input.controller!.text, isEmpty);
    expect(input.obscureText, isTrue);
    expect(input.autocorrect, isFalse);
    expect(input.enableSuggestions, isFalse);
    expect(input.enableIMEPersonalizedLearning, isFalse);
    expect(input.autofillHints, isNull);

    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(find.text(l10n.aiKeyEmpty), findsOneWidget);
    expect(net.requests, isEmpty);

    await type(tester, l10n.aiKeyField, key);
    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(
      find.text('${l10n.aiTestKeyRejected} ${l10n.aiKeyNotSaved}'),
      findsOneWidget,
    );
    expect(await storedKey(), isNull);

    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(
      find.text('${l10n.aiTestOffline} ${l10n.aiKeyNotSaved}'),
      findsOneWidget,
    );
    expect(await storedKey(), isNull);

    await type(tester, l10n.aiKeyField, ' $key ');
    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(await storedKey(), key);
    expect(net.requests.last.headers['x-goog-api-key'], key);
    expect(find.text(l10n.aiKeySaved), findsOneWidget);
    expect(find.text(l10n.aiStatusReady), findsOneWidget);
    expect(field(l10n.aiKeyField), findsNothing);
    expect(find.textContaining(key), findsNothing);

    // Opened again: still not shown, and a replacement starts empty.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.aiTitle);
    expect(find.text(l10n.aiKeyStored), findsOneWidget);
    expect(find.textContaining(key), findsNothing);
    await tapText(tester, l10n.aiKeyReplace);
    expect(textOf(tester, l10n.aiKeyField), isEmpty);
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(field(l10n.aiKeyField)))
          .cancelButtonLabel,
    );

    await tapText(tester, l10n.aiKeyTestStored);
    expect(find.text(l10n.aiTestOk), findsOneWidget);
    // Testing used no answer quota.
    expect(await db.llmUsageDao.all(), isEmpty);

    await tapText(tester, l10n.aiKeyDelete);
    await tapText(tester, l10n.aiKeyDelete);
    expect(await storedKey(), isNull);
    expect(find.text(l10n.aiKeyDeleted), findsOneWidget);
    expect(find.text(l10n.aiStatusNoKey), findsOneWidget);
    expect(textOf(tester, l10n.aiKeyField), isEmpty);
  });

  testWidgets('O-06 a model is picked from the live list and dropped when it '
      'is gone', (tester) async {
    FlutterSecureStorage.setMockInitialValues({apiKeyName: key});
    final net = FakeAdapter([
      list([
        shipped.flashLiteModel,
        shipped.flashModel,
        'gemini-3.1-flash-lite',
        'gemini-3.8-flash-tts',
        'gemini-3.6-flash',
      ]),
      list([shipped.flashLiteModel]),
    ]);
    await open(tester, net);
    expect(find.text(l10n.aiModelsNeedList), findsOneWidget);

    await tapText(tester, l10n.aiKeyTestStored);
    await tapText(tester, l10n.aiModelMain);
    final dialog = find.byType(SimpleDialog);
    // Neither the other role's model nor the embedding one is offered.
    for (final id in [shipped.flashModel, shipped.embeddingModel]) {
      expect(
        find.descendant(of: dialog, matching: find.textContaining(id)),
        findsNothing,
      );
    }
    // Nor a model of another class, though the key offers it.
    expect(find.textContaining('gemini-3.8-flash-tts'), findsNothing);
    await tapText(tester, 'Nama gemini-3.1-flash-lite');
    expect((await activeLlm()).flashLiteModel, 'gemini-3.1-flash-lite');
    expect(await activeVersion(), userVersionBase + 1);

    await tapText(tester, l10n.aiKeyTestStored);
    expect(
      find.text('${l10n.aiTestOk} ${l10n.aiModelReverted}'),
      findsOneWidget,
    );
    expect((await activeLlm()).flashLiteModel, shipped.flashLiteModel);
    expect(await activeVersion(), 2);
    // The shipped fuller model is missing too: said, not replaced.
    expect(find.textContaining(l10n.aiModelNotListed), findsOneWidget);
  });

  testWidgets('O-06 low-quota mode is switched on and off', (tester) async {
    await open(tester, FakeAdapter([]));
    await tapText(tester, l10n.aiSaving);
    expect((await activeLlm()).saving, isTrue);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tapText(tester, l10n.aiSaving);
    expect((await activeLlm()).saving, isFalse);
    expect(await activeVersion(), 2);
  });

  testWidgets('O-06 the setup works with every model used up', (tester) async {
    final net = FakeAdapter([list()]);
    await open(tester, net, exhausted: true);
    await type(tester, l10n.aiKeyField, key);
    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(await storedKey(), key);
    expect(find.text(l10n.aiStatusExhausted), findsOneWidget);
    expect(find.textContaining(l10n.aiUsageOfBudget(0, 400)), findsOneWidget);
    expect(find.text(l10n.aiUseSearch), findsOneWidget);
    await tapText(tester, l10n.aiKeyDelete);
    await tapText(tester, l10n.aiKeyDelete);
    expect(await storedKey(), isNull);
  });

  testWidgets("O-06 today's usage and a refusal for quota are shown", (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({apiKeyName: key});
    final guard = QuotaGuard(db, params: shipped, paramVersion: 1);
    await guard.reserve(shipped.flashLiteModel, request: 'r');
    await guard.markExhausted(shipped.flashLiteModel);
    await open(tester, FakeAdapter([]));
    expect(find.text(l10n.aiStatusExhausted), findsOneWidget);
    expect(
      find.textContaining(
        '${l10n.aiUsageOfBudget(1, 400)}\n${l10n.aiUsageLimited}',
      ),
      findsOneWidget,
    );
  });

  test('O-06 low-quota mode leaves the fuller and embedding models alone, and '
      'a used-up guard sends nothing', () async {
    await store.saveLlmChoice((
      flashLite: shipped.flashLiteModel,
      flash: shipped.flashModel,
      saving: true,
    ));
    final saving = QuotaGuard(
      db,
      params: await activeLlm(),
      paramVersion: await activeVersion(),
    );
    expect(saving.chain(fuller: true), [shipped.flashLiteModel]);
    expect(await saving.mode(fuller: true), (
      model: shipped.flashLiteModel,
      embeds: false,
      saving: true,
    ));
    final net = FakeAdapter([]);
    final reply = await appLlm(
      saving,
      adapter: net,
      key: key,
    ).embed(['a'], use: EmbedUse.query);
    expect((reply as Err).error, LlmFailure.quota);

    final none = QuotaGuard(
      db,
      params: shipped,
      paramVersion: 1,
      forcedExhausted: true,
    );
    expect(await none.mode(), (model: null, embeds: false, saving: true));
    final asked = await appLlm(
      none,
      adapter: net,
      key: key,
    ).generateJson(instruction: 'i', input: 't', schema: const {});
    expect((asked as Err).error, LlmFailure.quota);
    expect(net.requests, isEmpty);
  });

  test('O-06 a model choice changes nothing else, stays across a start and '
      'gives way to newer shipped values', () async {
    await expectLater(
      store.saveLlmChoice((
        flashLite: 'x/../y',
        flash: shipped.flashModel,
        saving: false,
      )),
      throwsFormatException,
    );
    await store.saveLlmChoice((
      flashLite: 'gemini-3.1-flash-lite',
      flash: shipped.flashModel,
      saving: false,
    ));
    final edited = (await store.activeRow(ParamKind.llm))!;
    final base = (await store.newestShipped(ParamKind.llm))!;
    checkEdited(ParamKind.llm, edited.version, edited.json, base.json);
    // A raised budget, as a restored file might claim, is not an edit.
    expect(
      () => checkEdited(
        ParamKind.llm,
        edited.version,
        edited.json.replaceFirst('"v":400', '"v":9000'),
        base.json,
      ),
      throwsFormatException,
    );

    await store.sync(params());
    expect(await activeVersion(), edited.version);

    await store.sync([
      ...params(),
      (kind: ParamKind.llm, version: 3, text: llmFile(3)),
    ]);
    expect(await activeVersion(), 3);
  });

  /// A list that comes back when [release] is completed.
  Reply held(Completer<void> release) => () async {
    await release.future;
    return list()();
  };

  ProviderContainer container(FakeAdapter net) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        paramFilesProvider.overrideWith((ref) async => params()),
        blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        llmAdapterProvider.overrideWithValue(net),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> sent(FakeAdapter net, int count) async {
    while (net.requests.length < count) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('O-06 a test still out stores nothing after a delete or a newer '
      'test', () async {
    final first = Completer<void>(), second = Completer<void>();
    final net = FakeAdapter([held(first), held(second), list()]);
    final controller = container(net).read(aiControllerProvider);
    var stored = 0;

    final deleted = controller.test(pasted: key, onStored: () => stored++);
    await sent(net, 1);
    await controller.deleteKey();
    first.complete();
    expect(await deleted, isNull);
    expect(await storedKey(), isNull);

    final older = controller.test(pasted: '$key-old', onStored: () => stored++);
    await sent(net, 2);
    final newer = controller.test(pasted: key, onStored: () => stored++);
    expect(await newer, isA<Ok<Object?>>());
    second.complete();
    expect(await older, isNull);
    expect(await storedKey(), key);
    expect(stored, 1);
  });

  test('O-06 a choice made while the list is out is the one checked', () async {
    final release = Completer<void>();
    final net = FakeAdapter([held(release)]);
    final c = container(net);
    final pending = c.read(aiControllerProvider).test(pasted: key);
    await sent(net, 1);
    await c.read(aiControllerProvider).save((
      flashLite: shipped.flashLiteModel,
      flash: shipped.flashModel,
      saving: true,
    ));
    release.complete();
    expect(await pending, isA<Ok<Object?>>());
    expect((await activeLlm()).saving, isTrue);
  });

  testWidgets('O-06 a stored key shows as stored when saving the model choice '
      'fails', (tester) async {
    await store.saveLlmChoice((
      flashLite: 'gemini-3.1-flash-lite',
      flash: shipped.flashModel,
      saving: false,
    ));
    // The chosen model is not in the list, and putting it back cannot be saved.
    await db.customStatement(
      'CREATE TRIGGER no_param BEFORE UPDATE ON param_set '
      "BEGIN SELECT RAISE(ABORT, 'test'); END",
    );
    await open(
      tester,
      FakeAdapter([
        list([shipped.flashLiteModel]),
      ]),
    );
    await type(tester, l10n.aiKeyField, key);
    await tapText(tester, l10n.aiKeyTestAndSave);
    expect(await storedKey(), key);
    expect(find.text(l10n.saveFailed), findsOneWidget);
    expect(find.text(l10n.aiKeyStored), findsOneWidget);
    expect(field(l10n.aiKeyField), findsNothing);
    expect(find.textContaining(key), findsNothing);
  });

  test('O-06 each role takes text models of its own class only, also in a '
      'restored version', () async {
    // Names as in the model list of 4 December 2026.
    const listed = [
      'gemini-2.5-flash-preview-tts',
      'gemini-flash-latest',
      'gemini-flash-lite-latest',
      'gemini-2.5-flash',
      'gemini-2.5-flash-lite',
      'gemini-2.5-flash-image',
      'gemini-3-flash-preview',
      'gemini-3.1-flash-lite-preview',
      'gemini-3.1-flash-lite',
      'gemini-3.1-flash-image-preview',
      'gemini-3.1-flash-image',
      'gemini-3.1-flash-lite-image',
      'gemini-3.5-flash',
      'gemini-3.5-flash-lite',
      'gemini-omni-flash-preview',
      'gemini-omni-1.1-flash',
      'gemini-omni-1.2-flash',
      'gemini-3.6-flash',
      'gemini-3.7-flash',
      'gemini-3.8-flash',
      'gemini-3.1-flash-tts-preview',
      'gemini-3.8-flash-tts',
      'gemini-3.8-flash-lite-tts',
      'gemini-embedding-001',
      'gemini-embedding-2-preview',
      'gemini-embedding-2',
      'gemini-2.5-flash-native-audio-latest',
      'gemini-3.1-flash-live-preview',
    ];
    final llm = await activeLlm();
    List<String> allowed(String? pattern) => [
      for (final id in listed)
        if (matchesModelPattern(pattern, id)) id,
    ];
    expect(allowed(llm.flashLitePattern), [
      'gemini-2.5-flash-lite',
      'gemini-3.1-flash-lite-preview',
      'gemini-3.1-flash-lite',
      'gemini-3.5-flash-lite',
    ]);
    expect(allowed(llm.flashPattern), [
      'gemini-2.5-flash',
      'gemini-3-flash-preview',
      'gemini-3.5-flash',
      'gemini-3.6-flash',
      'gemini-3.7-flash',
      'gemini-3.8-flash',
    ]);

    await store.saveLlmChoice((
      flashLite: 'gemini-3.1-flash-lite',
      flash: shipped.flashModel,
      saving: false,
    ));
    final edited = (await store.activeRow(ParamKind.llm))!;
    final base = (await store.newestShipped(ParamKind.llm))!;
    for (final other in [
      'gemini-3.8-flash-tts',
      'gemini-flash-lite-latest',
      'gemini-3.6-flash',
    ]) {
      expect(
        () => checkEdited(
          ParamKind.llm,
          edited.version,
          edited.json.replaceFirst('"gemini-3.1-flash-lite"', '"$other"'),
          base.json,
        ),
        throwsFormatException,
      );
    }
    // A file without patterns allows the switch, and no other model.
    final old = File('assets/params/llm_v1.json').readAsStringSync();
    expect(
      () => llmEditedJson(jsonDecode(old) as Map<String, dynamic>, (
        flashLite: 'gemini-3.1-flash-lite',
        flash: shipped.flashModel,
        saving: false,
      ), userVersionBase + 1),
      throwsFormatException,
    );
  });

  test('O-06 a chosen model that is gone falls back to the shipped one', () {
    const base = (flashLite: 'a', flash: 'b', saving: false);
    const chosen = (flashLite: 'c', flash: 'd', saving: true);
    expect(availableChoice(chosen, base, {'c', 'd'}), chosen);
    expect(availableChoice(chosen, base, {'d'}), (
      flashLite: 'a',
      flash: 'd',
      saving: true,
    ));
    // Falling back must not leave one model in both roles.
    expect(
      availableChoice((flashLite: 'c', flash: 'a', saving: false), base, {'a'}),
      base,
    );
  });

  test('O-06 auto backup leaves out secure storage and nothing else', () {
    const main = 'android/app/src/main';
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('@xml/data_extraction_rules'));
    expect(manifest, contains('@xml/backup_rules'));
    expect(manifest, isNot(contains('allowBackup="false"')));
    // The names flutter_secure_storage 11.2.0 gives its preference files.
    const files = {
      'FlutterSecureStorage.xml',
      'FlutterSecureKeyStorage.xml',
      'FlutterSecureStorageConfiguration.xml',
      'FlutterSecureStorageConfiguration:FlutterSecureStorage.xml',
    };
    for (final (name, sections) in [
      ('backup_rules', 1),
      ('data_extraction_rules', 2),
    ]) {
      final rules = File('$main/res/xml/$name.xml').readAsStringSync();
      expect(rules, isNot(contains('<include')));
      final excluded = [
        for (final m in RegExp(
          'domain="sharedpref" path="([^"]+)"',
        ).allMatches(rules))
          m[1]!,
      ];
      expect(excluded, hasLength(files.length * sections));
      expect(excluded.toSet(), files);
    }
    expect(
      File('$main/res/xml/data_extraction_rules.xml').readAsStringSync(),
      allOf(contains('<cloud-backup>'), contains('<device-transfer>')),
    );
  });
}
