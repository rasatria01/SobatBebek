// One live row per day: daily records, the P1 indicator cache and weather.
import 'package:drift/drift.dart';

import '../converters.dart';
import '../database.dart';
import '../tables.dart';
import 'record_dao.dart';

const _date = LocalDateConverter();

class CohortDayDao<T extends CohortDayColumns, D> extends RecordDao<T, D> {
  CohortDayDao(super.attachedDatabase, super.table);

  Future<D?> forDay(String cohortId, DateTime date) =>
      (selectLive()..where(
            (t) =>
                t.cohortId.equals(cohortId) & t.date.equals(_date.toSql(date)),
          ))
          .getSingleOrNull();

  /// Live rows of a cohort by date; [from] and [to] are inclusive.
  Future<List<D>> forCohort(String cohortId, {DateTime? from, DateTime? to}) {
    final query = selectLive()
      ..where((t) => t.cohortId.equals(cohortId))
      ..orderBy([(t) => OrderingTerm(expression: t.date)]);
    if (from != null) {
      query.where((t) => t.date.isBiggerOrEqualValue(_date.toSql(from)));
    }
    if (to != null) {
      query.where((t) => t.date.isSmallerOrEqualValue(_date.toSql(to)));
    }
    return query.get();
  }

  /// Adds the row, or edits the live one for its cohort and date. Columns left
  /// out keep their stored value.
  Future<D> save(Insertable<D> row) =>
      upsertLive(row, (t) => [t.cohortId, t.date]);
}

class DailyRecordDao extends CohortDayDao<$DailyRecordsTable, DailyRecord> {
  DailyRecordDao(AppDatabase db) : super(db, db.dailyRecords);
}

class IndicatorDao extends CohortDayDao<$IndicatorDaysTable, IndicatorDay> {
  IndicatorDao(AppDatabase db) : super(db, db.indicatorDays);

  /// A recompute replaces the whole row: a column left out becomes NULL, so no
  /// stale value survives.
  @override
  Future<IndicatorDay> save(Insertable<IndicatorDay> row) async =>
      super.save(wholeRow(row));
}

class WeatherDao extends RecordDao<$WeatherDaysTable, WeatherDay> {
  WeatherDao(AppDatabase db) : super(db, db.weatherDays);

  /// One live row per farm, date and source; a newer fetch replaces the whole
  /// row, so a value it did not report becomes NULL.
  Future<WeatherDay> save(Insertable<WeatherDay> row) async =>
      upsertLive(wholeRow(row), (t) => [t.farmId, t.date, t.source]);

  /// Live rows of all sources; [from] and [to] are inclusive.
  Future<List<WeatherDay>> between(DateTime from, DateTime to) =>
      (selectLive()
            ..where(
              (t) => t.date.isBetweenValues(_date.toSql(from), _date.toSql(to)),
            )
            ..orderBy([
              (t) => OrderingTerm(expression: t.date),
              (t) => OrderingTerm(expression: t.source),
            ]))
          .get();
}
