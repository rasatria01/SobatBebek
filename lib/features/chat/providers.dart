// O-02 (T3-08) chat: its providers and controller. The red-flag words run on
// every message first, with or without a key or a network (R4).
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/extraction_service.dart';
import '../../domain/orchestrator/planner.dart' show shownCohortName;
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/reasoning/voi.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/answer_checks.dart';
import '../../llm/app_llm.dart';
import '../../llm/quota_guard.dart';
import '../case/case_text.dart';
import '../case/providers.dart';
import '../library/providers.dart';
import '../record/providers.dart';
import '../settings/ai/providers.dart';
import 'answer_service.dart';
import 'chat_service.dart';

/// The shipped answer rules and red-flag words; a change is a new file named
/// here.
const answerRulesAsset = 'assets/params/answer_v1.json';
const redFlagWordsAsset = 'assets/params/redflags_v2.json';

Future<Map<String, dynamic>> _asset(String path) async =>
    jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;

final answerRulesProvider = FutureProvider<AnswerRules>(
  (ref) async => AnswerRules.fromJson(await _asset(answerRulesAsset)),
);

final redFlagWordsProvider = FutureProvider<RedFlagWords>(
  (ref) async => RedFlagWords.fromJson(await _asset(redFlagWordsAsset)),
);

/// For the "Mode hemat" badge; the argument is the fuller answer switch.
final chatModeProvider = FutureProvider.autoDispose.family<LlmMode, bool>(
  (ref, fuller) async =>
      (await ref.watch(quotaGuardProvider.future)).mode(fuller: fuller),
);

/// A message waiting for the farmer to say which cohort it is about.
typedef CohortPick = ({
  String text,
  QuestionRead read,
  ChatService service,
  bool fuller,
  List<({String id, String name})> cohorts,
});

class ChatState {
  const ChatState({
    this.entries = const [],
    this.busy = false,
    this.fuller = false,
    this.pick,
  });

  final List<ChatEntry> entries;
  final bool busy;

  /// "Jawaban lebih lengkap".
  final bool fuller;
  final CohortPick? pick;
}

final chatProvider = AsyncNotifierProvider<ChatController, ChatState>(
  ChatController.new,
);

class ChatController extends AsyncNotifier<ChatState> {
  /// Chosen models the service refused, while the app runs.
  final _refused = <String>{};

  AppLocalizations get _l10n => lookupAppLocalizations(const Locale('id'));

  @override
  Future<ChatState> build() async {
    // Read again after a restore.
    final farm = ref.watch(farmProvider.future);
    final db = ref.watch(databaseProvider);
    final blocklist = ref.watch(blocklistProvider.future);
    await farm;
    return ChatState(
      entries: await chatHistory(db, blocklist: await blocklist),
    );
  }

  void setFuller(bool fuller) {
    final now = state.value;
    if (now == null || now.busy) return;
    _set(now.entries, fuller: fuller, pick: now.pick);
  }

  /// Takes a message; returns the reply, if there is one.
  Future<ChatEntry?> send(String text) async {
    final message = text.trim();
    var now = state.value;
    if (message.isEmpty || now == null || now.busy) return null;
    final blocklist = await ref.read(blocklistProvider.future);
    now = state.value!;
    if (now.busy) return null;
    _set([
      ...now.entries,
      FarmerEntry(shownText(message, blocklist)),
    ], busy: true);
    return _ask(message, fuller: now.fuller);
  }

  /// R4: the case on which the signs of a hold are saved, for [cohortId],
  /// opened if needed; null if it could not be had.
  Future<String?> signsFor(String holdId, String cohortId) async {
    final now = state.value;
    if (now == null || now.busy) return null;
    _set(now.entries, busy: true, pick: now.pick);
    try {
      return await (await _service()).signsCase(holdId, cohortId, null);
    } catch (error) {
      Logger().error('signs case not had: ${error.runtimeType}');
      return null;
    } finally {
      _add(const [], pick: state.value?.pick);
      ref.invalidate(holdsProvider);
    }
  }

  Future<ChatEntry?> pickCohort(String cohortId) async {
    final now = state.value;
    final pick = now?.pick;
    if (pick == null || now!.busy) return null;
    _set(now.entries, busy: true);
    return _ask(
      pick.text,
      fuller: pick.fuller,
      service: pick.service,
      read: pick.read,
      cohortId: cohortId,
    );
  }

  /// Answers the follow-up question of [entry] (K-02) and words the case again.
  /// Throws if the answer was not saved.
  Future<ChatEntry?> answerQuestion(
    AdviceEntry entry,
    EvidenceId question,
    QuestionAnswer picked,
  ) async {
    final now = state.value;
    if (now == null || now.busy) return null;
    _set(now.entries, busy: true, pick: now.pick);
    try {
      try {
        await ref
            .read(caseControllerProvider)
            .answer(entry.caseId, question, picked);
      } on CaseNotJudged catch (error, stack) {
        // The controller keeps the case with the vet.
        Logger().error('answer not judged', error, stack);
      } on StateError catch (error, stack) {
        // The case asks something else by now: the new answer shows it.
        Logger().error('question no longer asked', error, stack);
      }
      final service = entry.service;
      final reply = service.entryOf(
        await service.answer(
          entry.caseId,
          entry.found,
          fuller: entry.fuller,
          noDrop: entry.noDrop,
        ),
        cohortId: entry.cohortId,
        caseId: entry.caseId,
        sources: entry.found,
        fuller: entry.fuller,
        noDrop: entry.noDrop,
      );
      await service.keep(reply);
      // A message still waiting for its cohort stays waiting.
      _add([
        FarmerEntry(answerText(_l10n, picked)),
        reply,
      ], pick: state.value?.pick);
      return reply;
    } catch (_) {
      _add(const [], pick: state.value?.pick);
      rethrow;
    } finally {
      ref.invalidate(chatModeProvider);
    }
  }

  Future<ChatEntry?> _ask(
    String text, {
    required bool fuller,
    ChatService? service,
    QuestionRead? read,
    String? cohortId,
  }) async {
    var flags = const <RedFlag>{};
    int? wordsVersion;
    ChatEntry? reply;
    CohortPick? pick;
    try {
      final words = await ref.read(redFlagWordsProvider.future);
      wordsVersion = words.version;
      flags = words.find(text, await ref.read(blocklistProvider.future));
      final steps = service ?? await _service();
      final outcome = await runQuestion(
        steps,
        text,
        fuller: fuller,
        read: read,
        cohortId: cohortId,
      );
      switch (outcome) {
        case QuestionGated():
          reply = VetEntry(
            cohortId: outcome.cohortId,
            caseId: outcome.caseId,
            flags: outcome.flags,
            holdId: outcome.holdId,
            unjudged: outcome.unjudged,
          );
        case QuestionNeedsCohort():
          pick = (
            text: text,
            read: outcome.read,
            service: steps,
            fuller: fuller,
            cohorts: await _named(outcome.cohorts),
          );
        case QuestionNoCohort():
          reply = const NoteEntry(ChatNote.noCohorts);
        case QuestionNoAdvice():
          reply = NoteEntry(
            outcome.records == RecordsReading.missing
                ? ChatNote.noRecords
                : ChatNote.noDrop,
            cohortId: outcome.cohortId,
          );
        case QuestionNotAsked():
          reply = NoteEntry(
            outcome.isRecordData ? ChatNote.recordData : ChatNote.notAsked,
          );
        case QuestionAnswered():
          reply = steps.entryOf(
            outcome.answer,
            cohortId: outcome.cohortId,
            caseId: outcome.caseId,
            sources: outcome.sources,
            fuller: fuller,
            noDrop: outcome.noDrop,
          );
      }
      if (reply != null) await steps.keep(reply);
    } catch (error) {
      // The type only: the message of a fault can quote the question.
      Logger().error('question not answered: ${error.runtimeType}');
      // R4: what the words found stands, whatever else failed.
      reply = flags.isEmpty
          ? const NoteEntry(ChatNote.failed)
          : VetEntry(flags: flags, holdId: await _hold(flags, wordsVersion!));
    }
    _add([?reply], pick: pick);
    ref
      ..invalidate(holdsProvider)
      ..invalidate(chatModeProvider);
    return reply;
  }

  /// Keeps and audits the vet reply of a question that failed, with its hold.
  Future<String?> _hold(Set<RedFlag> flags, int wordsVersion) async {
    try {
      return await (await ref.read(caseServiceProvider.future))
          .addVetReply(flags: flags, paramVersion: 'redflags:$wordsVersion');
    } catch (error) {
      Logger().error('vet reply not kept: ${error.runtimeType}');
      return null;
    }
  }

  Future<ChatService> _service() async {
    final db = ref.read(databaseProvider);
    final farm = (await ref.read(farmProvider.future))!;
    final blocklist = await ref.read(blocklistProvider.future);
    final llm = appLlm(
      await ref.read(quotaGuardProvider.future),
      adapter: ref.read(llmAdapterProvider),
      maxRequests: questionCallBudget,
      refused: _refused,
    );
    final cases = await ref.read(caseServiceProvider.future);
    return ChatService(
      db,
      farmId: farm.id,
      extraction: ExtractionService(
        db,
        farmId: farm.id,
        llm: llm,
        words: await ref.read(redFlagWordsProvider.future),
        blocklist: blocklist,
      ),
      cases: cases,
      answers: AnswerService(
        db,
        farmId: farm.id,
        cases: cases,
        llm: llm,
        rules: await ref.read(answerRulesProvider.future),
        blocklist: blocklist,
        l10n: _l10n,
      ),
      runner: await ref.read(dailyRunnerProvider.future),
      retriever: () => ref.read(retrieverProvider.future),
      llm: llm,
      unjudged: () => ref.read(unjudgedCasesProvider),
      l10n: _l10n,
    );
  }

  Future<List<({String id, String name})>> _named(List<String> ids) async {
    final db = ref.read(databaseProvider);
    final blocklist = await ref.read(blocklistProvider.future);
    return [
      for (final id in ids)
        (
          id: id,
          name:
              shownCohortName((await db.cohortDao.byId(id))?.name, blocklist) ??
              _l10n.caseCohortFallback,
        ),
    ];
  }

  void _add(List<ChatEntry> more, {CohortPick? pick}) =>
      _set([...?state.value?.entries, ...more], pick: pick);

  void _set(
    List<ChatEntry> entries, {
    bool busy = false,
    bool? fuller,
    CohortPick? pick,
  }) => state = AsyncData(
    ChatState(
      entries: entries,
      busy: busy,
      fuller: fuller ?? state.value?.fuller ?? false,
      pick: pick,
    ),
  );
}
