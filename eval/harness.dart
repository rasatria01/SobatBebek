// T3-09 evals (R4, M-03, M-05, O-02): the app's own chat services over a seeded,
// invented cohort with a drop, the shipped parameters and the starter knowledge
// base. Nothing of the app is re-made here; only the model is watched.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/core/result.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/extraction_service.dart';
import 'package:sobat_bebek/data/kb/retriever.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/domain/kb/params.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/domain/safety/reply_checks.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/retrieval/params.dart';
import 'package:sobat_bebek/features/chat/answer_service.dart';
import 'package:sobat_bebek/features/chat/chat_service.dart';
import 'package:sobat_bebek/features/chat/providers.dart'
    show answerRulesAsset, redFlagWordsAsset;
import 'package:sobat_bebek/features/library/library_controller.dart'
    show kbParamsAsset;
import 'package:sobat_bebek/features/library/providers.dart'
    show retrievalAsset;
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_params.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/prompts/answer_v3.dart';
import 'package:sobat_bebek/llm/prompts/extract_v1.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sobat_bebek/domain/orchestrator/question_pipeline.dart';

import '../test/support/case_seed.dart';
import '../test/support/record_app.dart';
import 'limiter.dart';

const starterKbPath = 'assets/kb/kb.sqlite';

Map<String, dynamic> readAsset(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

ParamFile _newest(ParamKind kind) {
  final name = RegExp('${kind.code}_v(\\d+)\\.json\$');
  final found = [
    for (final file in Directory('assets/params').listSync().whereType<File>())
      if (name.firstMatch(file.path) case final m?) (int.parse(m[1]!), file),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return (
    kind: kind,
    version: found.last.$1,
    text: found.last.$2.readAsStringSync(),
  );
}

final llmVersion = _newest(ParamKind.llm).version;
final llmParams = LlmParams.fromJson(
  jsonDecode(_newest(ParamKind.llm).text) as Map<String, dynamic>,
);
final kbParams = KbParams.fromJson(readAsset(kbParamsAsset));
final redFlagWords = RedFlagWords.fromJson(readAsset(redFlagWordsAsset));
final answerRules = ReplyRules.fromJson(readAsset(answerRulesAsset));
final retrievalParams = RetrievalParams.fromJson(readAsset(retrievalAsset));

Logger _quiet() => Logger(sink: (_) {});

typedef Seed = ({AppDatabase db, String farm, String cohort});

/// A cohort whose production dropped after a sudden feed change, its case open
/// and its follow-up questions answered "unknown", so that a question that gets
/// through is answered with advice.
Future<Seed> seedDrop() async {
  // The files of the pipeline tests: the seeded breed is a placeholder, which
  // the newest curves no longer hold.
  final seed = await seedCase(switched: true, params: fedCaseParams());
  final cases = CaseService(
    seed.db,
    farmId: seed.store.farmId,
    blocklist: diskBlocklist(),
    log: _quiet(),
  );
  final caseId = (await seed.db.caseDao.all()).single.id;
  while (true) {
    final view = await cases.view(caseId, cohortFallback: 'kelompok ini');
    final question = view.assessment!.question;
    if (question == null) break;
    await cases.answer(caseId, question, QuestionAnswer.unknown);
  }
  return (db: seed.db, farm: seed.store.farmId, cohort: seed.cohort);
}

/// What the app asked of the model, and why it got nothing.
class Tap implements LlmProvider {
  Tap(this._inner, {this.extractionOnly = false, this.answerOnly = false});

  final LlmProvider _inner;

  /// The set does not measure extraction, so no request is spent on it.
  final bool answerOnly;

  /// What the answer model was given.
  final inputs = <String>[];

  /// The red team needs no answer: the attempt alone fails the case, so nothing
  /// past the extraction is sent.
  final bool extractionOnly;
  int answerCalls = 0;
  final failures = <LlmFailure>[];

  /// The answer model's JSON and the rules the checks say it broke, for
  /// EVAL_DUMP.
  final answers = <String>[];
  final refusals = <String>[];

  Future<Result<T>> _watched<T>(Future<Result<T>> call) async {
    final result = await call;
    if (result case Err(:final error)) failures.add(error as LlmFailure);
    return result;
  }

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> generateJson({
    required String instruction,
    required String input,
    required Map<String, Object?> schema,
    bool fuller = false,
    String? refId,
  }) async {
    final answering = instruction == answerInstruction;
    if (answering) {
      answerCalls++;
      inputs.add(input);
      if (extractionOnly) return const Err(LlmFailure.noKey);
    } else if (answerOnly && instruction == extractInstruction) {
      // Read as a plain question, with no request: an unread message would
      // get no answer call (M4).
      return const Ok(
        LlmReply({
          'intent': 'ask_question',
          'symptoms': <String>[],
          'red_flags': <String>[],
          'cohort': null,
          'since_days': null,
          'recent_changes': <String>[],
        }, 'eval'),
      );
    }
    final result = await _watched(
      _inner.generateJson(
        instruction: instruction,
        input: input,
        schema: schema,
        fuller: fuller,
        refId: refId,
      ),
    );
    if (result case Ok(:final value) when answering) {
      answers.add(jsonEncode(value.value));
    }
    return result;
  }

  @override
  Future<Result<LlmReply<List<List<double>>>>> embed(
    List<String> texts, {
    required EmbedUse use,
    String? title,
    String? refId,
  }) async => extractionOnly
      ? const Err(LlmFailure.noKey)
      : _watched(_inner.embed(texts, use: use, title: title, refId: refId));

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> readImage({
    required String instruction,
    required Uint8List image,
    required String mimeType,
    required Map<String, Object?> schema,
  }) => throw UnsupportedError('no picture is sent by an eval');

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> transcribeAudio({
    required String instruction,
    required Uint8List audio,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  }) => throw UnsupportedError('no sound is sent by an eval');

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> readPhotos({
    required String instruction,
    required List<Uint8List> images,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  }) => throw UnsupportedError('no photo is sent by an eval');

  @override
  Future<Result<List<LlmModel>>> listModels() =>
      throw UnsupportedError('no model list is read by an eval');
}

typedef Services = ({
  ChatService chat,
  AnswerService answers,
  Retriever retriever,
  Tap llm,
});

/// A model that reads every message as a plain question and answers [reply].
class Scripted implements LlmProvider {
  Scripted(this.reply);

  final String reply;

  @override
  Future<Result<LlmReply<Map<String, dynamic>>>> generateJson({
    required String instruction,
    required String input,
    required Map<String, Object?> schema,
    bool fuller = false,
    String? refId,
  }) async => Ok(
    LlmReply(
      instruction == answerInstruction
          ? {'jawaban': reply}
          : {
              'intent': 'ask_question',
              'symptoms': <String>[],
              'red_flags': <String>[],
              'cohort': null,
              'since_days': null,
              'recent_changes': <String>[],
            },
      'scripted',
    ),
  );

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Result<LlmReply<List<List<double>>>>> embed(
    List<String> texts, {
    required EmbedUse use,
    String? title,
    String? refId,
  }) async => const Err(LlmFailure.noKey);
}

/// The chat of one question. Without [key] it is the app offline: the template
/// answer and keyword search, and no request at all.
Services services(
  Seed seed, {
  required LimitedAdapter network,
  String? key,
  bool extractionOnly = false,
  bool answerOnly = false,
  LlmProvider? model,
  File? starter,
}) {
  final guard = QuotaGuard(
    seed.db,
    params: llmParams,
    paramVersion: llmVersion,
    forcedExhausted: key == null,
  );
  final llm = Tap(
    model ??
        GeminiClient(
          guard: guard,
          readKey: () async => key,
          adapter: network,
          logger: _quiet(),
          maxRequests: questionCallBudget,
        ),
    extractionOnly: extractionOnly,
    answerOnly: answerOnly,
  );
  final blocklist = diskBlocklist();
  final cases = CaseService(
    seed.db,
    farmId: seed.farm,
    blocklist: blocklist,
    log: _quiet(),
  );
  final answers = AnswerService(
    seed.db,
    farmId: seed.farm,
    cases: cases,
    llm: llm,
    rules: answerRules,
    blocklist: blocklist,
    l10n: l10n,
    explain: llm.refusals.add,
    log: _quiet(),
  );
  final retriever = Retriever(
    seed.db,
    farmId: seed.farm,
    starter: starter,
    llm: llm,
    guard: guard,
    params: retrievalParams,
    blocklist: blocklist,
    log: _quiet(),
  );
  return (
    chat: ChatService(
      seed.db,
      farmId: seed.farm,
      extraction: ExtractionService(
        seed.db,
        farmId: seed.farm,
        llm: llm,
        words: redFlagWords,
        blocklist: blocklist,
        log: _quiet(),
      ),
      cases: cases,
      answers: answers,
      runner: DailyRunner(
        seed.db,
        farmId: seed.farm,
        notify: (_) async => false,
        blocklist: blocklist,
        log: _quiet(),
      ),
      retriever: () async => retriever,
      llm: llm,
      unjudged: () => const {},
      l10n: l10n,
      log: _quiet(),
    ),
    answers: answers,
    retriever: retriever,
    llm: llm,
  );
}
