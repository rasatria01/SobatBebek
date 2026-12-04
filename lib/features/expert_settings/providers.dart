// K-03 expert settings (T2-09): what the screens show of the parameter
// versions, the preview of an edit with the K1 scenario suite, and the writes.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/params/param_assets.dart';
import '../../data/params/param_content.dart';
import '../../data/params/param_store.dart';

import '../../domain/reasoning/param_edit.dart';
import '../../domain/reasoning/scenarios.dart';
import '../../domain/record_types.dart';
import '../record/providers.dart';

final paramStoreProvider = FutureProvider<ParamStore>((ref) async {
  final db = ref.watch(databaseProvider);
  final blocklist = ref.watch(blocklistProvider.future);
  final farm = await ref.watch(farmProvider.future);
  return ParamStore(db, farmId: farm!.id, blocklist: await blocklist);
});

final scenariosProvider = FutureProvider<List<Scenario>>(
  (ref) => loadScenarioAssets(rootBundle),
);

/// One editable kind as it stands.
typedef KindForm = ({
  ParamSet active,
  ParamSet shipped,

  /// An edit was set aside because the app brought newer shipped values.
  bool setAside,
});

/// 1 for the first version edited on this phone.
int editNumber(int version) => version - userVersionBase;

Map<String, num> valuesOf(ParamSet row) =>
    editableValues(row.kind, jsonDecode(row.json) as Map<String, dynamic>);

/// The first completed week of the mid and of the old age band.
typedef AgeLimits = ({int mid, int old});

/// Null for a version without a network.
AgeLimits? ageLimitsOf(ParamSet row) => switch (jsonDecode(row.json)) {
  {
    'network': {
      'age_bands': {
        'mid_from_week': final int mid,
        'old_from_week': final int old,
      },
    },
  } =>
    (mid: mid, old: old),
  _ => null,
};

final kindFormProvider = FutureProvider.autoDispose.family<KindForm, ParamKind>(
  (ref, kind) async {
    final store = await ref.watch(paramStoreProvider.future);
    final active = (await store.activeRow(kind))!;
    final shipped = (await store.newestShipped(kind))!;
    final history = await store.changes();
    final last = history.where((c) => c.next.kind == kind).lastOrNull;
    final old = last?.old;
    return (
      active: active,
      shipped: shipped,
      setAside:
          last?.next.id == active.id &&
          active.changedBy != userAuthor &&
          old?.changedBy == userAuthor &&
          (baseVersionOf(old!) ?? 0) < shipped.version,
    );
  },
);

/// Newest first.
final paramChangesProvider = FutureProvider.autoDispose<List<ParamChange>>(
  (ref) async => (await (await ref.watch(
    paramStoreProvider.future,
  )).changes()).reversed.toList(),
);

/// One number that differs between two versions.
typedef ValueChange = ({String path, num? old, num? next});

List<ValueChange> valueChanges(Map<String, num> old, Map<String, num> next) => [
  for (final path in {...old.keys, ...next.keys})
    if (old[path] != next[path]) (path: path, old: old[path], next: next[path]),
];

/// What an edit would change and how the suite then does. [current] and
/// [edited] are the same for kinds the suite does not read.
typedef Preview = ({
  List<ValueChange> changes,
  SuiteResult current,
  SuiteResult edited,
});

/// [from] is the id of the version that was edited.
typedef Draft = ({ParamKind kind, String from, Map<String, num> values});

final expertControllerProvider = Provider<ExpertController>(
  ExpertController.new,
);

class ExpertController {
  ExpertController(this._ref);

  final Ref _ref;

  /// Null if the shipped validators refuse the edited numbers. Writes nothing.
  Future<Preview?> preview(Draft draft) async {
    final store = await _ref.read(paramStoreProvider.future);
    final scenarios = await _ref.read(scenariosProvider.future);
    final active = (await store.activeRow(draft.kind))!;
    final base = (await store.newestShipped(draft.kind))!;
    final Map<String, dynamic> json;
    final ParamContent edited;
    try {
      json = editedJson(
        draft.kind,
        jsonDecode(base.json) as Map<String, dynamic>,
        draft.values,
        userVersionBase + 1,
      );
      edited = parseParams(draft.kind, userVersionBase + 1, jsonEncode(json));
    } on FormatException {
      return null;
    }

    final bn = (await store.active(ParamKind.bn))!;
    final actions = (await store.active(ParamKind.actions))!.content;
    final behind = (await store.baseOf(ParamKind.bn, bn.row.version))?.content;
    SuiteResult run(ParamContent network, ParamContent? shipped) => runSuite(
      (network as BnContent).network!,
      (actions as ActionsContent).catalog,
      scenarios,
      shipped: (shipped as BnContent?)?.network,
    );
    final current = run(bn.content, behind);
    return (
      changes: valueChanges(valuesOf(active), editableValues(draft.kind, json)),
      current: current,
      edited: draft.kind == ParamKind.bn
          ? run(edited, parseParams(base.kind, base.version, base.json))
          : current,
    );
  }

  /// Stores the draft as a new version and activates it.
  Future<void> apply(Draft draft) => _write(
    (store) => store.saveEdited(draft.kind, draft.values, from: draft.from),
  );

  Future<void> useShipped(ParamKind kind) =>
      _write((store) => store.activateShipped(kind));

  /// Everything read from the records may follow other limits now, and the
  /// daily run starts (O-01). Judged cases keep their versions.
  Future<void> _write(Future<void> Function(ParamStore store) action) async {
    final store = await _ref.read(paramStoreProvider.future);
    await _ref.read(recordControllerProvider).write((_) => action(store));
    _ref
      ..invalidate(kindFormProvider)
      ..invalidate(paramChangesProvider);
  }
}
