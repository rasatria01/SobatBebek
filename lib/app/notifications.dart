// O-01 early warning, R4 referral and D-07 reminders: the local notifications
// and what a tap on one carries.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../background/reminders.dart';
import '../data/daily_runner.dart';
import '../l10n/app_localizations.dart';

/// Starts the payload of a referral warning, before the case id. An early
/// warning carries the cohort id alone.
const casePayload = 'case:';

abstract interface class AlertNotifier {
  /// Calls [open] with the payload of every tapped warning, including the tap
  /// that started the app.
  Future<void> start(void Function(String payload) open);

  /// False if the phone does not allow the notification.
  Future<bool> show(AlertNotice notice);

  /// A referral warning (R4); false as for [show].
  Future<bool> refer(ReferralNotice notice);

  /// A D-07 reminder; false as for [show].
  Future<bool> remind(Reminder reminder);

  /// Asks the farmer if need be; true if notifications are allowed.
  Future<bool> requestPermission();
}

/// No phone to notify: nothing counts as shown. main() puts the real one in.
class NoNotifications implements AlertNotifier {
  const NoNotifications();

  @override
  Future<void> start(void Function(String payload) open) async {}

  @override
  Future<bool> show(AlertNotice notice) async => false;

  @override
  Future<bool> refer(ReferralNotice notice) async => false;

  @override
  Future<bool> remind(Reminder reminder) async => false;

  @override
  Future<bool> requestPermission() async => false;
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
    title: l10n.alertTitle(notice.cohortName ?? l10n.caseCohortFallback),
    body: switch (notice.drop) {
      final drop? => l10n.alertBodyDrop(
        date,
        drop.toStringAsFixed(1).replaceAll('.', ','),
      ),
      null => l10n.alertBodyBelow(date),
    },
  );
}

/// The fixed wording of a referral warning (R4): see a vet, nothing to give.
({String title, String body}) referralText(
  AppLocalizations l10n,
  ReferralNotice notice,
) => (
  title: l10n.referralTitle(notice.cohortName ?? l10n.caseCohortFallback),
  body: notice.sameDay
      ? '${l10n.referralMessage} ${l10n.referralSameDay}'
      : l10n.referralMessage,
);

/// One id per cohort, so a newer notification replaces the older one.
int _cohortNoticeId(String cohortId) =>
    int.parse(cohortId.substring(cohortId.length - 7), radix: 16);

/// The fixed wording of a reminder.
({String title, String body}) reminderText(
  AppLocalizations l10n,
  Reminder reminder,
) => switch (reminder) {
  EveningReminder(:final cohortNames) => (
    title: l10n.reminderEveningTitle,
    body: l10n.reminderEveningBody(cohortNames.join(', ')),
  ),
  OutcomeReminder() => (
    title: l10n.reminderOutcomeTitle,
    body: l10n.reminderOutcomeBody,
  ),
  BackupReminder() => (
    title: l10n.reminderBackupTitle,
    body: l10n.reminderBackupBody,
  ),
};

class LocalNotifications implements AlertNotifier {
  /// [canAsk] is false in the background job: it has no screen to ask on.
  LocalNotifications({this.canAsk = true});

  final bool canAsk;
  final _plugin = FlutterLocalNotificationsPlugin();
  final _l10n = lookupAppLocalizations(const Locale('id'));
  void Function(String payload)? _open;

  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_alert'),
    ),
    onDidReceiveNotificationResponse: _tapped,
  );

  void _tapped(NotificationResponse? response) {
    final payload = response?.payload;
    if (payload != null) _open?.call(payload);
  }

  @override
  Future<void> start(void Function(String payload) open) async {
    _open = open;
    await _ready;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse);
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    await _ready;
    return await _android?.requestNotificationsPermission() == true;
  }

  /// Android 13 and up needs the farmer's permission.
  Future<bool> _allowed() async {
    if (canAsk) return requestPermission(); // asks the first time
    await _ready;
    return await _android?.areNotificationsEnabled() == true;
  }

  @override
  Future<bool> show(AlertNotice notice) async {
    if (!await _allowed()) return false;
    final (:title, :body) = alertText(_l10n, notice);
    await _plugin.show(
      // One per cohort, so a newer warning replaces the older one.
      id: _cohortNoticeId(notice.cohortId),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'early_warning',
          _l10n.alertChannel,
          importance: Importance.high,
          priority: Priority.high,
          // A warning shown again while still on screen makes no sound.
          onlyAlertOnce: true,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
      payload: notice.cohortId,
    );
    return true;
  }

  @override
  Future<bool> refer(ReferralNotice notice) async {
    if (!await _allowed()) return false;
    final (:title, :body) = referralText(_l10n, notice);
    await _plugin.show(
      id: _cohortNoticeId(notice.cohortId),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'referral',
          _l10n.referralChannel,
          tag: 'referral', // keeps these ids apart from the warnings'
          importance: Importance.max,
          priority: Priority.max,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
      payload: '$casePayload${notice.caseId}',
    );
    return true;
  }

  @override
  Future<bool> remind(Reminder reminder) async {
    if (!await _allowed()) return false;
    final (:title, :body) = reminderText(_l10n, reminder);
    await _plugin.show(
      id: switch (reminder) {
        EveningReminder() => 1,
        BackupReminder() => 2,
        OutcomeReminder() => 3,
      },
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          _l10n.reminderChannel,
          tag: 'reminder', // keeps these ids apart from the warnings'
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
    );
    return true;
  }
}
