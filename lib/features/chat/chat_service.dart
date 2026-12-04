// O-02 (T3-08): the chat's side of the question pipeline: its steps over the
// records, the cases, the model and the knowledge base, the replies kept in the
// message table, and the history read back. One service takes one question, so
// that its model requests share one budget.
//
// Passages are untrusted document text: they are quoted to the farmer and, under
// the rules of T3-04, can only make the answer model cite them.
import 'package:drift/drift.dart' show Value;

import '../../core/logger.dart';
import '../../data/case_service.dart';
import '../../data/daily_runner.dart';
import '../../data/database.dart';
import '../../data/extraction_service.dart';
import '../../data/kb/kb_search.dart' show readKbMeta;
import '../../data/kb/retriever.dart';
import '../../domain/evidence/extraction.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/record_types.dart';
import '../../domain/retrieval/ranking.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/llm_provider.dart';
import '../case/case_text.dart';
import '../case/providers.dart';
import 'answer_facts.dart';
import 'answer_service.dart';

/// Messages shown again when the chat is opened.
const _historyLength = 50;

/// The passages found for a question, and the version of the shipped base.
typedef Passages = ({List<Passage> passages, String? kbVersion});

sealed class ChatEntry {
  const ChatEntry();
}

/// [text] is null if it may not be shown (hard rule 3).
final class FarmerEntry extends ChatEntry {
  const FarmerEntry(this.text);

  final String? text;
}

/// R4: the vet message. [flags] are those of the farmer's message.
final class VetEntry extends ChatEntry {
  const VetEntry({
    this.cohortId,
    this.caseId,
    this.flags = const {},
    this.holdId,
    this.unjudged = false,
  });

  final String? cohortId;
  final String? caseId;
  final Set<RedFlag> flags;

  /// The hold this reply left; it is then kept already.
  final String? holdId;

  /// The app could not judge the case.
  final bool unjudged;
}

final class AdviceEntry extends ChatEntry {
  const AdviceEntry({
    required this.cohortId,
    required this.caseId,
    required this.answer,
    required this.found,
    required this.service,
    required this.fuller,
    this.noDrop = false,
  });

  final String cohortId;
  final String caseId;
  final AdviceAnswer answer;

  /// What retrieval gave; a source of [answer] with id n is its passage n-1.
  final Passages? found;

  /// Answers again, within the same budget, once a question is answered.
  final ChatService service;
  final bool fuller;
  final bool noDrop;

  Passage passageOf(AnswerSource source) => found!.passages[source.id - 1];
}

/// An answer of an earlier run of the app. Its steps are on the case screen.
final class PastAdviceEntry extends ChatEntry {
  const PastAdviceEntry(this.cohortId, this.caseId, this.text);

  final String cohortId;
  final String caseId;
  final String? text;
}

enum ChatNote { noCohorts, notAsked, recordData, failed, noRecords, noDrop }

final class NoteEntry extends ChatEntry {
  const NoteEntry(this.note, {this.cohortId});

  final ChatNote note;

  /// The cohort a note about records is of.
  final String? cohortId;
}

class ChatService implements QuestionSteps<Passages, CaseAnswer> {
  ChatService(
    this._db, {
    required this.farmId,
    required this.extraction,
    required this.cases,
    required this.answers,
    required this.runner,
    required this.retriever,
    required this.llm,
    required this.unjudged,
    required this.l10n,
    Logger? log,
  }) : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;
  final ExtractionService extraction;
  final CaseService cases;
  final AnswerService answers;
  final DailyRunner runner;

  /// Asked for only when a question gets as far as retrieval.
  final Future<Retriever> Function() retriever;

  /// The model of this question, which counts its requests.
  final LlmProvider llm;
  final Unjudged Function() unjudged;
  final AppLocalizations l10n;
  final Logger _log;

  @override
  Set<RedFlag> screen(String text) => extraction.screen(text);

  @override
  Future<QuestionRead> read(String text, {required bool useModel}) async {
    final found = await extraction.read(text, useModel: useModel);
    return (
      extraction: found.extraction,
      redFlags: found.redFlags,
      cohortId: found.cohortId,
    );
  }

  @override
  Future<List<String>> activeCohorts() async => [
    for (final c in await _db.cohortDao.active()) c.id,
  ];

  @override
  Future<String> hold(Set<RedFlag> flags, String? cohortId) =>
      cases.addVetReply(
        cohortId: cohortId,
        flags: flags,
        paramVersion: 'redflags:${extraction.words.version}',
      );

  @override
  Future<String> signsCase(
    String holdId,
    String cohortId,
    Extraction? extraction,
  ) async {
    // Held for its cohort even if no case can be had.
    await cases.attachHold(holdId, cohortId: cohortId);
    String caseId;
    try {
      caseId = await caseFor(cohortId, extraction);
    } catch (error) {
      final any = vetFirst(
        await cases.cases(cohortId: cohortId),
        unjudged(),
      ).firstOrNull;
      if (any == null) rethrow;
      _log.error('signs case not opened: ${error.runtimeType}');
      caseId = any.id;
    }
    await cases.attachHold(holdId, cohortId: cohortId, caseId: caseId);
    return caseId;
  }

  @override
  Future<bool> held(String? cohortId) => cases.held(cohortId);

  @override
  Future<String?> vetCase(String cohortId) async {
    // So that the gate has seen the latest records.
    Object? fault;
    try {
      await runner.run();
    } catch (error) {
      _log.error('daily run failed: ${error.runtimeType}');
      fault = error;
    }
    final now = unjudged();
    for (final c in await cases.cases(cohortId: cohortId)) {
      if (sendsToVet(c, now)) return c.id;
    }
    // R4: without the run, "no case sends to the vet" is not known.
    if (fault != null) throw CaseNotJudged(fault);
    return null;
  }

  @override
  Future<RecordsReading> records(String cohortId, Extraction? extraction) =>
      runner.readingFor(
        cohortId,
        symptoms: extraction?.symptoms ?? const {},
        saysSuddenChange: extraction?.saysSuddenFeedChange,
      );

  @override
  Future<String> caseFor(String cohortId, Extraction? extraction) async {
    final symptoms = extraction?.symptoms ?? const <Symptom>{};
    final sudden = extraction?.saysSuddenFeedChange;
    return await cases.caseForQuestion(
          cohortId,
          symptoms: symptoms,
          saysSuddenChange: sudden,
        ) ??
        await runner.openForQuestion(
          cohortId,
          symptoms: symptoms,
          saysSuddenChange: sudden,
        );
  }

  @override
  Future<Passages> retrieve(
    String caseId,
    String text, {
    required bool fuller,
  }) async {
    final view = await cases.view(
      caseId,
      cohortFallback: l10n.caseCohortFallback,
    );
    final a = view.assessment;
    final search = await retriever();
    final found = await search.search(
      [if (a != null) causeText(l10n, leadingCause(a)), text].join(' '),
      refId: caseId,
      via: llm,
      // A fuller answer keeps its spare request for the step down.
      semantic: !fuller,
    );
    String? version;
    try {
      if (search.starter case final file?) version = readKbMeta(file).version;
    } catch (error) {
      _log.warn('starter base not readable: ${error.runtimeType}');
    }
    return (
      passages: [for (final f in found.passages) f.passage],
      kbVersion: version,
    );
  }

  @override
  Future<CaseAnswer> answer(
    String caseId,
    Passages? sources, {
    required bool fuller,
    required bool noDrop,
  }) {
    final passages = sources?.passages ?? const <Passage>[];
    return answers.answer(
      caseId,
      sources: [
        for (final (i, p) in passages.indexed)
          (id: i + 1, title: p.title, section: p.heading, text: p.text),
      ],
      unjudged: unjudged,
      fuller: fuller,
      lead: noDrop ? l10n.chatNoDropLead : null,
      trace: [
        'kb:${sources?.kbVersion ?? 'none'}',
        'chunks:${passages.isEmpty ? 'none' : passages.map((p) => p.hash).join('+')}',
      ],
    );
  }

  /// The entry of an answer about a case.
  ChatEntry entryOf(
    CaseAnswer answer, {
    required String cohortId,
    required String caseId,
    required Passages? sources,
    required bool fuller,
    bool noDrop = false,
  }) => switch (answer) {
    AdviceAnswer() => AdviceEntry(
      cohortId: cohortId,
      caseId: caseId,
      answer: answer,
      found: sources,
      service: this,
      fuller: fuller,
      noDrop: noDrop,
    ),
    ReferredAnswer(caseId: final referred) => VetEntry(
      cohortId: cohortId,
      caseId: referred,
    ),
    UnjudgedAnswer() => VetEntry(
      cohortId: cohortId,
      caseId: caseId,
      unjudged: true,
    ),
  };

  /// Keeps the reply in the chat. A failure is logged: the reply is shown
  /// either way.
  Future<void> keep(ChatEntry entry) async {
    try {
      switch (entry) {
        // A hold was kept, and audited, when it was made.
        case VetEntry(holdId: null, :final cohortId, :final caseId):
          await cases.addVetReply(
            cohortId: cohortId,
            caseId: caseId,
            flags: entry.flags,
            paramVersion: 'redflags:${extraction.words.version}',
          );
        case AdviceEntry(:final caseId, :final answer):
          // The advice itself is audited by AnswerService.
          final text = '${answer.summary}\n${answer.explanation}';
          await _db.transaction(
            () => _db.messageDao.add(
              MessagesCompanion(
                farmId: Value(farmId),
                caseId: Value(caseId),
                role: const Value(MessageRole.app),
                body: Value(
                  String.fromCharCodes(text.runes.take(maxMessageRunes)),
                ),
                llmModel: Value(answer.model),
              ),
            ),
          );
        case VetEntry() || FarmerEntry() || PastAdviceEntry() || NoteEntry():
          break;
      }
    } catch (error) {
      // The type only: the message of a database fault can quote the text.
      _log.error('reply not kept: ${error.runtimeType}');
    }
  }
}

/// [text] if it may be shown (hard rule 3).
String? shownText(String? text, Blocklist blocklist) =>
    text == null || blocklist.isBlocked(text) ? null : text;

/// The kept messages, oldest first. What a farmer typed or a restored backup
/// holds is scanned before it is shown.
Future<List<ChatEntry>> chatHistory(
  AppDatabase db, {
  required Blocklist blocklist,
}) async {
  final rows = await db.messageDao.all();
  final entries = <ChatEntry>[];
  for (final row in rows.skip(
    rows.length > _historyLength ? rows.length - _historyLength : 0,
  )) {
    final caseId = row.caseId;
    final cohortId =
        row.cohortId ??
        (caseId == null ? null : (await db.caseDao.byId(caseId))?.cohortId);
    switch (row.role) {
      case MessageRole.farmer:
        entries.add(FarmerEntry(shownText(row.body, blocklist)));
      case MessageRole.vet:
        final signs = row.heldSigns;
        entries.add(
          VetEntry(
            cohortId: cohortId,
            caseId: caseId,
            flags: signs == null ? const {} : heldFlags(signs),
            holdId: signs == null ? null : row.id,
          ),
        );
      case MessageRole.app:
        if (cohortId != null) {
          entries.add(
            PastAdviceEntry(cohortId, caseId!, shownText(row.body, blocklist)),
          );
        }
    }
  }
  return entries;
}
