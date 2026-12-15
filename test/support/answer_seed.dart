// Cases of the answer tests and recorder (O-02): invented numbers only.
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/orchestrator/facts_packet.dart';
import 'package:sobat_bebek/domain/orchestrator/question_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/features/chat/answer_service.dart';
import 'package:sobat_bebek/domain/safety/reply_checks.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import 'case_seed.dart';
import 'llm_fake.dart';
import 'record_app.dart';

const testKey = 'TEST-ONLY-NOT-A-REAL-KEY-0001';

ReplyRules answerRules() => ReplyRules.fromJson(
  jsonDecode(File('assets/params/answer_v3.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// A passage made up for the tests: no real publication.
const testSource = (
  id: 1,
  title: 'Catatan uji (karangan)',
  section: 'Pakan',
  text:
      'Pakan itik petelur sebaiknya diganti sedikit demi sedikit, dan telur '
      'dicatat setiap hari.',
);

/// The cases answered, by name.
const answerCases = {
  'drop': (feed: false, switched: false, price: 2000, source: false),
  'feed': (feed: true, switched: false, price: 2000, source: false),
  'switch': (feed: false, switched: true, price: 2000, source: false),
  'feed_switch': (feed: true, switched: true, price: 2000, source: false),
  'unpriced': (feed: false, switched: true, price: null, source: false),
  'drop_source': (feed: false, switched: false, price: 2000, source: true),
  'switch_source': (feed: true, switched: true, price: 2000, source: true),
};

typedef AnswerSeed = ({
  AppDatabase db,
  String farm,
  String cohort,
  String caseId,
  CaseService cases,
  List<AnswerSource> sources,
});

/// The case of [name] with its follow-up questions answered "unknown".
Future<AnswerSeed> seedAnswer(String name, {bool settle = true}) async {
  final spec = answerCases[name]!;
  final seed = await seedCase(
    feed: spec.feed,
    switched: spec.switched,
    eggPrice: spec.price,
  );
  final cases = CaseService(
    seed.db,
    farmId: seed.store.farmId,
    blocklist: diskBlocklist(),
    log: Logger(sink: (_) {}),
  );
  final caseId = (await seed.db.caseDao.all()).single.id;
  while (settle) {
    final view = await cases.view(caseId, cohortFallback: 'kelompok ini');
    final question = view.assessment!.question;
    if (question == null) break;
    await cases.answer(caseId, question, QuestionAnswer.unknown);
  }
  return (
    db: seed.db,
    farm: seed.store.farmId,
    cohort: seed.cohort,
    caseId: caseId,
    cases: cases,
    sources: [if (spec.source) testSource],
  );
}

LlmProvider fakeLlm(
  AppDatabase db,
  FakeAdapter network, {
  String? key = testKey,
  bool exhausted = false,
  LlmParams? params,
}) => GeminiClient(
  guard: QuotaGuard(
    db,
    params: params ?? shippedLlmParams(),
    paramVersion: 1,
    forcedExhausted: exhausted,
  ),
  readKey: () async => key,
  adapter: network,
  logger: Logger(sink: (_) {}),
);

AnswerService answerService(
  AnswerSeed seed,
  LlmProvider llm, {
  ReplyRules? rules,
}) => AnswerService(
  seed.db,
  farmId: seed.farm,
  cases: seed.cases,
  llm: llm,
  rules: rules ?? answerRules(),
  blocklist: diskBlocklist(),
  l10n: l10n,
  log: Logger(sink: (_) {}),
);

/// A question about the case of [seed] as the pipeline would ask it; without
/// [attached], a general one.
AnswerRequest<Object?> answerRequest(
  AnswerSeed seed, {
  String question = 'Kenapa telurnya turun?',
  bool attached = true,
  bool fuller = false,
  bool unread = false,
  RecordsReading records = RecordsReading.dropping,
}) => (
  question: question,
  attached: attached ? seed.cohort : null,
  meant: seed.cohort,
  caseId: attached ? seed.caseId : null,
  records: attached ? records : null,
  sources: null,
  fuller: fuller,
  unread: unread,
);

Future<ResponseBody> offline() async => throw DioException.connectionError(
  requestOptions: RequestOptions(),
  reason: 'offline',
);
