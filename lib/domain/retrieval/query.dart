// M4 (T3-06): the farmer's question as search terms. The text is untrusted: only
// runs of letters and digits are kept, and each is quoted in the FTS5 MATCH
// expression, so nothing typed acts as an operator. Pure Dart.
import 'params.dart';

/// The forms one word of the question is searched as.
typedef QueryTerm = List<String>;

final _notWord = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Shorter than this without its ending, a word is left whole.
const _minBase = 3;

/// The different words of [question] that say something, in order and at most
/// [RetrievalParams.maxTerms]. A word that may end in an enclitic is searched
/// both with and without it. Empty: there is nothing to search for.
List<QueryTerm> queryTerms(String question, RetrievalParams params) {
  final terms = <QueryTerm>[];
  final seen = <String>{};
  for (final word in question.toLowerCase().split(_notWord)) {
    if (word.length < 2) continue;
    final bases = [
      word,
      for (final end in params.enclitics)
        if (word.endsWith(end) && word.length - end.length >= _minBase)
          word.substring(0, word.length - end.length),
    ];
    if (bases.any(params.stopwords.contains) || bases.any(seen.contains)) {
      continue;
    }
    seen.addAll(bases);
    terms.add(
      {...bases, for (final base in bases.skip(1)) '${base}nya'}.toList(),
    );
    // A word without an ending may still carry one in a document.
    if (bases.length == 1) terms.last.add('${word}nya');
    if (terms.length == params.maxTerms) break;
  }
  return terms;
}

/// An FTS5 expression for any of [forms], each as a string, never as syntax.
/// [forms] must not be empty.
String matchExpression(Iterable<String> forms) =>
    forms.map((f) => '"${f.replaceAll('"', '""')}"').join(' OR ');
