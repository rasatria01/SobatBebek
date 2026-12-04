// D-05 weather (T2-10), feeds E6: one day of weather, the limits a fetched value
// must keep, the farm's location, and what E6 reads of the stored sources. A
// missing value is null, never 0.

import '../record_types.dart';
import 'evidence.dart';

/// One whole day as a source reported it.
typedef DailyWeather = ({
  DateTime date, // date label (midnight UTC)
  double? tMax, // degrees Celsius
  double? rainMm,
  double? rhMean, // per cent
});

/// The contents of weather_v*.json.
class WeatherParams {
  const WeatherParams({
    required this.retryAfterHours,
    required this.backfillDays,
    required this.tMaxLowest,
    required this.tMaxHighest,
    required this.rainHighest,
  });

  factory WeatherParams.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'retry_after_hours': {'v': final int retry},
          'backfill_days': {'v': final int days},
          't_max_lowest_c': {'v': final num lowest},
          't_max_highest_c': {'v': final num highest},
          'rain_highest_mm': {'v': final num rain},
        }
        // 92 is as far back as Open-Meteo goes.
        when retry >= 1 &&
            days >= 1 &&
            days <= 92 &&
            lowest < highest &&
            rain > 0) {
      return WeatherParams(
        retryAfterHours: retry,
        backfillDays: days,
        tMaxLowest: lowest.toDouble(),
        tMaxHighest: highest.toDouble(),
        rainHighest: rain.toDouble(),
      );
    }
    throw const FormatException(
      'weather: needs retry_after_hours of at least 1, backfill_days from 1 to '
      '92, t_max_lowest_c below t_max_highest_c and rain_highest_mm above 0',
    );
  }

  /// A service asked, with or without an answer, is left alone this long.
  final int retryAfterHours;

  /// Days before today that are fetched again while something is missing.
  final int backfillDays;
  final double tMaxLowest;
  final double tMaxHighest;
  final double rainHighest;

  double? tMax(Object? v) => _within(v, tMaxLowest, tMaxHighest);

  double? rainMm(Object? v) => _within(v, 0, rainHighest);

  double? rhMean(Object? v) => _within(v, 0, 100);

  static double? _within(Object? v, double lowest, double highest) =>
      v is num && v >= lowest && v <= highest ? v.toDouble() : null;
}

final _adm4 = RegExp(r'^\d{2}\.\d{2}\.\d{2}\.\d{4}$');

/// [code] if it has the shape of a desa code (adm4), such as 31.71.03.1001.
String? validAdm4(String? code) =>
    code != null && _adm4.hasMatch(code) ? code : null;

/// [degrees] to two decimals, about 1 km: all that is stored, shown and sent.
double roundDegrees(double degrees) => double.parse(degrees.toStringAsFixed(2));

/// The coordinates, if both are there and on the globe.
({double lat, double lon})? validLocation(double? lat, double? lon) =>
    lat != null && lon != null && lat.abs() <= 90 && lon.abs() <= 180
    ? (lat: lat, lon: lon)
    : null;

/// What E6 reads: one entry per day, each value from BMKG where BMKG has it and
/// from Open-Meteo where only that has it.
List<WeatherInput> mergeWeather(
  Iterable<
    ({DateTime date, WeatherSource source, double? tMax, double? rainMm})
  >
  rows,
) {
  final byDate = <DateTime, WeatherInput>{};
  // Later entries of the enum are the fallbacks.
  final sorted = [...rows]
    ..sort((a, b) => a.source.index.compareTo(b.source.index));
  for (final r in sorted) {
    final have = byDate[r.date];
    byDate[r.date] = (
      date: r.date,
      tMax: have?.tMax ?? r.tMax,
      rainMm: have?.rainMm ?? r.rainMm,
    );
  }
  return [...byDate.values];
}
