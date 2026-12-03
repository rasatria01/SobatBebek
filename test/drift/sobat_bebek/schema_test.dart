// Schema and migration checks (T1-03). For schema v2: bump schemaVersion, run
// `dart run drift_dev make-migrations`, then test startAt(1) -> 2 here.
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

import 'generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a fresh install creates exactly the committed v1 snapshot', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Fails if the tables changed without a new schema version and snapshot.
    expect(db.schemaVersion, 1);
    await verifier.migrateAndValidate(db, 1);
  });
}
