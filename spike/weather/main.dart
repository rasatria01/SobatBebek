// S0-4 weather spike, throwaway: one BMKG call and one Open-Meteo call for a
// public sample desa (Kemayoran, Jakarta), mapped to t_max, rain_mm, rh_mean.
//
//   dart run spike/weather/main.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

const adm4 = '31.71.03.1001';

Future<Map<String, dynamic>> getJson(Uri url) async {
  final client = HttpClient()..userAgent = 'weather-client/1.0';
  try {
    final response = await (await client.getUrl(url)).close();
    final body = await response.transform(utf8.decoder).join();
    print('${url.host} ${response.statusCode}, ${body.length} characters');
    return jsonDecode(body) as Map<String, dynamic>;
  } finally {
    client.close();
  }
}

Future<void> main() async {
  final bmkg = await getJson(
    Uri.https('api.bmkg.go.id', '/publik/prakiraan-cuaca', {'adm4': adm4}),
  );
  final place = bmkg['lokasi'] as Map<String, dynamic>;
  final steps = [
    for (final day in ((bmkg['data'] as List)[0] as Map)['cuaca'] as List)
      ...day as List,
  ].cast<Map<String, dynamic>>();
  final days = <String, List<Map<String, dynamic>>>{};
  for (final s in steps) {
    (days[(s['local_datetime'] as String).substring(0, 10)] ??= []).add(s);
  }
  print('BMKG: date, steps, t_max, rh_mean, sum of the undocumented tp');
  for (final MapEntry(key: date, value: list) in days.entries) {
    final t = list.map((s) => s['t'] as num).reduce((a, b) => a > b ? a : b);
    final rh = list.fold<num>(0, (a, s) => a + (s['hu'] as num)) / list.length;
    final tp = list.fold<num>(0, (a, s) => a + (s['tp'] as num? ?? 0));
    print(
      '  $date ${list.length} $t ${rh.toStringAsFixed(1)} '
      '${tp.toStringAsFixed(1)}',
    );
  }

  final meteo = await getJson(
    Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': (place['lat'] as num).toStringAsFixed(2),
      'longitude': (place['lon'] as num).toStringAsFixed(2),
      'daily': 'temperature_2m_max,precipitation_sum,relative_humidity_2m_mean',
      'timezone': 'Asia/Jakarta',
      'past_days': '7',
      'forecast_days': '1',
    }),
  );
  final daily = meteo['daily'] as Map<String, dynamic>;
  print('Open-Meteo ${meteo['daily_units']}');
  print('Open-Meteo: date, t_max, rain_mm, rh_mean');
  for (final (i, date) in (daily['time'] as List).indexed) {
    print(
      '  $date ${(daily['temperature_2m_max'] as List)[i]} '
      '${(daily['precipitation_sum'] as List)[i]} '
      '${(daily['relative_humidity_2m_mean'] as List)[i]}',
    );
  }
}
