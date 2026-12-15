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
