// D-05 (T2-10): the BMKG public forecast by desa code (adm4). Source: BMKG
// (Badan Meteorologi, Klimatologi, dan Geofisika).
//
// It is a forecast of about three days in 3-hour steps, with nothing of the
// past. A day is taken only when all 8 of its steps are there, so a fetch gives
// the whole days ahead, and today's only if made before its first step. The
// rain field of the answer (tp) is not documented, so no rain is taken from
// BMKG.
import 'dart:convert';

import '../domain/evidence/weather.dart';

const _stepsPerDay = 8;

/// Days ahead a BMKG answer can reach; a later date is not believed.
const _daysAhead = 3;

Uri bmkgUrl(String adm4) =>
    Uri.https('api.bmkg.go.id', '/publik/prakiraan-cuaca', {'adm4': adm4});

/// The whole days from [today] on in [body], the answer for [adm4]. t_max is
/// the highest of the 8 temperatures and rh_mean the mean of the 8 humidities;
/// either is null if one of its 8 is missing or absurd. Throws FormatException
/// for an answer that is not a forecast of [adm4].
List<DailyWeather> parseBmkg(
  String body, {
  required String adm4,
  required DateTime today,
  required WeatherParams params,
}) {
  if (jsonDecode(body)
      case {
        'data': [
          {
            'lokasi': {'adm4': final String code},
            'cuaca': final List<dynamic> days,
          },
          ...,
        ],
      }
      when code == adm4) {
    // By local day, then by hour, so a step sent twice counts once.
    final steps = <DateTime, Map<int, Map<dynamic, dynamic>>>{};
    for (final step in days.expand((d) => d is List ? d : [d])) {
      if (step is! Map) continue;
      final local = step['local_datetime'];
      if (local is! String) continue;
      final at = DateTime.tryParse('${local}Z');
      if (at == null) continue;
      final date = DateTime.utc(at.year, at.month, at.day);
      (steps[date] ??= {})[at.hour] = step;
    }
    final last = today.add(const Duration(days: _daysAhead));
    return [
      for (final MapEntry(key: date, value: hours) in steps.entries)
        if (!date.isBefore(today) &&
            !date.isAfter(last) &&
            _isWholeDay(hours.keys))
          _day(date, hours.values, params),
    ]..sort((a, b) => a.date.compareTo(b.date));
  }
  throw const FormatException('bmkg: not a forecast of this desa');
}

/// 8 hours, 3 apart. Which hour is first depends on the time zone of the desa.
bool _isWholeDay(Iterable<int> hours) =>
    hours.length == _stepsPerDay && hours.map((h) => h % 3).toSet().length == 1;

DailyWeather _day(
  DateTime date,
  Iterable<Map<dynamic, dynamic>> steps,
  WeatherParams params,
) {
  // Every step must be a believable temperature: leaving one out could drop
  // the day's peak. The range is that of a day's highest, so it also holds for
  // each step.
  final temps = [for (final s in steps) ?params.tMax(s['t'])];
  final humidities = [for (final s in steps) ?params.rhMean(s['hu'])];
  return (
    date: date,
    tMax: temps.length == _stepsPerDay
        ? temps.reduce((a, b) => a > b ? a : b)
        : null,
    rainMm: null,
    rhMean: humidities.length == _stepsPerDay
        ? humidities.reduce((a, b) => a + b) / _stepsPerDay
        : null,
  );
}
