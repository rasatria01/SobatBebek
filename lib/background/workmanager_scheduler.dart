// D-07: the workmanager entry point and the scheduler that registers it.
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../app/notifications.dart';
import '../core/logger.dart';
import '../data/open.dart';
import '../features/record/providers.dart';
import 'daily_job.dart';
import 'reminder_rules.dart';
import 'scheduler.dart';

const _task = 'daily';

class WorkmanagerScheduler implements JobScheduler {
  late final Future<void> _ready = Workmanager().initialize(callbackDispatcher);

  @override
  Future<void> schedule(
    DateTime at, {
    required DateTime now,
    bool replace = false,
  }) async {
    await _ready;
    if (replace) await Workmanager().cancelByTag(_task);
    // Named by its time, so a running job can ask for the next one without
    // cancelling itself.
    await Workmanager().registerOneOffTask(
      '$_task-${at.toIso8601String()}',
      _task,
      tag: _task,
      initialDelay: jobDelay(at, now),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }
}

/// Runs in an isolate of its own, perhaps beside the app: its own database
/// connection, and no screen.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((_, _) async {
    DartPluginRegistrant.ensureInitialized();
    final db = openAppDatabase();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        alertNotifierProvider.overrideWithValue(
          LocalNotifications(canAsk: false),
        ),
        jobSchedulerProvider.overrideWithValue(WorkmanagerScheduler()),
      ],
    );
    try {
      await runDailyJob(container);
      return true;
    } catch (error, stack) {
      Logger().error('daily job failed', error, stack);
      return false; // WorkManager tries again later.
    } finally {
      container.dispose();
      await db.close();
    }
  });
}
