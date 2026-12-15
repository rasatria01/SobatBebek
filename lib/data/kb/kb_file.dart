// P4 (T3-05): the starter knowledge base shipped as an asset, copied into app
// storage where SQLite can open it. Search (T3-06) reads the same copy. The app
// may be built without one, as its sources are not in git.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqlite3/sqlite3.dart';

const kbAsset = 'assets/kb/kb.sqlite';
const kbFileName = 'kb.sqlite';

/// Null if the app ships no knowledge base.
Future<ByteData?> loadKbAsset(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  return manifest.listAssets().contains(kbAsset) ? bundle.load(kbAsset) : null;
}

/// The copy of [asset] in [folder], written only if it differs and replaced
/// whole. With no asset, null, and a copy an earlier version left is removed.
File? installKb(ByteData? asset, Directory folder) {
  final file = File('${folder.path}/$kbFileName');
  if (asset == null) {
    if (file.existsSync()) file.deleteSync();
    return null;
  }
  final bytes = asset.buffer.asUint8List(
    asset.offsetInBytes,
    asset.lengthInBytes,
  );
  if (!file.existsSync() || !listEquals(file.readAsBytesSync(), bytes)) {
    folder.createSync(recursive: true);
    File('${file.path}.tmp')
      ..writeAsBytesSync(bytes, flush: true)
      ..renameSync(file.path);
  }
  return file;
}

typedef KbInfo = ({String version, int sources});

/// Throws if [file] is not a knowledge base.
KbInfo readKbInfo(File file) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    final row = db
        .select('SELECT kb_version, source_count FROM kb_meta')
        .single;
    return (
      version: row['kb_version'] as String,
      sources: row['source_count'] as int,
    );
  } finally {
    db.close();
  }
}

/// A document of the shipped guides, as the file describes it.
typedef KbListing = ({
  String title,
  String? publisher,
  String? year,
  String? licence,
});

/// The shipped documents, by title. Throws if [file] is not a knowledge base.
List<KbListing> readKbSources(File file) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    return [
      for (final row in db.select(
        'SELECT title, publisher, year, licence FROM kb_source ORDER BY title',
      ))
        (
          title: row['title'] as String,
          publisher: row['publisher'] as String?,
          year: row['year'] as String?,
          licence: row['licence'] as String?,
        ),
    ];
  } finally {
    db.close();
  }
}
