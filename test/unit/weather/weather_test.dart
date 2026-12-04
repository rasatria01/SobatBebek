// D-05 weather (T2-10, feeds E6): the clients on the responses recorded by the
// S0-4 spike (a public sample desa, 4 December 2026), the BMKG then Open-Meteo
// path, and what reaches the evidence. No test leaves the machine.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/app/notifications.dart';
import 'package:sobat_bebek/background/daily_job.dart';
import 'package:sobat_bebek/background/reminders.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/backup/backup.dart';
import 'package:sobat_bebek/data/backup/backup_format.dart';
import 'package:sobat_bebek/data/daily_runner.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/open.dart';
import 'package:sobat_bebek/data/params/param_assets.dart';
import 'package:sobat_bebek/core/app_version.dart';
import 'package:sobat_bebek/data/record_store.dart';
import 'package:sobat_bebek/domain/evidence/weather.dart';
import 'package:sobat_bebek/domain/record_types.dart';
import 'package:sobat_bebek/features/record/providers.dart';
import 'package:sobat_bebek/weather/bmkg_client.dart';
import 'package:sobat_bebek/weather/open_meteo_client.dart';
import 'package:sobat_bebek/weather/weather_http.dart';
import 'package:sobat_bebek/weather/weather_service.dart';

import '../../support/record_app.dart';

const adm4 = '31.71.03.1001';
const place = (lat: -6.1647214778, lon: 106.8453837867);

String fixture(String name) =>
    File('test/fixtures/weather/$name').readAsStringSync();
final bmkg = fixture('bmkg_forecast.json');
final openMeteo = fixture('open_meteo.json');

ParamFile weatherFile() => (
  kind: ParamKind.weather,
  version: 1,
  text: File('assets/params/weather_v1.json').readAsStringSync(),
);

final params = WeatherParams.fromJson(
  jsonDecode(weatherFile().text) as Map<String, dynamic>,
);

DateTime dec(int day) => DateTime.utc(2026, 12, day);

/// Answers from the recordings and remembers what was asked. A null body fails.
class FakeGet {
  FakeGet({this.bmkgBody, this.openMeteoBody});

  String? bmkgBody;
  String? openMeteoBody;
  final asked = <Uri>[];

  Future<String> call(Uri url) async {
    asked.add(url);
    final body = url.host == 'api.bmkg.go.id' ? bmkgBody : openMeteoBody;
    if (body == null) throw const SocketException('offline');
    return body;
  }

  List<String> get hosts => [for (final u in asked) u.host];
}

String changed(String body, void Function(Map<String, dynamic>) change) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  change(json);
  return jsonEncode(json);
}

/// The steps of the second day of the BMKG recording, 5 December.
List<dynamic> secondDay(Map<String, dynamic> json) =>
    (((json['data'] as List)[0] as Map)['cuaca'] as List)[1] as List;

void main() {
  group('D-05 BMKG client', () {
    List<DailyWeather> parse(String body, {DateTime? today}) =>
        parseBmkg(body, adm4: adm4, today: today ?? dec(4), params: params);

    test('asks by desa code only', () {
      expect(
        bmkgUrl(adm4).toString(),
        'https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=31.71.03.1001',
      );
    });

    test('whole days only; today has 6 of its 8 steps', () {
      // 5 December: highest of 26 25 28 32 30 28 27 26; humidity sum 652.
      // 6 December: highest of 25 24 27 30 30 29 28 27; humidity sum 665.
      expect(parse(bmkg), [
        (date: dec(5), tMax: 32.0, rainMm: null, rhMean: 81.5),
        (date: dec(6), tMax: 30.0, rainMm: null, rhMean: 83.125),
      ]);
    });

    test('a day that is past or too far ahead is not taken', () {
      expect(parse(bmkg, today: dec(6)).map((d) => d.date), [dec(6)]);
      expect(parse(bmkg, today: dec(1)), isEmpty);
    });

    test('a missing step is no day', () {
      final body = changed(bmkg, (j) => secondDay(j).removeAt(3));
      expect(parse(body).map((d) => d.date), [dec(6)]);
    });

    test('a step sent twice does not make up for a missing one', () {
      final body = changed(
        bmkg,
        (j) => secondDay(j)
          ..removeAt(3)
          ..add(secondDay(j)[0]),
      );
      expect(parse(body).map((d) => d.date), [dec(6)]);
    });

    for (final (name, value) in [
      ('missing', null),
      ('text', 'panas'),
      ('absurdly high', 99),
      ('a zero', 0),
    ]) {
      test('a temperature that is $name leaves t_max unobserved', () {
        final body = changed(
          bmkg,
          (j) => (secondDay(j)[3] as Map)['t'] = value,
        );
        final day = parse(body).first;
        expect((day.date, day.tMax, day.rhMean), (dec(5), null, 81.5));
      });
    }

    test('an answer for another desa or in another shape is refused', () {
      expect(
        () => parseBmkg(
          bmkg,
          adm4: '11.01.01.2001',
          today: dec(4),
          params: params,
        ),
        throwsFormatException,
      );
      for (final body in [
        '',
        '[]',
        '{"data":[]}',
        '<html></html>',
        '{"error":"Data cuaca tidak ditemukan"}',
      ]) {
        expect(() => parse(body), throwsFormatException, reason: body);
      }
    });
  });

  group('D-05 Open-Meteo client', () {
    List<DailyWeather> parse(String body) =>
        parseOpenMeteo(body, from: dec(1), to: dec(4), params: params);

    test('asks with rounded coordinates', () {
      final url = openMeteoUrl(place.lat, place.lon, pastDays: 14);
      expect(url.host, 'api.open-meteo.com');
      expect(url.queryParameters, {
        'latitude': '-6.16',
        'longitude': '106.85',
        'daily':
            'temperature_2m_max,precipitation_sum,relative_humidity_2m_mean',
        'timezone': 'Asia/Jakarta',
        'past_days': '14',
        'forecast_days': '1',
      });
    });

    test('maps the days asked for', () {
      final days = parse(openMeteo);
      expect(days.map((d) => d.date), [dec(1), dec(2), dec(3), dec(4)]);
      expect(days[2], (date: dec(3), tMax: 32.3, rainMm: 9.4, rhMean: 85.0));
    });

    test('a missing or absurd value stays null; an empty day is dropped', () {
      final body = changed(openMeteo, (j) {
        final daily = j['daily'] as Map;
        // 1, 2 and 3 December are entries 4, 5 and 6.
        (daily['precipitation_sum'] as List)[4] = null;
        (daily['temperature_2m_max'] as List)[5] = -300;
        (daily['precipitation_sum'] as List)[5] = -1;
        for (final key in [
          'temperature_2m_max',
          'precipitation_sum',
          'relative_humidity_2m_mean',
        ]) {
          (daily[key] as List)[6] = null;
        }
        (daily['relative_humidity_2m_mean'] as List).removeLast();
      });
      expect(parse(body), [
        (date: dec(1), tMax: 32.0, rainMm: null, rhMean: 84.0),
        (date: dec(2), tMax: null, rainMm: null, rhMean: 79.0),
        (date: dec(4), tMax: 32.1, rainMm: 3.4, rhMean: null),
      ]);
    });

    test('other units or another shape are refused', () {
      final fahrenheit = changed(
        openMeteo,
        (j) => (j['daily_units'] as Map)['temperature_2m_max'] = '°F',
      );
      for (final body in [fahrenheit, '{}', 'x', '{"error":true}']) {
        expect(() => parse(body), throwsFormatException, reason: body);
      }
    });
  });

  test('D-05 E6 takes each value from BMKG first', () {
    final merged = mergeWeather([
      (date: dec(1), source: WeatherSource.openMeteo, tMax: 30, rainMm: 60),
      (
        date: dec(1),
        source: WeatherSource.bmkgForecast,
        tMax: 34,
        rainMm: null,
      ),
      (date: dec(2), source: WeatherSource.openMeteo, tMax: null, rainMm: 0),
    ]);
    expect(merged, [
      (date: dec(1), tMax: 34, rainMm: 60),
      (date: dec(2), tMax: null, rainMm: 0),
    ]);
  });

  group('D-05 fetch', () {
    late MovingClock clock;
    late AppDatabase db;
    late RecordStore store;
    late List<String> log;

    setUp(() async {
      clock = MovingClock()..now = DateTime.utc(2026, 12, 4, 0, 48);
      db = AppDatabase(NativeDatabase.memory(), clock: clock);
      addTearDown(db.close);
      store = await newFarm(db, [...diskParams(), weatherFile()]);
      log = [];
    });

    Future<void> fetch(HttpGet get) => fetchWeather(
      db,
      farmId: store.farmId,
      get: get,
      log: Logger(sink: log.add),
    );

    Future<void> locate({String? code = adm4, bool coords = true}) =>
        setWeatherLocation(db, adm4: code, at: coords ? place : null);

    Future<List<(int, WeatherSource, double?, double?)>> stored() async => [
      for (final w in await db.weatherDao.between(dec(1), dec(9)))
        (w.date.day, w.source, w.tMax, w.rainMm),
    ];

    test('without a location nothing is sent', () async {
      final get = FakeGet(bmkgBody: bmkg, openMeteoBody: openMeteo);
      await fetch(get.call);
      expect(get.asked, isEmpty);
      expect(await stored(), isEmpty);
    });

    test('BMKG for the days ahead, Open-Meteo for what it lacks', () async {
      await locate();
      final get = FakeGet(bmkgBody: bmkg, openMeteoBody: openMeteo);
      await fetch(get.call);
      clock.now = clock.now.add(const Duration(hours: 20));
      await fetch(get.call); // again: the same rows, none added
      expect(get.asked, hasLength(4));
      expect(get.hosts.toSet(), {'api.bmkg.go.id', 'api.open-meteo.com'});
      final rows = await stored();
      expect(rows, hasLength(6));
      expect(rows.sublist(3), [
        (4, WeatherSource.openMeteo, 32.1, 3.4),
        (5, WeatherSource.bmkgForecast, 32.0, null),
        (6, WeatherSource.bmkgForecast, 30.0, null),
      ]);
      // The recording holds 27 November to 4 December; earlier days of the
      // window have no row: unobserved, not 0.
      expect(await db.weatherDao.all(), hasLength(10));
    });

    for (final (name, body) in [
      ('is offline', null),
      ('answers nonsense', '<html>502</html>'),
    ]) {
      test('fallback: BMKG $name, Open-Meteo still fills', () async {
        await locate();
        final get = FakeGet(bmkgBody: body, openMeteoBody: openMeteo);
        await fetch(get.call);
        final rows = await db.weatherDao.all();
        expect(rows.map((w) => w.source).toSet(), {WeatherSource.openMeteo});
        expect(rows, hasLength(8));
        expect(log.single, startsWith('WARN weather: BMKG not fetched'));
      });
    }

    test('only coordinates: only Open-Meteo is asked', () async {
      await locate(code: null);
      final get = FakeGet(openMeteoBody: openMeteo);
      await fetch(get.call);
      expect(get.hosts, ['api.open-meteo.com']);
    });

    test('only a desa code: only BMKG is asked, rain stays unknown', () async {
      await locate(coords: false);
      final get = FakeGet(bmkgBody: bmkg);
      await fetch(get.call);
      expect(get.hosts, ['api.bmkg.go.id']);
      expect((await stored()).map((r) => r.$4), [null, null]);
    });

    test('nothing missing: the fallback is not asked', () async {
      await locate(code: null);
      for (var ago = 0; ago <= params.backfillDays; ago++) {
        await db.weatherDao.save(
          WeatherDaysCompanion(
            farmId: Value(store.farmId),
            date: Value(dec(4).subtract(Duration(days: ago))),
            tMax: const Value(30),
            rainMm: const Value(0),
            source: const Value(WeatherSource.openMeteo),
            fetchedAt: Value(clock.nowUtc()),
          ),
        );
      }
      final get = FakeGet(openMeteoBody: openMeteo);
      await fetch(get.call);
      expect(get.asked, isEmpty);
    });

    test('both fail: no row, no throw, no location in the log', () async {
      await locate();
      await fetch((url) async => throw HttpException('failed', uri: url));
      expect(await db.weatherDao.all(), isEmpty);
      expect(log, hasLength(2));
      expect(log.join(), isNot(contains('106.8')));
      expect(log.join(), isNot(contains(adm4)));
    });

    for (final (name, code, coords, hosts) in [
      ('cleared', null, null, ['api.bmkg.go.id']),
      ('moved', adm4, (lat: -7.0, lon: 110.0), ['api.bmkg.go.id']),
      // Only the desa code changed: the coordinates are still the farm's.
      (
        'kept beside a new desa code',
        '11.01.01.2001',
        place,
        ['api.bmkg.go.id', 'api.open-meteo.com'],
      ),
    ]) {
      test('coordinates $name during BMKG: Open-Meteo as they are', () async {
        await locate();
        final get = FakeGet(bmkgBody: bmkg, openMeteoBody: openMeteo);
        await fetch((url) async {
          if (url.host == 'api.bmkg.go.id') {
            await setWeatherLocation(db, adm4: code, at: coords);
          }
          return get(url);
        });
        expect(get.hosts, hosts);
      });
    }

    test('a failed request is not repeated for 20 hours', () async {
      await locate();
      final get = FakeGet();
      Future<int> after(Duration wait) async {
        clock.now = clock.now.add(wait);
        get.asked.clear();
        await fetch(get.call);
        return get.asked.length;
      }

      expect(await after(Duration.zero), 2);
      expect(await after(const Duration(minutes: 1)), 0);
      expect(await after(const Duration(hours: 19)), 0);
      expect(await after(const Duration(hours: 1)), 2);
      // A phone clock set far back does not stop the weather.
      expect(await after(const Duration(days: -30)), 2);
      // The entries do not hold the location.
      final entries = await db.auditLogDao.entries();
      expect(
        entries.where((e) => e.kind == weatherRequestKind).map((e) => e.refId),
        everyElement(isIn(['bmkg_forecast', 'open_meteo'])),
      );
    });

    test('a changed location may be asked for at once, per source', () async {
      await locate();
      final get = FakeGet();
      await fetch(get.call);
      Future<List<String>> asked({
        required String code,
        required ({double lat, double lon}) at,
      }) async {
        await setWeatherLocation(db, adm4: code, at: at);
        get.asked.clear();
        await fetch(get.call);
        return get.hosts;
      }

      const other = (lat: -7.0, lon: 110.0);
      expect(await asked(code: adm4, at: place), isEmpty); // saved unchanged
      expect(await asked(code: adm4, at: other), ['api.open-meteo.com']);
      expect(await asked(code: '11.01.01.2001', at: other), ['api.bmkg.go.id']);
      // Back to the first place, whose weather was set aside.
      expect(await asked(code: adm4, at: place), hasLength(2));
    });

    test('coordinates are stored and sent rounded to two decimals', () async {
      await locate();
      final farm = (await db.farmDao.current())!;
      expect((farm.lat, farm.lon), (-6.16, 106.85));
      final get = FakeGet();
      await fetch(get.call);
      expect(get.asked.last.queryParameters['latitude'], '-6.16');
    });

    test('an answer for a place changed meanwhile is dropped', () async {
      await locate(code: null);
      await fetch((url) async {
        await setWeatherLocation(db, adm4: null, at: (lat: -7, lon: 110));
        return openMeteo;
      });
      expect(await db.weatherDao.all(), isEmpty);
    });

    test('a new place hides the weather of the old one, per source', () async {
      await locate();
      await fetch(FakeGet(bmkgBody: bmkg, openMeteoBody: openMeteo).call);
      await setWeatherLocation(db, adm4: adm4, at: (lat: -7, lon: 110));
      expect((await db.weatherDao.all()).map((w) => w.source).toSet(), {
        WeatherSource.bmkgForecast,
      });
      await setWeatherLocation(db, adm4: null, at: null);
      expect(await db.weatherDao.all(), isEmpty);
    });

    test('a value in another shape is not stored as a location', () async {
      for (final (code, at) in [
        ('31.71', null),
        (null, (lat: 106.8, lon: -6.1)),
        (null, (lat: double.nan, lon: 0.0)),
      ]) {
        await expectLater(
          setWeatherLocation(db, adm4: code, at: at),
          throwsArgumentError,
        );
      }
    });

    test('O-01 E6: fetched weather reaches the evidence of a case', () async {
      clock.now = DateTime.utc(2026, 3, 10, 3);
      final a = await store.createCohort(
        name: 'Kandang A',
        breedId: 'placeholder',
        arrivalDate: DateTime.utc(2026, 2, 22),
        ageAtArrivalWk: 30,
        startCount: 100,
      );
      for (var d = 22; d <= 38; d++) {
        await store.saveDay(
          a,
          DateTime.utc(2026, 2, d),
          values(eggsWhole: d < 38 ? 70 : 10, eggsCracked: 0),
        );
      }
      await db.weatherDao.save(
        WeatherDaysCompanion(
          farmId: Value(store.farmId),
          date: Value(today),
          rainMm: const Value(80),
          source: const Value(WeatherSource.openMeteo),
          fetchedAt: Value(clock.nowUtc()),
        ),
      );
      await DailyRunner(
        db,
        farmId: store.farmId,
        notify: (_) async => false,
      ).run();
      final evidence = jsonDecode((await db.caseDao.all()).single.evidenceJson);
      expect((evidence as Map)['e6']['abnormal'], true);
      expect(evidence['e6']['inputs']['heavy_rain_days'], 1);
    });

    test('D-07 the job fetches, and without a network still reminds', () async {
      await locate();
      await newCohort(store);
      clock.now = DateTime.utc(2026, 12, 4, 11); // 18:00 in Jakarta
      final phone = _Phone();
      final get = FakeGet();
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          paramFilesProvider.overrideWith(
            (ref) async => [...diskParams(), weatherFile()],
          ),
          blocklistProvider.overrideWith((ref) async => diskBlocklist()),
          alertNotifierProvider.overrideWithValue(phone),
          httpGetProvider.overrideWithValue(get.call),
        ],
      );
      addTearDown(container.dispose);
      await runDailyJob(container);
      // WorkManager running it again does not send the location again.
      clock.now = clock.now.add(const Duration(minutes: 10));
      await runDailyJob(container);
      expect(get.asked, hasLength(2));
      expect(phone.reminders.whereType<EveningReminder>(), hasLength(1));
    });
  });

  test('T1-13 D-05 weather rows survive a restore', () async {
    final dir = Directory.systemTemp.createTempSync('sb_t210');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = AppDatabase(
      NativeDatabase.createInBackground(
        File('${dir.path}/sobat_bebek.sqlite'),
        setup: shareDatabaseFile,
      ),
      clock: const FixedClock(),
    );
    addTearDown(db.close);
    final files = [...diskParams(), weatherFile()];
    final store = await newFarm(db, files);
    await setWeatherLocation(db, adm4: adm4, at: place);
    await db.weatherDao.save(
      WeatherDaysCompanion(
        farmId: Value(store.farmId),
        date: Value(yesterday),
        tMax: const Value(33.5),
        source: const Value(WeatherSource.openMeteo),
        fetchedAt: Value(const FixedClock().nowUtc()),
      ),
    );
    Future<PreparedRestore> prepare() async => prepareRestore(
      await exportBackup(db, appVersion: appVersion),
      live: db,
      params: files,
      blocklist: diskBlocklist(),
      appVersion: appVersion,
    );
    final good = await prepare();
    await setWeatherLocation(db, adm4: null, at: null);
    await good.apply(db);
    final row = (await db.weatherDao.all()).single;
    expect((row.date, row.tMax, row.rainMm), (yesterday, 33.5, null));
    expect((await db.farmDao.current())!.adm4Code, adm4);

    await db.customStatement("UPDATE weather_daily SET source = 'lain'");
    await expectLater(prepare(), throwsA(isA<BackupException>()));
  });

  group('D-05 HTTP', () {
    Future<Uri> serve(void Function(HttpRequest) answer) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen(answer);
      return Uri.parse('http://127.0.0.1:${server.port}/');
    }

    test('a good answer is read', () async {
      final url = await serve((r) {
        r.response.write('ok ${r.headers.value('user-agent')}');
        r.response.close();
      });
      expect(await httpGet(url), 'ok weather-client/1.0');
    });

    test('too large, not 200, redirected or too slow fails', () async {
      final large = await serve((r) {
        r.response.write('x' * 100);
        r.response.close();
      });
      await expectLater(
        httpGet(large, maxBytes: 99),
        throwsA(isA<HttpException>()),
      );
      for (final status in [404, 302]) {
        final url = await serve((r) {
          r.response.statusCode = status;
          r.response.headers.set('location', large.toString());
          r.response.close();
        });
        await expectLater(httpGet(url), throwsA(isA<HttpException>()));
      }
      final silent = await serve((_) {});
      await expectLater(
        httpGet(silent, timeout: const Duration(milliseconds: 200)),
        throwsA(anything),
      );
    });
  });
}

class _Phone extends NoNotifications {
  final reminders = <Reminder>[];

  @override
  Future<bool> remind(Reminder reminder) async {
    reminders.add(reminder);
    return true;
  }
}
