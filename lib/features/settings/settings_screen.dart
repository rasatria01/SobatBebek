// D-07 settings: the evening reminder time and the notification permission, and
// the way to the backup screen (T1-13).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/notifications.dart';
import '../../core/logger.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(reminderMinuteProvider),
    (minute) => _Settings(TimeOfDay(hour: minute ~/ 60, minute: minute % 60)),
  );
}

class _Settings extends ConsumerWidget {
  const _Settings(this.time);

  final TimeOfDay time;

  Future<void> _pickTime(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(recordControllerProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: time,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !context.mounted) return;
    await trySave(
      context,
      () => controller.setReminderMinute(picked.hour * 60 + picked.minute),
    );
  }

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var allowed = false;
    try {
      allowed = await ref.read(alertNotifierProvider).requestPermission();
    } catch (error, stack) {
      Logger().error('notification permission not asked', error, stack);
    }
    messenger.showSnackBar(
      SnackBar(
        // The way through the phone's settings takes a while to read.
        duration: Duration(seconds: allowed ? 4 : 10),
        content: Text(
          allowed
              ? l10n.settingsNotificationsAllowed
              : l10n.settingsNotificationsBlocked,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shown = MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: true);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.alarm),
            title: Text(l10n.settingsReminderTime),
            subtitle: Text('$shown\n${l10n.settingsReminderHelp}'),
            onTap: () => _pickTime(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(l10n.settingsAllowNotifications),
            onTap: () => _allow(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.backup),
            title: Text(l10n.backupTitle),
            onTap: () => context.push('/backup'),
          ),
        ],
      ),
    );
  }
}
