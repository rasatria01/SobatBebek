// R3 test plan and case assessment, the pure parts.
import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/orchestrator/planner.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';

import '../../support/record_app.dart' show blockedWord, diskBlocklist;

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('assets/params/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final blocklist = diskBlocklist();
  final catalog = ActionCatalog.fromJson(_json('actions_v1'), blocklist);

  PlanValues values(String cohort, {int? live = 97}) => (
    cohortName: cohort,
    startDate: DateTime.utc(2026, 3, 9),
    liveBirds: live,
    checkDayFirst: 7,
    checkDayLast: 14,
    successResidualPoints: 2,
  );

  ({String title, String plan}) fill(
    PlanValues v, [
    ActionId id = ActionId.a1,
  ]) => fillPlan(
    catalog.actions.firstWhere((a) => a.id == id),
    v,
    blocklist: blocklist,
    cohortFallback: 'kelompok ini',
  );

  test('R3 every shipped template is filled, with no slot left', () {
    for (final action in catalog.actions) {
      final text = fill(values('Kandang A'), action.id);
      expect('${text.title} ${text.plan}', isNot(contains('{{')));
    }
    final plan = fill(values('Kandang A')).plan;
    for (final part in ['Kandang A', '97 ekor', '09/03/2026', '-7', '-14']) {
      expect(plan, contains(part));
    }
    expect(fill(values('Kandang A'), ActionId.a6).title, contains('7 hari'));
  });

  test('R3 R4 a blocked cohort name is replaced after filling', () {
    for (final name in [
      blockedWord(),
      'Kandang ${blockedWord()}',
      'Kandang а', // a lookalike letter
    ]) {
      final plan = fill(values(name)).plan;
      expect(plan, contains('kelompok ini'));
      expect(plan, isNot(contains(name)));
      expect(blocklist.findInTemplate(plan), isEmpty);
    }
  });

  test('R3 a name that looks like a slot is not filled again', () {
    expect(fill(values('{{cohort}}')).plan, contains('{{cohort}} (97 ekor)'));
  });

  test('R3 a name that could read as advice is replaced', () {
    expect(cohortNameFits('K' * 30), isTrue);
    for (final name in [
      'K' * 31,
      'A. Jual semua',
      'A, jual',
      'A: jual',
      'A; jual',
      'Jual!',
      'Jual?',
      'A\nJual',
      'A\u2028Jual',
    ]) {
      expect(cohortNameFits(name), isFalse, reason: name);
      expect(fill(values(name)).plan, contains('kelompok ini'));
    }
    expect(fill(values('')).plan, contains('kelompok ini'));
  });

  test('R3 an unknown live count is not shown as 0', () {
    expect(fill(values('A', live: null)).plan, contains('(? ekor)'));
  });

  test('R3 checks on day 7 and 14; success is the residual up 2 points', () {
    expect(checkDates(values('A')), [
      DateTime.utc(2026, 3, 16),
      DateTime.utc(2026, 3, 23),
    ]);
    expect(planSucceeded(-8, -6, 2), isTrue);
    expect(planSucceeded(-8.3, -6.3, 2), isTrue);
    expect(planSucceeded(-8, -6.1, 2), isFalse);
    expect(planSucceeded(null, -6, 2), isNull);
    expect(planSucceeded(-8, null, 2), isNull);
    final stored = planValuesFromJson(
      jsonDecode(jsonEncode(planValuesJson(values('A', live: null)))),
    );
    expect(stored, values('A', live: null));
  });

  test('R3 R4 plan params: shipped ones load, a weaker window does not', () {
    final plan = PlanParams.fromJson(_json('plan_v1'));
    expect(
      (plan.checkDayFirst, plan.checkDayLast, plan.successResidualPoints),
      (7, 14, 2),
    );
    for (final (key, v) in [
      ('deaths_window_days', 1),
      ('check_day_last', 7),
      ('success_residual_points', 0),
    ]) {
      final json = _json('plan_v1')..[key] = {'v': v, 'source': 'test'};
      expect(() => PlanParams.fromJson(json), throwsFormatException);
    }
  });

  test('R4 a reported sign stays reported', () {
    final yes = mergeSigns(noSigns, (
      nerve: true,
      bleeding: false,
      breathing: null,
      asksForTreatment: null,
    ));
    final later = mergeSigns(yes, (
      nerve: false,
      bleeding: null,
      breathing: false,
      asksForTreatment: null,
    ));
    expect(later, (
      nerve: true,
      bleeding: false,
      breathing: false,
      asksForTreatment: null,
    ));
  });
}
