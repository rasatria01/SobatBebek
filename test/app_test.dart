import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/theme.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/features/record/home_screen.dart';

import 'support/record_app.dart';

void main() {
  testWidgets('first run opens on the Indonesian farm setup', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpRecordApp(tester, db, params: diskParams());

    expect(find.text('SobatBebek'), findsOneWidget);
    expect(
      find.text('Mulai dengan memberi nama peternakan Anda.'),
      findsOneWidget,
    );
    final context = tester.element(find.byType(HomeScreen));
    expect(Localizations.localeOf(context), const Locale('id'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Batal');
  });

  testWidgets('D-1 follows the system dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await pumpRecordApp(tester, db, params: diskParams());

    final context = tester.element(find.byType(HomeScreen));
    expect(Theme.of(context).colorScheme.surface, darkColors.surface);
  });
}
