// T1-13 backup export and restore: the share sheet, the file picker and what
// the screen asks for.
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../background/reminders.dart';
import '../../core/app_version.dart';
import '../../core/clock.dart';
import '../../core/logger.dart';
import '../../data/backup/backup.dart';
import '../../data/backup/backup_format.dart';
import '../../data/converters.dart';
import '../record/providers.dart';

/// Hands a file to the share sheet.
final backupShareProvider = Provider<Future<ShareResultStatus> Function(File)>(
  (ref) =>
      (file) async => (await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/octet-stream')],
        ),
      )).status,
);

/// Opens the system file picker; null if nothing was chosen. Throws
/// [BackupException] for a file too large to read.
final backupPickerProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    // Any type: Android knows nothing about .sbbak.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      // Counted while reading: a file source may not report a size.
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.readAsByteStream()) {
        bytes.add(chunk);
        if (bytes.length > maxBackupBytes) {
          throw const BackupException(BackupProblem.tooBig);
        }
      }
      return bytes.takeBytes();
    } finally {
      // The picker leaves a copy of the file in the cache.
      await FilePicker.clearTemporaryFiles();
    }
  },
);

final backupControllerProvider = Provider<BackupController>(
  BackupController.new,
);

class BackupController {
  BackupController(this._ref);

  final Ref _ref;

  /// Makes a backup and opens the share sheet. It counts as made only when the
  /// phone reports that a target was chosen.
  Future<ShareResultStatus> export(String? passphrase) async {
    final db = _ref.read(databaseProvider);
    final share = _ref.read(backupShareProvider);
    final farm = (await _ref.read(farmProvider.future))!;
    final bytes = await exportBackup(
      db,
      appVersion: appVersion,
      passphrase: passphrase,
    );
    final temp = await Directory.systemTemp.createTemp(shareTempPrefix);
    try {
      final date = const LocalDateConverter().toSql(db.clock.today());
      final file = File('${temp.path}/sobatbebek-$date.sbbak');
      await file.writeAsBytes(bytes, flush: true);
      final status = await share(file);
      if (status == ShareResultStatus.success) {
        try {
          await recordBackup(db, farm.id);
        } catch (error, stack) {
          // The file is out; only the next reminder comes early.
          Logger().error('backup not recorded', error, stack);
        }
      }
      return status;
    } finally {
      await deleteQuietly(temp);
    }
  }

  Future<PreparedRestore> prepare(Uint8List file, String? passphrase) async =>
      prepareRestore(
        file,
        live: _ref.read(databaseProvider),
        params: await _ref.read(paramFilesProvider.future),
        blocklist: await _ref.read(blocklistProvider.future),
        appVersion: appVersion,
        passphrase: passphrase,
      );

  /// Throws, with the data unchanged, if the restore cannot be done.
  Future<void> restore(PreparedRestore prepared) async {
    await prepared.apply(_ref.read(databaseProvider));
    await _ref.read(recordControllerProvider).reload();
  }
}
