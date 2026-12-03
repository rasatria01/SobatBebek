// Allows a few stray pixels, so a patch-level renderer change does not fail the
// goldens.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The share of pixels that may differ (0.5 %).
const _tolerance = 0.005;

class TolerantComparator extends LocalFileComparator {
  TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    // A new golden has no image on the other systems yet: keep what was drawn,
    // so that CI uploads it with the failures.
    final expected = File.fromUri(basedir.resolveUri(golden));
    if (!expected.existsSync()) {
      final drawn = File.fromUri(
        basedir.resolve('failures/${golden.pathSegments.last}'),
      );
      await drawn.create(recursive: true);
      await drawn.writeAsBytes(imageBytes);
    }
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
