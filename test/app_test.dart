import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/app/home_screen.dart';

void main() {
  testWidgets('app opens on the Indonesian placeholder home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SobatBebekApp()));
    await tester.pumpAndSettle();

    expect(find.text('SobatBebek'), findsOneWidget);
    expect(
      find.text('Belum ada data. Pencatatan harian akan hadir di sini.'),
      findsOneWidget,
    );
    final context = tester.element(find.byType(HomeScreen));
    expect(Localizations.localeOf(context), const Locale('id'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Batal');
  });
}
