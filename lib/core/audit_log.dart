// Append-only audit log writer (T1-03).
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../data/database.dart';

class AuditLogWriter {
  AuditLogWriter(this._db);

  final AppDatabase _db;

  /// Appends one entry and returns its id. Only the SHA-256 of [payload] is
  /// stored, never the payload. Failures throw, so a surrounding transaction
  /// rolls back instead of leaving a change without its entry.
  Future<String> append({
    required String farmId,
    required String kind,
    required String payload,
    String? refId,
    String? model,
    String? paramVersion,
  }) async {
    final id = _db.ids.next();
    final now = _db.clock.nowUtc();
    await _db.auditLogDao.insert(
      AuditEntriesCompanion.insert(
        id: id,
        farmId: farmId,
        createdAt: now,
        updatedAt: now,
        ts: now,
        kind: kind,
        refId: Value(refId),
        payloadHash: sha256.convert(utf8.encode(payload)).toString(),
        model: Value(model),
        paramVersion: Value(paramVersion),
      ),
    );
    return id;
  }
}
