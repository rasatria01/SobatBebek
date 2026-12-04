// O-02 (T3-04): the shape asked of LLM call 3, and the only way its answer is
// read. The model is asked for the shape, not bound by it: every field is
// checked here, and its words by answer_checks.dart.

/// The wording of one answer, placeholders not yet filled.
typedef AnswerDraft = ({
  String summary,
  String explanation,
  List<int> cited,
  bool notInDocuments,
});

const _text = {'type': 'string'};

const Map<String, Object?> answerSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': ['ringkasan', 'penjelasan', 'kutipan', 'tidak_ada_di_dokumen'],
  'properties': {
    'ringkasan': _text,
    'penjelasan': _text,
    'kutipan': {
      'type': 'array',
      'items': {'type': 'integer'},
    },
    'tidak_ada_di_dokumen': {'type': 'boolean'},
  },
};

/// Null unless [json] has exactly the fields of [answerSchema], each of its type
/// and no text empty.
AnswerDraft? parseAnswer(Object? json) {
  if (json
      case {
        'ringkasan': final String summary,
        'penjelasan': final String explanation,
        'kutipan': final List<Object?> cited,
        'tidak_ada_di_dokumen': final bool missing,
      }
      when json.length == 4 &&
          summary.trim().isNotEmpty &&
          explanation.trim().isNotEmpty &&
          cited.every((c) => c is int)) {
    return (
      summary: summary.trim(),
      explanation: explanation.trim(),
      cited: cited.cast<int>(),
      notInDocuments: missing,
    );
  }
  return null;
}
