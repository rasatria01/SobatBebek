// P1 CSV history import screen (D-04): the row report and the confirm.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

import '../support/record_app.dart';

void main() {
  testWidgets('P1 D-04 a bad file is reported, a good one imported', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final a = await newCohort(await newFarm(db, diskParams()));
    var csv = 'tanggal;telur_utuh\n02/03/2026;60\n03/03/2026;x\n';
    await pumpRecordApp(
      tester,
      db,
      params: diskParams(),
      pickCsv: () async => (name: 'riwayat.csv', bytes: utf8.encode(csv)),
    );
    await tester.tap(find.byTooltip(l10n.cohortDetails));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.importHistory);

    await tapText(tester, l10n.importPick);
    expect(find.text(l10n.importRejected(1)), findsOneWidget);
    expect(
      find.text(l10n.importRow(3, l10n.importErrCount('telur_utuh', 'x'))),
      findsOneWidget,
    );
    expect(find.text(l10n.importSave), findsNothing);
    expect(await db.dailyRecordDao.forCohort(a), isEmpty);

    // More eggs than birds: shown, then confirmed.
    csv = 'tanggal;telur_utuh\n02/03/2026;60\n03/03/2026;101\n';
    await tapText(tester, l10n.importPick);
    expect(find.text(l10n.importCheckRows), findsOneWidget);
    await tapText(tester, l10n.importSaveAnyway);
    expect(find.text(l10n.importDone(2)), findsOneWidget);
    expect(find.text(l10n.importHistory), findsOneWidget); // back on the cohort
    expect(await db.dailyRecordDao.forCohort(a), hasLength(2));
  });
}
