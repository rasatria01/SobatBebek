// D-05 (T2-10): fetches the farm's daily weather into weather_daily, BMKG first
// and Open-Meteo for what is still missing. Nothing is sent before the farmer
// sets a location. A day no source reports has no row: it stays unobserved.
//
// Each request is written to audit_log before it is made, so that a retried or
// repeated daily job does not send the location again for a while. A changed
// location is written there too, and may be asked for at once. Neither entry
// holds the location.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/audit_log.dart';
import '../core/clock.dart';
import '../core/logger.dart';
import '../data/database.dart';
import '../data/params/param_content.dart';
import '../data/params/param_store.dart';
import '../domain/evidence/weather.dart';
import '../domain/record_types.dart';
import 'bmkg_client.dart';
import 'open_meteo_client.dart';
import 'weather_http.dart';

/// A weather service was about to be asked; ref_id is the source.
const weatherRequestKind = 'weather_request';

/// What is sent to a weather service changed; ref_id is the source.
const weatherPlaceKind = 'weather_place';

/// Never throws: without weather everything else goes on. Each request is bounded
/// by [get].
Future<void> fetchWeather(
  AppDatabase db, {
  required String farmId,
  required HttpGet get,
  Logger? log,
}) async {
  final logger = log ?? Logger();
  // The error type only: a message could hold the address, so the location.
  void failed(String what, Object error) =>
      logger.warn('weather: $what (${error.runtimeType})');
  try {
    final farm = await db.farmDao.current();
    if (farm == null) return;
    final adm4 = validAdm4(farm.adm4Code);
    final at = validLocation(farm.lat, farm.lon);
    if (adm4 == null && at == null) return;
    final active = await ParamStore(
      db,
      farmId: farmId,
    ).active(ParamKind.weather);
    if (active == null) return;
    final params = (active.content as WeatherContent).weather;
    final version = 'weather:${active.row.version}';
    Future<bool> claim(WeatherSource source) =>
        _claim(db, farm, source, params, version);
    final today = db.clock.today();
    final from = today.subtract(Duration(days: params.backfillDays));

    if (adm4 != null && await claim(WeatherSource.bmkgForecast)) {
      try {
        final days = parseBmkg(
          await get(bmkgUrl(adm4)),
          adm4: adm4,
          today: today,
          params: params,
        );
        await _save(db, farm, WeatherSource.bmkgForecast, days);
      } catch (error) {
        failed('BMKG not fetched', error);
      }
    }
    if (at == null ||
        !await _lacking(db, from, today) ||
        !await claim(WeatherSource.openMeteo)) {
      return;
    }
    try {
      final days = parseOpenMeteo(
        await get(openMeteoUrl(at.lat, at.lon, pastDays: params.backfillDays)),
        from: from,
        to: today,
        params: params,
      );
      await _save(db, farm, WeatherSource.openMeteo, days);
    } catch (error) {
      failed('Open-Meteo not fetched', error);
    }
  } catch (error) {
    failed('not read', error);
  }
}

/// Whether [source] may be asked now for the location of [asked]: it is still
/// the farm's, and [source] was not asked for it lately. If so, the request is
/// written down in the same transaction, so that the app and the job cannot
/// both make it, and one that fails or is cut off counts too.
Future<bool> _claim(
  AppDatabase db,
  Farm asked,
  WeatherSource source,
  WeatherParams params,
  String version,
) => db.transaction(() async {
  final farm = await db.farmDao.current();
  if (farm == null || !_sameLocation(source, farm, asked)) return false;
  // Oldest first: only the latest of the two kinds says anything.
  final last = (await db.auditLogDao.entries(refId: source.code))
      .where((e) => e.kind == weatherRequestKind || e.kind == weatherPlaceKind)
      .lastOrNull;
  if (last != null && last.kind == weatherRequestKind) {
    // Either way round, so a clock set far back does not stop the weather.
    final since = db.clock.nowUtc().difference(last.ts).abs();
    if (since < Duration(hours: params.retryAfterHours)) return false;
  }
  await AuditLogWriter(db).append(
    farmId: farm.id,
    kind: weatherRequestKind,
    refId: source.code,
    paramVersion: version,
    payload: jsonEncode({'source': source.code}),
  );
  return true;
});

/// Whether a day from [from] to [to] still lacks a value E6 reads.
Future<bool> _lacking(AppDatabase db, DateTime from, DateTime to) async {
  final whole = mergeWeather(
    (await db.weatherDao.between(from, to)).map(weatherRow),
  ).where((d) => d.tMax != null && d.rainMm != null);
  return whole.length < to.difference(from).inDays + 1;
}

/// A stored row as [mergeWeather] takes it.
({DateTime date, WeatherSource source, double? tMax, double? rainMm})
weatherRow(WeatherDay w) =>
    (date: w.date, source: w.source, tMax: w.tMax, rainMm: w.rainMm);

/// Writes [days], unless the farmer changed the location while they were on
/// their way.
Future<void> _save(
  AppDatabase db,
  Farm asked,
  WeatherSource source,
  List<DailyWeather> days,
) => db.transaction(() async {
  final farm = await db.farmDao.current();
  if (farm == null || !_sameLocation(source, farm, asked)) return;
  final now = db.clock.nowUtc();
  for (final day in days) {
    await db.weatherDao.save(
      WeatherDaysCompanion(
        farmId: Value(farm.id),
        date: Value(day.date),
        tMax: Value(day.tMax),
        rainMm: Value(day.rainMm),
        rhMean: Value(day.rhMean),
        source: Value(source),
        fetchedAt: Value(now),
      ),
    );
  }
});

bool _sameLocation(WeatherSource source, Farm a, Farm b) => switch (source) {
  WeatherSource.bmkgForecast => a.adm4Code == b.adm4Code,
  WeatherSource.openMeteo => a.lat == b.lat && a.lon == b.lon,
};

/// Sets what is sent to the weather services; null clears. Coordinates are
/// rounded before they are stored. Weather already stored for a place that
/// changed is soft-deleted: it is of somewhere else.
Future<void> setWeatherLocation(
  AppDatabase db, {
  required String? adm4,
  required ({double lat, double lon})? at,
}) async {
  if (adm4 != validAdm4(adm4) ||
      at != null && validLocation(at.lat, at.lon) == null) {
    throw ArgumentError('not a weather location');
  }
  await db.transaction(() async {
    final old = (await db.farmDao.current())!;
    await db.farmDao.edit(
      old.id,
      FarmsCompanion(
        adm4Code: Value(adm4),
        lat: Value(at == null ? null : roundDegrees(at.lat)),
        lon: Value(at == null ? null : roundDegrees(at.lon)),
      ),
    );
    final now = (await db.farmDao.current())!;
    final changed = {
      for (final source in WeatherSource.values)
        if (!_sameLocation(source, old, now)) source,
    };
    for (final row in await db.weatherDao.all()) {
      if (changed.contains(row.source)) await db.weatherDao.softDelete(row.id);
    }
    for (final source in changed) {
      await AuditLogWriter(db).append(
        farmId: old.id,
        kind: weatherPlaceKind,
        refId: source.code,
        payload: jsonEncode({'source': source.code}),
      );
    }
  });
}
