// P4 (T3-05): front matter, chunking by subsection, topics, synonyms, hash and
// the drug scan. Word counts are worked out by hand; a heading of one word adds
// one.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/kb/chunker.dart';
import 'package:sobat_bebek/domain/kb/front_matter.dart';

import '../../support/kb_fixture.dart';
import '../../support/record_app.dart';

final _blocklist = diskBlocklist();

List<KbChunk> _chunks(
  String body, {
  Map<String, int> changed = const {},
  String title = 'Panduan uji',
}) => chunkDocument(
  body,
  title: title,
  params: kbParams(changed),
  blocklist: _blocklist,
);

String _paragraphs(int count, int words) =>
    [for (var i = 0; i < count; i++) filler(words, 'p$i')].join('\n\n');

const _tiny = {'chunk_min_words': 3, 'chunk_max_words': 12};

void main() {
  group('P4 front matter', () {
    test('P4 reads the fields and leaves a missing one null', () {
      final (source, body) = parseSource(
        '﻿---\r\nid: x-1\r\ntitle: Judul: dengan titik dua\r\n'
        'authors: Siapa\r\nyear:\r\nurl: https://example.test/a\r\n---\r\n'
        '# Isi\r\nbaris\r\n',
      );
      expect(source.id, 'x-1');
      expect(source.title, 'Judul: dengan titik dua');
      expect(source.url, 'https://example.test/a');
      expect(source.year, isNull);
      expect(source.licence, isNull);
      expect(body, '# Isi\nbaris');
    });

    test('P4 a year that is not stated is null', () {
      String? year(String value) =>
          parseSource('---\nid: x\ntitle: t\nyear: $value\n---\n').$1.year;
      expect(year('not stated'), isNull);
      expect(year('Not stated on the page'), isNull);
      expect(year('in use from 1987'), 'in use from 1987');
    });

    test('P4 refuses a document without front matter, id or title', () {
      for (final text in ['# Isi', '---\nid: x\n---\nisi', '---\nid: x\n']) {
        expect(() => parseSource(text), throwsFormatException, reason: text);
      }
    });
  });

  group('P4 chunker', () {
    test('P4 a short chunk takes the next subsection, a full one does not', () {
      final chunks = _chunks(
        '# Judul\n## A\n${filler(250)}\n## B\n${filler(50)}\n'
        '## C\n${filler(300)}\n',
      );
      expect(chunks.map((c) => c.words), [251, 352]);
      expect(chunks.map((c) => c.heading), ['A', 'B · C']);
      expect(chunks.last.text, startsWith('B\nkata '));
      expect(chunks.last.text, contains('\n\nC\n'));
    });

    test('P4 a short tail stays alone beside a full chunk', () {
      final chunks = _chunks('## A\n${filler(300)}\n## B\n${filler(50)}');
      expect(chunks.map((c) => c.words), [301, 51]);
    });

    test('P4 the top heading is searched with the title', () {
      final one = _chunks('# Bebek petelur\n## A\nisi').single;
      expect(one.title, 'Panduan uji\nBebek petelur');
      expect(one.text, 'A\nisi');
      expect(one.synonyms.split(' '), contains('duck'));
      // Several are subsections, and a repeated title adds nothing.
      expect(_chunks('# A\nisi\n# B\nisi').single.title, 'Panduan uji');
      expect(_chunks('# panduan  UJI\nisi').single.title, 'Panduan uji');
    });

    test('P4 a long subsection is cut between paragraphs', () {
      final chunks = _chunks('## A\n${_paragraphs(11, 100)}');
      expect(chunks.map((c) => c.words), [401, 401, 301]);
      expect(chunks.map((c) => c.heading).toSet(), {'A'});
      expect(chunks[1].text, startsWith('A\np4 '));
    });

    test('P4 a short tail takes a paragraph from the part before', () {
      final chunks = _chunks(
        '## A\n${_paragraphs(5, 100)}\n\n${filler(40, 'ujung')}',
      );
      expect(chunks.map((c) => c.words), [301, 241]);
    });

    test('P4 text without any break is cut between words', () {
      final chunks = _chunks(filler(1200));
      expect(chunks.map((c) => c.words), [500, 500, 200]);
      expect(chunks.first.heading, isEmpty);
    });

    test('P4 a short document is one chunk; nested headings are named', () {
      final chunks = _chunks(
        '# Judul\npembuka saja\n## Pakan\n### Anak\n- satu\n- dua\n## Kosong\n',
      );
      expect(chunks.single.heading, 'Judul · Pakan – Anak');
      expect(
        chunks.single.text,
        'Judul\npembuka saja\n\nPakan – Anak\n- satu\n- dua',
      );
      // Dashes and list marks are not words.
      expect(chunks.single.words, 7);
      expect(_chunks('# Judul saja\n'), isEmpty);
    });

    test('P4 the hash ignores case and spacing only', () {
      String hash(String body) => _chunks(body).single.hash;
      expect(hash('Pakan  Itik\nbaik'), hash('pakan itik baik'));
      expect(hash('pakan itik baik'), isNot(hash('pakan itik buruk')));
      expect(hash('x'), hasLength(64));
    });

    test('P4 topics need enough words, synonyms add the others', () {
      final chunk = _chunks('Pakan bebek: dedak. Kandang disebut sekali saja.')
          .single;
      expect(chunk.topics, ['pakan']);
      final words = chunk.synonyms.split(' ');
      expect(words, containsAll(['itik', 'duck', 'feed', 'bran', 'shed']));
      expect(words, isNot(contains('bebek')));
      // A word inside another is not that word.
      expect(_chunks('kandangan').single.synonyms, isEmpty);
    });
  });

  group('P4 drug scan', () {
    test('P4 R4 only the chunk that is hit is excluded', () {
      final chunks = _chunks(
        '## A\n${filler(300)}\n## B\n${filler(300)} ${blockedWord()}',
      );
      expect(chunks.map((c) => c.excluded), [false, true]);
    });

    test('P4 R4 a hit in a merged subsection excludes the whole chunk', () {
      final chunks = _chunks('## A\nbiasa\n## B\n${blockedWord()}');
      expect(chunks.single.excluded, isTrue);
    });

    test('P4 R4 a refused title excludes every chunk', () {
      final chunks = _chunks(
        '## A\n${filler(300)}\n## B\n${filler(300)}',
        title: 'Panduan ${blockedWord()}',
      );
      expect(chunks.map((c) => c.excluded), [true, true]);
    });

    test('P4 R4 a refused top heading excludes every chunk', () {
      final chunks = _chunks('# Judul ${blockedWord()}\n## A\nisi');
      expect(chunks.single.excluded, isTrue);
    });

    test('P4 R4 a word hyphenated at a cut excludes both parts', () {
      final word = blockedWord();
      final half = word.length ~/ 2;
      final chunks = _chunks(
        '${filler(10)} ${word.substring(0, half)}-\n'
        '${word.substring(half)} dan seterusnya lagi',
        changed: _tiny,
      );
      expect(chunks, hasLength(2));
      expect(chunks.first.text, endsWith('-'));
      expect(chunks.map((c) => _blocklist.isBlocked(c.text)), [false, false]);
      expect(chunks.map((c) => c.excluded), [true, true]);
    });

    test('P4 R4 a quantity cut in two excludes both parts', () {
      final unit = unitOnlyAfterNumber(_blocklist);
      final chunks = _chunks(
        '${filler(11)} 5 $unit dan seterusnya',
        changed: _tiny,
      );
      expect(chunks, hasLength(2));
      expect(chunks.first.text, endsWith(' 5'));
      expect(chunks.map((c) => _blocklist.isBlocked(c.text)), [false, false]);
      expect(chunks.map((c) => c.excluded), [true, true]);
    });
  });
}
