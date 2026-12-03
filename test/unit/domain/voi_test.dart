// R2 follow-up question (K-02), with determinism and the BN + VoI benchmark.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/evidence/evidence.dart';
import 'package:sobat_bebek/domain/evidence/params.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/rules.dart';
import 'package:sobat_bebek/domain/reasoning/utility.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';

import '../../../tool/scenario_files.dart';
import '../../support/record_app.dart' show diskBlocklist, l10n;
import '../../support/utility_fixture.dart';

Map<String, Object> _p(num p) => {'p': p, 'source': 'test fixture'};

/// Only C1 (to E4) and C2 (to E9) have links.
BnParams _bn() => BnParams.fromJson({
  'network': {
    'age_bands': {
      'mid_from_week': 40,
      'old_from_week': 80,
      'source': 'test fixture',
    },
    'priors': {'c1': _p(0.5), 'c2': _p(0.2), 'c3': _p(0.1), 'c4': _p(0.1)},
    'c5_prior_by_age': {
      'young': _p(0.05),
      'mid': _p(0.05),
      'old': _p(0.05),
      'unknown': _p(0.05),
    },
    'leaks': {
      for (final e in EvidenceId.values) e.code: _p(0.05),
      'e4': _p(0.1),
    },
    'links': {
      'c1': {'e4': _p(0.8)},
      'c2': {'e9': _p(0.9)},
      'c3': <String, Object>{},
      'c4': <String, Object>{},
      'c5': <String, Object>{},
    },
  },
});

void main() {
  final catalog = ActionCatalog.fromJson(
    readJson(actionsPath),
    diskBlocklist(),
  );
  final bn = _bn();

  // 100 birds, H = 14, Rp1000 an egg: g = dh * 14000.
  UtilityParams params({num kappa = 1000}) => utilityFixture(
    deltaH: {
      'a1': {'c1': val(10)}, // g = 140000
      'a3': {'c2': val(20)}, // g = 280000
    },
    cost: {'a1': 50000, 'a2': 100000, 'a3': 20000, 'a4': 100000, 'a5': 100000},
    kappa: kappa,
  );

  QuestionChoice choose({
    num kappa = 1000,
    Observations observed = const {},
    int? birds = 100,
    int? price = 1000,
    bool referred = false,
    int feedDays = 3,
    bool cracks = true,
    Set<EvidenceId> asked = const {},
  }) => chooseQuestion(
    bn: bn,
    catalog: catalog,
    params: params(kappa: kappa),
    observed: observed,
    ageWk: 30,
    liveBirds: birds,
    eggPriceRp: price,
    referred: referred,
    feedDaysUnrecorded: feedDays,
    crackCountDecidesE3: cracks,
    asked: asked,
  );

  group('K-02 value of information', () {
    // Nothing observed: top cause .5 < .6. A3 is blocked (E9 unobserved), so
    // the best now is a1: .5*140000 - 50000 = 20000.
    //
    // E9: P(1 | c2) = 1 - .95*.1 = .905, P(1 | not c2) = .05,
    //     P(1) = .2*.905 + .8*.05 = .221
    //   yes: A3 opens, P(c2) = .181/.221;
    //        .221 * a3 = .181*280000 - .221*20000 = 46260
    //   no:  a1 still 20000; .779 * 20000 = 15580
    //   VoI = 46260 + 15580 - 20000 = 41840
    //
    // E4: P(1 | c1) = 1 - .9*.2 = .82, P(1 | not c1) = .1, P(1) = .46
    //   yes: P(c1) = .41/.46; .46 * a1 = .41*140000 - .46*50000 = 34400
    //   no:  P(c1) = 1/6, a1 < 0, so a6 = 0
    //   VoI = 34400 - 20000 = 14400
    //
    // E7, E6, E3 have no link here: nothing changes, VoI = 0.
    test('K-02 hand-computed values; the highest is asked', () {
      final r = choose();
      expect(r.ask, EvidenceId.e9);
      expect(r.voiRp.keys, askableEvidence);
      expect(r.voiRp[EvidenceId.e9], closeTo(41840, 1e-6));
      expect(r.voiRp[EvidenceId.e4], closeTo(14400, 1e-6));
      for (final e in [EvidenceId.e7, EvidenceId.e6, EvidenceId.e3]) {
        expect(r.voiRp[e], closeTo(0, 1e-6));
      }
    });

    test('K-02 a question must be worth more than kappa', () {
      expect(choose(kappa: 41839).ask, EvidenceId.e9);
      expect(choose(kappa: 41840).ask, isNull);
      // Worth nothing is not asked, even at kappa 0.
      expect(choose(kappa: 0, asked: {EvidenceId.e9}, feedDays: 0).ask, isNull);
    });

    test('K-02 no sign is asked twice, and two questions end the case', () {
      expect(choose(asked: {EvidenceId.e9}).ask, EvidenceId.e4);
      final done = choose(asked: {EvidenceId.e9, EvidenceId.e6});
      expect(done.ask, isNull);
      expect(done.voiRp, isEmpty);
    });

    test('K-02 only an unobserved sign that is askable is scored', () {
      final r = choose(
        observed: {EvidenceId.e6: false},
        feedDays: 2,
        cracks: false,
      );
      expect(r.voiRp.keys, [EvidenceId.e9, EvidenceId.e7]);
      expect(askableEvidence, isNot(contains(EvidenceId.e8)));
    });

    // Costs only, all within a rupiah: A1 0.4, A3 0.1, the rest 100. "Yes" to
    // E9 opens A3, worth 0.3 more than A1: .221 * 0.3.
    test('K-02 a branch is worth its true maximum', () {
      final r = chooseQuestion(
        bn: bn,
        catalog: catalog,
        params: utilityFixture(
          cost: {
            'a1': 0.4,
            'a2': 100,
            'a3': 0.1,
            'a4': 100,
            'a5': 100,
            'a6': 100,
          },
        ),
        observed: const {},
        ageWk: 30,
        liveBirds: 100,
        eggPriceRp: 1000,
        referred: false,
        feedDaysUnrecorded: 0,
        crackCountDecidesE3: false,
      );
      expect(r.voiRp[EvidenceId.e9], closeTo(0.221 * 0.3, 1e-9));
    });

    test('K-02 each pick-list answer says what it means for its sign', () {
      expect(
        questionAnswers.keys,
        askableEvidence.where((e) => e != EvidenceId.e3),
      );
      expect(questionAnswers[EvidenceId.e9], {
        QuestionAnswer.feedNotChanged: false,
        QuestionAnswer.feedChangedSuddenly: true,
        QuestionAnswer.feedChangedGradually: false,
        QuestionAnswer.unknown: null,
      });
      expect(questionAnswers[EvidenceId.e7], {
        QuestionAnswer.symptomsPresent: true,
        QuestionAnswer.symptomsAbsent: false,
        QuestionAnswer.unknown: null,
      });
      expect(questionAnswers[EvidenceId.e4], {
        QuestionAnswer.ateAsUsual: false,
        QuestionAnswer.ateLess: true,
        QuestionAnswer.ateMore: true,
        QuestionAnswer.unknown: null,
      });
      expect(questionAnswers[EvidenceId.e6], {
        QuestionAnswer.yes: true,
        QuestionAnswer.no: false,
        QuestionAnswer.unknown: null,
      });
    });

    test('K-02 the feed question names the E9 window', () {
      final days = EvidenceParams.fromJson(readJson(bnPath))
          .feedChangeWindowDays;
      expect(l10n.questionFeedChange(days), contains('$days hari terakhir'));
    });

    test('K-02 E3 is asked only if the cracked count would decide it', () {
      final evidence = EvidenceParams.fromJson(readJson(bnPath));
      const indicators = IndicatorParams(minObservedDays: 5);
      final start = DateTime.utc(2026, 1, 1);
      const length = 60;
      final today = start.add(const Duration(days: length - 1));
      bool decides({
        int? whole = 50,
        int? cracked,
        int from = 0,
        Set<int> missing = const {},
      }) => crackCountWouldDecideE3(
        cohort: (
          arrivalDate: start,
          ageAtArrivalWk: 30,
          startCount: 100,
          closedDate: null,
        ),
        records: [
          for (var i = from; i < length; i++)
            if (!missing.contains(i))
              (
                date: start.add(Duration(days: i)),
                eggsWhole: i == length - 1 ? whole : 50,
                eggsCracked: i == length - 1 ? cracked : 1,
                feedKg: null,
                deaths: null,
                culls: null,
                added: null,
              ),
        ],
        date: today,
        indicatorParams: indicators,
        params: evidence,
      );

      expect(decides(), isTrue);
      expect(decides(cracked: 2), isFalse); // already recorded
      expect(decides(whole: null), isFalse); // the day would stay unobserved
      expect(decides(missing: {length - 1}), isFalse); // no record today
      expect(decides(from: 40), isFalse); // baseline too short
      // Only today and three more days of the last seven.
      expect(decides(missing: {53, 54, 55}), isFalse);
    });

    test('K-02 a clear cause asks nothing', () {
      bool unclear(double a, double b) =>
          isUnclear(params(), {Cause.c1: a, Cause.c2: b});
      expect(unclear(0.59, 0.1), isTrue);
      expect(unclear(0.6, 0.1), isFalse);
      expect(unclear(0.7, 0.55), isTrue); // 0.15 apart
      expect(unclear(0.71, 0.55), isFalse);
      // E4 abnormal puts C1 at .41/.46.
      expect(choose(observed: {EvidenceId.e4: true}).voiRp, isEmpty);
    });

    test('K-02 R4 no question when referred or without rupiah', () {
      for (final r in [
        choose(referred: true),
        choose(price: null),
        choose(price: 0),
        choose(birds: null),
      ]) {
        expect(r.ask, isNull);
        expect(r.voiRp, isEmpty);
      }
    });
  });

  test('K-02 no question without a feed price the parameters need', () {
    QuestionChoice fed(int? feedPriceRp) => chooseQuestion(
      bn: bn,
      catalog: catalog,
      params: UtilityParams.fromJson({
        ...utilityJson(
          deltaH: {
            'a1': {'c1': val(10)},
            'a3': {'c2': val(20)},
          },
        ),
        'extra_feed_g': {'a1': val(15)},
      }),
      observed: const {},
      ageWk: 30,
      liveBirds: 100,
      eggPriceRp: 1000,
      feedPriceRp: feedPriceRp,
      referred: false,
      feedDaysUnrecorded: 3,
      crackCountDecidesE3: true,
    );
    expect(fed(null).ask, isNull);
    expect(fed(null).voiRp, isEmpty);
    expect(fed(0).voiRp, isEmpty);
    expect(fed(1000).voiRp, isNotEmpty);
  });

  group('R2 shipped parameters', () {
    // The versions the scenario suite names.
    ({Ranking ranking, QuestionChoice question}) run(Observations observed) {
      final bnShipped = BnParams.fromJson(readJson(bnPath));
      final utility = UtilityParams.fromJson(readJson(utilityPath));
      final causes = inferCauses(bnShipped, observed, AgeBand.mid).causes;
      return (
        ranking: rankActions(
          utility,
          applyRules(
            catalog,
            suddenFeedChange: observed[EvidenceId.e9],
            ageWk: 50,
            referred: false,
          ),
          causes,
          liveBirds: 200,
          eggPriceRp: 2000,
          feedPriceRp: 8000, // a test input, not a farm's price
        ),
        question: chooseQuestion(
          bn: bnShipped,
          catalog: catalog,
          params: utility,
          observed: observed,
          ageWk: 50,
          liveBirds: 200,
          eggPriceRp: 2000,
          feedPriceRp: 8000,
          referred: false,
          feedDaysUnrecorded: 3,
          crackCountDecidesE3: true,
        ),
      );
    }

    const signs = {
      EvidenceId.e1: true,
      EvidenceId.e2: false,
      EvidenceId.e5: false,
      EvidenceId.e8: false,
    };

    test('R2 same inputs and versions give an identical result', () {
      final a = run(signs);
      // Reloaded parameters, and the evidence given in the opposite order.
      final b = run(Map.fromEntries(signs.entries.toList().reversed));
      List<(ActionId, int)> order(Ranking r) => [
        for (final x in r.actions) (x.action.id, x.eu!.round()),
      ];
      expect(order(b.ranking), order(a.ranking));
      expect(b.ranking.confidence, a.ranking.confidence);
      expect(b.question.ask, a.question.ask);
      expect(b.question.voiRp.keys, a.question.voiRp.keys);
      for (final e in a.question.voiRp.keys) {
        expect(b.question.voiRp[e], closeTo(a.question.voiRp[e]!, 1e-6));
      }
    });

    test('R2 K-02 benchmark: 100 cases with VoI take under 1 s', () {
      final bnShipped = BnParams.fromJson(readJson(bnPath));
      // All five questions are open.
      expect(run(signs).question.voiRp, hasLength(askableEvidence.length));
      final watch = Stopwatch()..start();
      // The target is 100 ms for one case; this holds 100 of them (each with
      // the contributions, the ranking and VoI, parameters reloaded) to ten
      // times that.
      for (var round = 0; round < 100; round++) {
        evidenceContributions(bnShipped, signs, AgeBand.mid);
        run(signs);
      }
      watch.stop();
      // ignore: avoid_print
      print('K1 R2: 100 cases in ${watch.elapsedMicroseconds} us');
      expect(watch.elapsedMilliseconds, lessThan(1000));
    });
  });
}
