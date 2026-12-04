// M-03 (T3-03): the shape asked of LLM call 1, and the only way its answer, or a
// stored one, is read. The model is asked for the shape, not bound by it: every
// field is checked here.
import '../../domain/evidence/extraction.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/record_types.dart';

const maxSinceDays = 365;
const maxCohortRunes = 60;

Map<String, Object?> _codes(List<Coded> values) => {
  'type': 'string',
  'enum': [for (final v in values) v.code],
};

Map<String, Object?> _list(List<Coded> values) => {
  'type': 'array',
  'items': _codes(values),
};

final Map<String, Object?> extractionSchema = {
  'type': 'object',
  'additionalProperties': false,
  'required': [
    'intent',
    'symptoms',
    'red_flags',
    'cohort',
    'since_days',
    'recent_changes',
  ],
  'properties': {
    'intent': _codes(MessageIntent.values),
    'symptoms': _list(Symptom.values),
    'red_flags': _list(RedFlag.values),
    'cohort': {
      'type': ['string', 'null'],
    },
    'since_days': {
      'type': ['integer', 'null'],
      'minimum': 0,
      'maximum': maxSinceDays,
    },
    'recent_changes': _list(RecentChange.values),
  },
};

T? _coded<T extends Coded>(List<T> values, Object? code) =>
    values.where((v) => v.code == code).firstOrNull;

/// Null if any entry is not one of [values].
Set<T>? _set<T extends Coded>(List<T> values, List<Object?> codes) {
  final found = {for (final code in codes) _coded(values, code)};
  return found.contains(null) ? null : found.cast<T>();
}

/// Null unless [json] has exactly the fields of [extractionSchema], each valid.
Extraction? parseExtraction(Object? json) {
  if (json
      case {
        'intent': final String intentCode,
        'symptoms': final List<Object?> symptomCodes,
        'red_flags': final List<Object?> flagCodes,
        'cohort': final String? cohort,
        'since_days': final int? since,
        'recent_changes': final List<Object?> changeCodes,
      }
      when json.length == 6) {
    final intent = _coded(MessageIntent.values, intentCode);
    final symptoms = _set(Symptom.values, symptomCodes);
    final flags = _set(RedFlag.values, flagCodes);
    final changes = _set(RecentChange.values, changeCodes);
    if (intent == null ||
        symptoms == null ||
        flags == null ||
        changes == null ||
        since != null && (since < 0 || since > maxSinceDays) ||
        cohort != null && cohort.runes.length > maxCohortRunes) {
      return null;
    }
    return Extraction(
      intent: intent,
      symptoms: symptoms,
      redFlags: flags,
      cohort: cohort == null || cohort.trim().isEmpty ? null : cohort,
      sinceDays: since,
      changes: changes,
    );
  }
  return null;
}

/// The red flags of an answer that is otherwise not usable (R4): what it does
/// name is not thrown away.
Set<RedFlag> namedRedFlags(Object? json) => {
  if (json case {'red_flags': final List<Object?> codes})
    for (final code in codes) ?_coded(RedFlag.values, code),
};

Map<String, Object?> extractionJson(Extraction e) => {
  'intent': e.intent.code,
  'symptoms': [for (final v in e.symptoms) v.code],
  'red_flags': [for (final v in e.redFlags) v.code],
  'cohort': e.cohort,
  'since_days': e.sinceDays,
  'recent_changes': [for (final v in e.changes) v.code],
};
