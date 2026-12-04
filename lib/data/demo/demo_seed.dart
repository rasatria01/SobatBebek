// P1 demo seed (D-04), test builds only: fills a database without cohorts with
// the example history of assets/demo, one cohort per CSV file, judged against
// the breed curve of curve.json there if present. The files are local and never
// in git, so an empty folder seeds nothing.
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';

import '../../core/audit_log.dart';
import '../../domain/curve/curve.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../database.dart';
import '../import/history_csv.dart';
import '../import/history_import.dart';
import '../params/param_assets.dart';
import '../params/param_store.dart';
import '../record_store.dart';

/// The database was filled with example data; ref_id is the farm.
const demoSeedKind = 'demo_seed';

const _startCount = 100;
const _ageAtArrivalWk = 25;
const _eggPriceRp = 2100;
const _feedPriceRp = 8400;

/// Notes of the example files that also stand for a logged event: the import
/// turns a note into a note only.
const _noteEvents = {
  'ganti merek pakan mendadak': EventType.feedChangeSudden,
  'ganti pakan bertahap 5 hari': EventType.feedChangeGradual,
};

/// [files] are the CSV histories by file name without ".csv"; [curve] is the
/// JSON of one breed profile that fits them, if there is one.
typedef DemoData = ({Map<String, List<int>> files, String? curve});

const DemoData noDemoData = (files: {}, curve: null);

const _curvePath = 'assets/demo/curve.json';

final _path = RegExp(r'^assets/demo/([^/]+)\.csv$');

/// The example data of [bundle].
Future<DemoData> loadDemoAssets(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final files = <String, List<int>>{};
  for (final path in manifest.listAssets()) {
    if (_path.firstMatch(path) case final match?) {
      files[match[1]!] = Uint8List.sublistView(await bundle.load(path));
    }
  }
  return (
    files: files,
    curve: manifest.listAssets().contains(_curvePath)
        ? await bundle.loadString(_curvePath)
        : null,
  );
}

/// "kandang_2" is the cohort "Kandang 2".
String _cohortName(String file) {
  final words = file.replaceAll('_', ' ').trim();
  return '${words[0].toUpperCase()}${words.substring(1)}';
}

/// Seeds [data] if there is no cohort yet and nothing was seeded before. All
/// dates move together so that the newest row is yesterday. One transaction: a
/// crash or a rejected file leaves the database as it was. Returns whether it
/// seeded; throws FormatException for a file the CSV import rejects.
Future<bool> seedDemo(
  AppDatabase db, {
  required DemoData data,
  required String farmName,
  required List<ParamFile> params,
  required Blocklist blocklist,
}) async {
  final (:files, :curve) = data;
  if (files.isEmpty) return false;
  return db.transaction(() async {
    if ((await db.cohortDao.all()).isNotEmpty ||
        (await db.auditLogDao.ofKind(demoSeedKind)).isNotEmpty) {
      return false;
    }
    final farm = await db.farmDao.current();
    final farmId =
        farm?.id ?? await db.farmDao.add(FarmsCompanion(name: Value(farmName)));
    // A price the farmer has entered stays.
    await db.farmDao.edit(
      farmId,
      FarmsCompanion(
        eggPriceRp: Value(farm?.eggPriceRp ?? _eggPriceRp),
        feedPriceRp: Value(farm?.feedPriceRp ?? _feedPriceRp),
      ),
    );
    await ParamStore(db, farmId: farmId, blocklist: blocklist).sync(params);
    final store = RecordStore(db, farmId: farmId);
    final breed = (await store.breeds()).keys.first;
    final ownCurve = curve == null
        ? null
        : await db.breedProfileDao.add(
            BreedProfilesCompanion(
              farmId: Value(farmId),
              name: Value(BreedCurve.fromJson(jsonDecode(curve)).name),
              curveJson: Value(curve),
            ),
          );

    final names = files.keys.toList()..sort();
    final dates = <String, List<DateTime>>{};
    for (final name in names) {
      final parsed = parseHistoryCsv(files[name]!);
      if (parsed.errors.isNotEmpty) {
        throw FormatException('demo file $name.csv is not readable');
      }
      dates[name] = [for (final r in parsed.rows) r.date]..sort();
    }
    final newest = dates.values
        .map((d) => d.last)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final shift = store.today
        .subtract(const Duration(days: 1))
        .difference(newest);

    for (final name in names) {
      final cohortId = await store.createCohort(
        name: _cohortName(name),
        breedId: breed,
        arrivalDate: dates[name]!.first.add(shift),
        ageAtArrivalWk: _ageAtArrivalWk,
        startCount: _startCount,
      );
      if (ownCurve != null) {
        await db.cohortDao.edit(
          cohortId,
          CohortsCompanion(breedProfileId: Value(ownCurve)),
        );
      }
      final report = await checkHistory(
        store,
        cohortId,
        files[name]!,
        shift: shift,
      );
      if (report.errors.isNotEmpty) {
        throw FormatException('demo file $name.csv is rejected');
      }
      await importHistory(store, cohortId, report);
      for (final row in report.rows) {
        if (_noteEvents[row.values.note] case final type?) {
          await store.addEvent(
            cohortId: cohortId,
            date: row.date,
            type: type,
            note: row.values.note,
          );
        }
      }
    }
    await AuditLogWriter(db).append(
      farmId: farmId,
      kind: demoSeedKind,
      refId: farmId,
      payload: jsonEncode({'files': names}),
    );
    return true;
  });
}
