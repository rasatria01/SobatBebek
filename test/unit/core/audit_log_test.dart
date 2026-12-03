// Append-only audit log (T1-03).
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/audit_log.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/database.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 3, 1, 10);
}

void main() {
  late AppDatabase db;
  late String farmId;
  late String id;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: _Clock());
    farmId = await db.farmDao.add(const FarmsCompanion(name: Value('Farm')));
    id = await AuditLogWriter(db).append(
      farmId: farmId,
      kind: 'advice',
      payload: 'abc',
      refId: 'ref',
      paramVersion: 'bn:1',
    );
  });

  tearDown(() => db.close());

  test('stores the SHA-256 of the payload and the time', () async {
    final entry = (await db.auditLogDao.entries(refId: 'ref')).single;
    expect(entry.id, id);
    // FIPS 180-2 test vector for "abc".
    expect(
      entry.payloadHash,
      'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
    );
    expect(entry.ts, DateTime.utc(2026, 3, 1, 10));
    expect(entry.paramVersion, 'bn:1');
    expect(entry.model, isNull);
    expect(await db.auditLogDao.entries(refId: 'other'), isEmpty);
  });

  test('the database refuses update, delete and replace', () async {
    final refused = throwsA(
      predicate((e) => '$e'.contains('audit_log is append-only')),
    );
    await expectLater(
      db
          .update(db.auditEntries)
          .write(const AuditEntriesCompanion(kind: Value('changed'))),
      refused,
    );
    await expectLater(db.delete(db.auditEntries).go(), refused);
    final entry = (await db.auditLogDao.entries()).single;
    await expectLater(
      db
          .into(db.auditEntries)
          .insert(
            entry.copyWith(kind: 'changed'),
            mode: InsertMode.insertOrReplace,
          ),
      refused,
    );
    // Same row addressed by rowid under a new id.
    await expectLater(
      db.customStatement(
        'INSERT OR REPLACE INTO audit_log (rowid, id, farm_id, created_at, '
        'updated_at, ts, kind, payload_hash) '
        "SELECT rowid, 'other', farm_id, created_at, updated_at, ts, "
        "'changed', payload_hash FROM audit_log",
      ),
      refused,
    );
    expect((await db.auditLogDao.entries()).single.kind, 'advice');
  });

  test('rolls back with the surrounding transaction', () async {
    await expectLater(
      db.transaction(() async {
        await AuditLogWriter(db)
            .append(farmId: farmId, kind: 'param', payload: 'x');
        throw StateError('change failed');
      }),
      throwsStateError,
    );
    expect(await db.auditLogDao.entries(), hasLength(1));
  });
}
