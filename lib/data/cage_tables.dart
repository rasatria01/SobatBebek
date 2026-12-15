// P1 kandang (D-2, schema v9): the kandang, which batch is in each now, and
// every time birds went in, across or out. daily_record stays the only count of
// birds: nothing here adds or removes one.
import 'package:drift/drift.dart';

import '../domain/record_types.dart';
import 'converters.dart';
import 'tables.dart';

/// A null capacity, area or type is one not given, never 0.
@DataClassName('Cage')
class Cages extends Table with RecordColumns {
  @override
  String get tableName => 'kandang';

  TextColumn get name => text()();
  IntColumn get capacity => integer().nullable()();
  RealColumn get areaM2 => real().named('area_m2').nullable()();
  TextColumn get type =>
      text().map(const CodedConverter(CageType.values)).nullable()();
  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK (capacity > 0)',
    'CHECK (area_m2 > 0)',
  ];
}

/// The batch living in a kandang now; the row is soft deleted when it leaves.
/// The index is what keeps two batches out of one kandang.
@TableIndex.sql(
  'CREATE UNIQUE INDEX placement_cage ON placement (cage_id) '
  'WHERE deleted_at IS NULL',
)
@DataClassName('Placement')
class Placements extends Table with RecordColumns {
  @override
  String get tableName => 'placement';

  TextColumn get cageId => text().references(Cages, #id)();
  TextColumn get cohortId => text().references(Cohorts, #id)();

  /// Birds put here. It counts only while the batch is in several kandang: one
  /// that has the whole batch shows the batch's live count.
  IntColumn get birds => integer()();
  TextColumn get since => text().map(const LocalDateConverter())();

  @override
  List<String> get customConstraints => [
    'CHECK (birds >= 0)',
    'CHECK (since IS date(since))',
  ];
}

/// History. No [fromCageId] is a batch placed for the first time; no
/// [toCageId] is one that left because it was closed.
@DataClassName('CageMove')
class CageMoves extends Table with RecordColumns {
  @override
  String get tableName => 'kandang_move';

  TextColumn get cohortId => text().references(Cohorts, #id)();
  @ReferenceName('movesOut')
  TextColumn get fromCageId => text().nullable().references(Cages, #id)();
  @ReferenceName('movesIn')
  TextColumn get toCageId => text().nullable().references(Cages, #id)();
  IntColumn get birds => integer()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get reason => text().nullable()(); // the farmer's own words

  /// The birds joined others of their batch in [toCageId].
  BoolColumn get merged => boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => [
    'CHECK (birds >= 0)',
    'CHECK (date IS date(date))',
    'CHECK (from_cage_id IS NOT to_cage_id)',
  ];
}
