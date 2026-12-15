// O-02 (T3-04, D-4) facts packet: what the built-in answer about a case is made
// of, and the passages an answer may use. Pure Dart.
import '../reasoning/bn.dart';
import 'case_pipeline.dart';

/// A passage an answer may cite (T3-05, T3-06). Its text goes to the model.
typedef AnswerSource = ({int id, String title, String section, String text});

/// [meaning] is sent to the model; [text] never is.
typedef Slot = ({String meaning, String text});

const cohortKey = 'cohort';
const numberPrefix = 'n:';

class FactsPacket {
  const FactsPacket({
    required this.slots,
    required this.cause,
    required this.signs,
    required this.confidence,
    this.facts = const [],
    this.sources = const [],
  });

  /// What the model may use, by placeholder name: [cohortKey], the numbers
  /// ("n:…"), the cause and its signs.
  final Map<String, Slot> slots;

  /// The name of the likely cause.
  final String cause;

  /// The signs that raised it, strongest first.
  final List<String> signs;

  /// How sure the app is of the cause, in words; null if it does not say.
  final String? confidence;

  /// The numbers in the app's own lines. Never sent.
  final List<String> facts;

  final List<AnswerSource> sources;

  Iterable<String> get numbers =>
      slots.keys.where((k) => k.startsWith(numberPrefix));
}

/// The most probable cause of a result.
Cause leadingCause(CaseAssessment a) =>
    a.causes.entries.reduce((x, y) => y.value > x.value ? y : x).key;

/// The observed signs that raised [cause], strongest first, at most [limit].
List<EvidenceId> raisingSigns(CaseAssessment a, Cause cause, {int limit = 3}) {
  double added(EvidenceId e) => a.contributions[e]?[cause] ?? 0;
  final signs = [
    for (final e in a.observed.keys)
      if (added(e) > 0) e,
  ]..sort((x, y) => added(y).compareTo(added(x)));
  return signs.take(limit).toList();
}
