// K4, K-05 (T5-01): changes proposed from outcomes, against hand math.
//
// Even odds at 2 points, strength 10, so a shipped delta_h of 2 starts at
// (5, 5) and one of 8 at (8, 2).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/learning.dart';
import 'package:sobat_bebek/domain/reasoning/proposal_params.dart';
import 'package:sobat_bebek/domain/reasoning/proposals.dart';

Map<String, dynamic> _file() =>
    jsonDecode(File('assets/params/learning_v2.json').readAsStringSync())
        as Map<String, dynamic>;

const _path = 'delta_h.a1.c1';

void main() {
  final learning = LearningParams.fromJson(_file());
  final params = learning.proposals!;

  CountedOutcome outcome(
    bool recovered, {
    ActionId action = ActionId.a1,
    double c1 = 1,
  }) => (action: action, causes: {Cause.c1: c1}, recovered: recovered);

  List<CountedOutcome> run(int cases, int recovered, {double c1 = 1}) => [
    for (var i = 0; i < cases; i++) outcome(i < recovered, c1: c1),
  ];

  List<Proposal> propose(
    List<CountedOutcome> outcomes, {
    double shipped = 2,
    double current = 2,
    ProposalParams? using,
    Map<String, int> reviewedAt = const {},
  }) => proposeChanges(
    params: using ?? params,
    learning: learning,
    outcomes: outcomes,
    shipped: {_path: shipped},
    current: {_path: current},
    reviewedAt: reviewedAt,
  );

  ProposalParams limits({
    num change = 1,
    num step = 2,
    num show = 3,
    num total = 10,
  }) {
    final json = _file()['proposals'] as Map<String, dynamic>;
    json['min_change_points'] = {'v': change, 'source': 'test'};
    json['max_step_points'] = {'v': step, 'source': 'test'};
    json['reshow_after_cases'] = {'v': show, 'source': 'test'};
    json['max_total_points'] = {'v': total, 'source': 'test'};
    return ProposalParams.fromJson(json);
  }

  test('K4 version 1 proposes nothing; version 2 lists three gains', () {
    final v1 = jsonDecode(
      File('assets/params/learning_v1.json').readAsStringSync(),
    );
    expect(LearningParams.fromJson(v1).proposals, isNull);
    expect(params.minCases, 10);
    expect(params.maxTotalPoints, 4);
    expect(params.tunable, ['delta_h.a1.c1', 'delta_h.a2.c3', 'delta_h.a3.c2']);
  });

  test('K4 fewer cases than the minimum propose nothing', () {
    // 9 cases, all recovered: (5 + 9, 5) would point to 12.4 points.
    expect(propose(run(9, 9)), isEmpty);
  });

  test('K4 ten cases at the minimum propose, with the evidence counted', () {
    // (5 + 8, 5 + 2) = (13, 7): m = 0.65, target 2 * .65 / .35 = 3.714; the gap
    // of 1.714 is under the cap of 2, so the proposal is the target, 3.7.
    final p = propose(run(10, 8)).single;
    expect((p.path, p.current, p.proposed), (_path, 2.0, 3.7));
    expect((p.cases, p.recovered, p.capped), (10, 8, false));
    expect((p.action, p.cause), (ActionId.a1, Cause.c1));
  });

  test('K4 a case counts for a cause only if it was likely, but the weights '
      'still move the target', () {
    // Ten cases at 0.4: not likely, so none counts as a case.
    expect(propose(run(10, 10, c1: 0.4)), isEmpty);
    // Ten at 0.5 (the boundary) count. Weight 5 of 10 recovered cases:
    // (5 + 5, 5) = m 2/3, target 4; the gap of 2 is exactly the cap.
    final p = propose(run(10, 10, c1: 0.5)).single;
    expect((p.cases, p.proposed, p.capped), (10, 4.0, false));
  });

  test('K4 the target comes from the cases shown, not from every outcome', () {
    // Ten certain cases, all better, and twenty at 0.4 that failed. The twenty
    // are not shown as cases, so they are not in the evidence either:
    // (8 + 10, 2) = m 0.9, target 18, from 8 the step is capped to 10.
    final mixed = [...run(10, 10), ...run(20, 0, c1: 0.4)];
    final p = propose(mixed, shipped: 8, current: 8).single;
    expect((p.cases, p.recovered), (10, 10));
    expect((p.proposed, p.capped), (10.0, true));
  });

  test('K4 a value never goes farther from the shipped one than the total cap', () {
    // Ten failures from shipped 8: (8, 12), m 0.4, target 4/3, below the reach
    // of 4..12. The step cap is 2, the total cap 4.
    final failed = run(10, 0);
    Proposal one(double current) =>
        propose(failed, shipped: 8, current: current).single;
    expect((one(8).proposed, one(8).atLimit), (6.0, false));
    // 5 to 4 is one point: the minimum, so it is offered and reaches the limit.
    expect((one(5).proposed, one(5).atLimit), (4.0, false));
    expect(one(5).capped, isTrue);
    // At 4.5 the rest is half a point, under the minimum: a notice, no change.
    final near = one(4.5);
    expect((near.atLimit, near.proposed, near.current), (true, 4.5, 4.5));
    final at = one(4);
    expect((at.atLimit, at.proposed), (true, 4.0));
    // The same upward: ten recovered gives target 18, reach 12.
    final up = propose(run(10, 10), shipped: 8, current: 12).single;
    expect((up.atLimit, up.proposed), (true, 12.0));
    // A gain inside the reach, whose target is also inside, is not a notice.
    expect(propose(run(10, 10), current: 6), isEmpty);
  });

  test('K4 the difference from the value in use must reach the minimum', () {
    // All ten recovered: (15, 5), m = 0.75, target 6.
    final all = run(10, 10);
    final four = limits(change: 4, step: 10);
    expect(propose(all, current: 2, using: four), hasLength(1));
    final more = limits(change: 4.5, step: 10);
    expect(propose(all, current: 2, using: more), isEmpty);
    // A value already at the target is not proposed again.
    expect(propose(all, current: 6), isEmpty);
  });

  test('K4 one approval moves a value by the cap and says it was capped', () {
    final all = run(10, 10); // target 6
    final capped = propose(all, using: limits(step: 3)).single;
    expect((capped.proposed, capped.capped), (5.0, true));
    final reached = propose(all, using: limits(step: 4)).single;
    expect((reached.proposed, reached.capped), (6.0, false));
  });

  test('K4 a failing action is proposed lower, not below zero', () {
    // (5, 5 + 10) = m 1/4, target 2 / 3; from 2 the gap is -4/3, which is
    // proposed as 0.7.
    final down = propose(run(10, 0)).single;
    expect((down.proposed, down.recovered), (0.7, 0));
    // From 8 shipped (8, 2 + 10): m = 8/20, target 1.333; from 8 capped to 6.
    final capped = propose(run(10, 0), shipped: 8, current: 8).single;
    expect((capped.proposed, capped.capped), (6.0, true));
  });

  test('K4 only outcomes of the pair\'s action count', () {
    final other = [
      for (var i = 0; i < 10; i++) outcome(true, action: ActionId.a2),
    ];
    expect(propose(other), isEmpty);
  });

  test('K4 a missing value is skipped, never taken as zero', () {
    final none = proposeChanges(
      params: params,
      learning: learning,
      outcomes: run(10, 10),
      shipped: const {},
      current: {_path: 2},
    );
    expect(none, isEmpty);
  });

  test('K4 a pair reviewed is held back until more cases back it', () {
    final all = run(10, 10);
    expect(propose(all, reviewedAt: {_path: 10}), isEmpty);
    expect(propose([...all, ...run(2, 2)], reviewedAt: {_path: 10}), isEmpty);
    expect(
      propose([...all, ...run(3, 3)], reviewedAt: {_path: 10}),
      hasLength(1),
    );
  });

  group('safety list', () {
    Map<String, dynamic> withPaths(List<String> paths) {
      final json = _file()['proposals'] as Map<String, dynamic>;
      json['tunable'] = {'v': paths, 'source': 'test'};
      return json;
    }

    test(
      'K-05 the code refuses a path that is not a delta_h of a safe pair',
      () {
        for (final path in [
          'delta_h.a4.c4', // the vet
          'delta_h.a5.c5', // culling
          'delta_h.a6.c2', // waiting
          'delta_h.a6.c3',
          'delta_h.a2.c4',
          'delta_h.a1.c4', // illness
          'delta_h.a7.c1',
          'cost_rp.a1',
          'extra_feed_g.a1',
          'network.links.c1.e1',
          'curve.turun_points',
          'redflags.sudden_deaths',
          'llm.flash_model',
          'delta_h.a1.c1.x',
          '',
        ]) {
          expect(proposablePair(path), isNull, reason: path);
          expect(
            () => ProposalParams.fromJson(withPaths([path])),
            throwsFormatException,
            reason: path,
          );
        }
        expect(proposablePair(_path)?.action, ActionId.a1);
        expect(
          () => ProposalParams.fromJson(withPaths([_path, _path])),
          throwsFormatException,
        );
      },
    );

    test('K-05 a number out of range or without a source is refused', () {
      for (final key in [
        'min_cases',
        'min_change_points',
        'max_step_points',
        'max_total_points',
        'reshow_after_cases',
      ]) {
        for (final bad in [
          {'v': 0, 'source': 'x'},
          {'v': 1000000, 'source': 'x'},
          {'v': 1},
          {'v': 1, 'source': ' '},
        ]) {
          final json = _file()['proposals'] as Map<String, dynamic>
            ..[key] = bad;
          expect(
            () => ProposalParams.fromJson(json),
            throwsFormatException,
            reason: '$key $bad',
          );
        }
      }
      final extra = _file()['proposals'] as Map<String, dynamic>
        ..['threshold'] = {'v': 1, 'source': 'x'};
      expect(() => ProposalParams.fromJson(extra), throwsFormatException);
    });

    test('K-05 a step smaller than the minimum change is refused', () {
      expect(() => limits(change: 2, step: 1), throwsFormatException);
    });
  });
}
