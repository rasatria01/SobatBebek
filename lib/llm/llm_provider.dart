// O-06 (T3-01): what the rest of the app sees of the language model. Request and
// answer shapes of the service stay inside lib/llm.
import 'dart:typed_data';

import '../core/result.dart';

/// Why there is no answer. Every call answers [Ok] or [Err] holding one of
/// these; the caller falls back to keyword search and the template answer.
enum LlmFailure {
  /// No key is stored, or secure storage cannot be read.
  noKey,

  /// The service refused the key, or it cannot be a key.
  keyRejected,

  /// No model that fits has calls left until the daily reset.
  quota,

  /// No connection, a timeout or a broken answer.
  network,

  /// The service failed (5xx).
  server,

  /// The service refused the request, such as an unknown model.
  rejected,

  /// The model would not answer this input.
  blocked,

  /// An answer that cannot be read, or cut short.
  invalidResponse,

  /// A fault in this app, such as a database that cannot be written.
  internal,
}

/// An answer and the model that gave it.
class LlmReply<T> {
  const LlmReply(this.value, this.model, {this.fellBack = false});

  final T value;
  final String model;

  /// The stronger model was asked for and the normal one answered (T3-08).
  final bool fellBack;
}

/// A model the key can use.
typedef LlmModel = ({String id, String name, bool generates, bool embeds});

/// What an embedding is for: a search, or a document to be searched.
enum EmbedUse { query, document }

abstract interface class LlmProvider {
  /// The models the key can use. Costs no quota.
  Future<Result<List<LlmModel>>> listModels();

  /// One JSON object shaped by [schema] (JSON Schema). The shape is asked for,
  /// not guaranteed: the caller still checks every field. [fuller] tries the
  /// stronger model first. [refId] is named in the audit log.
  Future<Result<LlmReply<Map<String, dynamic>>>> generateJson({
    required String instruction,
    required String input,
    required Map<String, Object?> schema,
    bool fuller = false,
    String? refId,
  });

  /// [generateJson] on one picture, by the normal model (P-07). The picture
  /// goes to the service, so the caller asks the farmer first.
  Future<Result<LlmReply<Map<String, dynamic>>>> readImage({
    required String instruction,
    required Uint8List image,
    required String mimeType,
    required Map<String, Object?> schema,
  });

  /// The words of a voice note, as [generateJson] shaped by [schema] (P2). The
  /// audio goes to the service, so the caller asks the farmer first. One request
  /// of the Flash-Lite model and no other, so a failure costs one call at most.
  Future<Result<LlmReply<Map<String, dynamic>>>> transcribeAudio({
    required String instruction,
    required Uint8List audio,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  });

  /// [generateJson] on up to three photos at once, in one request of the
  /// Flash-Lite model and no other (M3). The photos go to the service, so the
  /// caller has told the farmer. A failure costs one call at most.
  Future<Result<LlmReply<Map<String, dynamic>>>> readPhotos({
    required String instruction,
    required List<Uint8List> images,
    required String mimeType,
    required Map<String, Object?> schema,
    String? refId,
  });

  /// One vector for each of [texts], at most [maxEmbedTexts] of them. [title]
  /// names the document the texts of an [EmbedUse.document] call come from.
  Future<Result<LlmReply<List<List<double>>>>> embed(
    List<String> texts, {
    required EmbedUse use,
    String? title,
    String? refId,
  });
}

const maxEmbedTexts = 100;
