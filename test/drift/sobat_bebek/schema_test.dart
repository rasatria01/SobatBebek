// Schema and migration checks (T1-03, D-07, R3). For a new version: bump
// schemaVersion, run `dart run drift_dev make-migrations`, then test the step
// here.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import 'generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a fresh install creates exactly the committed v10 snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Fails if the tables changed without a new schema version and snapshot.
    expect(db.schemaVersion, 10);
    await verifier.migrateAndValidate(db, 10);
  });

  const farm =
      "INSERT INTO farm (id, farm_id, created_at, updated_at, name) VALUES "
      "('f', 'f', '2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z', 'Uji')";

  test('D-07 R3 v1 to v5 keeps the farm and adds an unset reminder', () async {
    final old = await verifier.schemaAt(1);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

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
    await verifier.migrateAndValidate(db, 10);
  });

  test('R3 v2 to v5 keeps the data and adds the empty case tables', () async {
    final old = await verifier.schemaAt(2);
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute('UPDATE farm SET reminder_minute = 600');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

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
    await verifier.migrateAndValidate(db, 10);
  });

  test('R2 v3 to v4 keeps the data and adds an unset feed price', () async {
    final old = await verifier.schemaAt(3);
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute('UPDATE farm SET egg_price_rp = 2000');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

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
    await verifier.migrateAndValidate(db, 10);
  });

  test('O-06 v4 to v5 keeps the farm and adds the usage table', () async {
    final old = await verifier.schemaAt(4);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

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
    await verifier.migrateAndValidate(db, 10);
  });

  test('M-03 v5 to v6 keeps the farm and adds the message tables', () async {
    final old = await verifier.schemaAt(5);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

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
    await verifier.migrateAndValidate(db, 10);
  });

  test('M4 v6 to v7 keeps the farm and adds the document store', () async {
    final old = await verifier.schemaAt(6);
    old.rawDatabase.execute(farm);
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

    expect((await db.farmDao.current())!.name, 'Uji');
    expect(await db.kbUserSourceDao.all(), isEmpty);
    expect(await db.kbUserChunkDao.all(), isEmpty);
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    await db.customStatement(
      'INSERT INTO kb_user_source '
      '(id, farm_id, created_at, updated_at, title, origin) '
      "VALUES ('s', 'f', $at, 'Catatan', 'text')",
    );
    String chunk(String id, int ordinal, String embedding, int excluded) =>
        'INSERT INTO kb_user_chunk (id, farm_id, created_at, updated_at, '
        'source_id, ordinal, title, heading, text, topics, synonyms, hash, '
        'embedding, embed_model, excluded_from_answers) '
        "VALUES ('$id', 'f', $at, 's', $ordinal, 't', 'h', 'x', '', '', '$id', "
        '$embedding, $excluded)';
    Future<int> indexed() async =>
        (await db
                .customSelect('SELECT count(*) AS n FROM kb_user_fts')
                .getSingle())
            .read<int>('n');

    await db.customStatement(chunk('a', 1, 'NULL, NULL', 0));
    await db.customStatement(chunk('b', 2, 'NULL, NULL', 1));
    expect(await indexed(), 1);
    // An excluded chunk has no vector, a vector names its model, one chunk a
    // place.
    for (final refused in [
      chunk('c', 3, "x'00000000', 'm'", 1),
      chunk('c', 3, "x'00000000', NULL", 0),
      chunk('c', 1, 'NULL, NULL', 0),
    ]) {
      await expectLater(db.customStatement(refused), throwsA(anything));
    }
    // Nothing is replaced, which would leave an entry behind in the index.
    for (final replacing in [
      chunk('a', 3, 'NULL, NULL', 0),
      chunk('c', 1, 'NULL, NULL', 0),
    ]) {
      await expectLater(
        db.customStatement(
          replacing.replaceFirst('INSERT', 'INSERT OR REPLACE'),
        ),
        throwsA(anything),
      );
    }
    for (final change in [
      "ordinal = 1 WHERE id = 'b'",
      "id = 'a' WHERE id = 'b'",
      "rid = (SELECT rid FROM kb_user_chunk WHERE id = 'a') WHERE id = 'b'",
    ]) {
      await expectLater(
        db.customStatement('UPDATE OR REPLACE kb_user_chunk SET $change'),
        throwsA(anything),
      );
    }
    expect(await db.kbUserChunkDao.all(), hasLength(2));
    // Each entry is under its chunk's rid, also after VACUUM.
    await db.customStatement('VACUUM');
    Future<List<String>> entries() async => [
      for (final row
          in await db
              .customSelect(
                'SELECT c.id FROM kb_user_fts JOIN kb_user_chunk c '
                'ON c.rid = kb_user_fts.rowid ORDER BY c.id',
              )
              .get())
        row.read<String>('id'),
    ];
    expect(await entries(), ['a']);
    // Storing a vector leaves the index as it is.
    await db.customStatement('DELETE FROM kb_user_fts');
    await db.customStatement(
      "UPDATE kb_user_chunk SET embedding = x'00000000', embed_model = 'm' "
      "WHERE id = 'a'",
    );
    expect(await indexed(), 0);
    await db.customStatement("UPDATE kb_user_chunk SET text = 'y'");
    expect(await entries(), ['a']);

    // The index follows an edit, a soft delete and a removal.
    await db.customStatement(
      "UPDATE kb_user_chunk SET excluded_from_answers = 0 WHERE id = 'b'",
    );
    expect(await indexed(), 2);
    await db.customStatement(
      "UPDATE kb_user_chunk SET deleted_at = updated_at WHERE id = 'b'",
    );
    expect(await indexed(), 1);
    await db.customStatement("DELETE FROM kb_user_chunk WHERE id = 'a'");
    expect(await indexed(), 0);
  });

  test('R4 O-02 v7 to v8 keeps messages, which hold nothing', () async {
    final old = await verifier.schemaAt(7);
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute(
      'INSERT INTO message (id, farm_id, created_at, updated_at, role, text) '
      "VALUES ('m', 'f', '2026-01-01T00:00:00.000Z', "
      "'2026-01-01T00:00:00.000Z', 'farmer', 'Telur turun')",
    );
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

    final row = (await db.messageDao.all()).single;
    expect(
      (row.body, row.cohortId, row.heldSigns, row.releasedAt),
      ('Telur turun', null, null, null),
    );
  });

  test('R4 O-02 a v8 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(8);
    old.rawDatabase.execute('PRAGMA user_version = 7');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('M4 a v7 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(7);
    old.rawDatabase.execute('PRAGMA user_version = 6');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('D-2 v8 to v9 keeps the batch and its records, without kandang', () async {
    final old = await verifier.schemaAt(8);
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    const day = "'2026-01-02'";
    old.rawDatabase.execute(farm);
    for (final id in ['c', 'd']) {
      old.rawDatabase.execute(
        'INSERT INTO cohort (id, farm_id, created_at, updated_at, name, '
        'arrival_date, start_count) '
        "VALUES ('$id', 'f', $at, '$id', $day, 100)",
      );
    }
    old.rawDatabase.execute(
      'INSERT INTO daily_record (id, farm_id, created_at, updated_at, '
      'cohort_id, date, eggs_whole, live_start) '
      "VALUES ('r', 'f', $at, 'c', $day, 60, 100)",
    );
    // A move between cohorts, as entered before kandang.
    old.rawDatabase.execute(
      'INSERT INTO event (id, farm_id, created_at, updated_at, cohort_id, '
      'date, type, details_json) '
      "VALUES ('e', 'f', $at, 'c', $day, 'moved', "
      "'{\"count\":3,\"to_cohort_id\":\"d\"}')",
    );
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

    expect(await db.cohortDao.all(), hasLength(2));
    expect((await db.dailyRecordDao.all()).single.eggsWhole, 60);
    final event = (await db.eventDao.all()).single;
    expect(
      (event.type, event.detailsJson),
      (EventType.moved, '{"count":3,"to_cohort_id":"d"}'),
    );
    for (final table in <TableInfo<Table, Object?>>[
      db.cages,
      db.placements,
      db.cageMoves,
    ]) {
      expect(await db.select(table).get(), isEmpty);
    }

    // At most one batch in a kandang, whatever writes it.
    await db.customStatement(
      'INSERT INTO kandang (id, farm_id, created_at, updated_at, name) '
      "VALUES ('k', 'f', $at, 'Petak 1')",
    );
    String stay(String id, String cohort) =>
        'INSERT INTO placement (id, farm_id, created_at, updated_at, cage_id, '
        'cohort_id, birds, since) '
        "VALUES ('$id', 'f', $at, 'k', '$cohort', 100, $day)";
    await db.customStatement(stay('p1', 'c'));
    await expectLater(db.customStatement(stay('p2', 'd')), throwsA(anything));
    // The triggers of the history came with the step.
    await db.customStatement(
      'INSERT INTO kandang_move (id, farm_id, created_at, updated_at, '
      'cohort_id, to_cage_id, birds, date) '
      "VALUES ('m', 'f', $at, 'c', 'k', 100, $day)",
    );
    await expectLater(
      db.customStatement('DELETE FROM kandang_move'),
      throwsA(anything),
    );
    // A kandang left may be used again.
    await db.customStatement('UPDATE placement SET deleted_at = updated_at');
    await db.customStatement(stay('p2', 'd'));
  });

  test('D-2 a v9 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(9);
    old.rawDatabase.execute('PRAGMA user_version = 8');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });

  test('P-07 v9 to v10 keeps the farm and its documents, guides on', () async {
    final old = await verifier.schemaAt(9);
    const at = "'2026-01-01T00:00:00.000Z', '2026-01-01T00:00:00.000Z'";
    old.rawDatabase.execute(farm);
    old.rawDatabase.execute(
      'INSERT INTO kb_user_source (id, farm_id, created_at, updated_at, '
      "title, origin) VALUES ('s', 'f', $at, 'Catatan', 'pdf')",
    );
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);

    expect((await db.farmDao.current())!.useBuiltinKb, isTrue);
    expect((await db.kbUserSourceDao.all()).single.title, 'Catatan');
  });

  test('P-07 a v10 step another connection already ran is skipped', () async {
    final old = await verifier.schemaAt(10);
    old.rawDatabase.execute('PRAGMA user_version = 9');
    final db = AppDatabase(old.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 10);
  });
}
