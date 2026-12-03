// Goldens are made on Windows and checked on Ubuntu too. Text is drawn with the
// Flutter test font on both, but edge anti-aliasing can still differ by a few
// pixels.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The share of pixels that may differ (0.5 %).
const _tolerance = 0.005;

class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= _tolerance) {
      result.dispose();
      return true;
    }
    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}

/// Call in each golden test; [file] is that test file's name.
void useTolerantGoldens(String file) {
  final previous = goldenFileComparator as LocalFileComparator;
  goldenFileComparator = TolerantComparator(previous.basedir.resolve(file));
  addTearDown(() => goldenFileComparator = previous);
}
