// R4 safety: blocklist matcher and CI scan. Mechanics use invented words; checks
// against the real list read their words from the JSON (hard rule 3).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';

import '../../../tool/check_blocklist.dart';
import '../../support/record_app.dart' show blockedWord, diskBlocklist;

final _fake = Blocklist.fromJson({
  'terms': {
    'fake': ['zorblat', 'qux', 'blue wug', 'fiffo', 'stub'],
  },
  'patterns': [
    {'category': 'affixed', 'regex': '(?:di)?fnord(?:kan)?'},
  ],
  'quantities': {
    'category': 'amount',
    'after_number': ['zz'],
    'per_volume': ['zz', 'spoon big'],
    'per': ['/', 'per'],
    'volume': ['vat'],
    'per_animal': ['yy'],
    'each': ['per'],
    'animal': ['gnu'],
  },
});

List<String> _texts(String input) =>
    _fake.find(input).map((m) => m.text).toList();

void main() {
  group('R4 matcher mechanics', () {
    test('R4 hit gives the span and category', () {
      final match = _fake.find('beri zorblat pagi').single;
      expect((match.start, match.end), (5, 12));
      expect(match.text, 'zorblat');
      expect(match.category, 'fake');
    });

    test('R4 hits in order, across punctuation, underscores and lines', () {
      expect(_texts('qux, (zorblat) max_qux\nblue-wug blue\nwug'), [
        'qux',
        'zorblat',
        'qux',
        'blue-wug',
        'blue\nwug',
      ]);
    });

    test('R4 a pattern word spelled letter by letter hits (M5)', () {
      expect(_texts('beri f n o r d kan'), ['f n o r d']);
      expect(_texts('beri d.i.f.n.o.r.d.k.a.n'), hasLength(1));
      expect(_texts('a b c d e f'), isEmpty);
    });

    test('R4 near-misses inside longer words do not hit', () {
      expect(
        _texts('azorblat zorblats quxx qux3 qux2x bluewugs fnordx'),
        isEmpty,
      );
      expect(_texts('zorbla blue pug SobatBebek'), isEmpty);
    });

    test('R4 enclitics and pattern affixes hit', () {
      expect(_texts('zorblatnya quxe difnordkan fnordlah'), hasLength(4));
    });

    test('R4 doubled-word shorthand hits', () {
      expect(_texts('zorblat2 qux2an fnord2nya'), hasLength(3));
    });

    test('R4 words split by a hyphen at a line break are joined', () {
      expect(_texts('x zor-\nblat y'), ['zor-\nblat']);
      expect(_texts('zor\u2010 \r\n  blat'), hasLength(1));
      // A real hyphen at a line break still separates two words.
      expect(_texts('qux-\nqux'), ['qux', 'qux']);
      expect(_texts('zor\nblat'), isEmpty);
    });

    test('R4 ligatures are expanded', () {
      expect(_texts('\uFB01ffo \uFB06ub'), ['\uFB01ffo', '\uFB06ub']);
      expect(_texts('f\uFB00'), isEmpty);
    });

    test('R4 case, diacritics, invisible and full-width characters', () {
      expect(_texts('ZorBlat'), ['ZorBlat']);
      expect(_texts('zórblàt'), ['zórblàt']);
      // Decomposed accent and zero-width space; the span covers them.
      expect(_texts('x zo\u0301r\u200Bblat y'), ['zo\u0301r\u200Bblat']);
      expect(_texts('ｚｏｒｂｌａｔ'), ['ｚｏｒｂｌａｔ']);
    });

    test('R4 offsets stay right after characters outside the BMP', () {
      final match = _fake.find('🦆🦆 qux').single;
      expect((match.start, match.end), (5, 8));
    });

    test('R4 letter-by-letter spelling hits', () {
      expect(_texts('z o r b l a t'), hasLength(1));
      expect(_texts('z.o.r.b.l.a.t'), hasLength(1));
    });

    test('R4 number and unit, joined or spaced', () {
      for (final text in ['10zz', '10 zz', '2,5zz', 'x 7  ZZ.']) {
        expect(_fake.isBlocked(text), isTrue, reason: text);
      }
      expect(_fake.isBlocked('zz 10 zzz 10zzq a1zz'), isFalse);
    });

    test('R4 unit per volume, with or without numbers', () {
      for (final text in [
        'zz per vat',
        '10zz/vat',
        '10 zz / 2 vat',
        'spoonbig per 1vat',
      ]) {
        expect(_fake.isBlocked(text), isTrue, reason: text);
      }
      expect(_fake.isBlocked('spoon big per bird'), isFalse);
    });

    test('R4 several connectors and unit per animal', () {
      expect(_texts('3 zz / per vat'), ['3 zz / per vat']);
      expect(_texts('3 yy per gnu'), ['3 yy per gnu']);
      expect(_texts('yy per 2 gnu'), ['yy per 2 gnu']);
      expect(_texts('3 spoon big per gnu'), isEmpty);
    });

    test('R4 an empty list is rejected', () {
      expect(
        () => Blocklist.fromJson({'terms': <String, dynamic>{}}),
        throwsFormatException,
      );
    });
  });

  group('R4 real list', () {
    final root = Directory.current.path;
    final json = jsonDecode(
      File('$root/$blocklistPath').readAsStringSync(),
    ) as Map<String, dynamic>;
    final list = loadBlocklist(root);
    final terms = (json['terms'] as Map<String, dynamic>).values
        .expand((v) => (v as List).cast<String>())
        .toList();
    final examples = (json['patterns'] as List)
        .expand((p) => ((p as Map)['examples'] as List).cast<String>())
        .toList();
    final units = json['quantities'] as Map<String, dynamic>;
    List<String> unit(String key) => (units[key] as List).cast<String>();

    test('R4 every term and pattern example hits in a sentence', () {
      for (final word in [...terms, ...examples]) {
        for (final text in ['itik $word pagi', '${word.toUpperCase()}.']) {
          expect(list.isBlocked(text), isTrue, reason: text);
        }
      }
    });

    test('R4 every dose unit hits after a number and per volume', () {
      for (final u in unit('after_number')) {
        expect(list.isBlocked('10$u'), isTrue, reason: u);
        expect(list.isBlocked('2,5 $u'), isTrue, reason: u);
      }
      for (final u in unit('per_volume')) {
        for (final per in unit('per')) {
          final text = '3 $u $per ${unit('volume').last}';
          expect(list.isBlocked(text), isTrue, reason: text);
        }
      }
    });

    test('R4 every count and mass unit hits per animal', () {
      for (final u in unit('per_animal')) {
        for (final each in unit('each')) {
          for (final animal in unit('animal')) {
            final text = '$u $each $animal';
            expect(list.isBlocked(text), isTrue, reason: text);
          }
        }
      }
    });

    test('R4 ordinary farm wording does not hit', () {
      for (final text in [
        'SobatBebek, sobat peternak, sobat_bebek',
        'pakan 160 gram per ekor per hari',
        'produksi 80 butir dari 100 ekor',
        'tambah itik, takaran pakan, air minum 20 liter',
        'umur 30 minggu, suhu 33 derajat',
        'Color(0xFF2E7D32), padding: 16',
        'pakan 160 gram/ekor, 2 kg per ekor, 1 butir per ekor',
        'kecilin kandang, dikecilin, silinder, cilik',
        'komisine, emisine, permisine, komisinya, misinformation',
        'recycling, siklus bertelur, dosen, dosa',
        'mineral sulfat, sulfate, sulfates, sulfatnya, sulfur',
        'tambah, tambahan, tambahi, ditambah, nambah',
        'tetes tebu, daya imun, medical, tombol',
        'masukkan pakan ke dalam gudang, dicampur dedak',
      ]) {
        expect(list.find(text), isEmpty, reason: text);
      }
    });

    test('R4 the current tree is clean', () {
      expect(scanTree(root, list), isEmpty);
    });

    test('R1 R4 the scan reads action templates filled in', () {
      final temp = Directory.systemTemp.createTempSync('blocklist_actions');
      addTearDown(() => temp.deleteSync(recursive: true));
      for (final dir in scannedDirs) {
        Directory('${temp.path}/$dir').createSync();
      }
      // A unit that is only blocked next to a number.
      final bare = unit('after_number').firstWhere((u) => !list.isBlocked(u));
      final text = 'ok\n{{n:live}} $bare\n';
      for (final name in ['actions_v9.json', 'other.json']) {
        File('${temp.path}/assets/params/$name')
          ..createSync(recursive: true)
          ..writeAsStringSync(text);
      }
      expect(scanTree(temp.path, list), [
        startsWith('assets/params/actions_v9.json:2:'),
      ]);
    });

    group('scan', () {
      late Directory temp;
      setUp(() {
        temp = Directory.systemTemp.createTempSync('blocklist');
        for (final dir in scannedDirs) {
          Directory('${temp.path}/$dir').createSync();
        }
      });
      tearDown(() => temp.deleteSync(recursive: true));

      void write(String path, String text) => File('${temp.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(text);

      test('R4 reports a planted term with file and line', () {
        write('lib/a/b.dart', "// ok\nconst x = '${terms.first}';\n");
        write('assets/c.arb', '{"x": "a\\n${terms.last}"}');
        expect(scanTree(temp.path, list), [
          startsWith('assets/c.arb:1:'),
          startsWith('lib/a/b.dart:2:'),
        ]);
      });

      test('R4 allowed snippets are narrow', () {
        for (final entry in allowedSnippets.entries) {
          write(entry.key, '  ${entry.value.single}\n');
        }
        write('lib/uses.dart', '${allowedInDart.single};\n');
        expect(scanTree(temp.path, list), isEmpty);

        // The same snippet elsewhere, or next to another word, still hits.
        write('assets/uses.json', allowedInDart.single);
        final expected = {'assets/uses.json'};
        for (final (i, entry) in allowedSnippets.entries.indexed) {
          final snippet = entry.value.single;
          write('lib/other$i.dart', '$snippet\n');
          write(entry.key, '$snippet ${terms.first}\n');
          expected.addAll(['lib/other$i.dart', entry.key]);
        }
        final files = scanTree(temp.path, list).map((h) => h.split(':').first);
        expect(files.toSet(), expected);
      });

      test('R4 binary and malformed files do not crash the scan', () {
        File('${temp.path}/assets/x.png').writeAsBytesSync([0, 255, 254, 10]);
        File('${temp.path}/lib/y.bin').writeAsBytesSync([0, 255, 192, 128]);
        expect(scanTree(temp.path, list), isEmpty);
      });

      test('R4 a missing folder fails instead of passing', () {
        expect(
          () => scanTree('${temp.path}/nowhere', list),
          throwsA(isA<FileSystemException>()),
        );
      });
    });
  });

  test('O-05 R4 wording of the farmer: plain characters only', () {
    final list = diskBlocklist();
    for (final text in [
      'pakan sore saja',
      'baris satu\nbaris dua',
      '‘sore’ “saja” – dulu — ya…',
      'a' * maxReasonLength,
    ]) {
      expect(reasonFits(text, list), isTrue, reason: text);
    }
    for (final text in [
      'sore sajа', // Cyrillic
      'sore sajá',
      'sore\tsaja',
      'sore \u{1F600}',
      'sore Ⅰ',
      'sore Ⓐ',
      'a' * (maxReasonLength + 1),
      'beri ${blockedWord()}',
    ]) {
      expect(reasonFits(text, list), isFalse, reason: text);
    }
  });

  test('R4 Roman numeral and enclosed letters are foreign', () {
    for (final char in [
      'Ⅰ',
      'ⅿ',
      'ↈ',
      '①',
      'Ⓐ',
      '⓿',
      '\u{1F110}',
      '\u{1F130}',
      '\u{1F1FF}',
    ]) {
      expect(Blocklist.hasForeignCharacter('Kandang $char'), isTrue);
    }
    expect(Blocklist.hasForeignCharacter('Kandang II (2) →'), isFalse);
  });
}
