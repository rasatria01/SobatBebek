// O-02 (D-4): picks a photo from the gallery for the chat. A photo cannot be
// read yet (T4-02), so nothing of the file is kept or sent: only that there is
// one.
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether a photo was chosen.
final chatPhotoPickerProvider = Provider<Future<bool> Function()>(
  (ref) => () async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return false;
    // The picker leaves a copy of the file in the cache.
    await FilePicker.clearTemporaryFiles();
    return true;
  },
);
