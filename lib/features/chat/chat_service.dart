// O-02 (T3-08, D-4): the chat's side of the question pipeline: its steps over
// the records, the cases, the model and the knowledge base, the replies kept in
// the message table, and the history read back. One service takes one question,
// so that its model requests share one budget.
//
// Passages are untrusted document text: they are quoted to the farmer and go to
// the model as data; its answer is checked by lib/domain/safety.
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;

import '../../core/logger.dart';
import '../../core/result.dart';
import '../../data/case_service.dart';
import '../../data/daily_runner.dart';
import '../../data/database.dart';
import '../../data/extraction_service.dart';
import '../../data/kb/kb_search.dart' show readKbMeta;
import '../../data/kb/retriever.dart';
import '../../data/photo_service.dart';
import '../../domain/evidence/extraction.dart';
import '../../domain/orchestrator/case_pipeline.dart';
import '../../domain/orchestrator/facts_packet.dart';
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/photo/photo_signs.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/record_types.dart';
import '../../domain/retrieval/ranking.dart';
import '../../domain/safety/blocklist.dart';
import '../../domain/safety/send_gate.dart';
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

/// [text] is null if it may not be shown (hard rule 3). [chip] names the
/// kandang that was attached, [photos] how many photos were.
final class FarmerEntry extends ChatEntry {
  const FarmerEntry(this.text, {this.chip, this.photos = 0});

  final String? text;
  final String? chip;
  final int photos;

  bool get photo => photos > 0;
}

/// R4: the vet message. [flags] are those of the farmer's message.
final class VetEntry extends ChatEntry {
  const VetEntry({
    this.cohortId,
    this.caseId,
    this.flags = const {},
    this.holdId,
    this.unjudged = false,
    this.unsent = false,
    this.fromVoice = false,
  });

  final String? cohortId;
  final String? caseId;
  final Set<RedFlag> flags;

  /// The hold this reply left; it is then kept already.
  final String? holdId;

  /// The app could not judge the case.
  final bool unjudged;

  /// Nothing of the message left the phone.
  final bool unsent;

  /// The words came from a voice note, whose recording did go to the service.
  final bool fromVoice;
}

/// An answer that is shown with what retrieval found for it.
sealed class SourcedEntry extends ChatEntry {
  const SourcedEntry(this.cohortId, this.found);

  /// Null for a general question.
  final String? cohortId;
  final Passages? found;

  /// A source with id n is passage n-1 of [found].
  Passage passageOf(AnswerSource source) => found!.passages[source.id - 1];
}

/// The built-in answer about a case.
final class AdviceEntry extends SourcedEntry {
  const AdviceEntry({
    required String cohortId,
    required this.answer,
    required this.request,
    required this.service,
    Passages? found,
  }) : super(cohortId, found);

  final AdviceAnswer answer;

  /// What was asked, to answer again once a question is answered, within the
  /// same budget of [service].
  final AnswerRequest<Passages> request;
  final ChatService service;

  String get caseId => request.caseId!;
}

/// Words of the model, or the built-in words where there is no case.
final class ReplyEntry extends SourcedEntry {
  const ReplyEntry({
    required String? cohortId,
    required this.text,
    required this.sources,
    this.caseId,
    this.notes = const [],
    this.model,
    Passages? found,
  }) : super(cohortId, found);

  final String text;
  final List<AnswerSource> sources;
  final String? caseId;
  final List<String> notes;

  /// Null for the built-in words.
  final String? model;
}

/// An answer of an earlier run of the app. Its steps are on the case screen.
final class PastAdviceEntry extends ChatEntry {
  const PastAdviceEntry(this.cohortId, this.caseId, this.text, this.free);

  final String? cohortId;
  final String? caseId;
  final String? text;

  /// The words are the model's.
  final bool free;
}

enum ChatNote { notAsked, recordData, failed }

/// M3: what the photos of a question showed, the signs of the fixed list and no
/// more. [reading] is null if they could not be read, and [failure] says why.
/// The signs sure enough are evidence E8; the others are "belum pasti".
final class PhotoEntry extends ChatEntry {
  const PhotoEntry(this.reading, {this.failure});

  final PhotoReading? reading;
  final LlmFailure? failure;
}

final class NoteEntry extends ChatEntry {
  const NoteEntry(this.note);

  final ChatNote note;
}

class ChatService implements QuestionSteps<Passages, ChatAnswer> {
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
    this.photoService,
    this.photos = const [],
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

  /// M3: what reads the cleaned photos of this question. They are held in
  /// memory only until they are read ([forgetPhotos]): this service outlives
  /// the question, as an answer keeps it to ask again.
  final PhotoService? photoService;

  /// The photos still held; none once they were read or forgotten.
  List<Uint8List> photos;

  void forgetPhotos() => photos = const [];

  /// What the photos showed, or why not, once [readPhotos] has run.
  PhotoReading? seen;
  LlmFailure? photoFailure;

  /// The signs of the photos that are sure enough to be evidence E8.
  List<SeenSign> get _visual => seen?.visible ?? const [];

  @override
  Future<PhotoReading?> readPhotos() async {
    final service = photoService;
    final given = photos;
    forgetPhotos();
    if (service == null || given.isEmpty) return null;
    switch (await service.read(given, refId: _db.ids.next())) {
      case Ok(:final value):
        return seen = value;
      case Err(:final error):
        photoFailure = error is LlmFailure ? error : LlmFailure.internal;
        return null;
    }
  }

  @override
  Screening screen(String text) =>
      screenMessage(text, extraction.words, extraction.blocklist);

  @override
  Future<List<String>> named(String text) async {
    final active = await _db.cohortDao.active();
    // A kandang named stands for the batch living in it now.
    final cages = await _db.cageDao.all();
    final placed = {
      for (final p in await _db.placementDao.selectLive().get())
        p.cageId: p.cohortId,
    };
    return {
      ...allNamedIn({for (final c in active) c.id: c.name}, text),
      for (final id in allNamedIn({for (final c in cages) c.id: c.name}, text))
        ?placed[id],
    }.toList();
  }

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
        visual: _visual,
      );

  @override
  Future<String> caseFor(String cohortId, Extraction? extraction) async {
    final symptoms = extraction?.symptoms ?? const <Symptom>{};
    final sudden = extraction?.saysSuddenFeedChange;
    return await cases.caseForQuestion(
          cohortId,
          symptoms: symptoms,
          saysSuddenChange: sudden,
          visual: _visual,
        ) ??
        await runner.openForQuestion(
          cohortId,
          symptoms: symptoms,
          saysSuddenChange: sudden,
          visual: _visual,
        );
  }

  @override
  Future<Passages> retrieve(
    String? caseId,
    String text, {
    required bool fuller,
  }) async {
    CaseAssessment? a;
    if (caseId != null) {
      a = (await cases.view(
        caseId,
        cohortFallback: l10n.caseCohortFallback,
      )).assessment;
    }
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
  Future<ChatAnswer> answer(AnswerRequest<Passages> request) {
    final passages = request.sources?.passages ?? const <Passage>[];
    return answers.answer(
      request,
      sources: [
        for (final (i, p) in passages.indexed)
          (id: i + 1, title: p.title, section: p.heading, text: p.text),
      ],
      unjudged: unjudged,
      trace: [
        'kb:${request.sources?.kbVersion ?? 'none'}',
        'chunks:${passages.isEmpty ? 'none' : passages.map((p) => p.hash).join('+')}',
      ],
    );
  }

  /// The entry of an answer to [request].
  ChatEntry entryOf(ChatAnswer answer, AnswerRequest<Passages> request) {
    final cohortId = request.attached;
    final found = request.sources;
    return switch (answer) {
      AdviceAnswer() => AdviceEntry(
        cohortId: cohortId!,
        answer: answer,
        request: request,
        service: this,
        found: found,
      ),
      FreeAnswer() => ReplyEntry(
        cohortId: cohortId,
        caseId: request.caseId,
        text: answer.text,
        notes: answer.notes,
        sources: answer.sources,
        model: answer.model,
        found: found,
      ),
      PlainAnswer() => ReplyEntry(
        cohortId: cohortId,
        text: answer.text,
        sources: answer.sources,
        found: found,
      ),
      ReferredAnswer(caseId: final referred) => VetEntry(
        cohortId: request.meant,
        caseId: referred,
      ),
      UnjudgedAnswer() => VetEntry(
        cohortId: request.meant,
        caseId: request.caseId,
        unjudged: true,
      ),
    };
  }

  Future<void> _keepApp(
    String text, {
    String? cohortId,
    String? caseId,
    String? model,
  }) => _db.transaction(
    () => _db.messageDao.add(
      MessagesCompanion(
        farmId: Value(farmId),
        cohortId: Value(cohortId),
        caseId: Value(caseId),
        role: const Value(MessageRole.app),
        body: Value(String.fromCharCodes(text.runes.take(maxMessageRunes))),
        llmModel: Value(model),
      ),
    ),
  );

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
        case AdviceEntry(:final caseId, :final cohortId, :final answer):
          // The advice itself is audited by AnswerService.
          await _keepApp(
            '${answer.summary}\n${answer.explanation}',
            cohortId: cohortId,
            caseId: caseId,
          );
        case ReplyEntry(:final text, :final cohortId, :final caseId):
          await _keepApp(
            text,
            cohortId: cohortId,
            caseId: caseId,
            model: entry.model,
          );
        case VetEntry() ||
            FarmerEntry() ||
            PastAdviceEntry() ||
            NoteEntry() ||
            PhotoEntry():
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
        final text = shownText(row.body, blocklist);
        // A restored backup holds no words of the app: the case says it again.
        if (text != null || caseId != null) {
          entries.add(
            PastAdviceEntry(cohortId, caseId, text, row.llmModel != null),
          );
        }
    }
  }
  return entries;
}
