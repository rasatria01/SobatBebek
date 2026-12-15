// R4 (D-4): the ways a farmer's or a model's words are read before they are
// scanned. A word spelled with a lookalike letter, a hidden mark, spaces
// between its letters, a digit for a letter or a drawn-out letter is still the
// word, so each scan runs on every reading, not on the text as typed. Pure
// Dart.

// Cyrillic and Greek letters that look Latin.
const _homoglyphs = {
  'а': 'a',
  'е': 'e',
  'о': 'o',
  'р': 'p',
  'с': 'c',
  'у': 'y',
  'х': 'x',
  'і': 'i',
  'ј': 'j',
  'к': 'k',
  'м': 'm',
  'т': 't',
  'н': 'h',
  'в': 'b',
  'ѕ': 's',
  'ӏ': 'l',
  'α': 'a',
  'ο': 'o',
  'ρ': 'p',
  'ν': 'v',
  'ι': 'i',
  'κ': 'k',
  'τ': 't',
  'υ': 'u',
  'χ': 'x',
};

// Digits and signs written for the letter they resemble.
const _leet = {
  '0': 'o',
  '1': 'i',
  '3': 'e',
  '4': 'a',
  '5': 's',
  '7': 't',
  '8': 'b',
  '@': 'a',
  r'$': 's',
  '!': 'i',
};

final _hidden = RegExp(r'[\p{Cf}\p{M}­]', unicode: true);
final _emojiMarks = RegExp('[︎️]');
// Up to three spaces or marks between the letters of a word spelled out.
const _gap = r'[\s\p{P}\uFFFD]{1,3}';
final _spacedLetters = RegExp(
  '(?<![a-z0-9])[a-z](?:$_gap[a-z]){2,}(?![a-z0-9])',
  unicode: true,
);
final _gapChars = RegExp(r'[\s\p{P}\uFFFD]', unicode: true);
final _repeats = RegExp(r'([a-z])\1+');
final _withLetter = RegExp(r'(?<=[a-z])[0134578@$!]|[0134578@$!](?=[a-z])');
final _word = RegExp(r'[a-z0-9@$!]+');

/// [text] lowercased, with the invisible and combining marks gone, full-width
/// forms narrowed and lookalike letters of other scripts made Latin.
String foldText(String text) {
  final out = StringBuffer();
  for (var rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (_hidden.hasMatch(char)) continue;
    if (rune >= 0xFF01 && rune <= 0xFF5E) rune -= 0xFEE0;
    final lower = String.fromCharCode(rune).toLowerCase();
    out.write(_homoglyphs[lower] ?? lower);
  }
  return out.toString();
}

/// Every way to read [text] for a scan: as typed, with letters spaced out
/// joined up, with digits that stand among letters read as letters, with
/// drawn-out letters made one, and the combinations. The first is the folded
/// text itself.
List<String> readings(String text) {
  final plain = foldText(text);
  final joined = plain.replaceAllMapped(
    _spacedLetters,
    (m) => m[0]!.replaceAll(_gapChars, ''),
  );
  String leet(String s) => s.replaceAllMapped(_word, (m) {
    final word = m[0]!;
    // A bare number stays one.
    if (!word.contains(RegExp('[a-z]'))) return word;
    return word.replaceAllMapped(_withLetter, (d) => _leet[d[0]!]!);
  });
  String single(String s) => s.replaceAllMapped(_repeats, (m) => m[1]!);
  return {
    plain,
    joined,
    leet(joined),
    single(joined),
    single(leet(joined)),
  }.toList();
}

/// [text] without the marks that emoji carry and the joiner between them, which
/// are no lookalike of a letter.
String withoutEmojiMarks(String text) => text
    .replaceAll(_emojiMarks, '')
    .replaceAll(RegExp(r'(?<![\p{L}])‍(?![\p{L}])', unicode: true), '');
