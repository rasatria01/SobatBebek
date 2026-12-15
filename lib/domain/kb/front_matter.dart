// P4 (T3-05): the description at the top of a source document. Pure Dart.

/// What kb_source keeps. A field the document does not state is null.
class KbSource {
  const KbSource({
    required this.id,
    required this.title,
    this.publisher,
    this.year,
    this.language,
    this.url,
    this.licence,
    this.note,
    this.cleared = false,
  });

  final String id;
  final String title;
  final String? publisher;

  /// As written, as some documents say more than a number. Null too if the
  /// document says it is not stated.
  final String? year;
  final String? language;
  final String? url;
  final String? licence;
  final String? note;

  /// The owner has confirmed that the licence lets the app ship this document
  /// (front matter "licence_cleared: yes"). Anything else is not shipped.
  final bool cleared;
}

final _fence = RegExp(r'^---[ \t]*$', multiLine: true);

/// Splits [markdown] into its front matter, "key: value" lines between two
/// "---" lines, and the text after it. Other keys are ignored. Throws
/// FormatException without a front matter holding an id and a title.
(KbSource, String body) parseSource(String markdown) {
  final text = markdown.replaceFirst('﻿', '').replaceAll('\r\n', '\n');
  final fences = _fence.allMatches(text).take(2).toList();
  if (fences.length < 2 || fences.first.start != 0) {
    throw const FormatException('kb source: no front matter');
  }
  final fields = <String, String>{};
  for (final line
      in text.substring(fences[0].end, fences[1].start).split('\n')) {
    final colon = line.indexOf(':');
    if (colon < 1) continue;
    final value = line.substring(colon + 1).trim();
    if (value.isNotEmpty) fields[line.substring(0, colon).trim()] = value;
  }
  final id = fields['id'];
  final title = fields['title'];
  if (id == null || title == null) {
    throw const FormatException('kb source: front matter needs id and title');
  }
  return (
    KbSource(
      id: id,
      title: title,
      publisher: fields['publisher'],
      year: switch (fields['year']) {
        final y? when !y.toLowerCase().startsWith('not stated') => y,
        _ => null,
      },
      language: fields['language'],
      url: fields['url'],
      licence: fields['licence'],
      note: fields['note'],
      cleared: fields['licence_cleared']?.toLowerCase() == 'yes',
    ),
    text.substring(fences[1].end).trim(),
  );
}
