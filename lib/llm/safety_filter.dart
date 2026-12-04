// O-02 R4 (T3-04): what the model's own prose may hold. Outside placeholders
// only the words of a short allowed list pass, so the model cannot name a cause,
// sign or action, negate, advise, count or give a direction in words of its own.
// Anything else is refused, and the template answer is shown instead.
//
// The list cannot judge sense: allowed words around a placeholder in an odd
// order still pass. The app therefore shows the cause, the numbers, the
// confidence and the plans in its own words beside every wording of the model.
import '../domain/orchestrator/facts_packet.dart';
import '../domain/safety/blocklist.dart';

// Plain letters, a space and four marks; the hyphen is for the number labels. A
// line break, a lookalike from another script, an invisible character, a symbol
// or markup is outside.
final _plain = RegExp(r'^[A-Za-z .,;:-]*$');

bool holdsOtherCharacter(String prose) => !_plain.hasMatch(prose);

final _looseMark = RegExp(r' +(?=[.,;:])');
final _endMark = RegExp(r'[.,;:]$');
final _wholePlaceholder = RegExp('^${placeholderPattern.pattern}\$');

/// Whether every token of [text] is a placeholder or one of the [allowed] words,
/// each with at most one mark after it.
bool onlyAllowedWords(String text, Set<String> allowed) => text
    .replaceAll(_looseMark, '')
    .split(' ')
    .where((token) => token.isNotEmpty)
    .every((token) {
      final word = token.replaceFirst(_endMark, '');
      return _wholePlaceholder.hasMatch(word) ||
          allowed.contains(word.toLowerCase());
    });

/// Whether [text], as the model wrote it, matches the R4 blocklist, the words
/// refused only in action plans included (hard rule 3).
bool holdsBlockedWording(String text, Blocklist blocklist) =>
    blocklist.findInTemplate(text).isNotEmpty;
