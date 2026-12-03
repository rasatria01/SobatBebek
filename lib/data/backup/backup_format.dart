// T1-13 backup file (.sbbak): a zip of the database snapshot, the media files
// and a manifest, optionally encrypted with a passphrase. A picked file is
// untrusted: only the names below are read, and sizes are bounded.
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';

const manifestEntry = 'manifest.json';
const databaseEntry = 'database.sqlite';

/// Media entries: 'media/' and plain names, none starting with a dot.
final _mediaEntry = RegExp(r'^media(/[A-Za-z0-9_\-][A-Za-z0-9_.\-]*)+$');

const _format = 'sobatbebek-backup';
const _formatVersion = 1;

/// The largest backup file read or written.
const maxBackupBytes = 100 * 1024 * 1024;

/// The largest total size of the entries once unpacked.
const maxContentBytes = 200 * 1024 * 1024;

const _maxEntries = 1000;

enum BackupProblem {
  notBackup,
  damaged,
  tooBig,
  newer,
  needsPassphrase,
  wrongPassphrase, // or the encrypted file is damaged: the two look the same
}

class BackupException implements Exception {
  const BackupException(this.problem);

  final BackupProblem problem;

  @override
  String toString() => 'BackupException(${problem.name})';
}

typedef Manifest = ({int schemaVersion, String appVersion, DateTime createdAt});

typedef BackupContent = ({
  Manifest manifest,
  Uint8List database,
  Map<String, Uint8List> media, // by entry name
});

bool isMediaEntry(String name) => _mediaEntry.hasMatch(name);

// Encrypted file: magic, salt, then AES-256-GCM nonce, ciphertext and tag, with
// the magic authenticated too. The key is Argon2id of the passphrase. These
// values belong to the magic: changing one needs a new magic, and none is read
// from the file, so a file cannot ask for more work or memory.
final _magic = ascii.encode('SBBAK-E1');
const _saltLength = 16;
const _nonceLength = 12;
const _tagLength = 16;
final _kdf = Argon2id(
  memory: 19456, // KiB
  iterations: 2,
  parallelism: 1,
  hashLength: 32,
);
final _cipher = AesGcm.with256bits();

bool isEncrypted(Uint8List file) {
  if (file.length < _magic.length) return false;
  for (var i = 0; i < _magic.length; i++) {
    if (file[i] != _magic[i]) return false;
  }
  return true;
}

/// The file's bytes. [passphrase] null writes a plain zip.
Future<Uint8List> writeBackup(
  BackupContent content, {
  String? passphrase,
}) async {
  final (:manifest, :database, :media) = content;
  final size = media.values.fold(database.length, (n, b) => n + b.length);
  if (size >= maxContentBytes || media.length + 2 > _maxEntries) {
    throw const BackupException(BackupProblem.tooBig);
  }
  final archive = Archive()
    ..add(
      ArchiveFile.string(
        manifestEntry,
        jsonEncode({
          'format': _format,
          'format_version': _formatVersion,
          'schema_version': manifest.schemaVersion,
          'app_version': manifest.appVersion,
          'created_at': manifest.createdAt.toUtc().toIso8601String(),
        }),
      ),
    )
    ..add(ArchiveFile.bytes(databaseEntry, database));
  for (final MapEntry(:key, :value) in media.entries) {
    if (!isMediaEntry(key)) throw ArgumentError.value(key, 'media');
    archive.add(ArchiveFile.bytes(key, value));
  }
  var bytes = ZipEncoder().encodeBytes(archive);
  if (passphrase != null) bytes = await _encrypt(bytes, passphrase);
  // Never write what restore would refuse.
  if (bytes.length > maxBackupBytes) {
    throw const BackupException(BackupProblem.tooBig);
  }
  return bytes;
}

Future<Uint8List> _encrypt(Uint8List clear, String passphrase) async {
  final random = Random.secure();
  final salt = [for (var i = 0; i < _saltLength; i++) random.nextInt(256)];
  final box = await _cipher.encrypt(
    clear,
    secretKey: await _kdf.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    ),
    aad: _magic,
  );
  return (BytesBuilder(copy: false)
        ..add(_magic)
        ..add(salt)
        ..add(box.concatenation()))
      .takeBytes();
}

Future<Uint8List> _decrypt(Uint8List file, String passphrase) async {
  final body = _magic.length + _saltLength;
  if (file.length < body + _nonceLength + _tagLength) {
    throw const BackupException(BackupProblem.damaged);
  }
  final key = await _kdf.deriveKeyFromPassword(
    password: passphrase,
    nonce: Uint8List.sublistView(file, _magic.length, body),
  );
  try {
    // Views, not copies: the file can be large.
    final clear = await _cipher.decrypt(
      SecretBox.fromConcatenation(
        Uint8List.sublistView(file, body),
        nonceLength: _nonceLength,
        macLength: _tagLength,
        copy: false,
      ),
      secretKey: key,
      aad: _magic,
    );
    return clear is Uint8List ? clear : Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    throw const BackupException(BackupProblem.wrongPassphrase);
  }
}

/// Reads a picked file. Throws [BackupException]; a manifest newer than
/// [schemaVersion] is refused before the database is unpacked.
Future<BackupContent> readBackup(
  Uint8List file, {
  required int schemaVersion,
  String? passphrase,
}) async {
  if (file.length > maxBackupBytes) {
    throw const BackupException(BackupProblem.tooBig);
  }
  var zip = file;
  if (isEncrypted(file)) {
    if (passphrase == null) {
      throw const BackupException(BackupProblem.needsPassphrase);
    }
    zip = await _decrypt(file, passphrase);
  }
  if (zip.length < 4 || zip[0] != 0x50 || zip[1] != 0x4b) {
    throw const BackupException(BackupProblem.notBackup);
  }
  try {
    // The directory only: nothing is unpacked before names and sizes pass.
    final headers = <String, ZipFileHeader>{};
    var total = 0;
    for (final header in ZipDirectory().headers(
      InputMemoryStream(zip),
      verify: true,
    )) {
      final name = header.filename;
      final size = header.uncompressedSize;
      if (size < 0 || size > maxContentBytes) {
        throw const BackupException(BackupProblem.tooBig);
      }
      total += size;
      if (total > maxContentBytes || headers.length >= _maxEntries) {
        throw const BackupException(BackupProblem.tooBig);
      }
      if (headers.containsKey(name) ||
          !(name == manifestEntry ||
              name == databaseEntry ||
              isMediaEntry(name))) {
        throw const BackupException(BackupProblem.damaged);
      }
      headers[name] = header;
    }

    // Unpacking stops at the declared size, and size and CRC are checked.
    Uint8List unpack(ZipFileHeader header) {
      final entry = header.file!
        ..verify = true
        ..throwOnError = true;
      final out = OutputMemoryStream();
      entry.decompress(out);
      return out.getBytes();
    }

    // No directory at all, as in a file cut short.
    if (headers.isEmpty) throw const BackupException(BackupProblem.damaged);
    final manifestHeader = headers.remove(manifestEntry);
    if (manifestHeader == null) {
      throw const BackupException(BackupProblem.notBackup);
    }
    final manifest = _manifest(unpack(manifestHeader), schemaVersion);
    final database = headers.remove(databaseEntry);
    if (database == null) throw const BackupException(BackupProblem.damaged);
    return (
      manifest: manifest,
      database: unpack(database),
      media: {for (final e in headers.entries) e.key: unpack(e.value)},
    );
  } on BackupException {
    rethrow;
  } catch (_) {
    // The decoder throws many types on a broken file.
    throw const BackupException(BackupProblem.damaged);
  }
}

Manifest _manifest(Uint8List bytes, int schemaVersion) {
  if (bytes.length > 4096) throw const BackupException(BackupProblem.damaged);
  final json = jsonDecode(utf8.decode(bytes));
  if (json is! Map || json['format'] != _format) {
    throw const BackupException(BackupProblem.notBackup);
  }
  if (json
      case {
        'format_version': final int format,
        'schema_version': final int schema,
      }
      when format > _formatVersion || schema > schemaVersion) {
    throw const BackupException(BackupProblem.newer);
  }
  if (json
      case {
        'format_version': _formatVersion,
        'schema_version': final int schema,
        'app_version': final String app,
        'created_at': final String created,
      }
      when schema >= 1) {
    return (
      schemaVersion: schema,
      appVersion: app,
      createdAt: DateTime.parse(created).toUtc(),
    );
  }
  throw const BackupException(BackupProblem.damaged);
}
