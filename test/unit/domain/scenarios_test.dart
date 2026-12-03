// K1 scenario format, ranking and sensitivity check (T2-02).
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/scenarios.dart';

Map<String, Object> _v(num p) => {'p': p, 'source': 'test fixture'};

/// Only C1 and C2 link to E1.
Map<String, dynamic> _network() => {
  'network': <String, dynamic>{
    'age_bands': {
      'mid_from_week': 40,
      'old_from_week': 80,
      'source': 'test fixture',
    },
    'priors': {'c1': _v(0.2), 'c2': _v(0.2), 'c3': _v(0.01), 'c4': _v(0.01)},
    'c5_prior_by_age': {
      'young': _v(0.01),
      'mid': _v(0.01),
      'old': _v(0.01),
      'unknown': _v(0.01),
    },
    'leaks': <String, dynamic>{
      for (final e in EvidenceId.values) e.code: _v(0.1),
    },
    'links': <String, dynamic>{
      'c1': <String, dynamic>{'e1': _v(0.55)},
      'c2': <String, dynamic>{'e1': _v(0.5)},
      'c3': <String, dynamic>{},
      'c4': <String, dynamic>{},
      'c5': <String, dynamic>{},
    },
  },
};

Map<String, dynamic> _scenario() => {
  'id': 'x',
  'review': 'draft',
  'note': 'fixture',
  'evidence': <String, dynamic>{'E1': 1, 'E7': 0},
  'age_band': null,
  'expect_top_cause': 'C2',
  'expect_actions_include': ['A3'],
  'expect_referral': false,
};

void main() {
  test('K1 a scenario reads 1, 0 and leaves the rest unobserved', () {
    final s = parseScenario(_scenario());
    expect(s.observed, {EvidenceId.e1: true, EvidenceId.e7: false});
    expect(s.age, isNull);
    expect(s.expected, Cause.c2);
    expect(s.confirmed, isFalse);
  });

  test('K1 a malformed scenario is rejected', () {
    final bad = <String, Object?>{
      'evidence': {'E10': 1},
      'age_band': 'ancient',
      'expect_top_cause': 'C6',
      'expect_actions_include': ['A7'],
      'expect_referral': 'no',
      'review': 'maybe',
      'extra': 1,
    };
    for (final MapEntry(:key, :value) in bad.entries) {
      expect(
        () => parseScenario({..._scenario(), key: value}),
        throwsFormatException,
        reason: key,
      );
    }
    expect(
      () => parseScenario({
        ..._scenario(),
        'evidence': {'E1': null},
      }),
      throwsFormatException,
    );
    expect(
      () => parseScenario(_scenario()..remove('age_band')),
      throwsFormatException,
    );
  });

  // With equal priors the cause with the larger link to the only abnormal sign
  // is on top: C1 (.55) over C2 (.5). Only moving one of those two by .1 can
  // pass the other: C1 down to .45, or C2 up to .6.
  test('K1 sensitivity lists exactly the link moves that flip the top', () {
    final json = _network();
    final s = parseScenario(_scenario());
    expect(expectedRank(BnParams.fromJson(json), s), 2);
    expect(
      [
        for (final f in sensitivityFlips(json, [s]))
          (f.cause, f.evidence, f.delta, f.from, f.to),
      ],
      [
        (Cause.c1, EvidenceId.e1, -0.1, Cause.c1, Cause.c2),
        (Cause.c2, EvidenceId.e1, 0.1, Cause.c1, Cause.c2),
      ],
    );
    expect(json, _network(), reason: 'the input is not changed');
  });
}
