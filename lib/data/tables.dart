// Schema v1 (T1-03), v2 (D-07), v3 (R3 cases), v5 (O-06 LLM usage), v6 (M-03 messages), v7 (M4 documents). Raw records are the source of truth; indicator_daily is a
// recomputable cache. NULL means unobserved, never 0.
import 'package:drift/drift.dart';

import '../domain/reasoning/bn.dart';
import '../domain/reasoning/catalog.dart';
import '../domain/reasoning/utility.dart';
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
  // R2 (schema v4): rupiah per kg, as last entered; null is not set.
  IntColumn get feedPriceRp =>
      integer().nullable().customConstraint('NULL CHECK (feed_price_rp > 0)')();
  // P-07 (schema v10): whether the guides shipped with the app are searched.
  // Off starts the library blank; the farmer's own documents are not affected.
  BoolColumn get useBuiltinKb =>
      boolean().named('use_builtin_kb').withDefault(const Constant(true))();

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

/// R3 (schema v3): one diagnosis of one cohort. evidence_json is written at
/// opening; inputs_json and posterior_json once assessed, and together with
/// the versions in param_version they reproduce the ranking.
// The system design calls the table "case"; that is a Dart and SQL keyword the
// drift migration tooling cannot generate code for, hence "cases".
// One case per cohort and alert day, whoever opens it: the app or the job. A
// case a question opened (O-02) has the day of its data there, and takes no
// day from an alert.
@TableIndex.sql(
  'CREATE UNIQUE INDEX case_alert_day ON cases (cohort_id, alert_date) '
  'WHERE deleted_at IS NULL AND "trigger" <> \'question\'',
)
@DataClassName('CaseRecord')
class Cases extends Table with RecordColumns {
  @override
  String get tableName => 'cases';

  TextColumn get cohortId => text().references(Cohorts, #id)();
  DateTimeColumn get openedAt => dateTime().map(const UtcConverter())();
  TextColumn get trigger =>
      text().map(const CodedConverter(CaseTrigger.values))();
  // Null for a case that no alert opened.
  TextColumn get alertDate =>
      text().map(const LocalDateConverter()).nullable()();
  TextColumn get status =>
      text().map(const CodedConverter(CaseStatus.values))();
  TextColumn get evidenceJson => text()();
  TextColumn get inputsJson => text().nullable()();
  TextColumn get posteriorJson => text().nullable()();
  TextColumn get paramVersion => text()();
  // What the farmer reported, kept even while the case cannot be judged.
  TextColumn get signsJson => text().nullable()();
  // The version of the reasoning code that made the result; null until judged.
  IntColumn get engineVersion => integer().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (alert_date IS date(alert_date))',
  ];
}

/// R3: every result a case has had. Append-only (see append_only.drift).
@DataClassName('CaseRevision')
class CaseRevisions extends Table with RecordColumns {
  @override
  String get tableName => 'case_revision';

  TextColumn get caseId => text().references(Cases, #id)();
  TextColumn get inputsJson => text()();
  TextColumn get posteriorJson => text()();
  TextColumn get paramVersion => text()();
  IntColumn get engineVersion => integer()();
}

/// R2, R3: the actions offered for a case. plan_json holds only the values of
/// the template's placeholders; the text is filled and scanned when read.
@TableIndex.sql(
  'CREATE UNIQUE INDEX recommendation_rank ON recommendation (case_id, rank) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('Recommendation')
class Recommendations extends Table with RecordColumns {
  @override
  String get tableName => 'recommendation';

  TextColumn get caseId => text().references(Cases, #id)();
  IntColumn get rank => integer()();
  TextColumn get actionId =>
      text().map(const CodedConverter(ActionId.values))();
  RealColumn get eu => real().nullable()(); // null when not ranked
  TextColumn get confidence =>
      text().map(const CodedConverter(Confidence.values)).nullable()();
  TextColumn get planJson => text()();

  @override
  List<String> get customConstraints => ['CHECK (rank > 0)'];
}

/// R4: which rules fired is always kept.
@TableIndex.sql(
  'CREATE UNIQUE INDEX referral_case ON referral (case_id) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('ReferralRow')
class Referrals extends Table with RecordColumns {
  @override
  String get tableName => 'referral';

  TextColumn get caseId => text().references(Cases, #id)();
  TextColumn get ruleIds => text()(); // JSON list of rule codes
  TextColumn get pdfPath => text().nullable()();
  DateTimeColumn get sharedAt =>
      dateTime().map(const UtcConverter()).nullable()();
}

/// O-05.
@DataClassName('Decision')
class Decisions extends Table with RecordColumns {
  @override
  String get tableName => 'decision';

  TextColumn get caseId => text().references(Cases, #id)();
  TextColumn get choice =>
      text().map(const CodedConverter(DecisionChoice.values))();
  TextColumn get actionId =>
      text().map(const CodedConverter(ActionId.values)).nullable()();
  TextColumn get reason => text().nullable()(); // the farmer's own words
  DateTimeColumn get decidedAt => dateTime().map(const UtcConverter())();
}

/// O-05: one check of a decision. Null is unknown, as when records are missing.
@TableIndex.sql(
  'CREATE UNIQUE INDEX outcome_check ON outcome (decision_id, check_day) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('Outcome')
class Outcomes extends Table with RecordColumns {
  @override
  String get tableName => 'outcome';

  TextColumn get decisionId => text().references(Decisions, #id)();
  IntColumn get checkDay => integer()();
  RealColumn get hdp7Before => real().named('hdp7_before').nullable()();
  RealColumn get hdp7After => real().named('hdp7_after').nullable()();
  RealColumn get residualDelta => real().nullable()();
  BoolColumn get recovered => boolean().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (check_day > 0)'];
}

/// O-06 (schema v5): requests to each model per US Pacific day, for the quota
/// guard. Tokens are null until the service reports them.
@TableIndex.sql(
  'CREATE UNIQUE INDEX llm_usage_day ON llm_usage '
  '(farm_id, pacific_date, model) WHERE deleted_at IS NULL',
)
@DataClassName('LlmUsage')
class LlmUsages extends Table with RecordColumns {
  @override
  String get tableName => 'llm_usage';

  TextColumn get pacificDate => text().map(const LocalDateConverter())();
  TextColumn get model => text()();
  IntColumn get calls => integer().withDefault(const Constant(0))();
  IntColumn get tokensIn => integer().nullable()();
  IntColumn get tokensOut => integer().nullable()();
  IntColumn get errors429 =>
      integer().named('errors_429').withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    'CHECK (calls >= 0 AND tokens_in >= 0 AND tokens_out >= 0 '
        'AND errors_429 >= 0)',
    'CHECK (pacific_date IS date(pacific_date))',
  ];
}

/// K4 Beta counts per action and cause.
@TableIndex.sql(
  'CREATE UNIQUE INDEX learning_count_pair ON learning_count '
  '(farm_id, action_id, cause_id) WHERE deleted_at IS NULL',
)
@DataClassName('LearningCount')
class LearningCounts extends Table with RecordColumns {
  @override
  String get tableName => 'learning_count';

  TextColumn get actionId =>
      text().map(const CodedConverter(ActionId.values))();
  TextColumn get causeId => text().map(const CodedConverter(Cause.values))();
  RealColumn get alpha => real()();
  RealColumn get beta => real()();

  @override
  List<String> get customConstraints => ['CHECK (alpha >= 0 AND beta >= 0)'];
}

/// M-03 (schema v6): what was said, the farmer's own words first. Untrusted
/// text, to be scanned with the blocklist wherever it is shown; null once
/// cleared. llm_model and the tokens are for answers (T3-08);
/// audio and photos come with Phase 4.
@DataClassName('ChatMessage')
class Messages extends Table with RecordColumns {
  @override
  String get tableName => 'message';

  // Null for a message that belongs to no case.
  TextColumn get caseId => text().nullable().references(Cases, #id)();
  TextColumn get role => text().map(const CodedConverter(MessageRole.values))();
  TextColumn get body => text().named('text').nullable()();
  // R4 (O-02): a vet reply that reported red flags holds advice back until the
  // farmer saves the signs screen. [heldSigns] is a JSON list of flag codes;
  // [cohortId] null holds every cohort until one is picked.
  TextColumn get cohortId => text().nullable().references(Cohorts, #id)();
  TextColumn get heldSigns => text().nullable()();
  DateTimeColumn get releasedAt =>
      dateTime().map(const UtcConverter()).nullable()();
  TextColumn get llmModel => text().nullable()();
  IntColumn get tokensIn => integer().nullable()();
  IntColumn get tokensOut => integer().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (tokens_in >= 0 AND tokens_out >= 0)',
  ];
}

/// M-03: the facts LLM call 1 took from a message. [valid] false, with no json,
/// means there were none and the pick lists were used.
@TableIndex.sql(
  'CREATE UNIQUE INDEX extraction_message ON extraction (message_id) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('ExtractionRow')
class ExtractionRows extends Table with RecordColumns {
  @override
  String get tableName => 'extraction';

  TextColumn get messageId => text().references(Messages, #id)();
  TextColumn get json => text().nullable()();
  BoolColumn get valid => boolean()();

  @override
  List<String> get customConstraints => ['CHECK (valid = (json IS NOT NULL))'];
}

/// M4 (schema v7): a document the farmer added (T3-07 fills these). Untrusted
/// text, scanned with the blocklist at import and wherever it is shown.
@DataClassName('KbUserSource')
class KbUserSources extends Table with RecordColumns {
  @override
  String get tableName => 'kb_user_source';

  TextColumn get title => text()();
  TextColumn get publisher => text().nullable()();
  TextColumn get year => text().nullable()(); // as written
  TextColumn get origin => text().map(const CodedConverter(KbOrigin.values))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
}

/// M4: a passage of a farmer's document, split as the shipped base is
/// (lib/domain/kb). [title] and [synonyms] are indexed with it (kb_user.drift).
/// A chunk the safety scan hit is kept, but never searched or embedded. A row is
/// never replaced (kb_user.drift), so it cannot be upserted either.
@TableIndex.sql(
  'CREATE UNIQUE INDEX kb_user_chunk_place ON kb_user_chunk '
  '(source_id, ordinal) WHERE deleted_at IS NULL',
)
@DataClassName('KbUserChunk')
class KbUserChunks extends Table with RecordColumns {
  @override
  String get tableName => 'kb_user_chunk';

  /// The row id of its entry in kb_user_fts, as kb_chunk.rid in the shipped
  /// base. Given by SQLite and kept through VACUUM and restore.
  IntColumn get rid => integer()();
  TextColumn get sourceId => text().references(KbUserSources, #id)();
  IntColumn get ordinal => integer()();
  TextColumn get title => text()();
  TextColumn get heading => text()(); // empty if the document has none
  TextColumn get body => text().named('text')();
  TextColumn get topics => text()();
  TextColumn get synonyms => text()();
  TextColumn get hash => text()();
  // Little-endian float32; both null until embedded.
  BlobColumn get embedding => blob().nullable()();
  TextColumn get embedModel => text().nullable()();
  BoolColumn get excludedFromAnswers => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {rid};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {id},
  ];

  @override
  List<String> get customConstraints => [
    'CHECK (rid > 0)',
    'CHECK (ordinal > 0)',
    'CHECK ((embedding IS NULL) = (embed_model IS NULL))',
    'CHECK (excluded_from_answers = 0 OR embedding IS NULL)',
  ];
}
