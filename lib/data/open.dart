import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart';

import 'database.dart';

/// The database file on the phone. Tests pass an in-memory executor instead.
AppDatabase openAppDatabase() => AppDatabase(
  driftDatabase(
    name: 'sobat_bebek',
    native: const DriftNativeOptions(setup: shareDatabaseFile),
  ),
);

/// The app and the background job (D-07) each open the file. WAL lets one read
/// while the other writes, and a second writer waits instead of failing; drift
/// starts its transactions with the write lock (BEGIN IMMEDIATE).
void shareDatabaseFile(CommonDatabase db) {
  db.execute('PRAGMA busy_timeout = 5000');
  db.execute('PRAGMA journal_mode = WAL');
}
