// Schema and migration checks (T1-03, D-07). For a new version: bump
// schemaVersion, run `dart run drift_dev make-migrations`, then test the step
// here.
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

import 'generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a fresh install creates exactly the committed v2 snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Fails if the tables changed without a new schema version and snapshot.
    expect(db.schemaVersion, 2);
    await verifier.migrateAndValidate(db, 2);
  });

  const farm =
      "INSERT INTO farm (id, farm_id, created_at, updated_at, name) VALUES "
      "('f', 'f', '2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', 'Uji')";

  test('D-07 v1 to v2 keeps the farm and adds an unset reminder', () async {
    final old = await verifier.schemaAt(1);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final row = (await db.farmDao.current())!;
    expect((row.name, row.reminderMinute), ('Uji', null));
    // The check came with the added column.
    await expectLater(
      db.customStatement('UPDATE farm SET reminder_minute = 1440'),
      throwsA(anything),
    );
  });

  test('D-07 a step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(2);
    old.rawDatabase.execute('PRAGMA user_version = 1');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);
  });
}
