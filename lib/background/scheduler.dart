// D-07: asks the phone to run the daily job. Android picks the exact moment;
// no exact alarm is used.
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class JobScheduler {
  /// Runs the daily job once, at [at] or some time after. Asking twice for the
  /// same time keeps one run; [replace] first drops every run asked for before.
  Future<void> schedule(DateTime at, {required DateTime now, bool replace});
}

/// No phone to schedule on. main() puts the real one in.
class NoScheduler implements JobScheduler {
  const NoScheduler();

  @override
  Future<void> schedule(
    DateTime at, {
    required DateTime now,
    bool replace = false,
  }) async {}
}

final jobSchedulerProvider = Provider<JobScheduler>(
  (ref) => const NoScheduler(),
);
