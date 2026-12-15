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
      // The settings are longer than the screen: back to the prices at the top.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 600),
      );
      await tester.pumpAndSettle();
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

  testWidgets('D-05 the weather location is checked, saved and cleared', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    await pumpRecordApp(tester, db, params: diskParams());
    Future<(String?, double?, double?)> place() async {
      final farm = (await db.farmDao.current())!;
      return (farm.adm4Code, farm.lat, farm.lon);
    }

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    // Below the fold on a phone: the list builds it only once scrolled to.
    await tester.scrollUntilVisible(
      find.textContaining(l10n.weatherSourcesShort),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining(l10n.weatherUnset), findsOneWidget);
    expect(find.textContaining(l10n.weatherSourcesShort), findsOneWidget);

    await tapText(tester, l10n.weatherTitle);
    expect(find.text(l10n.weatherSent), findsOneWidget);
    expect(find.text(l10n.weatherSources), findsOneWidget);
    await type(tester, l10n.weatherAdm4Label, '3171');
    await type(tester, l10n.weatherLatLabel, '-6,164721');
    await tapText(tester, l10n.settingsPriceSave);
    expect(find.text(l10n.weatherAdm4Invalid), findsOneWidget);
    expect(find.text(l10n.weatherCoordsInvalid), findsOneWidget);
    expect(await place(), (null, null, null));

    await type(tester, l10n.weatherAdm4Label, ' 31.71.03.1001 ');
    await type(tester, l10n.weatherLonLabel, '106.845384');
    await tapText(tester, l10n.settingsPriceSave);
    expect(await place(), ('31.71.03.1001', -6.16, 106.85));
    expect(
      find.textContaining(l10n.weatherAdm4Value('31.71.03.1001')),
      findsOneWidget,
    );
    // Rounded as stored, in the tile and when opened again.
    expect(
      find.textContaining(l10n.weatherCoordsValue('-6.16', '106.85')),
      findsOneWidget,
    );

    await tapText(tester, l10n.weatherTitle);
    expect(textOf(tester, l10n.weatherLatLabel), '-6.16');
    for (final label in [
      l10n.weatherAdm4Label,
      l10n.weatherLatLabel,
      l10n.weatherLonLabel,
    ]) {
      await type(tester, label, '');
    }
    await tapText(tester, l10n.settingsPriceSave);
    expect(await place(), (null, null, null));
  });
}
