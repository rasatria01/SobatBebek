// O-02 (T3-08, D-4) chat controller: takes a message through the question
// pipeline and keeps the history. The red-flag words run on every message
// first, with or without a key or a network (R4).
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/extraction_service.dart';
import '../../data/photo_service.dart';
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/reasoning/voi.dart';
import '../../domain/safety/send_gate.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/app_llm.dart';
import '../case/case_text.dart';
import '../case/providers.dart';
import '../library/providers.dart';
import '../record/providers.dart';
import '../settings/ai/providers.dart';
import 'answer_service.dart';
import 'chat_service.dart';
import 'photo/photo_controller.dart' show photoRulesProvider;
import 'providers.dart';

class ChatState {
  const ChatState({
    this.entries = const [],
    this.busy = false,
    this.fuller = false,
  });

  final List<ChatEntry> entries;
  final bool busy;

  /// "Jawaban lebih lengkap".
  final bool fuller;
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
    // Read again after a restore, and only then: a farm or blocklist that
    // loads late must not wipe the history or a message being taken.
    final db = ref.watch(databaseProvider);
    await ref.read(farmProvider.future);
    return ChatState(
      entries: await chatHistory(
        db,
        blocklist: await ref.read(blocklistProvider.future),
      ),
    );
  }

  void setFuller(bool fuller) {
    final now = state.value;
    if (now == null || now.busy) return;
    _set(now.entries, fuller: fuller);
  }

  /// Takes a message, with the kandang and the photos attached to it ([photos]
  /// are the cleaned ones of lib/domain/photo); returns the reply, if there is
  /// one.
  Future<ChatEntry?> send(
    String text, {
    String? cageId,
    List<Uint8List> photos = const [],
    bool voice = false,
  }) async {
    final message = text.trim();
    var now = state.value;
    if (message.isEmpty && photos.isEmpty || now == null || now.busy) {
      return null;
    }
    _set(now.entries, busy: true);
    var flags = const <RedFlag>{};
    var illness = false;
    int? wordsVersion;
    ChatEntry? reply;
    // What the photos showed comes before the reply to the question.
    ChatEntry? lead;
    ChatService? steps;
    try {
      final blocklist = await ref.read(blocklistProvider.future);
      final db = ref.read(databaseProvider);
      final cage = cageId == null ? null : await db.cageDao.byId(cageId);
      _set([
        ...now.entries,
        FarmerEntry(
          message.isEmpty ? '' : shownText(message, blocklist),
          chip: cage == null ? null : shownText(cage.name, blocklist),
          photos: photos.length,
        ),
      ], busy: true);
      final words = await ref.read(redFlagWordsProvider.future);
      wordsVersion = words.version;
      final screening = screenMessage(message, words, blocklist);
      flags = screening.flags;
      illness = screening.illness;
      steps = await _service(photos);
      final outcome = await runQuestion(
        steps,
        message,
        attached: cageId == null ? null : await cohortInCage(db, cageId),
        photo: photos.isNotEmpty,
        fuller: now.fuller,
      );
      final shown = steps.seen != null || steps.photoFailure != null
          ? PhotoEntry(steps.seen, failure: steps.photoFailure)
          : null;
      reply = switch (outcome) {
        QuestionGated() => VetEntry(
          cohortId: outcome.cohortId,
          caseId: outcome.caseId,
          flags: outcome.flags,
          holdId: outcome.holdId,
          unjudged: outcome.unjudged,
          unsent: outcome.unsent,
          fromVoice: voice,
        ),
        // Photos alone: what they showed is the whole reply.
        QuestionPhoto() => shown ?? const NoteEntry(ChatNote.failed),
        QuestionNotAsked() => NoteEntry(
          outcome.isRecordData ? ChatNote.recordData : ChatNote.notAsked,
        ),
        QuestionAnswered(:final answer, :final request) => steps.entryOf(
          answer,
          request,
        ),
      };
      if (!identical(reply, shown)) lead = shown;
      await steps.keep(reply);
    } catch (error) {
      // The type only: the message of a fault can quote the question.
      Logger().error('question not answered: ${error.runtimeType}');
      // R4: what the words found stands, whatever else failed.
      reply = flags.isEmpty && !illness
          ? const NoteEntry(ChatNote.failed)
          : VetEntry(
              flags: flags,
              unsent: true,
              fromVoice: voice,
              holdId: flags.isEmpty ? null : await _hold(flags, wordsVersion!),
            );
    }
    // The photos are not kept by the question, nor by an answer's service.
    steps?.forgetPhotos();
    _add([?lead, reply]);
    ref
      ..invalidate(holdsProvider)
      ..invalidate(chatModeProvider);
    return reply;
  }

  /// R4: the case on which the signs of a hold are saved, for [cohortId],
  /// opened if needed; null if it could not be had.
  Future<String?> signsFor(String holdId, String cohortId) =>
      _signs((service) => service.signsCase(holdId, cohortId, null));

  /// R4: the case on which signs are saved where no hold waits for them, as
  /// after a message about a sick duck; null if it could not be had.
  Future<String?> signsCaseOf(String cohortId) =>
      _signs((service) => service.caseFor(cohortId, null));

  Future<String?> _signs(
    Future<String> Function(ChatService service) open,
  ) async {
    final now = state.value;
    if (now == null || now.busy) return null;
    _set(now.entries, busy: true);
    try {
      return await open(await _service());
    } catch (error) {
      Logger().error('signs case not had: ${error.runtimeType}');
      return null;
    } finally {
      _add(const []);
      ref.invalidate(holdsProvider);
    }
  }

  /// Answers the follow-up question of [entry] (K-02) and the question again.
  /// Throws if the answer was not saved.
  Future<ChatEntry?> answerQuestion(
    AdviceEntry entry,
    EvidenceId question,
    QuestionAnswer picked,
  ) async {
    final now = state.value;
    if (now == null || now.busy) return null;
    _set(now.entries, busy: true);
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
        await service.answer(entry.request),
        entry.request,
      );
      await service.keep(reply);
      _add([FarmerEntry(answerText(_l10n, picked)), reply]);
      return reply;
    } catch (_) {
      _add(const []);
      rethrow;
    } finally {
      ref.invalidate(chatModeProvider);
    }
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

  Future<ChatService> _service([List<Uint8List> photos = const []]) async {
    final db = ref.read(databaseProvider);
    final farm = (await ref.read(farmProvider.future))!;
    final blocklist = await ref.read(blocklistProvider.future);
    final llm = appLlm(
      await ref.read(quotaGuardProvider.future),
      adapter: ref.read(llmAdapterProvider),
      // The photos are one more request.
      maxRequests: questionCallBudget + (photos.isEmpty ? 0 : 1),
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
      photoService: photos.isEmpty
          ? null
          : PhotoService(
              llm: llm,
              rules: await ref.read(photoRulesProvider.future),
            ),
      photos: photos,
    );
  }

  void _add(List<ChatEntry> more) => _set([...?state.value?.entries, ...more]);

  void _set(List<ChatEntry> entries, {bool busy = false, bool? fuller}) =>
      state = AsyncData(
        ChatState(
          entries: entries,
          busy: busy,
          fuller: fuller ?? state.value?.fuller ?? false,
        ),
      );
}
