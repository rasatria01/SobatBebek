// K-03 expert settings (T2-09): a number is edited, checked against the suite,
// taken into use as a new version, logged and taken back.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/expert_settings/labels.dart';

import '../../tool/scenario_files.dart';
import '../support/record_app.dart';

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).last);
  await tester.pumpAndSettle();
}

String okLabel(WidgetTester tester) =>
    MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
        .okButtonLabel;

String cancelLabel(WidgetTester tester) =>
    MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
        .cancelButtonLabel;

void main() {
  // The bundle keeps loads of an earlier test, which never end in a new one.
  setUp(rootBundle.clear);

  test('K-03 every editable number has a label of its own', () {
    for (final (kind, path) in [
      (ParamKind.bn, bnPath),
      (ParamKind.utility, utilityPath),
      (ParamKind.thresholds, 'assets/params/thresholds_v1.json'),
    ]) {
      final labels = [
        for (final key in editableValues(kind, readJson(path)).keys)
          valueField(l10n, kind, key, ages: (mid: 40, old: 80)),
      ];
      expect({
        for (final f in labels) '${f.section}/${f.label}',
      }, hasLength(labels.length));
    }
  });

  test('K-03 a typed number is read with a comma only', () {
    final chance = valueField(l10n, ParamKind.bn, 'network.priors.c1');
    final drop = valueField(l10n, ParamKind.thresholds, turunDropPath);
    expect(typedValue(chance, '33,3'), 0.333);
    expect(typedValue(drop, '4'), -4);
    expect(valueText(l10n, drop, -5), '5');
    expect(valueText(l10n, chance, 0.15), '15%');
    final cost = valueField(l10n, ParamKind.utility, 'cost_rp.a2');
    expect(valueText(l10n, cost, 50000), 'Rp 50.000');
    expect(inputText(cost, 50000), '50000');
    final young = valueField(
      l10n,
      ParamKind.bn,
      'network.c5_prior_by_age.young',
      ages: (mid: 40, old: 80),
    );
    expect(young.label, l10n.expertAgeYoung(40));
    for (final text in ['5.000', '', '-1', 'x', '1,']) {
      expect(typedValue(chance, text), isNull, reason: text);
    }
  });

  testWidgets('K-03 an edit is checked, used, logged and taken back', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final farm = (await newFarm(db, caseParams())).farmId;
    final store = ParamStore(db, farmId: farm, blocklist: diskBlocklist());
    await pumpRecordApp(tester, db, params: caseParams());

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.expertTitle);
    await tapText(tester, l10n.expertLimits);

    Future<void> enter(String label, String text) async {
      await tapText(tester, label);
      await tester.enterText(find.byType(TextField), text);
      await tapText(
        tester,
        MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
            .okButtonLabel,
      );
    }

    // A later alert is refused in the dialog.
    await enter(l10n.expertDropPoints, '9');
    expect(find.text(l10n.expertOnlyEarlier), findsOneWidget);
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
          .cancelButtonLabel,
    );

    // Numbers that do not fit each other are refused before use.
    await enter(l10n.expertDropPoints, '2');
    await tapText(tester, l10n.expertCheck);
    expect(find.textContaining(l10n.expertInvalidWatch('3')), findsOneWidget);
    expect(find.text(l10n.expertApply), findsNothing);
    await back(tester);

    await enter(l10n.expertDropPoints, '5');
    await tapText(tester, l10n.expertCheck);
    await waitFor(tester, find.text(l10n.expertSuiteTitle));
    expect(find.text(l10n.expertSuiteUnaffected), findsOneWidget);
    expect(find.textContaining(l10n.expertOldNew('6', '5')), findsOneWidget);
    // Nothing is stored by checking.
    expect((await store.activeRow(ParamKind.thresholds))!.version, 1);
    await tapText(tester, l10n.expertApply);

    expect((await store.activeRow(ParamKind.thresholds))!.version, 1001);
    // Back at the list.
    expect(find.text(l10n.expertHistory), findsOneWidget);
    expect(find.textContaining(l10n.expertEdited(1)), findsOneWidget);

    await tapText(tester, l10n.expertLimits);
    await tapText(tester, l10n.expertUseShipped);
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
          .okButtonLabel,
    );
    expect((await store.activeRow(ParamKind.thresholds))!.version, 1);
    await back(tester);

    // The "applied" snack bar covers the history tile at the foot of the list.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await tapText(tester, l10n.expertHistory);
    // The older change is below the fold on a phone.
    for (final change in [
      l10n.expertOldNew('5', '6'),
      l10n.expertOldNew('6', '5'),
    ]) {
      await tester.scrollUntilVisible(
        find.textContaining(change),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.textContaining(change), findsOneWidget);
    }
  });

  testWidgets('K-03 leaving or resetting a changed draft asks first', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final farm = (await newFarm(db, caseParams())).farmId;
    final store = ParamStore(db, farmId: farm, blocklist: diskBlocklist());
    await store.saveEdited(ParamKind.thresholds, {
      turunPointsPath: 5,
    }, from: (await store.activeRow(ParamKind.thresholds))!.id);
    await pumpRecordApp(tester, db, params: caseParams());
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.expertTitle);

    // Nothing changed: back goes at once.
    await tapText(tester, l10n.expertLimits);
    await back(tester);
    expect(find.text(l10n.expertHistory), findsOneWidget);

    await tapText(tester, l10n.expertLimits);
    await tapText(tester, l10n.expertUseShipped);
    expect(find.textContaining(l10n.expertUseShippedDiscard), findsNothing);
    await tapText(tester, cancelLabel(tester));

    await tapText(tester, l10n.expertFeedMin);
    await tester.enterText(find.byType(TextField), '90');
    await tapText(tester, okLabel(tester));
    await tapText(tester, l10n.expertUseShipped);
    expect(find.textContaining(l10n.expertUseShippedDiscard), findsOneWidget);
    await tapText(tester, cancelLabel(tester));

    await back(tester);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await tapText(tester, cancelLabel(tester));
    expect(find.textContaining('· ${l10n.expertUnsaved}'), findsOneWidget);
    await back(tester);
    await tapText(tester, l10n.discard);
    expect(find.text(l10n.expertHistory), findsOneWidget);
  });

  for (final reverted in [false, true]) {
    testWidgets(
      'K-03 a newer release ${reverted ? 'after going back says nothing' : 'says the edit was set aside'}',
      (tester) async {
        usePhone(tester);
        final db = AppDatabase(
          NativeDatabase.memory(),
          clock: const FixedClock(),
        );
        addTearDown(db.close);
        final farm = (await newFarm(db, caseParams())).farmId;
        final store = ParamStore(db, farmId: farm, blocklist: diskBlocklist());
        const kind = ParamKind.thresholds;
        await store.saveEdited(kind, {
          turunPointsPath: 5,
        }, from: (await store.activeRow(kind))!.id);
        if (reverted) await store.activateShipped(kind);
        final v1 = caseParams().firstWhere((f) => f.kind == kind);
        final newer = [
          ...caseParams(),
          (
            kind: kind,
            version: 2,
            text: jsonEncode({
              ...jsonDecode(v1.text) as Map<String, dynamic>,
              'version': 2,
            }),
          ),
        ];
        await pumpRecordApp(tester, db, params: newer);
        await tester.tap(find.byTooltip(l10n.settings));
        await tester.pumpAndSettle();
        await tapText(tester, l10n.expertTitle);

        expect((await store.activeRow(kind))!.version, 2);
        expect(
          find.textContaining(l10n.expertSetAside),
          reverted ? findsNothing : findsOneWidget,
        );
      },
    );
  }

  testWidgets('K-03 K1 an edited network is shown against the suite', (
    tester,
  ) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    await newFarm(db, caseParams());
    await pumpRecordApp(tester, db, params: caseParams());

    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.expertTitle);
    await tapText(tester, l10n.expertCauses);
    // The first row: the chance of the first cause.
    await tapText(tester, l10n.causeFeed);
    await tester.enterText(find.byType(TextField), '25');
    await tapText(
      tester,
      MaterialLocalizations.of(tester.element(find.byType(AlertDialog)))
          .okButtonLabel,
    );
    await tapText(tester, l10n.expertCheck);
    await waitFor(tester, find.text(l10n.expertSuiteTitle));
    // Section, sign and values each on a line of their own.
    expect(
      find.text(
        '${l10n.expertPriorSection}\n${l10n.causeFeed}\n'
        '${l10n.expertOldNew('20%', '25%')}',
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.expertSuiteUnaffected), findsNothing);
    final total = loadScenarios().length;
    expect(find.textContaining('dari $total contoh'), findsNWidgets(2));
    expect(find.text(l10n.expertApply), findsOneWidget);
    expect(await db.paramSetDao.all(), hasLength(caseParams().length));
  });
}
