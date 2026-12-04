// Schema and migration checks (T1-03, D-07, R3). For a new version: bump
// schemaVersion, run `dart run drift_dev make-migrations`, then test the step
// here.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

import 'generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a fresh install creates exactly the committed v6 snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Fails if the tables changed without a new schema version and snapshot.
    expect(db.schemaVersion, 6);
    await verifier.migrateAndValidate(db, 6);
  });

  const farm =
      "INSERT INTO farm (id, farm_id, created_at, updated_at, name) VALUES "
      "('f', 'f', '2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', 'Uji')";

  test('D-07 R3 v1 to v5 keeps the farm and adds an unset reminder', () async {
    final old = await verifier.schemaAt(1);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    final row = (await db.farmDao.current())!;
    expect(
      (row.name, row.reminderMinute, row.feedPriceRp),
      ('Uji', null, null),
    );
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
    await verifier.migrateAndValidate(db, 6);
  });

  test('R3 v2 to v5 keeps the data and adds the empty case tables', () async {
    final old = await verifier.schemaAt(2);
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute('UPDATE farm SET reminder_minute = 600');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    expect((await db.farmDao.current())!.reminderMinute, 600);
    for (final table in <TableInfo<Table, Object?>>[
      db.cases,
      db.recommendations,
      db.referrals,
      db.decisions,
      db.outcomes,
      db.learningCounts,
    ]) {
      expect(await db.select(table).get(), isEmpty);
    }
  });

  test('R3 a v3 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(3);
    old.rawDatabase.execute('PRAGMA user_version = 2');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);
  });

  test('R2 v3 to v4 keeps the data and adds an unset feed price', () async {
    final old = await verifier.schemaAt(3);
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute('UPDATE farm SET egg_price_rp = 2000');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    final row = (await db.farmDao.current())!;
    expect((row.eggPriceRp, row.feedPriceRp), (2000, null));
    // The check came with the added column: 0 is not a price.
    await expectLater(
      db.customStatement('UPDATE farm SET feed_price_rp = 0'),
      throwsA(anything),
    );
    await db.customStatement('UPDATE farm SET feed_price_rp = 8000');
  });

  test('R2 a v4 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(4);
    old.rawDatabase.execute('PRAGMA user_version = 3');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);
  });

  test('O-06 v4 to v5 keeps the farm and adds the usage table', () async {
    final old = await verifier.schemaAt(4);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    expect((await db.farmDao.current())!.name, 'Uji');
    expect(await db.llmUsageDao.all(), isEmpty);
    // One row per model and day, and no negative count.
    const row =
        "INSERT INTO llm_usage (id, farm_id, created_at, updated_at, "
        "pacific_date, model, calls) VALUES (?, 'f', "
        "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', "
        "'2026-01-01', 'm', 1)";
    await db.customStatement(row, ['u1']);
    await expectLater(db.customStatement(row, ['u2']), throwsA(anything));
    await expectLater(
      db.customStatement('UPDATE llm_usage SET calls = -1'),
      throwsA(anything),
    );
  });

  test('O-06 a v5 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(5);
    old.rawDatabase.execute('PRAGMA user_version = 4');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);
  });

  test('M-03 v5 to v6 keeps the farm and adds the message tables', () async {
    final old = await verifier.schemaAt(5);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);

    expect((await db.farmDao.current())!.name, 'Uji');
    expect(await db.select(db.messages).get(), isEmpty);
    expect(await db.select(db.extractionRows).get(), isEmpty);
    // Facts are there exactly when they are valid.
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    await db.customStatement(
      'INSERT INTO message (id, farm_id, created_at, updated_at, role) '
      "VALUES ('m', 'f', $at, 'farmer')",
    );
    await expectLater(
      db.customStatement(
        'INSERT INTO extraction '
        '(id, farm_id, created_at, updated_at, message_id, valid) '
        "VALUES ('e', 'f', $at, 'm', 1)",
      ),
      throwsA(anything),
    );
  });

  test('M-03 a v6 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(6);
    old.rawDatabase.execute('PRAGMA user_version = 5');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 6);
  });
}
