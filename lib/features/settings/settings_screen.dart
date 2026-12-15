// D-07 settings: the evening reminder time and the notification permission, the
// egg and feed prices R2 ranks with, the weather location (D-05), and the ways
// to the AI key (O-06, T3-02), the backup screen (T1-13) and the expert settings
// (T2-09). Also the farmer's documents (P-07) and the version of the starter
// guides (P4).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_body.dart';
import '../../core/app_version.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/notifications.dart';
import '../../core/logger.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'kb_tile.dart';
import 'weather_place_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(reminderMinuteProvider),
    (minute) => whenReady(
      context,
      ref.watch(pricesProvider),
      (prices) =>
          _Settings(TimeOfDay(hour: minute ~/ 60, minute: minute % 60), prices),
    ),
  );
}

class _Settings extends ConsumerWidget {
  const _Settings(this.time, this.prices);

  final TimeOfDay time;
  final Prices prices;

  Widget _price(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int? price,
    required Future<void> Function(int? rp) save,
  }) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        price == null || price == 0
            ? l10n.settingsPriceUnset
            : l10n.settingsPriceValue(price),
      ),
      onTap: () async {
        final entered = await showDialog<({int? rp})>(
          context: context,
          builder: (_) => _PriceDialog(label, price),
        );
        if (entered == null || !context.mounted) return;
        await trySave(context, () => save(entered.rp));
      },
    );
  }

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
      appBar: ScreenHeader(l10n.settings),
      body: ScreenBody(
        children: [
          for (final row in [
            _price(
              context,
              icon: Icons.egg,
              label: l10n.settingsEggPrice,
              price: prices.eggRp,
              save: ref.read(recordControllerProvider).setEggPrice,
            ),
            _price(
              context,
              icon: Icons.grass,
              label: l10n.settingsFeedPrice,
              price: prices.feedPerKgRp,
              save: ref.read(recordControllerProvider).setFeedPrice,
            ),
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
              leading: const Icon(Icons.key),
              title: Text(l10n.aiTitle),
              onTap: () => context.push('/ai'),
            ),
            ListTile(
              leading: const Icon(Icons.backup),
              title: Text(l10n.backupTitle),
              onTap: () => context.push('/backup'),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: Text(l10n.reportOpen),
              onTap: () => context.push('/report'),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: Text(l10n.expertTitle),
              onTap: () => context.push('/expert'),
            ),
            ListTile(
              leading: const Icon(Icons.library_books),
              title: Text(l10n.libraryTitle),
              subtitle: Text(l10n.librarySettingsHelp),
              onTap: () => context.push('/library'),
            ),
            const WeatherPlaceTile(),
            const KbTile(),
            ListTile(
              leading: const Icon(Icons.description),
              title: Text(l10n.licencesTitle),
              // The bundled font's licence is one of them (main.dart).
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: appVersion,
              ),
            ),
          ])
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: row,
            ),
        ],
      ),
    );
  }
}

/// Pops what was entered, an empty field as a null price; nothing on cancel.
class _PriceDialog extends StatefulWidget {
  const _PriceDialog(this.label, this.price);

  final String label;
  final int? price;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _text = TextEditingController(text: widget.price?.toString());

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.label),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CountField(
            controller: _text,
            label: l10n.settingsPriceField,
            autofocus: true,
          ),
          Text(l10n.settingsPriceHelp),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (rp: parseCount(_text.text))),
          child: Text(l10n.settingsPriceSave),
        ),
      ],
    );
  }
}
