// O-02 (T3-08) question pipeline: the order in which a farmer's question is
// taken. The red-flag words (R4), extraction (LLM call 1), the referral gate and
// the hold a red flag leaves, the cohort, what its records say, its case
// (evidence, network, rules, and a question or a ranking), retrieval, then the
// answer and its checks (LLM call 3). The app gives the steps; the order, above
// all that the gate comes before retrieval and the answer model, is here. Pure
// Dart.

import '../evidence/extraction.dart';
import '../reasoning/red_flags.dart';

/// Model requests one question may cost, embedding included.
const questionCallBudget = 3;

/// What a message said. [extraction] is null without a usable reading of the
/// model; [cohortId] is null if the message does not settle the cohort.
typedef QuestionRead = ({
  Extraction? extraction,
  Set<RedFlag> redFlags,
  String? cohortId,
});

/// What the records of a cohort let a question be answered with.
enum RecordsReading {
  /// No recent egg count: records are needed first.
  missing,

  /// No drop, and nothing reported: no cause and no actions.
  quiet,

  /// No drop, which the answer says first, but the farmer reported something.
  steadyButReported,

  /// A drop, or none can be ruled out.
  dropping,
}

abstract interface class QuestionSteps<S, A> {
  /// The red flags of the words alone, at once and with no network.
  Set<RedFlag> screen(String text);

  /// Keeps the message and, with [useModel], has the model read it.
  Future<QuestionRead> read(String text, {required bool useModel});

  Future<List<String>> activeCohorts();

  /// Holds advice back until the farmer deals with [flags], of the cohort or,
  /// with null, of every cohort. Keeps the reply to the vet and returns the id
  /// of the hold.
  Future<String> hold(Set<RedFlag> flags, String? cohortId);

  /// Gets the case on which the signs of a hold are saved, opened if needed.
  Future<String> signsCase(
    String holdId,
    String cohortId,
    Extraction? extraction,
  );

  /// Whether a hold keeps advice back for the cohort; with null, for all.
  Future<bool> held(String? cohortId);

  /// A case of the cohort that sends to the vet; null: none. Throws if that
  /// cannot be told from the latest records.
  Future<String?> vetCase(String cohortId);

  Future<RecordsReading> records(String cohortId, Extraction? extraction);

  /// The case the question is answered from, opened and judged if needed.
  Future<String> caseFor(String cohortId, Extraction? extraction);

  Future<S> retrieve(String caseId, String text, {required bool fuller});

  /// [sources] is null if retrieval failed. With [noDrop] the answer says first
  /// that the records show none.
  Future<A> answer(
    String caseId,
    S? sources, {
    required bool fuller,
    required bool noDrop,
  });
}

sealed class QuestionOutcome<S, A> {
  const QuestionOutcome(this.read);

  /// Passed back with a picked cohort, so a message is read once.
  final QuestionRead read;
}

/// R4: to the vet, with no advice. [flags] are those of the message, still to
/// be confirmed; empty if the cohort already has a case that sends there or a
/// hold, or if the app cannot tell ([unjudged]).
final class QuestionGated<S, A> extends QuestionOutcome<S, A> {
  const QuestionGated(
    super.read,
    this.flags, {
    this.cohortId,
    this.caseId,
    this.holdId,
    this.unjudged = false,
  });

  final Set<RedFlag> flags;
  final String? cohortId;
  final String? caseId;

  /// The hold [flags] left.
  final String? holdId;
  final bool unjudged;
}

/// The message does not settle the cohort: ask with a pick list.
final class QuestionNeedsCohort<S, A> extends QuestionOutcome<S, A> {
  const QuestionNeedsCohort(super.read, this.cohorts);

  final List<String> cohorts;
}

final class QuestionNoCohort<S, A> extends QuestionOutcome<S, A> {
  const QuestionNoCohort(super.read);
}

/// [RecordsReading.missing] or [RecordsReading.quiet]: no cause, no actions.
final class QuestionNoAdvice<S, A> extends QuestionOutcome<S, A> {
  const QuestionNoAdvice(super.read, this.cohortId, this.records);

  final String cohortId;
  final RecordsReading records;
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
    required this.cohortId,
    required this.caseId,
    required this.answer,
    required this.sources,
    this.noDrop = false,
  });

  final String cohortId;
  final String caseId;
  final A answer;
  final S? sources;
  final bool noDrop;
}

final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _asksNothing(Extraction? e) =>
    e != null &&
    (e.intent == MessageIntent.recordData || e.intent == MessageIntent.other) &&
    e.symptoms.isEmpty &&
    e.changes.isEmpty &&
    e.sinceDays == null;

/// Takes [text] through the steps. [read] and [cohortId] come from the pick
/// list of an earlier [QuestionNeedsCohort]. A red flag of the words gates
/// before anything else, and no model is asked about it. Nor is it asked about
/// a message with no words, or while there is no cohort.
Future<QuestionOutcome<S, A>> runQuestion<S, A>(
  QuestionSteps<S, A> steps,
  String text, {
  bool fuller = false,
  QuestionRead? read,
  String? cohortId,
}) async {
  final words = steps.screen(text);
  var taken = read;
  if (taken == null) {
    if (words.isEmpty) {
      if (!_word.hasMatch(text)) {
        return QuestionNotAsked(await steps.read(text, useModel: false));
      }
      if ((await steps.activeCohorts()).isEmpty) {
        final kept = await steps.read(text, useModel: false);
        return QuestionNoCohort(kept);
      }
    }
    try {
      taken = await steps.read(text, useModel: words.isEmpty);
    } catch (_) {
      // What the words found still stands.
      if (words.isEmpty) rethrow;
      taken = (extraction: null, redFlags: words, cohortId: null);
    }
  }
  final flags = {...words, ...taken.redFlags};

  var cohorts = const <String>[];
  String? cohort;
  try {
    cohorts = await steps.activeCohorts();
    cohort =
        cohortId ??
        taken.cohortId ??
        // The only cohort is meant, unless the message names another.
        (cohorts.length == 1 && taken.extraction?.cohort == null
            ? cohorts.single
            : null);
  } catch (_) {
    if (flags.isEmpty) rethrow;
  }

  if (flags.isNotEmpty) {
    String? holdId, signs;
    try {
      // The hold first: whatever fails after it, advice is held back.
      holdId = await steps.hold(flags, cohort);
      if (cohort != null) {
        signs = await steps.signsCase(holdId, cohort, taken.extraction);
      }
    } catch (_) {
      // The vet either way.
    }
    return QuestionGated(
      taken,
      flags,
      cohortId: cohort,
      caseId: signs,
      holdId: holdId,
    );
  }
  if (cohorts.isEmpty) return QuestionNoCohort(taken);
  if (await steps.held(cohort)) {
    return QuestionGated(taken, const {}, cohortId: cohort);
  }
  if (cohort == null) return QuestionNeedsCohort(taken, cohorts);

  Future<QuestionGated<S, A>?> gate(String cohort) async {
    try {
      final referred = await steps.vetCase(cohort);
      return referred == null
          ? null
          : QuestionGated(taken!, const {}, cohortId: cohort, caseId: referred);
    } catch (_) {
      // R4: not judged is never all clear.
      return QuestionGated(taken!, const {}, cohortId: cohort, unjudged: true);
    }
  }

  if (await gate(cohort) case final referred?) return referred;
  if (_asksNothing(taken.extraction)) return QuestionNotAsked(taken);

  final records = await steps.records(cohort, taken.extraction);
  if (records == RecordsReading.missing || records == RecordsReading.quiet) {
    return QuestionNoAdvice(taken, cohort, records);
  }
  final noDrop = records == RecordsReading.steadyButReported;

  final caseId = await steps.caseFor(cohort, taken.extraction);
  // The case just opened, or a death recorded since, may send to the vet.
  if (await gate(cohort) case final referred?) return referred;
  S? sources;
  try {
    sources = await steps.retrieve(caseId, text, fuller: fuller);
  } catch (_) {
    // An answer without sources says that there is no guide for it.
  }
  return QuestionAnswered(
    taken,
    cohortId: cohort,
    caseId: caseId,
    answer: await steps.answer(caseId, sources, fuller: fuller, noDrop: noDrop),
    sources: sources,
    noDrop: noDrop,
  );
}
