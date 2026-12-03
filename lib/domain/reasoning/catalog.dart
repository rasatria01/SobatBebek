// R1 action catalog (R-01) and the numbers of the K3 rules and the R4 referral
// gate, read from actions_v*.json. The loader rejects the whole file if any
// text in it matches the R4 blocklist (hard rule 3), so no stored, synced or
// restored catalog can carry one. Which rules exist is code, not data.

import '../record_types.dart';
import '../safety/blocklist.dart';
import 'bn.dart';
import 'referral.dart';

enum ActionId implements Coded {
  a1('a1'), // improve the feed gradually
  a2('a2'), // reduce stress
  a3('a3'), // go back to the old feed gradually
  a4('a4'), // separate sick birds, call a vet
  a5('a5'), // plan culling and replacement
  a6('a6'); // watch without changes, the baseline

  const ActionId(this.code);

  @override
  final String code;
}

/// [title] and [plan] are Indonesian templates; every value in them is one of
/// [planPlaceholders], filled in by the app.
typedef CatalogAction = ({
  ActionId id,
  Set<Cause> causes, // mainly for
  String title,
  String plan,
});

const planPlaceholders = {
  'cohort',
  'start_date',
  'n:live',
  'n:check_day_first',
  'n:check_day_last',
};

// What the title and the plan of A4 must both name.
const _vetWording = ['dokter hewan', 'puskeswan'];

// Guard, not a parameter: a lower end-of-cycle age would in effect switch the
// A5 rule off.
const _minEndOfCycleWk = 52;

class ActionCatalog {
  const ActionCatalog._(this.actions, this.endOfCycleAgeWk, this.referral);

  /// Throws FormatException if any string matches [blocklist], a title or plan
  /// uses a word only templates may not use or a foreign letter, A4 does not name the vet, an action
  /// is missing, a template holds a number or an unknown placeholder, a key is
  /// unknown or a limit is out of range.
  factory ActionCatalog.fromJson(
    Map<String, dynamic> json,
    Blocklist blocklist,
  ) {
    _scan(json, blocklist);
    if (json case {
      'actions': final List<dynamic> list,
      'rules': final Map<String, dynamic> rules,
      'referral': final Map<String, dynamic> referral,
    }) {
      _onlyKeys(json, ['version', 'note', 'actions', 'rules', 'referral']);
      _onlyKeys(rules, ['end_of_cycle_age_wk']);
      final actions = <ActionId, CatalogAction>{};
      for (final item in list) {
        final action = _action(item, blocklist);
        if (actions.containsKey(action.id)) {
          throw FormatException('actions: ${action.id.code} twice');
        }
        actions[action.id] = action;
      }
      if (actions.length != ActionId.values.length) {
        throw const FormatException('actions: needs a1 to a6');
      }
      if (rules['end_of_cycle_age_wk']
          case {'weeks': final int weeks, 'source': final String source}
          when weeks >= _minEndOfCycleWk && source.trim().isNotEmpty) {
        return ActionCatalog._(
          [for (final id in ActionId.values) actions[id]!],
          weeks,
          ReferralParams.fromJson(referral),
        );
      }
      throw const FormatException(
        'actions: end_of_cycle_age_wk needs "weeks" >= $_minEndOfCycleWk '
        'and a "source"',
      );
    }
    throw const FormatException('actions: missing or mistyped section');
  }

  /// A1 to A6, in order.
  final List<CatalogAction> actions;

  /// A5 is only for a cohort older than this, in completed weeks.
  final int endOfCycleAgeWk;

  final ReferralParams referral;
}

CatalogAction _action(Object? json, Blocklist blocklist) {
  if (json
      case {
        'id': final String code,
        'causes': final List<dynamic> causes,
        'title': final String title,
        'plan': final String plan,
        'source': final String source,
      }
      when causes.isNotEmpty && source.trim().isNotEmpty) {
    _onlyKeys(json as Map<String, dynamic>, [
      'id',
      'causes',
      'title',
      'plan',
      'source',
    ]);
    Never bad(String what) =>
        throw FormatException('actions: $code has a bad $what');
    final id = ActionId.values.firstWhere(
      (a) => a.code == code,
      orElse: () => bad('id'),
    );
    for (final text in [title, plan]) {
      _reject(blocklist.findInTemplate(text));
      if (Blocklist.hasForeignCharacter(text)) bad('letter');
      // The referral action must keep sending the farmer to a vet (R4).
      if (id == ActionId.a4 &&
          !_vetWording.every(text.toLowerCase().contains)) {
        bad('vet wording');
      }
    }
    return (
      id: id,
      causes: {
        for (final c in causes)
          Cause.values.firstWhere(
            (v) => v.code == c,
            orElse: () => bad('cause'),
          ),
      },
      title: _template(title) ?? bad('title'),
      plan: _template(plan) ?? bad('plan'),
    );
  }
  throw const FormatException('actions: missing or mistyped action field');
}

final _placeholder = RegExp(r'\{\{([^{}]*)\}\}');
final _forbidden = RegExp(r'[\p{N}{}]', unicode: true);

/// [text], or null if it is empty, names an unknown placeholder or holds a
/// digit or brace outside one.
String? _template(String text) {
  final known = _placeholder
      .allMatches(text)
      .every((m) => planPlaceholders.contains(m[1]));
  final rest = text.replaceAll(_placeholder, ' ');
  return text.trim().isNotEmpty && known && !_forbidden.hasMatch(rest)
      ? text
      : null;
}

void _reject(List<BlockMatch> hits) {
  if (hits.isEmpty) return;
  // The category only: the words stay out of logs.
  throw FormatException('actions: blocked wording (${hits.first.category})');
}

/// Every key and string of the file, not only the templates.
void _scan(Object? value, Blocklist blocklist) {
  switch (value) {
    case final String text:
      _reject(blocklist.find(text));
    case final Map<String, dynamic> map:
      for (final MapEntry(:key, :value) in map.entries) {
        _scan(key, blocklist);
        _scan(value, blocklist);
      }
    case final List<dynamic> list:
      for (final item in list) {
        _scan(item, blocklist);
      }
  }
}

void _onlyKeys(Map<String, dynamic> json, List<String> known) {
  for (final key in json.keys) {
    if (!known.contains(key)) {
      throw FormatException('actions: unknown key $key');
    }
  }
}
