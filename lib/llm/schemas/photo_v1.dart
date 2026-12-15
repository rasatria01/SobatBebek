// M3 (T4-02, M-04): the shape asked of the photo request, and the only way its
// answer is read. The model is asked for the shape, not bound by it: every
// entry is checked against the list of the rules, and one that is not on it, or
// has no usable confidence, is dropped alone. There is no free-text field.
import 'dart:math' as math;

import '../../domain/photo/photo_rules.dart';
import '../../domain/photo/photo_signs.dart';

Map<String, Object?> photoSchema(PhotoRules rules) => {
  'type': 'object',
  'additionalProperties': false,
  'required': ['tanda'],
  'properties': {
    'tanda': {
      'type': 'array',
      'maxItems': rules.maxSigns,
      'items': {
        'type': 'object',
        'additionalProperties': false,
        'required': ['kode', 'yakin'],
        'properties': {
          'kode': {
            'type': 'string',
            'enum': [for (final s in rules.signs) s.code],
          },
          'yakin': {'type': 'number', 'minimum': 0, 'maximum': 1},
        },
      },
    },
  },
};

/// What the photos showed, or null if [json] is not the shape at all. Within a
/// usable shape each entry stands on its own, so a red-flag sign (R4) is never
/// thrown away with a bad neighbour; the same sign twice keeps the higher
/// confidence. A field other than the list is ignored, never shown.
PhotoReading? parsePhotoReading(Object? json, PhotoRules rules) {
  if (json case {'tanda': final List<Object?> entries}) {
    return PhotoReading.of(_seen(entries, rules), rules);
  }
  return null;
}

List<SeenSign> _seen(List<Object?> entries, PhotoRules rules) {
  final best = <String, double>{};
  for (final entry in entries) {
    if (entry case {'kode': final String code, 'yakin': final num confidence}) {
      final value = confidence.toDouble();
      if (rules.sign(code) == null || value.isNaN || value < 0 || value > 1) {
        continue;
      }
      best[code] = math.max(best[code] ?? 0, value);
    }
  }
  return [
    for (final MapEntry(:key, :value) in best.entries)
      (code: key, confidence: value),
  ];
}
