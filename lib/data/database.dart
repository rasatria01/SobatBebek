// On-device SQLite database (T1-03).
import 'package:drift/drift.dart';

import '../core/clock.dart';
import '../core/ids.dart';
import '../domain/reasoning/bn.dart';
import '../domain/reasoning/catalog.dart';
import '../domain/reasoning/utility.dart';
import '../domain/record_types.dart';
import 'cage_tables.dart';
import 'converters.dart';
import 'daos/audit_log_dao.dart';
import 'daos/cohort_day_dao.dart';
import 'daos/param_set_dao.dart';
import 'daos/record_dao.dart';
import 'database.steps.dart';
import 'tables.dart';
import 'write_lock.dart';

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
    Cases,
    CaseRevisions,
    Recommendations,
    Referrals,
    Decisions,
    Outcomes,
    LearningCounts,
    LlmUsages,
    Messages,
    ExtractionRows,
    KbUserSources,
    KbUserChunks,
    Cages,
    Placements,
    CageMoves,
  ],
  include: {'append_only.drift', 'kb/kb_user.drift'},
)
class AppDatabase extends _$AppDatabase with WaitsForWriteLock {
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
  late final caseDao = RecordDao(this, cases);
  late final caseRevisionDao = RecordDao(this, caseRevisions);
  late final recommendationDao = RecordDao(this, recommendations);
  late final referralDao = RecordDao(this, referrals);
  late final decisionDao = RecordDao(this, decisions);
  late final outcomeDao = RecordDao(this, outcomes);
  late final learningCountDao = RecordDao(this, learningCounts);
  late final llmUsageDao = RecordDao(this, llmUsages);
  late final messageDao = RecordDao(this, messages);
  late final extractionDao = RecordDao(this, extractionRows);
  late final kbUserSourceDao = RecordDao(this, kbUserSources);
  late final kbUserChunkDao = RecordDao(this, kbUserChunks);
  late final cageDao = RecordDao(this, cages);
  late final placementDao = RecordDao(this, placements);
  late final cageMoveDao = RecordDao(this, cageMoves);

  @override
  int get schemaVersion => 10;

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
        from2To3: (m, schema) async {
          await _createMissing(m, [
            schema.cases,
            schema.caseRevision,
            schema.caseRevisionNoReplace,
            schema.caseRevisionNoUpdate,
            schema.caseRevisionNoDelete,
            schema.recommendation,
            schema.referral,
            schema.decision,
            schema.outcome,
            schema.learningCount,
            schema.caseAlertDay,
            schema.recommendationRank,
            schema.referralCase,
            schema.outcomeCheck,
            schema.learningCountPair,
          ]);
        },
        from3To4: (m, schema) async {
          final added = await customSelect(
            "SELECT 1 FROM pragma_table_info('farm') "
            "WHERE name = 'feed_price_rp'",
          ).get();
          if (added.isEmpty) {
            await m.addColumn(schema.farm, schema.farm.feedPriceRp);
          }
        },
        from4To5: (m, schema) async {
          await _createMissing(m, [schema.llmUsage, schema.llmUsageDay]);
        },
        from5To6: (m, schema) async {
          await _createMissing(m, [
            schema.message,
            schema.extraction,
            schema.extractionMessage,
          ]);
        },
        from6To7: (m, schema) async {
          await _createMissing(m, [
            schema.kbUserSource,
            schema.kbUserChunk,
            schema.kbUserFts,
            schema.kbUserChunkPlace,
            schema.kbUserChunkNoReplace,
            schema.kbUserChunkNoReplacingUpdate,
            schema.kbUserChunkIndexed,
            schema.kbUserChunkReindexed,
            schema.kbUserChunkUnindexed,
          ]);
        },
        from7To8: (m, schema) async {
          for (final column in [
            schema.message.cohortId,
            schema.message.heldSigns,
            schema.message.releasedAt,
          ]) {
            final added = await customSelect(
              "SELECT 1 FROM pragma_table_info('message') WHERE name = ?",
              variables: [Variable(column.name)],
            ).get();
            if (added.isEmpty) await m.addColumn(schema.message, column);
          }
          // Cases opened by a question no longer take a day from an alert.
          await customStatement('DROP INDEX IF EXISTS case_alert_day');
          await m.create(schema.caseAlertDay);
        },
        // Kandang (D-2). Cohorts stay unplaced: nothing is made up for them.
        from8To9: (m, schema) async {
          await _createMissing(m, [
            schema.kandang,
            schema.placement,
            schema.kandangMove,
            schema.placementCage,
            schema.kandangMoveNoReplace,
            schema.kandangMoveNoUpdate,
            schema.kandangMoveNoDelete,
          ]);
        },
        // The switch for the shipped guides (D-5); on, as before.
        from9To10: (m, schema) async {
          final added = await customSelect(
            "SELECT 1 FROM pragma_table_info('farm') "
            "WHERE name = 'use_builtin_kb'",
          ).get();
          if (added.isEmpty) {
            await m.addColumn(schema.farm, schema.farm.useBuiltinKb);
          }
        },
      )(m, from, to),
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Creates those of [entities] that are not there yet.
  Future<void> _createMissing(
    Migrator m,
    List<DatabaseSchemaEntity> entities,
  ) async {
    for (final entity in entities) {
      final there = await customSelect(
        'SELECT 1 FROM sqlite_master WHERE name = ?',
        variables: [Variable(entity.entityName)],
      ).get();
      if (there.isEmpty) await m.create(entity);
    }
  }
}
