// P1 record entry (D-01, D-02, D-03): Riverpod providers and the write
// controller.
import 'dart:async';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/notifications.dart';
import '../../background/reminder_rules.dart';
import '../../background/reminders.dart';
import '../../background/scheduler.dart';
import '../../core/logger.dart';
import '../../data/daily_runner.dart';
import '../../data/database.dart';
import '../../data/demo/demo_seed.dart';
import '../../data/open.dart';
import '../../data/params/param_assets.dart';
import '../../data/params/param_store.dart';
import '../../data/record_store.dart';
import '../../domain/evidence/weather.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../domain/safety/blocklist.dart';
import '../../l10n/app_localizations.dart';
import '../../weather/weather_http.dart';
import '../../weather/weather_service.dart' as weather;
import '../cage/providers.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = openAppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// How the weather services are asked (D-05).
final httpGetProvider = Provider<HttpGet>((ref) => httpGet);

final paramFilesProvider = FutureProvider<List<ParamFile>>(
  (ref) => loadParamAssets(rootBundle),
);

final blocklistProvider = FutureProvider<Blocklist>(
  (ref) => loadBlocklistAsset(rootBundle),
);

/// Test builds only: --dart-define=SOBATBEBEK_DEMO=true.
const _demo = bool.fromEnvironment('SOBATBEBEK_DEMO');

/// The example history to seed; none outside a test build.
final demoSourceProvider = FutureProvider<DemoData>(
  (ref) async => _demo ? await loadDemoAssets(rootBundle) : noDemoData,
);

/// Whether the records hold the example data.
final demoDataProvider = FutureProvider.autoDispose<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  await ref.watch(farmProvider.future);
  return (await db.auditLogDao.ofKind(demoSeedKind)).isNotEmpty;
});

/// The farm, or null before first-run setup. Shipped parameters are synced
/// before anything else reads the farm.
final farmProvider = FutureProvider<Farm?>((ref) async {
  final db = ref.watch(databaseProvider);
  final files = ref.watch(paramFilesProvider.future);
  final blocklist = ref.watch(blocklistProvider.future);
  final demo = ref.watch(demoSourceProvider.future);
  try {
    final examples = await demo;
    if (examples.files.isNotEmpty) {
      await seedDemo(
        db,
        data: examples,
        farmName: lookupAppLocalizations(const Locale('id')).demoFarmName,
        params: await files,
        blocklist: await blocklist,
      );
    }
  } catch (error, stack) {
    // Nothing was written, and the app works without the examples.
    Logger().error('example data not seeded', error, stack);
  }
  final farm = await db.farmDao.current();
  if (farm != null) {
    await ParamStore(
      db,
      farmId: farm.id,
      blocklist: await blocklist,
    ).sync(await files);
  }
  return farm;
});

final recordStoreProvider = FutureProvider<RecordStore>((ref) async {
  final db = ref.watch(databaseProvider);
  final farm = await ref.watch(farmProvider.future);
  return RecordStore(db, farmId: farm!.id);
});

final dailyRunnerProvider = FutureProvider<DailyRunner>((ref) async {
  final db = ref.watch(databaseProvider);
  final notifier = ref.watch(alertNotifierProvider);
  final blocklist = ref.watch(blocklistProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return DailyRunner(
    db,
    farmId: farm!.id,
    notify: notifier.show,
    refer: notifier.refer,
    blocklist: await blocklist,
  );
});

final cohortsProvider = FutureProvider.autoDispose<List<CohortSummary>>(
  (ref) async => (await ref.watch(recordStoreProvider.future)).summaries(),
);

/// The stored records of one day that hold something, by batch.
typedef DayRecords = Map<String, DailyRecord>;

final recordsOnProvider = FutureProvider.autoDispose
    .family<DayRecords, DateTime>((ref, date) async {
      final db = ref.watch(databaseProvider);
      // Read again whenever the kandang screens are: after any write.
      final data = await ref.watch(cageDataProvider.future);
      final records = <String, DailyRecord>{};
      for (final id in data.cohorts.keys) {
        final r = await db.dailyRecordDao.forDay(id, date);
        if (r != null && hasDayData(r)) records[id] = r;
      }
      return records;
    });

final breedsProvider = FutureProvider.autoDispose<Map<String, String>>(
  (ref) async => (await ref.watch(recordStoreProvider.future)).breeds(),
);

typedef DayKey = ({String cohortId, DateTime date});

typedef DayForm = ({DayData day, EntryParams params, RecordStore store});

/// What the day form starts from.
final dayProvider = FutureProvider.autoDispose.family<DayForm, DayKey>((
  ref,
  key,
) async {
  final store = await ref.watch(recordStoreProvider.future);
  return (
    day: await store.day(key.cohortId, key.date),
    params: (await store.thresholds()).entry,
    store: store,
  );
});

final eventsProvider = FutureProvider.autoDispose
    .family<List<FarmEvent>, String>(
      (ref, cohortId) async =>
          (await ref.watch(recordStoreProvider.future)).events(cohortId),
    );

final reminderMinuteProvider = FutureProvider.autoDispose<int>((ref) async {
  final db = ref.watch(databaseProvider);
  final farm = await ref.watch(farmProvider.future);
  return reminderMinute(db, farm!.id);
});

/// The prices as entered in Settings; null is not set.
typedef Prices = ({int? eggRp, int? feedPerKgRp});

final pricesProvider = FutureProvider.autoDispose<Prices>((ref) async {
  final db = ref.watch(databaseProvider);
  await ref.watch(farmProvider.future);
  final farm = (await db.farmDao.current())!;
  return (eggRp: farm.eggPriceRp, feedPerKgRp: farm.feedPriceRp);
});

/// Where the weather is asked for (D-05); null, or a value in another shape, is
/// not set.
typedef WeatherPlace = ({String? adm4, ({double lat, double lon})? at});

final weatherPlaceProvider = FutureProvider.autoDispose<WeatherPlace>((
  ref,
) async {
  final db = ref.watch(databaseProvider);
  await ref.watch(farmProvider.future);
  final farm = (await db.farmDao.current())!;
  return (
    adm4: validAdm4(farm.adm4Code),
    at: validLocation(farm.lat, farm.lon),
  );
});

final recordControllerProvider = Provider<RecordController>(
  RecordController.new,
);

class RecordController {
  RecordController(this._ref);

  final Ref _ref;

  /// First run: the one farm row, then its parameters (through [farmProvider]).
  Future<void> createFarm(String name) async {
    await _ref
        .read(databaseProvider)
        .farmDao
        .add(FarmsCompanion(name: Value(name.trim())));
    _ref.invalidate(farmProvider);
    await _ref.read(farmProvider.future);
  }

  /// Runs one write, refreshes everything read from the records and starts the
  /// daily run (O-01). Every write of records, events or cohorts comes here.
  Future<void> write(Future<void> Function(RecordStore store) action) async {
    await action(await _ref.read(recordStoreProvider.future));
    _ref
      ..invalidate(cohortsProvider)
      ..invalidate(dayProvider)
      ..invalidate(eventsProvider);
    // Not awaited: the write is done, whatever happens to the run.
    unawaited(recompute());
  }

  /// After a restore (T1-13) any row may differ: everything is read again, the
  /// daily job is asked for at the restored time and the daily run starts.
  /// Never throws: the restore itself is done.
  Future<void> reload() async {
    _ref.invalidate(farmProvider);
    try {
      await scheduleDailyJob(replace: true);
    } catch (error, stack) {
      Logger().error('daily job not scheduled', error, stack);
    }
    unawaited(recompute());
  }

  /// Asks for the next daily job (D-07); [replace] drops the one asked for
  /// before, as after a change of the reminder time.
  Future<void> scheduleDailyJob({bool replace = false}) async {
    final farm = await _ref.read(farmProvider.future);
    if (farm == null) return;
    final db = _ref.read(databaseProvider);
    final minute = await reminderMinute(db, farm.id);
    final now = db.clock.nowUtc();
    await _ref
        .read(jobSchedulerProvider)
        .schedule(nextRun(now, minute), now: now, replace: replace);
  }

  Future<void> setReminderMinute(int minute) async {
    final farm = (await _ref.read(farmProvider.future))!;
    await _ref
        .read(databaseProvider)
        .farmDao
        .edit(farm.id, FarmsCompanion(reminderMinute: Value(minute)));
    _ref.invalidate(reminderMinuteProvider);
    await scheduleDailyJob(replace: true);
  }

  /// A price of one egg; null or 0 is not set.
  Future<void> setEggPrice(int? rp) =>
      _setPrice(FarmsCompanion(eggPriceRp: Value(rp == 0 ? null : rp)));

  /// A price of one kg of feed; null or 0 is not set.
  Future<void> setFeedPrice(int? rp) =>
      _setPrice(FarmsCompanion(feedPriceRp: Value(rp == 0 ? null : rp)));

  /// The daily run then ranks the cases that waited for the price (R3).
  Future<void> _setPrice(FarmsCompanion change) async {
    final farm = (await _ref.read(farmProvider.future))!;
    await _ref.read(databaseProvider).farmDao.edit(farm.id, change);
    _ref.invalidate(pricesProvider);
    unawaited(recompute());
  }

  /// D-05: used from the next daily job on.
  Future<void> setWeatherPlace(WeatherPlace place) async {
    await weather.setWeatherLocation(
      _ref.read(databaseProvider),
      adm4: place.adm4,
      at: place.at,
    );
    _ref.invalidate(weatherPlaceProvider);
  }

  /// The daily run (O-01), once there is a farm; throws if it fails.
  Future<void> runDaily() async {
    if (await _ref.read(farmProvider.future) == null) return;
    await (await _ref.read(dailyRunnerProvider.future)).run();
  }

  /// [runDaily] for the app: a failure is logged, never thrown.
  /// Also makes sure the next daily job is asked for.
  Future<void> recompute() async {
    try {
      await scheduleDailyJob();
    } catch (error, stack) {
      Logger().error('daily job not scheduled', error, stack);
    }
    try {
      await runDaily();
    } catch (error, stack) {
      Logger().error('daily run failed', error, stack);
    }
  }
}
