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

/// The formats a photo may come in; others (GIF, BMP, TIFF...) are refused.
const _formats = {
  img.ImageFormat.jpg,
  img.ImageFormat.png,
  img.ImageFormat.webp,
};

/// Takes [bytes] (a JPEG, PNG or WebP) through the check. Heavy: run it off the
/// main isolate. The size the header claims is checked before anything is
/// decoded, only the first frame is read, and a large JPEG is decoded at a
/// reduced scale, so a small file cannot fill the memory.
PhotoCheck checkPhoto(Uint8List bytes, PhotoRules rules) {
  img.Image? decoded;
  try {
    final decoder = img.findDecoderForData(bytes);
    final info = decoder == null || !_formats.contains(decoder.format)
        ? null
        : decoder.startDecode(bytes);
    if (info == null || info.width < 1 || info.height < 1) {
      return const PhotoRejected(PhotoProblem.unreadable);
    }
    if (info.width * info.height > rules.maxPixels) {
      return const PhotoRejected(PhotoProblem.unreadable);
    }
    if (math.min(info.width, info.height) < rules.minSide) {
      return const PhotoRejected(PhotoProblem.tooSmall);
    }
    if (decoder!.format == img.ImageFormat.jpg) {
      decoded = img.JpegDecoder(
        maxPixels: rules.maxPixels,
        scale: _jpegScale(math.max(info.width, info.height), rules.maxSide),
      ).decode(bytes);
    } else {
      decoded = decoder.decodeFrame(0);
    }
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) return const PhotoRejected(PhotoProblem.unreadable);
  // Shrunk first, then upright: the orientation lives in the EXIF that is
  // dropped below, and no full-size copy is made.
  final upright = img.bakeOrientation(_fit(decoded, rules.maxSide));

  final small = _fit(upright, rules.analysisSide);
  final luma = <double>[
    for (final p in small)
      // Normalised: a 16-bit picture has the same grey levels as an 8-bit one.
      255 *
          (0.299 * p.rNormalized +
              0.587 * p.gNormalized +
              0.114 * p.bNormalized),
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

  // [upright] is a copy of its own (bakeOrientation), so it may be cleaned.
  final out = upright
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return PhotoPassed(
    Uint8List.fromList(img.encodeJpg(out, quality: rules.jpegQuality)),
  );
}

/// The largest JPEG scale (1, 2, 4 or 8) that still leaves [longest] / scale
/// at [side] or more.
int _jpegScale(int longest, int side) {
  for (final scale in const [8, 4, 2]) {
    if (longest / scale >= side) return scale;
  }
  return 1;
}

/// [source] shrunk to a longest side of at most [side]; [source] itself if it
/// already is (so the result is for reading, or to be copied).
img.Image _fit(img.Image source, int side) {
  final longest = math.max(source.width, source.height);
  if (longest <= side) return source;
  final scale = side / longest;
  return img.copyResize(
    source,
    width: math.max(1, (source.width * scale).round()),
    height: math.max(1, (source.height * scale).round()),
    interpolation: img.Interpolation.average,
  );
}
