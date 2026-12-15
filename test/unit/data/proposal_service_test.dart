// K4, K-05 (T5-01): proposals stored as new utility versions, on approval only.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/data/proposal_service.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/param_edit.dart';
import 'package:sobat_bebek/domain/reasoning/proposals.dart';
import 'package:sobat_bebek/domain/record_types.dart';

import '../../support/record_app.dart';

const _path = 'delta_h.a1.c1';

/// [cases] checked cases of A1 where C1 was certain; the first [recovered] got
/// better.
List<CountedOutcome> _cases(int cases, int recovered) => [
  for (var i = 0; i < cases; i++)
    (action: ActionId.a1, causes: {Cause.c1: 1.0}, recovered: i < recovered),
];

void main() {
  late AppDatabase db;
  late ParamStore store;
  late ProposalService service;
  late List<CountedOutcome> outcomes;

  Future<void> start({int learning = 2}) async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final files = [
      ...caseParams(),
      for (final (kind, version) in [
        (ParamKind.utility, 2),
        if (learning == 2) (ParamKind.learning, 2),
      ])
        (
          kind: kind,
          version: version,
          text: File('assets/params/${kind.code}_v$version.json')
              .readAsStringSync(),
        ),
    ];
    final farm = (await newFarm(db, files)).farmId;
    store = ParamStore(db, farmId: farm, blocklist: diskBlocklist());
    outcomes = _cases(10, 0);
    service = ProposalService(
      db,
      farmId: farm,
      blocklist: diskBlocklist(),
      evidence: () async => outcomes,
    );
  }

  Future<double> gain(int version, [String path = _path]) async {
    final json = (await store.version(ParamKind.utility, version))!.row.json;
    return editableValues(
      ParamKind.utility,
      jsonDecode(json) as Map<String, dynamic>,
    )[path]!.toDouble();
  }

  Future<int> activeVersion() async =>
      (await store.activeRow(ParamKind.utility))!.version;

  Future<int> rows() async => (await db.paramSetDao.selectLive().get()).length;

  Future<List<String>> audited(String kind) async => [
    for (final e in await db.auditLogDao.ofKind(kind)) e.paramVersion!,
  ];

  test(
    'K-05 ten failed cases propose a lower gain, and nothing is stored',
    () async {
      await start();
      // Shipped 8 gives (8, 2); ten failures give (8, 12): m = 0.4, target 4/3.
      // The step is capped at 2 points.
      final p = (await service.proposals()).single;
      expect(
        (p.path, p.current, p.proposed, p.capped),
        (_path, 8.0, 6.0, true),
      );
      expect((p.cases, p.recovered), (10, 0));
      expect(await activeVersion(), 2);
      expect(await audited(proposalApproveKind), isEmpty);
    },
  );

  test(
    'K-05 nine cases, or a learning file without the section, propose nothing',
    () async {
      await start();
      outcomes = _cases(9, 0);
      expect(await service.proposals(), isEmpty);
      await start(learning: 1);
      expect(await service.proposals(), isEmpty);
    },
  );

  test(
    'K-05 evidence on A4, A5, A6 or illness never becomes a proposal',
    () async {
      await start();
      outcomes = [
        for (final a in [ActionId.a4, ActionId.a5, ActionId.a6])
          for (final c in [Cause.c4, Cause.c5, Cause.c2, Cause.c3])
            for (var i = 0; i < 12; i++)
              (action: a, causes: {c: 1.0}, recovered: i.isEven),
      ];
      expect(await service.proposals(), isEmpty);
    },
  );

  test(
    'K-05 approval stores a new version, keeps the old and logs it',
    () async {
      await start();
      await service.approve((await service.proposals()).single);

      expect(await activeVersion(), 1001);
      final edit = (await store.activeRow(ParamKind.utility))!;
      expect((edit.changedBy, edit.note), (userAuthor, 'base:2'));
      expect(await gain(1001), 6);
      // The shipped version is as it was and still loads.
      expect(await gain(2), 8);
      expect((await store.version(ParamKind.utility, 2))!.row.active, isFalse);
      // Only that number differs.
      final was = (await store.version(ParamKind.utility, 2))!.row.json;
      expect(
        editableValues(ParamKind.utility, jsonDecode(edit.json)).entries.where(
          (e) =>
              editableValues(ParamKind.utility, jsonDecode(was))[e.key] !=
              e.value,
        ),
        hasLength(1),
      );
      expect(await audited(proposalApproveKind), ['n:10;utility:2>1001']);
      expect(await audited(paramActivateKind), contains('utility:2>1001'));
      // Held back on the same evidence, even though the target is still lower.
      expect(await service.proposals(), isEmpty);
      // New cases reopen it, from the value now in use.
      outcomes = _cases(13, 0);
      final next = (await service.proposals()).single;
      expect((next.current, next.proposed), (6.0, 4.0));
    },
  );

  test('K-05 an approval keeps the farmer\'s other edits', () async {
    await start();
    final active = (await store.activeRow(ParamKind.utility))!;
    await store.saveEdited(ParamKind.utility, {
      'cost_rp.a2': 50000,
      'delta_h.a2.c3': 5,
    }, from: active.id);
    expect(await activeVersion(), 1001);

    await service.approve((await service.proposals()).single);
    expect(await activeVersion(), 1002);
    expect(await gain(1002), 6);
    expect(await gain(1002, 'delta_h.a2.c3'), 5);
    expect(await gain(1002, 'cost_rp.a2'), 50000);
  });

  test('K-05 a proposal the counts no longer support is refused', () async {
    await start();
    final p = (await service.proposals()).single;
    outcomes = _cases(10, 10);
    final before = await rows();
    await expectLater(service.approve(p), throwsStateError);
    expect(await rows(), before);
    expect(await activeVersion(), 2);
  });

  test(
    'K-05 a declined proposal is not shown until more cases back it',
    () async {
      await start();
      await service.decline((await service.proposals()).single);
      expect(await audited(proposalDeclineKind), ['n:10']);
      expect(await activeVersion(), 2);
      expect(await service.proposals(), isEmpty);
      outcomes = _cases(12, 0);
      expect(await service.proposals(), isEmpty);
      outcomes = _cases(13, 0);
      expect((await service.proposals()).single.cases, 13);
    },
  );

  test('K-05 an approval is taken back to the version before it', () async {
    await start();
    expect(await service.lastApproval(), isNull);
    await service.approve((await service.proposals()).single);
    final approval = (await service.lastApproval())!;
    expect((approval.path, approval.from, approval.to), (_path, 2, 1001));

    await service.revert(approval);
    expect(await activeVersion(), 2);
    // Both versions stay stored.
    expect(await gain(1001), 6);
    expect(await gain(2), 8);
    expect(await audited(proposalRevertKind), ['n:10;utility:1001>2']);
    // Not offered again, and not proposed again on the same evidence.
    expect(await service.lastApproval(), isNull);
    expect(await service.proposals(), isEmpty);
    await expectLater(service.revert(approval), throwsStateError);
  });

  test('K-05 taking back after new cases does not bring the same proposal '
      'back', () async {
    await start();
    await service.approve((await service.proposals()).single);
    // Three more cases reopen the pair, from the value in use (6 to 4).
    outcomes = _cases(13, 0);
    expect((await service.proposals()).single.proposed, 4.0);

    await service.revert((await service.lastApproval())!);
    expect(await activeVersion(), 2);
    expect(await audited(proposalRevertKind), ['n:13;utility:1001>2']);
    expect(await service.proposals(), isEmpty);
    // Three more cases after that: shown again, from 8.
    outcomes = _cases(16, 0);
    expect((await service.proposals()).single.current, 8.0);
  });

  test('K-05 a second approval is taken back to the first one', () async {
    await start();
    await service.approve((await service.proposals()).single);
    outcomes = _cases(13, 0);
    await service.approve((await service.proposals()).single);
    expect(await gain(1002), 4);

    await service.revert((await service.lastApproval())!);
    expect(await activeVersion(), 1001);
    expect(await gain(1001), 6);
  });

  test('K-05 an edit made after an approval is not undone by revert', () async {
    await start();
    await service.approve((await service.proposals()).single);
    final active = (await store.activeRow(ParamKind.utility))!;
    await store.saveEdited(ParamKind.utility, {
      'cost_rp.a2': 1,
    }, from: active.id);
    expect(await service.lastApproval(), isNull);
  });

  test('K-05 the audit entries hold no farm text', () async {
    await start();
    await service.approve((await service.proposals()).single);
    for (final e in await db.auditLogDao.ofKind(proposalApproveKind)) {
      expect(e.refId, _path);
      expect(e.paramVersion, matches(RegExp(r'^n:\d+;utility:\d+>\d+$')));
      expect(e.payloadHash, hasLength(64));
    }
  });

  Proposal other(Proposal p, {int? cases, int? recovered}) => Proposal(
    path: p.path,
    action: p.action,
    cause: p.cause,
    current: p.current,
    proposed: p.proposed,
    capped: p.capped,
    cases: cases ?? p.cases,
    recovered: recovered ?? p.recovered,
  );

  test(
    'K-05 approve and decline need the very proposal that was shown',
    () async {
      await start();
      final p = (await service.proposals()).single;
      final before = await rows();
      for (final shown in [other(p, cases: 11), other(p, recovered: 1)]) {
        await expectLater(service.approve(shown), throwsStateError);
        await expectLater(service.decline(shown), throwsStateError);
      }
      expect(await rows(), before);
      expect(await audited(proposalDeclineKind), isEmpty);
      // The entry holds the counts as now recomputed.
      await service.decline(p);
      expect(await audited(proposalDeclineKind), ['n:10']);
    },
  );

  test('K-05 a proposal that is gone cannot be declined', () async {
    await start();
    final p = (await service.proposals()).single;
    outcomes = _cases(9, 0);
    await expectLater(service.decline(p), throwsStateError);
    expect(await audited(proposalDeclineKind), isEmpty);
  });

  test('K-05 a revert needs the approval that was shown', () async {
    await start();
    await service.approve((await service.proposals()).single);
    final shown = (await service.lastApproval())!;
    final stale = (path: shown.path, from: shown.from, to: 1002, cases: 10);
    await expectLater(service.revert(stale), throwsStateError);
    expect(await activeVersion(), 1001);
    await service.revert(shown);
    expect(await activeVersion(), 2);
  });

  test(
    'K-05 repeated approvals stop at the total cap from the shipped value',
    () async {
      await start();
      await service.approve((await service.proposals()).single); // 8 to 6
      outcomes = _cases(13, 0);
      await service.approve((await service.proposals()).single); // 6 to 4
      expect(await gain(1002), 4);
      // Three more cases: the counts point lower still, but 4 is 4 points under 8.
      outcomes = _cases(16, 0);
      final limit = (await service.proposals()).single;
      expect((limit.atLimit, limit.current, limit.proposed), (true, 4.0, 4.0));
      final before = await rows();
      await expectLater(service.approve(limit), throwsStateError);
      await expectLater(service.decline(limit), throwsStateError);
      expect(await rows(), before);
      expect(await gain(await activeVersion()), 4);
    },
  );
}
