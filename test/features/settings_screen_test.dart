// D-07 settings: the reminder time is shown, changed and rescheduled.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/data/database.dart';

import '../support/record_app.dart';

void main() {
  testWidgets('D-07 the evening reminder time can be changed', (tester) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    await pumpRecordApp(tester, db, params: diskParams());

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    expect(find.textContaining('18.00'), findsOneWidget);

    await tapText(tester, l10n.settingsReminderTime);
    // The picker's keyboard entry.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, '17');
    await tester.enterText(fields.last, '30');
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(find.byType(TimePickerDialog)))
          .okButtonLabel,
    );

    expect(find.textContaining('17.30'), findsOneWidget);
    expect((await db.farmDao.current())!.reminderMinute, 17 * 60 + 30);

    await tapText(tester, l10n.settingsAllowNotifications);
    expect(find.text(l10n.settingsNotificationsBlocked), findsOneWidget);
  });

  testWidgets('R2 egg and feed prices are entered, changed and cleared', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    await pumpRecordApp(tester, db, params: diskParams());
    Future<(int?, int?)> prices() async {
      final farm = (await db.farmDao.current())!;
      return (farm.eggPriceRp, farm.feedPriceRp);
    }

    Future<void> enter(String label, String text) async {
      await tapText(tester, label);
      await type(tester, l10n.settingsPriceField, text);
      await tapText(tester, l10n.settingsPriceSave);
    }

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    expect(find.text(l10n.settingsPriceUnset), findsNWidgets(2));

    await enter(l10n.settingsEggPrice, '1900');
    await enter(l10n.settingsFeedPrice, '8400');
    expect(await prices(), (1900, 8400));
    expect(find.text('Rp1.900'), findsOneWidget);
    expect(find.text('Rp8.400'), findsOneWidget);

    // Cancelled: nothing changes.
    await tapText(tester, l10n.settingsEggPrice);
    await type(tester, l10n.settingsPriceField, '5');
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
          .cancelButtonLabel,
    );
    expect(await prices(), (1900, 8400));

    // Empty, or 0, is not set.
    await enter(l10n.settingsEggPrice, '');
    await enter(l10n.settingsFeedPrice, '0');
    expect(await prices(), (null, null));
    expect(find.text(l10n.settingsPriceUnset), findsNWidgets(2));
  });
}
