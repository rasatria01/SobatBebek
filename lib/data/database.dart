// On-device SQLite database (T1-03).
import 'package:drift/drift.dart';

import '../core/clock.dart';
import '../core/ids.dart';
import '../domain/record_types.dart';
import 'converters.dart';
import 'daos/audit_log_dao.dart';
import 'daos/cohort_day_dao.dart';
import 'daos/param_set_dao.dart';
import 'daos/record_dao.dart';
import 'database.steps.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Farms,
    BreedProfiles,
    Cohorts,
    DailyRecords,
    Events,
    WeatherDays,
    IndicatorDays,
    ParamSets,
    AuditEntries,
  ],
  include: {'append_only.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor, {this.clock = const SystemClock()})
    : ids = IdGenerator(clock: clock);

  final Clock clock;
  final IdGenerator ids;

  late final farmDao = FarmDao(this);
  late final breedProfileDao = RecordDao(this, breedProfiles);
  late final cohortDao = CohortDao(this);
  late final dailyRecordDao = DailyRecordDao(this);
  late final eventDao = EventDao(this);
  late final weatherDao = WeatherDao(this);
  late final indicatorDao = IndicatorDao(this);
  late final paramSetDao = ParamSetDao(this);
  late final auditLogDao = AuditLogDao(this);

  @override
  int get schemaVersion => 2;

  // A schema change bumps schemaVersion, then `dart run drift_dev
  // make-migrations` writes the snapshot, step helpers and migration test.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // In one transaction, each step skipping what is there already: the app and
    // the background job (D-07) can both open an old file at once.
    onUpgrade: (m, from, to) => transaction(
      () => stepByStep(
        from1To2: (m, schema) async {
          final added = await customSelect(
            "SELECT 1 FROM pragma_table_info('farm') "
            "WHERE name = 'reminder_minute'",
          ).get();
          if (added.isEmpty) {
            await m.addColumn(schema.farm, schema.farm.reminderMinute);
          }
        },
      )(m, from, to),
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
