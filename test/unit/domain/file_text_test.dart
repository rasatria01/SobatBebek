// P-07 (D-5): the text of a Word and a plain text file. Invented documents.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/kb/file_text.dart';

import '../../support/docx.dart';

void main() {
  test('P-07 a .docx gives its paragraphs, entities decoded', () {
    final text = docxText(
      docxOf(['Alas kandang & sekam', 'Pakan <kering>']),
      maxRunes: 1000,
    );
    expect(text, 'Alas kandang & sekam\n\nPakan <kering>');
  });

  test('P-07 a file that is no Word file is refused', () {
    for (final bytes in [
      Uint8List.fromList([1, 2, 3]),
      Uint8List.fromList(utf8.encode('bukan zip')),
    ]) {
      expect(
        () => docxText(bytes, maxRunes: 1000),
        throwsA(
          isA<FileTextException>().having(
            (e) => e.problem,
            'problem',
            FileTextProblem.unreadable,
          ),
        ),
      );
    }
  });

  test('P-07 a .docx with more text than the limit is refused', () {
    expect(
      () => docxText(
        docxOf([List.filled(500, 'sekam').join(' ')]),
        maxRunes: 100,
      ),
      throwsA(isA<FileTextException>()),
    );
  });

  test('P-07 a .txt is read as UTF-8, with or without a byte order mark', () {
    expect(txtText(Uint8List.fromList(utf8.encode('﻿itik ɛ'))), 'itik ɛ');
    expect(
      () => txtText(Uint8List.fromList([0xFF, 0xFE, 0x00, 0xD8])),
      throwsA(isA<FileTextException>()),
    );
  });
}
