// R4 safety: blocklist matcher for hard rule 3. Shared by the CI scan, the
// catalog loader, the answer safety filter and the KB import scan. The words
// live only in the JSON list, so this file passes its own scan.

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
  Blocklist._(this._rules);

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
    // One expression per category. Later entries go first, so the longer
    // quantity forms win over a bare term starting at the same place.
    return Blocklist._([
      for (final e in bodies.entries)
        (
          RegExp(
            '$_notAfterWord(?:${e.value.reversed.join('|')})'
            '$_suffix$_notBeforeWord',
            unicode: true,
          ),
          e.key,
        ),
    ]);
  }

  final List<(RegExp, String)> _rules;

  static const _notAfterWord = r'(?<![\p{L}\p{N}])';
  static const _notBeforeWord = r'(?![\p{L}\p{N}])';
  // Doubled-word shorthand ("word2", "word2an"), then Indonesian and Javanese
  // enclitics.
  static const _suffix = '(?:2(?:an)?)?(?:nya|lah|kah|ne|e)?';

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
    final spaced = term.split('').map(RegExp.escape).join(r'[ .\-_*]');
    return '$plain|$spaced';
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
