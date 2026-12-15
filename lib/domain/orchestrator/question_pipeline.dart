// O-02 (T3-08, D-4) question pipeline: the order in which a farmer's question
// is taken. Everything that can stop a question is decided on the phone before
// anything is sent: the words about a red flag, sickness or treatment (R4), a
// hold, a case that sends to the vet. A photo cannot be screened before it is
// sent, so it goes only after those, and what it shows (M3: a red-flag sign
// goes to the vet like a typed one) is read before extraction. Then comes
// extraction (LLM call 1), the gate again, what the records of an attached kandang say, its
// case, retrieval and the answer (LLM call 3). The app gives the steps; the
// order is here. Pure Dart.

import '../evidence/extraction.dart';
import '../photo/photo_signs.dart';
import '../reasoning/red_flags.dart';
import '../safety/send_gate.dart';

/// Model requests one question may cost, embedding included.
const questionCallBudget = 3;

/// What a message said. [extraction] is null without a usable reading of the
/// model; [cohortId] is the batch the message names, null if none for certain.
typedef QuestionRead = ({
  Extraction? extraction,
  Set<RedFlag> redFlags,
  String? cohortId,
});

/// What the records of a batch let a question be answered with.
enum RecordsReading {
  /// No recent egg count.
  missing,

  /// No drop, and nothing reported: no cause and no actions.
  quiet,

  /// No drop, which the built-in answer says first, but something reported.
  steadyButReported,

  /// A drop, or none can be ruled out.
  dropping,
}

/// What an answer is asked for. Records go only with [attached]; [meant] is
/// the batch whose hold or vet case stops the answer. [unread]: the model was
/// asked to read the message and gave nothing usable, so the answer is the
/// built-in one and no more is sent.
typedef AnswerRequest<S> = ({
  String question,
  String? attached,
  String? meant,
  String? caseId,
  RecordsReading? records,
  S? sources,
  bool fuller,
  bool unread,
});

abstract interface class QuestionSteps<S, A> {
  /// The red flags and illness of the words alone, with no network.
  Screening screen(String text);

  /// Every active batch the words name, by its own name or its kandang's, with
  /// no network.
  Future<List<String>> named(String text);

  /// What the photos of the question show, read by the model; null if they
  /// could not be read (offline, no key, no calls left, a broken answer). Only
  /// asked after the gates, so it is never asked for a held batch.
  Future<PhotoReading?> readPhotos();

  /// Keeps the message and, with [useModel], has the model read it.
  Future<QuestionRead> read(String text, {required bool useModel});

  Future<List<String>> activeCohorts();

  /// Holds advice back until the farmer deals with [flags], of the batch or,
  /// with null, of every batch. Keeps the reply to the vet and returns the id
  /// of the hold.
  Future<String> hold(Set<RedFlag> flags, String? cohortId);

  /// Gets the case on which the signs of a hold are saved, opened if needed.
  Future<String> signsCase(
    String holdId,
    String cohortId,
    Extraction? extraction,
  );

  /// Whether a hold keeps advice back for the batch; with null, for all.
  Future<bool> held(String? cohortId);

  /// A case of the batch that sends to the vet; null: none. Throws if that
  /// cannot be told from the latest records.
  Future<String?> vetCase(String cohortId);

  Future<RecordsReading> records(String cohortId, Extraction? extraction);

  /// The case the question is answered from, opened and judged if needed.
  Future<String> caseFor(String cohortId, Extraction? extraction);

  Future<S> retrieve(String? caseId, String text, {required bool fuller});

  /// [AnswerRequest.sources] is null if retrieval failed.
  Future<A> answer(AnswerRequest<S> request);
}

sealed class QuestionOutcome<S, A> {
  const QuestionOutcome(this.read);

  final QuestionRead read;
}

/// R4: to the vet, with no advice. [flags] are those of the message, still to
/// be confirmed; empty for sickness without a referral sign, or if the batch
/// already has a case that sends there or a hold, or if the app cannot tell
/// ([unjudged]). [unsent] says that nothing of the message left the phone.
final class QuestionGated<S, A> extends QuestionOutcome<S, A> {
  const QuestionGated(
    super.read,
    this.flags, {
    this.cohortId,
    this.caseId,
    this.holdId,
    this.unjudged = false,
    this.unsent = false,
  });

  final Set<RedFlag> flags;
  final String? cohortId;
  final String? caseId;

  /// The hold [flags] left.
  final String? holdId;
  final bool unjudged;
  final bool unsent;
}

/// A photo, with no question the words or the records could answer: it was
/// read (or could not be), and what it showed is for the farmer to see.
final class QuestionPhoto<S, A> extends QuestionOutcome<S, A> {
  const QuestionPhoto(super.read);
}

/// The message has no words, or the model read that it asks nothing and
/// reports nothing.
final class QuestionNotAsked<S, A> extends QuestionOutcome<S, A> {
  const QuestionNotAsked(super.read);

  /// It is data for the daily record.
  bool get isRecordData => read.extraction?.intent == MessageIntent.recordData;
}

final class QuestionAnswered<S, A> extends QuestionOutcome<S, A> {
  const QuestionAnswered(
    super.read, {
    required this.request,
    required this.answer,
  });

  final AnswerRequest<S> request;
  final A answer;

  /// The attached batch; null for a general question.
  String? get cohortId => request.attached;
  String? get caseId => request.caseId;
  S? get sources => request.sources;
}

final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _asksNothing(Extraction? e) =>
    e != null &&
    (e.intent == MessageIntent.recordData || e.intent == MessageIntent.other) &&
    e.symptoms.isEmpty &&
    e.changes.isEmpty &&
    e.sinceDays == null;

const QuestionRead _unread = (extraction: null, redFlags: {}, cohortId: null);

/// Takes [text] through the steps. [attached] is the batch of the kandang the
/// farmer attached; without it the question is general and no records go with
/// it. [photo] says that a photo came with it.
Future<QuestionOutcome<S, A>> runQuestion<S, A>(
  QuestionSteps<S, A> steps,
  String text, {
  String? attached,
  bool photo = false,
  bool fuller = false,
}) async {
  final screening = steps.screen(text);
  if (!screening.mustNotSend && !photo && !_word.hasMatch(text)) {
    return QuestionNotAsked(await steps.read(text, useModel: false));
  }

  // The batch a hold or a vet case is looked for: the attached one, else the
  // one named, else the only one there is.
  // Every batch the words name is checked, not only the one that is meant.
  String? meant = attached;
  var named = const <String>[];
  try {
    named = await steps.named(text);
    meant ??= named.length == 1 ? named.single : null;
    if (meant == null) {
      final cohorts = await steps.activeCohorts();
      if (cohorts.length == 1) meant = cohorts.single;
    }
  } catch (_) {
    // What the words found still stands.
    if (!screening.mustNotSend) rethrow;
  }

  Future<QuestionGated<S, A>> vet(
    QuestionRead read,
    Set<RedFlag> flags, {
    String? cohort,
    required bool unsent,
  }) async {
    String? holdId, signs;
    if (flags.isNotEmpty) {
      try {
        // The hold first: whatever fails after it, advice is held back.
        holdId = await steps.hold(flags, cohort);
        if (cohort != null) {
          signs = await steps.signsCase(holdId, cohort, read.extraction);
        }
      } catch (_) {
        // The vet either way.
      }
    }
    return QuestionGated(
      read,
      flags,
      cohortId: cohort,
      caseId: signs,
      holdId: holdId,
      unsent: unsent,
    );
  }

  /// R4: the hold and the open vet case of [cohort]; with null, only a hold of
  /// every batch.
  Future<QuestionGated<S, A>?> gate(
    QuestionRead read,
    String? cohort, {
    required bool unsent,
  }) async {
    try {
      if (await steps.held(cohort)) {
        return QuestionGated(read, const {}, cohortId: cohort, unsent: unsent);
      }
      final referred = cohort == null ? null : await steps.vetCase(cohort);
      return referred == null
          ? null
          : QuestionGated(
              read,
              const {},
              cohortId: cohort,
              caseId: referred,
              unsent: unsent,
            );
    } catch (_) {
      // Not judged is never all clear.
      return QuestionGated(
        read,
        const {},
        cohortId: cohort,
        unjudged: true,
        unsent: unsent,
      );
    }
  }

  /// [gate] of the batch meant and of each one named or attached, the first
  /// that stops.
  Future<QuestionGated<S, A>?> gateAll(
    QuestionRead read, {
    required bool unsent,
    String? also,
  }) async {
    for (final cohort in {meant, attached, ...named, also}) {
      if (cohort == null && meant != null) continue;
      if (await gate(read, cohort, unsent: unsent) case final stopped?) {
        return stopped;
      }
    }
    return null;
  }

  Future<QuestionRead> kept() async {
    try {
      return await steps.read(text, useModel: false);
    } catch (_) {
      return _unread;
    }
  }

  if (screening.mustNotSend) {
    return vet(await kept(), screening.flags, cohort: meant, unsent: true);
  }
  if (await gateAll(_unread, unsent: true) case final stopped?) {
    await kept();
    return stopped;
  }

  final words = _word.hasMatch(text);
  final taken = words ? await steps.read(text, useModel: true) : _unread;
  // R4: with words, a photo is sent only after what they say has been judged:
  // a batch they name may be held or have an open vet case (the same gate as
  // below), and red flags in them go to the vet whatever the photo shows.
  if (photo && words && taken.redFlags.isEmpty) {
    if (taken.cohortId case final other?) {
      if (await gateAll(taken, unsent: false, also: other)
          case final stopped?) {
        return stopped;
      }
    }
  }
  PhotoReading? seen;
  if (photo && taken.redFlags.isEmpty) {
    try {
      seen = await steps.readPhotos();
    } catch (_) {
      // A photo that cannot be read is no photo: the words still count.
    }
    // R4: a red-flag sign of a photo sends to the vet, as typed words do.
    if (seen != null && seen.redFlags.isNotEmpty) {
      return vet(
        words ? taken : await kept(),
        seen.redFlags,
        cohort: attached ?? taken.cohortId ?? meant,
        unsent: false,
      );
    }
  }
  // A photo alone: no message is kept or read, and with nothing sure to see
  // there is nothing to answer.
  if (!words && (seen == null || seen.visible.isEmpty)) {
    return QuestionPhoto(_unread);
  }

  // The model may know a sign or a symptom that the words do not list.
  final symptoms = taken.extraction?.symptoms ?? const <Symptom>{};
  // A sure sign on a photo is a sign of a sick duck, a symptom (E8).
  final sick = seen?.visible.isNotEmpty ?? false;
  if (taken.redFlags.isNotEmpty || symptoms.isNotEmpty || sick) {
    final cohort = attached ?? taken.cohortId ?? meant;
    if (taken.redFlags.isNotEmpty || cohort == null) {
      return vet(taken, taken.redFlags, cohort: cohort, unsent: false);
    }
    // The symptoms are kept on a case, which the referral rules then judge.
    String? referred;
    try {
      await steps.caseFor(cohort, taken.extraction);
      referred = await steps.vetCase(cohort);
    } catch (_) {
      // The vet either way.
    }
    return QuestionGated(taken, const {}, cohortId: cohort, caseId: referred);
  }
  if (taken.cohortId case final other?) {
    if (await gateAll(taken, unsent: false, also: other) case final stopped?) {
      return stopped;
    }
  }
  if (_asksNothing(taken.extraction) && (seen?.visible.isEmpty ?? true)) {
    return QuestionNotAsked(taken);
  }

  RecordsReading? records;
  String? caseId;
  if (attached != null) {
    records = await steps.records(attached, taken.extraction);
    if (records == RecordsReading.dropping ||
        records == RecordsReading.steadyButReported) {
      caseId = await steps.caseFor(attached, taken.extraction);
    }
  }
  // A case just opened, or a death recorded since, may send to the vet.
  if (await gateAll(taken, unsent: false, also: taken.cohortId)
      case final stopped?) {
    return stopped;
  }
  S? sources;
  try {
    sources = await steps.retrieve(caseId, text, fuller: fuller);
  } catch (_) {
    // An answer without sources says that there is no guide for it.
  }
  final AnswerRequest<S> request = (
    question: text,
    attached: attached,
    meant: meant,
    caseId: caseId,
    records: records,
    sources: sources,
    fuller: fuller,
    unread: taken.extraction == null,
  );
  return QuestionAnswered(
    taken,
    request: request,
    answer: await steps.answer(request),
  );
}
