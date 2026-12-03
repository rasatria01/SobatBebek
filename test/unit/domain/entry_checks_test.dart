// P1 entry validation (P-01), with hand-computed limits.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/indicators/entry_checks.dart';

void main() {
  const params = EntryParams(feedGMin: 80, feedGMax: 250);

  List<EntryWarning> check({
    int live = 100,
    int? whole,
    int? cracked,
    double? feed,
    int? deaths,
    int? culls,
    int? added,
  }) => checkDay(
    liveStart: live,
    params: params,
    eggsWhole: whole,
    eggsCracked: cracked,
    feedKg: feed,
    deaths: deaths,
    culls: culls,
    added: added,
  );

  test('P1 unobserved values never warn', () {
    expect(check(), isEmpty);
    expect(check(live: 0), isEmpty);
  });

  test('P1 whole plus cracked eggs may equal the live birds, not exceed', () {
    expect(check(whole: 95, cracked: 5), isEmpty);
    expect(check(whole: 95, cracked: 6), [EntryWarning.eggsOverLive]);
    expect(check(cracked: 101), [EntryWarning.eggsOverLive]);
  });

  test('P1 deaths may equal the live birds, not exceed', () {
    expect(check(deaths: 100), isEmpty);
    expect(check(deaths: 101), [EntryWarning.deathsOverLive]);
  });

  test('P1 culls beyond the birds left warn, counting added birds', () {
    expect(check(deaths: 10, culls: 90), isEmpty);
    expect(check(deaths: 10, culls: 91), [EntryWarning.cullsOverLive]);
    expect(check(deaths: 10, culls: 91, added: 1), isEmpty);
  });

  test('P1 feed warns outside 80 to 250 g per bird, limits included', () {
    expect(check(feed: 8), isEmpty); // 80 g
    expect(check(feed: 25), isEmpty); // 250 g
    expect(check(feed: 7.9), [EntryWarning.feedOutOfBand]);
    expect(check(feed: 25.1), [EntryWarning.feedOutOfBand]);
    expect(check(feed: 0), [EntryWarning.feedOutOfBand]);
    expect(check(live: 0, feed: 5), isEmpty); // no birds, no rate
  });

  test('P1 the shipped thresholds carry the entry band', () {
    final shipped = EntryParams.fromJson(
      jsonDecode(File('assets/params/thresholds_v1.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    expect(shipped.feedGMin, lessThan(shipped.feedGMax));
    expect(
      () => EntryParams.fromJson({
        'entry': {'feed_g_min': 200, 'feed_g_max': 100},
      }),
      throwsFormatException,
    );
  });
}
