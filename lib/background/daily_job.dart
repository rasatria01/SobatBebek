// D-07 daily job: schedules the next run, recomputes (O-01) and reminds.
// Offline, no LLM. The daily run makes the day 7 and day 14 checks (O-05).
// Weather (T2-10) is added here.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/notifications.dart';
import '../features/record/providers.dart';
import 'reminders.dart';

/// Throws if the run should be tried again.
Future<void> runDailyJob(ProviderContainer container) async {
  final farm = await container.read(farmProvider.future);
  if (farm == null) return;
  final controller = container.read(recordControllerProvider);
  // First: the chain of runs must go on even if what follows fails.
  await controller.scheduleDailyJob();
  try {
    await controller.runDaily();
  } finally {
    // A failed recompute must not cost the farmer the reminder.
    await sendReminders(
      container.read(databaseProvider),
      farmId: farm.id,
      notify: container.read(alertNotifierProvider).remind,
    );
  }
}
