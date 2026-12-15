// R3 test plan: an action is tried on the affected cohort only. The catalog
// template says what changes; this holds the values that go into it, the checks
// on day 7 and day 14 and what counts as success.
//
// Only the values are stored. The text is filled when read, and scanned against
// the R4 blocklist after filling, since a cohort name is free text.

import '../reasoning/catalog.dart';
import '../safety/blocklist.dart';

// Guards, not parameters: an action is judged within weeks, and a shorter
// window of deaths would in effect weaken the sudden-deaths rule.
const _maxCheckDay = 90, _minDeathsWindow = 7, _maxDeathsWindow = 30;

// A value on a limit must not miss it by a rounding error.
const _eps = 1e-9;

/// plan_v*.json.
class PlanParams {
  const PlanParams._(
    this.checkDayFirst,
    this.checkDayLast,
    this.successResidualPoints,
    this.deathsWindowDays,
  );

  factory PlanParams.fromJson(Map<String, dynamic> json) {
    num value(String key) {
      if (json[key] case {'v': final num v, 'source': final String source}
          when source.trim().isNotEmpty) {
        return v;
      }
      throw FormatException('plan: $key needs "v" and a "source"');
    }

    final first = value('check_day_first'), last = value('check_day_last');
    final success = value('success_residual_points');
    final window = value('deaths_window_days');
    if (first is! int ||
        last is! int ||
        window is! int ||
        first < 1 ||
        last <= first ||
        last > _maxCheckDay ||
        success <= 0 ||
        success > 100 ||
        window < _minDeathsWindow ||
        window > _maxDeathsWindow) {
      throw const FormatException('plan: a value is out of range');
    }
    return PlanParams._(first, last, success.toDouble(), window);
  }

  final int checkDayFirst;
  final int checkDayLast;

  /// Points the baseline residual must gain by [checkDayLast].
  final double successResidualPoints;

  /// How many days of deaths, ending [deathsWindowDays] - 1 days after the
  /// case's day at the latest, the referral gate reads: the same number of days
  /// before that day and from it on.
  final int deathsWindowDays;
}

/// The values of one plan. [startDate] is a date label.
typedef PlanValues = ({
  String cohortName,
  DateTime startDate,
  int? liveBirds,
  int checkDayFirst,
  int checkDayLast,
  double successResidualPoints,
});

Map<String, Object?> planValuesJson(PlanValues v) => {
  'cohort': v.cohortName,
  'start_date': v.startDate.toIso8601String().substring(0, 10),
  'live': v.liveBirds,
  'check_day_first': v.checkDayFirst,
  'check_day_last': v.checkDayLast,
  'success_residual_points': v.successResidualPoints,
};

PlanValues planValuesFromJson(Object? json) {
  if (json case {
    'cohort': final String cohort,
    'start_date': final String start,
    'live': final int? live,
    'check_day_first': final int first,
    'check_day_last': final int last,
    'success_residual_points': final num success,
  }) {
    return (
      cohortName: cohort,
      startDate: DateTime.parse('${start}T00:00:00Z'),
      liveBirds: live,
      checkDayFirst: first,
      checkDayLast: last,
      successResidualPoints: success.toDouble(),
    );
  }
  throw const FormatException('plan: bad stored values');
}

/// The days to check the result on.
List<DateTime> checkDates(PlanValues v) => [
  for (final day in [v.checkDayFirst, v.checkDayLast])
    v.startDate.add(Duration(days: day)),
];

/// Whether the plan worked: the baseline residual gained at least [points].
/// Null, unknown, if either residual is.
bool? planSucceeded(double? before, double? after, double points) =>
    before == null || after == null ? null : after - before >= points - _eps;

// Guards, not parameters: a name longer than this, or with a sentence in it,
// could read as part of the advice.
const _maxCohortName = 30;
final _sentence = RegExp('[.,:;!?\\n\\r\\v\\f\u0085\u2028\u2029]');

/// Whether a cohort name may stand inside a plan or a referral warning, as far
/// as its shape goes; the blocklist is asked apart.
bool cohortNameFits(String name) =>
    name.runes.length <= _maxCohortName &&
    !_sentence.hasMatch(name) &&
    !Blocklist.hasForeignCharacter(name);

/// [name] if a warning or a heading may show it: it fits and [blocklist] is
/// there and passes it.
String? shownCohortName(String? name, Blocklist? blocklist) =>
    name != null && cohortNameFits(name) && blocklist?.isBlocked(name) == false
    ? name
    : null;

/// [shownCohortName], or [fallback] if the name may not be shown.
String shownCohortNameOr(String? name, Blocklist? blocklist, String fallback) =>
    shownCohortName(name, blocklist) ?? fallback;

final _placeholder = RegExp(r'\{\{([^{}]*)\}\}');

/// The title and plan text of [action]. A cohort name that is empty, does not
/// pass [cohortNameFits] or makes either one match [blocklist] is replaced by
/// [cohortFallback]. Throws FormatException if the text is still blocked.
({String title, String plan}) fillPlan(
  CatalogAction action,
  PlanValues values, {
  required Blocklist blocklist,
  required String cohortFallback,
}) {
  String two(int n) => '$n'.padLeft(2, '0');
  final d = values.startDate;
  // One pass, so a name that looks like a placeholder is not filled again.
  String fill(String template, String cohort) => template.replaceAllMapped(
    _placeholder,
    (m) => switch (m[1]) {
      'cohort' => cohort,
      'start_date' => '${two(d.day)}/${two(d.month)}/${d.year}',
      'n:live' => '${values.liveBirds ?? '?'}',
      'n:check_day_first' => '${values.checkDayFirst}',
      'n:check_day_last' => '${values.checkDayLast}',
      _ => throw const FormatException('plan: unknown placeholder'),
    },
  );
  ({String title, String plan})? safe(String cohort) {
    final title = fill(action.title, cohort), plan = fill(action.plan, cohort);
    return [title, plan].every((t) => blocklist.findInTemplate(t).isEmpty)
        ? (title: title, plan: plan)
        : null;
  }

  final name = values.cohortName;
  return (name.isEmpty || !cohortNameFits(name) ? null : safe(name)) ??
      safe(cohortFallback) ??
      (throw const FormatException('plan: blocked wording'));
}
