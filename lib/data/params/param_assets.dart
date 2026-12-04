// K-03 groundwork (T1-07): the parameter files shipped in assets/params.
import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/reasoning/scenarios.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';

/// One shipped file, `assets/params/<kind>_v<version>.json`.
typedef ParamFile = ({ParamKind kind, int version, String text});

final _name = RegExp(r'^assets/params/([a-z]+)_v(\d+)\.json$');

/// Every versioned file of a known kind in [bundle], so adding bn_v2.json needs
/// no code change. Other files there (the blocklist) are not parameter sets.
Future<List<ParamFile>> loadParamAssets(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final files = <ParamFile>[];
  for (final path in manifest.listAssets()) {
    final match = _name.firstMatch(path);
    if (match == null) continue;
    for (final kind in ParamKind.values) {
      if (kind.code != match[1]) continue;
      files.add((
        kind: kind,
        version: int.parse(match[2]!),
        text: await bundle.loadString(path),
      ));
    }
  }
  return files;
}

/// The K1 scenario suite bundled for the expert settings (T2-09).
Future<List<Scenario>> loadScenarioAssets(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final paths = [
    for (final path in manifest.listAssets())
      if (path.startsWith('test/scenarios/') && path.endsWith('.json')) path,
  ]..sort();
  return [
    for (final path in paths)
      parseScenario(jsonDecode(await bundle.loadString(path))),
  ];
}

/// The shipped R4 blocklist, which action catalogs are checked against.
Future<Blocklist> loadBlocklistAsset(AssetBundle bundle) async =>
    Blocklist.fromJson(
      jsonDecode(await bundle.loadString('assets/params/blocklist_v2.json'))
          as Map<String, dynamic>,
    );
