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

## S0-1 Free limits (read by the owner in AI Studio)

| Model | Requests/min | Tokens/min | Requests/day |
|---|---|---|---|
| Gemini 3.5 Flash Lite | 15 | 250K | 500 |
| Gemini 3.8 Flash | 5 | 250K | 20 |
| Gemini Embedding 2 | 100 | 30K | 1K |

The app's soft budgets (400 and 15 a day) are under these.

## S0-2 Gemini structured output (run 4 December 2026)

Code: `spike/gemini/record_test.dart`, which sends through `lib/llm` (`GeminiClient`) where the
client can, and with dio where it cannot (image, cut-off, prose, unknown model, other request
spellings). Run with `flutter test spike/gemini/record_test.dart`; `flutter test` alone does not
run it. Requests and responses are in `spike/gemini/samples/`, without headers; thought signatures
and image bytes are replaced by "(removed)". Only invented text and a drawn 64x64 PNG were sent.
The 30 s voice note was skipped: voice is Phase 4, on hold (with S0-3).

### Ten farmer messages, `gemini-3.5-flash-lite`

A draft extraction schema (enums, arrays of objects, null unions, `minimum`, `maxItems`,
`additionalProperties: false`). "Valid" is: parsed by the client and every field of the asked
shape. Whether the facts are right was only read by eye; the golden set is T3-09.

| # | Message (start) | Valid JSON | Latency ms | Tokens in | Tokens out |
|---|---|---|---|---|---|
| 1 | Telur bebek saya turun sejak tiga hari lalu | y | 1587 | 57 | 50 |
| 2 | Bebekku ndoge mudhun wiwit seminggu kepungkur | y | 1747 | 70 | 61 |
| 3 | Kemarin sebagian bebek saya pindah | y | 1160 | 60 | 103 |
| 4 | Cangkang endhoge tipis lan gampang pecah | y | 5131 | 59 | 65 |
| 5 | Cuaca panas banget minggu iki | y | 1412 | 56 | 93 |
| 6 | Pakan biasa habis, terpaksa ganti mendadak | y | 1074 | 61 | 102 |
| 7 | Bebek lawas akeh sing rontok wulune | y | 1399 | 61 | 54 |
| 8 | Wingi bengi ana asu cedhak kandang | y | 1795 | 65 | 67 |
| 9 | Biasanya bebek mulai bertelur umur berapa | y | 1086 | 52 | 54 |
| 10 | Tadi pagi ada dua ekor mati mendadak | y | 1105 | 61 | 53 |

10 of 10 valid. The token counts do not seem to include the schema. Message 8 ("last night", then
"this morning") gave `since_days` 1; message 10 set `red_flag`.

### Other calls

| Call | Model | Status | Latency ms | Tokens in / out |
|---|---|---|---|---|
| Wording draft schema, through the client; placeholders came back untouched | Flash Lite | 200 | 1818 | 123 / 75 |
| Image (PNG drawn by the spike) with a schema; described correctly | Flash Lite | 200 | 1235 | 1106 / 21 |
| `maxOutputTokens` 12: `MAX_TOKENS` | Flash Lite | 200 | 2707 | 70 / 8 |
| Same cut with `responseMimeType` + `responseJsonSchema` | Flash Lite | 200 | 1718 | 43 / 8 |
| Instruction asks for plain prose, schema asks for JSON: JSON came back | Flash Lite | 200 | 1723 | 43 / 88 |
| No schema: prose with `STOP` | Flash Lite | 200 | 1082 | 16 / 12 |
| Unknown model | none | 404 `NOT_FOUND` | 124 | |
| Made-up key, model list and generateContent | none | 400 `INVALID_ARGUMENT`, `API_KEY_INVALID` | | |

Both cut-off answers began "Here is the JSON requested:" and not with `{`. The shape is asked for,
not guaranteed; the client's refusal of anything but `STOP` with a JSON object is needed.

### `gemini-3.8-flash`: no successful answer

All four allowed calls sent the first message with the extraction schema, through the client.

| Try | Client time limit | Outcome |
|---|---|---|
| 1 | 60 s | 503 `UNAVAILABLE`, "high demand", after 3469 ms (`samples/error_503.json`) |
| 2 | 60 s (the app's) | no answer within 60 s |
| 3 | 180 s | no answer within 180 s |
| 4 | 180 s | no answer within 180 s |

So its latency, tokens, thinking default and acceptance of the schema are **still unverified**.
Whether the silence is the same load as the 503 or something about this request on this model
cannot be told from here. The client answered `server` once and `network` three times, and each
call stayed counted. To run again later: `SPIKE_PHASE=flash` with a new ledger file.

For T3-08: the client steps down from Flash to Flash-Lite on quota only. A "fuller answer" that
meets a 503 or the 60 s limit ends in the template answer although Flash Lite may be answering.

### Embeddings, `gemini-embedding-2`

| Request | Status | Latency ms | Result |
|---|---|---|---|
| `embedContent`, 1 query, `embedContentConfig.outputDimensionality` 768 | 200 | 541 | 768 numbers, length 1 |
| `batchEmbedContents`, 3 documents | 200 | 431 | 3 vectors of 768, each with `values` |
| `batchEmbedContents`, a document and the first query again | 200 | 433 | order kept; the repeated query matches itself (cosine 0.999999) |
| `embedContent`, `outputDimensionality` at the top level | 200 | | 768 too |
| `embedContent`, no size | 200 | | 3072 |

Both places for the size work; the client keeps `embedContentConfig`. Cut vectors come back already
normalised. Every answer has `usageMetadata.promptTokenCount`. The model lists `embedContent` and
`asyncBatchEmbedContent` but not `batchEmbedContents`, which works anyway.

### T3-01 re-check list

| Question | Answer |
|---|---|
| `responseFormat.text` with `APPLICATION_JSON` and the app's schemas | Accepted and held to on Flash Lite, with drafts of the T3-03 and T3-04 shapes. The real schemas do not exist yet. |
| Where `outputDimensionality` goes | `embedContentConfig` (as the client sends it) or the top level; 768 comes back. |
| Embedding values in a batch | Present, in order. |
| `x-goog-api-key` header on generateContent | Works; the key is in no address. |
| Model list | `{models: [{name: "models/...", displayName, supportedGenerationMethods, ...}], nextPageToken}`; one page at `pageSize=1000`. The three shipped IDs are listed. The llm_v2 patterns pick the Flash and Flash Lite text models and nothing else (contract test). |
| Batch embed: one request or one per text | Not observable: no quota header or field says. **Needs Satria:** compare with AI Studio usage for 4 December: 5 embedding requests carrying 8 texts. |
| Thinking | Both models list `thinking: true`. With nothing set, no Flash Lite answer reported `thoughtsTokenCount`, though parts carry a `thoughtSignature`. |
| 429 body | Not provoked; the fixture stays synthetic, and so does the blocked prompt. |
