// M3 (T4-02, M-04): the photos of a question go to the model, which names the
// signs it can see from the fixed list; nothing else is asked or kept. The
// request is one call of Flash-Lite with the farmer's key under the quota
// guard (see LlmProvider.readPhotos). The photos are the cleaned JPEGs of
// lib/domain/photo and are never written down here: not to the database, not
// to a log. What comes back is untrusted and is checked against the list
// before it is used.
import 'dart:typed_data';

import '../core/result.dart';
import '../domain/photo/photo_rules.dart';
import '../domain/photo/photo_signs.dart';
import '../llm/llm_provider.dart';
import '../llm/prompts/photo_v1.dart';
import '../llm/schemas/photo_v1.dart';

/// What the cleaned photos are sent as.
const photoMimeType = 'image/jpeg';

class PhotoService {
  const PhotoService({required this.llm, required this.rules});

  final LlmProvider llm;
  final PhotoRules rules;

  /// The signs of [photos]; the failure if the model gave no usable answer.
  /// Never throws for want of the model.
  Future<Result<PhotoReading>> read(
    List<Uint8List> photos, {
    String? refId,
  }) async {
    final reply = await llm.readPhotos(
      instruction: photoInstruction([for (final s in rules.signs) s.code]),
      images: photos,
      mimeType: photoMimeType,
      schema: photoSchema(rules),
      refId: refId,
    );
    switch (reply) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        final reading = parsePhotoReading(value.value, rules);
        return reading == null
            ? const Err(LlmFailure.invalidResponse)
            : Ok(reading);
    }
  }
}
