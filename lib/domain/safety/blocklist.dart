// R4 safety: blocklist matcher for hard rule 3. Shared by the CI scan, the
// catalog loader, the answer safety filter and the KB import scan. The words
// live only in the JSON list, so this file passes its own scan.
import 'text_fold.dart';

/// A blocked span; [start] and [end] are offsets into the scanned text.
class BlockMatch {
  const BlockMatch(this.start, this.end, this.text, this.category);

  final int start;
  final int end;
  final String text;
  final String category;

  @override
  String toString() => '$category "$text" at $start';
}

class Blocklist {
  Blocklist._(this._rules, this._templateOnly, this._fuzzy);

  /// Builds the matcher from a decoded blocklist_v*.json. Throws on a
  /// malformed or empty list, so a broken file never means "nothing blocked".
  factory Blocklist.fromJson(Map<String, dynamic> json) {
    final bodies = <String, List<String>>{};
    void add(String body, String category) =>
        (bodies[category] ??= []).add(body);

    (json['terms'] as Map<String, dynamic>).forEach((category, terms) {
      for (final term in (terms as List).cast<String>()) {
        add(_termRegex(term), category);
      }
    });
    for (final p in (json['patterns'] as List? ?? const [])) {
      final pattern = p as Map<String, dynamic>;
      add(pattern['regex'] as String, pattern['category'] as String);
    }
    final units = json['quantities'] as Map<String, dynamic>?;
    if (units != null) {
      String any(String key) =>
          '(?:${(units[key] as List).cast<String>().map(_phrase).join('|')})';
      final category = units['category'] as String;
      const number = r'\p{N}+(?:[.,]\p{N}+)?';
      // "10xx", "2,5 xx"
      add('$number\\s*${any('after_number')}', category);
      // "xx per liter", "5 xx / 2 liter", "5 xx <word> <word> liter"
      add(
        '(?:$number\\s*)?${any('per_volume')}\\s*(?:${any('per')}\\s*)+'
        '(?:$number\\s*)?${any('volume')}',
        category,
      );
      // "xx per animal", "5 xx / kg body weight"
      add(
        '(?:$number\\s*)?${any('per_animal')}\\s*${any('each')}\\s*'
        '(?:$number\\s*)?${any('animal')}',
        category,
      );
    }
    if (bodies.isEmpty) throw const FormatException('empty blocklist');
    final fuzzy = [
      for (final terms in (json['terms'] as Map<String, dynamic>).values)
        for (final term in (terms as List).cast<String>())
          if (!term.contains(' ') && term.length >= 6) _fuzzyBody(term),
    ];
    final templateTerms = json['template_terms'] as Map<String, dynamic>?;
    // One expression per category. Later entries go first, so the longer
    // quantity forms win over a bare term starting at the same place.
    final rules = [
      for (final e in bodies.entries)
        (
          RegExp(
            '$_notAfterWord(?:${e.value.reversed.join('|')})'
            '$_suffix$_notBeforeWord',
            unicode: true,
          ),
          e.key,
        ),
    ];
    return Blocklist._(
      rules,
      templateTerms == null
          ? null
          : Blocklist.fromJson({'terms': templateTerms}),
      fuzzy.isEmpty ? null : RegExp(fuzzy.join('|'), unicode: true),
    );
  }

  final List<(RegExp, String)> _rules;

  /// The longer single-word terms, matched loosely (see [_fuzzyBody]); null if
  /// the list has none.
  final RegExp? _fuzzy;

  /// The "template_terms" of the list, refused only in action templates.
  final Blocklist? _templateOnly;

  static final _numberSlot = RegExp(r'\{\{\s*n:[^{}]*\}\}');
  static final _slot = RegExp(r'\{\{[^{}]*\}\}');

  /// [template] with a digit for every number placeholder and a letter for any
  /// other, so that a unit written next to one is seen as it will be shown.
  static String fillPlaceholders(String template) =>
      template.replaceAll(_numberSlot, '1').replaceAll(_slot, 'x');

  /// [find] on an action template, as written and filled in, plus the words
  /// only templates may not use. Throws FormatException if the list has none,
  /// so a broken file never means they are allowed.
  List<BlockMatch> findInTemplate(String template) {
    final extra =
        _templateOnly ??
        (throw const FormatException('blocklist: no template_terms'));
    final filled = fillPlaceholders(template);
    return [...find(template), ...find(filled), ...extra.find(filled)];
  }

  /// Whether [text] has a letter that is neither basic Latin nor an accented one
  /// that [find] folds, such as a lookalike from another script, a Roman numeral
  /// or enclosed letter, or a combining or invisible mark. Meant for shipped
  /// templates, which need none.
  static bool hasForeignCharacter(String text) =>
      _letterOrHidden.allMatches(text).any((m) {
        final char = m[0]!;
        return !_basicLatin.hasMatch(char) &&
            !_base.containsKey(char.toLowerCase().runes.first);
      });

  // Besides letters and marks: Roman numerals and enclosed letters and digits,
  // which read as letters but are not.
  static final _letterOrHidden = RegExp(
    r'[\p{L}\p{M}\p{Cf}Ⅰ-ↈ①-⓿\u{1F100}-\u{1F1FF}]',
    unicode: true,
  );
  static final _basicLatin = RegExp(r'^[A-Za-z]$');

  /// Whether imported [text], which may be ordinary prose with any typography,
  /// holds what [find] cannot see through: an invisible character, a combining
  /// mark, a private or unassigned one, or a letter from outside the Latin ones
  /// it folds. A Greek symbol or a Roman numeral standing alone passes, as do the
  /// ordinal signs of "25\u00BAC". Narrower than [hasForeignCharacter].
  static bool hasLookalike(String text) {
    if (_unseen.hasMatch(text)) return true;
    final chars = [for (final r in text.runes) String.fromCharCode(r)];
    bool letter(int i) =>
        i >= 0 && i < chars.length && _letterLike.hasMatch(chars[i]);
    for (final (i, char) in chars.indexed) {
      if (!letter(i) || _basicLatin.hasMatch(char)) continue;
      final rune = char.runes.first;
      final plain =
          _base.containsKey(char.toLowerCase().runes.first) ||
          _otherLatin.contains(char) ||
          rune >= 0xFB00 && rune <= 0xFB06 ||
          rune >= 0xFF21 && rune <= 0xFF3A ||
          rune >= 0xFF41 && rune <= 0xFF5A;
      if (plain) continue;
      if (char == '\u00AA' || char == '\u00BA') {
        if (!letter(i + 1) || i > 0 && _digit.hasMatch(chars[i - 1])) continue;
      } else if (_greekSymbols.contains(char) ||
          rune >= 0x2160 && rune <= 0x2188) {
        if (!letter(i - 1) && !letter(i + 1)) continue;
      }
      return true;
    }
    return false;
  }

  static final _unseen = RegExp(
    r'[\p{Cf}\p{M}\p{Co}\p{Cn}\u2800]',
    unicode: true,
  );
  // Letters, Roman numerals and enclosed letters.
  static final _letterLike = RegExp(
    r'[\p{L}\u2160-\u2188\u249C-\u24E9\u{1F110}-\u{1F1FF}]',
    unicode: true,
  );
  static final _digit = RegExp(r'\p{N}', unicode: true);
  static const _otherLatin = '\u00C6\u00E6\u0152\u0153\u00DF\u02BC';
  // Without those that look like a Latin letter.
  static const _greekSymbols =
      '\u03B1\u03B2\u03B3\u03B4\u03B5\u03B6\u03B7\u03B8\u03BA\u03BB\u03BC\u03C0\u03C1\u03C2'
      '\u03C3\u03C4\u03C6\u03C7\u03C8\u03C9\u0393\u0394\u0398\u039B\u039E\u03A0\u03A3\u03A6'
      '\u03A8\u03A9';

  /// The scan of a document the farmer adds, and of what is shown of it.
  ///
  /// A term may be broken by anything between its letters (spaces, a hyphen and
  /// a space, a dot, a slash, an apostrophe, a replacement character), drawn
  /// out, or written with a digit or a capital I for a letter, so each reading
  /// of the text is scanned, and the longer terms are matched loosely. A false
  /// alarm only holds a part back.
  bool refusesImported(String text) =>
      hasLookalike(text) ||
      isBlocked(text) ||
      readings(text).any(isBlocked) ||
      (_fuzzy?.hasMatch(_fold(text).$1) ?? false);

  static const _notAfterWord = r'(?<![\p{L}\p{N}])';
  static const _notBeforeWord = r'(?![\p{L}\p{N}])';
  // Doubled-word shorthand ("word2", "word2an"), then Indonesian and Javanese
  // enclitics.
  static const _suffix = '(?:2(?:an)?)?(?:nya|lah|kah|ne|e)?';

  // What may stand between the letters of a spelled-out or broken word.
  static const _gap = r'[\s\p{P}\uFFFD]{1,3}';
  static final _spelled = RegExp(
    '(?<![a-z0-9])[a-z](?:$_gap[a-z]){2,}(?![a-z0-9])',
    unicode: true,
  );
  static final _letter = RegExp('[a-z]');

  static final _lineHyphen = RegExp(
    r'(?<=\p{L})[-\u2010][ \t]*\r?\n[ \t]*(?=\p{L})',
    unicode: true,
  );

  static String _phrase(String term) =>
      term.split(' ').map(RegExp.escape).join(r'[\s\-_]*');

  static String _termRegex(String term) {
    final plain = _phrase(term);
    if (term.length < 4 || term.contains(' ')) return plain;
    // Also the letter-by-letter spelling ("a b c d", "a.b.c.d").
    final spaced = term.split('').map(RegExp.escape).join(_gap);
    return '$plain|$spaced';
  }

  // Digits and signs written for a letter, by the letter they stand for; i and
  // l are one, as a capital I is read for an l.
  static const _alike = {
    'i': 'il1|',
    'l': 'il1|',
    'o': 'o0',
    'e': 'e3',
    'a': 'a4@',
    's': 's5\$',
    't': 't7',
    'b': 'b8',
  };

  /// [term] as a loose expression: every letter may be drawn out or written as
  /// its lookalike, and up to three spaces or marks may lie between letters.
  /// Neighbouring letters of one class are one, so matching cannot backtrack
  /// over a long run.
  static String _fuzzyBody(String term) {
    final classes = <String>[];
    for (final letter in term.split('')) {
      final set = _alike[letter] ?? letter;
      if (classes.isEmpty || classes.last != set) classes.add(set);
    }
    String set(String c) => '[${RegExp.escape(c).replaceAll('-', r'\-')}]';
    // Not from the middle of a run of its first class, or each place in a long
    // run would be tried in turn.
    return '(?<!${set(classes.first)})'
        '${classes.map((c) => '${set(c)}+').join('[\\s\\p{P}\\uFFFD]{0,3}')}';
  }

  /// All blocked spans in [text], in order; spans inside another are dropped.
  List<BlockMatch> find(String text) {
    final (folded, offsets) = _fold(text);
    final found = <BlockMatch>[];
    void scan(String input, int Function(int) source) {
      for (final (regex, category) in _rules) {
        for (final m in regex.allMatches(input)) {
          final start = offsets[source(m.start)];
          final end = offsets[source(m.end - 1)] + 1;
          found.add(
            BlockMatch(start, end, text.substring(start, end), category),
          );
        }
      }
    }

    scan(folded, (i) => i);
    // Also with words split over a line break joined up. Both readings are
    // scanned, because the hyphen may be a real one.
    if (_lineHyphen.hasMatch(folded)) {
      final kept = <int>[];
      var from = 0;
      for (final cut in _lineHyphen.allMatches(folded)) {
        kept.addAll([for (var i = from; i < cut.start; i++) i]);
        from = cut.end;
      }
      kept.addAll([for (var i = from; i < folded.length; i++) i]);
      scan(kept.map((i) => folded[i]).join(), (i) => kept[i]);
    }
    // And with the gaps of letters spelled one by one ("f n o r d") closed, so
    // that the words of the patterns are seen as the terms are.
    final gaps = <int>{
      for (final run in _spelled.allMatches(folded))
        for (var i = run.start; i < run.end; i++)
          if (!_letter.hasMatch(folded[i])) i,
    };
    if (gaps.isNotEmpty) {
      final kept = [
        for (var i = 0; i < folded.length; i++)
          if (!gaps.contains(i)) i,
      ];
      scan(kept.map((i) => folded[i]).join(), (i) => kept[i]);
    }
    found.sort(
      (a, b) => a.start != b.start ? a.start - b.start : b.end - a.end,
    );
    final kept = <BlockMatch>[];
    for (final m in found) {
      if (kept.isEmpty || m.end > kept.last.end) kept.add(m);
    }
    return kept;
  }

  bool isBlocked(String text) => find(text).isNotEmpty;

  static const _accents = {
    'a': 'àáâãäåāăą',
    'c': 'çćĉċč',
    'd': 'ďđ',
    'e': 'èéêëēĕėęě',
    'g': 'ĝğġģ',
    'i': 'ìíîïĩīĭįı',
    'l': 'ĺļľŀł',
    'n': 'ñńņň',
    'o': 'òóôõöøōŏő',
    'r': 'ŕŗř',
    's': 'śŝşš',
    't': 'ţťŧ',
    'u': 'ùúûüũūŭůűųµμ',
    'y': 'ýÿŷ',
    'z': 'źżž',
  };

  // U+FB00 to U+FB06.
  static const _ligatures = ['ff', 'fi', 'fl', 'ffi', 'ffl', 'st', 'st'];

  static final Map<int, int> _base = {
    for (final e in _accents.entries)
      for (final r in e.value.runes) r: e.key.codeUnitAt(0),
  };

  /// Lowercases, strips diacritics and invisible characters, expands ligatures
  /// and narrows full-width forms. The list maps each folded code unit to its source.
  static (String, List<int>) _fold(String text) {
    final out = StringBuffer();
    final offsets = <int>[];
    var at = 0;
    for (var rune in text.runes) {
      final width = rune > 0xFFFF ? 2 : 1;
      final invisible =
          (rune >= 0x0300 && rune <= 0x036F) || // combining marks
          (rune >= 0x200B && rune <= 0x200F) || // zero width
          rune == 0x00AD || // soft hyphen
          rune == 0x2060 ||
          rune == 0xFEFF;
      if (!invisible) {
        if (rune >= 0xFF01 && rune <= 0xFF5E) rune -= 0xFEE0;
        var char = rune >= 0xFB00 && rune <= 0xFB06
            ? _ligatures[rune - 0xFB00]
            : String.fromCharCode(rune).toLowerCase();
        final base = _base[char.runes.first];
        if (base != null) char = String.fromCharCode(base);
        out.write(char);
        for (var i = 0; i < char.length; i++) {
          offsets.add(at + (i < width ? i : width - 1));
        }
      }
      at += width;
    }
    return (out.toString(), offsets);
  }
}

/// The longest wording of the farmer's own that is kept, in runes.
const maxReasonLength = 300;

// Printable ASCII, a line break and the punctuation phone keyboards put in.
final _plainText = RegExp(r'^[\n\x20-\x7E–—‘’“”…]*$');

/// Whether wording the farmer typed (O-05) may be stored and shown: plain
/// characters only, short enough and nothing [blocklist] refuses.
bool reasonFits(String text, Blocklist blocklist) =>
    text.runes.length <= maxReasonLength &&
    _plainText.hasMatch(text) &&
    !blocklist.isBlocked(text);
