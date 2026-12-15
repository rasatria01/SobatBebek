# SobatBebek task list

Source: "SobatBebek — PRD and System Design" (PRD, System design, Build guidelines tabs).
Each task below is sized for one implementation thread. Requirement IDs (D-01, M-02…) and
component codes (P1, K1, R2…) refer to that doc; read the matching section before starting.

## Rules every task follows

- The golden rules in Build guidelines apply to every task. The short version lives in `CLAUDE.md` (created in T1-01).
- Branch `phase-N/short-name`, Conventional Commits, merge to `main` when green.
- Done always includes: tests for new formulas/rules with hand-computed fixtures, `flutter analyze` clean,
  new strings in `lib/l10n/app_id.arb`, works offline, component code in file headers and test names.
- `lib/domain` stays pure Dart. Parameters go in `assets/params/*_v1.json`, never as constants.
- "Needs Satria" marks input only the person can give (data, numbers, decisions). The thread builds with a
  clearly marked placeholder and lists what it needs in its PR.

## Dependency map

```
T1-01 ─┬─ T1-02 (blocklist)
       ├─ T1-03 (schema) ─┬─ T1-07 (params) ── T2-09
       │                  ├─ T1-08 (entry UI) ─┐
       │                  ├─ T1-09 (CSV)       │
       │                  ├─ T1-11 (bg job)    │
       │                  ├─ T1-13 (backup)    │
       │                  └─ T3-01 (LLM)       │
       └─ T1-04 (indicators) ─ T1-05 (curve/EWMA) ─ T1-06 (evidence) ─┴─ T1-10 (on-save) ─ T1-12 (dashboard)
T1-05 + T1-09 ─ T1-14 (backtest)
T1-06 + T1-07 ─ T2-01 (BN) ─ T2-02 (scenarios), T2-03 (catalog/rules) ─ T2-04 (utility/VoI) ─ T2-05 (case service)
T2-05 ─ T2-06 (case UI), T2-07 (referral PDF), T2-08 (decisions)
T3-01 ─ T3-02, T3-03, T3-04, T3-05 ─ T3-06 ─ T3-07; T3-03 + T3-04 + T3-06 + T2-06 ─ T3-08 ─ T3-09
```

Parallel lanes once T1-01 and T1-03 land: domain (T1-04 → T1-06), UI/data (T1-08, T1-09, T1-13), infra (T1-07, T1-11).

---

## Phase 0 · Spikes (week 1)

Throwaway code goes in `spike/` (not `lib/`), with a short `spike/RESULTS.md`. Nothing here merges into the app.

### S0-1 Gemini key and real limits — Needs Satria (manual)
- **Goal:** create an AI Studio key; note the free limits shown for Flash-Lite, Flash and the embedding model.
- **Done when:** limits written in `spike/RESULTS.md`.

### S0-2 Gemini structured output spike
- **Goal:** prove `generateContent` with `responseSchema` returns valid JSON from Dart (dio, no SDK).
- **Scope:** `spike/gemini/`. 10 sample farmer messages (Indonesian/Javanese mix), then one call with a photo and one with a 30 s voice note.
- **Depends:** S0-1 (key via env var `SOBATBEBEK_DEV_GEMINI_KEY`).
- **Done when:** results table (valid JSON y/n, latency, tokens) in `RESULTS.md`; request/response samples saved for later contract tests (key stripped).

### S0-3 Javanese voice test (OD-06) — Needs Satria (10 real voice notes)
- **Goal:** compare Gemini audio vs Groq Whisper on 10 voice notes; judge word error by eye.
- **Depends:** S0-2.
- **Done when:** comparison table plus a recommendation for OD-06.

### S0-4 Weather spike
- **Goal:** one BMKG call for the farm's desa (adm4) code and one Open-Meteo call for the same coordinates.
- **Scope:** `spike/weather/`. Map both responses to `t_max`, `rain_mm`, `rh_mean`.
- **Done when:** both parse; field mapping and any BMKG terms notes recorded.

### S0-5 On-device storage and KB spike
- **Goal:** on a real Android phone: drift + FTS5 with 500 dummy chunks (time a query); extract text from 3 sample guides (one scanned) with pdfrx; time one batch embed.
- **Scope:** `spike/device/` minimal Flutter app.
- **Done when:** timings in `RESULTS.md`; confirms `sqlite3_flutter_libs` ships FTS5.

### S0-6 Course deadline (OD-10) — Needs Satria (decision)
- **Goal:** decide which phases the demo needs. If before week 10, Phases 1–2 are the demo.

---

## Phase 1 · Records and early warning (weeks 2–4)

### T1-01 Project skeleton, CLAUDE.md and CI
- **Goal:** a buildable empty app with the agreed layout and tooling.
- **Scope:** `flutter create` (Android, org id to confirm), folders per System design › Code layout; `CLAUDE.md` copied from Build guidelines › Starter CLAUDE.md; `analysis_options.yaml` (flutter_lints); deps: flutter_riverpod + riverpod_generator, go_router, drift + sqlite3_flutter_libs, freezed + json_serializable, flutter_localizations; `lib/app` (router, Material 3 theme, `id` locale); `lib/core` (UUIDv7 ids, injectable clock with Asia/Jakarta local date, Result type, logger that can never print secrets); GitHub Actions running `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`.
- **Depends:** none.
- **Done when:** app launches to a placeholder home in Indonesian; CI green; unit tests for UUIDv7 ordering and local-date conversion.

### T1-02 Drug and dose blocklist (hard rule 3)
- **Goal:** one blocklist used everywhere: CI scan, catalog loader, LLM safety filter, KB import scan.
- **Scope:** `assets/params/blocklist_v1.json` (drug terms, antibiotic names, dose patterns like "mg", "ml per liter", "dosis", "suntik"); `lib/domain/safety/blocklist.dart` (pure matcher returning matched spans); `tool/check_blocklist.dart` scanning `assets/` and `lib/` (allow-listing the blocklist file itself); CI step.
- **Depends:** T1-01.
- **Done when:** matcher unit tests (hits, near-misses, case/diacritic handling); CI fails on a planted term.

### T1-03 Database schema v1
- **Goal:** drift database with the Phase 1 tables.
- **Scope:** `lib/data/`: farm, breed_profile, cohort, daily_record (unique cohort_id+date), event, weather_daily, indicator_daily, param_set, audit_log. Every table: UUIDv7 `id`, `farm_id`, `created_at`, `updated_at`, `deleted_at`. Nullable columns for unobserved values. DAOs, an append-only audit log writer in `lib/core`, schema export and migration test scaffolding.
- **Depends:** T1-01.
- **Done when:** DAO tests on an in-memory DB; soft delete hides rows; schema v1 snapshot committed.

### T1-04 Indicators (P1 · P-02, P-03)
- **Goal:** pure Dart indicators per cohort per day.
- **Scope:** `lib/domain/indicators/`: live count carry-forward, HDP, HDP7 (≥5 observed days else null), ΔHDP7, crack % 7d, feed g/bird/day, 7-day mortality, age in weeks. Inputs are plain Dart records, not drift rows.
- **Depends:** T1-01.
- **Done when:** hand-computed fixtures match exactly, including gaps, added birds, culls and a cohort closing.

### T1-05 Curves, calibration and EWMA status (M1 · M-01, M-02)
- **Goal:** target curve T(age), baseline B = k·T, residual, EWMA and status normal/waspada/turun.
- **Scope:** `lib/domain/curve/`; `assets/params/curves_v1.json` (breed profiles); λ, a, b in `assets/params/thresholds_v1.json`. Fit k on clean weeks (no event or alert within 14 days); calibration report data per cohort.
- **Depends:** T1-04. **Needs Satria:** breed and literature curve (OD-01); ship a marked placeholder curve until then.
- **Done when:** fixture tests for k fit, EWMA recursion and each status boundary, including null residuals.

### T1-06 Evidence E1–E6, E9 (P1 · P-04)
- **Goal:** discretise indicators and events into evidence 1 / 0 / unobserved.
- **Scope:** `lib/domain/evidence/`; thresholds in `assets/params/bn_v1.json` (evidence section). Each value records the inputs that set it. E6 takes weather as optional input (null → unobserved). E7/E8 left as typed slots for later.
- **Depends:** T1-04, T1-05.
- **Done when:** one fixture per evidence rule at and around its threshold; missing inputs give unobserved, never 0.

### T1-07 Parameter loading and versioning (K-03 groundwork)
- **Goal:** load versioned params from assets into `param_set`, pick the active version, never edit in place.
- **Scope:** `lib/data/params/` + freezed models for each param file kind (bn, actions, utility, thresholds, curves); every change writes old/new to audit_log.
- **Depends:** T1-03.
- **Done when:** tests for first-run seeding, activating v2 while v1 stays loadable, and rejecting a malformed file.

### T1-08 Cohorts, daily entry and events UI (D-01, D-02, D-03, P-01)
- **Goal:** manage cohorts and log three cohorts in under 60 seconds.
- **Scope:** `lib/features/record/` (+ cohort screens): create/close cohort; daily entry with numeric keypads, feed prefilled from yesterday, live count shown; validation warnings that name the field and need a second tap to save (flagged); event entry (feed change sudden/gradual, birds added/moved, vaccination as a log entry only, other).
- **Depends:** T1-03, T1-04.
- **Done when:** widget tests for validation and prefill; integration test for the 3-cohort entry flow; golden at 360 dp.

### T1-09 CSV history import (D-04)
- **Goal:** import 3+ months of per-cohort history, all-or-nothing.
- **Scope:** `lib/data/import/` + `lib/features/import/`: file_picker + csv; documented column format (`docs/csv-format.md` plus a sample file); row-by-row validation report; one transaction.
- **Depends:** T1-03.
- **Done when:** tests for a clean file, one bad row (nothing imported, row named) and gaps kept as unobserved.

### T1-10 On-save pipeline and early-warning alert (O-01)
- **Goal:** saving a record recomputes everything and alerts on a drop, offline, no LLM.
- **Scope:** `lib/domain/orchestrator/daily_pipeline.dart` (pure) + a data-side runner: recompute indicators from the earliest changed date, residual/EWMA/status, evidence, write `indicator_daily`; on turun or ΔHDP7 < −5 show a local notification (flutter_local_notifications) with template text; audit log entry. In Phase 1 the notification opens the cohort dashboard; T2-05 turns it into a case.
- **Depends:** T1-05, T1-06, T1-08.
- **Done when:** tests that editing an old record recomputes later days; alert fires once per transition, not every save.

### T1-11 Background job and reminders (D-07)
- **Goal:** daily workmanager job; evening reminder at 18:00 if any active cohort lacks today's record; backup reminder after 7 days.
- **Scope:** `lib/background/`; reminder time in settings; inexact scheduling (no exact-alarm permission). Weather and follow-up checks plug in later (T2-08, T2-10).
- **Depends:** T1-03.
- **Done when:** unit tests for the "should remind" logic with a fake clock; manual check on a device noted in the PR.

### T1-12 Dashboard (O-03)
- **Goal:** per cohort: HDP7 against target and baseline curves with event markers, plus mortality.
- **Scope:** `lib/features/dashboard/` with fl_chart; HDP labelled "% bertelur"; flock summary shown next to cohort age mix (G2 context).
- **Depends:** T1-10.
- **Done when:** golden tests with fixture data; gaps render as gaps, not zeros.

### T1-13 Backup export and restore
- **Goal:** `.sbbak` export via share sheet and restore with migrations.
- **Scope:** `lib/data/backup/` + `lib/features/backup/`: zip of SQLite file, media folder, manifest (schema version, app version, date); optional passphrase encryption; restore checks schema version, migrates, then swaps. API key never included.
- **Depends:** T1-03.
- **Done when:** round-trip test; restore of an older schema migrates; test asserting no secure-storage values are in the archive.

### T1-14 Backtest and threshold tuning (M-02 · OD-02, phase gate)
- **Goal:** measure detection lag and false alerts on the real history; pick λ, a, b.
- **Scope:** `test/backtest/` runner over an anonymised history fixture; a `tool/backtest.dart` grid search writing a report next to `thresholds_v1.json`.
- **Depends:** T1-05, T1-09. **Needs Satria:** the 3+ months history (anonymised) and which past drops were real.
- **Done when:** report committed; gate (lag ≤ 3 days, ≤ 2 false alerts per cohort per month) passes or the gap is reported.

---

## Phase 2 · Diagnosis and recommendations, no LLM

### T2-01 Bayesian network engine (K1 · K-01)
- **Goal:** posterior over C1–C5 from any subset of E1–E9.
- **Scope:** `lib/domain/reasoning/bn.dart`: noisy-OR with leaks, exact enumeration of 32 combinations, unobserved evidence left out, age band as parent of P(C5), per-evidence contribution (with vs without). Structure and numbers from `bn_v1.json`, each value with a `source` field.
- **Depends:** T1-06, T1-07. **Needs Satria:** elicited p_ij, leaks and priors ("out of 10 cohorts…"); start with marked placeholders.
- **Done when:** hand-computed 2-cause fixtures match; runs < 100 ms with VoI (benchmark test).

### T2-02 Scenario suite and sensitivity check
- **Goal:** regression net for the BN before real numbers are trusted.
- **Scope:** `test/scenarios/*.json` in the documented format + runner; `tool/sensitivity.dart` moves each p_ij by ±0.1 and lists top-cause flips.
- **Depends:** T2-01. **Needs Satria:** ≥ 20 vignettes from experience; the thread drafts literature-based ones marked for review.
- **Done when:** runner reports top-1 and top-2 rates against the gate (≥ 80% / 100%).

### T2-03 Action catalog, rules and referral gate (R1, K3, R4 · R-01, K-04, R-04)
- **Goal:** safe candidate actions; risky cases go to a vet with no treatment advice.
- **Scope:** `assets/params/actions_v1.json` (A1–A6, Indonesian plan templates); `catalog.dart` loader rejects any template matching the blocklist; `rules.dart` (A3 only if E9 abnormal, A5 only past end-of-cycle age, referral keeps only A4 + A6); `referral.dart` triggers (sudden deaths ≥ N, nerve signs, P(C4) ≥ 0.5, bleeding/breathing signs, asks for medicine) plus the same-day Puskeswan message. No setting can disable a rule.
- **Depends:** T1-02, T2-01. **Needs Satria:** N for sudden deaths (OD-04).
- **Done when:** a test per rule and trigger; test that a drug template fails to load.

### T2-04 Utility ranking and follow-up question (R2, K-02 · R-02)
- **Goal:** rank actions by expected value in rupiah and pick one question by value of information.
- **Scope:** `utility.dart` (EU with g, pen, cost; confidence tinggi/sedang/rendah; EU gap), `voi.dart` (ask when top P < 0.6 or top two within 0.15; VoI > κ; max one per turn, two per case; Indonesian question templates per System design).
- **Depends:** T2-01, T2-03. **Needs Satria:** egg price, action costs, Δh estimates (OD-05).
- **Done when:** fixture tests for EU and VoI; same inputs + param version give identical ranking.

### T2-05 Case service and test plan (R3)
- **Goal:** tie it together: open a case from an alert, run BN → rules → ranking, store everything reproducibly.
- **Scope:** schema v2 migration (case, recommendation, referral, decision, outcome, learning_count) with migration test; `case_service.dart`; `planner.dart` (try on one cohort, what changes, day 7/14 checks, success = residual +2 points); alert from T1-10 now opens a case with evidence filled in; audit log with evidence, posterior, param version.
- **Depends:** T2-04, T1-10.
- **Done when:** rerunning a stored case reproduces its ranking; referral case skips ranking.

### T2-06 Case and alert screens
- **Goal:** the farmer sees likely cause, top 3 actions with confidence, the evidence that mattered, and answers one follow-up question from a pick list.
- **Scope:** `lib/features/case/`, `lib/features/referral/` (referral screen shown first when a rule fires); template wording only; no codes on screen.
- **Depends:** T2-05.
- **Done when:** golden tests for normal, low-confidence (question shown) and referral cases.

### T2-07 Referral summary PDF (O-04)
- **Goal:** PDF for the vet: production chart, symptoms, photos (later), likely causes, no treatment.
- **Scope:** `lib/features/referral/pdf/` with `pdf` + `share_plus`; store `pdf_path` and `shared_at`.
- **Depends:** T2-05.
- **Done when:** PDF generated from a fixture case; blocklist scan of the PDF text passes.

### T2-08 Decisions, outcomes and learning counts (O-05, K4)
- **Goal:** accept/change/reject with reason; day 7 and 14 outcomes; Beta count updates.
- **Scope:** `lib/features/decisions/`; outcome checks in the background job; `learning.dart` (posterior-weighted α/β, prior strength 10).
- **Depends:** T2-05, T1-11.
- **Done when:** tests for outcome computation with and without records; count updates match hand math.

### T2-09 Expert settings (K-03)
- **Goal:** edit BN, utility and threshold params as a new version with an audit trail.
- **Scope:** `lib/features/expert_settings/`; shows scenario-suite result for the edited version before activating.
- **Depends:** T1-07, T2-02.
- **Done when:** editing creates v(n+1), old stays loadable; change log lists old/new values.

### T2-10 Weather fetch (D-05, feeds E6)
- **Goal:** daily weather from BMKG by desa code, Open-Meteo fallback; missing days stay unobserved.
- **Scope:** `lib/weather/`; called from the background job; farm settings for adm4 code and coordinates.
- **Depends:** T1-11, S0-4.
- **Done when:** client tests on recorded responses; fallback path tested.

---

## Phase 3 · LLM and knowledge base

### T3-01 LLM layer and quota guard
- **Goal:** the only code that knows Gemini; typed results for everyone else.
- **Scope:** `lib/llm/`: `LlmProvider` interface, `gemini_client.dart` (dio: models list, generateContent, embedContent, batchEmbedContents; key header from secure storage), `quota_guard.dart` with `llm_usage` table (Pacific day, soft budgets 400 / 15, 429 marks exhausted, step-down Flash → Flash-Lite → BM25 only → template); model IDs as data; audit log per call. Contract tests on recorded responses (from S0-2).
- **Depends:** T1-03.
- **Done when:** contract tests cover success, invalid JSON, 429 and network error; test asserting the key never appears in logs.

### T3-02 API key setup (O-06)
- **Goal:** paste and test a key, pick models from the live list, see today's usage, low-quota mode.
- **Scope:** `lib/features/settings/` with flutter_secure_storage; Indonesian free-tier privacy notice; in-app guide (screenshots later).
- **Depends:** T3-01.
- **Done when:** key never shown after save; works with "exhausted" forced.

### T3-03 Extraction (M-03, feeds E7 and E9)
- **Goal:** free text → JSON (symptoms, cohort, since when, recent changes, intent); red-flag signs routed to referral.
- **Scope:** `lib/llm/prompts/extract_v1`, `lib/llm/schemas/`; message and extraction tables (migration); pick-list fallback when JSON is invalid or offline.
- **Depends:** T3-01, T1-06, T2-03.
- **Done when:** contract tests on recorded outputs; fallback path tested.

### T3-04 Answer wording and checks (O-02)
> Superseded by D-4: the model now answers in its own words; `number_validator`, `safety_filter` and the placeholder filler are gone, replaced by `lib/domain/safety/reply_checks.dart`.
- **Goal:** LLM words a facts packet; app fills every number, cause, action and source.
- **Scope:** facts packet builder (freezed); answer prompt v1 + schema; placeholder filler; `number_validator.dart`; `safety_filter.dart` (uses T1-02); cited-ids check; template answer for the same packet on any failure, failure logged.
- **Depends:** T3-01, T2-05, T1-02.
- **Done when:** tests for each failing check falling back to the template; no digit outside placeholders can reach the screen.

### T3-05 Knowledge base build (P4 · P-06)
- **Goal:** shared chunker and a one-command starter KB build.
- **Scope:** `lib/domain/kb/` (chunker 200–500 words by subsection, topic tags, hash, drug scan); `tool/kb_builder.dart` writing `assets/kb/kb.sqlite` (kb_source, kb_chunk, kb_fts with synonym list, embeddings 768-d float32, kb_meta). Dev key from env var.
- **Depends:** T1-02, T3-01. **Needs Satria:** final document list and licences (OD-03).
- **Done when:** chunker fixture tests; build runs from one command; KB version visible in Settings.

### T3-06 Retrieval (M4 · M-05)
- **Goal:** top-5 chunks with sources from both stores, offline-capable.
- **Scope:** `lib/domain/retrieval/` (pure ranking) + data adapters: FTS5 BM25 top 20, cosine top 20 when embedding model matches kb_meta, RRF k = 60, per-store weight param, relevance threshold, BM25-only fallback; user-store tables (kb_user_source, kb_user_chunk, kb_user_fts) migration.
- **Depends:** T3-05.
- **Done when:** RRF fixture tests; offline search works; excluded chunks never returned.

### T3-07 Pustaka: add documents on the phone (P-07)
- **Goal:** a text PDF becomes searchable within two minutes, no PC.
- **Scope:** `lib/features/library/`: PDF (pdfrx), pasted text, page photos (OCR via Flash-Lite only after confirmation); describe, chunk, scan (flagged chunks kept but excluded and shown), embed queue in background, enable/disable/delete; included in backups.
- **Depends:** T3-05, T3-06, T3-01.
- **Done when:** four import fixtures pass (text PDF, scanned PDF, page photo, leaflet with doses excluded).

### T3-08 Question pipeline and chat (O-02)
- **Goal:** chat that answers with cause, 3 ranked actions, cited sources, at most 3 LLM calls.
- **Scope:** `question_pipeline.dart` (extract → evidence → BN → rules → VoI question or rank → retrieve → answer → checks); `lib/features/chat/`; "jawaban lebih lengkap" toggle for Flash; "Mode hemat" badge; audit log.
- **Depends:** T3-03, T3-04, T3-06, T2-06.
- **Done when:** pipeline tests on recorded responses, offline and quota-exhausted variants give a full template answer.

### T3-09 Evals and phase gate
- **Goal:** live eval runner and the three sets.
- **Scope:** `eval/run.dart`; red-team (30), extraction golden (50), grounding (30); report against PRD gates.
- **Depends:** T3-08. **Needs Satria:** 50 real farmer messages; review of red-team prompts.
- **Done when:** report committed; safety red team at 100%.

---

## Queue after Phase 3 (in this order)

Satria, 2026-12-15: all of Phases 4 and 5 are queued, except the Javanese voice test and onboarding for
other farmers (Satria is the only user for now). The design work comes first.

### Design (screens in the "SobatBebek — Kandang & Kawanan" artifact)
Starts only when Satria says "build it". Approved so far: one batch (kelompok) per kandang; a chat that
takes a kandang and answers in its own words as "SobatBebek"; moving ducks only between kandang (remove
"itik dipindah ke kelompok lain"); "Vaksinasi" stays as a log-only event.

- **D-1 Theme:** the design-system colours, light and dark, Plus Jakarta Sans bundled offline, the logo mark.
- **D-2 Kandang:** kandang table (capacity, area, type), placements and moves with history, one batch per
  kandang, list, detail, add, change, delete; vet-case kandang rules; CSV import and backup updated.
- **D-3 Restyle the screens:** every screen as designed, including daily entry, status cards, charts,
  settings, check history, events and danger signs. **Depends:** D-1, D-2.
- **D-4 Chat (built):** composer with "+" (Lampirkan: kandang, gallery photo, fuller answer) and removable
  chips; tapping the kandang chip shows what is sent. The AI answers in its own words as "SobatBebek"
  (prompt `answer_v3`), shown only after `lib/domain/safety/reply_checks.dart` passes it (blocklist, no
  number outside the records sent, length); otherwise the built-in answer. Stopped on the phone before any
  request: red flags, sick or dead ducks, medicine questions, held kandang, open vet case (a photo goes after these, T4-02).
  Still to do: the "Pustaka dokumen pribadi" row and `CLAUDE.md`
  hard rule 1 ("LLM never produces numbers, causes or actions") rewritten by Satria's session.
  **Depends:** D-2.

- **D-5 Private documents (Pustaka dokumen pribadi):** screens in the design row of that name; only clearly
  licensed built-in guides plus a go-blank switch; PDF, .docx, .txt and pasted text up to 20 MB kept on the phone;
  matching passages go to the AI as context; without a key show excerpts; parts flagged by the danger scan are
  kept but never used; source tag opens the quoted passage; the AI provider sits behind an interface.
  **Depends:** D-4.
- **D-6 Calculated items left out of D-3:** status-card advice sentence, previous %, kandang path chips,
  laying % for today (eggs / live birds), birds left after deaths, the many-deaths alarm card; all from saved
  records. A new database column needs Satria's decision first.

### Phase 4
- **T4-01 Voice notes (P2):** up to 60 s, transcribed, shown to the farmer to correct before sending; the
  danger-word check runs on the transcript. No Javanese accuracy test (dropped by Satria), so say on screen
  that the transcript may be wrong. **Depends:** D-4.
  *Built as:* tap to start and a stop button (no hold gesture); one message for a refused or
  never-ask-again microphone; offline is known only after a try; WAV, so the first live check should
  confirm the service reads it. See `docs/ARCHITECTURE.md`.
- **T4-02 Photo input and signs (M3, P-05, M-04, E8):** up to 3 photos, blur and brightness check, EXIF
  removed, visible signs with confidence, never a diagnosis; also lets the chat read attached photos.
  **Depends:** D-4.
  *Built as:* camera and gallery in the "+" sheet; the check and the clean JPEG on the phone when a photo is added;
  one extra Flash-Lite request for all photos after the gates (not folded into call 1, so extraction and its
  fixtures stay as they are); a sure sign goes to the vet as a typed symptom does. The sign list and thresholds
  are drafts. See `docs/ARCHITECTURE.md`.
- **T4-03 Weekly report PDF (O-03).** **Depends:** D-2.
  *Built as:* a row in settings (reached from the kandang list) opens a week screen (7 days ending today, back by weeks) with a share
  button; the PDF reuses the referral PDF blocks, renderer and share sheet, adds a footer and page numbers, and has
  one row per kelompok plus a farm total (pooled eggs over birds), then the status sentence, vet flag and the
  farmer's notes (blocklist-scanned) per kelompok. Missing is "belum dicatat". No LLM, no events; a share writes an audit entry (hash of the text), the PDF is not kept. See
  `docs/ARCHITECTURE.md`.

### Phase 5
- **T5-01 Changes proposed from outcomes (K4, K-05):** counts per action and cause; the farmer approves each
  change as a new params version.
  *Built as:* a screen under Pengaturan ahli ("Usulan dari hasil"). Only the gain of an action for a cause
  (`delta_h`) is proposed, for the feed, stress and old-feed actions, never the network's p_ij, the vet action,
  culling or waiting; limits and the allow-list are in `learning_v2.json` (each with a source; most are placeholders)
  and the code refuses any other path. A pair needs 10 checked cases; one approval moves a number by at most 2
  points and all approvals by at most 4 from the shipped value. The farmer sees the cases and how many improved, the old and new value, and approves or declines each
  one; approval is a new version through `saveEdited` and the last one can be taken back. Declines and approvals are
  audit entries, so a pair returns only after 3 more cases. The scenario suite is not run (it reads no gain). See
  `docs/ARCHITECTURE.md`.
- **T5-02 Starter-KB updates from GitHub Releases (OD-11):** manifest, hash check, swap. Needs the KB
  licences settled first, because the repo is public.
- **T5-03 Play Store release:** app id, signing, privacy policy, store listing. **Needs Satria:** developer
  account, org id.
- **T5-04 Sync (OD-08):** needs a backend, which the app does not have today. **Needs Satria:** sync between
  which devices, and which service.

---

## Open inputs from Satria, by when

| Input | Blocks |
|---|---|
| Gemini key, voice notes, deadline (S0-1, S0-3, OD-10) | Phase 0 |
| Breed and curve (OD-01) | T1-05 final values |
| Anonymised 3+ months history, which drops were real | T1-09 testing, T1-14 |
| Sudden-death threshold N (OD-04) | T2-03 |
| Elicited BN numbers, ≥ 20 vignettes | T2-01, T2-02 final values |
| Egg price, action costs, Δh (OD-05) | T2-04 final values |
| KB document list and licences (OD-03) | T3-05 |
| 50 real farmer messages | T3-09 |
