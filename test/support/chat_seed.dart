// The chat of the tests (O-02): its service over the shipped parameters, a
// network from fixtures and invented records.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show RawValuesInsertable, Value, Variable;
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/extraction_service.dart';
import 'package:sobat_bebek/data/kb/retriever.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/photo_service.dart';
import 'package:sobat_bebek/domain/photo/photo_rules.dart';
import 'package:sobat_bebek/domain/orchestrator/question_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/retrieval/params.dart';
import 'package:sobat_bebek/features/case/providers.dart' show Unjudged;
import 'package:sobat_bebek/features/chat/answer_service.dart';
import 'package:sobat_bebek/features/chat/chat_service.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';

import 'answer_seed.dart';
import 'llm_fake.dart';
import 'record_app.dart';

RedFlagWords redFlagWords() => RedFlagWords.fromJson(
  jsonDecode(File('assets/params/redflags_v4.json').readAsStringSync())
      as Map<String, dynamic>,
);

RetrievalParams retrievalParams() => RetrievalParams.fromJson(
  jsonDecode(File('assets/params/retrieval_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// The shipped llm parameters, which the quota guard of the app needs.
ParamFile llmParamFile() => (
  kind: ParamKind.llm,
  version: 1,
  text: File('assets/params/llm_v1.json').readAsStringSync(),
);

/// The reply of a recorded extraction fixture.
Reply recorded(String name) => answer(
  200,
  jsonEncode((jsonDecode(fixture(name)) as Map<String, dynamic>)['response']),
);

String recordedMessage(String name) =>
    (jsonDecode(fixture(name)) as Map<String, dynamic>)['message'] as String;

/// A reply, marked SYNTHETIC: [json] as the model's.
Reply synthetic(Object? json) => answer(
  200,
  jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': jsonEncode(json)},
          ],
        },
        'finishReason': 'STOP',
      },
    ],
  }),
);

/// A document the farmer added, one passage of invented text, with a vector
/// if [vector].
Future<void> addDocument(
  AppDatabase db,
  String farm, {
  String text =
      'Catatan karangan: pakan itik yang diganti mendadak dicatat setiap hari.',
  bool vector = false,
}) async {
  final source = await db.kbUserSourceDao.add(
    RawValuesInsertable({
      'farm_id': Variable(farm),
      'title': const Variable('Buku catatan uji'),
      'publisher': const Variable('Penerbit karangan'),
      'year': const Variable('2025'),
      'origin': Variable(KbOrigin.text.code),
    }),
  );
  final llm = shippedLlmParams();
  await db.kbUserChunkDao.add(
    KbUserChunksCompanion(
      farmId: Value(farm),
      sourceId: Value(source),
      ordinal: const Value(1),
      title: const Value('Buku catatan uji'),
      heading: const Value('Pakan'),
      body: Value(text),
      topics: const Value(''),
      excludedFromAnswers: const Value(false),
      synonyms: const Value(''),
      hash: const Value('hash-uji-1'),
      embedding: Value(
        vector
            ? (Uint8List(llm.embeddingDimensions * 4)
                ..[2] = 128
                ..[3] = 63)
            : null,
      ),
      embedModel: Value(vector ? llm.embeddingModel : null),
    ),
  );
}

ChatService chatService(
  AppDatabase db,
  String farm,
  FakeAdapter network, {
  String? key = testKey,
  bool exhausted = false,
  LlmParams? params,
  String? shippedLite,
  Unjudged unjudged = const {},
  String? shippedFlash,
  DailyRunner? runner,
  List<Uint8List> photos = const [],
}) {
  final log = Logger(sink: (_) {});
  final guard = QuotaGuard(
    db,
    params: params ?? shippedLlmParams(),
    paramVersion: 1,
    forcedExhausted: exhausted,
    shippedLite: shippedLite,
    shippedFlash: shippedFlash,
  );
  final llm = GeminiClient(
    guard: guard,
    readKey: () async => key,
    adapter: network,
    logger: log,
    maxRequests: questionCallBudget + (photos.isEmpty ? 0 : 1),
  );
  final blocklist = diskBlocklist();
  final cases = CaseService(db, farmId: farm, blocklist: blocklist, log: log);
  return ChatService(
    db,
    farmId: farm,
    extraction: ExtractionService(
      db,
      farmId: farm,
      llm: llm,
      words: redFlagWords(),
      blocklist: blocklist,
      log: log,
    ),
    cases: cases,
    answers: AnswerService(
      db,
      farmId: farm,
      cases: cases,
      llm: llm,
      rules: answerRules(),
      blocklist: blocklist,
      l10n: l10n,
      log: log,
    ),
    runner:
        runner ??
        DailyRunner(
          db,
          farmId: farm,
          notify: (_) async => false,
          blocklist: blocklist,
          log: log,
        ),
    retriever: () async => Retriever(
      db,
      farmId: farm,
      starter: null,
      llm: llm,
      guard: guard,
      params: retrievalParams(),
      blocklist: blocklist,
      log: log,
    ),
    llm: llm,
    unjudged: () => unjudged,
    l10n: l10n,
    photoService: photos.isEmpty
        ? null
        : PhotoService(llm: llm, rules: photoRules()),
    photos: photos,
    log: log,
  );
}

/// Marks the daily records as saved after anything made at the test clock's
/// time, which never moves.
Future<void> savedLater(AppDatabase db) => db
    .update(db.dailyRecords)
    .write(
      DailyRecordsCompanion(
        updatedAt: Value(db.clock.nowUtc().add(const Duration(seconds: 1))),
      ),
    );

/// The shipped list of photo signs and limits.
PhotoRules photoRules() => PhotoRules.fromJson(
  jsonDecode(File('assets/params/photo_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);
