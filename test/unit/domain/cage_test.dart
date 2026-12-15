// P1 kandang (D-2): the rules of who lives where and the history they give.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/cage/history.dart';
import 'package:sobat_bebek/domain/cage/rules.dart';
import 'package:sobat_bebek/domain/cage/state.dart';
import 'package:sobat_bebek/domain/record_types.dart';

void main() {
  test('P1 D-2 one batch a kandang; a sick one is not added to', () {
    TargetBlock? block(Occupant? occupant, {bool sick = false}) =>
        targetBlock(cohortId: 'a', occupant: occupant, sick: sick);

    expect(block(null), isNull);
    // Separating into an empty kandang stays possible.
    expect(block(null, sick: true), isNull);
    expect(block((cohortId: 'b', birds: 1)), TargetBlock.otherCohort);
    expect(block((cohortId: 'a', birds: 1)), isNull);
    expect(block((cohortId: 'a', birds: 1), sick: true), TargetBlock.sick);
  });

  test('P1 D-2 nothing is worked out from a missing capacity or area', () {
    expect(overCapacity(capacity: null, present: 5, incoming: 5000), 0);
    expect(overCapacity(capacity: 10, present: 5, incoming: 8), 3);
    expect(birdsPerM2(90, null), isNull);
    expect(birdsPerM2(90, 20), 4.5);
    expect(fillFraction(90, null), isNull);
  });

  test('P1 D-2 the birds in a kandang, alone or with others', () {
    expect(birdsInCage(placed: 100, live: 97, cagesOfCohort: 1), 97);
    expect(birdsInCage(placed: 60, live: 97, cagesOfCohort: 2), 60);
    expect(movable(inCage: 60, live: 40), 40);
  });

  test('P1 D-2 every live bird gets a place, no more and no less', () {
    expect(splitProblem(100, [60, 40]), isNull);
    expect(splitProblem(100, [60]), SplitProblem.short);
    expect(splitProblem(100, [60, 41]), SplitProblem.tooMany);
    expect(splitProblem(0, []), SplitProblem.nothing);
  });

  test('P1 M1 D-2 the state: vet first, unknown is not normal', () {
    CageState state({
      bool occupied = true,
      bool sick = false,
      CohortStatus? status,
    }) => cageState(occupied: occupied, sick: sick, status: status);

    expect(state(sick: true, status: CohortStatus.normal), CageState.vet);
    expect(state(), CageState.unrated);
    expect(state(occupied: false), CageState.empty);
  });

  test('P1 D-2 a first placement in several kandang is one entry', () {
    Move move(String? from, String to, int day) => (
      cohortId: 'a',
      from: from,
      to: to,
      birds: 1,
      date: DateTime.utc(2026, 3, day),
      reason: null,
      merged: false,
    );

    final result = journeys([
      move('x', 'z', 5),
      move(null, 'x', 1),
      move(null, 'y', 1),
    ]);
    expect(result.map((j) => j.length), [2, 1]);
  });
}
