// M3 (T4-02): where a photo comes from, behind one small interface so that
// image_picker is the only code that touches the camera and the gallery. A
// photo is read into memory and the picker's copy in the cache is deleted at
// once, so no file of a photo stays on the phone.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/logger.dart';

enum PhotoFrom { camera, gallery }

/// The phone refused the camera or the gallery.
class PhotoDenied implements Exception {
  const PhotoDenied();
}

abstract interface class PhotoSource {
  /// Up to [limit] photos as the phone has them, empty if the farmer chose
  /// none, each at most [maxSide] on its longest side (so one photo cannot
  /// fill the memory). Throws [PhotoDenied] if the phone said no.
  Future<List<Uint8List>> pick(
    PhotoFrom from, {
    required int limit,
    required int maxSide,
  });

  /// Deletes a photo the phone handed over after the app was killed while the
  /// camera was open (Android gives it back only when asked); true if there
  /// was one, for the farmer to be told.
  Future<bool> dropLeftovers();
}

class _ImagePickerSource implements PhotoSource {
  final _picker = ImagePicker();

  @override
  Future<List<Uint8List>> pick(
    PhotoFrom from, {
    required int limit,
    required int maxSide,
  }) async {
    final side = maxSide.toDouble();
    try {
      final files = switch (from) {
        PhotoFrom.camera => [
          ?await _picker.pickImage(
            source: ImageSource.camera,
            maxWidth: side,
            maxHeight: side,
          ),
        ],
        // The multiple choice needs a limit of 2 or more.
        PhotoFrom.gallery when limit < 2 => [
          ?await _picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: side,
            maxHeight: side,
          ),
        ],
        PhotoFrom.gallery => await _picker.pickMultiImage(
          limit: limit,
          maxWidth: side,
          maxHeight: side,
        ),
      };
      // Every copy goes, whatever happens to the one before it.
      final photos = <Uint8List>[];
      Object? failure;
      for (final file in files) {
        try {
          if (photos.length < limit) photos.add(await file.readAsBytes());
        } catch (error) {
          failure ??= error;
        } finally {
          await _delete(file.path);
        }
      }
      if (failure != null) throw failure;
      return photos;
    } on PlatformException catch (error) {
      if (error.code.contains('denied') || error.code.contains('access')) {
        throw const PhotoDenied();
      }
      rethrow;
    } finally {
      // The picker keeps the photo as it was taken (with its GPS place) next
      // to the resized one it hands over: those go too.
      await _sweepCache();
    }
  }

  @override
  Future<bool> dropLeftovers() async {
    var dropped = false;
    try {
      final lost = await _picker.retrieveLostData();
      for (final file in lost.files ?? const <XFile>[]) {
        dropped = true;
        await _delete(file.path);
      }
    } catch (error) {
      // Not on every platform; the sweep at start covers the rest.
      Logger().warn('lost photo not dropped: ${error.runtimeType}');
    }
    return dropped;
  }

  Future<void> _sweepCache() async {
    try {
      await clearPhotoCopies(await getTemporaryDirectory());
    } catch (error) {
      Logger().warn('photo copies not swept: ${error.runtimeType}');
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
  r'\.(jpe?g|png|webp|heic|heif|gif|avif|bmp|dng)$',
  caseSensitive: false,
);

/// A copy the picker made when it resized a photo: "scaled_" and the name of
/// the photo it came from, which for a gallery photo is not a UUID.
bool _isPickerCopy(String name) =>
    _imageFile.hasMatch(name) &&
    (_uuid.hasMatch(name) || name.startsWith('scaled_'));

/// Removes the copies image_picker left in [temp] (the cache folder on
/// Android: its camera and gallery copies are only ever written there, see
/// the plugin's file paths) when the app was killed before they were deleted,
/// and after each pick for the original it keeps beside a resized photo. A
/// camera capture is a UUID-named image file, a resized one "scaled_" and its
/// name, a gallery choice a UUID-named folder holding only images. Nothing else
/// is touched.
Future<void> clearPhotoCopies(Directory temp) async {
  if (!await temp.exists()) return;
  await for (final entry in temp.list(followLinks: false)) {
    final name = entry.uri.pathSegments.where((s) => s.isNotEmpty).last;
    try {
      if (entry is File && _isPickerCopy(name)) {
        await entry.delete();
      } else if (entry is Directory && _uuid.hasMatch(name)) {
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
