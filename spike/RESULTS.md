# Phase 0 spike results

## S0-4 Weather (run 4 December 2026, about 07:48 WIB)

Code: `spike/weather/main.dart`. Public sample desa 31.71.03.1001 (Kemayoran, Jakarta, the code
BMKG uses in its own documentation) and the coordinates BMKG returns for it. No farm data was sent.
Raw answers: `test/fixtures/weather/bmkg_forecast.json` and `open_meteo.json`.
Both answered 200 and parsed. Neither needs a key.

### Requests

| Service | Request |
|---|---|
| BMKG | `GET https://api.bmkg.go.id/publik/prakiraan-cuaca?adm4=31.71.03.1001` |
| Open-Meteo | `GET https://api.open-meteo.com/v1/forecast?latitude=-6.16&longitude=106.85&daily=temperature_2m_max,precipitation_sum,relative_humidity_2m_mean&timezone=Asia/Jakarta&past_days=7&forecast_days=1` |

An unknown desa code gives 404 `{"error":"Data cuaca tidak ditemukan"}` (BMKG); an impossible
latitude gives 400 with `{"error":true,"reason":...}` (Open-Meteo).

### Field mapping

| weather_daily | BMKG (`data[0].cuaca[][]`) | Open-Meteo (`daily`) |
|---|---|---|
| date | day of `local_datetime` (time of the desa) | `time` (asked in Asia/Jakarta) |
| t_max (°C) | highest `t` of the 8 steps | `temperature_2m_max` |
| rain_mm (mm) | none, see below | `precipitation_sum` |
| rh_mean (%) | mean `hu` of the 8 steps | `relative_humidity_2m_mean` |

### Days returned

- BMKG: a forecast only, 3-hour steps, updated twice a day (`analysis_date` was 12 hours old).
  This answer held 22 steps: 6 of today (08:00 to 23:00), then 8 each for the next two days.
  Nothing of the past. The t_max of 3-hourly values can be a little under the true daily peak.
- Open-Meteo: `past_days` (0 to 92) plus `forecast_days`; this answer held 7 past days and today.

### What "observed daily weather" can honestly come from this

Neither service returns station observations.

- BMKG can only give the forecast of a whole day, taken before the day began (8 of 8 steps). Fetched
  during a day, today is partial and is not a day; the days ahead are stored, and the last forecast
  made before a day is what stays for it (`source = bmkg_forecast`). If no fetch happened in the two
  days before, BMKG has nothing for that day.
- Open-Meteo past days are model output (archived forecast runs), not measurements. Today's value is
  part forecast until a later fetch replaces it.

### Rain from BMKG

The answer has a `tp` field per step (values 0 to 0.7 in this run). BMKG's data page
(<https://data.bmkg.go.id/prakiraan-cuaca/>) lists `t`, `hu`, `weather_desc`, `ws`, `wd`, `tcc`,
`vs_text` and the times, but not `tp`, so its unit and period are not documented there, and the
sample code at <https://github.com/infoBMKG/data-cuaca> does not read it. It is probably
precipitation in mm per step, but the app does not rely on that: BMKG days have `rain_mm = null`
and rain comes from Open-Meteo only. To confirm with BMKG; if confirmed, summing the 8 values is a
small change in `lib/weather/bmkg_client.dart`.

### Terms, attribution, limits

BMKG:
- Data page: crediting BMKG (Badan Meteorologi, Klimatologi, dan Geofisika) as the source, shown in
  the application, is mandatory. Limit: 60 requests per minute per IP.
- Terms of use (<https://www.bmkg.go.id/ketentuan-penggunaan>, shown as last updated 8 July 2026):
  automated access must go through the official API (this endpoint is on `api.bmkg.go.id`); scripts
  that scrape the site are banned; the right of use is stated as personal and non-commercial; those
  who need API access or system integration are pointed to BMKG's Biro Hukum, Hubungan Masyarakat,
  dan Kerja Sama (the design doc recorded PTSP, from the March 2026 text). **Needs Satria:** decide
  whether to write to them, above all before the app goes to other farmers.
  (Read through a summarising fetch tool; read the page itself before relying on the wording.)

Open-Meteo (<https://open-meteo.com/en/terms>, <https://open-meteo.com/en/licence>):
- Free for non-commercial use: under 10,000 calls a day, 5,000 an hour, 600 a minute, 300,000 a month.
  A commercial app needs a paid plan.
- Data under CC BY 4.0: credit Open-Meteo.com and name the licence where the data is shown.
- Server logs may hold the coordinates; the terms page says they are deleted after 90 days.

The app makes about two requests a day, far inside both limits.
