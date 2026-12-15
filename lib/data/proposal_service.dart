// K4, K-05 (T5-01): changes proposed from outcomes, data side. Reads the counted
// outcomes and the parameters in use, lists what proposals.dart finds, and on the
// farmer's word stores one as a new utility version through the expert-settings
// path (ParamStore.saveEdited): never an edit in place, and the version before
// stays loadable. Offline, no LLM; every number comes from the records.
//
// Review state is kept in audit_log, which is append-only, in the readable
// ref_id and param_version columns (the payload is only hashed): ref_id is the
// path, param_version is "n:<cases>" and, for an approval or a revert,
// ";utility:<from>><to>". No farm text is stored.
import 'dart:convert';

import '../core/audit_log.dart';
import '../domain/reasoning/param_edit.dart';
import '../domain/reasoning/proposal_params.dart';
import '../domain/reasoning/proposals.dart';
import '../domain/record_types.dart';
import '../domain/safety/blocklist.dart';
import 'database.dart';
import 'params/param_content.dart';
import 'params/param_store.dart';

/// The farmer approved a proposal; it became a new utility version.
const proposalApproveKind = 'proposal_approve';

/// The farmer declined a proposal.
const proposalDeclineKind = 'proposal_decline';

/// The farmer took an approved proposal back to the version before it.
const proposalRevertKind = 'proposal_revert';

final _review = RegExp(r'^n:(\d{1,6})(?:;utility:(\d{1,9})>(\d{1,9}))?$');

typedef _Review = ({String kind, String path, int cases, int? from, int? to});

/// An approved proposal that is still the version in use.
typedef Approval = ({String path, int from, int to, int cases});

class ProposalService {
  ProposalService(
    this._db, {
    required this.farmId,
    required this.blocklist,
    required this.evidence,
  });

  final AppDatabase _db;
  final String farmId;
  final Blocklist blocklist;

  /// The counted outcomes, as [DecisionService.countedOutcomes] reads them.
  final Future<List<CountedOutcome>> Function() evidence;

  late final _store = ParamStore(_db, farmId: farmId, blocklist: blocklist);

  /// What the counts support now: empty while the learning file proposes nothing,
  /// or the version in use is not the newest shipped one or an edit of it.
  Future<List<Proposal>> proposals() async {
    final content = (await _store.active(ParamKind.learning))?.content;
    final learning = (content as LearningContent?)?.learning;
    final params = learning?.proposals;
    final active = await _store.activeRow(ParamKind.utility);
    final shipped = await _store.newestShipped(ParamKind.utility);
    if (learning == null ||
        params == null ||
        active == null ||
        shipped == null ||
        !(active.id == shipped.id ||
            active.changedBy == userAuthor &&
                baseVersionOf(active) == shipped.version)) {
      return const [];
    }
    final reviewed = <String, int>{
      for (final r in await _reviews()) r.path: r.cases,
    };
    return proposeChanges(
      params: params,
      learning: learning,
      outcomes: await evidence(),
      shipped: _gains(shipped.json),
      current: _gains(active.json),
      reviewedAt: reviewed,
    );
  }

  /// Stores [proposal] as a new version of the utility numbers, with the farmer's
  /// other edits kept, and activates it. StateError, writing nothing, if the
  /// counts no longer support exactly this proposal.
  Future<void> approve(Proposal proposal) => _db.transaction(() async {
    final now = await _listed(proposal);
    final active = await _store.activeRow(ParamKind.utility);
    if (now == null || active == null) {
      throw StateError('${proposal.path} is no longer proposed');
    }
    final version = await _store.saveEdited(ParamKind.utility, {
      ..._editable(active.json),
      now.path: now.proposed,
    }, from: active.id);
    await _log(
      proposalApproveKind,
      now,
      '${_cases(now)};utility:${active.version}>$version',
      {'old': now.current, 'new': now.proposed, 'capped': now.capped},
    );
  });

  /// The farmer does not want [proposal] now. It is shown again after more
  /// cases. StateError, writing nothing, if it is no longer listed as shown; the
  /// entry holds the counts as recomputed.
  Future<void> decline(Proposal proposal) => _db.transaction(() async {
    final now = await _listed(proposal);
    if (now == null) throw StateError('${proposal.path} is no longer proposed');
    await _log(proposalDeclineKind, now, _cases(now), const {});
  });

  /// The proposal now listed that is the same as [shown] in every number the
  /// farmer saw, or null. One that is only a notice (at its limit) is never it.
  Future<Proposal?> _listed(Proposal shown) async => (await proposals())
      .where(
        (p) =>
            !p.atLimit &&
            p.path == shown.path &&
            p.current == shown.current &&
            p.proposed == shown.proposed &&
            p.cases == shown.cases &&
            p.recovered == shown.recovered,
      )
      .firstOrNull;

  /// The last approval, if its version is still the one in use.
  Future<Approval?> lastApproval() async {
    final active = await _store.activeRow(ParamKind.utility);
    final last = (await _reviews())
        .where((r) => r.kind != proposalDeclineKind)
        .lastOrNull;
    if (active == null ||
        last == null ||
        last.kind != proposalApproveKind ||
        last.to != active.version) {
      return null;
    }
    return (path: last.path, from: last.from!, to: last.to!, cases: last.cases);
  }

  /// Makes the version before the approval [shown] the one in use again.
  /// StateError if it is not the last approval still in use; FormatException if
  /// the version before cannot be used any more. Its pair is held back like a
  /// declined one.
  Future<void> revert(Approval shown) => _db.transaction(() async {
    final approval = await lastApproval();
    if (approval == null || approval != shown) {
      throw StateError('no approved proposal to take back');
    }
    await _store.activate(ParamKind.utility, approval.from);
    // Held back from the cases there are now, not from those of the approval.
    final cases = await _casesNow(approval.path) ?? approval.cases;
    await AuditLogWriter(_db).append(
      farmId: farmId,
      kind: proposalRevertKind,
      refId: approval.path,
      paramVersion: 'n:$cases;utility:${approval.to}>${approval.from}',
      payload: jsonEncode({
        'path': approval.path,
        'from': approval.to,
        'to': approval.from,
        'by': userAuthor,
      }),
    );
  });

  String _cases(Proposal p) => 'n:${p.cases}';

  /// The cases of the pair of [path] the counts hold now; null without limits.
  Future<int?> _casesNow(String path) async {
    final content = (await _store.active(ParamKind.learning))?.content;
    final params = (content as LearningContent?)?.learning.proposals;
    final pair = proposablePair(path);
    return params == null || pair == null
        ? null
        : likelyCases(await evidence(), pair, params).length;
  }

  Future<void> _log(
    String kind,
    Proposal p,
    String paramVersion,
    Map<String, Object> extra,
  ) => AuditLogWriter(_db).append(
    farmId: farmId,
    kind: kind,
    refId: p.path,
    paramVersion: paramVersion,
    payload: jsonEncode({
      'path': p.path,
      'by': userAuthor,
      'cases': p.cases,
      'recovered': p.recovered,
      ...extra,
    }),
  );

  /// Every review in the audit log, oldest first.
  Future<List<_Review>> _reviews() async {
    final found = <_Review>[];
    for (final entry in await _db.auditLogDao.entries()) {
      final match = _review.firstMatch(entry.paramVersion ?? '');
      final path = entry.refId;
      if (!const {
            proposalApproveKind,
            proposalDeclineKind,
            proposalRevertKind,
          }.contains(entry.kind) ||
          match == null ||
          path == null) {
        continue;
      }
      found.add((
        kind: entry.kind,
        path: path,
        cases: int.parse(match[1]!),
        from: match[2] == null ? null : int.parse(match[2]!),
        to: match[3] == null ? null : int.parse(match[3]!),
      ));
    }
    return found;
  }

  Map<String, num> _editable(String json) => editableValues(
    ParamKind.utility,
    jsonDecode(json) as Map<String, dynamic>,
  );

  Map<String, num> _gains(String json) => {
    for (final e in _editable(json).entries)
      if (e.key.startsWith('delta_h.')) e.key: e.value,
  };
}
