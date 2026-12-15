// A Word file made from invented paragraphs, as far as the reader looks at one:
// a zip with word/document.xml. Nothing here is a real document.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

String _escape(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

Uint8List docxOf(List<String> paragraphs) {
  final xml =
      '<?xml version="1.0" encoding="UTF-8"?><w:document '
      'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:body>'
      '${[for (final p in paragraphs) '<w:p><w:pPr/><w:r><w:t xml:space="preserve">${_escape(p)}</w:t></w:r></w:p>'].join()}'
      '</w:body></w:document>';
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('word/document.xml', utf8.encode(xml)))
    ..addFile(
      ArchiveFile.bytes('[Content_Types].xml', utf8.encode('<Types/>')),
    );
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

/// A zip of one entry, written by hand so that its headers can say what a real
/// archiver would not: [declared] is the size the headers claim, [versionMadeBy]
/// and [attributes] mark a symbolic link, [flags] an encrypted file and [method]
/// the compression (0 stored, 8 deflated).
Uint8List zipOf(
  String name,
  List<int> content, {
  int method = 8,
  int? declared,
  int versionMadeBy = 20,
  int attributes = 0,
  int flags = 0,
}) {
  final data = method == 8
      ? Uint8List.fromList(Deflate(content).getBytes())
      : Uint8List.fromList(content);
  final nameBytes = utf8.encode(name);
  final size = declared ?? content.length;
  final local = BytesBuilder()
    ..add(_u32(0x04034b50))
    ..add(_u16(20))
    ..add(_u16(flags))
    ..add(_u16(method))
    ..add(_u32(0))
    ..add(_u32(0))
    ..add(_u32(data.length))
    ..add(_u32(size))
    ..add(_u16(nameBytes.length))
    ..add(_u16(0))
    ..add(nameBytes)
    ..add(data);
  final central = BytesBuilder()
    ..add(_u32(0x02014b50))
    ..add(_u16(versionMadeBy))
    ..add(_u16(20))
    ..add(_u16(flags))
    ..add(_u16(method))
    ..add(_u32(0))
    ..add(_u32(0))
    ..add(_u32(data.length))
    ..add(_u32(size))
    ..add(_u16(nameBytes.length))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u32(attributes))
    ..add(_u32(0))
    ..add(nameBytes);
  final out = BytesBuilder()
    ..add(local.toBytes())
    ..add(central.toBytes())
    ..add(_u32(0x06054b50))
    ..add(_u16(0))
    ..add(_u16(0))
    ..add(_u16(1))
    ..add(_u16(1))
    ..add(_u32(central.length))
    ..add(_u32(local.length))
    ..add(_u16(0));
  return out.toBytes();
}

List<int> _u16(int v) => [v & 0xFF, (v >> 8) & 0xFF];
List<int> _u32(int v) => [..._u16(v & 0xFFFF), ..._u16((v >> 16) & 0xFFFF)];
