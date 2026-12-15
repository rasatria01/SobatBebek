// P2 (T4-01) contract test of the voice note transcription on SYNTHETIC
// fixtures (invented text): the request shape, the key in the header only, the
// answers, one request at most, the quota and the audit entries (hash only).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/prompts/transcribe_v1.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../support/llm_fake.dart';
import '../support/record_app.dart';

const key = 'TEST-ONLY-NOT-A-REAL-KEY-0001';
const lite = 'gemini-3.5-flash-lite';

void main() {
  late AppDatabase db;
  final audio = Uint8List.fromList(List.generate(64, (i) => i));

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

  Future<Result<LlmReply<Map<String, dynamic>>>> transcribe(GeminiClient llm) =>
      llm.transcribeAudio(
        instruction: transcribeInstruction,
        audio: audio,
        mimeType: 'audio/wav',
        schema: transcribeSchema,
        refId: 'voice-1',
      );

  test(
    'P2 request: Flash-Lite, inline audio, key in the header only',
    () async {
      final net = FakeAdapter([answer(200, fixture('transcribe_v1_ok'))]);

      final result = await transcribe(client(net));

      final reply = (result as Ok<LlmReply<Map<String, dynamic>>>).value;
      expect(reply.model, lite);
      expect(
        parseTranscript(reply.value),
        'Telur kandang B turun sejak pakan diganti hari Senin, apa sebabnya?',
      );
      final sent = net.requests.single;
      expect(sent.uri.path, endsWith('models/$lite:generateContent'));
      expect(sent.uri.query, isEmpty);
      expect(sent.headers['x-goog-api-key'], key);
      expect(net.bodies.single, isNot(contains(key)));
      final body = jsonDecode(net.bodies.single) as Map<String, dynamic>;
      final part =
          (((body['contents'] as List).single as Map)['parts'] as List).single
              as Map;
      expect(part['inlineData'], {
        'mimeType': 'audio/wav',
        'data': base64Encode(audio),
      });
      expect(((body['systemInstruction'] as Map)['parts'] as List).single, {
        'text': transcribeInstruction,
      });
    },
  );

  test('P2 Javanese and Indonesian mixed text is just text', () async {
    final net = FakeAdapter([answer(200, fixture('transcribe_v1_mixed'))]);

    final result = await transcribe(client(net));

    expect(
      parseTranscript(
        (result as Ok<LlmReply<Map<String, dynamic>>>).value.value,
      ),
      'Pakane diganti wingi, telure kok mudhun ya, piye iki?',
    );
  });

  test('P2 a reply of another shape is not a transcript', () async {
    final net = FakeAdapter([
      answer(200, fixture('transcribe_v1_wrong_shape')),
    ]);

    final result = await transcribe(client(net));

    expect(
      parseTranscript(
        (result as Ok<LlmReply<Map<String, dynamic>>>).value.value,
      ),
      isNull,
    );
  });

  test('P2 failures come as failures, with no second request', () async {
    final net = FakeAdapter([answer(429, fixture('error_429'))]);
    final result = await transcribe(client(net));
    expect((result as Err).error, LlmFailure.quota);
    expect(net.requests, hasLength(1));
  });

  test('P2 the Flash-Lite budget used up: nothing is sent', () async {
    final net = FakeAdapter([answer(200, fixture('transcribe_v1_ok'))]);
    final result = await transcribe(client(net, liteBudget: 0));
    expect((result as Err).error, LlmFailure.quota);
    expect(net.requests, isEmpty);
  });

  test('P2 audit: hashes only, no audio and no words', () async {
    final net = FakeAdapter([answer(200, fixture('transcribe_v1_ok'))]);
    await transcribe(client(net));

    final sends = await db.auditLogDao.ofKind(llmSendKind);
    final calls = await db.auditLogDao.ofKind(llmCallKind);
    expect(sends.single.refId, 'voice-1');
    expect(calls.single.refId, 'voice-1');
    // What is kept of the request, which holds the audio, is its hash.
    expect(
      sends.single.payloadHash,
      sha256.convert(utf8.encode(net.bodies.single)).toString(),
    );
    expect(calls.single.payloadHash, matches(RegExp(r'^[0-9a-f]{64}$')));
  });
}
