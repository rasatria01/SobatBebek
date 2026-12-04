// O-02 (T3-04): the checks of an answer before it is shown: shape, length,
// placeholders, no number outside them, characters, safety and blocklist, the
// allowed words, the hedge and the cited sources. The first that fails names the
// reason.
import '../domain/orchestrator/facts_packet.dart';
import '../domain/safety/blocklist.dart';
import 'number_validator.dart';
import 'safety_filter.dart';
import 'schemas/answer_v1.dart';

/// Why wording was refused; the name goes to the audit log.
enum AnswerFault {
  /// Not the asked shape.
  schema,

  /// A text over its limit.
  length,

  /// A placeholder that is unknown, repeated or out of place, or the cause or
  /// its signs left out.
  placeholder,

  /// A number character outside a placeholder.
  number,

  /// A character outside plain text, a line break included.
  character,

  /// Refused by the R4 blocklist (hard rule 3).
  unsafe,

  /// A word that is not on the allowed list.
  wording,

  /// A summary that does not call the cause a guess.
  hedge,

  /// A cited source the packet does not hold.
  citation,
}

final _word = RegExp(r'^[a-z]+$');

/// The contents of answer_v*.json.
class AnswerRules {
  const AnswerRules._(
    this.version,
    this.maxSummary,
    this.maxExplanation,
    this.allowedWords,
    this.hedgeWords,
    this.numberLabels,
  );

  /// Throws FormatException on a missing, empty or mistyped part.
  factory AnswerRules.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'version': final int version,
          'max_chars': {
            'ringkasan': final int summary,
            'penjelasan': final int explanation,
          },
          'allowed_words': final List<dynamic> allowed,
          'hedge_words': final List<dynamic> hedges,
          'number_labels': final Map<String, dynamic> labels,
        }
        when [summary, explanation].every((n) => n > 0 && n <= 1000) &&
            allowed.isNotEmpty &&
            allowed.every((w) => w is String && _word.hasMatch(w)) &&
            hedges.isNotEmpty &&
            hedges.every(allowed.contains) &&
            labels.isNotEmpty &&
            labels.entries.every(
              (e) =>
                  e.key.startsWith(numberPrefix) &&
                  e.value is String &&
                  (e.value as String).endsWith(':'),
            )) {
      return AnswerRules._(
        version,
        summary,
        explanation,
        allowed.cast<String>().toSet(),
        hedges.cast<String>().toSet(),
        labels.cast<String, String>(),
      );
    }
    throw const FormatException('answer: missing or mistyped section');
  }

  final int version;
  final int maxSummary;
  final int maxExplanation;

  /// The only words the model may write outside placeholders and labels.
  final Set<String> allowedWords;

  /// One of these must be in the summary.
  final Set<String> hedgeWords;

  /// By number placeholder: the fixed words it must follow.
  final Map<String, String> numberLabels;
}

final _letters = RegExp('[a-z]+');

/// Null if [draft] may be shown for [packet].
AnswerFault? checkAnswer(
  AnswerDraft draft,
  FactsPacket packet, {
  required AnswerRules rules,
  required Blocklist blocklist,
}) {
  final texts = [draft.summary, draft.explanation];
  if (draft.summary.runes.length > rules.maxSummary ||
      draft.explanation.runes.length > rules.maxExplanation) {
    return AnswerFault.length;
  }

  // The summary names the cohort and the cause; the explanation the signs, and
  // each number as a sentence of its own after its label.
  var explanation = draft.explanation;
  for (final (i, text) in texts.indexed) {
    final seen = <String>{};
    for (final m in placeholderPattern.allMatches(text)) {
      final name = m[1]!;
      if (!seen.add(name)) return AnswerFault.placeholder;
      if (i == 0
          ? name == cohortKey || name == packet.cause
          : packet.signs.contains(name)) {
        continue;
      }
      final label = rules.numberLabels[name];
      if (i == 0 || label == null || !packet.slots.containsKey(name)) {
        return AnswerFault.placeholder;
      }
      final sentence = RegExp(
        '(?<=^|\\. )${RegExp.escape('$label {{$name}}')}(?=\\.|\$)',
      );
      if (!sentence.hasMatch(text)) return AnswerFault.placeholder;
      // The label is not the model's wording: the placeholder stands alone.
      explanation = explanation.replaceFirst(sentence, '{{$name}}');
    }
  }
  // Neither the cause nor, where signs raised it, every one of them left out.
  if (!draft.summary.contains('{{${packet.cause}}}') ||
      packet.signs.isNotEmpty &&
          !packet.signs.any((s) => draft.explanation.contains('{{$s}}'))) {
    return AnswerFault.placeholder;
  }

  String prose(String text) => text.replaceAll(placeholderPattern, ' ');
  if (texts.any((t) => holdsNumber(prose(t)))) return AnswerFault.number;
  if (texts.any((t) => holdsOtherCharacter(prose(t)))) {
    return AnswerFault.character;
  }
  // As written, and as shown with the farm's values filled in.
  if (texts.any(
    (t) =>
        holdsBlockedWording(t, blocklist) ||
        blocklist.isBlocked(packet.fill(t)),
  )) {
    return AnswerFault.unsafe;
  }
  if (![
    draft.summary,
    explanation,
  ].every((t) => onlyAllowedWords(t, rules.allowedWords))) {
    return AnswerFault.wording;
  }
  if (!_letters
      .allMatches(prose(draft.summary).toLowerCase())
      .any((m) => rules.hedgeWords.contains(m[0]))) {
    return AnswerFault.hedge;
  }

  final known = {for (final s in packet.sources) s.id};
  if (!known.containsAll(draft.cited) ||
      draft.cited.toSet().length != draft.cited.length ||
      draft.notInDocuments && draft.cited.isNotEmpty) {
    return AnswerFault.citation;
  }
  return null;
}
