// R3 case service: a drop opens one case, which runs K1, K3, R4 and R2, takes
// the K-02 answer and replays from what it stored.
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/case_service.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/data/params/param_store.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/bn.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/referral.dart';
import 'package:sobat_bebek/domain/reasoning/utility.dart';
import 'package:sobat_bebek/domain/reasoning/voi.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';

import '../../support/record_app.dart';

void main() {
  late AppDatabase db;
  late RecordStore store;
  late MovingClock clock;
  late List<AlertNotice> shown;
  late List<ReferralNotice> warned;
  late List<String> logged;
  late String cohort;

  final arrival = DateTime.utc(2026, 1, 1);
  DateTime day(int d) => arrival.add(Duration(days: d));
  void goTo(int d) => clock.now = day(d).add(const Duration(hours: 3));

  DailyRunner runner({bool notified = true, bool warns = true}) => DailyRunner(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    notify: (n) async {
      if (notified) shown.add(n);
      return notified;
    },
    refer: (n) async {
      if (warns) warned.add(n);
      return warns;
    },
    log: Logger(sink: logged.add),
  );

  CaseService service({int engine = caseEngineVersion}) => CaseService(
    db,
    farmId: store.farmId,
    blocklist: diskBlocklist(),
    engineVersion: engine,
    log: Logger(sink: logged.add),
  );

  Future<void> eggs(int d, int count, {int? deaths}) => store.saveDay(
    cohort,
    day(d),
    values(eggsWhole: count, eggsCracked: 0, deaths: deaths),
  );

  /// A cohort at 70% for three weeks, then 40%: the drop shows on day 22.
  Future<void> start({
    List<ParamFile>? params,
    int? price = 2000,
    String name = 'Kandang A',
    int? deaths,
    bool drop = true,
  }) async {
    clock = MovingClock();
    goTo(0);
    db = AppDatabase(NativeDatabase.memory(), clock: clock);
    addTearDown(db.close);
    store = await newFarm(db, params ?? caseParams());
    await db.farmDao.edit(
      store.farmId,
      FarmsCompanion(eggPriceRp: Value(price)),
    );
    shown = [];
    warned = [];
    logged = [];
    cohort = await store.createCohort(
      name: name,
      breedId: 'placeholder',
      arrivalDate: arrival,
      ageAtArrivalWk: 30,
      startCount: 100,
    );
    goTo(22);
    for (var d = 0; d <= 22; d++) {
      await eggs(d, d < 21 || !drop ? 70 : 40, deaths: d == 22 ? deaths : null);
    }
  }

  Future<CaseRecord> only() async => (await db.caseDao.all()).single;
  Future<CaseView> view() async =>
      service().view((await only()).id, cohortFallback: 'kelompok ini');
  Future<List<AuditEntry>> audit(String kind) => db.auditLogDao.ofKind(kind);

  test('R3 O-01 a drop opens one case with its evidence', () async {
    await start();
    await runner().run();
    final row = await only();
    expect((row.cohortId, row.alertDate), (cohort, day(22)));
    expect(row.trigger, CaseTrigger.alert);
    final evidence = evidenceFromJson(jsonDecode(row.evidenceJson));
    expect(evidence[EvidenceId.e1]!.abnormal, isTrue);
    expect(evidence[EvidenceId.e7]!.abnormal, isNull);
    expect(row.paramVersion, 'bn:2,actions:1,utility:1,plan:1');
    expect(await audit(caseOpenKind), hasLength(1));
    expect(await audit(caseAdviceKind), hasLength(1));

    // The app again, then the job, then the next day of the same drop.
    await runner().run();
    await Future.wait([runner().run(), runner().run()]);
    goTo(23);
    await eggs(23, 40);
    await runner().run();
    expect(await db.caseDao.all(), hasLength(1));
    expect(await audit(caseAdviceKind), hasLength(1));
    expect(logged, isEmpty);
  });

  test('R3 O-01 a warning that cannot be shown still gives one case', () async {
    await start();
    await runner(notified: false).run();
    goTo(23);
    await eggs(23, 30);
    await runner(notified: false).run();
    await runner().run();
    expect(await db.caseDao.all(), hasLength(1));
    expect(shown, hasLength(1));
  });

  test('R3 a stored case replays, also after newer params', () async {
    await start();
    await runner().run();
    final row = await only();
    final before = await view();
    final a = before.assessment!;
    expect(a.notRanked, isNull);
    expect(before.actions.length, 3);
    expect(before.actions.map((x) => x.rank), [1, 2, 3]);
    expect(before.actions.first.eu, a.ranking.first.eu);
    expect(before.actions.first.plan, isNotEmpty);
    // Nothing was said about red flags: unknown, not all clear.
    expect(a.referral.referred, isFalse);
    expect(a.referral.unchecked, contains(ReferralRule.nerveSigns));
    expect(a.referral.unchecked, contains(ReferralRule.suddenDeaths));

    final json = jsonDecode(
      caseParams().singleWhere((f) => f.kind == ParamKind.utility).text,
    ) as Map<String, dynamic>;
    json['version'] = 2;
    for (final cost in (json['cost_rp'] as Map).values) {
      (cost as Map)['v'] = 0;
    }
    ((json['delta_h'] as Map)['a5'] as Map)['c5'] = {'v': 90, 'source': 'uji'};
    await ParamStore(
      db,
      farmId: store.farmId,
      blocklist: diskBlocklist(),
    ).sync([(kind: ParamKind.utility, version: 2, text: jsonEncode(json))]);
    await db.farmDao.edit(
      store.farmId,
      const FarmsCompanion(eggPriceRp: Value(9999)),
    );

    final again = (await service().replay(row.id))!;
    expect(jsonEncode(assessmentJson(again)), row.posteriorJson);
    expect(again.ranking, a.ranking);
    await service().verify();
    // A later change is judged under the same versions.
    await service().reportSigns(row.id, (
      nerve: false,
      bleeding: false,
      breathing: false,
      asksForTreatment: false,
    ));
    expect((await only()).paramVersion, row.paramVersion);
    expect((await view()).assessment!.ranking, a.ranking);
  });

  test('R3 R4 sudden deaths refer the case, which skips ranking', () async {
    await start(deaths: 5);
    await runner().run();
    final v = await view();
    expect(v.row.status, CaseStatus.referred);
    expect(v.assessment!.notRanked, NotRanked.referred);
    expect(v.assessment!.question, isNull);
    expect(v.actions.map((x) => x.action), [ActionId.a4, ActionId.a6]);
    expect(v.actions.map((x) => x.eu), [null, null]);
    final referral = (await db.referralDao.all()).single;
    expect(jsonDecode(referral.ruleIds), contains('sudden_deaths'));

    // A corrected count does not take it back.
    await eggs(22, 40, deaths: 0);
    await runner().run();
    await service().reportSigns(v.row.id, (
      nerve: false,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    expect((await only()).status, CaseStatus.referred);
    await service().verify();
  });

  test('R3 R4 deaths recorded after the case refer it', () async {
    await start();
    await runner().run();
    expect((await only()).status, isNot(CaseStatus.referred));
    goTo(23);
    await eggs(23, 40, deaths: 4);
    await runner().run();
    expect((await only()).status, CaseStatus.referred);
    expect((await view()).actions.first.action, ActionId.a4);
    expect(await db.referralDao.all(), hasLength(1));
    expect(await audit(caseAdviceKind), hasLength(2));
    await service().verify();
  });

  test('R3 R4 a reported red flag goes through the gate', () async {
    await start();
    await runner().run();
    await service().reportSigns((await only()).id, (
      nerve: true,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    final v = await view();
    expect(v.row.status, CaseStatus.referred);
    expect(v.assessment!.referral.fired, {ReferralRule.nerveSigns});
    expect(v.actions.map((x) => x.action), [ActionId.a4, ActionId.a6]);
  });

  test('R3 K-02 at most two questions; each answer is judged again', () async {
    await start();
    await runner().run();
    final id = (await only()).id;
    final asked = <EvidenceId>[];
    while ((await only()).status == CaseStatus.asked) {
      final question = (await view()).assessment!.question!;
      asked.add(question);
      await expectLater(
        service().answer(
          id,
          question == EvidenceId.e7 ? EvidenceId.e3 : EvidenceId.e7,
          QuestionAnswer.unknown,
        ),
        throwsStateError,
        reason: 'not the pending question',
      );
      await expectLater(
        service().answer(id, question, QuestionAnswer.symptomsPresent),
        question == EvidenceId.e7 ? completes : throwsArgumentError,
      );
      if (question != EvidenceId.e7) {
        await service().answer(id, question, QuestionAnswer.unknown);
      }
    }
    expect(asked, isNotEmpty);
    expect(asked.length, lessThanOrEqualTo(2));
    expect(asked.toSet().length, asked.length);
    await expectLater(
      service().answer(id, asked.last, QuestionAnswer.unknown),
      throwsStateError,
    );
    await service().verify();
  });

  test('R3 R4 an answer that points to illness refers the case', () async {
    // The drop with a death toll under the sudden limit but far above the
    // farm's rate, so that symptoms make illness likely.
    await start();
    for (var d = 0; d <= 22; d++) {
      await eggs(d, d < 21 ? 70 : 40, deaths: d == 20 || d == 21 ? 2 : 0);
    }
    await runner().run();
    final v = await view();
    final row = v.row;
    if (v.row.status == CaseStatus.referred) {
      fail('already referred: ${v.assessment!.causes}');
    }
    expect(v.assessment!.question, EvidenceId.e7);
    await service().answer(
      row.id,
      EvidenceId.e7,
      QuestionAnswer.symptomsPresent,
    );
    final after = await view();
    expect(after.row.status, CaseStatus.referred);
    expect(after.assessment!.referral.fired, {ReferralRule.illnessLikely});
  });

  test('K-03 R4 a case under an edited network refers as shipped', () async {
    await start();
    for (var d = 0; d <= 22; d++) {
      await eggs(d, d < 21 ? 70 : 40, deaths: d == 20 || d == 21 ? 2 : 0);
    }
    final params = ParamStore(
      db,
      farmId: store.farmId,
      blocklist: diskBlocklist(),
    );
    const kind = ParamKind.bn;
    // Symptoms and deaths said to tell next to nothing about illness.
    await params.saveEdited(kind, {
      'network.priors.c4': 0.001,
      'network.links.c4.e5': 0.001,
      'network.links.c4.e7': 0.001,
    }, from: (await params.activeRow(kind))!.id);

    await runner().run();
    expect((await only()).paramVersion, 'bn:1001,actions:1,utility:1,plan:1');
    expect((await view()).assessment!.question, EvidenceId.e7);
    await service().answer(
      (await only()).id,
      EvidenceId.e7,
      QuestionAnswer.symptomsPresent,
    );
    final after = await view();
    expect(after.row.status, CaseStatus.referred);
    expect(after.assessment!.referral.fired, {ReferralRule.illnessLikely});
    expect(after.assessment!.causes[Cause.c4], lessThan(0.5));

    // Back to the shipped values: the case keeps its versions and replays.
    await params.activateShipped(kind);
    final again = (await service().replay(after.row.id))!;
    expect(jsonEncode(assessmentJson(again)), after.row.posteriorJson);
    await service().verify();
    expect(logged, isEmpty);
  });

  test('R3 R2 without an egg price nothing is ranked, until one is', () async {
    await start(price: null);
    await runner().run();
    var v = await view();
    expect(v.assessment!.notRanked, NotRanked.noEggPrice);
    expect(v.actions.every((x) => x.eu == null), isTrue);
    expect(v.actions.map((x) => x.action), contains(ActionId.a6));
    await db.farmDao.edit(
      store.farmId,
      const FarmsCompanion(eggPriceRp: Value(2000)),
    );
    await runner().run();
    v = await view();
    expect(v.assessment!.notRanked, isNull);
    expect(v.actions.first.eu, isNotNull);
    await service().verify();
  });

  test('R3 R4 a blocked cohort name never reaches the plan', () async {
    await start(name: 'Kandang ${blockedWord()}');
    await runner().run();
    final v = await view();
    for (final action in v.actions) {
      expect(action.plan, isNot(contains(blockedWord())));
    }
    expect(v.actions.map((x) => x.plan).join(), contains('kelompok ini'));
    expect(shown.single.cohortName, isNull);
    await service().verify();
  });

  Future<CaseInputs> inputs() async =>
      CaseInputs.fromJson(jsonDecode((await only()).inputsJson!));

  test('R3 R4 deaths saved after the watch window still refer', () async {
    await start();
    await runner().run();
    final read = await inputs();
    expect((read.deathsFrom, read.dailyDeaths.length), (day(16), 13));
    expect(read.dailyDeaths, everyElement(isNull));
    goTo(40);
    await runner().run();
    expect(await audit(caseAdviceKind), hasLength(1), reason: 'nothing new');
    await eggs(27, 40, deaths: 6);
    await runner().run();
    expect((await only()).status, CaseStatus.referred);
    expect((await inputs()).dailyDeaths[11], 6);
    await service().verify();
  });

  test('R3 R4 zero deaths for the whole window is stored as checked', () async {
    await start();
    await runner().run();
    goTo(28);
    for (var d = 16; d <= 28; d++) {
      await eggs(d, d < 21 ? 70 : 40, deaths: 0);
    }
    await runner().run();
    final a = (await view()).assessment!;
    expect(a.referral.referred, isFalse);
    expect(a.referral.unchecked, isNot(contains(ReferralRule.suddenDeaths)));
    await service().verify();
  });

  test('R3 R4 sudden deaths without a drop open one referred case', () async {
    await start(drop: false, deaths: 5);
    await runner().run();
    expect(shown, isEmpty);
    expect((await only()).status, CaseStatus.referred);
    await runner().run();
    await Future.wait([runner().run(), runner().run()]);
    goTo(24);
    await eggs(23, 70, deaths: 0);
    await eggs(24, 70, deaths: 7);
    await runner().run();
    expect(await db.caseDao.all(), hasLength(1));
    expect(warned, hasLength(1));
    // Past what that case reads: a new one.
    goTo(40);
    await eggs(40, 70, deaths: 5);
    await runner().run();
    expect(await db.caseDao.all(), hasLength(2));
    expect(warned, hasLength(2));
    await service().verify();
  });

  test('R3 R4 a referral is warned of once, and again for same day', () async {
    await start(name: 'Kandang. Jual');
    await runner().run();
    final id = (await only()).id;
    await service().reportSigns(id, (
      nerve: true,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    await runner(warns: false).run();
    expect(await audit(referralNoticeKind), isEmpty, reason: 'not shown');
    await runner().run();
    await runner().run();
    expect(warned.map((n) => (n.cohortName, n.sameDay)), [(null, false)]);

    final first = (await db.referralDao.all()).single;
    await db.referralDao.edit(
      first.id,
      ReferralsCompanion(
        pdfPath: const Value('media/a.pdf'),
        sharedAt: Value(clock.now),
      ),
    );
    await eggs(22, 40, deaths: 5);
    await runner().run();
    await runner().run();
    expect(warned.map((n) => n.sameDay), [false, true]);
    final after = (await db.referralDao.all()).single;
    expect((after.pdfPath, after.sharedAt), (null, null));
    expect(await audit(referralNoticeKind), hasLength(2));

    final l10n = lookupAppLocalizations(const Locale('id'));
    for (final notice in warned) {
      final text = referralText(l10n, notice);
      expect(diskBlocklist().isBlocked('${text.title} ${text.body}'), isFalse);
      expect(text.title, contains('kelompok ini'));
      expect(text.body.contains(l10n.referralSameDay), notice.sameDay);
    }
  });

  test('R3 R4 signs of a case that cannot be judged are kept', () async {
    await start(
      params: [
        for (final f in caseParams())
          if (f.kind != ParamKind.plan) f,
      ],
    );
    await runner().run();
    final id = (await only()).id;
    await expectLater(
      service().reportSigns(id, (
        nerve: true,
        bleeding: null,
        breathing: null,
        asksForTreatment: null,
      )),
      throwsA(isA<CaseNotJudged>()),
    );
    expect((await only()).signsJson, contains('"nerve":true'));
    await ParamStore(
      db,
      farmId: store.farmId,
      blocklist: diskBlocklist(),
    ).sync(caseParams());
    await runner().run();
    expect((await view()).assessment!.referral.fired, {
      ReferralRule.nerveSigns,
    });
    expect(warned, hasLength(1));
    await service().verify();
  });

  test('R3 every result is kept, and cannot be edited or removed', () async {
    await start();
    await runner().run();
    final first = (await only()).posteriorJson;
    await service().reportSigns((await only()).id, (
      nerve: true,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    final history = await db.caseRevisionDao.all();
    expect(history.map((r) => r.posteriorJson), [
      first,
      (await only()).posteriorJson,
    ]);
    for (final sql in [
      "UPDATE case_revision SET posterior_json = '{}'",
      'DELETE FROM case_revision',
    ]) {
      await expectLater(db.customStatement(sql), throwsA(anything));
    }
  });

  test('R3 a result of an older engine is read as stored', () async {
    await start();
    await runner().run();
    // As if the older code had judged it another way.
    await db.customStatement('DROP TRIGGER case_revision_no_update');
    for (final table in ['cases', 'case_revision']) {
      await db.customStatement(
        'UPDATE $table SET posterior_json = '
        "replace(posterior_json, '\"p_evidence\":0.', '\"p_evidence\":0.0')",
      );
    }
    final stored = (await only()).posteriorJson;
    await expectLater(service().verify(), throwsFormatException);

    final newer = service(engine: caseEngineVersion + 1);
    await newer.verify();
    await newer.advance();
    final v = await newer.view((await only()).id, cohortFallback: 'x');
    expect(jsonEncode(assessmentJson(v.assessment!)), stored);
    expect((await only()).posteriorJson, stored);

    // The safety checks still run: new red flags refer it.
    await newer.reportSigns((await only()).id, (
      nerve: true,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    expect((await only()).status, CaseStatus.referred);
    expect((await only()).engineVersion, caseEngineVersion + 1);
    await newer.verify();
  });

  group('R2 R3 feed price', () {
    Future<void> setPrices({int? egg, int? feed}) => db.farmDao.edit(
      store.farmId,
      FarmsCompanion(eggPriceRp: Value(egg), feedPriceRp: Value(feed)),
    );

    test('R2 R3 A1 pays for its feed, from the price the case keeps', () async {
      await start(params: fedCaseParams(), price: null);
      await setPrices(egg: 2000, feed: 8000);
      await runner().run();
      final row = await only();
      expect(row.paramVersion, 'bn:2,actions:2,utility:2,plan:1');
      final read = await inputs();
      expect((read.eggPriceRp, read.feedPriceRp), (2000, 8000));
      final a = (await view()).assessment!;
      expect(a.notRanked, isNull);
      // 15 g * birds * 14 days at Rp8000 a kg = Rp1680 a bird. dh(a1, c1) = 8:
      // gain 8/100 * 14 * 2000 = Rp2240 a bird. No penalty but for c4.
      final birds = read.liveBirds!;
      final a1 = a.ranking.singleWhere((r) => r.action == ActionId.a1);
      expect(
        a1.eu,
        closeTo(
          a.causes[Cause.c1]! * 2240.0 * birds -
              a.causes[Cause.c4]! * 300000 -
              1680.0 * birds,
          1e-6,
        ),
      );

      // A later price does not change what was judged.
      await setPrices(egg: 2300, feed: 9999);
      await runner().run();
      expect((await only()).inputsJson, row.inputsJson);
      expect(
        jsonEncode(assessmentJson((await service().replay(row.id))!)),
        row.posteriorJson,
      );
      await service().verify();
    });

    test('R2 R3 ranked only once both prices are set', () async {
      await start(params: fedCaseParams(), price: null);
      await runner().run();
      var a = (await view()).assessment!;
      expect(a.notRanked, NotRanked.noEggPrice);
      expect((await inputs()).feedPriceRp, isNull);
      expect((await only()).inputsJson, isNot(contains('feed_price_rp')));

      // The feed price alone says nothing new yet.
      await setPrices(feed: 8000);
      await runner().run();
      expect(await audit(caseAdviceKind), hasLength(1));

      await setPrices(egg: 2000, feed: 8000);
      await runner().run();
      expect((await view()).assessment!.notRanked, isNull);
      expect((await inputs()).feedPriceRp, 8000);
      await service().verify();
    });

    test('R2 R3 without a feed price nothing is ranked or asked', () async {
      await start(params: fedCaseParams());
      await runner().run();
      var a = (await view()).assessment!;
      expect(a.notRanked, NotRanked.noFeedPrice);
      expect(a.question, isNull);
      expect(a.ranking.every((r) => r.eu == null), isTrue);
      expect(
        (await view()).actions.map((x) => x.action),
        contains(ActionId.a1),
      );
      await service().verify();

      await setPrices(egg: 2000, feed: 8000);
      await runner().run();
      a = (await view()).assessment!;
      expect(a.notRanked, isNull);
      expect((await view()).actions.first.eu, isNotNull);
      await service().verify();
    });

    test('R2 R3 a price set after the watched days ranks nothing', () async {
      await start(params: fedCaseParams());
      await runner().run();
      final before = (await only()).inputsJson;
      goTo(40);
      await setPrices(egg: 2000, feed: 8000);
      await runner().run();
      expect((await only()).inputsJson, before);
      expect((await view()).assessment!.notRanked, NotRanked.noFeedPrice);
    });

    test('R3 R4 a referral needs no price', () async {
      await start(params: fedCaseParams(), price: null, deaths: 3);
      await runner().run();
      final v = await view();
      expect(v.row.status, CaseStatus.referred);
      expect(v.assessment!.notRanked, NotRanked.referred);
      await service().verify();
    });

    test('R2 R3 a case of utility version 1 replays as it was', () async {
      await start();
      await runner().run();
      final row = await only();
      expect(row.paramVersion, 'bn:2,actions:1,utility:1,plan:1');
      // As stored before there was a feed price.
      expect(row.inputsJson, isNot(contains('feed_price_rp')));
      expect(
        jsonEncode(CaseInputs.fromJson(jsonDecode(row.inputsJson!)).toJson()),
        row.inputsJson,
      );

      await ParamStore(
        db,
        farmId: store.farmId,
        blocklist: diskBlocklist(),
      ).sync(fedCaseParams());
      await setPrices(egg: 2000, feed: 8000);
      await runner().run();
      expect((await only()).inputsJson, row.inputsJson);
      expect(await audit(caseAdviceKind), hasLength(1));
      expect(
        jsonEncode(assessmentJson((await service().replay(row.id))!)),
        row.posteriorJson,
      );
      await service().verify();
    });
  });

  group('R3 O-01 params that are missing or invalid', () {
    List<ParamFile> without(ParamKind kind) => [
      for (final f in caseParams())
        if (f.kind != kind) f,
    ];

    for (final kind in [ParamKind.actions, ParamKind.utility, ParamKind.plan]) {
      test('without ${kind.code} the warning still comes', () async {
        await start(params: without(kind));
        await runner().run();
        expect(shown, hasLength(1));
        final v = await view();
        expect((v.row.status, v.assessment), (CaseStatus.open, null));
        expect(v.actions, isEmpty);
        expect(logged.join(), contains('case not assessed'));
        await service().verify();

        // The file arrives: the case is assessed on the next run.
        await ParamStore(
          db,
          farmId: store.farmId,
          blocklist: diskBlocklist(),
        ).sync(caseParams());
        await runner().run();
        expect((await view()).assessment, isNotNull);
      });
    }

    test('a stored catalog that no longer loads: warning, open case', () async {
      await start();
      await db.customStatement('DROP TRIGGER param_set_immutable');
      await db.customStatement(
        "UPDATE param_set SET json = '{}' WHERE kind IN ('actions','utility')",
      );
      await runner().run();
      expect(shown, hasLength(1));
      expect((await only()).status, CaseStatus.open);
    });

    test('a referral needs no utility params', () async {
      await start(params: without(ParamKind.utility), deaths: 5);
      await runner().run();
      final v = await view();
      expect(v.row.status, CaseStatus.referred);
      expect(v.assessment!.confidence, isNull);
      expect(v.row.paramVersion, 'bn:2,actions:1,plan:1');
      await service().verify();
    });
  });
}
