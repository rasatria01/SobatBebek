import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/notifications.dart';
import 'background/scheduler.dart';
import 'background/workmanager_scheduler.dart';
import 'core/logger.dart';
import 'data/backup/backup.dart';
import 'features/chat/photo/photo_source.dart' show clearPhotoCopies;
import 'features/chat/voice/voice_files.dart';

Future<void> main() async {
  // Uncaught errors can carry request URLs or headers, so they are redacted too.
  final log = Logger();
  FlutterError.onError = (details) =>
      log.error(details.exceptionAsString(), null, details.stack);
  PlatformDispatcher.instance.onError = (error, stack) {
    log.error('uncaught', error, stack);
    return true;
  };
  // The bundled font's licence (SIL OFL) goes with the app's other licences.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Plus Jakarta Sans',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  // Copies of the records that a backup or restore (T1-13) left behind.
  try {
    WidgetsFlutterBinding.ensureInitialized();
    final temp = await getTemporaryDirectory();
    await clearBackupLeftovers([Directory.systemTemp, temp]);
    // P2: a voice note left by an app that was killed.
    await clearVoiceFiles(temp);
    // M3: photo copies the picker left behind in the same way.
    await clearPhotoCopies(temp);
  } catch (error, stack) {
    log.error('leftovers not cleared', error, stack);
  }
  // A failed load stays on screen instead of being retried behind it.
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        alertNotifierProvider.overrideWithValue(LocalNotifications()),
        jobSchedulerProvider.overrideWithValue(WorkmanagerScheduler()),
      ],
      child: const SobatBebekApp(),
    ),
  );
}
