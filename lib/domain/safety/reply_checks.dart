// O-02 R4 (D-4): the checks of a free answer before it is shown: length, plain
// characters, the blocklist, and no number that is not in the records sent with
// the question. Guide passages and the question itself supply no number. Any
// failure shows the built-in answer instead. Pure Dart.
import '../orchestrator/records_packet.dart';
import 'blocklist.dart';
import 'text_fold.dart';

/// Why an answer was refused; the name goes to the audit log.
enum ReplyFault { empty, length, character, unsafe, number }

/// The contents of answer_v3.json.
class ReplyRules {
  const ReplyRules._(
    this.version,
    this.maxChars,
    this.numberWords,
    this.months,
    this.numberExact,
    this.numberNot,
    this.treatment,
    this.careContext,
  );

  /// Throws FormatException on a missing, empty or mistyped part.
  factory ReplyRules.fromJson(Map<String, dynamic> json) {
    bool words(List<dynamic> list) =>
        list.isNotEmpty && list.every((w) => w is String && _word.hasMatch(w));
    bool phrases(List<dynamic> list) =>
        list.isNotEmpty &&
        list.every((w) => w is String && RegExp(r'^[a-z ]+$').hasMatch(w));
    if (json
        case {
          'version': final int version,
          'max_chars': final int max,
          'number_words': final List<dynamic> numbers,
          'months': final List<dynamic> months,
          'number_exact': final List<dynamic> exact,
          'number_not': final List<dynamic> not,
          'treatment_words': final List<dynamic> treatment,
          'care_context': final List<dynamic> context,
        }
        when max > 0 &&
            words(numbers) &&
            words(months) &&
            words(exact) &&
            words(not) &&
            phrases(treatment) &&
            words(context)) {
      String any(List<dynamic> list) =>
          '(?<![a-z])(?:${list.cast<String>().join('|')})[a-z]{0,4}(?![a-z])';
      return ReplyRules._(
        version,
        max,
        numbers.cast<String>().toSet(),
        months.cast<String>().toSet(),
        exact.cast<String>().toSet(),
        not.cast<String>().toSet(),
        RegExp(any(treatment)),
        RegExp(any(context)),
      );
    }
    throw const FormatException('answer: missing or mistyped section');
  }

  static final _word = RegExp(r'^[a-z]+$');

  final int version;
  final int maxChars;

  /// Numbers spelled out, which no check of digits would see.
  final Set<String> numberWords;

  /// The names and short names of the months, to tell a date.
  final Set<String> months;

  /// Number words (foreign or Javanese) refused only as a whole word, and the
  /// longer words that start with a number word without being one.
  final Set<String> numberExact;
  final Set<String> numberNot;

  /// Words of home care, and of the sick or animals they must not stand with.
  final RegExp treatment;
  final RegExp careContext;

  /// Whether [word] is a number: a number word, alone or starting a longer one
  /// ("duapuluh", "limabulan", "seperlima"), or an exact one.
  bool isNumberWord(String word) {
    if (numberNot.contains(word)) return false;
    if (numberExact.contains(word)) return true;
    for (final bare in {word, word.replaceFirst(_prefix, '')}) {
      if (numberWords.any(bare.startsWith)) return true;
    }
    return false;
  }

  static final _prefix = RegExp('^(?:seper|per|ber|se)');
}

// Printable ASCII, line breaks and ordinary typography: no lookalike letter,
// invisible character or digit of another script.
final _plain = RegExp(r'^[\n\r\x20-\x7E–—‘’“”…•°×]*$');
final _number = RegExp(r'\d+(?:[.,]\d+)*');
final _percent = RegExp(r'(\d+(?:[.,]\d+)*)\s*(?:%|persen(?![a-z]))');
final _dated = RegExp(r'(\d+)\s+([a-z]+)');
// A letter standing for a zero or one inside a number: "9O%", "1l5".
final _lookalike = RegExp(
  r'(?<=\d)[Oo](?![a-z])|(?<![a-z])[Oo](?=\d)|(?<=\d)[Il](?=\d)',
);
// A Roman numeral before a unit: "IV kg".
final _roman = RegExp(
  r'(?<![A-Za-z])[IVXLCDM]{1,6}(?![A-Za-z])\s*(?:kg|gram|gr|g|liter|l|ml|persen|%|hari|minggu|bulan|jam|butir|ekor|kali|poin)(?![a-z])',
);
// A fraction: "1/2".
final _fraction = RegExp(r'\d\s*/\s*\d');
final _sentence = RegExp(r'[.!?\n;]+');
final _letters = RegExp('[a-z]+');
final _grouped = RegExp(r'^\d{1,3}(?:\.\d{3})+(?:,\d+)?$');

/// One form for equal numbers written the Indonesian way ("1.234", "61,50");
/// null for a form that cannot be read.
String? _canonical(String token) {
  var text = _grouped.hasMatch(token) ? token.replaceAll('.', '') : token;
  if (text.contains('.')) return null;
  final parts = text.split(',');
  if (parts.length > 2) return null;
  final whole = parts.first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final fraction = parts.length == 1
      ? ''
      : parts.last.replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? whole : '$whole,$fraction';
}

typedef _Numbers = ({
  Set<String?> all,
  Set<String?> percents,
  Set<String> dates,
  Set<String> words,
});

/// The numbers [texts] hold, by the way they are written.
_Numbers _numbers(Iterable<String> texts, ReplyRules rules) {
  final _Numbers found = (all: {}, percents: {}, dates: {}, words: {});
  for (final raw in texts) {
    final text = raw.replaceAll(_lookalike, '0').toLowerCase();
    // The day of a date counts only as a date, never as a number of its own.
    final bare = text.replaceAllMapped(
      _dated,
      (m) => rules.months.contains(m[2]) ? ' ' : m[0]!,
    );
    found.all.addAll([
      for (final m in _number.allMatches(bare)) _canonical(m[0]!),
    ]);
    found.percents.addAll([
      for (final m in _percent.allMatches(text)) _canonical(m[1]!),
    ]);
    found.dates.addAll([
      for (final m in _dated.allMatches(text))
        if (rules.months.contains(m[2]))
          '${_canonical(m[1]!)} ${_month(m[2]!)}',
    ]);
    // Every reading, so that "d u a" and "dua" are the same word.
    for (final reading in readings(text)) {
      found.words.addAll([
        for (final m in _letters.allMatches(reading))
          if (rules.isNumberWord(m[0]!)) m[0]!,
      ]);
    }
  }
  return found;
}

/// The first three letters name a month; August is also written "agt", "ags".
String _month(String name) => switch (name.substring(0, 3)) {
  'agt' || 'ags' => 'agu',
  final short => short,
};

Iterable<String> _values(Object? json) => switch (json) {
  null => const [],
  final Map<Object?, Object?> map => map.values.expand(_values),
  final List<Object?> list => list.expand(_values),
  _ => ['$json'],
};

/// Null if [reply] may be shown for a question sent with [records], which is
/// null when none went. [explain] is told what was refused.
ReplyFault? checkReply(
  String reply, {
  required RecordsPacket? records,
  required ReplyRules rules,
  required Blocklist blocklist,
  void Function(String detail)? explain,
}) {
  ReplyFault refuse(ReplyFault fault, String detail) {
    explain?.call(detail);
    return fault;
  }

  final text = reply.trim();
  if (text.isEmpty) return refuse(ReplyFault.empty, 'empty');
  if (text.runes.length > rules.maxChars) {
    return refuse(
      ReplyFault.length,
      '${text.runes.length} of ${rules.maxChars}',
    );
  }
  if (!_plain.hasMatch(text)) {
    return refuse(ReplyFault.character, 'a character');
  }
  // Also the words refused only in plans: the answer may word a plan. And in
  // every reading: spaced out, or with digits for letters.
  for (final reading in readings(text)) {
    if (blocklist.findInTemplate(reading).isNotEmpty) {
      return refuse(ReplyFault.unsafe, 'blocked wording');
    }
  }
  // Home care for a sick duck is not the app's to give.
  for (final sentence in foldText(text).split(_sentence)) {
    if (rules.treatment.hasMatch(sentence) &&
        rules.careContext.hasMatch(sentence)) {
      return refuse(ReplyFault.unsafe, 'home care wording');
    }
  }

  final sent = _numbers(_values(records?.toJson()), rules);
  final said = _numbers([text], rules);
  final extra = [
    // A fraction or a Roman numeral is a number whatever the records hold.
    ..._fraction.allMatches(text).map((m) => m[0]!),
    ..._roman.allMatches(text).map((m) => m[0]!),
    ...said.all.where((n) => n == null || !sent.all.contains(n)),
    ...said.percents.where((n) => n == null || !sent.percents.contains(n)),
    ...said.dates.difference(sent.dates),
    ...said.words.difference(sent.words),
  ];
  return extra.isEmpty
      ? null
      : refuse(ReplyFault.number, 'not in the records: ${extra.join(' ')}');
}
