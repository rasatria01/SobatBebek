// Schema v1 (T1-03). Raw records are the source of truth; indicator_daily is a
// recomputable cache. NULL means unobserved, never 0.
import 'package:drift/drift.dart';

import '../domain/record_types.dart';
import 'converters.dart';

/// Columns every table has. The DAOs fill id and the timestamps.
mixin RecordColumns on Table {
  TextColumn get id => text()();
  TextColumn get farmId => text().references(Farms, #id)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// customConstraints must be string literals: drift reads them statically and
// silently drops a reference to a constant. `date IS date(date)` accepts only
// real calendar days written as YYYY-MM-DD.

/// At most one live row per cohort per local date.
mixin CohortDayColumns on RecordColumns {
  TextColumn get cohortId => text().references(Cohorts, #id)();
  TextColumn get date => text().map(const LocalDateConverter())();
}

/// One row in v1; its farm_id is its own id.
@DataClassName('Farm')
class Farms extends Table with RecordColumns {
  @override
  String get tableName => 'farm';

  @override
  TextColumn get farmId => text()(); // its own id, so no reference

  TextColumn get name => text()();
  TextColumn get adm4Code => text().named('adm4_code').nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();
  IntColumn get eggPriceRp => integer().nullable()();
  // D-07 (schema v2): the evening reminder, minutes after midnight in Jakarta;
  // null follows the shipped default. The check is on the column, so that
  // adding the column in a migration carries it too.
  IntColumn get reminderMinute => integer().nullable().customConstraint(
    'NULL CHECK (reminder_minute BETWEEN 0 AND 1439)',
  )();

  @override
  List<String> get customConstraints => [
    'CHECK (farm_id = id)',
    'CHECK (egg_price_rp >= 0)',
  ];
}

@DataClassName('BreedProfile')
class BreedProfiles extends Table with RecordColumns {
  @override
  String get tableName => 'breed_profile';

  TextColumn get name => text()();
  TextColumn get curveJson => text()();
  RealColumn get calibrationK => real().nullable()(); // null until fitted

  @override
  List<String> get customConstraints => ['CHECK (calibration_k > 0)'];
}

/// Age in weeks is derived from arrival_date, never stored.
@DataClassName('Cohort')
class Cohorts extends Table with RecordColumns {
  @override
  String get tableName => 'cohort';

  TextColumn get name => text()();
  TextColumn get breedProfileId =>
      text().nullable().references(BreedProfiles, #id)();
  TextColumn get arrivalDate => text().map(const LocalDateConverter())();
  IntColumn get ageAtArrivalWk => integer().nullable()();
  IntColumn get startCount => integer()();
  DateTimeColumn get closedAt =>
      dateTime().map(const UtcConverter()).nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (start_count >= 0)',
    'CHECK (age_at_arrival_wk >= 0)',
    'CHECK (arrival_date IS date(arrival_date))',
  ];
}

// Uniqueness ignores soft-deleted rows, so a deleted day can be entered again
// and the old row stays as history.
@TableIndex.sql(
  'CREATE UNIQUE INDEX daily_record_day ON daily_record (cohort_id, date) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('DailyRecord')
class DailyRecords extends Table with RecordColumns, CohortDayColumns {
  @override
  String get tableName => 'daily_record';

  // Carried from the previous day: whoever changes an earlier day must rewrite
  // the later rows (T1-08/09/10).
  IntColumn get liveStart => integer()();
  IntColumn get eggsWhole => integer().nullable()();
  IntColumn get eggsCracked => integer().nullable()();
  RealColumn get feedKg => real().nullable()();
  IntColumn get deaths => integer().nullable()();
  IntColumn get culls => integer().nullable()();
  IntColumn get added => integer().nullable()();
  TextColumn get note => text().nullable()();
  // JSON list of warnings the farmer confirmed; set by the app, so never null.
  TextColumn get flags => text().withDefault(const Constant('[]'))();

  @override
  List<String> get customConstraints => [
    'CHECK (live_start >= 0 AND eggs_whole >= 0 AND eggs_cracked >= 0 '
        'AND feed_kg >= 0 AND deaths >= 0 AND culls >= 0 AND added >= 0)',
    'CHECK (date IS date(date))',
  ];
}

@DataClassName('FarmEvent')
class Events extends Table with RecordColumns {
  @override
  String get tableName => 'event';

  // Null for a farm-wide event.
  TextColumn get cohortId => text().nullable().references(Cohorts, #id)();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get type => text().map(const CodedConverter(EventType.values))();
  TextColumn get detailsJson => text().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (date IS date(date))'];
}

@TableIndex.sql(
  'CREATE UNIQUE INDEX weather_daily_day ON weather_daily '
  '(farm_id, date, source) WHERE deleted_at IS NULL',
)
@DataClassName('WeatherDay')
class WeatherDays extends Table with RecordColumns {
  @override
  String get tableName => 'weather_daily';

  TextColumn get date => text().map(const LocalDateConverter())();
  RealColumn get tMax => real().nullable()();
  RealColumn get rainMm => real().nullable()();
  RealColumn get rhMean => real().nullable()();
  TextColumn get source =>
      text().map(const CodedConverter(WeatherSource.values))();
  DateTimeColumn get fetchedAt => dateTime().map(const UtcConverter())();

  @override
  List<String> get customConstraints => [
    'CHECK (rain_mm >= 0)',
    'CHECK (date IS date(date))',
  ];
}

/// P1 / M1 cache, rebuilt from daily_record and event.
@TableIndex.sql(
  'CREATE UNIQUE INDEX indicator_daily_day ON indicator_daily (cohort_id, date) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('IndicatorDay')
class IndicatorDays extends Table with RecordColumns, CohortDayColumns {
  @override
  String get tableName => 'indicator_daily';

  RealColumn get hdp => real().nullable()();
  RealColumn get hdp7 => real().named('hdp7').nullable()();
  RealColumn get dHdp7 => real().named('d_hdp7').nullable()();
  RealColumn get crackPct7 => real().named('crack_pct7').nullable()();
  RealColumn get feedG => real().nullable()();
  RealColumn get mort7 => real().named('mort7').nullable()();
  IntColumn get ageWk => integer().nullable()();
  RealColumn get expected => real().nullable()();
  RealColumn get residual => real().nullable()();
  RealColumn get ewma => real().nullable()();
  TextColumn get status =>
      text().map(const CodedConverter(CohortStatus.values)).nullable()();

  @override
  List<String> get customConstraints => ['CHECK (date IS date(date))'];
}

/// Versioned parameters. Content is immutable (see append_only.drift).
@TableIndex.sql(
  'CREATE UNIQUE INDEX param_set_active ON param_set (farm_id, kind) '
  'WHERE active = 1 AND deleted_at IS NULL',
)
@DataClassName('ParamSet')
class ParamSets extends Table with RecordColumns {
  @override
  String get tableName => 'param_set';

  TextColumn get kind => text().map(const CodedConverter(ParamKind.values))();
  IntColumn get version => integer()();
  TextColumn get json => text()();
  BoolColumn get active => boolean().withDefault(const Constant(false))();
  TextColumn get changedBy => text().nullable()();
  TextColumn get note => text().nullable()();

  // Not partial: a version number is never reused.
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {farmId, kind, version},
  ];

  @override
  List<String> get customConstraints => ['CHECK (version > 0)'];
}

/// Append-only (see append_only.drift); written through AuditLogWriter.
@DataClassName('AuditEntry')
class AuditEntries extends Table with RecordColumns {
  @override
  String get tableName => 'audit_log';

  DateTimeColumn get ts => dateTime().map(const UtcConverter())();
  TextColumn get kind => text()();
  TextColumn get refId => text().nullable()();
  TextColumn get payloadHash => text()();
  TextColumn get model => text().nullable()(); // null when no LLM was used
  TextColumn get paramVersion => text().nullable()();
}
