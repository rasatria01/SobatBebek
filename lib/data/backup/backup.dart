// T1-13 backup export and restore. Offline, no LLM. API keys are never part of
// a backup: only the database and the media folder are read, never secure
// storage.
//
// A restore never moves or replaces the database file. The picked file is
// unpacked and migrated in a temporary folder, its rows are copied into a fresh
// database made by this app (so nothing else in the file, such as a trigger,
// gets in), and that is written into the live file with SQLite's backup API, in
// one transaction. A failure leaves the current data as it was, and the app and
// the background job (D-07) never hold an old file. The data being replaced is
// kept in one file beside the database, [preRestoreName].
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../background/reminders.dart';
import '../../core/clock.dart';
import '../../core/logger.dart';
import '../../domain/kb/chunker.dart';
import '../../domain/reasoning/param_edit.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../case_service.dart';
import '../daily_runner.dart';
import '../database.dart';
import '../extraction_service.dart' show verifyMessages;
import '../params/param_assets.dart';
import '../params/param_content.dart';
import '../params/param_store.dart';
import '../record_store.dart';
import 'backup_format.dart';

/// Photos and the like are kept in this folder beside the database file.
const mediaFolder = 'media';

/// The data as it was before the last restore, beside the database file. One
/// slot, replaced by every restore, and never part of a backup.
const preRestoreName = 'pre-restore.sqlite';

const _tempPrefix = 'sbbackup_';

/// The temporary folder of a file being shared.
const shareTempPrefix = 'sbshare_';

/// Cleaning up never fails what was done before it: a committed restore or a
/// shared backup stays a success. What is left goes at the next app start.
Future<void> deleteQuietly(FileSystemEntity entry) async {
  try {
    await entry.delete(recursive: true);
  } catch (error, stack) {
    Logger().error('temporary file not deleted', error, stack);
  }
}

/// Removes from [folders] what a backup or restore cut short has left, and the
/// share sheet's copy of the last shared file. For app start only.
Future<void> clearBackupLeftovers(Iterable<Directory> folders) async {
  for (final folder in folders) {
    try {
      for (final entry in await folder.list(followLinks: false).toList()) {
        final name = entry.path.split(RegExp(r'[/\\]')).last;
        if (entry is Directory &&
            (name == 'share_plus' ||
                name.startsWith(_tempPrefix) ||
                name.startsWith(shareTempPrefix))) {
          await deleteQuietly(entry);
        }
      }
    } catch (error, stack) {
      Logger().error('temporary folder not cleared', error, stack);
    }
  }
}

/// The bytes of a backup of [db]. [passphrase] null leaves it unencrypted.
Future<Uint8List> exportBackup(
  AppDatabase db, {
  required String appVersion,
  String? passphrase,
}) async {
  final temp = await Directory.systemTemp.createTemp(_tempPrefix);
  try {
    // A consistent copy, whatever the app or the background job is writing.
    final snapshot = File('${temp.path}/$databaseEntry');
    await db.customStatement('VACUUM INTO ?', [snapshot.path]);
    return await _write((
      manifest: (
        schemaVersion: db.schemaVersion,
        appVersion: appVersion,
        createdAt: db.clock.nowUtc(),
      ),
      database: await snapshot.readAsBytes(),
      media: await _readMedia(await _databaseFile(db)),
    ), passphrase);
  } finally {
    await deleteQuietly(temp);
  }
}

// Zipping and key derivation take seconds on a phone. Top level, so that the
// isolate is sent only what is listed here.
Future<Uint8List> _write(BackupContent content, String? passphrase) =>
    Isolate.run(() => writeBackup(content, passphrase: passphrase));

Future<BackupContent> _read(Uint8List file, int version, String? passphrase) =>
    Isolate.run(
      () => readBackup(file, schemaVersion: version, passphrase: passphrase),
    );

/// A backup that passed every check and waits for the farmer's yes. It is held
/// in memory: Android may empty the temporary folder while the question is up.
class PreparedRestore {
  PreparedRestore._(
    this._database,
    this._media, {
    required this.createdAt,
    required this.farmName,
    required this.cohorts,
    required this.records,
  });

  final Uint8List _database;
  final Map<String, Uint8List> _media;

  final DateTime createdAt;
  final String farmName;
  final int cohorts;
  final int records;

  /// Replaces everything in [live] with the backup, after keeping a copy of it
  /// in [preRestoreName]. All or nothing: a failure throws and leaves the data
  /// as it was, also when the database is busy for [wait] before the write.
  Future<void> apply(
    AppDatabase live, {
    Duration wait = const Duration(seconds: 30),
  }) async {
    final target = await _databaseFile(live);
    if (target == null) throw StateError('the database is not a file');
    final temp = await Directory.systemTemp.createTemp(_tempPrefix);
    final added = <File>[];
    try {
      final source = File('${temp.path}/$databaseEntry');
      await source.writeAsBytes(_database, flush: true);
      await _keepCurrent(live, target);
      await _addMedia(target, _media, added);
      // Logged in the copy, so the entry arrives with the data or not at all.
      final copy = _openCopy(source, live.clock);
      try {
        final farm = (await copy.farmDao.current())!;
        await recordRestore(copy, farm.id, createdAt);
        // Last, so as few requests as can be are counted in between.
        await _keepUsage(live, copy, farm.id);
      } finally {
        await copy.close();
      }
      await _overwrite(source.path, target.path, wait);
    } catch (_) {
      for (final file in added) {
        if (await file.exists()) await deleteQuietly(file);
      }
      rethrow;
    } finally {
      await deleteQuietly(temp);
    }
  }
}

/// Checks [file] and builds the database it would restore, without touching
/// [live]. Throws [BackupException] for a file that cannot be restored.
/// [params] are the shipped parameter files and [blocklist] checks the action
/// catalog among them. A file from a newer [appVersion]
/// that cannot be read is reported as newer, not damaged.
Future<PreparedRestore> prepareRestore(
  Uint8List file, {
  required AppDatabase live,
  required List<ParamFile> params,
  required Blocklist blocklist,
  required String appVersion,
  String? passphrase,
}) async {
  final content = await _read(file, live.schemaVersion, passphrase);
  final temp = await Directory.systemTemp.createTemp(_tempPrefix);
  try {
    final staged = File('${temp.path}/staged.sqlite');
    await staged.writeAsBytes(content.database, flush: true);
    _checkSnapshot(staged, content.manifest.schemaVersion);
    // An older schema is migrated here, on the temporary copy.
    final old = _openCopy(staged, live.clock);
    try {
      await old.customSelect('SELECT 1').get();
    } finally {
      await old.close();
    }
    final cleanFile = File('${temp.path}/clean.sqlite');
    final clean = _openCopy(cleanFile, live.clock);
    final ({String farmName, int cohorts, int records}) summary;
    try {
      await _copyRows(clean, staged);
      summary = await _verify(clean, params, blocklist);
    } finally {
      await clean.close();
    }
    await _dryRun(
      await cleanFile.copy('${temp.path}/dry.sqlite'),
      live.clock,
      blocklist,
    );
    return PreparedRestore._(
      await cleanFile.readAsBytes(),
      content.media,
      createdAt: content.manifest.createdAt,
      farmName: summary.farmName,
      cohorts: summary.cohorts,
      records: summary.records,
    );
  } catch (error, stack) {
    // A full disk says nothing about the file.
    if (error is FileSystemException ||
        error is SqliteException && error.resultCode == SqlError.SQLITE_FULL) {
      rethrow;
    }
    if (error is! BackupException) {
      Logger().error('backup not restorable', error, stack);
    }
    if (_isNewer(content.manifest.appVersion, appVersion)) {
      throw const BackupException(BackupProblem.newer);
    }
    if (error is BackupException) rethrow;
    throw const BackupException(BackupProblem.damaged);
  } finally {
    await deleteQuietly(temp);
  }
}

/// Compares versions such as 1.2.0+3; false if either cannot be read.
bool _isNewer(String version, String than) {
  List<int?> parts(String v) =>
      v.split(RegExp(r'[.+]')).map(int.tryParse).toList();
  final a = parts(version), b = parts(than);
  if (a.contains(null) || b.contains(null)) return false;
  for (var i = 0; i < a.length || i < b.length; i++) {
    final diff = (i < a.length ? a[i]! : 0) - (i < b.length ? b[i]! : 0);
    if (diff != 0) return diff > 0;
  }
  return false;
}

/// The daily run and the reminders, without notifications, on a throwaway copy:
/// they read the audit log and the stored JSON as the app will.
Future<void> _dryRun(File copy, Clock clock, Blocklist blocklist) async {
  final db = _openCopy(copy, clock);
  try {
    final farm = (await db.farmDao.current())!;
    await DailyRunner(
      db,
      farmId: farm.id,
      notify: (_) async => false,
      blocklist: blocklist,
    ).run();
    await sendReminders(db, farmId: farm.id, notify: (_) async => false);
  } finally {
    await db.close();
  }
}

AppDatabase _openCopy(File file, Clock clock) => AppDatabase(
  NativeDatabase(
    file,
    setup: (db) => db.execute('PRAGMA trusted_schema = OFF'),
  ),
  clock: clock,
);

void _checkSnapshot(File file, int schemaVersion) {
  final db = sqlite3.open(file.path);
  try {
    db.execute('PRAGMA trusted_schema = OFF');
    // Version 0 would be taken for an empty file and filled with new tables.
    if (db.userVersion != schemaVersion ||
        db.select('PRAGMA quick_check(1)').single.values.single != 'ok') {
      throw const BackupException(BackupProblem.damaged);
    }
  } finally {
    db.close();
  }
}

/// Copies every row of [staged] into the empty [clean], under this app's own
/// constraints.
Future<void> _copyRows(AppDatabase clean, File staged) async {
  await clean.customStatement('PRAGMA foreign_keys = OFF');
  await clean.customStatement('ATTACH DATABASE ? AS src', [staged.path]);
  await clean.transaction(() async {
    for (final table in clean.allTables) {
      // A full-text index is not copied: its triggers fill it from the rows.
      if (table is VirtualTableInfo) continue;
      final name = table.actualTableName;
      final found = await clean
          .customSelect(
            'SELECT sql FROM src.sqlite_master WHERE name = ?',
            variables: [Variable(name)],
          )
          .getSingleOrNull();
      // A view or a virtual table is not one of this app's tables.
      if (found?.read<String?>('sql')?.startsWith('CREATE TABLE') != true) {
        throw const BackupException(BackupProblem.damaged);
      }
      final columns = [for (final c in table.$columns) '"${c.$name}"']
          .join(',');
      await clean.customStatement(
        'INSERT INTO main."$name" ($columns) SELECT $columns FROM src."$name"',
      );
    }
    if ((await clean.customSelect('PRAGMA main.foreign_key_check').get())
        .isNotEmpty) {
      throw const BackupException(BackupProblem.damaged);
    }
  });
  await clean.customStatement('DETACH DATABASE src');
  await clean.customStatement('PRAGMA foreign_keys = ON');
}

/// Reads the copy the way the app will, so that a restore cannot leave data the
/// app fails to open.
Future<({String farmName, int cohorts, int records})> _verify(
  AppDatabase clean,
  List<ParamFile> params,
  Blocklist blocklist,
) async {
  // A path a screen may open or share is not taken from a file: the summary is
  // made again.
  await clean.customStatement(
    'UPDATE referral SET pdf_path = NULL, shared_at = NULL',
  );
  // O-06: quota counts are not taken from a file, which could hold the app in
  // saving mode or hand it calls it does not have. This phone's own counts of
  // today go in when the restore is applied.
  await clean.delete(clean.llmUsages).go();
  for (final table in clean.allTables) {
    await clean.select(table).get();
  }
  final farm = await clean.farmDao.current();
  if (farm == null) throw const BackupException(BackupProblem.damaged);
  // Parameters decide what the app says, so only shipped ones come in, and
  // edits of them (T2-09) that differ in editable numbers only, each within
  // the range its parser and its limit allow.
  final shipped = {
    for (final p in params) (p.kind, p.version): jsonEncode(jsonDecode(p.text)),
  };
  for (final row in await clean.select(clean.paramSets).get()) {
    // The app never deletes a version, so a deleted one is not its own.
    if (row.farmId != farm.id || row.deletedAt != null) {
      throw const BackupException(BackupProblem.damaged);
    }
    if (row.changedBy == assetAuthor &&
        shipped[(row.kind, row.version)] == row.json) {
      continue;
    }
    final base = shipped[(row.kind, baseVersionOf(row))];
    if (row.changedBy != userAuthor || base == null) {
      throw const BackupException(BackupProblem.damaged);
    }
    // Both throw FormatException, which refuses the file.
    checkEdited(row.kind, row.version, row.json, base);
    parseParams(row.kind, row.version, row.json, blocklist: blocklist);
  }
  // M4: the farmer's documents are scanned again, as at import.
  await _rescanDocuments(clean, blocklist);
  // The stored JSON that only screens read.
  for (final record in await clean.dailyRecordDao.all()) {
    confirmedFlags(record);
  }
  for (final event in await clean.eventDao.all()) {
    final details = event.detailsJson;
    if (details != null && jsonDecode(details) is! Map<String, dynamic>) {
      throw const BackupException(BackupProblem.damaged);
    }
  }
  final store = ParamStore(clean, farmId: farm.id, blocklist: blocklist);
  await store.sync(params);
  for (final kind in ParamKind.values) {
    await store.active(kind);
  }
  // D-2: a stay is in a kandang in use, of a batch still open.
  final stray = await clean
      .customSelect(
        'SELECT 1 FROM placement p '
        'JOIN kandang k ON k.id = p.cage_id '
        'JOIN cohort c ON c.id = p.cohort_id '
        'WHERE p.deleted_at IS NULL AND (k.deleted_at IS NOT NULL '
        'OR c.deleted_at IS NOT NULL OR c.closed_at IS NOT NULL) LIMIT 1',
      )
      .get();
  if (stray.isNotEmpty) throw const BackupException(BackupProblem.damaged);
  // Kandang, placements and moves read back as the screens read them.
  await RecordStore(clean, farmId: farm.id).cages.read();
  // R3: every stored case reads back consistently, and no stored text could put
  // blocked wording on screen.
  await CaseService(clean, farmId: farm.id, blocklist: blocklist).verify();
  // M-03: stored facts read back, and messages hold nothing blocked.
  await verifyMessages(clean, blocklist);
  return (
    farmName: farm.name,
    cohorts: (await clean.cohortDao.all()).length,
    records: (await clean.dailyRecordDao.all()).length,
  );
}

/// Hard rule 3: a chunk the scan hits, or of a document whose description it
/// hits, or on either side of a cut a blocked phrase runs over, is kept but
/// excluded from answers. It is not refused, so that a newer blocklist cannot
/// make an old backup unrestorable.
Future<void> _rescanDocuments(AppDatabase clean, Blocklist blocklist) async {
  bool hit(List<String?> fields) =>
      fields.any((f) => f != null && blocklist.refusesImported(f));
  final refused = {
    for (final s in await clean.select(clean.kbUserSources).get())
      if (hit([s.title, s.publisher, s.year])) s.id,
  };
  final chunks =
      await (clean.select(clean.kbUserChunks)..orderBy([
            (t) => OrderingTerm(expression: t.sourceId),
            (t) => OrderingTerm(expression: t.ordinal),
          ]))
          .get();
  final hits = {
    for (final c in chunks)
      if (refused.contains(c.sourceId) ||
          hit([c.title, c.heading, c.body, c.synonyms, c.topics]))
        c.rid,
  };
  final live = [
    for (final c in chunks)
      if (c.deletedAt == null) c,
  ];
  for (var i = 1; i < live.length; i++) {
    final first = live[i - 1], second = live[i];
    if (first.sourceId == second.sourceId &&
        blockedAcrossChunks(
          (heading: first.heading, text: first.body),
          (heading: second.heading, text: second.body),
          blocklist,
        )) {
      hits.addAll([first.rid, second.rid]);
    }
  }
  for (final c in chunks) {
    if (c.excludedFromAnswers || !hits.contains(c.rid)) continue;
    await (clean.update(
      clean.kbUserChunks,
    )..where((t) => t.rid.equals(c.rid))).write(
      KbUserChunksCompanion(
        excludedFromAnswers: const Value(true),
        embedding: const Value(null),
        embedModel: const Value(null),
        updatedAt: Value(clean.clock.nowUtc()),
      ),
    );
  }
}

// Top level for the same reason as [_write]; waiting for a lock blocks.
Future<void> _overwrite(String from, String to, Duration wait) =>
    Isolate.run(() async {
      final source = sqlite3.open(from, mode: OpenMode.readOnly);
      try {
        final target = sqlite3.open(to, mode: OpenMode.readWrite);
        try {
          target.execute('PRAGMA busy_timeout = ${wait.inMilliseconds}');
          // Fails if another writer keeps the lock longer than the timeout.
          // The backup below has no deadline of its own: should a writer get
          // in after this probe, it retries until that writer is done.
          target
            ..execute('BEGIN IMMEDIATE')
            ..execute('ROLLBACK');
          // Every page in one step, which is one transaction on the target.
          await source.backup(target, nPage: -1).drain<void>();
        } finally {
          target.close();
        }
      } finally {
        source.close();
      }
    });

/// O-06: today's quota counts belong to the key on this phone, not to the data,
/// so they stay through a restore, under the restored farm.
Future<void> _keepUsage(AppDatabase live, AppDatabase copy, String farm) async {
  final today = pacificDate(live.clock.nowUtc());
  final rows =
      await (live.llmUsageDao.selectLive()
            ..where((t) => t.pacificDate.equalsValue(today)))
          .get();
  for (final row in rows) {
    await copy.into(copy.llmUsages).insert(row.copyWith(farmId: farm));
  }
}

Future<void> _keepCurrent(AppDatabase live, File database) async {
  final slot = '${database.parent.path}/$preRestoreName';
  // Written aside first, so a failure keeps the previous copy.
  final next = File('$slot.new');
  if (await next.exists()) await next.delete();
  await live.customStatement('VACUUM INTO ?', [next.path]);
  await next.rename(slot);
}

/// The [mediaFolder] of [db]; null for a database in memory.
Future<Directory?> mediaDirectory(AppDatabase db) async {
  final file = await _databaseFile(db);
  return file == null ? null : Directory('${file.parent.path}/$mediaFolder');
}

/// The file [db] is stored in; null for a database in memory.
Future<File?> _databaseFile(AppDatabase db) async {
  final row = await db
      .customSelect("SELECT file FROM pragma_database_list WHERE name = 'main'")
      .getSingle();
  final path = row.read<String?>('file');
  return path == null || path.isEmpty ? null : File(path);
}

Future<Map<String, Uint8List>> _readMedia(File? database) async {
  if (database == null) return const {};
  final root = database.parent;
  final folder = Directory('${root.path}/$mediaFolder');
  if (!await folder.exists()) return const {};
  final media = <String, Uint8List>{};
  var size = 0;
  await for (final entry in folder.list(recursive: true, followLinks: false)) {
    if (entry is! File) continue;
    final name = entry.path
        .substring(root.path.length + 1)
        .replaceAll(r'\', '/');
    if (!isMediaEntry(name)) continue;
    // Checked before reading, so a huge folder is not loaded first.
    size += await entry.length();
    if (size >= maxContentBytes) {
      throw const BackupException(BackupProblem.tooBig);
    }
    media[name] = await entry.readAsBytes();
  }
  return media;
}

// ponytail: files are only added, never replaced or removed, so a failed
// restore cannot harm current ones. Whoever writes media names files by id.
// Referral summaries (O-04) are never read back: each share writes anew.
Future<void> _addMedia(
  File database,
  Map<String, Uint8List> media,
  List<File> added,
) async {
  for (final MapEntry(key: name, value: bytes) in media.entries) {
    final file = File('${database.parent.path}/$name');
    if (await file.exists()) continue;
    await file.parent.create(recursive: true);
    added.add(file);
    await file.writeAsBytes(bytes, flush: true);
  }
}
