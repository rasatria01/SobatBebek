// Shared setup of the record entry tests (P1 · D-01, D-02, D-03, P-01).
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/app.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/domain/safety/blocklist.dart';
import 'package:sobat_bebek/features/import/import_screen.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';

import '../../tool/check_blocklist.dart';
import '../../tool/scenario_files.dart' show readJson;

final l10n = lookupAppLocalizations(const Locale('id'));

/// 10:00 in Jakarta on 10 March 2026.
class FixedClock implements Clock {
  const FixedClock();

  @override
  DateTime nowUtc() => DateTime.utc(2026, 3, 10, 3);
}

final today = DateTime.utc(2026, 3, 10);
final yesterday = DateTime.utc(2026, 3, 9);

/// The shipped parameter files, read from disk: host tests only.
List<ParamFile> diskParams() => [
  for (final kind in [
    ParamKind.actions,
    ParamKind.alerts,
    ParamKind.bn,
    ParamKind.curves,
    ParamKind.reminders,
    ParamKind.thresholds,
  ])
    (
      kind: kind,
      version: 1,
      text: File('assets/params/${kind.code}_v1.json').readAsStringSync(),
    ),
];

/// [diskParams] with what a case needs: the network, utility and plan files.
List<ParamFile> caseParams() => [
  ...diskParams(),
  for (final (kind, version) in [
    (ParamKind.bn, 2),
    (ParamKind.utility, 1),
    (ParamKind.plan, 1),
    (ParamKind.learning, 1),
  ])
    (
      kind: kind,
      version: version,
      text: File('assets/params/${kind.code}_v$version.json')
          .readAsStringSync(),
    ),
];

/// [caseParams] with the later shipped versions: end of lay at 110 weeks and
/// A1 paying for its extra feed.
List<ParamFile> fedCaseParams() => [
  ...caseParams(),
  for (final kind in [ParamKind.actions, ParamKind.utility])
    (
      kind: kind,
      version: 2,
      text: File('assets/params/${kind.code}_v2.json').readAsStringSync(),
    ),
];

Blocklist diskBlocklist() => loadBlocklist('.');

/// A word the shipped blocklist rejects, read from the list so that no test
/// names one (hard rule 3).
String blockedWord() =>
    (((readJson(blocklistPath)['terms'] as Map<String, dynamic>).values.first
                as List)
            .first)
        as String;

/// A unit of the list that is blocked after a number but not on its own.
String unitOnlyAfterNumber(Blocklist list) =>
    ((readJson(blocklistPath)['quantities']
                as Map<String, dynamic>)['after_number']
            as List)
        .cast<String>()
        .firstWhere((u) => !list.isBlocked(u));

Future<RecordStore> newFarm(AppDatabase db, List<ParamFile> params) async {
  final id = await db.farmDao.add(const FarmsCompanion(name: Value('Uji')));
  await ParamStore(db, farmId: id, blocklist: diskBlocklist()).sync(params);
  return RecordStore(db, farmId: id);
}

/// A cohort that arrived on 1 March.
Future<String> newCohort(
  RecordStore store, {
  String name = 'Kandang A',
  int count = 100,
  String breed = 'placeholder',
}) => store.createCohort(
  name: name,
  breedId: breed,
  arrivalDate: DateTime.utc(2026, 3, 1),
  ageAtArrivalWk: 20,
  startCount: count,
);

DayValues values({
  int? eggsWhole,
  int? eggsCracked,
  double? feedKg,
  int? deaths,
  int? culls,
  int? added,
}) => (
  eggsWhole: eggsWhole,
  eggsCracked: eggsCracked,
  feedKg: feedKg,
  deaths: deaths,
  culls: culls,
  added: added,
  note: null,
);

/// A clock a test can move.
class MovingClock implements Clock {
  DateTime now = const FixedClock().nowUtc();

  @override
  DateTime nowUtc() => now;
}

/// Picks [day] of the shown month from the date row labelled [label].
Future<void> pickDay(WidgetTester tester, String label, int day) async {
  await tapText(tester, label);
  final picker = find.byType(DatePickerDialog);
  await tester.tap(find.descendant(of: picker, matching: find.text('$day')));
  await tester.pumpAndSettle();
  await tapText(
    tester,
    MaterialLocalizations.of(tester.element(picker)).okButtonLabel,
  );
}

/// The app. [params] replaces the asset bundle, [pickCsv] the file picker and
/// [notifications] the phone's.
Future<void> pumpRecordApp(
  WidgetTester tester,
  AppDatabase db, {
  List<ParamFile>? params,
  Future<PickedCsv?> Function()? pickCsv,
  AlertNotifier? notifications,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        if (params != null) ...[
          paramFilesProvider.overrideWith((ref) async => params),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
        ],
        if (pickCsv != null) csvPickerProvider.overrideWithValue(pickCsv),
        if (notifications != null)
          alertNotifierProvider.overrideWithValue(notifications),
        ...overrides,
      ],
      child: const SobatBebekApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Shows the main screen named [label] in the bottom bar.
Future<void> openTab(WidgetTester tester, String label) async {
  final tab = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  await waitFor(tester, tab);
  await tester.tap(tab);
  await tester.pumpAndSettle();
}

/// The batch screen of [name], from the list of batches.
Future<void> openBatch(WidgetTester tester, [String name = 'Kandang A']) async {
  await openTab(tester, l10n.navFlocks);
  await tapText(tester, name);
}

/// A 360 x 800 dp screen, for host tests.
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Finder field(String label) => find.widgetWithText(TextField, label);

String textOf(WidgetTester tester, String label) =>
    tester.widget<TextField>(field(label)).controller!.text;

Future<void> type(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
  await tester.pumpAndSettle();
}

/// Pumps until [finder] matches [count] widgets. On a device the database
/// answers from another isolate, so a settled screen can still be waiting.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, [
  int count = 1,
]) async {
  for (var i = 0; i < 100 && finder.evaluate().length != count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsNWidgets(count));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
