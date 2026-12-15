// The 3-cohort daily entry flow (P1 · D-02), run by test/ on the host and by
// integration_test/ on a device.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';

import 'record_app.dart';

const _names = ['Kandang A', 'Kandang B', 'Kandang C'];

/// From an empty database: names the farm and makes three cohorts in the app,
/// each with a kandang of its own, then logs today for each, with a record for
/// yesterday.
Future<void> runEntryFlow(
  WidgetTester tester,
  AppDatabase db, {
  List<ParamFile>? params,
}) async {
  await pumpRecordApp(tester, db, params: params);
  await type(tester, l10n.farmName, 'Peternakan Uji');
  await tapText(tester, l10n.farmStart);
  await waitFor(tester, find.text(l10n.cohortsEmpty));

  await openTab(tester, l10n.navFlocks);
  for (final (i, name) in _names.indexed) {
    await tester.tap(find.byTooltip(l10n.cohortAdd));
    await tester.pumpAndSettle();
    await waitFor(tester, field(l10n.cohortName));
    await type(tester, l10n.cohortName, name);
    await type(tester, l10n.startCount, '100');
    await tapText(tester, l10n.nextSplit);
    // Step 2: a new kandang that takes them all.
    await waitFor(tester, find.text(l10n.placeNewCage));
    await tapText(tester, l10n.placeNewCage);
    await waitFor(tester, field(l10n.cageName));
    await type(tester, l10n.cageName, 'Petak ${i + 1}');
    await type(tester, l10n.cageCapacity, '100');
    await tapText(tester, l10n.cageSave);
    await waitFor(tester, find.text(l10n.placeDone));
    await tapText(tester, l10n.save);
    // Back on the list once the cohort is stored.
    await waitFor(tester, field(l10n.cohortName), 0);
    await waitFor(tester, find.text(name));
  }
  // The form made them arrive today. Backdated here, so that yesterday exists
  // without driving the date picker.
  for (final c in await db.cohortDao.all()) {
    await db.cohortDao.edit(
      c.id,
      CohortsCompanion(arrivalDate: Value(yesterday)),
    );
    await db.dailyRecordDao.save(
      DailyRecordsCompanion(
        farmId: Value(c.farmId),
        cohortId: Value(c.id),
        date: Value(yesterday),
        liveStart: const Value(100),
        eggsWhole: const Value(60),
        feedKg: const Value(16.5),
        deaths: const Value(1),
      ),
    );
  }

  await openTab(tester, l10n.navDaily);
  for (final (i, name) in _names.indexed) {
    final row = find.textContaining(name);
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await waitFor(tester, find.text(l10n.liveAtStart(99)));
    expect(textOf(tester, l10n.feedKg), '16,5');
    await type(tester, l10n.eggsWhole, '${61 + i}');
    await type(tester, l10n.eggsCracked, '2');
    await type(tester, l10n.deaths, '0');
    await tapText(tester, l10n.save);
    await waitFor(tester, field(l10n.eggsWhole), 0);
    await waitFor(tester, find.text(l10n.dailyDone), i + 1);
  }

  for (final (i, c) in (await db.cohortDao.all()).indexed) {
    final r = (await db.dailyRecordDao.forDay(c.id, today))!;
    expect(
      (r.liveStart, r.eggsWhole, r.eggsCracked, r.feedKg, r.deaths),
      (99, 61 + i, 2, 16.5, 0),
    );
    expect((r.culls, r.added, r.flags), (null, null, '[]'));
  }
}
