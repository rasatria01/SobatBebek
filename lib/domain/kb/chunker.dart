// P4 (T3-05): splits a document into chunks by subsection, tags them, hashes them
// and runs the safety scan (hard rule 3). Shared by tool/kb_builder and the phone
// import (T3-07), so both split text the same way. Pure Dart.
import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../safety/blocklist.dart';
import 'params.dart';

class KbChunk {
  const KbChunk({
    required this.title,
    required this.heading,
    required this.text,
    required this.words,
    required this.topics,
    required this.synonyms,
    required this.hash,
    required this.excluded,
  });

  /// The document's title, and its own top heading if it adds to it.
  final String title;

  /// The headings of the subsections in [text]; empty if the document has none.
  final String heading;

  /// Each subsection as its heading line and its body.
  final String text;
  final int words;
  final List<String> topics;

  /// Words to index beside [title] and [text]: others for what they say.
  final String synonyms;

  /// SHA-256 of [text] with case and spacing evened out.
  final String hash;

  /// The safety scan hit: kept, but never searched, embedded or shown as advice.
  final bool excluded;
}

/// A subsection, or a part of a long one.
class _Piece {
  _Piece(this.label, this.body)
    : text = label.isEmpty ? body : '$label\n$body',
      words = countWords(label) + countWords(body);

  final String label;
  final String body;
  final String text;
  final int words;

  /// A blocked phrase runs over the cut between this part and its neighbour.
  bool cut = false;
}

/// Part of a body, and what stood before it.
typedef _Unit = ({String separator, String text, int words});

final _heading = RegExp(r'^(#{1,6})[ \t]+(.*)$');
final _space = RegExp(r'\s+');
final _wordLike = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Tokens with a letter or a digit, so list markers and rules do not count.
int countWords(String text) =>
    text.split(_space).where(_wordLike.hasMatch).length;

/// The chunks of the markdown (or plain text) [body] of the document [title], in
/// order. Each is at most [KbParams.maxWords] words. While a chunk is under
/// [KbParams.minWords], the next subsection joins it if the two fit; a short one
/// after a full chunk stays alone. A title or top heading that the scan refuses
/// excludes every chunk, as it is shown and searched with each.
List<KbChunk> chunkDocument(
  String body, {
  required String title,
  required KbParams params,
  required Blocklist blocklist,
}) {
  final pieces = [
    for (final (label, text) in _sections(body))
      ..._split(label, text, params, blocklist),
  ];
  final groups = <List<_Piece>>[];
  var words = 0;
  for (final piece in pieces) {
    if (groups.isNotEmpty &&
        words < params.minWords &&
        words + piece.words <= params.maxWords) {
      groups.last.add(piece);
      words += piece.words;
    } else {
      groups.add([piece]);
      words = piece.words;
    }
  }
  final top = _topHeading(body);
  final titles = top == null || _fold(top) == _fold(title)
      ? title
      : '$title\n$top';
  final titleBlocked =
      blocklist.isBlocked(title) || (top != null && blocklist.isBlocked(top));
  return [
    for (final group in groups)
      _chunk(group, titles, titleBlocked, params, blocklist),
  ];
}

/// The one level-1 heading of [body]. Where there are more, they head
/// subsections and none is the document's.
String? _topHeading(String body) {
  final found = [
    for (final line in body.replaceAll('\r\n', '\n').split('\n'))
      if (_heading.firstMatch(line) case final match?)
        if (match[1]!.length == 1) match[2]!.trim(),
  ];
  return found.length == 1 ? found.single : null;
}

KbChunk _chunk(
  List<_Piece> group,
  String title,
  bool titleBlocked,
  KbParams params,
  Blocklist blocklist,
) {
  final text = group.map((p) => p.text).join('\n\n');
  final heading = {
    for (final p in group)
      if (p.label.isNotEmpty) p.label,
  }.join(' · ');
  final folded = _fold(text);
  return KbChunk(
    title: title,
    heading: heading,
    text: text,
    words: group.fold(0, (sum, p) => sum + p.words),
    topics: [
      for (final topic in params.topics.entries)
        if (topic.value.fold(0, (n, w) => n + _count(folded, w)) >=
            params.topicMinHits)
          topic.key,
    ],
    synonyms: synonymsFor('$title\n$text', params),
    hash: sha256.convert(utf8.encode(folded)).toString(),
    excluded:
        titleBlocked || group.any((p) => p.cut) || blocklist.isBlocked(text),
  );
}

/// The other words of every synonym group that [text] uses one of.
String synonymsFor(String text, KbParams params) {
  final folded = _fold(text);
  return {
    for (final group in params.synonyms)
      if (group.any((w) => _count(folded, w) > 0))
        for (final word in group)
          if (_count(folded, word) == 0) word,
  }.join(' ');
}

String _fold(String text) => text.toLowerCase().split(_space).join(' ').trim();

/// How often [word] stands alone in [folded] text, or with "-nya".
int _count(String folded, String word) => RegExp(
  '(?<![\\p{L}\\p{N}])${RegExp.escape(_fold(word))}(?:nya)?(?![\\p{L}\\p{N}])',
  unicode: true,
).allMatches(folded).length;

/// (heading path, body) of each subsection with a body. The path leaves out the
/// document's own top heading, unless the body stands right under it.
List<(String, String)> _sections(String body) {
  final sections = <(String, String)>[];
  final path = <int, String>{};
  final lines = <String>[];
  void close() {
    final text = lines.join('\n').trim();
    lines.clear();
    if (countWords(text) == 0) return;
    final below = [
      for (final e in path.entries)
        if (e.key > 1) e.value,
    ];
    sections.add(((below.isEmpty ? path.values : below).join(' – '), text));
  }

  for (final line in body.replaceAll('\r\n', '\n').split('\n')) {
    final match = _heading.firstMatch(line);
    if (match == null) {
      lines.add(line);
      continue;
    }
    close();
    final level = match[1]!.length;
    path.removeWhere((l, _) => l >= level);
    path[level] = match[2]!.trim();
  }
  close();
  return sections;
}

// Where a long body may be cut, the best places first.
final _cuts = [
  (RegExp(r'\n[ \t]*\n'), '\n\n'),
  (RegExp(r'\n'), '\n'),
  (RegExp(r'(?<=[.!?;])[ \t]+'), ' '),
  (_space, ' '),
];

List<_Unit> _units(String text, String separator, int cap, [int depth = 0]) {
  final words = countWords(text);
  if (words <= cap || depth == _cuts.length) {
    return [(separator: separator, text: text, words: words)];
  }
  final (at, joint) = _cuts[depth];
  final parts = text.split(at).where((p) => p.trim().isNotEmpty).toList();
  return [
    for (final (i, part) in parts.indexed)
      ..._units(part, i == 0 ? separator : joint, cap, depth + 1),
  ];
}

/// The section as one piece, or cut into pieces that fit, each under [label].
List<_Piece> _split(
  String label,
  String body,
  KbParams params,
  Blocklist blocklist,
) {
  // A heading too long to leave room for a body is cut short.
  final head = countWords(label) <= params.minWords
      ? label
      : label.split(_space).take(params.minWords).join(' ');
  final cap = params.maxWords - countWords(head);
  if (countWords(body) <= cap) return [_Piece(head, body)];
  int size(List<_Unit> units) => units.fold(0, (sum, u) => sum + u.words);
  final groups = <List<_Unit>>[[]];
  for (final unit in _units(body, '', cap)) {
    if (groups.last.isNotEmpty && size(groups.last) + unit.words > cap) {
      groups.add([]);
    }
    groups.last.add(unit);
  }
  // A short tail takes from the part before it.
  if (groups.length > 1) {
    final tail = groups.last;
    final before = groups[groups.length - 2];
    while (size(tail) < params.minWords &&
        size(before) - before.last.words >= params.minWords &&
        size(tail) + before.last.words <= cap) {
      tail.insert(0, before.removeLast());
    }
  }
  final pieces = [
    for (final group in groups)
      _Piece(
        head,
        [
          for (final (i, u) in group.indexed)
            '${i == 0 ? '' : u.separator}${u.text}',
        ].join().trim(),
      ),
  ];
  for (var i = 1; i < pieces.length; i++) {
    if (_blockedAcross(pieces[i - 1].body, pieces[i].body, blocklist)) {
      pieces[i - 1].cut = pieces[i].cut = true;
    }
  }
  return pieces;
}

/// Whether a blocked span starts in [first] and ends in [second], looking at the
/// words on either side of the cut.
bool _blockedAcross(String first, String second, Blocklist blocklist) {
  const reach = 20;
  final before = first.split(_space);
  final end = before
      .skip(before.length > reach ? before.length - reach : 0)
      .join(' ');
  final start = second.split(_space).take(reach).join(' ');
  // A space, and a line break, which joins a word hyphenated at the cut.
  return [' ', '\n'].any(
    (joint) => blocklist
        .find('$end$joint$start')
        .any((m) => m.start < end.length && m.end > end.length + 1),
  );
}

/// Whether a blocked span runs from [first] into [second], two chunks that
/// follow each other: the check made at a cut, for chunks as stored. A later
/// part of a split section repeats its heading, which is not read between them.
bool blockedAcrossChunks(
  ({String heading, String text}) first,
  ({String heading, String text}) second,
  Blocklist blocklist,
) {
  var rest = second.text;
  final line = rest.indexOf('\n');
  if (line > 0) {
    final label = rest.substring(0, line);
    if ((first.heading == label || first.heading.endsWith(' · $label')) &&
        (second.heading == label || second.heading.startsWith('$label · '))) {
      rest = rest.substring(line + 1);
    }
  }
  return _blockedAcross(first.text, rest, blocklist);
}
