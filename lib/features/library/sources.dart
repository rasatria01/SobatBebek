// P-07 (T3-07): where a document comes from: a PDF, Word or text file from the
// system file picker (photos are no longer offered, D-5), and the text layer of a PDF, read on the phone (pdfrx). A picked
// file is untrusted: its size, pages, pixels and text are bounded, and nothing of
// it is logged. A photo is written anew as it is picked, so that nothing hidden
// in the file, such as the place it was taken, can be sent. No network.
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import '../../core/logger.dart';
import '../../domain/kb/library.dart';

/// Runs [work] away from the screen's isolate, so that reading, splitting and
/// scanning a large document does not stop the screen. Tests run it in place.
typedef Offload = Future<R> Function<R>(R Function() work);

final offloadProvider = Provider<Offload>(
  (ref) =>
      <R>(work) => Isolate.run(work),
);

/// A chosen file; [bytes] is null when it is too large to read.
typedef PickedFile = ({String name, Uint8List? bytes});

typedef Photo = ({Uint8List bytes, String mimeType});

enum PhotoProblem { tooMany, tooBig, notImage }

/// [photos] is empty if there is a [problem].
typedef PickedPhotos = ({List<Photo> photos, PhotoProblem? problem});

enum PdfProblem { locked, unreadable, tooManyPages, tooMuchText }

class PdfReadException implements Exception {
  const PdfReadException(this.problem);

  final PdfProblem problem;

  @override
  String toString() => 'PdfReadException(${problem.name})';
}

/// Counted while reading: a file source may not report a size.
Future<Uint8List?> _bounded(PlatformFile file, int max) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    bytes.add(chunk);
    if (bytes.length > max) return null;
  }
  return bytes.takeBytes();
}

/// Null if nothing was chosen; a PDF, Word or text file of at most the limit.
final filePickerProvider =
    Provider<Future<PickedFile?> Function(LibraryParams)>(
      (ref) => (params) async {
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'docx', 'txt'],
        );
        if (file == null) return null;
        try {
          return (
            name: file.name,
            bytes: await _bounded(file, params.maxFileBytes),
          );
        } finally {
          // The picker leaves a copy of the file in the cache.
          await FilePicker.clearTemporaryFiles();
        }
      },
    );

/// Null if nothing was chosen. Choosing sends nothing anywhere.
final photoPickerProvider =
    Provider<Future<PickedPhotos?> Function(LibraryParams)>(
      (ref) => (params) async {
        final files = await FilePicker.pickFiles(type: FileType.image);
        if (files.isEmpty) return null;
        PickedPhotos refused(PhotoProblem problem) =>
            (photos: const <Photo>[], problem: problem);
        try {
          if (files.length > params.maxPhotos) {
            return refused(PhotoProblem.tooMany);
          }
          final photos = <Photo>[];
          for (final file in files) {
            final bytes = await _bounded(file, params.maxPhotoBytes);
            if (bytes == null) return refused(PhotoProblem.tooBig);
            final photo = await _prepare(bytes, params);
            if (photo == null) return refused(PhotoProblem.notImage);
            photos.add(photo);
          }
          return (photos: photos, problem: null);
        } finally {
          await FilePicker.clearTemporaryFiles();
        }
      },
    );

Future<Photo?> _prepare(Uint8List bytes, LibraryParams params) =>
    Isolate.run(() => preparePhoto(bytes, params));

/// The picture of a JPEG, PNG or WebP file, upright, no longer than the limit and
/// written anew as a JPEG without any metadata. Null if it cannot be read or has
/// too many pixels.
Photo? preparePhoto(Uint8List bytes, LibraryParams params) {
  if (imageType(bytes) == null) return null;
  try {
    final decoder = img.findDecoderForData(bytes);
    final info = decoder?.startDecode(bytes);
    if (info == null || info.width * info.height > params.maxPhotoPixels) {
      return null;
    }
    final decoded = decoder!.decode(bytes, frame: 0);
    if (decoded == null) return null;
    var picture = img.bakeOrientation(decoded);
    final side = params.photoMaxSide;
    if (max(picture.width, picture.height) > side) {
      final wide = picture.width >= picture.height;
      picture = img.copyResize(
        picture,
        width: wide ? side : null,
        height: wide ? null : side,
        interpolation: img.Interpolation.average,
      );
    }
    picture
      ..exif = img.ExifData()
      ..iccProfile = null;
    return (
      bytes: img.encodeJpg(picture, quality: params.photoJpegQuality),
      mimeType: 'image/jpeg',
    );
  } catch (_) {
    return null;
  }
}

/// The type of a JPEG, PNG or WebP file by its first bytes, or null.
String? imageType(Uint8List bytes) {
  bool at(int from, List<int> mark) =>
      bytes.length >= from + mark.length &&
      Iterable<int>.generate(mark.length)
          .every((i) => bytes[from + i] == mark[i]);
  if (at(0, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (at(0, const [0x89, 0x50, 0x4E, 0x47])) return 'image/png';
  if (at(0, 'RIFF'.codeUnits) && at(8, 'WEBP'.codeUnits)) return 'image/webp';
  return null;
}

typedef PdfTextReader = Future<List<String>> Function(
  Uint8List bytes,
  LibraryParams params,
);

final pdfTextProvider = Provider<PdfTextReader>((ref) => readPdfText);

/// The text layer of each page. Throws [PdfReadException], also when it takes
/// too long.
Future<List<String>> readPdfText(Uint8List bytes, LibraryParams params) =>
    _readPages(bytes, params).timeout(
      Duration(seconds: params.pdfTimeoutSeconds),
      onTimeout: () => throw const PdfReadException(PdfProblem.unreadable),
    );

Future<List<String>> _readPages(Uint8List bytes, LibraryParams params) async {
  final watch = Stopwatch()..start();
  final PdfDocument document;
  try {
    await pdfrxFlutterInitialize();
    document = await PdfDocument.openData(bytes);
  } on PdfPasswordException {
    throw const PdfReadException(PdfProblem.locked);
  } catch (error) {
    // The type only: a fault can quote the file.
    Logger().warn('pdf not opened: ${error.runtimeType}');
    throw const PdfReadException(PdfProblem.unreadable);
  }
  try {
    if (document.pages.length > params.maxPages) {
      throw const PdfReadException(PdfProblem.tooManyPages);
    }
    final pages = <String>[];
    var runes = 0;
    for (final page in document.pages) {
      // Given up on already, so no more is read.
      if (watch.elapsed.inSeconds >= params.pdfTimeoutSeconds) {
        throw const PdfReadException(PdfProblem.unreadable);
      }
      final loaded = await page.ensureLoaded();
      // The cheap raw text first: formatting a page of endless text is slow.
      final raw = await loaded.loadText();
      if (runes + (raw?.fullText.runes.length ?? 0) > params.maxTextRunes) {
        throw const PdfReadException(PdfProblem.tooMuchText);
      }
      final text = (await loaded.loadStructuredText()).fullText;
      runes += text.runes.length;
      if (runes > params.maxTextRunes) {
        throw const PdfReadException(PdfProblem.tooMuchText);
      }
      pages.add(text);
    }
    return pages;
  } on PdfReadException {
    rethrow;
  } catch (error) {
    Logger().warn('pdf not read: ${error.runtimeType}');
    throw const PdfReadException(PdfProblem.unreadable);
  } finally {
    await document.dispose();
  }
}
