// Fixture of the dashboard tests (O-03 · P1, M1): invented numbers only.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import 'record_app.dart';

/// The shipped files with the estimated curve (curves v2, profile "umum").
List<ParamFile> estimateParams() => [
  ...diskParams(),
  (
    kind: ParamKind.curves,
    version: 2,
    text: File('assets/params/curves_v2.json').readAsStringSync(),
  ),
];

/// Day 0 of [seedHistory]; today is day 89.
final historyStart = today.subtract(const Duration(days: 89));

DateTime historyDay(int d) => historyStart.add(Duration(days: d));

/// The days of [seedHistory] without a record.
bool missing(int d) => d >= 30 && d < 42;

/// A cohort of 100 birds, 30 weeks old on day 0, with 90 days of records: none
/// on the [missing] days, lower production at the end and three events. [k]
/// stands for a calibration already made; null leaves it uncalibrated.
Future<String> seedHistory(
  AppDatabase db,
  RecordStore store, {
  double? k,
}) async {
  final id = await store.createCohort(
    name: 'Kandang A',
    breedId: 'umum',
    arrivalDate: historyStart,
    ageAtArrivalWk: 30,
    startCount: 100,
  );
  await store.addDays(id, {
    for (var d = 0; d < 90; d++)
      if (!missing(d))
        historyDay(d): values(
          eggsWhole:
              (d < 18 ? 40 + d : 62 + (d % 5)) - (d >= 76 ? (d - 75) * 2 : 0),
          eggsCracked: 1,
          feedKg: 16,
          deaths: d % 23 == 5 || d == 78 ? 1 : 0,
        ),
  });
  for (final (d, type) in [
    (20, EventType.vaccination),
    (58, EventType.other),
    (74, EventType.feedChangeSudden),
  ]) {
    await store.addEvent(cohortId: id, date: historyDay(d), type: type);
  }
  if (k != null) {
    final breed = (await store.cohort(id)).breedProfileId!;
    await db.breedProfileDao.edit(
      breed,
      BreedProfilesCompanion(calibrationK: Value(k)),
    );
  }
  return id;
}
