// P4 (T3-05): Settings shows the version of the starter guides, or says they are
// not installed. The asset and the folder are replaced, so this passes whether
// or not the checkout has a built kb.sqlite.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/features/library/providers.dart';
import 'package:sobat_bebek/features/record/providers.dart';

import '../../tool/kb_builder.dart';
import '../support/kb_fixture.dart';
import '../support/record_app.dart';

void main() {
  late Directory root;
  late ByteData built;
  late String version;

  setUpAll(() async {
    root = kbRoot({'a.md': sourceFile('kb-a', '## Kandang\nalas kering')});
    version = (await buildKb(root.path)).version;
    built = ByteData.sublistView(
      File('${root.path}/$kbPath').readAsBytesSync(),
    );
  });
  tearDownAll(() => root.deleteSync(recursive: true));

  Future<void> openSettings(WidgetTester tester, ByteData? asset) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => diskParams()),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          kbAssetProvider.overrideWith((ref) async => asset),
          kbFolderProvider.overrideWith(
            (ref) async => Directory('${root.path}/phone'),
          ),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(l10n.kbTitle),
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }

  testWidgets('P4 the version of the guides is shown', (tester) async {
    await openSettings(tester, built);
    expect(find.text(l10n.kbInstalled(version, 1)), findsOneWidget);
  });

  testWidgets('P4 an app without guides says so', (tester) async {
    await openSettings(tester, null);
    expect(find.text(l10n.kbMissing), findsOneWidget);
  });

  testWidgets('P4 a damaged file is reported, not a crash', (tester) async {
    await openSettings(tester, ByteData(16));
    expect(find.text(l10n.kbUnreadable), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
