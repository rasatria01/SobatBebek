// M3 (T4-02): where a photo comes from, behind one small interface so that
// image_picker is the only code that touches the camera and the gallery. A
// photo is read into memory and the picker's copy in the cache is deleted at
// once, so no file of a photo stays on the phone.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/logger.dart';

enum PhotoFrom { camera, gallery }

/// The phone refused the camera or the gallery.
class PhotoDenied implements Exception {
  const PhotoDenied();
}

abstract interface class PhotoSource {
  /// Up to [limit] photos as the phone has them, empty if the farmer chose
  /// none. Throws [PhotoDenied] if the phone said no.
  Future<List<Uint8List>> pick(PhotoFrom from, {required int limit});

  /// Deletes a photo the phone handed over after the app was killed while the
  /// camera was open (Android gives it back only when asked).
  Future<void> dropLeftovers();
}

class _ImagePickerSource implements PhotoSource {
  final _picker = ImagePicker();

  @override
  Future<List<Uint8List>> pick(PhotoFrom from, {required int limit}) async {
    try {
      final files = switch (from) {
        PhotoFrom.camera => [
          ?await _picker.pickImage(source: ImageSource.camera),
        ],
        // The multiple choice needs a limit of 2 or more.
        PhotoFrom.gallery when limit < 2 => [
          ?await _picker.pickImage(source: ImageSource.gallery),
        ],
        PhotoFrom.gallery => await _picker.pickMultiImage(limit: limit),
      };
      final photos = <Uint8List>[];
      for (final file in files.take(limit)) {
        try {
          photos.add(await file.readAsBytes());
        } finally {
          await _delete(file.path);
        }
      }
      // Not read: the cache copy goes all the same.
      for (final file in files.skip(limit)) {
        await _delete(file.path);
      }
      return photos;
    } on PlatformException catch (error) {
      if (error.code.contains('denied') || error.code.contains('access')) {
        throw const PhotoDenied();
      }
      rethrow;
    }
  }

  @override
  Future<void> dropLeftovers() async {
    try {
      final lost = await _picker.retrieveLostData();
      for (final file in lost.files ?? const <XFile>[]) {
        await _delete(file.path);
      }
    } catch (error) {
      // Not on every platform; the sweep at start covers the rest.
      Logger().warn('lost photo not dropped: ${error.runtimeType}');
    }
  }

  Future<void> _delete(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (error) {
      Logger().warn('photo copy not deleted: ${error.runtimeType}');
    }
  }
}

final photoSourceProvider = Provider<PhotoSource>(
  (ref) => _ImagePickerSource(),
);

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}',
);
final _imageFile = RegExp(
  r'\.(jpe?g|png|webp|heic|heif)$',
  caseSensitive: false,
);

/// Removes the copies image_picker left in [temp] (the cache folder on
/// Android) when the app was killed before they were deleted: a camera capture
/// is a UUID-named image file there, a gallery choice a UUID-named folder with
/// images. Nothing else is touched. Run once at start.
Future<void> clearPhotoCopies(Directory temp) async {
  if (!await temp.exists()) return;
  await for (final entry in temp.list(followLinks: false)) {
    final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (!_uuid.hasMatch(name)) continue;
    try {
      if (entry is File && _imageFile.hasMatch(name)) {
        await entry.delete();
      } else if (entry is Directory) {
        final files = await entry.list(followLinks: false).toList();
        if (files.every((f) => f is File && _imageFile.hasMatch(f.path))) {
          await entry.delete(recursive: true);
        }
      }
    } catch (error) {
      Logger().warn('photo copy not swept: ${error.runtimeType}');
    }
  }
}
