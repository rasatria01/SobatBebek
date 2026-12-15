// P-07 (D-5): the text of a Word (.docx) or plain text (.txt) file the farmer
// picks. A file is untrusted: it is read as text only, never run, and no XML
// parser is used, so no entity or external reference in it is followed. Pure
// Dart.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

enum FileTextProblem { unreadable, tooMuchText }

class FileTextException implements Exception {
  const FileTextException(this.problem);

  final FileTextProblem problem;

  @override
  String toString() => 'FileTextException(${problem.name})';
}

/// The text of a UTF-8 file, with or without a byte order mark. Throws
/// [FileTextException] if it is not UTF-8 text.
String txtText(Uint8List bytes) {
  try {
    return utf8.decode(bytes, allowMalformed: false).replaceFirst('﻿', '');
  } on FormatException {
    throw const FileTextException(FileTextProblem.unreadable);
  }
}

final _paragraph = RegExp(r'<w:p[ >/].*?</w:p>', dotAll: true);
final _piece = RegExp(
  r'<w:t(?:\s[^>]*)?>(.*?)</w:t>|<w:tab\s*/>|<w:br\s*/>|<w:cr\s*/>',
  dotAll: true,
);
final _entity = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|amp|lt|gt|quot|apos);');

String _unescape(String text) => text.replaceAllMapped(_entity, (m) {
  final name = m[1]!;
  if (name.startsWith('#')) {
    final code = name.startsWith('#x')
        ? int.tryParse(name.substring(2), radix: 16)
        : int.tryParse(name.substring(1));
    return code == null || code > 0x10FFFF ? '' : String.fromCharCode(code);
  }
  return const {
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
  }[name]!;
});

/// The text of the body of a .docx, one block to a paragraph. Throws
/// [FileTextException] if it is no Word file or holds more than [maxRunes].
String docxText(Uint8List bytes, {required int maxRunes}) {
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(bytes);
  } catch (_) {
    throw const FileTextException(FileTextProblem.unreadable);
  }
  final entry = archive.findFile('word/document.xml');
  // The markup around the text is several times its size.
  if (entry == null || !entry.isFile || entry.size > maxRunes * 16) {
    throw const FileTextException(FileTextProblem.unreadable);
  }
  final String xml;
  try {
    xml = utf8.decode(entry.content as List<int>, allowMalformed: true);
  } catch (_) {
    throw const FileTextException(FileTextProblem.unreadable);
  }
  final lines = <String>[];
  var runes = 0;
  for (final p in _paragraph.allMatches(xml)) {
    final line = StringBuffer();
    for (final m in _piece.allMatches(p[0]!)) {
      final text = m[1];
      line.write(
        text != null
            ? _unescape(text)
            : m[0]!.startsWith('<w:tab')
            ? '\t'
            : '\n',
      );
    }
    final text = line.toString();
    runes += text.runes.length + 1;
    if (runes > maxRunes) {
      throw const FileTextException(FileTextProblem.tooMuchText);
    }
    if (text.trim().isNotEmpty) lines.add(text);
  }
  return lines.join('\n\n');
}
