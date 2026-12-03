// Soft-delete aware access (T1-03). Reads and edits only ever see live rows.
import 'package:drift/drift.dart';

import '../database.dart';
import '../tables.dart';
import '../write_lock.dart';

class RecordDao<T extends RecordColumns, D>
    extends DatabaseAccessor<AppDatabase>
    with WaitsForWriteLock {
  RecordDao(super.attachedDatabase, this.table);

  final TableInfo<T, D> table;

  SimpleSelectStatement<T, D> selectLive() =>
      select(table)..where((t) => t.deletedAt.isNull());

  Future<D?> byId(String id) =>
      (selectLive()..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Live rows in creation order (ids are UUIDv7).
  Future<List<D>> all() =>
      (selectLive()..orderBy([(t) => OrderingTerm(expression: t.id)])).get();

  /// Inserts [row], which carries farm_id and the table's own columns, and
  /// returns the new id.
  Future<String> add(Insertable<D> row) async {
    final id = attachedDatabase.ids.next();
    await insertAs(id, row.toColumns(false));
    return id;
  }

  Future<void> insertAs(String id, Map<String, Expression> columns) {
    final now = Variable(attachedDatabase.clock.nowUtc());
    return into(table).insert(
      RawValuesInsertable({
        ...columns,
        'id': Variable(id),
        'created_at': now,
        'updated_at': now,
        'deleted_at': const Constant<DateTime>(null),
      }),
    );
  }

  /// Adds [row], or edits the live row that already has the same [key] (the
  /// columns of a partial unique index on live rows), keeping its identity.
  /// One statement, so two saves cannot both insert. [row] must carry every
  /// required column.
  Future<D> upsertLive(
    Insertable<D> row,
    List<Column> Function(T t) key,
  ) async {
    final columns = row.toColumns(false);
    final now = Variable(attachedDatabase.clock.nowUtc());
    return into(table).insertReturning(
      RawValuesInsertable({
        ...columns,
        'id': Variable(attachedDatabase.ids.next()),
        'created_at': now,
        'updated_at': now,
        'deleted_at': const Constant<DateTime>(null),
      }),
      onConflict: DoUpdate(
        (_) => RawValuesInsertable(_editable(columns)),
        target: key(table.asDslTable),
        targetCondition: (t) => t.deletedAt.isNull(),
      ),
    );
  }

  /// [row] with every nullable column it leaves out set to NULL, for saves that
  /// replace a whole row.
  Insertable<D> wholeRow(Insertable<D> row) => RawValuesInsertable({
    for (final column in table.$columns)
      if (column.$nullable && column.$name != 'deleted_at')
        column.$name: const Constant<Object>(null),
    ...row.toColumns(false),
  });

  /// Writes the columns present in [changes]; `Value(null)` marks a value as
  /// unobserved. Identity columns are ignored. False if no live row has [id].
  Future<bool> edit(String id, Insertable<D> changes) =>
      _writeLive(id, _editable(changes.toColumns(false)));

  Future<bool> softDelete(String id) {
    final now = Variable(attachedDatabase.clock.nowUtc());
    return _writeLive(id, {'deleted_at': now, 'updated_at': now});
  }

  Map<String, Expression> _editable(Map<String, Expression> columns) =>
      {...columns, 'updated_at': Variable(attachedDatabase.clock.nowUtc())}
        ..removeWhere((name, _) => _identity.contains(name));

  static const _identity = {'id', 'farm_id', 'created_at', 'deleted_at'};

  Future<bool> _writeLive(String id, Map<String, Expression> columns) async {
    final query = update(table)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return await query.write(RawValuesInsertable(columns)) > 0;
  }
}

class FarmDao extends RecordDao<$FarmsTable, Farm> {
  FarmDao(AppDatabase db) : super(db, db.farms);

  Future<Farm?> current() => selectLive().getSingleOrNull();

  /// Creates the one farm of v1; its farm_id is its own id.
  @override
  Future<String> add(Insertable<Farm> row) => transaction(() async {
    if (await current() != null) throw StateError('a farm already exists');
    final id = attachedDatabase.ids.next();
    await insertAs(id, {...row.toColumns(false), 'farm_id': Variable(id)});
    return id;
  });
}

class CohortDao extends RecordDao<$CohortsTable, Cohort> {
  CohortDao(AppDatabase db) : super(db, db.cohorts);

  /// Cohorts that are not closed.
  Future<List<Cohort>> active() =>
      (selectLive()
            ..where((t) => t.closedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.id)]))
          .get();
}

class EventDao extends RecordDao<$EventsTable, FarmEvent> {
  EventDao(AppDatabase db) : super(db, db.events);

  /// The cohort's events plus farm-wide ones, oldest first.
  Future<List<FarmEvent>> forCohort(String cohortId) =>
      (selectLive()
            ..where((t) => t.cohortId.equals(cohortId) | t.cohortId.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.date),
              (t) => OrderingTerm(expression: t.id),
            ]))
          .get();
}
