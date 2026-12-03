// K-03 groundwork (T1-07): parameter versions in param_set.
//
// A version is never edited: a change is a new version, and old ones stay
// loadable for audit replay. audit_log keeps only a payload hash, so the old
// and new values are the immutable param_set rows themselves: an entry names
// them (ref_id, param_version) and its hash covers their content.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/audit_log.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../database.dart';
import 'param_assets.dart';
import 'param_content.dart';

typedef ParamVersion = ({ParamSet row, ParamContent content});

/// changed_by of a version that came from a shipped file.
const assetAuthor = 'asset';

/// A version was added; param_version is "kind:n".
const paramAddKind = 'param_add';

/// The active version changed; ref_id is the new row and param_version is
/// "kind:old>new", or "kind:new" for the first activation.
const paramActivateKind = 'param_activate';

/// The text whose SHA-256 a param_add ([old] null) or param_activate entry
/// stores, so replay can check the rows against the log.
String paramChangePayload(ParamSet? old, ParamSet next) {
  Map<String, Object>? side(ParamSet? row) =>
      row == null ? null : {'version': row.version, 'json': row.json};
  return jsonEncode({
    'kind': next.kind.code,
    'old': side(old),
    'new': side(next),
  });
}

class ParamStore {
  ParamStore(this._db, {required this.farmId, this.blocklist});

  final AppDatabase _db;

  /// The farm row must exist before anything is written.
  final String farmId;

  /// Checks every action catalog on its way in and out (hard rule 3). Without
  /// it, adding, activating or loading one throws FormatException.
  final Blocklist? blocklist;

  /// Adds the versions of [files] that are not stored yet and picks the active
  /// one per kind: the highest shipped version on first run, then a newly
  /// shipped higher one, unless the active version did not come from a file.
  /// A version activated by hand stays until a newer file arrives.
  ///
  /// All or nothing: throws FormatException, writing nothing, if any file is
  /// malformed or changes a version that was already shipped.
  Future<void> sync(Iterable<ParamFile> files) async {
    final parsed = <(ParamKind, int), String>{};
    for (final f in files) {
      parseParams(f.kind, f.version, f.text, blocklist: blocklist);
      if (parsed.containsKey((f.kind, f.version))) {
        throw FormatException('${f.kind.code} v${f.version}: two files');
      }
      // Re-encoded, so reformatting or line endings are not a change.
      parsed[(f.kind, f.version)] = jsonEncode(jsonDecode(f.text));
    }

    await _db.transaction(() async {
      final newest = <ParamKind, int>{}; // highest version added now
      final shipped = <ParamKind, int>{}; // highest usable version in [files]
      final keys = parsed.keys.toList()..sort((a, b) => a.$2 - b.$2);
      for (final (kind, version) in keys) {
        final json = parsed[(kind, version)]!;
        final stored = await _row(kind, version);
        if (stored == null) {
          await _add(kind, version, json);
          newest[kind] = shipped[kind] = version;
        } else if (stored.changedBy == assetAuthor) {
          if (stored.json != json) {
            throw FormatException(
              '${kind.code} v$version changed after it was stored; '
              'ship a new version',
            );
          }
          if (stored.deletedAt == null) shipped[kind] = version;
        }
        // Else the number is taken by a version made on this phone: keep it.
      }

      for (final kind in {for (final (kind, _) in keys) kind}) {
        final current = await _active(kind);
        final int? target;
        if (current == null) {
          target = shipped[kind];
        } else {
          final added = newest[kind];
          target =
              current.changedBy == assetAuthor &&
                  added != null &&
                  added > current.version
              ? added
              : null;
        }
        if (target != null) await activate(kind, target);
      }
    });
  }

  /// Makes a stored version the active one and logs the change; nothing happens
  /// if it already is. Throws StateError if there is no such live version, and
  /// FormatException if its content does not parse.
  Future<void> activate(ParamKind kind, int version) =>
      _db.transaction(() async {
        final next = await _row(kind, version);
        if (next == null || next.deletedAt != null) {
          throw StateError('no ${kind.code} v$version to activate');
        }
        parseParams(kind, version, next.json, blocklist: blocklist);
        final old = await _active(kind);
        if (old?.id == next.id) return;
        await _db.paramSetDao.activate(next.id);
        await _log(
          paramActivateKind,
          next,
          old == null
              ? '${kind.code}:$version'
              : '${kind.code}:${old.version}>$version',
          paramChangePayload(old, next),
        );
      });

  /// The active version of [kind], or null before the first [sync].
  Future<ParamVersion?> active(ParamKind kind) async =>
      _parsed(await _active(kind));

  /// Any stored version, active or not, for replaying a past result.
  Future<ParamVersion?> version(ParamKind kind, int version) async =>
      _parsed(await _row(kind, version));

  ParamVersion? _parsed(ParamSet? row) => row == null
      ? null
      : (
          row: row,
          content: parseParams(
            row.kind,
            row.version,
            row.json,
            blocklist: blocklist,
          ),
        );

  Future<ParamSet?> _active(ParamKind kind) =>
      (_db.paramSetDao.selectLive()..where(
            (t) =>
                t.farmId.equals(farmId) &
                t.kind.equalsValue(kind) &
                t.active.equals(true),
          ))
          .getSingleOrNull();

  /// Soft-deleted rows included: their version number stays taken.
  Future<ParamSet?> _row(ParamKind kind, int version) =>
      (_db.select(_db.paramSets)..where(
            (t) =>
                t.farmId.equals(farmId) &
                t.kind.equalsValue(kind) &
                t.version.equals(version),
          ))
          .getSingleOrNull();

  Future<void> _add(ParamKind kind, int version, String json) async {
    await _db.paramSetDao.add(
      ParamSetsCompanion(
        farmId: Value(farmId),
        kind: Value(kind),
        version: Value(version),
        json: Value(json),
        changedBy: const Value(assetAuthor),
      ),
    );
    final row = (await _row(kind, version))!;
    await _log(
      paramAddKind,
      row,
      '${kind.code}:$version',
      paramChangePayload(null, row),
    );
  }

  Future<void> _log(
    String entryKind,
    ParamSet row,
    String paramVersion,
    String payload,
  ) => AuditLogWriter(_db).append(
    farmId: farmId,
    kind: entryKind,
    refId: row.id,
    paramVersion: paramVersion,
    payload: payload,
  );
}
