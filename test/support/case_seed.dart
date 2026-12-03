// Fixture of the case screen tests (T2-06 · R3, R4): invented numbers only.
import 'package:drift/drift.dart' show QueryExecutor, Value;
import 'package:drift/native.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import 'record_app.dart';

/// A cohort at 70% for three weeks that drops to 40% over the last two days,
/// then one daily run, which opens its case. [feed] records 16 kg a day, less
/// on the last two; [switched] records a sudden feed change; [deaths] are
/// today's.
Future<({AppDatabase db, RecordStore store, String cohort})> seedCase({
  int? eggPrice = 2000,
  bool feed = false,
  bool switched = false,
  int? deaths,
  List<ParamFile>? params,
  String name = 'Kandang A',
  QueryExecutor? executor,
  Clock clock = const FixedClock(),
}) async {
  final db = AppDatabase(executor ?? NativeDatabase.memory(), clock: clock);
  final store = await newFarm(db, params ?? caseParams());
  await db.farmDao.edit(
    store.farmId,
    FarmsCompanion(eggPriceRp: Value(eggPrice)),
  );
  final arrival = today.subtract(const Duration(days: 22));
  final cohort = await store.createCohort(
    name: name,
    breedId: 'placeholder',
    arrivalDate: arrival,
    ageAtArrivalWk: 30,
    startCount: 100,
  );
  for (var d = 0; d <= 22; d++) {
    await store.saveDay(
      cohort,
      arrival.add(Duration(days: d)),
      values(
        eggsWhole: d < 21 ? 70 : 40,
        eggsCracked: 0,
        feedKg: feed ? (d < 21 ? 16 : 11) : null,
        deaths: d == 22 ? deaths : null,
      ),
    );
  }
  if (switched) {
    await store.addEvent(
      cohortId: cohort,
      date: today.subtract(const Duration(days: 3)),
      type: EventType.feedChangeSudden,
    );
  }
  await DailyRunner(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    notify: (_) async => false,
  ).run();
  return (db: db, store: store, cohort: cohort);
}
