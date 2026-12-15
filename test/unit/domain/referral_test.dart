// R4 referral gate (R-04): one case per trigger and its missing data. Limits are
// those of the shipped actions file.

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/reasoning/catalog.dart';
import 'package:sobat_bebek/domain/reasoning/referral.dart';

import '../../../tool/scenario_files.dart';
import '../../support/record_app.dart' show diskBlocklist, l10n;

void main() {
  final params = ActionCatalog.fromJson(
    readJson(actionsPath),
    diskBlocklist(),
  ).referral;
  final n = params.suddenDeathsAtLeast;

  /// Everything known and quiet, but for what is given.
  ReferralResult check({
    List<int?> deaths = const [0],
    double? pIllness = 0.1,
    bool? nerve = false,
    bool? bleeding = false,
    bool? breathing = false,
    bool? asks = false,
  }) => checkReferral(params, (
    dailyDeaths: deaths,
    pIllness: pIllness,
    nerveSigns: nerve,
    bleedingSigns: bleeding,
    breathingSigns: breathing,
    asksForTreatment: asks,
  ));

  test('R4 nothing seen, nothing missing: no referral', () {
    final r = check();
    expect(r.referred, isFalse);
    expect(r.sameDayContact, isFalse);
    expect(r.unchecked, isEmpty);
  });

  test('R4 sudden deaths at the limit in one day, with same-day contact', () {
    final r = check(deaths: [0, n]);
    expect(r.fired, {ReferralRule.suddenDeaths});
    expect(r.sameDayContact, isTrue);
    // Days are not added up.
    expect(check(deaths: [n - 1, n - 1]).referred, isFalse);
  });

  test('R4 a missing day does not hide sudden deaths, nor clear them', () {
    expect(check(deaths: [null, n + 5]).fired, {ReferralRule.suddenDeaths});
    for (final deaths in [
      <int?>[],
      <int?>[null],
      <int?>[0, null],
    ]) {
      final r = check(deaths: deaths);
      expect(r.referred, isFalse);
      expect(r.unchecked, {ReferralRule.suddenDeaths}, reason: '$deaths');
    }
  });

  test('R4 nerve signs', () {
    final r = check(nerve: true);
    expect(r.fired, {ReferralRule.nerveSigns});
    expect(r.sameDayContact, isFalse);
  });

  test('R4 illness at P(C4) 0.5 and above', () {
    expect(check(pIllness: 0.5).fired, {ReferralRule.illnessLikely});
    expect(check(pIllness: 0.9).referred, isTrue);
    expect(check(pIllness: 0.499).referred, isFalse);
  });

  test('R4 bleeding or breathing signs, even with the other unasked', () {
    for (final r in [
      check(bleeding: true, breathing: null),
      check(bleeding: null, breathing: true),
    ]) {
      expect(r.fired, {ReferralRule.bleedingOrBreathing});
      expect(r.unchecked, isEmpty);
    }
    expect(check(breathing: null).unchecked, {
      ReferralRule.bleedingOrBreathing,
    });
  });

  test('R4 asking for something to treat the birds with', () {
    expect(check(asks: true).fired, {ReferralRule.asksForTreatment});
  });

  test('R4 all unknown: nothing fires and nothing counts as checked', () {
    final r = check(
      deaths: [],
      pIllness: null,
      nerve: null,
      bleeding: null,
      breathing: null,
      asks: null,
    );
    expect(r.referred, isFalse);
    expect(r.unchecked, ReferralRule.values.toSet());
  });

  test('R4 the referral messages pass the blocklist', () {
    expect(l10n.referralSameDay, contains('Puskeswan'));
    for (final text in [l10n.referralMessage, l10n.referralSameDay]) {
      expect(diskBlocklist().find(text), isEmpty);
    }
  });

  test('R4 D-6 one day at the limit is sudden deaths; unknown is not', () {
    expect(params.isSuddenDeaths(n), isTrue);
    expect(params.isSuddenDeaths(n + 1), isTrue);
    expect(params.isSuddenDeaths(n - 1), isFalse);
    expect(params.isSuddenDeaths(null), isFalse);
  });
}
