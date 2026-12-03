import 'package:drift/drift.dart';

import '../../domain/record_types.dart';
import '../database.dart';
import 'record_dao.dart';

/// Versions are added with [add]; the content of a version never changes.
class ParamSetDao extends RecordDao<$ParamSetsTable, ParamSet> {
  ParamSetDao(AppDatabase db) : super(db, db.paramSets);

  Future<ParamSet?> active(ParamKind kind) =>
      (selectLive()
            ..where((t) => t.kind.equalsValue(kind) & t.active.equals(true)))
          .getSingleOrNull();

  /// Makes [id] the only active version of its kind. False if no live row has
  /// [id].
  Future<bool> activate(String id) => transaction(() async {
    final target = await byId(id);
    if (target == null) return false;
    final current = await active(target.kind);
    if (current != null && current.id != id) {
      await edit(current.id, const ParamSetsCompanion(active: Value(false)));
    }
    return edit(id, const ParamSetsCompanion(active: Value(true)));
  });
}
