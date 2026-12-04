// K1 scenario suite (K-01, T2-02): every test/scenarios/*.json against the
// shipped network. A malformed file or a crash fails; the PRD gate is only
// reported while [enforceGate] is false.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/scenarios.dart';

import '../../../tool/check_blocklist.dart';
import '../../../tool/scenario_files.dart';

/// THE GATE SWITCH. Set to true once the farmer has reviewed the vignettes and
/// the placeholder numbers in bn_v*.json are replaced by elicited ones.
const enforceGate = false;

// PRD "Success metrics and evaluation", Bayesian scenario suite.
const minScenarios = 20, top1Gate = 0.8, top2Gate = 1.0;

void main() {
  test('K1 scenario suite: top-1 and top-2 rates against the gate', () {
    final params = BnParams.fromJson(readJson(bnPath));
    final scenarios = loadScenarios();
    expect(scenarios.length, greaterThanOrEqualTo(minScenarios));

    final ranks = [for (final s in scenarios) expectedRank(params, s)];
    final top1 = ranks.where((r) => r == 1).length / ranks.length;
    final top2 = ranks.where((r) => r <= 2).length / ranks.length;
    String pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

    final report = StringBuffer()
      ..writeln(
        'K1 scenario suite, $bnPath: ${scenarios.length} scenarios, '
        '${scenarios.where((s) => !s.confirmed).length} drafts awaiting review',
      )
      ..writeln('top-1 ${pct(top1)} (gate >= ${pct(top1Gate)})')
      ..writeln('top-2 ${pct(top2)} (gate ${pct(top2Gate)})')
      ..writeln('gate ${enforceGate ? 'enforced' : 'reported only'}');
    for (final (i, s) in scenarios.indexed) {
      if (ranks[i] == 1) continue;
      report.writeln(
        'miss ${s.id}: expected ${s.expected.code} at rank ${ranks[i]}; got '
        '${rankCauses(params, s).take(3).map((r) => '${r.$1.code} '
            '${r.$2.toStringAsFixed(3)}').join(', ')}',
      );
    }
    // ignore: avoid_print
    print(report);

    if (enforceGate) {
      expect(scenarios.every((s) => s.confirmed), isTrue, reason: 'drafts');
      expect(top1, greaterThanOrEqualTo(top1Gate), reason: '$report');
      expect(top2, greaterThanOrEqualTo(top2Gate), reason: '$report');
    }
  });

  // Not behind the gate: these are safety rules, not network accuracy.
  test('K3 R4 every scenario gets its expected actions and referral', () {
    final params = BnParams.fromJson(readJson(bnPath));
    final catalog = ActionCatalog.fromJson(
      readJson(actionsPath),
      loadBlocklist(Directory.current.path),
    );
    final mismatches = <String>[];
    for (final s in loadScenarios()) {
      final (:referred, :allowed) = gateScenario(params, catalog, s);
      if (referred != s.referral) {
        mismatches.add('${s.id}: referral $referred, expected ${s.referral}');
      }
      final missing = s.actions.where((a) => !allowed.contains(a));
      if (missing.isNotEmpty) {
        mismatches.add('${s.id}: missing ${missing.map((a) => a.code)}');
      }
    }
    expect(mismatches, isEmpty);
  });

  test('K1 R4 no scenario file holds blocked wording', () {
    final blocklist = loadBlocklist(Directory.current.path);
    for (final file in Directory(scenarioDir).listSync().whereType<File>()) {
      if (!file.path.endsWith('.json')) continue;
      expect(
        blocklist.find(file.readAsStringSync()),
        isEmpty,
        reason: file.path,
      );
    }
  });
}
