// M4 (T3-06): the contents of retrieval_v*.json: list sizes, rank fusion, the
// per-store weights, the relevance threshold and the words a search leaves out.
// Pure Dart.

class RetrievalParams {
  const RetrievalParams({
    required this.version,
    required this.keywordLimit,
    required this.cosineLimit,
    required this.rrfK,
    required this.top,
    required this.starterWeight,
    required this.userWeight,
    required this.minMatchedTerms,
    required this.minCosine,
    required this.maxTerms,
    required this.maxQueryRunes,
    required this.enclitics,
    required this.stopwords,
  });

  factory RetrievalParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'version': final int version,
          'keyword_limit': {'v': final int keyword},
          'cosine_limit': {'v': final int cosine},
          'rrf_k': {'v': final int k},
          'top': {'v': final int top},
          'starter_weight': {'v': final num starter},
          'user_weight': {'v': final num user},
          'min_matched_terms': {'v': final int matched},
          'min_cosine': {'v': final num similarity},
          'max_terms': {'v': final int terms},
          'max_query_runes': {'v': final int runes},
          'enclitics': {'v': final List<Object?> enclitics},
          'stopwords': {'v': final List<Object?> stopwords},
        }
        when [
              keyword,
              cosine,
              k,
              top,
              matched,
              terms,
              runes,
            ].every((n) => n >= 1) &&
            starter > 0 &&
            user > 0 &&
            similarity > 0 &&
            similarity <= 1 &&
            enclitics.every((w) => w is String && w.isNotEmpty) &&
            stopwords.every((w) => w is String && w.isNotEmpty)) {
      return RetrievalParams(
        version: version,
        keywordLimit: keyword,
        cosineLimit: cosine,
        rrfK: k,
        top: top,
        starterWeight: starter.toDouble(),
        userWeight: user.toDouble(),
        minMatchedTerms: matched,
        minCosine: similarity.toDouble(),
        maxTerms: terms,
        maxQueryRunes: runes,
        enclitics: enclitics.cast<String>(),
        stopwords: stopwords.cast<String>().toSet(),
      );
    }
    throw const FormatException(
      'retrieval: parameters missing or out of range',
    );
  }

  final int version;
  final int keywordLimit;
  final int cosineLimit;
  final int rrfK;

  /// The most passages a search gives.
  final int top;
  final double starterWeight;
  final double userWeight;

  /// A passage is relevant if it holds this many different words of the
  /// question (all of them, if the question has fewer) ...
  final int minMatchedTerms;

  /// ... or its vector is at least this close to the question's.
  final double minCosine;
  final int maxTerms;
  final int maxQueryRunes;
  final List<String> enclitics;
  final Set<String> stopwords;
}
