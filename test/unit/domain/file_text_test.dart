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

  Matcher unreadable() => throwsA(
    isA<FileTextException>().having(
      (e) => e.problem,
      'problem',
      FileTextProblem.unreadable,
    ),
  );

  List<int> xmlOf(String body) => utf8.encode(
    '<w:document xmlns:w="x"><w:body>$body</w:body></w:document>',
  );

  test('P-07 D-5 a hand-made .docx reads as a made one does', () {
    final bytes = zipOf(
      'word/document.xml',
      xmlOf('<w:p><w:r><w:t>Alas kering</w:t></w:r></w:p>'),
    );
    expect(docxText(bytes, maxRunes: 1000), 'Alas kering');
  });

  test(
    'P-07 D-5 a .docx that says it is small but inflates huge is refused',
    () {
      // 40 MB of spaces, about 40 KB deflated, under a header that says 100 bytes.
      final lying = zipOf(
        'word/document.xml',
        List.filled(40 << 20, 0x20),
        declared: 100,
      );
      final watch = Stopwatch()..start();
      expect(() => docxText(lying, maxRunes: 1000), unreadable());
      expect(watch.elapsedMilliseconds, lessThan(3000));
    },
  );

  test('P-07 D-5 a .docx that declares more than the cap is refused', () {
    final bytes = zipOf('word/document.xml', xmlOf(''), declared: 1 << 30);
    expect(() => docxText(bytes, maxRunes: 1000), unreadable());
    final negative = zipOf(
      'word/document.xml',
      xmlOf(''),
      declared: 0xFFFFFFFF,
    );
    expect(() => docxText(negative, maxRunes: 1000), unreadable());
  });

  test('P-07 D-5 a symbolic link, an encrypted or an odd entry is refused', () {
    final xml = xmlOf('<w:p><w:r><w:t>a</w:t></w:r></w:p>');
    final link = zipOf(
      'word/document.xml',
      xml,
      versionMadeBy: 3 << 8 | 20,
      attributes: 0xA1FF << 16,
    );
    final locked = zipOf('word/document.xml', xml, flags: 1);
    final odd = zipOf('word/document.xml', xml, method: 12);
    for (final bytes in [link, locked, odd]) {
      expect(() => docxText(bytes, maxRunes: 1000), unreadable());
    }
  });

  test('P-07 D-5 unclosed tags are read in one pass', () {
    final watch = Stopwatch()..start();
    for (final body in [
      '<w:p><w:r><w:t>' * 40000,
      '<w:t>' * 40000,
      '<w:p>' * 40000,
      '<w:p><w:r>${'<w:t>x' * 40000}</w:p>',
      '&#${'1' * 40000}',
    ]) {
      final bytes = zipOf('word/document.xml', xmlOf(body));
      expect(docxText(bytes, maxRunes: 2000000), isA<String>());
    }
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });

  test('P-07 D-5 runs of text, tabs and breaks keep their order', () {
    final bytes = zipOf(
      'word/document.xml',
      xmlOf(
        '<w:p><w:pPr><w:tabs><w:tab w:val="left"/></w:tabs></w:pPr>'
        '<w:r><w:t>a</w:t><w:tab/><w:t xml:space="preserve"> b</w:t>'
        '<w:br/><w:t>c &#x41; &amp;</w:t></w:r></w:p><w:p/>',
      ),
    );
    expect(docxText(bytes, maxRunes: 1000), 'a\t b\nc A &');
  });
}
