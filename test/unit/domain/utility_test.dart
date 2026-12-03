// R2 utility ranking (R-02).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/rules.dart';
import 'package:sobat_bebek/domain/reasoning/utility.dart';

import '../../../tool/scenario_files.dart';
import '../../support/record_app.dart' show diskBlocklist;
import '../../support/utility_fixture.dart';

const _causes = {
  Cause.c1: 0.5,
  Cause.c2: 0.1,
  Cause.c3: 0.2,
  Cause.c4: 0.1,
  Cause.c5: 0.1,
};

void main() {
  final catalog = ActionCatalog.fromJson(
    readJson(actionsPath),
    diskBlocklist(),
  );
  // 100 birds, H = 14, Rp2000 an egg: g = dh * 28000.
  final params = utilityFixture(
    deltaH: {
      'a1': {'c1': val(10)}, // g = 280000
      'a2': {'c3': val(5)}, // g = 140000
      'a3': {'c2': val(10)}, // g = 280000
      'a4': {'c4': val(5)}, // g = 140000
      'a6': {'c1': val(1)}, // g = 28000
    },
    penalty: {
      'a1': {'c4': val(100000)},
      'a6': {'c4': val(200000)},
    },
    cost: {'a1': 50000, 'a2': 10000, 'a3': 20000, 'a4': 30000, 'a5': 40000},
  );

  RuledActions ruled({bool referred = false}) => applyRules(
    catalog,
    suddenFeedChange: true,
    ageWk: 111,
    referred: referred,
  );

  Ranking rank({bool referred = false, int? birds = 100, int? price = 2000}) =>
      rankActions(
        params,
        ruled(referred: referred),
        _causes,
        liveBirds: birds,
        eggPriceRp: price,
      );

  List<ActionId> ids(Ranking r) => [for (final a in r.actions) a.action.id];

  group('R2 expected utility', () {
    // a1 .5*280000 - .1*100000 - 50000 =  80000
    // a2 .2*140000             - 10000 =  18000
    // a3 .1*280000             - 20000 =   8000
    // a4 .1*140000             - 30000 = -16000
    // a5                       - 40000 = -40000
    // a6 .5*28000  - .1*200000 - 0     =  -6000
    test('R2 hand-computed values, order and gap', () {
      final r = rank();
      expect(ids(r), [
        ActionId.a1,
        ActionId.a2,
        ActionId.a3,
        ActionId.a6,
        ActionId.a4,
        ActionId.a5,
      ]);
      final expected = [80000, 18000, 8000, -6000, -16000, -40000];
      for (final (i, a) in r.actions.indexed) {
        expect(a.eu, closeTo(expected[i], 1e-6), reason: a.action.id.code);
      }
      expect(r.euGap, closeTo(80000 - 18000, 1e-6));
      expect(r.notRanked, isNull);
      expect(r.confidence, Confidence.sedang); // top cause .5
    });

    test('R2 equal values to the rupiah keep the catalog order', () {
      final r = rankActions(
        utilityFixture(),
        ruled(),
        _causes,
        liveBirds: 100,
        eggPriceRp: 2000,
      );
      expect(ids(r), ActionId.values);
      expect(r.euGap, 0);
    });

    test('R2 R4 a referred case is not ranked: A6 never passes A4', () {
      // By value A6 (-6000) would beat A4 (-16000).
      final r = rank(referred: true);
      expect(ids(r), [ActionId.a4, ActionId.a6]);
      expect(r.notRanked, NotRanked.referred);
      expect(r.actions.map((a) => a.eu), [null, null]);
      expect(r.euGap, isNull);
    });

    test('R2 an unknown egg price or live count gives no value in rupiah', () {
      for (final (r, why) in [
        (rank(price: null), NotRanked.noEggPrice),
        (rank(birds: null), NotRanked.noLiveBirds),
      ]) {
        expect(r.notRanked, why);
        expect(ids(r), ActionId.values); // catalog order, not a ranking
        expect(r.actions.every((a) => a.eu == null), isTrue);
        expect(r.euGap, isNull);
        expect(r.confidence, Confidence.sedang);
      }
    });

    test('R2 an egg price of 0 is not set', () {
      final r = rank(price: 0);
      expect(r.notRanked, NotRanked.noEggPrice);
      expect(r.actions.every((a) => a.eu == null), isTrue);
    });

    test('R2 the gap is never below 0', () {
      // A1 -0.4 and A2 -0.1 are equal to the rupiah, so A1 stays first.
      final r = rankActions(
        utilityFixture(
          cost: {
            'a1': 0.4,
            'a2': 0.1,
            'a3': 100,
            'a4': 100,
            'a5': 100,
            'a6': 100,
          },
        ),
        ruled(),
        _causes,
        liveBirds: 100,
        eggPriceRp: 2000,
      );
      expect(ids(r).take(2), [ActionId.a1, ActionId.a2]);
      expect(r.euGap, 0);
    });

    test('R2 confidence limits belong to the higher level', () {
      Confidence of(double top) =>
          confidenceOf(params, {Cause.c1: top, Cause.c2: 0.1});
      expect(of(0.7), Confidence.tinggi);
      expect(of(0.699), Confidence.sedang);
      expect(of(0.4), Confidence.sedang);
      expect(of(0.399), Confidence.rendah);
    });
  });

  group('R2 extra feed cost', () {
    final fed = UtilityParams.fromJson({
      ...utilityJson(
        deltaH: {
          'a1': {'c1': val(10)}, // g = 280000
        },
        cost: {'a2': 1000},
      ),
      'extra_feed_g': {'a1': val(15)},
    });
    // 15 g * 100 birds * 14 days = 21000 g = 21 kg; at Rp8000: Rp168000.
    // a1 = .5 * 280000 - 168000 = -28000.
    double eu(ActionId a, {int birds = 100, int? feed = 8000}) =>
        expectedUtility(
          fed,
          a,
          _causes,
          liveBirds: birds,
          eggPriceRp: 2000,
          feedPriceRp: feed,
        );
    Ranking ranked(int? feed, {int? egg = 2000, bool referred = false}) =>
        rankActions(
          fed,
          ruled(referred: referred),
          _causes,
          liveBirds: 100,
          eggPriceRp: egg,
          feedPriceRp: feed,
        );

    test('R2 extra grams times birds, days and feed price', () {
      expect(eu(ActionId.a1), closeTo(140000 - 168000, 1e-6));
      // Twice the birds: gain and feed both double.
      expect(eu(ActionId.a1, birds: 200), closeTo(-56000, 1e-6));
      // 21 kg at Rp10000 = 210000.
      expect(eu(ActionId.a1, feed: 10000), closeTo(-70000, 1e-6));
      // No extra feed: only the fixed cost, with or without a feed price.
      expect(eu(ActionId.a2, feed: null), -1000);
      expect(eu(ActionId.a6, feed: null), 0);
      expect(ids(ranked(8000)).last, ActionId.a1);
    });

    test('R2 without a feed price nothing is valued, never 0 or a guess', () {
      for (final feed in [null, 0]) {
        final r = ranked(feed);
        expect(r.notRanked, NotRanked.noFeedPrice);
        expect(ids(r), ActionId.values);
        expect(r.actions.every((a) => a.eu == null), isTrue);
        expect(() => eu(ActionId.a1, feed: feed), throwsArgumentError);
      }
      expect(ranked(null, egg: null).notRanked, NotRanked.noEggPrice);
      // A referral never depends on a price.
      final referred = ranked(null, egg: null, referred: true);
      expect(referred.notRanked, NotRanked.referred);
      expect(ids(referred), [ActionId.a4, ActionId.a6]);
    });

    test('R2 the shipped version 2 charges only A1, for 15 g of feed', () {
      final v2 = UtilityParams.fromJson(
        readJson('assets/params/utility_v2.json'),
      );
      expect(v2.extraFeedG, {ActionId.a1: 15});
      expect(v2.costRp.values, everyElement(0));
      final v1 = UtilityParams.fromJson(
        readJson('assets/params/utility_v1.json'),
      );
      expect(v1.needsFeedPrice, isFalse);
      expect(
        (v2.deltaH, v2.penaltyRp, v2.kappaRp).toString(),
        (v1.deltaH, v1.penaltyRp, v1.kappaRp).toString(),
      );
    });

    test('R2 rejects a malformed extra feed', () {
      for (final bad in <Object?>[
        null,
        15,
        {'a7': val(15)},
        {'a1': 15},
        {'a1': val(-1)},
        {'a1': val(101)},
      ]) {
        expect(
          () => UtilityParams.fromJson({...utilityJson(), 'extra_feed_g': bad}),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
  });

  group('R2 parameters', () {
    test(
      'R2 every number of version 1 is from the design or a placeholder',
      () {
        final json = readJson('assets/params/utility_v1.json');
        UtilityParams.fromJson(json);
        final design = <String>[];
        var placeholders = 0;
        void walk(Object? node, String path) {
          if (node is! Map) return;
          if (node.containsKey('v')) {
            final source = node['source'] as String;
            if (source.startsWith('PLACEHOLDER')) {
              placeholders++;
            } else {
              expect(source, 'system design', reason: path);
              design.add(path);
            }
          }
          node.forEach((k, v) => walk(v, '$path.$k'));
        }

        walk(json, '');
        expect(design, [
          '.horizon_days',
          '.confidence.tinggi_at_least',
          '.confidence.sedang_at_least',
          '.ask.top_below',
          '.ask.gap_at_most',
          '.ask.max_per_case',
          '.ask.feed_unrecorded_days',
        ]);
        // 7 dh, 5 penalties, 6 costs, kappa.
        expect(placeholders, 19);
      },
    );

    test('R2 rejects a malformed file', () {
      final bad = <String, void Function(dynamic)>{
        'missing section': (j) => (j as Map).remove('penalty_rp'),
        'missing cost': (j) => (j['cost_rp'] as Map).remove('a5'),
        'negative cost': (j) => j['cost_rp']['a1'] = val(-1),
        'dh above 100': (j) => j['delta_h']['a1'] = {'c1': val(101)},
        'unknown action': (j) => j['delta_h']['a7'] = <String, dynamic>{},
        'unknown cause': (j) => j['delta_h']['a1'] = {'c6': val(1)},
        'bare number': (j) => j['cost_rp']['a1'] = 5,
        'no source': (j) => j['horizon_days'] = {'v': 14},
        'fraction of a day': (j) => j['horizon_days'] = val(1.5),
        'cost with a slipped digit': (j) => j['cost_rp']['a1'] = val(1e9 + 1),
        'penalty too large': (j) =>
            j['penalty_rp']['a1'] = {'c4': val(1e9 + 1)},
        'horizon too long': (j) => j['horizon_days'] = val(91),
        'three questions': (j) => j['ask']['max_per_case'] = val(3),
        'levels crossed': (j) => j['confidence']['sedang_at_least'] = val(0.8),
        'egg price in the file': (j) => j['egg_price_rp'] = val(1),
      };
      for (final MapEntry(key: reason, value: breakIt) in bad.entries) {
        final json = jsonDecode(jsonEncode(utilityJson()));
        breakIt(json);
        expect(
          () => UtilityParams.fromJson(json as Map<String, dynamic>),
          throwsFormatException,
          reason: reason,
        );
      }
    });
  });
}
