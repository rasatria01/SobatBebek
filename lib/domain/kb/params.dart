// P4 (T3-05): the contents of kb_v*.json: chunk size, topic words, synonyms and
// the pace of the starter build. Pure Dart.

class KbParams {
  const KbParams({
    required this.version,
    required this.minWords,
    required this.maxWords,
    required this.topicMinHits,
    required this.topics,
    required this.synonyms,
    required this.embedTextsPerMinute,
    required this.embedTokensPerMinute,
    required this.charsPerToken,
  });

  factory KbParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'version': final int version,
          'chunk_min_words': {'v': final int min},
          'chunk_max_words': {'v': final int max},
          'topic_min_hits': {'v': final int hits},
          'topics': {'v': final Map<String, dynamic> topics},
          'synonyms': {'v': final List<Object?> synonyms},
          'embed_texts_per_minute': {'v': final int texts},
          'embed_tokens_per_minute': {'v': final int tokens},
          'chars_per_token': {'v': final int chars},
        }
        // Room for a heading beside a body.
        when min >= 1 &&
            max >= 2 * min &&
            hits >= 1 &&
            texts >= 1 &&
            tokens >= 1 &&
            chars >= 1 &&
            topics.values.every(_isWords) &&
            synonyms.every(_isWords)) {
      return KbParams(
        version: version,
        minWords: min,
        maxWords: max,
        topicMinHits: hits,
        topics: {
          for (final e in topics.entries)
            e.key: (e.value as List).cast<String>(),
        },
        synonyms: [for (final g in synonyms) (g as List).cast<String>()],
        embedTextsPerMinute: texts,
        embedTokensPerMinute: tokens,
        charsPerToken: chars,
      );
    }
    throw const FormatException('kb: parameters missing or out of range');
  }

  static bool _isWords(Object? list) =>
      list is List &&
      list.isNotEmpty &&
      list.every((w) => w is String && w.trim().isNotEmpty);

  final int version;
  final int minWords;
  final int maxWords;

  /// How many times the words of a topic must appear for a chunk to get it.
  final int topicMinHits;
  final Map<String, List<String>> topics;

  /// Groups of words that mean the same to a search.
  final List<List<String>> synonyms;

  final int embedTextsPerMinute;
  final int embedTokensPerMinute;
  final int charsPerToken;
}
