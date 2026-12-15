// O-06 (T3-01) contract tests of the Gemini client on the answers in
// test/llm_contract/fixtures, recorded from the service (S0-2) unless a file
// says SYNTHETIC: success, invalid JSON, 429, network error, and the key in no
// log.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/llm/app_llm.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../../tool/check_blocklist.dart';
import '../support/llm_fake.dart';
import '../support/record_app.dart';

/// Matches no key pattern of the logger, so only care keeps it out.
const key = 'TEST-ONLY-NOT-A-REAL-KEY-0001';

const lite = 'gemini-3.5-flash-lite';
const flash = 'gemini-3.8-flash';
const embedder = 'gemini-embedding-2';

class _Clock implements FixedClock {
  DateTime now = DateTime.utc(2026, 12, 4, 3);

  @override
  DateTime nowUtc() => now;
}

/// The real network, pointed at a server on this machine.
class _Local implements HttpClientAdapter {
  _Local(this.port);

  final int port;
  final _inner = IOHttpClientAdapter();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _inner.fetch(
    options.copyWith(baseUrl: 'http://127.0.0.1:$port/v1beta/'),
    requestStream,
    cancelFuture,
  );

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

Map<String, dynamic> shipped() =>
    jsonDecode(File('assets/params/llm_v1.json').readAsStringSync())
        as Map<String, dynamic>;

/// The shipped parameters with vectors of [dimensions] numbers, short unless a
/// recorded one is read, and the given budgets.
LlmParams params({
  int liteBudget = 400,
  int flashBudget = 15,
  int dimensions = 3,
}) => LlmParams.fromJson({
  ...shipped(),
  'embedding_dimensions': {'v': dimensions},
  'flash_lite_daily_budget': {'v': liteBudget},
  'flash_daily_budget': {'v': flashBudget},
});

void main() {
  late AppDatabase db;
  late _Clock clock;
  late String farm;
  late List<String> lines;

  setUp(() async {
    clock = _Clock();
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    farm = (await newFarm(db, diskParams())).farmId;
    lines = [];
  });

  QuotaGuard guard({
    int liteBudget = 400,
    int flashBudget = 15,
    int dimensions = 3,
  }) => QuotaGuard(
    db,
    params: params(
      liteBudget: liteBudget,
      flashBudget: flashBudget,
      dimensions: dimensions,
    ),
    paramVersion: 1,
  );

  GeminiClient client(
    HttpClientAdapter adapter, {
    QuotaGuard? quota,
    String? stored = key,
    Duration timeout = const Duration(seconds: 5),
    int maxBytes = 1024 * 1024,
  }) => GeminiClient(
    guard: quota ?? guard(),
    readKey: () async => stored,
    adapter: adapter,
    logger: Logger(sink: lines.add),
    timeout: timeout,
    maxBytes: maxBytes,
  );

  Future<Result<LlmReply<Map<String, dynamic>>>> ask(
    LlmProvider llm, {
    bool fuller = false,
  }) => llm.generateJson(
    instruction: 'Jawab singkat.',
    input: 'telur turun',
    schema: const {'type': 'object'},
    fuller: fuller,
    refId: 'case-1',
  );

  LlmFailure failureOf(Result<Object?> result) =>
      (result as Err<Object?>).error as LlmFailure;

  LlmReply<T> replyOf<T>(Result<LlmReply<T>> result) =>
      (result as Ok<LlmReply<T>>).value;

  Future<LlmUsage> usage(String model) async =>
      (await db.llmUsageDao.all()).singleWhere((r) => r.model == model);

  Future<List<AuditEntry>> audit() => db.auditLogDao.ofKind(llmCallKind);

  Future<List<AuditEntry>> sends() => db.auditLogDao.ofKind(llmSendKind);

  test('O-06 success: request shape, answer, usage and audit', () async {
    final net = FakeAdapter([answer(200, fixture('generate_ok'))]);

    final reply = replyOf(await ask(client(net)));

    expect(reply.model, lite);
    expect(reply.value, {
      'summary':
          'Produksi tujuh hari adalah {{n:hdp7}} dengan perubahan '
          '{{n:d_hdp7}} karena {{cause}}.',
      'actions': [
        {'id': 'A1', 'sentence': '{{A1}}'},
        {'id': 'A3', 'sentence': '{{A3}}'},
      ],
      'cited_ids': ['S1'],
    });
    final sent = net.requests.single;
    expect(
      sent.uri.toString(),
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$lite:generateContent',
    );
    expect(sent.method, 'POST');
    expect(sent.headers['x-goog-api-key'], key);
    expect(sent.followRedirects, isFalse);
    expect(net.bodies.single, isNot(contains(key)));
    expect(jsonDecode(net.bodies.single), {
      'systemInstruction': {
        'parts': [
          {'text': 'Jawab singkat.'},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': 'telur turun'},
          ],
        },
      ],
      'generationConfig': {
        'responseFormat': {
          'text': {
            'mimeType': 'APPLICATION_JSON',
            'schema': {'type': 'object'},
          },
        },
      },
    });
    final row = await usage(lite);
    expect(
      (row.pacificDate, row.calls, row.tokensIn, row.tokensOut, row.errors429),
      (DateTime.utc(2026, 12, 3), 1, 123, 75, 0),
    );
    final entry = (await audit()).single;
    expect(
      (entry.farmId, entry.model, entry.refId, entry.paramVersion),
      (farm, lite, 'case-1', 'llm:1'),
    );
    final send = (await sends()).single;
    expect(
      (send.farmId, send.model, send.refId, send.paramVersion),
      (farm, lite, 'case-1', 'llm:1'),
    );
    expect(
      send.payloadHash,
      sha256.convert(utf8.encode(net.bodies.single)).toString(),
    );
    expect(lines, isEmpty);
  });

  test('O-06 invalid JSON, a cut answer and a blocked prompt', () async {
    for (final (body, failure) in [
      (fixture('generate_invalid_json'), LlmFailure.invalidResponse),
      (fixture('generate_max_tokens'), LlmFailure.invalidResponse),
      (fixture('generate_blocked'), LlmFailure.blocked),
      ('<html>', LlmFailure.invalidResponse),
      ('[]', LlmFailure.invalidResponse),
      ('{}', LlmFailure.invalidResponse),
      ('{"candidates": []}', LlmFailure.invalidResponse),
    ]) {
      final net = FakeAdapter([answer(200, body)]);
      expect(failureOf(await ask(client(net))), failure, reason: body);
    }
    // Each was a request: counted and audited.
    expect((await usage(lite)).calls, 7);
    expect(await audit(), hasLength(7));
  });

  test('O-06 a 429 marks the model used up until the Pacific reset', () async {
    final quota = guard();
    final net = FakeAdapter([
      answer(429, fixture('error_429')),
      answer(200, fixture('generate_ok')),
    ]);
    final llm = client(net, quota: quota);

    expect(failureOf(await ask(llm)), LlmFailure.quota);
    expect(await quota.mode(), (model: null, embeds: false, saving: true));
    // Nothing more is sent.
    expect(failureOf(await ask(llm)), LlmFailure.quota);
    expect(net.requests, hasLength(1));
    expect((await usage(lite)).errors429, 1);
    expect(await audit(), hasLength(1));

    clock.now = DateTime.utc(2026, 12, 4, 8); // midnight Pacific
    expect(await ask(llm), isA<Ok<Object?>>());
    expect((await quota.mode()).saving, isFalse);
  });

  test('O-06 a fuller answer steps down from Flash to Flash-Lite', () async {
    final quota = guard();
    final net = FakeAdapter([
      answer(429, fixture('error_429')),
      answer(200, fixture('generate_ok')),
      answer(200, fixture('generate_ok')),
    ]);
    final llm = client(net, quota: quota);

    expect(replyOf(await ask(llm, fuller: true)).model, lite);
    expect(net.requests.map((r) => r.uri.pathSegments.last), [
      '$flash:generateContent',
      '$lite:generateContent',
    ]);
    expect(await quota.mode(fuller: true), (
      model: lite,
      embeds: true,
      saving: true,
    ));
    // A plain answer never spends the stronger model.
    await ask(llm);
    expect(net.requests.last.uri.pathSegments.last, '$lite:generateContent');
  });

  test('O-02 a silent stronger model is left sooner', () async {
    final net = FakeAdapter([
      () => Completer<ResponseBody>().future,
      answer(200, fixture('generate_ok')),
    ]);
    final llm = GeminiClient(
      guard: guard(),
      readKey: () async => key,
      adapter: net,
      logger: Logger(sink: lines.add),
      fullerTimeout: const Duration(milliseconds: 100),
    );
    final reply = replyOf(await ask(llm, fuller: true));
    expect((reply.model, reply.fellBack), (lite, true));
    expect(llm.timeout, const Duration(seconds: 60));
    expect(
      GeminiClient(guard: guard(), readKey: () async => key).fullerTimeout,
      const Duration(seconds: 20),
    );
  });

  test('O-02 a refused choice falls back to the shipped model', () async {
    final quota = QuotaGuard(
      db,
      params: LlmParams.fromJson({
        ...shipped(),
        'flash_lite_model': {'v': 'gemini-1.0-flash-lite'},
        'flash_model': {'v': 'gemini-1.0-flash'},
      }),
      paramVersion: 1,
      shippedLite: lite,
      shippedFlash: flash,
    );
    final net = FakeAdapter([
      answer(404, fixture('error_404')),
      answer(400, '{}'),
      answer(200, fixture('generate_ok')),
      answer(200, fixture('generate_ok')),
    ]);
    final llm = client(net, quota: quota);

    // Down from the stronger one, then the shipped one in the last role.
    expect(replyOf(await ask(llm, fuller: true)).model, lite);
    // Neither refused choice is asked again; the stronger role has its
    // shipped model.
    expect(replyOf(await ask(llm, fuller: true)).model, flash);
    expect(net.requests.map((r) => r.uri.pathSegments.last.split(':').first), [
      'gemini-1.0-flash',
      'gemini-1.0-flash-lite',
      lite,
      flash,
    ]);
  });

  test('M3 P2 photos and audio fall back to the shipped Lite model', () async {
    final quota = QuotaGuard(
      db,
      params: LlmParams.fromJson({
        ...shipped(),
        'flash_lite_model': {'v': 'gemini-1.0-flash-lite'},
      }),
      paramVersion: 1,
      shippedLite: lite,
      shippedFlash: flash,
    );
    final net = FakeAdapter([
      answer(404, fixture('error_404')),
      answer(200, fixture('generate_ok')),
      answer(200, fixture('generate_ok')),
      answer(200, fixture('generate_ok')),
    ]);
    final llm = client(net, quota: quota);
    final bytes = Uint8List.fromList([1, 2, 3]);

    Future<Object?> photos() => llm.readPhotos(
      instruction: 'x',
      images: [bytes],
      mimeType: 'image/jpeg',
      schema: const {'type': 'object'},
    );

    expect((await photos()), isA<Ok<Object?>>());
    expect(
      await llm.transcribeAudio(
        instruction: 'x',
        audio: bytes,
        mimeType: 'audio/mp4',
        schema: const {'type': 'object'},
      ),
      isA<Ok<Object?>>(),
    );
    expect((await photos()), isA<Ok<Object?>>());
    // The refused choice is asked once, then never again.
    expect(net.requests.map((r) => r.uri.pathSegments.last.split(':').first), [
      'gemini-1.0-flash-lite',
      lite,
      lite,
      lite,
    ]);
  });

  test('O-02 a budget of requests is never passed', () async {
    final net = FakeAdapter([
      answer(503, fixture('error_503')),
      answer(503, fixture('error_503')),
    ]);
    final llm = GeminiClient(
      guard: guard(),
      readKey: () async => key,
      adapter: net,
      logger: Logger(sink: lines.add),
      maxRequests: 2,
    );

    expect(failureOf(await ask(llm, fuller: true)), LlmFailure.server);
    expect(failureOf(await ask(llm)), LlmFailure.quota);
    expect(
      failureOf(await llm.embed(['x'], use: EmbedUse.query)),
      LlmFailure.quota,
    );
    expect(net.requests, hasLength(2));
  });

  test('O-06 soft budgets stop requests before they are sent', () async {
    final quota = guard(liteBudget: 2, flashBudget: 1);
    final net = FakeAdapter([
      for (var i = 0; i < 3; i++) answer(200, fixture('generate_ok')),
    ]);
    final llm = client(net, quota: quota);

    final models = [
      for (var i = 0; i < 3; i++) replyOf(await ask(llm, fuller: true)).model,
    ];
    expect(models, [flash, lite, lite]);
    expect(failureOf(await ask(llm, fuller: true)), LlmFailure.quota);
    expect(net.requests, hasLength(3));
    expect((await quota.mode(fuller: true)).model, isNull);
  });

  test('O-06 two callers cannot both take the last call', () async {
    final quota = guard(liteBudget: 2);
    final taken = await Future.wait([
      for (var i = 0; i < 5; i++) quota.reserve(lite, request: 'r'),
    ]);
    expect(taken.nonNulls, hasLength(2));
    expect((await usage(lite)).calls, 2);
    // One trace for each request let through, none for those refused.
    expect(await sends(), hasLength(2));
    expect(await audit(), isEmpty);
  });

  test('O-06 the send is audited before the answer comes', () async {
    final waiting = Completer<ResponseBody>();
    final asked = Completer<void>();
    final net = FakeAdapter([
      () {
        asked.complete();
        return waiting.future;
      },
    ]);
    final result = ask(client(net));
    await asked.future;
    expect(await sends(), hasLength(1));
    expect(await audit(), isEmpty);
    waiting.complete(ResponseBody.fromString(fixture('generate_ok'), 200));
    await result;
  });

  test(
    'O-06 usage rows deleted while a request is out are made again',
    () async {
      final quota = guard();
      final net = FakeAdapter([
        () async {
          await db.delete(db.llmUsages).go();
          return ResponseBody.fromString(fixture('generate_ok'), 200);
        },
        () async {
          await db.delete(db.llmUsages).go();
          return ResponseBody.fromString(fixture('error_429'), 429);
        },
      ]);
      final llm = client(net, quota: quota);

      expect(await ask(llm), isA<Ok<Object?>>());
      var row = await usage(lite);
      expect(
        (row.calls, row.tokensIn, row.tokensOut, row.errors429),
        (1, 123, 75, 0),
      );

      expect(failureOf(await ask(llm)), LlmFailure.quota);
      row = await usage(lite);
      expect((row.calls, row.tokensIn, row.errors429), (1, null, 1));
      expect(await audit(), hasLength(2));
    },
  );

  test(
    'O-06 token counts out of range are dropped, sums do not wrap',
    () async {
      String counted(Object prompt, Object answered, Object thoughts) {
        final json = jsonDecode(fixture('generate_ok')) as Map<String, dynamic>;
        json['usageMetadata'] = {
          'promptTokenCount': prompt,
          'candidatesTokenCount': answered,
          'thoughtsTokenCount': thoughts,
        };
        return jsonEncode(json);
      }

      const top = (1 << 31) - 1;
      const huge = 0x7fffffffffffffff;
      final net = FakeAdapter([
        answer(200, counted(huge, 1 << 31, -1)),
        answer(200, counted('5', 1.5, huge)),
        answer(200, counted(top, top, top)),
        answer(200, counted(top, 1, 1)),
      ]);
      final quota = guard();
      final llm = client(net, quota: quota);

      await ask(llm);
      await ask(llm);
      var row = await usage(lite);
      expect((row.tokensIn, row.tokensOut), (null, null));
      await ask(llm);
      row = await usage(lite);
      expect((row.tokensIn, row.tokensOut), (top, 2 * top));

      // A count already at the end of the range stays positive.
      await db.customStatement('UPDATE llm_usage SET tokens_in = $huge');
      expect(await ask(llm), isA<Ok<Object?>>());
      expect((await usage(lite)).tokensIn, 1 << 53);
    },
  );

  test('O-06 a spent embedding model leaves keyword search only', () async {
    final quota = guard();
    await quota.markExhausted(embedder);
    expect(await quota.mode(), (model: lite, embeds: false, saving: true));
    final net = FakeAdapter([]);
    expect(
      failureOf(
        await client(net, quota: quota).embed(['a'], use: EmbedUse.query),
      ),
      LlmFailure.quota,
    );
    expect(net.requests, isEmpty);
  });

  test('O-06 network errors: no connection, silence and a flood', () async {
    final offline = FakeAdapter([
      () async => throw const SocketException('Failed host lookup'),
    ]);
    expect(failureOf(await ask(client(offline))), LlmFailure.network);

    final silent = FakeAdapter([() => Completer<ResponseBody>().future]);
    expect(
      failureOf(
        await ask(client(silent, timeout: const Duration(milliseconds: 100))),
      ),
      LlmFailure.network,
    );

    final broken = FakeAdapter([
      () async => ResponseBody(
        Stream.error(const HttpException('connection closed')),
        200,
      ),
    ]);
    expect(failureOf(await ask(client(broken))), LlmFailure.network);

    final flood = FakeAdapter([answer(200, 'x' * 2000)]);
    expect(
      failureOf(await ask(client(flood, maxBytes: 1000))),
      LlmFailure.invalidResponse,
    );
    // A request that may have arrived stays counted.
    expect((await usage(lite)).calls, 4);
    expect(await audit(), hasLength(4));
  });

  test('O-06 other statuses, none retried', () async {
    for (final (status, body, failure) in [
      (400, fixture('error_bad_key'), LlmFailure.keyRejected),
      (400, '{}', LlmFailure.rejected),
      (401, '', LlmFailure.keyRejected),
      (403, '', LlmFailure.keyRejected),
      (404, fixture('error_404'), LlmFailure.rejected),
      (500, '', LlmFailure.server),
      (503, fixture('error_503'), LlmFailure.server),
    ]) {
      final net = FakeAdapter([answer(status, body)]);
      expect(failureOf(await ask(client(net))), failure, reason: '$status');
      expect(net.requests, hasLength(1));
    }
    expect((await usage(lite)).errors429, 0);
  });

  test('O-06 a redirect is not followed, so the key stays', () async {
    final elsewhere = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final first = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => elsewhere.close(force: true));
    addTearDown(() => first.close(force: true));
    var followed = 0;
    elsewhere.listen((request) {
      followed++;
      request.response.close();
    });
    final received = <String?>[];
    first.listen((request) async {
      received.add(request.headers.value('x-goog-api-key'));
      await request.drain<void>();
      // 302 on a GET is what a client follows by itself.
      request.response
        ..statusCode = HttpStatus.found
        ..headers.set('location', 'http://127.0.0.1:${elsewhere.port}/');
      await request.response.close();
    });
    final llm = client(_Local(first.port));

    expect(failureOf(await llm.listModels()), LlmFailure.rejected);
    expect(failureOf(await ask(llm)), LlmFailure.rejected);
    expect(received, [key, key]);
    expect(followed, 0);
  });

  test('O-06 the model list is read page by page and costs no quota', () async {
    // The two recorded pages of three models, and an end.
    final net = FakeAdapter([
      answer(200, fixture('models_page1')),
      answer(200, fixture('models_page2')),
      answer(200, '{}'),
    ]);

    final result = await client(net).listModels();

    final models = (result as Ok<List<LlmModel>>).value;
    expect(models, hasLength(6));
    expect(models.first, (
      id: 'gemini-2.5-flash-preview-tts',
      name: 'Gemini 2.5 Flash Preview TTS',
      generates: true,
      embeds: false,
    ));
    expect(net.requests.map((r) => r.uri.queryParameters), [
      {'pageSize': '1000'},
      for (final page in ['models_page1', 'models_page2'])
        {
          'pageSize': '1000',
          'pageToken': (jsonDecode(fixture(page)) as Map)['nextPageToken'],
        },
    ]);
    expect(net.requests.map((r) => r.method), ['GET', 'GET', 'GET']);
    expect(await db.llmUsageDao.all(), isEmpty);
    expect((await audit()).map((e) => e.model), [null, null, null]);
  });

  test('O-06 the shipped models and patterns fit the recorded list', () async {
    final result = await client(
      FakeAdapter([answer(200, fixture('models_full'))]),
    ).listModels();
    final models = (result as Ok<List<LlmModel>>).value;
    final shipped = LlmParams.fromJson(
      jsonDecode(File('assets/params/llm_v2.json').readAsStringSync())
          as Map<String, dynamic>,
    );

    LlmModel named(String id) => models.singleWhere((m) => m.id == id);
    expect(named(shipped.flashLiteModel).generates, isTrue);
    expect(named(shipped.flashModel).generates, isTrue);
    // It lists embedContent only, yet answers batchEmbedContents too (S0-2).
    expect(named(shipped.embeddingModel).embeds, isTrue);
    expect(named(shipped.embeddingModel).generates, isFalse);
    List<String> allowed(String? pattern) => [
      for (final m in models)
        if (m.generates && matchesModelPattern(pattern, m.id)) m.id,
    ];
    expect(allowed(shipped.flashLitePattern), [
      'gemini-2.5-flash-lite',
      'gemini-3.1-flash-lite-preview',
      'gemini-3.1-flash-lite',
      'gemini-3.5-flash-lite',
    ]);
    expect(allowed(shipped.flashPattern), [
      'gemini-2.5-flash',
      'gemini-3-flash-preview',
      'gemini-3.5-flash',
      'gemini-3.6-flash',
      'gemini-3.7-flash',
      'gemini-3.8-flash',
    ]);
  });

  test('O-06 a listed id that cannot go into an address is left out', () async {
    final net = FakeAdapter([
      answer(
        200,
        '{"models": [{"name": "models/../../x?key=1"}, {"name": "x"}, '
        '{"name": "models/ok"}]}',
      ),
    ]);

    final result = await client(net).listModels();

    expect((result as Ok<List<LlmModel>>).value, [
      (id: 'ok', name: 'ok', generates: false, embeds: false),
    ]);
  });

  test('O-06 embedContent for one text, batchEmbedContents for more', () async {
    final net = FakeAdapter([
      answer(200, fixture('embed_one')),
      answer(200, fixture('embed_batch')),
    ]);
    final llm = client(net, quota: guard(dimensions: 768));

    final one = replyOf(
      await llm.embed(['pakan {title}'], use: EmbedUse.query),
    );
    final three = replyOf(
      await llm.embed(
        ['a', 'b', 'c'],
        use: EmbedUse.document,
        title: 'Pedoman',
      ),
    );

    List<Object?> values(Object? entry) => (entry as Map)['values'] as List;
    expect(one.value, [
      values((jsonDecode(fixture('embed_one')) as Map)['embedding']),
    ]);
    expect(
      three.value,
      ((jsonDecode(fixture('embed_batch')) as Map)['embeddings'] as List).map(
        values,
      ),
    );
    expect([...one.value, ...three.value].map((v) => v.length), [
      768,
      768,
      768,
      768,
    ]);
    Map<String, Object> request(String text) => {
      'model': 'models/$embedder',
      'content': {
        'parts': [
          {'text': text},
        ],
      },
      'embedContentConfig': {'outputDimensionality': 768},
    };
    expect(net.requests.map((r) => r.uri.pathSegments.last), [
      '$embedder:embedContent',
      '$embedder:batchEmbedContents',
    ]);
    expect(net.bodies.map(jsonDecode), [
      request('task: search result | query: pakan {title}'),
      {
        'requests': [
          request('title: Pedoman | text: a'),
          request('title: Pedoman | text: b'),
          request('title: Pedoman | text: c'),
        ],
      },
    ]);
    final row = await usage(embedder);
    expect((row.calls, row.tokensIn, row.tokensOut), (2, 75, null));
  });

  test('O-06 vectors of the wrong number or size are refused', () async {
    for (final body in [
      fixture('embed_batch'), // three for one text
      '{"embedding": {"values": [1, 2]}}',
      '{"embedding": {"values": [1, 2, "3"]}}',
      '{"embedding": {}}',
    ]) {
      final net = FakeAdapter([answer(200, body)]);
      expect(
        failureOf(await client(net).embed(['a'], use: EmbedUse.query)),
        LlmFailure.invalidResponse,
        reason: body,
      );
    }
    final net = FakeAdapter([]);
    for (final texts in [<String>[], List.filled(maxEmbedTexts + 1, 'a')]) {
      expect(
        failureOf(await client(net).embed(texts, use: EmbedUse.document)),
        LlmFailure.rejected,
      );
    }
    expect(net.requests, isEmpty);
  });

  test('O-06 with no key nothing is sent or counted', () async {
    for (final stored in [null, '', '  ']) {
      final net = FakeAdapter([]);
      final llm = client(net, stored: stored);
      expect(failureOf(await ask(llm)), LlmFailure.noKey);
      expect(failureOf(await llm.listModels()), LlmFailure.noKey);
      expect(
        failureOf(await llm.embed(['a'], use: EmbedUse.query)),
        LlmFailure.noKey,
      );
    }
    expect(await db.llmUsageDao.all(), isEmpty);
    expect(await audit(), isEmpty);
    expect(await sends(), isEmpty);
  });

  test('O-06 the key is read from flutter_secure_storage', () async {
    FlutterSecureStorage.setMockInitialValues({apiKeyName: ' $key\n'});
    final net = FakeAdapter([answer(200, fixture('generate_ok'))]);
    expect(await ask(appLlm(guard(), adapter: net)), isA<Ok<Object?>>());
    expect(net.requests.single.headers['x-goog-api-key'], key);
  });

  test('O-06 the key is in no log, address, body or stored row', () async {
    final printed = <String>[];
    final results = <Result<Object?>>[];
    final nets = <FakeAdapter>[];
    // Every way a call can end, with a service and a network that quote the key.
    final replies = <Reply>[
      answer(200, '{"echo": "$key"'),
      answer(200, '{"candidates": [{"finishReason": "$key"}]}'),
      answer(400, '{"error": {"message": "$key"}}'),
      answer(403, key),
      answer(500, key),
      () async => throw const SocketException('refused $key'),
      () async => throw StateError(key),
      answer(429, '{"error": {"message": "$key"}}'),
    ];

    await runZoned(
      () async {
        for (final reply in replies) {
          final net = FakeAdapter([reply]);
          nets.add(net);
          // Cleared so each reply reaches the network, also after a 429.
          await db.delete(db.llmUsages).go();
          results.add(await ask(client(net)));
        }
        // A key that cannot go into a header, and storage that fails.
        final net = FakeAdapter([]);
        results.add(await ask(client(net, stored: '$key\r\nx')));
        results.add(
          await GeminiClient(
            guard: guard(),
            readKey: () async => throw StateError(key),
            adapter: net,
            logger: Logger(sink: lines.add),
          ).listModels(),
        );
        // A database that cannot be written to.
        await db.customStatement('DROP TABLE llm_usage');
        results.add(await ask(client(net)));
        expect(net.requests, isEmpty);
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    expect(results.map(failureOf), [
      LlmFailure.invalidResponse,
      LlmFailure.invalidResponse,
      LlmFailure.rejected,
      LlmFailure.keyRejected,
      LlmFailure.server,
      LlmFailure.network,
      LlmFailure.network,
      LlmFailure.quota,
      LlmFailure.keyRejected,
      LlmFailure.noKey,
      LlmFailure.internal,
    ]);
    expect(lines, isNotEmpty);
    // Not even something the logger had to mask.
    for (final line in [...lines, ...printed]) {
      expect(line, isNot(contains(key)));
      expect(line, isNot(contains('[REDACTED]')));
    }
    for (final net in nets) {
      expect(net.requests.single.uri.toString(), isNot(contains(key)));
      expect(net.bodies.single, isNot(contains(key)));
    }
    final stored = await db.customSelect('SELECT * FROM audit_log').get();
    expect(stored.map((r) => '${r.data}').join(), isNot(contains(key)));
  });

  test('O-06 no recorded answer holds blocked wording or a key', () {
    final blocklist = loadBlocklist(Directory.current.path);
    final files = [
      for (final dir in ['test/llm_contract/fixtures', 'spike/gemini'])
        ...Directory(dir).listSync(recursive: true).whereType<File>(),
    ];
    expect(files, isNotEmpty);
    for (final file in files) {
      // Answers carry JSON inside a string: a written line break must not
      // glue onto the next word.
      final text = file.readAsStringSync().replaceAll(
        RegExp(r'\\[nrt"]'),
        '  ',
      );
      expect(blocklist.find(text), isEmpty, reason: file.path);
      expect(text, isNot(matches(RegExp(r'AIza[0-9A-Za-z_\-]{20}'))));
    }
  });

  test('O-06 llm parameters refuse what is not a model or a budget', () {
    expect(LlmParams.fromJson(shipped()).flashLiteBudget, 400);
    for (final (name, value) in <(String, Object)>[
      ('flash_model', 'a/../b'),
      ('flash_model', 'x?key=1'),
      ('flash_model', lite),
      ('embedding_dimensions', 0),
      ('embedding_query_template', 'no slot'),
      ('flash_daily_budget', -1),
    ]) {
      expect(
        () => LlmParams.fromJson({
          ...shipped(),
          name: {'v': value},
        }),
        throwsFormatException,
        reason: '$name $value',
      );
    }
  });
}
