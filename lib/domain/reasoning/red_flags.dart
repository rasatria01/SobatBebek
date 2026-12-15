// R4 (T3-03): red-flag signs and requests for treatment found in the farmer's own
// words without the model, so that the referral gate does not depend on it. The
// words are data (assets/params/redflags_v*.json); anything the blocklist refuses
// also counts as asking for treatment. It prefers a false alarm to a miss: only a
// negation right before a sign cancels it, never a death with a count, and the
// farmer confirms what was found. Pure Dart.
import '../record_types.dart';
import '../safety/blocklist.dart';

enum RedFlag implements Coded {
  nerve('nerve'),
  bleeding('bleeding'),
  breathing('breathing'),
  suddenDeath('sudden_death'),
  asksForTreatment('asks_for_treatment');

  const RedFlag(this.code);

  @override
  final String code;
}

class RedFlagWords {
  RedFlagWords._(
    this.version,
    this._signs,
    this._deathCount,
    this._questions,
    this._sickness,
    this._negators,
    this._fillers,
    this._verbFillers,
    this._orWords,
    this._breaks,
  );

  /// Throws FormatException unless every flag has its words, so a broken file
  /// never means "no red flag".
  factory RedFlagWords.fromJson(Map<String, dynamic> json) {
    Never bad() => throw const FormatException('redflags: bad file');
    List<String> words(Object? list) {
      if (list is List &&
          list.isNotEmpty &&
          list.every((w) => w is String && w.trim().isNotEmpty)) {
        return list.cast<String>();
      }
      bad();
    }

    if (json case {
      'version': final int version,
      'parts': final Map<String, dynamic> parts,
      'signs': final Map<String, dynamic> signs,
      'death_count': final List<Object?> deathCount,
      'treatment_questions': final List<Object?> questions,
      'sickness': final List<Object?> sickness,
      'negators': final List<Object?> negators,
      'negation_fillers': final List<Object?> fillers,
      'verb_fillers': final List<Object?> verbFillers,
      'or_words': final List<Object?> orWords,
      'clause_words': final List<Object?> breaks,
    }) {
      // {NAME} is the part of that name, which may name others.
      String expand(String entry, [int depth = 0]) =>
          entry.replaceAllMapped(_part, (m) {
            final part = parts[m[1]];
            if (part is! String || depth > 3) bad();
            return '(?:${expand(part, depth + 1)})';
          });
      RegExp any(Object? list) => RegExp(
        '(?<![a-z])(?:${words(list).map(expand).join('|')})'
        '(?:nya|ne|e|an|en)?(?![a-z])',
      );
      return RedFlagWords._(
        version,
        {for (final flag in RedFlag.values) flag: any(signs[flag.code])},
        any(deathCount),
        any(questions),
        any(sickness),
        words(negators).toSet(),
        words(fillers).toSet(),
        words(verbFillers).toSet(),
        words(orWords).toSet(),
        RegExp(
          '[.,;:!?()\\n]+|(?<![a-z])(?:${words(breaks).join('|')})(?![a-z])',
        ),
      );
    }
    bad();
  }

  final int version;
  final Map<RedFlag, RegExp> _signs;
  final RegExp _deathCount;
  final RegExp _questions;
  final RegExp _sickness;
  final Set<String> _negators;
  final Set<String> _fillers;

  /// Fillers only as the word right before a sign: "none comes out bleeding",
  /// but not "does not come out, comes out bleeding".
  final Set<String> _verbFillers;
  final Set<String> _orWords;
  final RegExp _breaks;

  static final _part = RegExp(r'\{([A-Z]+)\}');
  static final _accented = RegExp('[éèêě]');
  static final _apostrophes = RegExp("['`‘’]");
  // "megap2", "ngos²an".
  static final _doubled = RegExp('([a-z]{2,})[2²]');
  static final _drawnOut = RegExp(r'([a-z])\1{2,}');
  static final _repeated = RegExp(r'([a-z])\1+');
  static final _word = RegExp('[a-z]+');
  static final _gaps = RegExp(r'[^a-z0-9.,;:!?()\n]+');

  /// [text] as clauses of plain words. With [single], every doubled letter of a
  /// word the lists do not name is made one, for "matii".
  List<String> _clauses(String text, {required bool single}) {
    var plain = text
        .toLowerCase()
        .replaceAll(_accented, 'e')
        .replaceAll(_apostrophes, '')
        .replaceAllMapped(_doubled, (m) => '${m[1]} ${m[1]}')
        .replaceAllMapped(_drawnOut, (m) => m[1]!)
        .replaceAll(_gaps, ' ');
    if (single) {
      plain = plain.replaceAllMapped(_word, (m) {
        final word = m[0]!;
        return _negators.contains(word) || _fillers.contains(word)
            ? word
            : word.replaceAllMapped(_repeated, (r) => r[1]!);
      });
    }
    return plain.split(_breaks);
  }

  /// Whether the words before [start] say the sign is not there: a "no" right
  /// before it, or before another sign that an "or" joins it to.
  bool _negated(String clause, int start) {
    var before = clause.substring(0, start).trimRight();
    var adjacent = true;
    while (before.isNotEmpty) {
      final cut = before.lastIndexOf(' ');
      final word = before.substring(cut + 1);
      before = before.substring(0, cut < 0 ? 0 : cut).trimRight();
      if (_negators.contains(word)) return true;
      if (_orWords.contains(word)) {
        final other = _signs.values
            .expand((pattern) => pattern.allMatches(before))
            .where((m) => m.end == before.length)
            .firstOrNull;
        return other != null && _negated(before, other.start);
      }
      if (!_fillers.contains(word) &&
          !(adjacent && _verbFillers.contains(word))) {
        return false;
      }
      adjacent = false;
    }
    return false;
  }

  /// Whether [clause] holds [pattern] without a "no" before it. Every word is
  /// tried as a start, so that a denied sign cannot swallow a real one that
  /// begins inside it. [flag] is null for the sickness words.
  bool _reports(String clause, RegExp pattern, [RedFlag? flag]) {
    var denied = 0;
    for (var at = 0; at < clause.length; at++) {
      if (at > 0 && clause[at - 1] != ' ') continue;
      final match = pattern.matchAsPrefix(clause, at);
      // Nothing, or only a piece of what was denied.
      if (match == null || match.end <= denied) continue;
      // A request is not cancelled by a "no": "is there nothing for it?" Nor
      // are deaths that are counted.
      if (flag == RedFlag.asksForTreatment ||
          !_negated(clause, at) ||
          flag == RedFlag.suddenDeath &&
              _deathCount.hasMatch(clause.substring(at))) {
        return true;
      }
      denied = match.end;
    }
    return false;
  }

  /// Whether [text] speaks of a sick or dead duck at all, whether or not a
  /// referral sign or a request goes with it. Denied ones do not count.
  bool mentionsIllness(String text) {
    // "No water", and a death rate asked about, are not a dead duck.
    final plain = text.toLowerCase().replaceAll(_notDeath, ' ');
    return [false, true].any(
      (single) =>
          _clauses(plain, single: single).any((c) => _reports(c, _sickness)),
    );
  }

  static final _notDeath = RegExp(
    r'(?<![a-z])(?:air|angka|tingkat|persentase|risiko) (?:ke)?mati(?:an)?(?![a-z])',
  );

  Set<RedFlag> find(String text, Blocklist blocklist) {
    final found = <RedFlag>{
      if (blocklist.isBlocked(text)) RedFlag.asksForTreatment,
    };
    for (final single in [false, true]) {
      final clauses = _clauses(text, single: single);
      final whole = clauses.join(' ');
      found.addAll([
        for (final MapEntry(key: flag, value: pattern) in _signs.entries)
          if (clauses.any((c) => _reports(c, pattern, flag))) flag,
        if (_questions.hasMatch(whole) && _sickness.hasMatch(whole))
          RedFlag.asksForTreatment,
      ]);
    }
    return found;
  }
}
