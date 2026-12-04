// O-06 (T3-01): the contents of llm_v*.json: model IDs, the soft daily budgets of
// the quota guard, the embedding settings and the farmer's low-quota switch
// (T3-02). Pure Dart.

import '../domain/reasoning/param_edit.dart';

class LlmParams {
  const LlmParams({
    required this.flashLiteModel,
    required this.flashModel,
    required this.embeddingModel,
    required this.embeddingDimensions,
    required this.queryTemplate,
    required this.documentTemplate,
    required this.flashLiteBudget,
    required this.flashBudget,
    this.saving = false,
    this.flashLitePattern,
    this.flashPattern,
  });

  factory LlmParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'flash_lite_model': {'v': final String lite},
          'flash_model': {'v': final String flash},
          'embedding_model': {'v': final String embedding},
          'embedding_dimensions': {'v': final int dimensions},
          'embedding_query_template': {'v': final String query},
          'embedding_document_template': {'v': final String document},
          'flash_lite_daily_budget': {'v': final int liteBudget},
          'flash_daily_budget': {'v': final int flashBudget},
        }
        when [lite, flash, embedding].every(isModelId) &&
            {lite, flash, embedding}.length == 3 &&
            dimensions >= 1 &&
            dimensions <= 3072 &&
            query.contains(textSlot) &&
            document.contains(textSlot) &&
            liteBudget >= 0 &&
            flashBudget >= 0) {
      return LlmParams(
        flashLiteModel: lite,
        flashModel: flash,
        embeddingModel: embedding,
        embeddingDimensions: dimensions,
        queryTemplate: query,
        documentTemplate: document,
        flashLiteBudget: liteBudget,
        flashBudget: flashBudget,
        flashLitePattern: _pattern(json, flashLitePatternKey),
        flashPattern: _pattern(json, flashPatternKey),
        saving: switch (json['saving_mode']) {
          null => false,
          {'v': final bool on} => on,
          _ => throw const FormatException('llm: saving_mode needs true/false'),
        },
      );
    }
    throw const FormatException(
      'llm: needs three different model IDs, embedding_dimensions from 1 to '
      '3072, embedding templates holding {text} and daily budgets of at least 0',
    );
  }

  /// Version 1 has none.
  static String? _pattern(Map<String, dynamic> json, String key) =>
      switch (json[key]) {
        null => null,
        {'v': final String pattern} => pattern,
        _ => throw FormatException('llm: $key needs a pattern'),
      };

  static const textSlot = '{text}';
  static const titleSlot = '{title}';

  final String flashLiteModel;
  final String flashModel;

  /// T3-05: must match the model the knowledge base was embedded with.
  final String embeddingModel;
  final int embeddingDimensions;

  /// gemini-embedding-2 takes the task as text, not as a request field.
  final String queryTemplate;
  final String documentTemplate;

  /// Calls per Pacific day the app allows itself, under the free limits.
  final int flashLiteBudget;
  final int flashBudget;

  /// What a model picked for each answer role must be named (T3-02).
  final String? flashLitePattern;
  final String? flashPattern;

  /// Low-quota mode switched on by the farmer: the stronger model and the
  /// embedding model are left alone. Shipped files do not set it.
  final bool saving;
}

final _modelId = RegExp(r'^[a-z0-9][a-z0-9._-]{0,79}$');

/// Whether [id] may be put into a request address.
bool isModelId(String id) => _modelId.hasMatch(id);
