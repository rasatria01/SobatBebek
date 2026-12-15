// M3 (T4-02, P-05): the check a photo passes on the phone: blur, brightness,
// size, and a clean JPEG out (upright, small, no EXIF or GPS). Every picture is
// generated here.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sobat_bebek/domain/photo/photo_check.dart';
import 'package:sobat_bebek/domain/photo/photo_rules.dart';

final _rules = PhotoRules.fromJson(
  jsonDecode(File('assets/params/photo_v1.json').readAsStringSync())
      as Map<String, dynamic>,
);

/// A grey picture whose grey level at each point is [at] (0..255).
img.Image _grey(int w, int h, int Function(int x, int y) at) {
  final image = img.Image(width: w, height: h);
  for (final p in image) {
    final v = at(p.x, p.y).clamp(0, 255);
    p
      ..r = v
      ..g = v
      ..b = v;
  }
  return image;
}

/// Detail everywhere, at a mean near 128: sharp.
img.Image _sharp([int w = 640, int h = 480]) {
  final random = math.Random(7);
  return _grey(w, h, (x, y) => 128 + random.nextInt(120) - 60);
}

/// The sharp picture with its detail gone: a soft gradient.
img.Image _blurry([int w = 640, int h = 480]) =>
    _grey(w, h, (x, y) => 90 + (x * 70 ~/ w) + (y * 30 ~/ h));

Uint8List _jpeg(img.Image image) =>
    Uint8List.fromList(img.encodeJpg(image, quality: 95));

bool _hasExifSegment(Uint8List jpeg) {
  // APP1 (0xFFE1) followed by a length and "Exif\0\0".
  for (var i = 0; i + 10 < jpeg.length; i++) {
    if (jpeg[i] == 0xFF &&
        jpeg[i + 1] == 0xE1 &&
        String.fromCharCodes(jpeg.sublist(i + 4, i + 8)) == 'Exif') {
      return true;
    }
  }
  return false;
}

void main() {
  test('P-05 M3 measures: detail is sharp, a gradient is not', () {
    final sharp = _sharp(64, 64);
    final soft = _blurry(64, 64);
    List<num> luma(img.Image i) => [for (final p in i) p.r];
    expect(sharpness(64, 64, luma(sharp)), greaterThan(_rules.minSharpness));
    expect(sharpness(64, 64, luma(soft)), lessThan(_rules.minSharpness));
    expect(sharpness(2, 2, [1, 2, 3, 4]), 0);
    expect(brightness([0, 100, 200]), 100);
    expect(brightness(const []), 0);
  });

  test('P-05 M3 a sharp, well lit photo passes', () {
    final result = checkPhoto(_jpeg(_sharp()), _rules);
    expect(result, isA<PhotoPassed>());
  });

  test('P-05 M3 a blurry photo is rejected', () {
    final result = checkPhoto(_jpeg(_blurry()), _rules);
    expect((result as PhotoRejected).problem, PhotoProblem.blurry);
  });

  test('P-05 M3 a dark photo is rejected, a washed out one too', () {
    final random = math.Random(3);
    final dark = _grey(640, 480, (x, y) => 12 + random.nextInt(14));
    final bright = _grey(640, 480, (x, y) => 235 + random.nextInt(21));
    expect(
      (checkPhoto(_jpeg(dark), _rules) as PhotoRejected).problem,
      PhotoProblem.dark,
    );
    expect(
      (checkPhoto(_jpeg(bright), _rules) as PhotoRejected).problem,
      PhotoProblem.washedOut,
    );
  });

  test('P-05 M3 too small, and not a picture, are rejected', () {
    expect(
      (checkPhoto(_jpeg(_sharp(120, 90)), _rules) as PhotoRejected).problem,
      PhotoProblem.tooSmall,
    );
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList(utf8.encode('bukan foto')),
      // The start of a JPEG and nothing more.
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 16]),
    ]) {
      expect(
        (checkPhoto(bytes, _rules) as PhotoRejected).problem,
        PhotoProblem.unreadable,
      );
    }
  });

  test('P-05 M3 EXIF, GPS, profile and text are gone from what passes', () {
    final source = _sharp()
      ..exif.imageIfd.make = 'Merek Rahasia'
      ..exif.imageIfd.orientation = 1
      ..exif.gpsIfd.setGpsLocation(latitude: -6.2, longitude: 106.8)
      ..textData = {'Comment': 'rumah pak tani'};
    final original = _jpeg(source);
    // The fixture really carries what is to be removed.
    expect(_hasExifSegment(original), isTrue);
    final carried = img.decodeJpg(original)!.exif;
    expect(carried.gpsIfd.gpsLatitude, isNotNull);
    expect(carried.imageIfd.make, 'Merek Rahasia');

    final out = (checkPhoto(original, _rules) as PhotoPassed).jpeg;

    expect(_hasExifSegment(out), isFalse);
    final decoded = img.decodeJpg(out)!;
    expect(decoded.exif.isEmpty, isTrue);
    expect(decoded.exif.gpsIfd.gpsLatitude, isNull);
    expect(latin1.decode(out, allowInvalid: true), isNot(contains('Merek')));
    expect(latin1.decode(out, allowInvalid: true), isNot(contains('rumah')));
  });

  test('P-05 M3 the photo is turned upright and made smaller', () {
    // 640 wide, 480 high, and the EXIF says to turn it a quarter.
    final source = _sharp(1600, 1200)..exif.imageIfd.orientation = 6;
    final out = (checkPhoto(_jpeg(source), _rules) as PhotoPassed).jpeg;
    final decoded = img.decodeJpg(out)!;
    expect(decoded.height, _rules.maxSide);
    expect(decoded.width, _rules.maxSide * 1200 ~/ 1600);
  });

  test('P-05 M3 a small photo is not enlarged', () {
    final out =
        (checkPhoto(_jpeg(_sharp(500, 400)), _rules) as PhotoPassed).jpeg;
    final decoded = img.decodeJpg(out)!;
    expect((decoded.width, decoded.height), (500, 400));
  });

  test('P-05 M3 the result is a JPEG whatever came in', () {
    final png = Uint8List.fromList(img.encodePng(_sharp()));
    final out = (checkPhoto(png, _rules) as PhotoPassed).jpeg;
    expect(out.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
  });

  group('P-05 M3 a file cannot claim more than it holds', () {
    PhotoRules withMaxPixels(int n) {
      final json = jsonDecode(
        File('assets/params/photo_v1.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      json['max_pixels'] = {'v': n, 'source': 'test'};
      return PhotoRules.fromJson(json);
    }

    int crc32(List<int> data) {
      var crc = 0xFFFFFFFF;
      for (final b in data) {
        crc ^= b;
        for (var k = 0; k < 8; k++) {
          crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
        }
      }
      return crc ^ 0xFFFFFFFF;
    }

    test('a small PNG whose header says 10000 by 10000 is refused fast', () {
      final bytes = Uint8List.fromList(
        img.encodePng(_grey(64, 64, (x, y) => x * 4)),
      );
      final header = ByteData.sublistView(bytes, 8);
      // IHDR: length(4) "IHDR"(4) width(4) height(4) ... crc(4)
      header
        ..setUint32(16 - 8, 10000)
        ..setUint32(20 - 8, 10000)
        ..setUint32(29 - 8, crc32(bytes.sublist(12, 29)));
      final watch = Stopwatch()..start();
      final result = checkPhoto(bytes, _rules);
      expect((result as PhotoRejected).problem, PhotoProblem.unreadable);
      expect(watch.elapsedMilliseconds, lessThan(500));
    });

    test('the cap is the one in the params', () {
      final bytes = _jpeg(_sharp());
      expect(checkPhoto(bytes, withMaxPixels(640 * 480)), isA<PhotoPassed>());
      expect(
        (checkPhoto(
          bytes,
          withMaxPixels(640 * 480 - 1),
        ) as PhotoRejected).problem,
        PhotoProblem.unreadable,
      );
    });

    test('only JPEG, PNG and WebP are read', () {
      final gif = Uint8List.fromList(img.encodeGif(_sharp()));
      final bmp = Uint8List.fromList(img.encodeBmp(_sharp()));
      for (final bytes in [gif, bmp]) {
        expect(
          (checkPhoto(bytes, _rules) as PhotoRejected).problem,
          PhotoProblem.unreadable,
        );
      }
    });

    test('a large JPEG is decoded smaller and keeps its turn', () {
      final source = _sharp(3200, 2400)..exif.imageIfd.orientation = 6;
      final out = (checkPhoto(_jpeg(source), _rules) as PhotoPassed).jpeg;
      final decoded = img.decodeJpg(out)!;
      expect(decoded.height, _rules.maxSide);
      expect(decoded.width, _rules.maxSide * 2400 ~/ 3200);
    });
  });

  test('P-05 M3 a 16-bit PNG is measured like the same 8-bit one', () {
    final random = math.Random(5);
    final eight = _grey(640, 480, (x, y) => 128 + random.nextInt(120) - 60);
    final sixteen = img.Image(
      width: 640,
      height: 480,
      format: img.Format.uint16,
    );
    for (final p in sixteen) {
      final v = eight.getPixel(p.x, p.y).r.toInt() * 257;
      p
        ..r = v
        ..g = v
        ..b = v;
    }
    final result = checkPhoto(
      Uint8List.fromList(img.encodePng(sixteen)),
      _rules,
    );
    expect(result, isA<PhotoPassed>());
  });
}
