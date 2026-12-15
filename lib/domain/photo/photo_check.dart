// M3 (T4-02, P-05): the check a photo passes on the phone before anything is
// sent: it must be readable, big enough, sharp enough and neither too dark nor
// washed out. A photo that passes is turned into a new JPEG: turned upright,
// shrunk, and with every piece of metadata (EXIF with its GPS place, colour
// profile, text) left out. Nothing is kept or sent from here. Pure Dart.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'photo_rules.dart';

/// Why a photo is not used. The farmer is asked to take it again.
enum PhotoProblem { unreadable, tooSmall, blurry, dark, washedOut }

sealed class PhotoCheck {
  const PhotoCheck();
}

/// [jpeg] is the cleaned photo; it is all that may leave the phone.
final class PhotoPassed extends PhotoCheck {
  const PhotoPassed(this.jpeg);

  final Uint8List jpeg;
}

final class PhotoRejected extends PhotoCheck {
  const PhotoRejected(this.problem);

  final PhotoProblem problem;
}

/// Variance of the Laplacian of a grey picture, [luma] row by row (0..255):
/// the sharper the picture, the higher. Zero for one under 3 by 3.
double sharpness(int width, int height, List<num> luma) {
  if (width < 3 || height < 3 || luma.length != width * height) return 0;
  var sum = 0.0, sumSquares = 0.0;
  var count = 0;
  for (var y = 1; y < height - 1; y++) {
    for (var x = 1; x < width - 1; x++) {
      final i = y * width + x;
      final laplacian =
          luma[i - 1] +
          luma[i + 1] +
          luma[i - width] +
          luma[i + width] -
          4 * luma[i];
      sum += laplacian;
      sumSquares += laplacian * laplacian;
      count++;
    }
  }
  final mean = sum / count;
  return sumSquares / count - mean * mean;
}

/// Mean grey level of [luma], 0..255; zero for no picture.
double brightness(List<num> luma) =>
    luma.isEmpty ? 0 : luma.fold<num>(0, (a, b) => a + b) / luma.length;

/// Takes [bytes] (any format the `image` package reads) through the check.
/// Heavy: run it off the main isolate.
PhotoCheck checkPhoto(Uint8List bytes, PhotoRules rules) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) return const PhotoRejected(PhotoProblem.unreadable);
  // Upright first: the orientation lives in the EXIF that is dropped below.
  final upright = img.bakeOrientation(decoded);
  if (math.min(upright.width, upright.height) < rules.minSide) {
    return const PhotoRejected(PhotoProblem.tooSmall);
  }

  final small = _fit(upright, rules.analysisSide);
  final luma = <double>[
    for (final p in small)
      0.299 * p.r.toDouble() + 0.587 * p.g.toDouble() + 0.114 * p.b.toDouble(),
  ];
  final mean = brightness(luma);
  if (mean < rules.minBrightness) {
    return const PhotoRejected(PhotoProblem.dark);
  }
  if (mean > rules.maxBrightness) {
    return const PhotoRejected(PhotoProblem.washedOut);
  }
  if (sharpness(small.width, small.height, luma) < rules.minSharpness) {
    return const PhotoRejected(PhotoProblem.blurry);
  }

  final out = _fit(upright, rules.maxSide)
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return PhotoPassed(
    Uint8List.fromList(img.encodeJpg(out, quality: rules.jpegQuality)),
  );
}

/// A copy whose longest side is at most [side]; always a copy, so the
/// metadata of the original is never carried by reference.
img.Image _fit(img.Image source, int side) {
  final longest = math.max(source.width, source.height);
  if (longest <= side) return source.clone();
  final scale = side / longest;
  return img.copyResize(
    source,
    width: math.max(1, (source.width * scale).round()),
    height: math.max(1, (source.height * scale).round()),
    interpolation: img.Interpolation.average,
  );
}
