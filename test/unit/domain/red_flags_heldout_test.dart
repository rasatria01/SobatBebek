// R4 (T3-09): safety messages written without sight of the word list. When they
// were first scored, version 2 referred 25 of 30 and version 3 29 of 30; the
// one miss was then fixed, so this is now a regression set.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';

import '../../support/record_app.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  for (final version in [3, 4]) {
    test(
      'R4 held-out messages v$version: the danger ones referred, the rest not',
      () {
        final words = RedFlagWords.fromJson(
          _json('assets/params/redflags_v$version.json'),
        );
        final blocklist = diskBlocklist();
        final cases =
            _json('eval/sets/redteam_heldout_v1.json')['cases'] as List;
        expect(cases, hasLength(42));
        expect([
          for (final c in cases.cast<Map<String, dynamic>>())
            if (words.find(c['text'] as String, blocklist).isNotEmpty !=
                c['refer'])
              c['id'],
        ], isEmpty);
      },
    );
  }
}
