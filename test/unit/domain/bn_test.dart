// K1 Bayesian network (K-01).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/params/param_content.dart';
import 'package:sobat_bebek/domain/evidence/evidence.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/record_types.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> _shipped() => _json('assets/params/bn_v2.json');

Map<String, Object> _v(num p) => {'p': p, 'source': 'test fixture'};

/// Only C1, C2 and C5 have links, so the others stay at their priors and each
/// fixture below is a sum over the combinations of the causes it names.
BnParams _fixture() => BnParams.fromJson({
  'network': {
    'age_bands': {
      'mid_from_week': 40,
      'old_from_week': 80,
      'source': 'test fixture',
    },
    'priors': {'c1': _v(0.2), 'c2': _v(0.1), 'c3': _v(0.3), 'c4': _v(0.1)},
    'c5_prior_by_age': {
      'young': _v(0.05),
      'mid': _v(0.2),
      'old': _v(0.4),
      'unknown': _v(0.25),
    },
    'leaks': {
      for (final e in EvidenceId.values) e.code: _v(0.05),
      'e1': _v(0.1),
      'e3': _v(0.1),
    },
    'links': {
      'c1': {'e1': _v(0.8)},
      'c2': {'e1': _v(0.5), 'e9': _v(0.9)},
      'c3': <String, Object>{},
      'c4': <String, Object>{},
      'c5': {'e3': _v(0.5)},
    },
  },
});

void main() {
  final params = _fixture();

  group('K1 hand-computed two-cause fixtures', () {
    // Priors of (C1, C2): 00 .8*.9 = .72   10 .2*.9 = .18
    //                     01 .8*.1 = .08   11 .2*.1 = .02
    // P(E1=1 | C1, C2):   00 leak = .1     10 1-.9*.2 = .82
    //                     01 1-.9*.5 = .55 11 1-.9*.2*.5 = .91
    // Joint with E1=1:    00 .072   10 .1476   01 .044   11 .0182
    // P(E1=1) = .2818
    test('K1 one abnormal sign with two possible causes', () {
      final r = inferCauses(params, {EvidenceId.e1: true}, AgeBand.mid);
      expect(r.pEvidence, closeTo(0.2818, 1e-12));
      // C1: (.1476 + .0182) / .2818
      expect(r.causes[Cause.c1], closeTo(0.1658 / 0.2818, 1e-12));
      // C2: (.044 + .0182) / .2818
      expect(r.causes[Cause.c2], closeTo(0.0622 / 0.2818, 1e-12));
      // Not linked to E1: their priors.
      expect(r.causes[Cause.c3], closeTo(0.3, 1e-12));
      expect(r.causes[Cause.c4], closeTo(0.1, 1e-12));
      expect(r.causes[Cause.c5], closeTo(0.2, 1e-12));
    });

    // E9 links to C2 only, leak .05: P(E9=0 | C2=0) = .95,
    // P(E9=0 | C2=1) = .95*.1 = .095.
    // Joint: 00 .072*.95 = .0684     10 .1476*.95 = .14022
    //        01 .044*.095 = .00418   11 .0182*.095 = .001729
    // P(E1=1, E9=0) = .214529
    test('K1 a normal sign explains one cause away', () {
      final r = inferCauses(params, {
        EvidenceId.e1: true,
        EvidenceId.e9: false,
      }, AgeBand.mid);
      expect(r.pEvidence, closeTo(0.214529, 1e-12));
      // C1: (.14022 + .001729) / .214529
      expect(r.causes[Cause.c1], closeTo(0.141949 / 0.214529, 1e-12));
      // C2: (.00418 + .001729) / .214529
      expect(r.causes[Cause.c2], closeTo(0.005909 / 0.214529, 1e-12));
    });

    test('K1 contribution is the posterior with minus without the item', () {
      final c = evidenceContributions(params, {
        EvidenceId.e1: true,
        EvidenceId.e9: false,
      }, AgeBand.mid);
      expect(c.keys, {EvidenceId.e1, EvidenceId.e9});
      // E9: with both, minus E1 alone (first fixture).
      expect(
        c[EvidenceId.e9]![Cause.c2],
        closeTo(0.005909 / 0.214529 - 0.0622 / 0.2818, 1e-12),
      );
      // E1: with both, minus E9=0 alone, which says nothing of C1: .2.
      expect(
        c[EvidenceId.e1]![Cause.c1],
        closeTo(0.141949 / 0.214529 - 0.2, 1e-12),
      );
      expect(c[EvidenceId.e9]![Cause.c3], closeTo(0, 1e-12));
    });
  });

  group('K1 unobserved evidence', () {
    test('K1 with nothing observed every cause is at its prior', () {
      final r = inferCauses(params, {}, AgeBand.old);
      expect(r.pEvidence, closeTo(1, 1e-12));
      expect(r.causes[Cause.c1], closeTo(0.2, 1e-12));
      expect(r.causes[Cause.c2], closeTo(0.1, 1e-12));
      expect(r.causes[Cause.c5], closeTo(0.4, 1e-12));
    });

    test('K1 leaving a sign out equals summing over both its values', () {
      const base = {EvidenceId.e1: true};
      final without = inferCauses(params, base, null);
      final yes = inferCauses(params, {...base, EvidenceId.e9: true}, null);
      final no = inferCauses(params, {...base, EvidenceId.e9: false}, null);
      expect(yes.pEvidence + no.pEvidence, closeTo(without.pEvidence, 1e-12));
      for (final c in Cause.values) {
        expect(
          (yes.causes[c]! * yes.pEvidence + no.causes[c]! * no.pEvidence) /
              without.pEvidence,
          closeTo(without.causes[c]!, 1e-12),
        );
      }
      expect(no.causes[Cause.c2], lessThan(without.causes[Cause.c2]!));
    });

    test('K1 a null in P1 evidence is left out, not read as normal', () {
      const u = unobservedEvidence;
      expect(
        observationsOf((
          e1: (abnormal: true, inputs: {}),
          e2: u,
          e3: u,
          e4: u,
          e5: u,
          e6: u,
          e7: u,
          e8: u,
          e9: (abnormal: false, inputs: {}),
        )),
        {EvidenceId.e1: true, EvidenceId.e9: false},
      );
    });
  });

  group('K1 age band', () {
    // E3 links to C5 only: P(E3=1 | C5=0) = .1, P(E3=1 | C5=1) = 1-.9*.5 = .55.
    // young   .05*.55 / (.05*.55 + .95*.1) = .0275 / .1225
    // old     .4*.55  / (.4*.55 + .6*.1)   = .22 / .28
    // unknown .25*.55 / (.25*.55 + .75*.1) = .1375 / .2125
    test('K1 the age band sets the prior of C5 only', () {
      const e = {EvidenceId.e3: true};
      final young = inferCauses(params, e, AgeBand.young).causes;
      final old = inferCauses(params, e, AgeBand.old).causes;
      expect(young[Cause.c5], closeTo(0.0275 / 0.1225, 1e-12));
      expect(old[Cause.c5], closeTo(0.22 / 0.28, 1e-12));
      expect(
        inferCauses(params, e, null).causes[Cause.c5],
        closeTo(0.1375 / 0.2125, 1e-12),
      );
      for (final c in Cause.values.where((c) => c != Cause.c5)) {
        expect(old[c], closeTo(young[c]!, 1e-12));
      }
    });

    test('K1 age bands start at their first week; no age gives no band', () {
      expect(params.ageBandOf(39), AgeBand.young);
      expect(params.ageBandOf(40), AgeBand.mid);
      expect(params.ageBandOf(79), AgeBand.mid);
      expect(params.ageBandOf(80), AgeBand.old);
      expect(params.ageBandOf(null), isNull);
    });
  });

  group('K1 parameters', () {
    test('K1 the shipped structure is the one in the system design', () {
      final shipped = BnParams.fromJson(_shipped());
      expect(
        {
          for (final MapEntry(key: c, value: l) in shipped.links.entries)
            c.code: l.keys.map((e) => e.code).join(' '),
        },
        {
          'c1': 'e1 e2 e3 e4',
          'c2': 'e1 e2 e4 e9',
          'c3': 'e1 e2 e4 e6',
          'c4': 'e1 e2 e4 e5 e7 e8',
          'c5': 'e1 e3',
        },
      );
    });

    test('K1 every shipped network number is marked as a placeholder', () {
      var seen = 0;
      void walk(Object? node) {
        if (node is! Map) return;
        if (node.containsKey('p') || node.containsKey('mid_from_week')) {
          expect(node['source'], contains('PLACEHOLDER'), reason: '$node');
          seen++;
        }
        node.values.forEach(walk);
      }

      walk(_shipped()['network']);
      expect(seen, 1 + 4 + 4 + 9 + 20);
    });

    test('K1 version 2 keeps the P1 evidence rules of version 1', () {
      expect(
        _shipped()['evidence'],
        _json('assets/params/bn_v1.json')['evidence'],
      );
    });

    test('K1 only version 1 may lack the network', () {
      final v1 = _json('assets/params/bn_v1.json');
      expect(
        (parseParams(ParamKind.bn, 1, jsonEncode(v1)) as BnContent).network,
        isNull,
      );
      expect(
        () => parseParams(ParamKind.bn, 2, jsonEncode({...v1, 'version': 2})),
        throwsFormatException,
      );
    });

    test('K1 rejects a malformed value', () {
      final bad = <String, void Function(Map<String, dynamic>)>{
        'p of 0': (n) => n['leaks']['e1']['p'] = 0,
        'p of 1': (n) => n['links']['c1']['e1']['p'] = 1,
        'p above 1': (n) => n['priors']['c1']['p'] = 1.5,
        'p as text': (n) => n['priors']['c1']['p'] = '0.2',
        'no source': (n) => (n['priors']['c2'] as Map).remove('source'),
        'blank source': (n) => n['leaks']['e2']['source'] = ' ',
        'bare number': (n) => n['leaks']['e2'] = 0.1,
        'missing prior': (n) => (n['priors'] as Map).remove('c4'),
        'missing leak': (n) => (n['leaks'] as Map).remove('e8'),
        'missing cause links': (n) => (n['links'] as Map).remove('c3'),
        'missing age prior': (n) =>
            (n['c5_prior_by_age'] as Map).remove('unknown'),
        'flat C5 prior': (n) => n['priors']['c5'] = _v(0.1),
        'unknown cause': (n) => n['links']['c6'] = <String, dynamic>{},
        'unknown evidence': (n) => n['links']['c1']['e10'] = _v(0.5),
        'C5 prior falling with age': (n) =>
            n['c5_prior_by_age']['old']['p'] = 0.01,
        'bands out of order': (n) => n['age_bands']['old_from_week'] = 40,
        'week not whole': (n) => n['age_bands']['mid_from_week'] = 40.5,
      };
      for (final MapEntry(key: reason, value: breakIt) in bad.entries) {
        final json = _shipped();
        breakIt(json['network'] as Map<String, dynamic>);
        expect(
          () => BnParams.fromJson(json),
          throwsFormatException,
          reason: reason,
        );
      }
      expect(() => BnParams.fromJson({}), throwsFormatException);
    });
  });

  test('K1 benchmark: 100 cases with value of information take under 1 s', () {
    final shipped = BnParams.fromJson(_shipped());
    // Worst case: all nine observed, so every combination has nine factors.
    final all = {for (final e in EvidenceId.values) e: e.index.isEven};
    final watch = Stopwatch()..start();
    // 100 rounds, each of: the posterior, the contributions, and both answers
    // to every possible question. The target is 100 ms for one case; this
    // holds 100 of them to ten times that.
    for (var round = 0; round < 100; round++) {
      inferCauses(shipped, all, AgeBand.mid);
      evidenceContributions(shipped, all, AgeBand.mid);
      for (final e in EvidenceId.values) {
        for (final v in [true, false]) {
          inferCauses(shipped, {...all, e: v}, AgeBand.mid);
        }
      }
    }
    watch.stop();
    // ignore: avoid_print
    print('K1: 100 rounds in ${watch.elapsedMicroseconds} us');
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
