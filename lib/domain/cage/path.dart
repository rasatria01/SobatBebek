// P1 kandang (D-6): the kandang a batch has been in, stage by stage, for the
// chips of its journey. Pure Dart; built from the moves that are kept, so no
// column records whether a kandang was emptied.
import 'history.dart';

/// The kandang (ids) holding the batch after each step of its journey, oldest
/// first, with equal neighbours merged and an empty stage (a closed batch)
/// left out. [current] are the kandang it lives in now.
///
/// A move out of K empties it when the next move to touch K is a move in that
/// did not join birds already there, or when none comes and K is not in
/// [current]. A move out followed by another move out leaves birds behind.
List<List<String>> cagePath(Iterable<Move> moves, Set<String> current) {
  final steps = journeys(moves);
  final all = [for (final j in steps) ...j];

  bool emptied(String cage, int fromIndex) {
    for (var i = fromIndex; i < all.length; i++) {
      final m = all[i];
      if (m.from == cage) return false;
      if (m.to == cage) return !m.merged;
    }
    return !current.contains(cage);
  }

  final path = <List<String>>[];
  final here = <String>[];
  var seen = 0;
  for (final step in steps) {
    seen += step.length;
    for (final move in step) {
      final to = move.to;
      if (to != null && !here.contains(to)) here.add(to);
    }
    final from = step.first.from;
    if (from != null && emptied(from, seen)) here.remove(from);
    if (here.isEmpty) continue;
    final last = path.lastOrNull;
    if (last == null || !_same(last, here)) path.add([...here]);
  }
  return path;
}

bool _same(List<String> a, List<String> b) =>
    a.length == b.length && a.toSet().containsAll(b);
