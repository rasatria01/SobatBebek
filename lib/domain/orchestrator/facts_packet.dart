// O-02 (T3-04) facts packet: everything an answer may use, as placeholders. Of a
// placeholder the model learns only its meaning; the text that replaces it is
// made by the app and filled in on the phone. Pure Dart.
import '../reasoning/bn.dart';
import 'case_pipeline.dart';

/// A passage an answer may cite (T3-05, T3-06). Its text goes to the model.
typedef AnswerSource = ({int id, String title, String section, String text});

/// [meaning] is sent to the model; [text] never is.
typedef Slot = ({String meaning, String text});

/// `{{name}}`.
final placeholderPattern = RegExp(r'\{\{([^{}]*)\}\}');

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

  /// [text] with each placeholder replaced, in one pass. A cause or sign
  /// loses its capital within a sentence; any text gains one at the start of a
  /// sentence. A space left before punctuation goes. Throws StateError on a
  /// placeholder the packet does not hold.
  String fill(String text) => text
      .replaceAll(_looseMark, '}}')
      .replaceAllMapped(placeholderPattern, (m) {
        final name = m[1]!;
        final value =
            slots[name]?.text ?? (throw StateError('no placeholder $name'));
        if (value.isEmpty) return value;
        final before = text.substring(0, m.start).trimRight();
        final starts = before.isEmpty || _sentenceEnd.hasMatch(before);
        final phrase = name == cause || signs.contains(name);
        final first = value.substring(0, 1);
        return starts
            ? first.toUpperCase() + value.substring(1)
            : phrase
            ? first.toLowerCase() + value.substring(1)
            : value;
      });
}

final _sentenceEnd = RegExp(r'[.!?]$');
final _looseMark = RegExp(r'\}\} +(?=[.,;:!?])');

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
