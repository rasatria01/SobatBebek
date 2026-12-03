// R2 test numbers, chosen so that the arithmetic can be done by hand.
import 'package:sobat_bebek/domain/reasoning/utility.dart';

Map<String, Object> val(num v) => {'v': v, 'source': 'test fixture'};

/// With 100 birds and H = 14 one point of dh is 14 eggs.
Map<String, dynamic> utilityJson({
  Map<String, dynamic>? deltaH,
  Map<String, dynamic>? penalty,
  Map<String, num> cost = const {},
  num kappa = 1000,
}) => {
  'horizon_days': val(14),
  'delta_h': deltaH ?? <String, dynamic>{},
  'penalty_rp': penalty ?? <String, dynamic>{},
  'cost_rp': {for (var i = 1; i <= 6; i++) 'a$i': val(cost['a$i'] ?? 0)},
  'confidence': {'tinggi_at_least': val(0.7), 'sedang_at_least': val(0.4)},
  'ask': {
    'top_below': val(0.6),
    'gap_at_most': val(0.15),
    'kappa_rp': val(kappa),
    'max_per_case': val(2),
    'feed_unrecorded_days': val(3),
  },
};

UtilityParams utilityFixture({
  Map<String, dynamic>? deltaH,
  Map<String, dynamic>? penalty,
  Map<String, num> cost = const {},
  num kappa = 1000,
}) => UtilityParams.fromJson(
  utilityJson(deltaH: deltaH, penalty: penalty, cost: cost, kappa: kappa),
);
