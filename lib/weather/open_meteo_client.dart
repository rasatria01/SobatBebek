// D-05 (T2-10): Open-Meteo daily weather by coordinates, the fallback for what
// BMKG does not give: past days and rain. Weather data by Open-Meteo.com
// (CC BY 4.0). The values are model output, not station readings.
import 'dart:convert';

import '../domain/evidence/weather.dart';

/// [pastDays] days before today and today. The coordinates are sent rounded to
/// two decimals, about 1 km, which is finer than the weather model.
Uri openMeteoUrl(double lat, double lon, {required int pastDays}) =>
    Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(2),
      'longitude': lon.toStringAsFixed(2),
      'daily': 'temperature_2m_max,precipitation_sum,relative_humidity_2m_mean',
      'timezone': 'Asia/Jakarta',
      'past_days': '$pastDays',
      'forecast_days': '1',
    });

/// The days of [body] from [from] to [to], both included, that hold at least one
/// believable value. Today's is a forecast until a later fetch replaces it.
/// Throws FormatException for an answer in another shape or other units.
List<DailyWeather> parseOpenMeteo(
  String body, {
  required DateTime from,
  required DateTime to,
  required WeatherParams params,
}) {
  if (jsonDecode(body) case {
    'daily_units': {
      'temperature_2m_max': '°C',
      'precipitation_sum': 'mm',
      'relative_humidity_2m_mean': '%',
    },
    'daily': {
      'time': final List<dynamic> times,
      'temperature_2m_max': final List<dynamic> temps,
      'precipitation_sum': final List<dynamic> rains,
      'relative_humidity_2m_mean': final List<dynamic> humidities,
    },
  }) {
    final byDate = <DateTime, DailyWeather>{};
    for (final (i, time) in times.indexed) {
      if (time is! String) continue;
      final date = DateTime.tryParse('${time}T00:00:00Z');
      if (date == null || date.isBefore(from) || date.isAfter(to)) continue;
      Object? at(List<dynamic> values) => i < values.length ? values[i] : null;
      final day = (
        date: date,
        tMax: params.tMax(at(temps)),
        rainMm: params.rainMm(at(rains)),
        rhMean: params.rhMean(at(humidities)),
      );
      if (day.tMax == null && day.rainMm == null && day.rhMean == null) {
        continue;
      }
      byDate[date] = day;
    }
    return [...byDate.values];
  }
  throw const FormatException('open-meteo: not a daily answer');
}
