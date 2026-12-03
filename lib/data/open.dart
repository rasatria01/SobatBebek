import 'package:drift_flutter/drift_flutter.dart';

import 'database.dart';

/// The database file on the phone. Tests pass an in-memory executor instead.
AppDatabase openAppDatabase() =>
    AppDatabase(driftDatabase(name: 'sobat_bebek'));
