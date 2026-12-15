// O-02 (D-4): the shape asked of the free answer, and the only way it is read.
// The words are checked by lib/domain/safety/reply_checks.dart.

const Map<String, Object?> answerSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': ['jawaban'],
  'properties': {
    'jawaban': {'type': 'string'},
  },
};

/// Null unless [json] has exactly the field of [answerSchema], not empty.
String? parseAnswer(Object? json) {
  if (json case {'jawaban': final String text}
      when json.length == 1 && text.trim().isNotEmpty) {
    return text.trim();
  }
  return null;
}
