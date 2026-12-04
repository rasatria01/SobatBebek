// K-03 groundwork (T1-07): parameter versions in param_set.
//
// A version is never edited: a change is a new version, and old ones stay
// loadable for audit replay. audit_log keeps only a payload hash, so the old
// and new values are the immutable param_set rows themselves: an entry names
// them (ref_id, param_version) and its hash covers their content.
//
// A version edited on the phone (T2-09) is numbered above [userVersionBase] and
// is bound to the shipped version it was made from (note "base:n"). When the app
// brings a newer shipped version of that kind, the shipped one becomes active:
// the edit is kept for replay and the farmer can make a new one.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/audit_log.dart';
import '../../domain/reasoning/param_edit.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../database.dart';
import 'param_assets.dart';
import 'param_content.dart';

typedef ParamVersion = ({ParamSet row, ParamContent content});

/// One activation from the audit log; [old] is null for a first one.
typedef ParamChange = ({DateTime at, ParamSet? old, ParamSet next});

/// changed_by of a version that came from a shipped file.
const assetAuthor = 'asset';

/// changed_by of a version edited on the phone.
const userAuthor = 'user';

final _baseNote = RegExp(r'^base:([1-9]\d{0,2})$');

final _activation = RegExp(r'^([a-z]+):(?:(\d{1,9})>)?(\d{1,9})$');

/// The shipped version an edited one was made from, or null if its note does
/// not name one.
int? baseVersionOf(ParamSet row) {
  final match = _baseNote.firstMatch(row.note ?? '');
  return match == null ? null : int.parse(match[1]!);
}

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
  /// A version activated by hand stays until a newer file arrives. An edited
  /// version stays while it is still an edit of the newest shipped one.
  ///
  /// All or nothing: throws FormatException, writing nothing, if any file is
  /// malformed or changes a version that was already shipped.
  Future<void> sync(Iterable<ParamFile> files) async {
    final parsed = <(ParamKind, int), String>{};
    for (final f in files) {
      parseParams(f.kind, f.version, f.text, blocklist: blocklist);
      if (f.version > userVersionBase) {
        throw FormatException(
          '${f.kind.code} v${f.version}: numbers above $userVersionBase are '
          'for versions edited on the phone',
        );
      }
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
        } else if (current.changedBy == userAuthor) {
          target = await _isUsableEdit(current) ? null : shipped[kind];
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
  /// FormatException if its content does not parse, or it is an edit of a
  /// shipped version that is no longer the newest.
  Future<void> activate(ParamKind kind, int version) =>
      _db.transaction(() async {
        final next = await _row(kind, version);
        if (next == null || next.deletedAt != null) {
          throw StateError('no ${kind.code} v$version to activate');
        }
        parseParams(kind, version, next.json, blocklist: blocklist);
        if (next.changedBy == userAuthor && !await _isUsableEdit(next)) {
          throw FormatException('${kind.code} v$version: its base is outdated');
        }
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

  /// Stores the newest shipped version of [kind] with [values] in place of its
  /// editable numbers as a new version, and activates it. Returns its number.
  ///
  /// [from] is the id of the active version the farmer edited: StateError if
  /// another is active by now. FormatException, writing nothing, if a number is
  /// not editable or out of range.
  Future<int> saveEdited(
    ParamKind kind,
    Map<String, num> values, {
    required String from,
  }) => _db.transaction(() async {
    final base = await newestShipped(kind);
    if (base == null || (await _active(kind))?.id != from) {
      throw StateError('${kind.code} changed while it was edited');
    }
    return _addEdit(
      base,
      (json, version) => editedJson(kind, json, values, version),
    );
  });

  /// O-06 (T3-02): activates the newest shipped llm file with [choice] in it,
  /// the shipped file itself if that is what it holds. FormatException, writing
  /// nothing, for IDs the parser refuses.
  Future<void> saveLlmChoice(LlmChoice choice) => _db.transaction(() async {
    final base = await newestShipped(ParamKind.llm);
    if (base == null) throw StateError('no shipped llm');
    final shipped = jsonDecode(base.json) as Map<String, dynamic>;
    if (choice == llmChoiceOf(shipped)) {
      return activate(base.kind, base.version);
    }
    await _addEdit(
      base,
      (json, version) => llmEditedJson(json, choice, version),
    );
  });

  /// Stores what [edit] makes of the shipped [base] under the next free edit
  /// number and activates it.
  Future<int> _addEdit(
    ParamSet base,
    Map<String, dynamic> Function(Map<String, dynamic> json, int version) edit,
  ) async {
    final kind = base.kind;
    var version = userVersionBase + 1;
    for (final r in await _rows(kind)) {
      if (r.version >= version) version = r.version + 1;
    }
    final json = jsonEncode(
      edit(jsonDecode(base.json) as Map<String, dynamic>, version),
    );
    parseParams(kind, version, json, blocklist: blocklist);
    await _add(
      kind,
      version,
      json,
      author: userAuthor,
      note: 'base:${base.version}',
    );
    await activate(kind, version);
    return version;
  }

  /// Goes back to the newest shipped values of [kind].
  Future<void> activateShipped(ParamKind kind) => _db.transaction(() async {
    final base = await newestShipped(kind);
    if (base == null) throw StateError('no shipped ${kind.code}');
    await activate(kind, base.version);
  });

  /// The highest live shipped version of [kind], or null before [sync].
  Future<ParamSet?> newestShipped(ParamKind kind) async {
    ParamSet? newest;
    for (final r in await _rows(kind)) {
      if (r.changedBy == assetAuthor &&
          r.deletedAt == null &&
          (newest == null || r.version > newest.version)) {
        newest = r;
      }
    }
    return newest;
  }

  /// The shipped version that version [number] of [kind] was edited from; null
  /// if it is not an edited one. StateError if it is and its base is missing.
  Future<ParamVersion?> baseOf(ParamKind kind, int number) async {
    final row = await _row(kind, number);
    if (row?.changedBy != userAuthor) return null;
    final base = await _baseRow(row!);
    if (base == null) throw StateError('no base for ${kind.code} v$number');
    return _parsed(base);
  }

  /// Every activation of an editable kind that took up or set aside a version
  /// edited on the phone, oldest first: the change log of the expert settings.
  Future<List<ParamChange>> changes() async {
    final found = <ParamChange>[];
    for (final entry in await _db.auditLogDao.entries()) {
      if (entry.kind != paramActivateKind) continue;
      // "kind:old>new", or "kind:new" for a first activation. An entry that
      // reads otherwise, as a restored one might, is passed over.
      final match = _activation.firstMatch(entry.paramVersion ?? '');
      final kind = editableKinds.where((k) => k.code == match?[1]).firstOrNull;
      if (match == null || kind == null) continue;
      final next = await _row(kind, int.parse(match[3]!));
      final old = match[2] == null
          ? null
          : await _row(kind, int.parse(match[2]!));
      if (next != null &&
          (next.changedBy == userAuthor || old?.changedBy == userAuthor)) {
        found.add((at: entry.ts, old: old, next: next));
      }
    }
    return found;
  }

  /// The live row of [kind] that is active, as stored.
  Future<ParamSet?> activeRow(ParamKind kind) => _active(kind);

  /// Every version of [kind], soft-deleted ones included.
  Future<List<ParamSet>> _rows(ParamKind kind) => (_db.select(
    _db.paramSets,
  )..where((t) => t.farmId.equals(farmId) & t.kind.equalsValue(kind))).get();

  Future<ParamSet?> _baseRow(ParamSet edit) async {
    final number = baseVersionOf(edit);
    final base = number == null ? null : await _row(edit.kind, number);
    return base?.changedBy == assetAuthor && base?.deletedAt == null
        ? base
        : null;
  }

  Future<bool> _isUsableEdit(ParamSet row) async {
    final base = await _baseRow(row);
    if (base == null || base.id != (await newestShipped(row.kind))?.id) {
      return false;
    }
    try {
      checkEdited(row.kind, row.version, row.json, base.json);
      parseParams(row.kind, row.version, row.json, blocklist: blocklist);
      return true;
    } on FormatException {
      return false;
    }
  }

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

  Future<void> _add(
    ParamKind kind,
    int version,
    String json, {
    String author = assetAuthor,
    String? note,
  }) async {
    await _db.paramSetDao.add(
      ParamSetsCompanion(
        farmId: Value(farmId),
        kind: Value(kind),
        version: Value(version),
        json: Value(json),
        changedBy: Value(author),
        note: Value(note),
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
