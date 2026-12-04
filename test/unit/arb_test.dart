// O-02 (T3-04): a key given twice in the ARB is lost without a word, since the
// later value wins. Read as text: jsonDecode cannot show it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('O-02 the ARB holds no key twice', () {
    final text = File('lib/l10n/app_id.arb').readAsStringSync();
    // Every key of the file itself starts a line, indented by two spaces.
    final keys = [
      for (final m in RegExp(
        r'^  "([^"]+)"\s*:',
        multiLine: true,
      ).allMatches(text))
        m[1]!,
    ];
    final seen = <String>{};
    expect(keys.where((k) => !seen.add(k)), isEmpty);
    expect(seen, (jsonDecode(text) as Map<String, dynamic>).keys.toSet());
  });
}
