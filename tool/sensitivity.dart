// K1 sensitivity check (T2-02): moves each p_ij by +-0.1 and lists every change
// that flips a scenario's top cause. Those links get a second look.
// Run from the repo root: dart run tool/sensitivity.dart [bn_v*.json]

import 'dart:io';

import 'package:sobat_bebek/domain/reasoning/scenarios.dart';

import 'scenario_files.dart';

void main(List<String> args) {
  final path = args.isEmpty ? bnPath : args.single;
  final scenarios = loadScenarios();
  final flips = sensitivityFlips(readJson(path), scenarios);
  final byLink = <String, List<Flip>>{};
  for (final f in flips) {
    (byLink['p(${f.cause.code}->${f.evidence.code}) '
                '${f.delta > 0 ? '+' : ''}${f.delta}'] ??=
            [])
        .add(f);
  }
  final drafts = scenarios.where((s) => !s.confirmed).length;
  stdout.writeln(
    'K1 sensitivity of $path over ${scenarios.length} scenarios '
    '($drafts drafts awaiting review)',
  );
  for (final MapEntry(key: link, value: list) in byLink.entries) {
    stdout.writeln(link);
    for (final f in list) {
      stdout.writeln(
        '  ${f.scenario}: ${f.from.code} -> ${f.to.code} '
        '(expected ${f.expected.code})',
      );
    }
  }
  stdout.writeln(
    '${flips.length} flips in ${flips.map((f) => f.scenario).toSet().length} '
    'scenarios, from ${byLink.length} link moves.',
  );
}
