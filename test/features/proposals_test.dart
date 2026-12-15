// K4, K-05 (T5-01): the screen of changes proposed from outcomes: empty, a
// proposal approved, declined and taken back. Local only, no network.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/data/proposal_service.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/proposals.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/expert_settings/proposals_providers.dart';

import '../support/record_app.dart';

List<CountedOutcome> _failed(int cases) => [
  for (var i = 0; i < cases; i++)
    (action: ActionId.a1, causes: {Cause.c1: 1.0}, recovered: false),
];

void main() {
  setUp(rootBundle.clear);

  late AppDatabase db;
  late ParamStore store;
  var outcomes = <CountedOutcome>[];

  Future<void> open(
    WidgetTester tester, {
    Future<void> Function(ParamStore store)? seed,
  }) async {
    usePhone(tester);
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final params = [
      ...caseParams(),
      for (final (kind, version) in [
        (ParamKind.utility, 2),
        (ParamKind.learning, 2),
      ])
        (
          kind: kind,
          version: version,
          text: File('assets/params/${kind.code}_v$version.json')
              .readAsStringSync(),
        ),
    ];
    final farm = (await newFarm(db, params)).farmId;
    store = ParamStore(db, farmId: farm, blocklist: diskBlocklist());
    await seed?.call(store);
    final service = ProposalService(
      db,
      farmId: farm,
      blocklist: diskBlocklist(),
      evidence: () async => outcomes,
    );
    await pumpRecordApp(
      tester,
      db,
      params: params,
      overrides: [proposalServiceProvider.overrideWith((ref) async => service)],
    );
    await tester.tap(find.byTooltip(l10n.settings));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.expertTitle);
  }

  Future<int> version() async =>
      (await store.activeRow(ParamKind.utility))!.version;

  testWidgets(
    'K-05 without enough cases the screen says there is no proposal',
    (tester) async {
      outcomes = _failed(9);
      await open(tester);
      expect(find.text(l10n.proposalsRow), findsOneWidget);
      expect(find.textContaining(l10n.proposalsWaiting(1)), findsNothing);
      await tapText(tester, l10n.proposalsRow);
      expect(find.text(l10n.proposalsIntro), findsOneWidget);
      expect(find.text(l10n.proposalsEmpty), findsOneWidget);
      expect(find.text(l10n.proposalApprove), findsNothing);
    },
  );

  testWidgets('K-05 a proposal shows its evidence and changes nothing '
      'until it is approved, then can be taken back', (tester) async {
    outcomes = _failed(10);
    await open(tester);
    expect(find.text(l10n.proposalsWaiting(1)), findsOneWidget);
    await tapText(tester, l10n.proposalsRow);

    expect(find.text(l10n.proposalEvidence(10, 0)), findsOneWidget);
    expect(find.text(l10n.expertOldNew('8', '6')), findsOneWidget);
    expect(find.text(l10n.proposalCapped), findsOneWidget);
    expect(find.text(l10n.proposalWhy), findsOneWidget);
    expect(find.text(l10n.expertSuiteUnaffected), findsOneWidget);
    // Only words: no code of an action or a cause.
    expect(find.textContaining(RegExp(r'\b[ac][1-6]\b')), findsNothing);
    expect(await version(), 2);

    await tapText(tester, l10n.proposalApprove);
    expect(find.text(l10n.proposalApproved), findsOneWidget);
    expect(await version(), 1001);
    expect(find.text(l10n.proposalApprove), findsNothing);
    expect(find.text(l10n.proposalLastTitle), findsOneWidget);

    // The first notice goes before the next one shows.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapText(tester, l10n.proposalRevert);
    expect(find.text(l10n.proposalReverted), findsOneWidget);
    expect(await version(), 2);
    expect(find.text(l10n.proposalLastTitle), findsNothing);
    // Not proposed again on the same cases.
    expect(find.text(l10n.proposalEvidence(10, 0)), findsNothing);
    expect(find.text(l10n.proposalsEmpty), findsOneWidget);
  });

  testWidgets('K-05 a declined proposal is gone and nothing is changed', (
    tester,
  ) async {
    outcomes = _failed(10);
    await open(tester);
    await tapText(tester, l10n.proposalsRow);
    await tapText(tester, l10n.proposalDecline);

    expect(find.text(l10n.proposalDeclined), findsOneWidget);
    expect(find.text(l10n.proposalEvidence(10, 0)), findsNothing);
    expect(await version(), 2);
    expect(await db.auditLogDao.ofKind(proposalDeclineKind), hasLength(1));
  });

  testWidgets('K-05 a proposal the cases no longer support says so', (
    tester,
  ) async {
    outcomes = _failed(10);
    await open(tester);
    await tapText(tester, l10n.proposalsRow);
    outcomes = _failed(9);
    await tapText(tester, l10n.proposalApprove);

    expect(find.text(l10n.proposalChanged), findsOneWidget);
    expect(await version(), 2);
    expect(find.text(l10n.proposalsEmpty), findsOneWidget);
  });

  testWidgets('K-05 a second tap while a write runs does nothing', (
    tester,
  ) async {
    outcomes = _failed(10);
    await open(tester);
    await tapText(tester, l10n.proposalsRow);
    final approve = find.text(l10n.proposalApprove);
    await tester.ensureVisible(approve);
    await tester.pumpAndSettle();
    await tester.tap(approve);
    await tester.tap(approve);
    await tester.tap(find.text(l10n.proposalDecline), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text(l10n.proposalApproved), findsOneWidget);
    expect(find.text(l10n.proposalChanged), findsNothing);
    expect(await version(), 1001);
    expect(await db.auditLogDao.ofKind(proposalDeclineKind), isEmpty);
  });

  testWidgets('K-05 a gain at its limit is told, with nothing to approve', (
    tester,
  ) async {
    outcomes = _failed(10);
    await open(
      tester,
      seed: (store) async => store.saveEdited(ParamKind.utility, {
        'delta_h.a1.c1': 4,
      }, from: (await store.activeRow(ParamKind.utility))!.id),
    );
    await tapText(tester, l10n.proposalsRow);

    expect(find.text(l10n.proposalAtLimit), findsOneWidget);
    expect(find.text(l10n.proposalApprove), findsNothing);
    expect(find.text(l10n.proposalDecline), findsNothing);
  });
}
