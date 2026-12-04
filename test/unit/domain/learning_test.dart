// K4 O-05: outcome checks and the Beta counts, against hand math.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/learning.dart';

Map<String, dynamic> _json() =>
    jsonDecode(File('assets/params/learning_v1.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final params = LearningParams.fromJson(_json());
  final date = DateTime.utc(2026, 3, 17);

  OutcomeValues? check({
    CheckDay before = (hdp: 60, hdp7: 61, residual: -9),
    CheckDay after = (hdp: 66, hdp7: 65, residual: -6),
    int after_ = 1,
    double? success = 2,
  }) => checkOutcome(
    before: before,
    after: after,
    date: date,
    today: date.add(Duration(days: after_)),
    waitDays: 7,
    successPoints: success,
  );

  test('K4 a count starts from delta_h with the strength of ten cases', () {
    expect(params.priorStrength, 10);
    // 8 / (8 + 2) = 0.8.
    expect(priorCounts(params, 8), (alpha: 8.0, beta: 2.0));
    expect(priorCounts(params, 2), (alpha: 5.0, beta: 5.0));
    expect(priorCounts(params, 0), (alpha: 0.0, beta: 10.0));
  });

  test('K4 an outcome adds the posterior to one side', () {
    const start = (alpha: 8.0, beta: 2.0);
    final up = addOutcome(start, 0.7, recovered: true);
    expect(up.alpha, closeTo(8.7, 1e-12));
    expect(up.beta, 2);
    final down = addOutcome(up, 0.25, recovered: false);
    expect(down.alpha, closeTo(8.7, 1e-12));
    expect(down.beta, closeTo(2.25, 1e-12));
    expect(() => addOutcome(start, 1.1, recovered: true), throwsArgumentError);
  });

  test('O-05 with records: the change of the residual decides', () {
    expect(check(), (
      hdp7Before: 61.0,
      hdp7After: 65.0,
      residualDelta: 3.0,
      recovered: true,
    ));
    // Exactly the 2 points of the plan counts.
    expect(check(after: (hdp: 66, hdp7: 64, residual: -7))!.recovered, isTrue);
    expect(check(after: (hdp: 66, hdp7: 63, residual: -8))!.recovered, isFalse);
    // An earlier check says nothing of recovery.
    expect(check(success: null)!.recovered, isNull);
  });

  test('O-05 a check waits for its day to end and for its eggs', () {
    expect(check(after_: -1), isNull);
    expect(check(after_: 0), isNull);
    expect(check(after_: 1), isNotNull);
    const noEggs = (hdp: null, hdp7: 65.0, residual: -6.0);
    expect(check(after_: 1, after: noEggs), isNull);
    expect(check(after_: 7, after: noEggs), isNull);
    expect(check(after_: 8, after: noEggs), isNotNull);
  });

  test('O-05 without records: waits, then unknown, never zero', () {
    for (final after_ in [0, 1, 7]) {
      expect(check(after_: after_, after: noDay), isNull);
      expect(check(after_: after_, before: noDay), isNull);
    }
    expect(check(after_: 8, after: noDay), (
      hdp7Before: 61.0,
      hdp7After: null,
      residualDelta: null,
      recovered: null,
    ));
  });

  test('O-05 without a baseline: figures, but no verdict', () {
    final found = check(after: (hdp: 66, hdp7: 65, residual: null))!;
    expect(
      (found.hdp7After, found.residualDelta, found.recovered),
      (65.0, null, null),
    );
  });

  test('K4 learning params are checked', () {
    for (final (key, value) in [
      ('prior_strength', 0),
      ('even_odds_delta_h', 0),
      ('outcome_wait_days', -1),
      ('outcome_wait_days', 1.5),
    ]) {
      final json = _json();
      (json[key] as Map)['v'] = value;
      expect(() => LearningParams.fromJson(json), throwsFormatException);
    }
    expect(
      () => LearningParams.fromJson(_json()..remove('prior_strength')),
      throwsFormatException,
    );
  });
}
