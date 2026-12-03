import 'package:drift/drift.dart';

import '../database.dart';

/// Read and insert only: no edit or delete, and the database triggers refuse
/// both. Write through AuditLogWriter.
class AuditLogDao extends DatabaseAccessor<AppDatabase> {
  AuditLogDao(super.attachedDatabase);

  Future<void> insert(AuditEntriesCompanion entry) =>
      into(attachedDatabase.auditEntries).insert(entry);

  /// Oldest first; [refId] narrows to one referenced object.
  Future<List<AuditEntry>> entries({String? refId}) {
    final query = select(attachedDatabase.auditEntries)
      ..orderBy([(t) => OrderingTerm(expression: t.id)]);
    if (refId != null) query.where((t) => t.refId.equals(refId));
    return query.get();
  }
}
