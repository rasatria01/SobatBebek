// P1 kandang (D-6): the stages of a batch's journey, for the chips.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/cage/history.dart';
import 'package:sobat_bebek/domain/cage/path.dart';

void main() {
  Move move(String? from, String? to, int day, {bool merged = false}) => (
    cohortId: 'a',
    from: from,
    to: to,
    birds: 10,
    date: DateTime.utc(2026, 3, day),
    reason: null,
    merged: merged,
  );

  test('P1 D-6 a batch that never moved has one stage', () {
    expect(cagePath([move(null, 'E', 1)], {'E'}), [
      ['E'],
    ]);
  });

  test('P1 D-6 E to B', () {
    expect(cagePath([move(null, 'E', 1), move('E', 'B', 5)], {'B'}), [
      ['E'],
      ['B'],
    ]);
  });

  test('P1 D-6 split over A and D, then D joins A', () {
    final moves = [
      move(null, 'A', 1),
      move(null, 'D', 1),
      move('D', 'A', 9, merged: true),
    ];
    expect(cagePath(moves, {'A'}), [
      ['A', 'D'],
      ['A'],
    ]);
  });

  test('P1 D-6 a partial move leaves birds behind', () {
    final moves = [move(null, 'B', 1), move('B', 'C', 5)];
    expect(cagePath(moves, {'B', 'C'}), [
      ['B'],
      ['B', 'C'],
    ]);
  });

  test('P1 D-6 a move out twice empties it with the second one', () {
    final moves = [move(null, 'B', 1), move('B', 'C', 5), move('B', 'D', 6)];
    expect(cagePath(moves, {'C', 'D'}), [
      ['B'],
      ['B', 'C'],
      ['C', 'D'],
    ]);
  });

  test('P1 D-6 a closed batch ends at the last kandang it lived in', () {
    final moves = [move(null, 'E', 1), move('E', 'B', 5), move('B', null, 20)];
    expect(cagePath(moves, {}), [
      ['E'],
      ['B'],
    ]);
  });

  test('P1 D-6 no moves, no path', () {
    expect(cagePath(const [], {}), isEmpty);
  });
}
