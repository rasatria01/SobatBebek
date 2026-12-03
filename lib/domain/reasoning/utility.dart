// R2 utility ranking (R-02): the allowed actions of K3, by expected value in
// rupiah. Utility is additive per cause, so it works with the marginal
// posteriors of K1:
//
//   EU(a)  = sum_i P(C_i | e) [g(a,i) - pen(a,i)] - cost(a)
//   g(a,i) = dh(a,i) / 100 * n * H * p_egg
//   cost(a) = fixed(a) + extra(a) / 1000 * n * H * p_feed
//
// n (live birds), p_egg (egg price) and p_feed (feed price per kg, both from
// Settings) come from the farm's own data; extra(a) is grams of extra feed per
// bird per day. With one of them unknown (a price of 0 is not set) nothing is
// valued: no default stands in for it. p_feed is needed only if the parameters
// name extra feed. Without it that action's cost is unknown, so no order of the
// actions can be told, as without p_egg.
// A referred case is not ranked either; the order is then fixed, A4 first.

import 'dart:math';

import '../record_types.dart';
import 'bn.dart';
import 'catalog.dart';
import 'rules.dart';

/// How sure the app is of the cause, from the top cause's probability. The code
/// is never shown as it is; screens use the ARB.
enum Confidence implements Coded {
  tinggi('tinggi'),
  sedang('sedang'),
  rendah('rendah');

  const Confidence(this.code);

  @override
  final String code;
}

/// Why the actions carry no value in rupiah.
enum NotRanked implements Coded {
  referred('referred'),
  noEggPrice('no_egg_price'),
  noFeedPrice('no_feed_price'),
  noLiveBirds('no_live_birds');

  const NotRanked(this.code);

  @override
  final String code;
}

typedef RankedAction = ({CatalogAction action, double? eu});

typedef Ranking = ({
  /// Every allowed action: best first, or in catalog order with a null eu when
  /// [notRanked] is set.
  List<RankedAction> actions,
  NotRanked? notRanked,

  /// EU of the first minus EU of the second, "how sure the ranking is"; null
  /// without a ranking or a second action.
  double? euGap,
  Confidence confidence,
});

// Same reason as in curve/status.dart: a value on a limit by hand must not miss
// it by a rounding error.
const _eps = 1e-9;

Confidence confidenceOf(UtilityParams params, Map<Cause, double> causes) {
  final top = causes.values.reduce((a, b) => a > b ? a : b);
  return top >= params.tinggiAtLeast - _eps
      ? Confidence.tinggi
      : top >= params.sedangAtLeast - _eps
      ? Confidence.sedang
      : Confidence.rendah;
}

/// EU in rupiah of [action] for a cohort of [liveBirds]. Throws ArgumentError
/// if the action's extra feed has no [feedPriceRp].
double expectedUtility(
  UtilityParams params,
  ActionId action,
  Map<Cause, double> causes, {
  required int liveBirds,
  required int eggPriceRp,
  int? feedPriceRp,
}) {
  if (liveBirds < 0) throw ArgumentError.value(liveBirds, 'liveBirds');
  if (eggPriceRp < 0) throw ArgumentError.value(eggPriceRp, 'eggPriceRp');
  var eu = -params.costRp[action]!;
  final extraG = params.extraFeedG[action] ?? 0;
  if (extraG > 0) {
    if (feedPriceRp == null || feedPriceRp <= 0) {
      throw ArgumentError.value(feedPriceRp, 'feedPriceRp');
    }
    eu -= extraG * liveBirds * params.horizonDays * feedPriceRp / 1000;
  }
  for (final cause in Cause.values) {
    final gain =
        (params.deltaH[action]?[cause] ?? 0) /
        100 *
        liveBirds *
        params.horizonDays *
        eggPriceRp;
    eu += causes[cause]! * (gain - (params.penaltyRp[action]?[cause] ?? 0));
  }
  return eu;
}

/// Ranks what [ruled] allows. Whether the case is referred is read from
/// [ruled] itself, so it cannot be left out here.
///
/// Equal values, to the whole rupiah, keep the catalog order.
Ranking rankActions(
  UtilityParams params,
  RuledActions ruled,
  Map<Cause, double> causes, {
  required int? liveBirds,
  required int? eggPriceRp,
  int? feedPriceRp,
}) {
  final confidence = confidenceOf(params, causes);
  final notRanked = ruled.blocked.containsValue(ActionRule.referralOnly)
      ? NotRanked.referred
      : eggPriceRp == null || eggPriceRp == 0
      ? NotRanked.noEggPrice
      : params.needsFeedPrice && (feedPriceRp == null || feedPriceRp == 0)
      ? NotRanked.noFeedPrice
      : liveBirds == null
      ? NotRanked.noLiveBirds
      : null;
  if (notRanked != null) {
    return (
      actions: [for (final a in ruled.allowed) (action: a, eu: null)],
      notRanked: notRanked,
      euGap: null,
      confidence: confidence,
    );
  }
  final valued = [
    for (final a in ruled.allowed)
      (
        action: a,
        eu: expectedUtility(
          params,
          a.id,
          causes,
          liveBirds: liveBirds!,
          eggPriceRp: eggPriceRp!,
          feedPriceRp: feedPriceRp,
        ),
      ),
  ];
  valued.sort((a, b) {
    final byValue = b.eu.round().compareTo(a.eu.round());
    return byValue != 0 ? byValue : a.action.id.index - b.action.id.index;
  });
  return (
    actions: valued,
    notRanked: null,
    // Within a rupiah the first may be the smaller by a fraction.
    euGap: valued.length < 2 ? null : max(0, valued[0].eu - valued[1].eu),
    confidence: confidence,
  );
}

// Guard, not a parameter: the system design allows two questions per case, so a
// file can only ask less.
const _maxQuestionsPerCase = 2;

// Guards against a slipped digit: no cost or penalty of one cohort comes near a
// billion rupiah, and an action is judged within weeks.
const _maxRp = 1e9;
const _maxHorizonDays = 90;
const _maxExtraFeedG = 100.0; // per bird per day, over a duck's whole ration

/// utility_v*.json: the numbers of R2 and of the follow-up question (K-02).
class UtilityParams {
  const UtilityParams._({
    required this.horizonDays,
    required this.deltaH,
    required this.penaltyRp,
    required this.costRp,
    required this.extraFeedG,
    required this.tinggiAtLeast,
    required this.sedangAtLeast,
    required this.askTopBelow,
    required this.askGapAtMost,
    required this.kappaRp,
    required this.maxQuestionsPerCase,
    required this.feedUnrecordedDays,
  });

  /// Throws FormatException unless every section and every action cost is
  /// there, every number is in range and has a "source", and no key is unknown.
  factory UtilityParams.fromJson(Map<String, dynamic> json) {
    if (json case {
      'horizon_days': final Map<String, dynamic> horizon,
      'delta_h': final Map<String, dynamic> deltaH,
      'penalty_rp': final Map<String, dynamic> penalty,
      'cost_rp': final Map<String, dynamic> cost,
      'confidence': final Map<String, dynamic> confidence,
      'ask': final Map<String, dynamic> ask,
    }) {
      _onlyKeys(json, [
        'version',
        'note',
        'horizon_days',
        'delta_h',
        'penalty_rp',
        'cost_rp',
        'extra_feed_g',
        'confidence',
        'ask',
      ], 'file');
      _onlyKeys(cost, [for (final a in ActionId.values) a.code], 'cost_rp');
      _onlyKeys(confidence, [
        'tinggi_at_least',
        'sedang_at_least',
      ], 'confidence');
      _onlyKeys(ask, [
        'top_below',
        'gap_at_most',
        'kappa_rp',
        'max_per_case',
        'feed_unrecorded_days',
      ], 'ask');
      double share(Map<String, dynamic> from, String key) =>
          _number(from[key], key, max: 1);
      final tinggi = share(confidence, 'tinggi_at_least');
      final sedang = share(confidence, 'sedang_at_least');
      if (sedang >= tinggi) {
        throw const FormatException('utility: sedang must be below tinggi');
      }
      // Optional: version 1 has no extra feed.
      final extra = json.containsKey('extra_feed_g')
          ? json['extra_feed_g']
          : const <String, dynamic>{};
      if (extra is! Map<String, dynamic>) {
        throw const FormatException('utility: extra_feed_g is not an object');
      }
      _onlyKeys(extra, [
        for (final a in ActionId.values) a.code,
      ], 'extra_feed_g');
      return UtilityParams._(
        horizonDays: _whole(
          horizon,
          'horizon_days',
          min: 1,
          max: _maxHorizonDays,
        ),
        deltaH: _table(deltaH, 'delta_h', max: 100),
        penaltyRp: _table(penalty, 'penalty_rp', max: _maxRp),
        costRp: {
          for (final a in ActionId.values)
            a: _number(cost[a.code], 'cost_rp.${a.code}', max: _maxRp),
        },
        extraFeedG: {
          for (final a in ActionId.values)
            if (extra.containsKey(a.code))
              a: _number(
                extra[a.code],
                'extra_feed_g.${a.code}',
                max: _maxExtraFeedG,
              ),
        },
        tinggiAtLeast: tinggi,
        sedangAtLeast: sedang,
        askTopBelow: share(ask, 'top_below'),
        askGapAtMost: share(ask, 'gap_at_most'),
        kappaRp: _number(ask['kappa_rp'], 'kappa_rp'),
        maxQuestionsPerCase: _whole(
          ask['max_per_case'],
          'max_per_case',
          max: _maxQuestionsPerCase,
        ),
        feedUnrecordedDays: _whole(
          ask['feed_unrecorded_days'],
          'feed_unrecorded_days',
          min: 1,
        ),
      );
    }
    throw const FormatException('utility: missing or mistyped section');
  }

  /// H.
  final int horizonDays;

  /// dh(a,i): HDP points recovered within H; a pair not listed recovers none.
  final Map<ActionId, Map<Cause, double>> deltaH;

  /// pen(a,i); a pair not listed has none.
  final Map<ActionId, Map<Cause, double>> penaltyRp;

  /// The fixed part of cost(a), every action.
  final Map<ActionId, double> costRp;

  /// extra(a): grams per bird per day over H; an action not listed needs none.
  final Map<ActionId, double> extraFeedG;

  /// Whether valuing the actions takes the farm's feed price.
  bool get needsFeedPrice => extraFeedG.values.any((g) => g > 0);

  final double tinggiAtLeast;
  final double sedangAtLeast;

  /// K-02: a question is considered when the top cause is below this, or the
  /// top two are no further apart than [askGapAtMost].
  final double askTopBelow;
  final double askGapAtMost;

  /// κ: a question must be worth strictly more than this.
  final double kappaRp;
  final int maxQuestionsPerCase;

  /// E4 may be asked once feed is unrecorded for this many days.
  final int feedUnrecordedDays;
}

/// {action: {cause: {"v": number, "source": text}}}.
Map<ActionId, Map<Cause, double>> _table(
  Map<String, dynamic> json,
  String where, {
  double max = double.maxFinite,
}) {
  _onlyKeys(json, [for (final a in ActionId.values) a.code], where);
  final table = <ActionId, Map<Cause, double>>{};
  for (final action in ActionId.values) {
    if (!json.containsKey(action.code)) continue;
    final row = json[action.code];
    final at = '$where.${action.code}';
    if (row is! Map<String, dynamic>) {
      throw FormatException('utility: $at is not an object');
    }
    _onlyKeys(row, [for (final c in Cause.values) c.code], at);
    table[action] = {
      for (final c in Cause.values)
        if (row.containsKey(c.code))
          c: _number(row[c.code], '$at.${c.code}', max: max),
    };
  }
  return table;
}

double _number(Object? value, String where, {double max = double.maxFinite}) {
  if (value case {'v': final num v, 'source': final String source}
      when v >= 0 && v <= max && source.trim().isNotEmpty) {
    return v.toDouble();
  }
  throw FormatException('utility: $where needs "v" in 0..$max and a "source"');
}

int _whole(Object? value, String where, {int min = 0, int? max}) {
  if (value case {'v': final int v, 'source': final String source}
      when v >= min && (max == null || v <= max) && source.trim().isNotEmpty) {
    return v;
  }
  throw FormatException(
    'utility: $where needs a whole "v" from $min'
    '${max == null ? '' : ' to $max'} and a "source"',
  );
}

void _onlyKeys(Map<String, dynamic> json, List<String> known, String where) {
  for (final key in json.keys) {
    if (!known.contains(key)) {
      throw FormatException('utility: unknown key $where.$key');
    }
  }
}
