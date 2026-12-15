// M3 (T4-02): the small picture of a photo in the composer. Flutter keeps a
// decoded picture, with the bytes it came from, in its image cache; so the
// picture is taken out of the cache as soon as its photo is dropped or sent,
// and a photo is not kept in memory by the cache after that.
import 'dart:typed_data';

import 'package:flutter/painting.dart';

const _thumbWidth = 48;

/// The one picture, small, that the chip of [photo] draws.
ImageProvider photoThumb(Uint8List photo) =>
    ResizeImage(MemoryImage(photo), width: _thumbWidth);

/// Takes the pictures of [photos] out of the image cache.
void forgetThumbs(Iterable<Uint8List> photos) {
  for (final photo in photos) {
    photoThumb(photo).evict().ignore();
  }
}
