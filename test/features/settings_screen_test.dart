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
}
