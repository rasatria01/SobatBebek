// D-07 daily job: schedules the next run, fetches the weather (D-05), recomputes
// (O-01), reminds and then embeds what waits of the farmer's documents (P-07),
// its only call of a model. All but the weather and that works offline. The
// daily run makes the day 7 and day 14 checks (O-05).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/notifications.dart';
import '../features/library/library_controller.dart';
import '../features/record/providers.dart';
import '../weather/weather_service.dart';
import 'reminders.dart';

/// Throws if the run should be tried again.
Future<void> runDailyJob(ProviderContainer container) async {
  final farm = await container.read(farmProvider.future);
  if (farm == null) return;
  final controller = container.read(recordControllerProvider);
  // First: the chain of runs must go on even if what follows fails.
  await controller.scheduleDailyJob();
  // Before the run, so that its evidence has today's weather. It never throws
  // and its requests are time-limited.
  await fetchWeather(
    container.read(databaseProvider),
    farmId: farm.id,
    get: container.read(httpGetProvider),
  );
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
  // Last, as it may wait between requests. It never throws.
  await container.read(libraryControllerProvider).embed();
}
