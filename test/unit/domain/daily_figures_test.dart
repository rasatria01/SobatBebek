// P1 indicators (D-6): laying % of one day, birds left after a day and the
// previous 7-day figure. A missing value is blank, never 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/indicators/indicators.dart';
import 'package:sobat_bebek/domain/indicators/previous.dart';

void main() {
  group('P1 D-6 laying % of the day', () {
    test('eggs over the live birds', () {
      expect(layingPercent(eggsWhole: 70, eggsCracked: 5, live: 100), 75);
    });

    test('a missing egg count gives no percentage, not a guess', () {
      expect(
        layingPercent(eggsWhole: 70, eggsCracked: null, live: 100),
        isNull,
      );
      expect(layingPercent(eggsWhole: null, eggsCracked: 5, live: 100), isNull);
      expect(
        layingPercent(eggsWhole: null, eggsCracked: null, live: 100),
        isNull,
      );
    });

    test('zero is a count: 0% when both are written as 0', () {
      expect(layingPercent(eggsWhole: 0, eggsCracked: 0, live: 100), 0);
    });

    test('no live birds gives no percentage', () {
      expect(layingPercent(eggsWhole: 1, eggsCracked: 0, live: 0), isNull);
    });
  });

  group('P1 D-6 birds left after the day', () {
    test('deaths and culls leave, added join', () {
      expect(birdsAfterDay(100, deaths: 3, culls: 2, added: 10), 105);
    });

    test('an empty field moves no birds', () {
      expect(birdsAfterDay(100), 100);
      expect(birdsAfterDay(100, deaths: 4), 96);
    });

    test('never below zero', () {
      expect(birdsAfterDay(5, deaths: 9), 0);
    });

    test('equals the next day of the indicators', () {
      final days = computeIndicators(
        cohort: (
          arrivalDate: DateTime.utc(2026, 3, 1),
          ageAtArrivalWk: 20,
          startCount: 100,
          closedDate: null,
        ),
        records: [
          (
            date: DateTime.utc(2026, 3, 1),
            eggsWhole: 60,
            eggsCracked: 2,
            feedKg: null,
            deaths: 3,
            culls: 1,
            added: 5,
          ),
        ],
        through: DateTime.utc(2026, 3, 2),
        params: const IndicatorParams(minObservedDays: 5),
      );
      expect(days.first.hdp, 62);
      expect(
        days.last.liveStart,
        birdsAfterDay(100, deaths: 3, culls: 1, added: 5),
      );
    });
  });

  group('P1 D-6 previous 7-day %', () {
    DateTime d(int day) => DateTime.utc(2026, 3, day);
    final hdp7 = [
      (date: d(1), hdp7: 80.0),
      (date: d(2), hdp7: null),
      (date: d(3), hdp7: 74.3),
      (date: d(5), hdp7: 61.2),
    ];

    test('the value of the recorded day before the last record', () {
      expect(
        previousHdp7(
          lastRecord: d(5),
          recorded: [d(1), d(3), d(5)],
          hdp7: hdp7,
        ),
        74.3,
      );
    });

    test('a day without a record is skipped over', () {
      // 4 March has no record, so the previous one is 3 March.
      expect(
        previousHdp7(lastRecord: d(5), recorded: [d(3), d(5)], hdp7: hdp7),
        74.3,
      );
    });

    test('the first record has no previous day', () {
      expect(
        previousHdp7(lastRecord: d(1), recorded: [d(1)], hdp7: hdp7),
        isNull,
      );
    });

    test('a previous day without a value stays blank, no other is used', () {
      expect(
        previousHdp7(
          lastRecord: d(3),
          recorded: [d(1), d(2), d(3)],
          hdp7: hdp7,
        ),
        isNull,
      );
    });
  });
}
