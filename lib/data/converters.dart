import 'package:drift/drift.dart';

import '../domain/record_types.dart';

/// A calendar date label (midnight UTC, see `jakartaDate`) as `YYYY-MM-DD`,
/// so text order is date order.
class LocalDateConverter extends TypeConverter<DateTime, String> {
  const LocalDateConverter();

  @override
  String toSql(DateTime value) {
    if (!value.isUtc ||
        value != DateTime.utc(value.year, value.month, value.day)) {
      // A moment here would silently land on the wrong Jakarta day.
      throw ArgumentError.value(value, 'value', 'not a date; use jakartaDate');
    }
    return value.toIso8601String().substring(0, 10);
  }

  @override
  DateTime fromSql(String fromDb) => DateTime.parse('${fromDb}T00:00:00Z');
}

/// Stores a timestamp in UTC whatever the caller passed.
class UtcConverter extends TypeConverter<DateTime, DateTime> {
  const UtcConverter();

  @override
  DateTime toSql(DateTime value) => value.toUtc();

  @override
  DateTime fromSql(DateTime fromDb) => fromDb.toUtc();
}

class CodedConverter<T extends Coded> extends TypeConverter<T, String> {
  const CodedConverter(this.values);

  final List<T> values;

  @override
  String toSql(T value) => value.code;

  @override
  T fromSql(String fromDb) => values.firstWhere((v) => v.code == fromDb);
}
