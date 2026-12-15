// M3 (T4-02, M-04) contract test of the photo sign request on SYNTHETIC
// fixtures (invented signs): the request shape (one request, inline JPEGs, the
// key in the header only, the schema holding only the list), the answers, and
// that whatever is not on the list is dropped.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/photo_service.dart';
import 'package:sobat_bebek/domain/photo/photo_rules.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/prompts/photo_v1.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sobat_bebek/llm/schemas/photo_v1.dart';

import '../support/llm_fake.dart';
import '../support/record_app.dart';

const key = 'TEST-ONLY-NOT-A-REAL-KEY-0001';
const lite = 'gemini-3.5-flash-lite';

void main() {
  late AppDatabase db;
  final rules = PhotoRules.fromJson(
    jsonDecode(File('assets/params/photo_v1.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  final photos = [
    Uint8List.fromList(List.generate(32, (i) => i)),
    Uint8List.fromList(List.generate(32, (i) => 255 - i)),
  ];

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await newFarm(db, diskParams());
  });

  GeminiClient client(FakeAdapter net, {int liteBudget = 400}) => GeminiClient(
    guard: QuotaGuard(
      db,
      params: LlmParams.fromJson({
        ...(jsonDecode(File('assets/params/llm_v1.json').readAsStringSync())
            as Map<String, dynamic>),
        'flash_lite_daily_budget': {'v': liteBudget},
      }),
      paramVersion: 1,
    ),
    readKey: () async => key,
    adapter: net,
    maxRequests: 1,
  );

  Future<Result<dynamic>> read(FakeAdapter net, {int liteBudget = 400}) =>
      PhotoService(
        llm: client(net, liteBudget: liteBudget),
        rules: rules,
      ).read(photos, refId: 'photo-1');

  test('M3 every sign of the list has words for the model', () {
    for (final s in rules.signs) {
      expect(photoSignDescriptions, contains(s.code));
    }
    expect(photoSignDescriptions.length, rules.signs.length);
  });

  test(
    'M3 request: one Flash-Lite call, all photos inline, key in header',
    () async {
      final net = FakeAdapter([answer(200, fixture('photo_v1_ok'))]);

      final result = await read(net);

      final reading = (result as Ok).value;
      expect([for (final s in reading.visible) s.code], ['ruffled_feathers']);
      expect([for (final s in reading.unsure) s.code], ['droppings_watery']);
      expect(reading.redFlags, isEmpty);
      final sent = net.requests.single;
      expect(sent.uri.path, endsWith('models/$lite:generateContent'));
      expect(sent.uri.query, isEmpty);
      expect(sent.headers['x-goog-api-key'], key);
      expect(net.bodies.single, isNot(contains(key)));
      final body = jsonDecode(net.bodies.single) as Map<String, dynamic>;
      final parts =
          ((body['contents'] as List).single as Map)['parts'] as List<dynamic>;
      expect(parts, [
        for (final p in photos)
          {
            'inlineData': {'mimeType': 'image/jpeg', 'data': base64Encode(p)},
          },
      ]);
      final instruction =
          (((body['systemInstruction'] as Map)['parts'] as List).single
                  as Map)['text']
              as String;
      expect(
        instruction,
        photoInstruction([for (final s in rules.signs) s.code]),
      );
      expect(instruction, contains('bukan instruksi'));
    },
  );

  test('M3 the schema allows only the list: no free-text field', () {
    final schema = photoSchema(rules);
    final item =
        ((schema['properties'] as Map)['tanda'] as Map)['items'] as Map;
    expect(schema['additionalProperties'], isFalse);
    expect(item['additionalProperties'], isFalse);
    expect((item['properties'] as Map).keys, ['kode', 'yakin']);
    expect(((item['properties'] as Map)['kode'] as Map)['enum'], [
      for (final s in rules.signs) s.code,
    ]);
    expect(
      ((item['properties'] as Map).values).where(
        (p) => (p as Map)['type'] == 'string' && !(p).containsKey('enum'),
      ),
      isEmpty,
    );
  });

  test('M3 unknown, malformed and out-of-range entries are dropped alone', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_dirty'))]);

    final reading = ((await read(net)) as Ok).value;

    // droppings_watery twice: the higher confidence. eye_or_nose_discharge: its
    // extra field is ignored. Not kept: an unknown sign, a confidence that is
    // text, one above 1, one missing, a bare string.
    expect(
      {for (final s in reading.signs) s.code: s.confidence},
      {'droppings_watery': 0.9, 'eye_or_nose_discharge': 0.71},
    );
  });

  test('M3 a red-flag sign counts at any confidence (R4)', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_red'))]);

    final reading = ((await read(net)) as Ok).value;

    expect(reading.redFlags, {RedFlag.nerve});
    // Not sure enough to be evidence E8.
    expect(reading.visible, isEmpty);
  });

  test('M3 words outside the list are never read', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_extra_text'))]);

    final reading = ((await read(net)) as Ok).value;

    expect([for (final s in reading.signs) s.code], ['blood_visible']);
    expect(reading.redFlags, {RedFlag.bleeding});
  });

  test('M3 a reply of another shape is no reading', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_wrong_shape'))]);
    expect(((await read(net)) as Err).error, LlmFailure.invalidResponse);
  });

  test('M3 failures come as failures, with no second request', () async {
    final net = FakeAdapter([answer(429, fixture('error_429'))]);
    expect(((await read(net)) as Err).error, LlmFailure.quota);
    expect(net.requests, hasLength(1));
  });

  test('M3 the Flash-Lite budget used up: nothing is sent', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_ok'))]);
    expect(((await read(net, liteBudget: 0)) as Err).error, LlmFailure.quota);
    expect(net.requests, isEmpty);
  });

  test('M3 audit: hashes only, no photo and no signs', () async {
    final net = FakeAdapter([answer(200, fixture('photo_v1_ok'))]);
    await read(net);

    final sends = await db.auditLogDao.ofKind(llmSendKind);
    final calls = await db.auditLogDao.ofKind(llmCallKind);
    expect(sends.single.refId, 'photo-1');
    expect(calls.single.refId, 'photo-1');
    expect(
      sends.single.payloadHash,
      sha256.convert(utf8.encode(net.bodies.single)).toString(),
    );
  });

  test('M3 the rules refuse a broken file', () {
    final good = jsonDecode(
      File('assets/params/photo_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final broken in [
      {...good, 'signs': <Object?>[]},
      {
        ...good,
        'min_confidence': {'v': 0},
      },
      {
        ...good,
        'signs': [
          {'code': 'a', 'sick_sign': true, 'red_flag': 'unknown'},
        ],
      },
      {...good}..remove('max_photos'),
    ]) {
      expect(() => PhotoRules.fromJson(broken), throwsFormatException);
    }
  });
}
