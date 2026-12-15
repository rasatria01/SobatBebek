// P-07 (D-5) the import scan sees a blocked term through anything put between
// its letters. The terms are read from the shipped list at run time; none is
// written here.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';

void main() {
  final raw = jsonDecode(
    File('assets/params/blocklist_v2.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final list = Blocklist.fromJson(raw);
  final terms = {
    for (final e in (raw['terms'] as Map<String, dynamic>).entries)
      e.key: (e.value as List).cast<String>(),
  };
  // One long and one short term of the list.
  final long = terms.values
      .expand((t) => t)
      .firstWhere((w) => w.length >= 8 && !w.contains(' ') && w.contains('l'));
  final short = terms.values
      .expand((t) => t)
      .firstWhere((w) => w.length == 4 && !w.contains(' '));

  // A short term is caught when every letter is parted, a long one when any is.
  Map<String, String> variants(String t, {required bool every}) {
    final mid = t.length ~/ 2;
    String joined(String sep) => t.split('').join(sep);
    String cut(String sep) =>
        every ? joined(sep) : '${t.substring(0, mid)}$sep${t.substring(mid)}';
    return {
      'double space': joined('  '),
      'nbsp': joined(' '),
      'tab': joined('\t'),
      'newline': joined('\n'),
      'hyphen and space': cut('- '),
      'middle dot': cut('·'),
      'apostrophe': cut("'"),
      'slash': cut('/'),
      'replacement character': cut('�'),
      'doubled letter': '${t.substring(0, mid)}${t[mid]}${t.substring(mid)}',
      'upper case': t.toUpperCase(),
      'plain': t,
    };
  }

  for (final (name, term) in [('long', long), ('short', short)]) {
    for (final MapEntry(:key, :value) in variants(
      term,
      every: name == 'short',
    ).entries) {
      test('P-07 D-5 a $name term, $key, is refused at import', () {
        final text =
            'Panduan itik. Berikan $value pada air minum. Kandang '
            'dijaga bersih dan kering setiap hari.';
        expect(list.refusesImported(text), isTrue);
      });
    }
  }

  test(
    'P-07 D-5 a digit for a letter, or a capital I for an l, is refused',
    () {
      const digits = {'o': '0', 'i': '1', 'e': '3', 'a': '4'};
      final i = long.split('').indexWhere(digits.containsKey);
      expect(
        list.refusesImported(
          'Berikan ${long.replaceRange(i, i + 1, digits[long[i]]!)} sekarang.',
        ),
        isTrue,
      );
      expect(
        list.refusesImported(
          'Berikan ${long.replaceFirst('l', 'I')} sekarang.',
        ),
        isTrue,
      );
    },
  );

  test('P-07 D-5 ordinary prose is not refused', () {
    const prose =
        'Alas kandang dijaga kering memakai sekam padi. Pakan disimpan di '
        'tempat kering, jauh dari lantai becek. Itik diberi minum bersih '
        'setiap pagi dan sore, dan telur diambil dua kali sehari - pagi dan '
        'siang. Catat jumlah telur, pakan dan itik mati setiap hari.';
    expect(list.refusesImported(prose), isFalse);
  });

  test('P-07 D-5 a long run of one letter is scanned at once', () {
    final watch = Stopwatch()..start();
    list.refusesImported('${long.substring(0, 4)}${'l' * 20000}x');
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}
