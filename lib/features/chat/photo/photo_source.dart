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
