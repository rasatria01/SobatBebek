// P-07 (D-5): the text of a Word (.docx) or plain text (.txt) file the farmer
// picks. A file is untrusted: it is read as text only, never run, and no XML
// parser is used, so no entity or external reference in it is followed. The zip
// is walked by its headers, each size is checked before anything is inflated and
// the inflating has a hard cap, so a small file cannot become a large one. Every
// scan is one pass with a moving cursor. Pure Dart.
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

final _entity = RegExp(
  r'&(#x[0-9a-fA-F]{1,6}|#[0-9]{1,7}|amp|lt|gt|quot|apos);',
);

String _unescape(String text) => !text.contains('&')
    ? text
    : text.replaceAllMapped(_entity, (m) {
        final name = m[1]!;
        if (name.startsWith('#')) {
          final code = name.startsWith('#x')
              ? int.tryParse(name.substring(2), radix: 16)
              : int.tryParse(name.substring(1));
          return code == null || code > 0x10FFFF
              ? ''
              : String.fromCharCode(code);
        }
        return const {
          'amp': '&',
          'lt': '<',
          'gt': '>',
          'quot': '"',
          'apos': "'",
        }[name]!;
      });

const _entryName = 'word/document.xml';
const _localSignature = 0x04034b50;

/// The bytes of [_entryName] in the zip [bytes], at most [cap] of them.
/// Throws [FileTextException] for anything but a plain stored or deflated file
/// with sizes that fit.
Uint8List _entry(Uint8List bytes, int cap) {
  const unreadable = FileTextException(FileTextProblem.unreadable);
  final ZipFileHeader? header;
  final directory = ZipDirectory();
  try {
    directory.read(InputMemoryStream(bytes));
    header = directory.fileHeaders
        .where((h) => h.filename == _entryName)
        .firstOrNull;
  } catch (_) {
    throw unreadable;
  }
  if (header == null) throw unreadable;
  // A link anywhere in the file is a sign of a crafted one, as is a locked one.
  bool isLink(ZipFileHeader h) =>
      h.versionMadeBy >> 8 == 3 &&
      (h.externalFileAttributes >> 16) & 0xF000 == 0xA000;
  if (directory.fileHeaders.any(isLink)) throw unreadable;
  if (header.generalPurposeBitFlag & 1 != 0 ||
      header.compressedSize < 0 ||
      header.uncompressedSize < 0 ||
      header.uncompressedSize > cap ||
      header.localHeaderOffset < 0 ||
      (header.compressionMethod != 0 && header.compressionMethod != 8)) {
    throw unreadable;
  }
  final at = header.localHeaderOffset;
  if (at + 30 > bytes.length) throw unreadable;
  final local = ByteData.sublistView(bytes, at, at + 30);
  if (local.getUint32(0, Endian.little) != _localSignature) throw unreadable;
  final start =
      at +
      30 +
      local.getUint16(26, Endian.little) +
      local.getUint16(28, Endian.little);
  final end = start + header.compressedSize;
  if (end > bytes.length) throw unreadable;
  final stored = Uint8List.sublistView(bytes, start, end);
  if (header.compressionMethod == 0) {
    return stored.length > cap ? throw unreadable : stored;
  }
  try {
    final out = ZLibDecoder().decodeBytes(
      stored,
      raw: true,
      throwOnError: true,
      maxOutputSize: cap + 1,
    );
    if (out.length > cap) throw unreadable;
    return out;
  } on FileTextException {
    rethrow;
  } catch (_) {
    throw unreadable;
  }
}

/// The text of the pieces of one paragraph: runs of text, tabs and breaks.
void _pieces(String paragraph, StringBuffer out) {
  var at = 0;
  while (true) {
    final tag = paragraph.indexOf('<w:', at);
    if (tag < 0) return;
    at = tag + 3;
    // A tab with attributes is a tab stop of the paragraph, not a tab.
    bool isTag(String name, {String ends = ' />'}) {
      if (!paragraph.startsWith(name, tag + 3)) return false;
      final after = tag + 3 + name.length;
      return after < paragraph.length && ends.contains(paragraph[after]);
    }

    if (isTag('t')) {
      final open = paragraph.indexOf('>', tag);
      if (open < 0) return;
      if (paragraph[open - 1] == '/') {
        at = open + 1;
        continue;
      }
      final close = paragraph.indexOf('</w:t>', open);
      // None here means none later in this paragraph either.
      if (close < 0) return;
      out.write(_unescape(paragraph.substring(open + 1, close)));
      at = close + 6;
    } else if (isTag('tab', ends: '/>')) {
      out.write('\t');
    } else if (isTag('br') || isTag('cr')) {
      out.write('\n');
    }
  }
}

/// The text of the body of a .docx, one block to a paragraph. Throws
/// [FileTextException] if it is no Word file, is built to inflate to more than
/// it says, or holds more than [maxRunes]. Runs on the calling isolate; give
/// it a worker for a large file.
String docxText(Uint8List bytes, {required int maxRunes}) {
  // The markup around the text is several times its size.
  final xml = utf8.decode(_entry(bytes, maxRunes * 16), allowMalformed: true);
  final blocks = <String>[];
  var runes = 0;
  var at = 0;
  while (true) {
    final open = xml.indexOf('<w:p', at);
    if (open < 0) break;
    at = open + 4;
    if (at >= xml.length || !' />'.contains(xml[at])) continue;
    final tagEnd = xml.indexOf('>', at);
    if (tagEnd < 0) break;
    if (xml[tagEnd - 1] == '/') {
      at = tagEnd + 1;
      continue;
    }
    final close = xml.indexOf('</w:p>', tagEnd);
    // None here means none later: what is left is not a paragraph.
    if (close < 0) break;
    final line = StringBuffer();
    _pieces(xml.substring(tagEnd + 1, close), line);
    at = close + 6;
    final text = line.toString();
    if (text.trim().isEmpty) continue;
    runes += text.runes.length + 2;
    if (runes > maxRunes) {
      throw const FileTextException(FileTextProblem.tooMuchText);
    }
    blocks.add(text);
  }
  return blocks.join('\n\n');
}
