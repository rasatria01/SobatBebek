// P1 kandang (D-2): moves as the farmer reads them. Pure Dart.

/// One stored move; no [from] is a first placement, no [to] a closed batch.
typedef Move = ({
  String cohortId,
  String? from,
  String? to,
  int birds,
  DateTime date,
  String? reason,
  bool merged,
});

/// A batch placed for the first time: one entry however many kandang it went
/// into. Any other move is its own entry.
typedef Journey = List<Move>;

/// The moves of one batch, oldest first. [moves] are in the order saved.
List<Journey> journeys(Iterable<Move> moves) {
  final sorted = [...moves.indexed]
    ..sort((a, b) {
      final byDate = a.$2.date.compareTo(b.$2.date);
      return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
    });
  final result = <Journey>[];
  for (final (_, move) in sorted) {
    final last = result.lastOrNull;
    if (move.from == null && last != null && last.first.from == null) {
      last.add(move);
    } else {
      result.add([move]);
    }
  }
  return result;
}
