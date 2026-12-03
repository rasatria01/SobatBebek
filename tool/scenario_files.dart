// K1: reads test/scenarios/*.json for the runner and the sensitivity check.

import 'dart:convert';
import 'dart:io';

import 'package:sobat_bebek/domain/reasoning/scenarios.dart';

const scenarioDir = 'test/scenarios';
const bnPath = 'assets/params/bn_v2.json';
const actionsPath = 'assets/params/actions_v1.json';
const utilityPath = 'assets/params/utility_v1.json';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Sorted by file name. Throws FormatException on a malformed file, an id that
/// is not the file name, or an empty folder.
List<Scenario> loadScenarios([String dir = scenarioDir]) {
  final files =
      Directory(dir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  if (files.isEmpty) throw FormatException('no scenarios in $dir');
  return [
    for (final file in files)
      () {
        final Scenario s;
        try {
          s = parseScenario(jsonDecode(file.readAsStringSync()));
        } on FormatException catch (e) {
          throw FormatException('${file.path}: ${e.message}');
        }
        if (file.uri.pathSegments.last != '${s.id}.json') {
          throw FormatException('${file.path}: id ${s.id} is not the name');
        }
        return s;
      }(),
  ];
}
