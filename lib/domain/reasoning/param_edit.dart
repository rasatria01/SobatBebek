// K-03 expert edits (T2-09): which numbers of a shipped parameter file may be
// changed on the phone, and how an edited version is built from one.
//
// An edited version is a shipped version with some of these numbers replaced,
// and nothing else: no text, no key, no other value. Its number is above
// [userVersionBase], where no shipped file may ever be, so a later app release
// cannot take it.
//
// R4: the referral limits, the action catalog, the evidence rules and the days
// of deaths are not here, nor the gain and cost of A4 (isolate and call the
// vet). The network's numbers move P(C4), so a case judged with edited ones
// refers on the higher P(C4) of the edited and the shipped network
// (case_pipeline.dart). The two limits that raise the drop alert can only be
// made to alert earlier. The waspada limit is not editable: waspada keeps a
// drop open, so lowering it would join drops and silence the later ones.
// Evidence E8 is left out while nothing observes it.

import 'dart:convert';

import '../record_types.dart';

/// Shipped files stay at or below this; edited versions are above it.
const userVersionBase = 1000;

/// The "source" of a number changed on the phone.
const editedSource = 'edited on this phone';

const editableKinds = [ParamKind.bn, ParamKind.utility, ParamKind.thresholds];

/// Path segments that are never editable, by kind.
const _frozen = {ParamKind.bn: 'e8', ParamKind.utility: 'a4'};

/// An edited version may only lower this limit (points below baseline)...
const turunPointsPath = 'curve.turun_points';

/// ...and only raise this one (a negative ΔHDP7), so a drop alerts no later
/// than with the shipped values.
const turunDropPath = 'curve.turun_d_hdp7_below';

/// The editable numbers of [json] by dotted path, in the order of the file.
Map<String, num> editableValues(ParamKind kind, Map<String, dynamic> json) => {
  for (final path in _paths(kind, json)) path: _read(json, path),
};

/// [base], a shipped file, as edited version [version] with [values] in place of
/// its numbers. Throws FormatException for a path that is not editable or a
/// limit made looser. Ranges are checked by the kind's parser, not here.
Map<String, dynamic> editedJson(
  ParamKind kind,
  Map<String, dynamic> base,
  Map<String, num> values,
  int version,
) {
  if (version <= userVersionBase) {
    throw FormatException('${kind.code}: v$version is a shipped number');
  }
  final old = editableValues(kind, base);
  final next = jsonDecode(jsonEncode(base)) as Map<String, dynamic>;
  next['version'] = version;
  for (final path in values.keys) {
    if (!old.containsKey(path)) {
      throw FormatException('${kind.code}: $path cannot be edited');
    }
  }
  // In the order of the file, so the same edits give the same text.
  for (final MapEntry(key: path, value: from) in old.entries) {
    final to = values[path];
    if (to == null || to == from) continue;
    if (!to.isFinite ||
        path == turunPointsPath && to > from ||
        path == turunDropPath && to < from) {
      throw FormatException('${kind.code}: $path is out of its limit');
    }
    final keys = path.split('.');
    var node = next;
    for (final key in keys.take(keys.length - 1)) {
      node = node[key] as Map<String, dynamic>;
    }
    // One form for a whole number, so it reads back as written.
    final number = to == to.truncateToDouble() ? to.toInt() : to;
    final leaf = node[keys.last];
    if (leaf is Map<String, dynamic>) {
      leaf[_valueKey(leaf)!] = number;
      leaf['source'] = editedSource;
    } else {
      node[keys.last] = number;
    }
  }
  return next;
}

/// O-06 (T3-02): what the farmer may change of an llm file: the two answer
/// models and the low-quota switch. Budgets and embedding settings stay shipped.
typedef LlmChoice = ({String flashLite, String flash, bool saving});

LlmChoice llmChoiceOf(Map<String, dynamic> json) {
  if (json case {
    'flash_lite_model': {'v': final String lite},
    'flash_model': {'v': final String flash},
  }) {
    return (
      flashLite: lite,
      flash: flash,
      saving: switch (json['saving_mode']) {
        {'v': true} => true,
        _ => false,
      },
    );
  }
  throw const FormatException('llm: needs both model IDs');
}

/// The keys of an llm file holding what a model of each role must be named.
const flashLitePatternKey = 'flash_lite_pattern';
const flashPatternKey = 'flash_pattern';

/// Whether [pattern], from an llm file, covers the whole of [id]. Nothing may be
/// picked under a file without one.
bool matchesModelPattern(String? pattern, String id) =>
    pattern != null && RegExp('^(?:$pattern)\$').hasMatch(id);

/// [base], a shipped llm file, as edited version [version] holding [choice]. A
/// model other than the shipped one must match the base's pattern for its role,
/// so that it stays in the class the role's daily budget is for, else
/// FormatException. The shape of the IDs is checked by the kind's parser.
Map<String, dynamic> llmEditedJson(
  Map<String, dynamic> base,
  LlmChoice choice,
  int version,
) {
  if (version <= userVersionBase) {
    throw FormatException('llm: v$version is a shipped number');
  }
  final old = llmChoiceOf(base);
  final next = jsonDecode(jsonEncode(base)) as Map<String, dynamic>;
  next['version'] = version;
  void put(String key, Object value) => next[key] = {
    ...?next[key] as Map<String, dynamic>?,
    'v': value,
    'source': editedSource,
  };
  void pick(String key, String patternKey, String id) {
    final pattern = switch (base[patternKey]) {
      {'v': final String p} => p,
      _ => null,
    };
    if (!matchesModelPattern(pattern, id)) {
      throw FormatException('llm: this model cannot be picked for $key');
    }
    put(key, id);
  }

  if (choice.flashLite != old.flashLite) {
    pick('flash_lite_model', flashLitePatternKey, choice.flashLite);
  }
  if (choice.flash != old.flash) {
    pick('flash_model', flashPatternKey, choice.flash);
  }
  if (choice.saving != old.saving) put('saving_mode', choice.saving);
  return next;
}

/// Throws FormatException unless [text] is exactly what [editedJson], or for an
/// llm file [llmEditedJson], makes of [baseText] with the values [text] holds. A
/// stored or restored version can then differ from the shipped one in what may
/// be edited only.
void checkEdited(ParamKind kind, int version, String text, String baseText) {
  final json = jsonDecode(text);
  final base = jsonDecode(baseText);
  if (!(editableKinds.contains(kind) || kind == ParamKind.llm) ||
      json is! Map<String, dynamic> ||
      base is! Map<String, dynamic> ||
      jsonEncode(
            kind == ParamKind.llm
                ? llmEditedJson(base, llmChoiceOf(json), version)
                : editedJson(kind, base, editableValues(kind, json), version),
          ) !=
          text) {
    throw FormatException('${kind.code} v$version: not an edit of its base');
  }
}

/// The key of the number in {"p": n, "source": s} or {"v": n, "source": s}.
String? _valueKey(Map<String, dynamic> leaf) => leaf.containsKey('p')
    ? 'p'
    : leaf.containsKey('v')
    ? 'v'
    : null;

num _read(Map<String, dynamic> json, String path) {
  Object? node = json;
  for (final key in path.split('.')) {
    node = node is Map<String, dynamic> ? node[key] : null;
  }
  if (node is Map<String, dynamic>) node = node[_valueKey(node)];
  if (node is num) return node;
  throw FormatException('params: no number at $path');
}

/// Empty for a file without them, such as a network-less bn version 1.
List<String> _paths(ParamKind kind, Map<String, dynamic> json) {
  List<String> under(String path, int depth) {
    Object? node = json;
    for (final key in path.split('.')) {
      node = node is Map<String, dynamic> ? node[key] : null;
    }
    if (node is! Map<String, dynamic>) return const [];
    return [
      for (final key in node.keys)
        if (depth == 1) '$path.$key' else ...under('$path.$key', depth - 1),
    ];
  }

  final paths = switch (kind) {
    ParamKind.bn => [
      ...under('network.priors', 1),
      ...under('network.c5_prior_by_age', 1),
      ...under('network.links', 2),
      ...under('network.leaks', 1),
    ],
    ParamKind.utility => [
      ...under('delta_h', 2),
      ...under('cost_rp', 1),
      ...under('extra_feed_g', 1),
    ],
    ParamKind.thresholds => [
      if (json.containsKey('entry')) ...[
        'entry.feed_g_min',
        'entry.feed_g_max',
      ],
      if (json.containsKey('curve')) ...[turunPointsPath, turunDropPath],
    ],
    _ => const <String>[],
  };
  return [
    for (final path in paths)
      if (!path.split('.').contains(_frozen[kind])) path,
  ];
}
