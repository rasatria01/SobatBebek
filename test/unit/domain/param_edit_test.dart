// K-03 expert edits (T2-09): what may be changed, and that an edit cannot
// loosen the R4 referral gate.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/domain/curve/curve.dart';
import 'package:sobat_bebek/domain/curve/status.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/orchestrator/daily_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/domain/reasoning/referral.dart';
import 'package:sobat_bebek/domain/reasoning/utility.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../../tool/check_blocklist.dart';
import '../../../tool/scenario_files.dart';

const _bn = ParamKind.bn;
const _utility = ParamKind.utility;
const _limits = ParamKind.thresholds;
const _thresholdsPath = 'assets/params/thresholds_v1.json';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final bn = readJson(bnPath);
  final utility = readJson(utilityPath);
  final limits = readJson(_thresholdsPath);

  test('K-03 only the listed numbers are editable', () {
    expect(editableValues(_bn, bn).keys.map((p) => p.split('.')[1]).toSet(), {
      'priors',
      'c5_prior_by_age',
      'links',
      'leaks',
    });
    expect(editableValues(_utility, utility).keys, hasLength(12));
    expect(editableValues(_bn, bn).keys, hasLength(35));
    expect(editableValues(_limits, limits).keys, [
      'entry.feed_g_min',
      'entry.feed_g_max',
      turunPointsPath,
      turunDropPath,
    ]);
    // R4 and R1 are in the action catalog, the deaths window in the plan.
    for (final kind in [ParamKind.actions, ParamKind.plan]) {
      expect(editableKinds, isNot(contains(kind)));
    }
    for (final (kind, json, path) in [
      (_bn, bn, 'network.age_bands.old_from_week'),
      (_bn, bn, 'evidence.e5_mortality_up.min_deaths'),
      (_utility, utility, 'penalty_rp.a1.c4'),
      (_utility, utility, 'ask.kappa_rp'),
      (_limits, limits, 'curve.ewma_lambda'),
      (_limits, limits, 'curve.waspada_points'),
      (_utility, utility, 'delta_h.a4.c4'),
      (_utility, utility, 'cost_rp.a4'),
      (_bn, bn, 'network.links.c4.e8'),
      (_bn, bn, 'network.leaks.e8'),
      (ParamKind.actions, readJson(actionsPath), 'referral'),
    ]) {
      expect(
        () => editedJson(kind, json, {path: 1}, 1001),
        throwsFormatException,
        reason: path,
      );
    }
  });

  test('K-03 an edit replaces the number, marks it and keeps the rest', () {
    final next = editedJson(_bn, bn, {'network.priors.c1': 0.3}, 1001);
    expect(next['version'], 1001);
    expect(next['network']['priors']['c1'], {'p': 0.3, 'source': editedSource});
    expect(next['network']['priors']['c2'], bn['network']['priors']['c2']);
    expect(next['evidence'], bn['evidence']);
    // The base is not touched.
    expect(bn['network']['priors']['c1']['p'], 0.2);
    checkEdited(_bn, 1001, jsonEncode(next), jsonEncode(bn));
  });

  test('K-03 a version differing in anything else is not an edit', () {
    final base = jsonEncode(bn);
    String changed(void Function(Map<String, dynamic>) change) {
      final json = editedJson(_bn, bn, {'network.priors.c1': 0.3}, 1001);
      change(json);
      return jsonEncode(json);
    }

    for (final (what, text) in [
      (
        'a source',
        changed((j) => j['network']['priors']['c2']['source'] = 'x'),
      ),
      ('a note', changed((j) => j['note'] = 'x')),
      (
        'an evidence limit',
        changed((j) => j['evidence']['e5_mortality_up']['min_deaths'] = 99),
      ),
      ('a new key', changed((j) => j['extra'] = 1)),
      ('a lost link', changed((j) => j['network']['links']['c4'].remove('e7'))),
    ]) {
      expect(
        () => checkEdited(_bn, 1001, text, base),
        throwsFormatException,
        reason: what,
      );
    }
    expect(
      () => editedJson(_bn, bn, const {}, userVersionBase),
      throwsFormatException,
    );
  });

  test('K-03 R4 a version with another A4 gain or cost is not an edit', () {
    for (final change in <void Function(Map<String, dynamic>)>[
      (j) => j['delta_h']['a4']['c4'] = {'v': 0, 'source': editedSource},
      (j) => j['cost_rp']['a4'] = {'v': 900000, 'source': editedSource},
    ]) {
      final json = editedJson(_utility, utility, {'cost_rp.a2': 5000}, 1001);
      checkEdited(_utility, 1001, jsonEncode(json), jsonEncode(utility));
      change(json);
      expect(
        () =>
            checkEdited(_utility, 1001, jsonEncode(json), jsonEncode(utility)),
        throwsFormatException,
      );
    }
  });

  test('K-03 O-01 no editable limit silences a drop after a recovery', () {
    // A drop already alerted, a partial recovery, then a second drop. Pairs of
    // distance below baseline (z) and change from a week earlier.
    const series = [
      (-6.5, -6.0), (-7.0, -1.0), // the first drop
      (-3.5, 1.0), (-2.0, 2.0), // partial recovery: waspada, then normal
      (-2.5, -1.0), (-4.5, -2.0), (-6.2, -3.0), (-7.0, -5.5), // the second
    ];
    DateTime date(int i) => DateTime.utc(2026, 3, 1 + i);
    DateTime? due(CurveParams params) => dueAlert(
      days: [
        for (final (i, (_, change)) in series.indexed)
          (
            date: date(i),
            liveStart: 100,
            hdp: 60,
            hdp7: null,
            dHdp7: change,
            crackPct7: null,
            feedG: null,
            mort7: null,
            ageWk: null,
          ),
      ],
      statuses: [
        for (final (i, (z, change)) in series.indexed)
          (
            date: date(i),
            target: null,
            expected: null,
            residual: null,
            ewma: z,
            status: statusFor(ewma: z, dHdp7: change, params: params),
          ),
      ],
      alerted: {date(0)},
      notBefore: date(5),
      maxGapDays: 7,
    );

    final shipped = CurveParams.fromJson(limits);
    expect(due(shipped), date(7));
    final editable = editableValues(_limits, limits).keys;
    var tried = 0;
    for (var turun = 6.0; turun > 3; turun -= 0.1) {
      for (var drop = -5.0; drop < 0; drop += 0.1) {
        final values = {turunPointsPath: turun, turunDropPath: drop};
        expect(editable, containsAll(values.keys));
        final edited = CurveParams.fromJson(
          editedJson(_limits, limits, values, 1001),
        );
        expect(due(edited), isNotNull, reason: '$values');
        tried++;
      }
    }
    expect(tried, greaterThan(1000));
    // The waspada limit would: nothing then ends the first drop.
    final joined = {...limits['curve'] as Map<String, dynamic>};
    joined['waspada_points'] = 1;
    expect(due(CurveParams.fromJson({'curve': joined})), isNull);
  });

  test('K-03 the drop limits can only alert earlier', () {
    for (final (path, earlier, later) in [
      (turunPointsPath, 5, 7),
      (turunDropPath, -4, -6),
    ]) {
      editedJson(_limits, limits, {path: earlier}, 1001);
      expect(
        () => editedJson(_limits, limits, {path: later}, 1001),
        throwsFormatException,
        reason: path,
      );
    }
  });

  group('K-03 R4 edited values cannot loosen the gate', () {
    final shippedBn = BnParams.fromJson(bn);
    final shippedUtility = UtilityParams.fromJson(utility);
    final catalog = ActionCatalog.fromJson(
      readJson(actionsPath),
      loadBlocklist('.'),
    );
    // A network that all but denies illness, and utilities that value nothing.
    final deaf = BnParams.fromJson(
      editedJson(_bn, bn, {
        for (final path in editableValues(_bn, bn).keys)
          if (path.contains('c4')) path: 0.001,
      }, 1001),
    );
    final worthless = UtilityParams.fromJson(
      editedJson(_utility, utility, {
        for (final path in editableValues(_utility, utility).keys)
          if (path.startsWith('delta_h')) path: 0,
      }, 1001),
    );

    CaseAssessment assess(
      Observations observed, {
      required BnParams bn,
      required UtilityParams utility,
      ShippedValues? shipped,
    }) => assessCase(
      bn: bn,
      catalog: catalog,
      utility: utility,
      shipped: shipped,
      evidence: {
        for (final e in EvidenceId.values)
          e: (abnormal: observed[e], inputs: const <String, Object?>{}),
      },
      inputs: CaseInputs(
        startDate: DateTime.utc(2026, 3, 10),
        cohortName: 'A',
        ageWk: 50,
        liveBirds: 500,
        eggPriceRp: 2000,
        feedPriceRp: 8000,
        deathsFrom: DateTime.utc(2026, 3, 4),
        dailyDeaths: const [0, 0, 0, 0, 0, 0, 0],
        feedDaysUnrecorded: 0,
      ),
    )!;

    /// Every way the signs can be unobserved, normal or abnormal.
    Iterable<Observations> all() sync* {
      const signs = [
        EvidenceId.e1,
        EvidenceId.e2,
        EvidenceId.e4,
        EvidenceId.e5,
        EvidenceId.e7,
      ];
      for (var n = 0; n < 243; n++) {
        var rest = n;
        final observed = <EvidenceId, bool>{};
        for (final e in signs) {
          if (rest % 3 != 0) observed[e] = rest % 3 == 2;
          rest ~/= 3;
        }
        yield observed;
      }
    }

    test('every referral of the shipped values stays', () {
      var referred = 0, lost = 0;
      for (final observed in all()) {
        final shipped = assess(
          observed,
          bn: shippedBn,
          utility: shippedUtility,
        );
        if (!shipped.referral.referred) continue;
        referred++;
        final edited = assess(
          observed,
          bn: deaf,
          utility: worthless,
          shipped: (bn: shippedBn, utility: shippedUtility),
        );
        expect(edited.referral.fired, contains(ReferralRule.illnessLikely));
        expect(edited.status, CaseStatus.referred);
        if (!assess(observed, bn: deaf, utility: worthless).referral.referred) {
          lost++;
        }
      }
      expect(referred, greaterThan(0));
      // Without the shipped values behind them, they would have been lost.
      expect(lost, referred);
    });

    test('the question is the one of the shipped values', () {
      var symptoms = 0;
      for (final observed in all()) {
        final shipped = assess(
          observed,
          bn: shippedBn,
          utility: shippedUtility,
        );
        if (shipped.question == EvidenceId.e7) symptoms++;
        final edited = assess(
          observed,
          bn: shippedBn,
          utility: worthless,
          shipped: (bn: shippedBn, utility: shippedUtility),
        );
        expect(edited.question, shipped.question);
      }
      expect(symptoms, greaterThan(0));
      expect(askableEvidence, contains(EvidenceId.e7));
    });
  });

  test('K-03 the bundled suite is the one in test/scenarios', () async {
    final bundled = await loadScenarioAssets(rootBundle);
    expect(bundled.map((s) => s.id), loadScenarios().map((s) => s.id));
  });
}
