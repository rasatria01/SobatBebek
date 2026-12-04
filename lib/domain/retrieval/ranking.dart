// M4 (T3-06 · M-05): merges what each store found by reciprocal rank fusion,
// drops what is not relevant or fails the safety scan (hard rule 3) and keeps
// the best. Pure Dart.
import 'dart:math';
import 'dart:typed_data';

import '../safety/blocklist.dart';
import 'params.dart';

/// The shipped base, or the documents the farmer added.
enum KbStoreKind { starter, user }

/// A passage with what is shown of its source.
class Passage {
  const Passage({
    required this.store,
    required this.chunkId,
    required this.sourceId,
    required this.title,
    required this.publisher,
    required this.year,
    required this.heading,
    required this.text,
    required this.hash,
    required this.kbVersion,
    this.chunkTitle,
  });

  final KbStoreKind store;

  /// Shifts when a document is split differently; [hash] does not.
  final String chunkId;
  final String sourceId;
  final String title;
  final String? publisher;
  final String? year;
  final String heading;
  final String text;
  final String hash;

  /// Of the shipped base; null for a document of the farmer.
  final String? kbVersion;

  /// The title indexed with a farmer's chunk, with the document's own top
  /// heading; null in the shipped base.
  final String? chunkTitle;
}

typedef KeywordHit = ({Passage passage, int matchedTerms});
typedef CosineHit = ({Passage passage, double similarity});

/// What one store found, each list best first. Excluded chunks are in neither.
typedef StoreHits = ({
  KbStoreKind store,
  List<KeywordHit> keyword,
  List<CosineHit> cosine,
});

typedef Found = ({
  Passage passage,
  double score,

  /// 0 if the keyword search did not list it.
  int matchedTerms,

  /// Null if the vector search did not list it.
  double? similarity,
});

class _Candidate {
  _Candidate(this.passage);

  final Passage passage;
  double score = 0;
  int matched = 0;
  double? similarity;
}

/// The best [RetrievalParams.top] passages of [stores] for a question of [terms]
/// words. Every list adds weight / (k + rank) to a passage it holds. A passage
/// in both stores is given once.
List<Found> rankPassages(
  Iterable<StoreHits> stores, {
  required int terms,
  required RetrievalParams params,
  required Blocklist blocklist,
}) {
  final candidates = <(KbStoreKind, String), _Candidate>{};
  for (final hits in stores) {
    final weight = hits.store == KbStoreKind.starter
        ? params.starterWeight
        : params.userWeight;
    _Candidate at(Passage p, int index) =>
        candidates.putIfAbsent((p.store, p.chunkId), () => _Candidate(p))
          ..score += weight / (params.rrfK + index + 1);
    for (final (i, hit) in hits.keyword.indexed) {
      at(hit.passage, i).matched = hit.matchedTerms;
    }
    for (final (i, hit) in hits.cosine.indexed) {
      at(hit.passage, i).similarity = hit.similarity;
    }
  }
  final needed = min(params.minMatchedTerms, terms);
  final ordered =
      candidates.values
          .where(
            (c) =>
                needed > 0 && c.matched >= needed ||
                (c.similarity ?? -1) >= params.minCosine,
          )
          .toList()
        ..sort((a, b) {
          final byScore = b.score.compareTo(a.score);
          if (byScore != 0) return byScore;
          final byStore = a.passage.store.index - b.passage.store.index;
          return byStore != 0
              ? byStore
              : a.passage.chunkId.compareTo(b.passage.chunkId);
        });
  final found = <Found>[];
  final hashes = <String>{};
  for (final c in ordered) {
    final p = c.passage;
    // Scanned again here: the list may be newer than the one the text passed.
    if ([
          p.title,
          p.chunkTitle,
          p.publisher,
          p.year,
          p.heading,
          p.text,
        ].any((field) => field != null && blocklist.refusesImported(field)) ||
        !hashes.add(p.hash)) {
      continue;
    }
    found.add((
      passage: p,
      score: c.score,
      matchedTerms: c.matched,
      similarity: c.similarity,
    ));
    if (found.length == params.top) break;
  }
  return found;
}

/// The [limit] of [items] whose vectors point most nearly the way [query] does.
/// A vector is little-endian float32; one of another length, or without a
/// direction, is left out.
List<(T, double)> nearest<T>(
  Iterable<(T, Uint8List)> items,
  List<double> query, {
  required int limit,
}) {
  final scored = <(T, double)>[
    for (final (item, bytes) in items)
      if (_cosine(query, bytes) case final similarity?) (item, similarity),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return scored.take(limit).toList();
}

double? _cosine(List<double> query, Uint8List bytes) {
  if (bytes.length != query.length * 4) return null;
  final data = ByteData.sublistView(bytes);
  var dot = 0.0, a = 0.0, b = 0.0;
  for (var i = 0; i < query.length; i++) {
    final v = data.getFloat32(i * 4, Endian.little);
    dot += query[i] * v;
    a += query[i] * query[i];
    b += v * v;
  }
  final similarity = dot / sqrt(a * b);
  return similarity.isFinite ? similarity : null;
}
