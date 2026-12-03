// R1 action catalog (R-01) and K3 rules (K-04). Blocked wording is read from the
// blocklist itself (hard rule 3).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/rules.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';

import '../../../tool/check_blocklist.dart' show blocklistPath;

import '../../../tool/scenario_files.dart';
import '../../support/record_app.dart'
    show blockedWord, diskBlocklist, unitOnlyAfterNumber;

/// The shipped file with [change] applied.
Map<String, dynamic> _json([void Function(Map<String, dynamic>)? change]) {
  final json = jsonDecode(jsonEncode(readJson(actionsPath)));
  change?.call(json as Map<String, dynamic>);
  return json as Map<String, dynamic>;
}

Map<String, dynamic> _action(Map<String, dynamic> json, int i) =>
    (json['actions'] as List)[i] as Map<String, dynamic>;

ActionCatalog _load([Map<String, dynamic>? json]) =>
    ActionCatalog.fromJson(json ?? _json(), diskBlocklist());

void main() {
  group('R1 catalog', () {
    test('R1 the shipped file gives A1 to A6 with their main causes', () {
      final catalog = _load();
      expect(catalog.actions.map((a) => a.id), ActionId.values);
      expect(catalog.actions.map((a) => a.causes), [
        {Cause.c1},
        {Cause.c3},
        {Cause.c2},
        {Cause.c4},
        {Cause.c5},
        Cause.values.toSet(),
      ]);
    });

    test('R1 R4 a template with blocked wording fails to load', () {
      final word = blockedWord();
      for (final field in ['title', 'plan', 'source']) {
        expect(
          () => _load(_json((j) => _action(j, 0)[field] = 'beri $word')),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              allOf(contains('blocked wording'), isNot(contains('beri'))),
            ),
          ),
          reason: field,
        );
      }
      expect(
        () => _load(_json((j) => j['note'] = word)),
        throwsFormatException,
      );
    });

    test('R1 R4 a unit next to a placeholder fails to load', () {
      // A unit that is only blocked next to a number.
      final unit = unitOnlyAfterNumber(diskBlocklist());
      for (final plan in [
        'beri {{n:live}} $unit',
        'beri {{n:live}}$unit',
        'beri {{n:live}} $unit per {{cohort}}',
      ]) {
        expect(diskBlocklist().find(plan), isEmpty, reason: 'raw: $plan');
        expect(
          () => _load(_json((j) => _action(j, 0)['plan'] = plan)),
          throwsFormatException,
          reason: plan,
        );
      }
    });

    test('R1 R4 a dose form in a title or plan fails to load', () {
      final forms =
          ((readJson(blocklistPath)['template_terms']
                      as Map<String, dynamic>)['dose_form']
                  as List)
              .cast<String>();
      for (final form in forms) {
        for (final field in ['title', 'plan']) {
          expect(
            () => _load(_json((j) => _action(j, 1)[field] = 'beri satu $form')),
            throwsFormatException,
            reason: '$field $form',
          );
        }
      }
    });

    test('R1 R4 a list without dose forms loads no catalog', () {
      final list = Blocklist.fromJson(
        readJson(blocklistPath)..remove('template_terms'),
      );
      expect(
        () => ActionCatalog.fromJson(_json(), list),
        throwsFormatException,
      );
    });

    test('R1 R4 a lookalike or hidden character fails to load', () {
      // Cyrillic a, Greek omicron, full-width a, Cyrillic combining mark and an
      // invisible separator.
      for (final code in [0x0430, 0x03BF, 0xFF41, 0x0489, 0x2062]) {
        final plan = 'pak${String.fromCharCode(code)}n';
        expect(
          () => _load(_json((j) => _action(j, 0)['plan'] = plan)),
          throwsFormatException,
          reason: code.toRadixString(16),
        );
      }
      _load(_json((j) => _action(j, 0)['plan'] = 'Pakán'));
    });

    test('R1 R4 A4 must name the vet in its title and plan', () {
      for (final field in ['title', 'plan']) {
        for (final text in ['panggil dokter hewan', 'panggil Puskeswan']) {
          expect(
            () => _load(_json((j) => _action(j, 3)[field] = text)),
            throwsFormatException,
            reason: '$field: $text',
          );
        }
      }
    });

    test('R1 a malformed catalog is rejected', () {
      final bad = <String, void Function(Map<String, dynamic>)>{
        'a number in a plan': (j) => _action(j, 0)['plan'] = 'tunggu 4 hari',
        'a number in a title': (j) => _action(j, 5)['title'] = 'Pantau 7 hari',
        'an unknown placeholder': (j) => _action(j, 0)['plan'] = '{{n:price}}',
        'a broken placeholder': (j) => _action(j, 0)['plan'] = '{{cohort}',
        'an unknown cause': (j) => _action(j, 0)['causes'] = ['c9'],
        'a switch on an action': (j) => _action(j, 3)['enabled'] = false,
        'a switch on the rules': (j) => (j['rules'] as Map)['a3'] = false,
        'a switch on the gate': (j) => (j['referral'] as Map)['off'] = true,
        'a missing action': (j) => (j['actions'] as List).removeLast(),
        'an action twice': (j) => (j['actions'] as List).add(_action(j, 0)),
        'an end of cycle low enough to switch A5 off': (j) =>
            ((j['rules'] as Map)['end_of_cycle_age_wk'] as Map)['weeks'] = 1,
        'a death limit high enough to switch it off': (j) =>
            ((j['referral'] as Map)['sudden_deaths_at_least'] as Map)['n'] =
                1000,
        'an illness limit looser than the design': (j) =>
            ((j['referral'] as Map)['illness_p_at_least'] as Map)['p'] = 0.9,
        'no referral section': (j) => j.remove('referral'),
      };
      for (final MapEntry(:key, :value) in bad.entries) {
        expect(() => _load(_json(value)), throwsFormatException, reason: key);
      }
    });
  });

  test('R1 version 2 changes only the two limits the farmer confirmed', () {
    final v1 = readJson('assets/params/actions_v1.json');
    final v2 = readJson('assets/params/actions_v2.json');
    final catalog = ActionCatalog.fromJson(v2, diskBlocklist());
    expect(catalog.endOfCycleAgeWk, 110);
    expect(catalog.referral.suddenDeathsAtLeast, 3);
    expect(v2['actions'], v1['actions']);
    expect((v2['referral'] as Map)['illness_p_at_least'], {
      'p': 0.5,
      'source': 'system design',
    });
    for (final (section, key) in [
      ('rules', 'end_of_cycle_age_wk'),
      ('referral', 'sudden_deaths_at_least'),
    ]) {
      expect((v2[section] as Map)[key]['source'], startsWith('confirmed'));
    }
  });

  group('K3 rules', () {
    final catalog = _load();
    final end = catalog.endOfCycleAgeWk;

    RuledActions rules({bool? e9, int? age, bool referred = false}) =>
        applyRules(
          catalog,
          suddenFeedChange: e9,
          ageWk: age,
          referred: referred,
        );

    Set<ActionId> allowed(RuledActions r) => {for (final a in r.allowed) a.id};

    test('K3 A3 only if E9 is abnormal; unknown removes it', () {
      expect(allowed(rules(e9: true)), contains(ActionId.a3));
      for (final e9 in [false, null]) {
        final r = rules(e9: e9);
        expect(allowed(r), isNot(contains(ActionId.a3)));
        expect(r.blocked[ActionId.a3], ActionRule.needsSuddenFeedChange);
      }
    });

    test('K3 A5 only past the end-of-cycle age; unknown removes it', () {
      expect(allowed(rules(age: end + 1)), contains(ActionId.a5));
      for (final age in [end, end - 1, null]) {
        final r = rules(age: age);
        expect(allowed(r), isNot(contains(ActionId.a5)), reason: '$age');
        expect(r.blocked[ActionId.a5], ActionRule.needsEndOfCycle);
      }
    });

    test('K3 without a condition A1, A2, A4 and A6 stay', () {
      expect(allowed(rules()), {
        ActionId.a1,
        ActionId.a2,
        ActionId.a4,
        ActionId.a6,
      });
    });

    test('K3 R4 a referral keeps only A4 and A6', () {
      final r = rules(e9: true, age: end + 1, referred: true);
      expect(allowed(r), {ActionId.a4, ActionId.a6});
      expect(r.blocked, {
        for (final id in [ActionId.a1, ActionId.a2, ActionId.a3, ActionId.a5])
          id: ActionRule.referralOnly,
      });
    });
  });
}
