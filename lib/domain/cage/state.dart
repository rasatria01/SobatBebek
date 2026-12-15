// P1 kandang (D-2): the one word a kandang is listed with, most urgent first.
// Pure Dart.
import '../record_types.dart';

/// [unrated] is not enough records to judge, which is not the same as safe.
enum CageState { vet, turun, waspada, normal, unrated, empty }

/// An open vet case comes before anything the egg figures say.
CageState cageState({
  required bool occupied,
  required bool sick,
  required CohortStatus? status,
}) {
  if (!occupied) return CageState.empty;
  if (sick) return CageState.vet;
  return switch (status) {
    CohortStatus.turun => CageState.turun,
    CohortStatus.waspada => CageState.waspada,
    CohortStatus.normal => CageState.normal,
    null => CageState.unrated,
  };
}
