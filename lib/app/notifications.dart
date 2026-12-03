// O-01 early warning: the local notification and what tapping it opens.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/daily_runner.dart';
import '../l10n/app_localizations.dart';

abstract interface class AlertNotifier {
  /// Calls [open] with the cohort id of every tapped warning, including the
  /// tap that started the app.
  Future<void> start(void Function(String cohortId) open);

  /// False if the phone does not allow the notification.
  Future<bool> show(AlertNotice notice);
}

/// No phone to notify: nothing counts as shown. main() puts the real one in.
class NoNotifications implements AlertNotifier {
  const NoNotifications();

  @override
  Future<void> start(void Function(String cohortId) open) async {}

  @override
  Future<bool> show(AlertNotice notice) async => false;
}

final alertNotifierProvider = Provider<AlertNotifier>(
  (ref) => const NoNotifications(),
);

/// The fixed wording of a warning. Its numbers come from lib/domain.
({String title, String body}) alertText(
  AppLocalizations l10n,
  AlertNotice notice,
) {
  String two(int n) => '$n'.padLeft(2, '0');
  final d = notice.date;
  final date = '${two(d.day)}/${two(d.month)}/${d.year}';
  return (
    title: l10n.alertTitle(notice.cohortName),
    body: switch (notice.drop) {
      final drop? => l10n.alertBodyDrop(
        date,
        drop.toStringAsFixed(1).replaceAll('.', ','),
      ),
      null => l10n.alertBodyBelow(date),
    },
  );
}

class LocalNotifications implements AlertNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _l10n = lookupAppLocalizations(const Locale('id'));
  void Function(String cohortId)? _open;

  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_alert'),
    ),
    onDidReceiveNotificationResponse: _tapped,
  );

  void _tapped(NotificationResponse? response) {
    final cohortId = response?.payload;
    if (cohortId != null) _open?.call(cohortId);
  }

  @override
  Future<void> start(void Function(String cohortId) open) async {
    _open = open;
    await _ready;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse);
    }
  }

  @override
  Future<bool> show(AlertNotice notice) async {
    await _ready;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    // Asks the first time; Android 13 and up needs the farmer's permission.
    // T1-11: a background job has no screen to ask on, so it must check
    // areNotificationsEnabled() instead.
    if (await android?.requestNotificationsPermission() != true) return false;
    final (:title, :body) = alertText(_l10n, notice);
    await _plugin.show(
      // One per cohort, so a newer warning replaces the older one.
      id: int.parse(
        notice.cohortId.substring(notice.cohortId.length - 7),
        radix: 16,
      ),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'early_warning',
          _l10n.alertChannel,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
      payload: notice.cohortId,
    );
    return true;
  }
}
