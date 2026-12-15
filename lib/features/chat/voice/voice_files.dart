// P2 (T4-01) voice notes: where a recording lives while it exists. Only in the
// phone's temporary folder, never in the database or a backup. The file is
// deleted when it has been read for the transcription or the recording is
// cancelled, and what an app kill left is swept at the next start.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

const _folder = 'voice_notes';

/// The folder for the one recording at a time; tests point it elsewhere.
final voiceFolderProvider = Provider<Future<Directory> Function()>(
  (ref) =>
      () async => Directory('${(await getTemporaryDirectory()).path}/$_folder'),
);

/// Removes every recording left in [temp] by an app that was killed.
Future<void> clearVoiceFiles(Directory temp) async {
  final folder = Directory('${temp.path}/$_folder');
  if (await folder.exists()) await folder.delete(recursive: true);
}
