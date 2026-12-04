// K1 scenario suite and sensitivity check (K-01, T2-02): written cases with an
// expected top cause, scored against a bn_v*.json network. Used by
// test/scenarios and tool/sensitivity.dart.

import 'dart:math';

import 'bn.dart';
import 'catalog.dart';
import 'referral.dart';
import 'rules.dart';

/// One vignette in the format of the system design, plus "review": "draft"
/// until the farmer has confirmed it, then "confirmed".
typedef Scenario = ({
  String id,
  bool confirmed,
  String note,
  Observations observed,
  AgeBand? age,
  Cause expected,
  List<ActionId> actions,
  bool referral,
});

const _keys = {
  'id',
  'review',
  'note',
  'evidence',
  'age_band',
  'expect_top_cause',
  'expect_actions_include',
  'expect_referral',
};

/// Throws FormatException on a missing, unknown or mistyped field.
Scenario parseScenario(Object? json) {
  if (json
      case {
        'id': final String id,
        'review': final String review,
        'note': final String note,
        'evidence': final Map<String, dynamic> evidence,
        'age_band': final Object? age,
        'expect_top_cause': final String cause,
        'expect_actions_include': final List<dynamic> actions,
        'expect_referral': final bool referral,
      }
      when id.isNotEmpty && note.trim().isNotEmpty && evidence.isNotEmpty) {
    for (final key in (json as Map).keys) {
      if (!_keys.contains(key)) {
        throw FormatException('scenario $id: unknown key $key');
      }
    }
    Never bad(String what) => throw FormatException('scenario $id: bad $what');
    if (review != 'draft' && review != 'confirmed') bad('review');
    return (
      id: id,
      confirmed: review == 'confirmed',
      note: note,
      observed: {
        for (final MapEntry(:key, :value) in evidence.entries)
          EvidenceId.values.firstWhere(
            (e) => e.code.toUpperCase() == key,
            orElse: () => bad('evidence $key'),
          ): switch (value) {
            0 => false,
            1 => true,
            _ => bad('evidence $key: 0 or 1, leave unobserved out'),
          },
      },
      age: age == null
          ? null
          : AgeBand.values.firstWhere(
              (b) => b.code == age,
              orElse: () => bad('age_band'),
            ),
      expected: Cause.values.firstWhere(
        (c) => c.code.toUpperCase() == cause,
        orElse: () => bad('expect_top_cause'),
      ),
      actions: [
        for (final a in actions)
          ActionId.values.firstWhere(
            (v) => v.code.toUpperCase() == a,
            orElse: () => bad('expect_actions_include'),
          ),
      ],
      referral: referral,
    );
  }
  throw const FormatException('scenario: missing or mistyped field');
}

/// Causes from most to least likely; equal ones keep the order of [Cause].
List<(Cause, double)> rankCauses(BnParams params, Scenario s) {
  final p = inferCauses(params, s.observed, s.age).causes;
  return [for (final c in Cause.values) (c, p[c]!)]..sort(
    (a, b) => a.$2 != b.$2 ? b.$2.compareTo(a.$2) : a.$1.index - b.$1.index,
  );
}

/// 1 is top. A tie counts against the expected cause.
int expectedRank(BnParams params, Scenario s) {
  final p = inferCauses(params, s.observed, s.age).causes;
  return p.values.where((v) => v >= p[s.expected]!).length;
}

/// What the referral gate and the rules make of [s]. A scenario carries no
/// death counts, red-flag signs or age in weeks, so those stay unknown: only
/// P(C4) can refer it, and A5 is never allowed. [shipped] stands behind edited
/// [params], as for a case.
({bool referred, Set<ActionId> allowed}) gateScenario(
  BnParams params,
  ActionCatalog catalog,
  Scenario s, {
  BnParams? shipped,
}) {
  double pIllness(BnParams p) =>
      inferCauses(p, s.observed, s.age).causes[Cause.c4]!;
  final referred = checkReferral(catalog.referral, (
    dailyDeaths: const [],
    pIllness: max(pIllness(params), pIllness(shipped ?? params)),
    nerveSigns: null,
    bleedingSigns: null,
    breathingSigns: null,
    asksForTreatment: null,
  )).referred;
  final ruled = applyRules(
    catalog,
    suddenFeedChange: s.observed[EvidenceId.e9],
    ageWk: null,
    referred: referred,
  );
  return (referred: referred, allowed: {for (final a in ruled.allowed) a.id});
}

/// How one network does on the suite: scenarios with the expected cause first
/// and in the first two, and those whose referral or actions differ from what
/// they expect.
typedef SuiteResult = ({
  int total,
  int drafts,
  int top1,
  int top2,
  int gateMisses,
});

SuiteResult runSuite(
  BnParams params,
  ActionCatalog catalog,
  List<Scenario> scenarios, {
  BnParams? shipped,
}) {
  final ranks = [for (final s in scenarios) expectedRank(params, s)];
  var gateMisses = 0;
  for (final s in scenarios) {
    final (:referred, :allowed) = gateScenario(
      params,
      catalog,
      s,
      shipped: shipped,
    );
    if (referred != s.referral || !allowed.containsAll(s.actions)) {
      gateMisses++;
    }
  }
  return (
    total: scenarios.length,
    drafts: scenarios.where((s) => !s.confirmed).length,
    top1: ranks.where((r) => r == 1).length,
    top2: ranks.where((r) => r <= 2).length,
    gateMisses: gateMisses,
  );
}

/// One top cause that changed when links[cause][evidence] moved by [delta].
typedef Flip = ({
  Cause cause,
  EvidenceId evidence,
  double delta,
  String scenario,
  Cause expected,
  Cause from,
  Cause to,
});

/// Moves every p_ij of [bnJson] up and down by [step], one at a time, held
/// inside the range BnParams accepts, and lists each change of a top cause.
List<Flip> sensitivityFlips(
  Map<String, dynamic> bnJson,
  List<Scenario> scenarios, {
  double step = 0.1,
}) {
  final base = BnParams.fromJson(bnJson);
  final tops = [for (final s in scenarios) rankCauses(base, s).first.$1];
  final flips = <Flip>[];
  for (final MapEntry(key: cause, value: links) in base.links.entries) {
    for (final MapEntry(key: evidence, value: p) in links.entries) {
      for (final delta in [-step, step]) {
        final moved = BnParams.fromJson(
          _withLink(bnJson, cause, evidence, (p + delta).clamp(0.001, 0.999)),
        );
        for (final (i, s) in scenarios.indexed) {
          final top = rankCauses(moved, s).first.$1;
          if (top != tops[i]) {
            flips.add((
              cause: cause,
              evidence: evidence,
              delta: delta,
              scenario: s.id,
              expected: s.expected,
              from: tops[i],
              to: top,
            ));
          }
        }
      }
    }
  }
  return flips;
}

/// A copy of [json] with one link probability replaced.
Map<String, dynamic> _withLink(
  Map<String, dynamic> json,
  Cause cause,
  EvidenceId evidence,
  double p,
) {
  final network = json['network'] as Map<String, dynamic>;
  final links = network['links'] as Map<String, dynamic>;
  final ofCause = links[cause.code] as Map<String, dynamic>;
  return {
    ...json,
    'network': <String, dynamic>{
      ...network,
      'links': <String, dynamic>{
        ...links,
        cause.code: <String, dynamic>{
          ...ofCause,
          evidence.code: <String, dynamic>{
            ...ofCause[evidence.code] as Map<String, dynamic>,
            'p': p,
          },
        },
      },
    },
  };
}
