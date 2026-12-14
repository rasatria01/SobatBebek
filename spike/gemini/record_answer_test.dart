// T3-04 recorder: sends the facts packets of invented cases with the app's own
// answer prompt and schema through lib/llm, checks each answer as the app does
// and saves it as a contract fixture. Not run by `flutter test` or CI; the
// guards are those of record_test.dart.
//
//   SOBATBEBEK_DEV_GEMINI_KEY  the developer key, sent in the header only
//   SPIKE_LEDGER               a file keeping the call counts across runs
//   SPIKE_ONLY                 optional: case names to send, such as feed,drop
//
//   flutter test spike/gemini/record_answer_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/features/chat/answer_facts.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/prompts/answer_v2.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import '../../test/support/answer_seed.dart';
import 'record_test.dart' show Recorder, blocklist, key, params, say;

const fixtures = 'test/llm_contract/fixtures';

/// Answers as the service would, through the real network.
class _Tap implements LlmProvider {
  _Tap(this._inner);

  final LlmProvider _inner;
  String? input;
  Result<LlmReply<Map<String, dynamic>>>? reply;

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> generateJson({
    required String instruction,
    required String input,
    required Map<String, Object?> schema,
    bool fuller = false,
    String? refId,
  }) async {
    this.input = input;
    return reply = await _inner.generateJson(
      instruction: instruction,
      input: input,
      schema: schema,
    );
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('T3-04 record answers', () async {
    final env = Platform.environment;
    if (key.isEmpty || env['SPIKE_LEDGER'] == null) {
      fail('set SOBATBEBEK_DEV_GEMINI_KEY and SPIKE_LEDGER');
    }
    final only = env['SPIKE_ONLY']?.split(',').toSet();
    final net = Recorder();
    var passed = 0, sent = 0;

    for (final name in answerCases.keys) {
      if (only != null && !only.contains(name)) continue;
      final seed = await seedAnswer(name);
      final tap = _Tap(
        GeminiClient(
          guard: QuotaGuard(seed.db, params: params, paramVersion: 2),
          readKey: () async => key,
          adapter: net,
          logger: Logger(sink: say),
        ),
      );
      final before = net.exchanges.length;
      final answer = await answerService(
        seed,
        tap,
      ).answer(seed.caseId, sources: seed.sources);
      await seed.db.close();
      if (net.exchanges.length == before) fail('nothing was sent');
      final e = net.exchanges.last;
      final reason = (answer as AdviceAnswer).fallback;
      sent++;
      if (reason == null) passed++;
      final value = switch (tap.reply) {
        Ok(:final value) => value.value,
        _ => null,
      };
      say(
        '$name status=${e.status} ms=${e.millis} fault=$reason '
        '${jsonEncode(value)}',
      );
      if (e.status == 429) fail('429: stopped');
      if (e.status != 200) continue;
      if (reason == null) say('${answer.summary}\n${answer.explanation}');
      final body = jsonDecode(e.response) as Map<String, dynamic>;
      for (final c in body['candidates'] as List? ?? const []) {
        for (final part in (c as Map)['content']?['parts'] as List? ?? []) {
          (part as Map).remove('thoughtSignature');
        }
      }
      final text = const JsonEncoder.withIndent('  ').convert({
        'case': name,
        'instruction_version': answerPromptVersion,
        'input': jsonDecode(tap.input!),
        'response': body,
      });
      if (text.contains(key) ||
          blocklist.isBlocked(text.replaceAll(RegExp(r'\\[nrt"]'), '  '))) {
        say('NOT SAVED $name');
        continue;
      }
      File('$fixtures/answer_v${answerPromptVersion}_$name.json')
          .writeAsStringSync('$text\n');
    }
    say('passed $passed of $sent');
    say('ledger ${jsonEncode(net.ledger())}');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
