// P1 kandang (D-2): what the kandang screens read.
import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cage_store.dart';
import '../../domain/record_types.dart';
import '../case/providers.dart';
import '../record/providers.dart';

/// Read again after any write to what it shows, and on coming back to the app:
/// the day may have changed.
final cageDataProvider = FutureProvider.autoDispose<CageData>((ref) async {
  final db = ref.watch(databaseProvider);
  final changes = db
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          db.cages,
          db.placements,
          db.cageMoves,
          db.cohorts,
          db.dailyRecords,
          db.indicatorDays,
        ]),
      )
      .listen((_) => ref.invalidateSelf());
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    changes.cancel();
    lifecycle.dispose();
  });
  return (await ref.watch(recordStoreProvider.future)).cages.read();
});

/// Which batches have an open vet case (R4).
class VetFlags {
  const VetFlags({
    this.cohorts = const {},
    this.every = false,
    this.unreadable = false,
  });

  final Set<String> cohorts;

  /// A red flag that names no batch yet holds all of them.
  final bool every;

  /// Cases could not be read, so no batch is taken to be well.
  final bool unreadable;

  bool covers(String cohortId) =>
      unreadable || every || cohorts.contains(cohortId);

  /// For the store, which refuses birds into a sick batch's kandang.
  Set<String> of(String cohortId) => covers(cohortId) ? {cohortId} : const {};
}

/// The same signal as the vet tiles of the home screen: a case that is not
/// closed and sends to the vet, or red flags not dealt with yet.
final vetFlagsProvider = Provider.autoDispose<AsyncValue<VetFlags>>((ref) {
  final cases = ref.watch(casesProvider(null));
  final holds = ref.watch(holdsProvider);
  final unjudged = ref.watch(unjudgedCasesProvider);
  if (cases.hasError || holds.hasError) {
    return const AsyncData(VetFlags(unreadable: true));
  }
  if (!cases.hasValue || !holds.hasValue) return const AsyncLoading();
  return AsyncData(
    VetFlags(
      cohorts: {
        for (final c in cases.requireValue)
          if (c.status != CaseStatus.closed && sendsToVet(c, unjudged))
            c.cohortId,
        for (final h in holds.requireValue) ?h.cohortId,
      },
      every: holds.requireValue.any((h) => h.cohortId == null),
    ),
  );
});
