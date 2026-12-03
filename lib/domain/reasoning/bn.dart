// K1 Bayesian network (K-01): five binary causes, nine binary evidence nodes,
// noisy-OR links with leaks, exact inference over the 2^5 cause combinations.
// The "network" section of bn_v*.json holds the structure and every number.
//
//   P(e_j = 1 | c) = 1 - (1 - leak_j) * prod over present causes (1 - p_ij)
//   P(c | e)       ∝ prod_i P(c_i) * prod over observed j of P(e_j | c)
//
// Unobserved evidence has no factor, which is the same as marginalising it.
// The age band is an observed parent of C5 only.

import '../evidence/evidence.dart';
import '../record_types.dart';

enum Cause implements Coded {
  c1('c1'), // feed too little or unsuitable
  c2('c2'), // sudden feed change
  c3('c3'), // environmental stress
  c4('c4'), // illness
  c5('c5'); // natural decline with age

  const Cause(this.code);

  @override
  final String code;
}

/// E1-E9, in the order of [EvidenceSet].
enum EvidenceId implements Coded {
  e1('e1'),
  e2('e2'),
  e3('e3'),
  e4('e4'),
  e5('e5'),
  e6('e6'),
  e7('e7'),
  e8('e8'),
  e9('e9');

  const EvidenceId(this.code);

  @override
  final String code;
}

enum AgeBand implements Coded {
  young('young'),
  mid('mid'),
  old('old');

  const AgeBand(this.code);

  @override
  final String code;
}

/// Observed evidence only: true abnormal, false normal. Unobserved has no key.
typedef Observations = Map<EvidenceId, bool>;

/// [causes] holds P(C_i = 1 | e) for every cause; they need not sum to 1.
/// [pEvidence] is P(e), so P(e_j = v | e) is pEvidence with e_j added, divided
/// by pEvidence without it (what value of information weighs by).
typedef BnPosterior = ({Map<Cause, double> causes, double pEvidence});

Observations observationsOf(EvidenceSet s) => {
  EvidenceId.e1: ?s.e1.abnormal,
  EvidenceId.e2: ?s.e2.abnormal,
  EvidenceId.e3: ?s.e3.abnormal,
  EvidenceId.e4: ?s.e4.abnormal,
  EvidenceId.e5: ?s.e5.abnormal,
  EvidenceId.e6: ?s.e6.abnormal,
  EvidenceId.e7: ?s.e7.abnormal,
  EvidenceId.e8: ?s.e8.abnormal,
  EvidenceId.e9: ?s.e9.abnormal,
};

/// A null [age] (age unknown) takes its own prior for C5.
BnPosterior inferCauses(BnParams params, Observations observed, AgeBand? age) {
  final priors = [
    for (final c in Cause.values)
      c == Cause.c5 ? params.agePrior(age) : params.priors[c]!,
  ];
  final present = List.filled(Cause.values.length, 0.0);
  var total = 0.0;
  for (var mask = 0; mask < 1 << Cause.values.length; mask++) {
    var joint = 1.0;
    for (var i = 0; i < priors.length; i++) {
      joint *= mask & (1 << i) != 0 ? priors[i] : 1 - priors[i];
    }
    for (final MapEntry(key: e, value: abnormal) in observed.entries) {
      var normal = 1 - params.leaks[e]!;
      for (final c in Cause.values) {
        if (mask & (1 << c.index) != 0) {
          normal *= 1 - (params.links[c]![e] ?? 0);
        }
      }
      joint *= abnormal ? 1 - normal : normal;
    }
    total += joint;
    for (var i = 0; i < present.length; i++) {
      if (mask & (1 << i) != 0) present[i] += joint;
    }
  }
  // total > 0: every parameter is held away from 0 and 1.
  return (
    causes: {for (final c in Cause.values) c: present[c.index] / total},
    pEvidence: total,
  );
}

/// What each observed evidence item did: for every cause, the posterior with
/// all evidence minus the posterior with that item left out.
Map<EvidenceId, Map<Cause, double>> evidenceContributions(
  BnParams params,
  Observations observed,
  AgeBand? age,
) {
  final all = inferCauses(params, observed, age).causes;
  return {
    for (final e in observed.keys)
      e: () {
        final without = inferCauses(
          params,
          {...observed}..remove(e),
          age,
        ).causes;
        return {for (final c in Cause.values) c: all[c]! - without[c]!};
      }(),
  };
}

// A probability of 0 or 1 could make observed evidence impossible, and a
// posterior of 0/0.
const _minP = 0.001, _maxP = 0.999;

class BnParams {
  const BnParams._({
    required this.priors,
    required this.c5Priors,
    required this.leaks,
    required this.links,
    required this.midFromWeek,
    required this.oldFromWeek,
  });

  /// Throws FormatException unless every prior and leak is there, every number
  /// is {"p": 0.001..0.999, "source": text} and no key is unknown.
  factory BnParams.fromJson(Map<String, dynamic> json) {
    if (json['network']
        case {
          'age_bands': {
            'mid_from_week': final int mid,
            'old_from_week': final int old,
            'source': final String bandSource,
          },
          'priors': final Map<String, dynamic> priors,
          'c5_prior_by_age': final Map<String, dynamic> byAge,
          'leaks': final Map<String, dynamic> leaks,
          'links': final Map<String, dynamic> links,
        }
        when mid >= 1 && old > mid && bandSource.trim().isNotEmpty) {
      _onlyKeys(priors, [
        for (final c in Cause.values)
          if (c != Cause.c5) c.code,
      ], 'priors');
      _onlyKeys(byAge, [
        for (final b in AgeBand.values) b.code,
        'unknown',
      ], 'c5_prior_by_age');
      _onlyKeys(leaks, [for (final e in EvidenceId.values) e.code], 'leaks');
      _onlyKeys(links, [for (final c in Cause.values) c.code], 'links');
      final c5 = {
        for (final b in <AgeBand?>[...AgeBand.values, null])
          b: _p(byAge[b?.code ?? 'unknown'], 'c5_prior_by_age'),
      };
      if (c5[AgeBand.young]! > c5[AgeBand.mid]! ||
          c5[AgeBand.mid]! > c5[AgeBand.old]!) {
        throw const FormatException('bn: the C5 prior must not fall with age');
      }
      return BnParams._(
        priors: {
          for (final c in Cause.values)
            if (c != Cause.c5) c: _p(priors[c.code], 'priors.${c.code}'),
        },
        c5Priors: c5,
        leaks: {
          for (final e in EvidenceId.values)
            e: _p(leaks[e.code], 'leaks.${e.code}'),
        },
        links: {for (final c in Cause.values) c: _linksOf(links[c.code], c)},
        midFromWeek: mid,
        oldFromWeek: old,
      );
    }
    throw const FormatException(
      'bn: the network section is missing, mistyped or out of range',
    );
  }

  /// P(C1)..P(C4).
  final Map<Cause, double> priors;

  /// P(C5) by age band; the null key is for an unknown age.
  final Map<AgeBand?, double> c5Priors;

  /// P(E_j abnormal) with none of the causes.
  final Map<EvidenceId, double> leaks;

  /// p_ij: the structure is which pairs are here.
  final Map<Cause, Map<EvidenceId, double>> links;

  /// First completed week of the mid and of the old band.
  final int midFromWeek;
  final int oldFromWeek;

  double agePrior(AgeBand? age) => c5Priors[age]!;

  /// Null when the age is unknown.
  AgeBand? ageBandOf(int? ageWk) => ageWk == null
      ? null
      : ageWk >= oldFromWeek
      ? AgeBand.old
      : ageWk >= midFromWeek
      ? AgeBand.mid
      : AgeBand.young;
}

Map<EvidenceId, double> _linksOf(Object? json, Cause cause) {
  final where = 'links.${cause.code}';
  if (json is! Map<String, dynamic>) {
    throw FormatException('bn: $where is not an object');
  }
  _onlyKeys(json, [for (final e in EvidenceId.values) e.code], where);
  return {
    for (final e in EvidenceId.values)
      if (json.containsKey(e.code)) e: _p(json[e.code], '$where.${e.code}'),
  };
}

double _p(Object? value, String where) {
  if (value case {'p': final num p, 'source': final String source}
      when p >= _minP && p <= _maxP && source.trim().isNotEmpty) {
    return p.toDouble();
  }
  throw FormatException(
    'bn: $where needs "p" in $_minP..$_maxP and a "source"',
  );
}

void _onlyKeys(Map<String, dynamic> json, List<String> known, String where) {
  for (final key in json.keys) {
    if (!known.contains(key)) {
      throw FormatException('bn: unknown key $where.$key');
    }
  }
}
