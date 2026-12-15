// T1-13 backup screen: reached from the settings and the first-run setup,
// export with a passphrase, and restore only after a yes.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Scrollable, ScaffoldMessenger, ScaffoldMessengerState;
import 'package:share_plus/share_plus.dart' show ShareResultStatus;
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/core/app_version.dart';
import 'package:sobat_bebek/data/backup/backup.dart';
import 'package:sobat_bebek/data/backup/backup_format.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/features/backup/providers.dart';
import 'package:sobat_bebek/features/record/providers.dart';

import '../support/record_app.dart';

void main() {
  /// Files and isolates answer in real time, not the test's.
  Future<void> until(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 400 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
  }

  Future<void> pump(
    WidgetTester tester,
    AppDatabase db, {
    Uint8List? pick,
    List<Uint8List>? shared,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith((ref) async => diskParams()),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          backupPickerProvider.overrideWithValue(() async => pick),
          backupShareProvider.overrideWithValue((file) async {
            shared!.add(file.readAsBytesSync());
            return ShareResultStatus.success;
          }),
        ],
        child: const SobatBebekApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('T1-13 export from the settings, with a passphrase', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, diskParams());
    final shared = <Uint8List>[];
    await pump(tester, db, shared: shared);

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.backupTitle);
    await tapText(tester, l10n.backupProtect);
    await type(tester, l10n.backupPassphrase, 'pendek');
    await tapText(tester, l10n.backupCreate);
    expect(find.text(l10n.backupPassphraseShort(8)), findsOneWidget);
    await type(tester, l10n.backupPassphrase, 'cukup-panjang');
    await type(tester, l10n.backupPassphraseAgain, 'cukup-panjanh');
    await tapText(tester, l10n.backupCreate);
    expect(find.text(l10n.backupPassphraseMismatch), findsOneWidget);
    expect(shared, isEmpty);

    await type(tester, l10n.backupPassphraseAgain, 'cukup-panjang');
    await tester.tap(find.text(l10n.backupCreate));
    await until(tester, find.text(l10n.backupSent));
    expect(isEncrypted(shared.single), isTrue);
  });

  testWidgets('T1-13 a new phone restores from the setup screen', (
    tester,
  ) async {
    usePhone(tester);
    final dir = Directory.systemTemp.createTempSync('sb_t113ui');
    addTearDown(() => dir.deleteSync(recursive: true));
    AppDatabase open(String name) {
      final db = AppDatabase(
        NativeDatabase(File('${dir.path}/$name')),
        clock: const FixedClock(),
      );
      addTearDown(db.close);
      return db;
    }

    final bytes = (await tester.runAsync(() async {
      final old = open('old.sqlite');
      await newCohort(await newFarm(old, diskParams()), name: 'Kandang Lama');
      return exportBackup(
        old,
        appVersion: appVersion,
        passphrase: 'cukup-panjang',
      );
    }))!;
    final db = open('new.sqlite');
    await pump(tester, db, pick: bytes);

    // The progress bar never settles, so no pumpAndSettle while busy.
    Future<void> pickAndUnlock(String passphrase) async {
      await tester.tap(find.text(l10n.restorePick));
      await until(tester, find.text(l10n.restorePassphraseTitle));
      await tester.enterText(field(l10n.backupPassphrase), passphrase);
      await tester.tap(find.text(l10n.restoreOpen));
      await tester.pump();
    }

    await until(tester, find.text(l10n.restoreTitle));
    await tapText(tester, l10n.restoreTitle);
    expect(find.text(l10n.backupCreate), findsNothing);

    await pickAndUnlock('salah-sekali');
    await until(tester, find.text(l10n.restoreWrongPassphrase));

    // No yes, no change.
    await pickAndUnlock('cukup-panjang');
    await until(tester, find.text(l10n.restoreFirstTitle));
    expect(find.textContaining('akan hilang'), findsNothing);
    expect(find.textContaining('2026'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(db.farmDao.current), isNull);

    await pickAndUnlock('cukup-panjang');
    await until(tester, find.text(l10n.restoreStart));
    await tester.tap(find.text(l10n.restoreStart));
    await until(tester, find.text(l10n.unplacedTitle('Kandang Lama')));
    await until(tester, find.text(l10n.restoreDone));

    // With data on the phone the question warns about losing it. The message
    // above would cover the button, so it goes first.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.backupTitle);
    await tester.scrollUntilVisible(
      find.text(l10n.restorePick),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await pickAndUnlock('cukup-panjang');
    await until(tester, find.text(l10n.restoreConfirmTitle));
    expect(find.textContaining('akan hilang'), findsOneWidget);
    expect(find.textContaining('2026'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
  });
}
