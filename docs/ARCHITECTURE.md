# Architecture

SobatBebek is a Flutter app (Android first) with no backend: records live in SQLite on the phone.
The rules every change must keep are in `CLAUDE.md`; the plan is in `docs/TASKS.md`.

## Layers

Screens (`features`) call Riverpod controllers and services, which use `data` to store and `domain`
to decide. `domain` is pure Dart: no Flutter, drift, dio or LLM imports.

| Folder | What lives there |
| --- | --- |
| `lib/app` | App widget, routes, theme and logo mark, shared widgets (`widgets/`), notifications |
| `lib/core` | Clock, UUIDv7 ids, logger, result type, audit log |
| `lib/domain/cage` | Who may live in which kandang, its state and its history |
| `lib/domain/indicators`, `evidence` | Daily indicators; abnormal, normal or unknown signs |
| `lib/domain/curve`, `reasoning` | Laying curve and early warning; causes, rules, ranking, referral, learning and proposed changes |
| `lib/domain/kb`, `retrieval` | Document chunking and search |
| `lib/domain/voice` | Voice note limits and transcript cleaning |
| `lib/domain/report` | The weekly report: one week of figures per kelompok and for the farm |
| `lib/domain/photo` | Photo limits and sign list, the blur, brightness and EXIF check, what a photo showed |
| `lib/domain/orchestrator`, `safety` | Daily, case and question pipelines; the drug blocklist |
| `lib/data` | Drift database, DAOs, services that run the pipelines, backup, import |
| `lib/llm` | The only code that knows the model providers; prompts, schemas and quota (reply checks are in `lib/domain/safety`) |
| `lib/weather`, `lib/background` | Weather clients; the daily job and reminders |
| `lib/features/*` | Screens and their controllers, one folder per feature |

Most files in `lib/domain`, `lib/data` and `lib/features` start with a comment naming their
component code (P1, M1, K1, R2, …) and purpose; new ones should.
Tests carry the same code in their names. The codes never appear on screen.

## Kandang (coops)

`lib/features/cage` (screens), `lib/data/cage_store.dart` (all reads and writes),
`lib/domain/cage` (rules). Tables: `kandang`, `placement` (a batch's birds in a kandang, live rows
only) and `kandang_move` (history, never edited).

- A kandang holds at most one batch: a unique index on `placement.cage_id` plus `targetBlock`.
- A batch may be spread over several kandang. Daily records stay per batch, so a kandang has a live
  count only when its batch lives in that one alone; otherwise it shows what was put in it.
- Placing and moving never change a bird count. A move also adds a `kandang_move` event, which marks
  the batch's log and charts. Like any event it is a disturbance: calibration (M1) leaves out the
  weeks around it, as it did for the old move between batches. A first placement adds none.
- `kandang_move` rows are append-only (triggers in `lib/data/append_only.drift`).
- A kandang takes no move dated before another batch left it.
- After a move, a batch left in one kandang shows all its live birds there; birds added to a batch
  in several kandang are in none of them. A full kandang is warned about, adding is not refused.
  A batch with an open vet case takes no added birds.
- A batch with an open vet case may be moved or separated (the warning is shown), but no birds are
  added to a kandang it is already in.
- Only an empty kandang is deleted, softly. Closing a batch empties its kandang.
- Batches made before schema v9 have no kandang until the farmer places them; so does anything from
  CSV import or the demo data. Everything else works for them.

## Chat and the AI answer (O-02, D-4)

Order, in `lib/domain/orchestrator/question_pipeline.dart`: (1) on the phone, before any request:
`lib/domain/safety/send_gate.dart` (red flags, sick or dead ducks, treatment or blocked wording), then
`held` and the open vet case of the attached, named or only batch; (2) the photos, if any (M3, below), then extraction
(call 1); (3) the gate again, records, case, retrieval (call 2, optional); (4) answer (call 3,
`answer_v3`). A general question (no kandang attached) sends the question and guide passages only.
With a kandang, `RecordsPacket` is sent: batch name, age, live count, 14 days (blank stays null) and the
app's check result; farm name and location never. The "what is sent" sheet and the request are made from
that one object (`lib/features/chat/records_reader.dart`). The reply is shown as plain text only if
`lib/domain/safety/reply_checks.dart` passes it (limits in `assets/params/answer_v3.json`); otherwise
the built-in answer. Every answer writes an `audit_log` entry with the path and the reason.

## Voice notes (P2, T4-01)

`lib/features/chat/voice` (controller, bar, recorder, temp folder), `lib/domain/voice/voice_rules.dart`
(limits, transcript cleaning), `lib/llm/prompts/transcribe_v1.dart` and `LlmProvider.transcribeAudio`,
limits in `assets/params/transcribe_v1.json`.

- The mic button sits beside send. A tap starts (60 s at most, shown with a timer; stop and cancel
  buttons); there is no hold gesture. Before the first microphone permission the farmer reads where
  the recording goes. The `record` package is the only code that touches the microphone, behind
  `VoiceRecorder`; permission is its own `hasPermission`, so "denied" and "never ask again" are one
  message pointing to the phone's settings.
- **What leaves the phone:** the recording (16 kHz mono WAV, about 1.9 MB for 60 s) goes inline in one
  `generateContent` request to the Flash-Lite model of `llm_v*.json`, with the farmer's key in the header
  and under the same quota guard (one request at most, no fallback to another model). The audio cannot be
  screened before it is sent; the privacy text (`aiPrivacyBody`) and the first-use dialog say so.
- **Not stored:** the file lives in `voice_notes/` of the temporary folder, is deleted once read for the
  request, on cancel or error and on leaving the chat, and `main.dart` sweeps the folder at start. The audio
  is never in the database or a backup. The words are stored only if the farmer sends them: then they are
  the farmer's message, like typed text. The guard's `llm_send` and `llm_call` audit entries (`refId` one id
  per recording) keep only hashes.
- **Ending:** a recording stops, is deleted and a notice shows when the app leaves the foreground
  (`WidgetsBindingObserver`) or the recorder reports a stop or pause nobody asked for (a call, another app
  on the microphone). Cancel also works while waiting for the words; the request already out is not
  recalled and its late answer is dropped.
- **Held kandang:** with a held or not-yet-known kandang attached, the mic is off and `start` refuses
  (R4). Words the blocklist refuses, or that hide behind lookalike letters, are not put in the box. A
  transcript stopped at the gate says the recording did go to the service (`voiceNotSent`).
- **The transcript is untrusted:** it is cleaned (`cleanTranscript`: control and invisible marks, one line,
  at most `maxMessageRunes`, noise or fewer than two letters is "try again") and appended to the text box.
  The farmer reads and corrects it, with a line that it may be wrong. Sending runs the normal path, so danger
  words, drug questions and held kandang stop on the phone before any question is sent.
- **Unavailable:** no key or an exhausted Flash-Lite budget is told at the tap, before recording. Offline
  is only known after a try, so the recording is lost with a message; typing always works.

## Photos and visible signs (M3, P-05, M-04, E8, T4-02)

`lib/domain/photo` (rules, check, signs), `lib/features/chat/photo` (source, controller, words, reply),
`lib/data/photo_service.dart`, `lib/llm/prompts/photo_v1.dart` and `schemas/photo_v1.dart`,
`LlmProvider.readPhotos`; limits and the sign list in `assets/params/photo_v1.json`.

- **Attaching:** "+" offers camera and gallery (`image_picker`, behind `PhotoSource`), up to three photos. Camera
  needs no CAMERA permission in the manifest: the phone's camera app takes the picture. A refusal is one message.
  Before the first photo the farmer reads where photos go and to keep people out of the frame; a line under the
  chips says it again. With no key or no calls left the tap says why; offline is known only after the send, and
  then the photo is reported "not read" while the words are still answered. A held kandang (or one not yet known
  clear) turns the entries off (R4), and the pipeline gates again before anything is sent.
- **The check, on the phone, when the photo is added:** `checkPhoto` reads the format and size from the header first (only JPEG, PNG and WebP, at most `max_pixels`; a larger claim is refused undecoded), decodes frame 0 only (a big JPEG at a reduced scale), shrinks it, turns it upright, and measures
  blur (variance of the Laplacian) and brightness (mean grey) on a 256 px grey copy (levels normalised, so 16-bit pictures read like 8-bit ones), so the thresholds do not
  depend on the camera. A blurry, dark, washed-out, too small or unreadable (such as HEIC) photo is refused with
  a request to take it again. What passes is a new JPEG: at most 1024 px on the long side, with EXIF (GPS
  included), colour profile and text chunks removed (`image` copies EXIF when resizing, so it is cleared on the
  result). The thresholds are starting values, not measured (see `photo_v1.json`).
- **Not stored:** photos live in memory in `photoProvider` (autoDispose), the picker's cache copy is deleted at
  once, the photos are dropped from the service and the image cache once read or sent, and nothing of a photo is written to the database, a backup, a log or a file. The message table holds the
  words only; the audit entries of the request hold hashes. If Android kills the app while the camera is open, the
  picker's copy is dropped through `retrieveLostData` when the chat opens, and the picker is asked for at most twice `max_side` and its leftovers (the original beside a resized copy, `scaled_` copies, UUID-named images and image-only folders) are swept from the cache folder after each pick and at start (`clearPhotoCopies`). Camera and gallery copies are written only to that cache folder (the plugin's file provider path); nothing else there is touched.
- **The request:** one `generateContent` call of the Flash-Lite model with the farmer's key, all photos inline, under
  the quota guard; the question budget is raised from 3 to 4 only when photos are attached. It is asked only after
  the gates (with words, after their reading, red flags and named batch have been judged), because a photo cannot be screened before it is sent. The reply is JSON `{tanda: [{kode, yakin}]}`
  against the fixed list; an entry not on the list or with no usable confidence is dropped alone, a repeated sign
  keeps the higher confidence, and there is no free-text field (any other field is ignored, never shown). The photo
  is data: the instruction says text inside it is not an instruction.
- **What the signs do:** a sign at 0.7 or more is evidence E8 (`computeEvidence`, inputs are codes and confidences
  only; with none, E8 is unobserved, never normal) and, like a typed symptom, takes the question to the case and the
  vet message. A sign of the list that names a red flag (neck, cannot stand, blood, open-beak breathing, several
  dead birds) goes to the referral gate at any confidence, as typed words do. Below 0.7 a sign is shown under
  "Belum pasti" and used for nothing. The farmer sees the list wording from the ARB, never the model's words, with
  a line that health cannot be judged from a photo. A photo alone (no words) is read and keeps no message; with a sure
  sign it goes the same way as a typed symptom, kandang attached or not, otherwise only the signs are shown.
- **Gaps:** E8 links only to the illness cause in `bn_v2.json` and its numbers are placeholders, so the list holds
  only signs of a sick duck (feed or eggshell signs wait for E8 links to the other causes); the sign list and the
  thresholds are drafts to be checked with a vet and real photos; the "send a photo of droppings" follow-up
  (VOI) is not wired; the referral PDF has no photos, as none are kept; not yet tried with a key.

## Weekly report PDF (O-03, T4-03)

- **Flow:** settings row "Laporan mingguan (PDF)" (next to backup; the dashboard is left alone, as its golden images cannot be remade here) -> `/report` shows the 7 days ending today (arrows go back by
  weeks, never past today) and a share button. No LLM and no network; the PDF is made anew on every share, nothing is
  stored; a share that was not dismissed writes one `weekly_report_share` audit entry (the hash of the text, as the
  referral does), because the status sentence is advice of a kind.
- **Layers:** `lib/domain/report/weekly_report.dart` is pure: from the records it recomputes the indicators
  (`computeIndicators`), then per kelompok birds at start and end, deaths, eggs, hdp7 and the week before, mean daily
  laying %, feed per bird, and a farm total that pools eggs and birds (`flockHdp` with a 7-day window), never a mean of
  percentages. A missing value is null and written "belum dicatat"; a sum or mean covers the days that have the value.
  `features/report/weekly_report_loader.dart` reads the database, the status of the last day and the same status
  sentence as the status card (`statusAdviceText`); `weekly_report_document.dart` turns the report into `PdfBlock`s.
- **One PDF stack:** the blocks (`referral/pdf/pdf_blocks.dart`) and the renderer `blocksPdf` are shared with the
  referral summary; the report adds a page footer (record summary, not a diagnosis, page x/y) and a higher page limit
  for many kelompok. The built-in Helvetica draws Latin-1 only, so names and notes lose other characters.
- **Safety:** all text of the document, including farmer notes (cut at 300 characters), is scanned with the drug
  blocklist; a note or name that matches is left out (notes: counted) and a document that still matches is not made.
  Events are not listed, so nothing of a vaccination or other event detail can reach the PDF.
- **Decisions and gaps:** one row per kelompok, not per kandang (indicators exist per kelompok); kandang names, the vet
  flag and the status advice are read only for a week that ends today (older weeks would show what is true now), and the
  status of an older week is the stored one of its last day; the "Turun" cause sentence needs the current case, so an
  older week shows none; no kandang or event details; layout checked in tests by text and page count, not by eye.

## Changes proposed from outcomes (K4, K-05, T5-01)

`lib/domain/reasoning/proposals.dart` (rules), `proposal_params.dart` (limits and the safety list),
`lib/data/proposal_service.dart` (reads, approve, decline, revert), `lib/features/expert_settings/proposals_*`
(screen), limits in `assets/params/learning_v2.json`. Settings > Pengaturan ahli > "Usulan dari hasil". No LLM, no
network; every number comes from the stored outcomes.

- **What is proposed:** only the gain of an action for a cause, `delta_h.<action>.<cause>` of the utility file, from
  the Beta counts of K4 (inverse of `priorCounts`: `target = even_odds * m / (1 - m)`, `m` the chance after the
  farm's shown cases on top of the shipped value, so the numbers on screen are the evidence). The network's links (p_ij) are not proposed: the counts say how often
  an action helped, not how a sign follows a cause, so they cannot inform them. The K1 scenario suite reads no
  gain, so it is not run (the screen's own text says the cause estimate and the vet rules do not change).
- **When:** a pair needs `min_cases` (10, per pair) checked cases in which the cause had at least `likely_from`
  (0.5) at the decision; the target must differ from the value in use by `min_change_points` (1). One approval moves
  a number by at most `max_step_points` (2) and the screen says when the counts point further. Cases are the
  outcomes K4 counted (`DecisionService.countedOutcomes`, same eligibility as the counts: plan accepted as offered,
  result known, not overlapping another plan, cohort not sent to the vet, also since). A gain also never moves more than `max_total_points` (4) from its shipped value over all approvals; at that limit the card says so and offers nothing. Approve and decline need the very proposal shown (cases and recovered included), revert the approval shown, and the screen runs one write at a time.
- **Safety list:** `tunable` in the file names the paths that may be proposed (feed, stress and old-feed gains).
  Code refuses, whatever a file says, any path that is not `delta_h.a1..a3.c1|c2|c3|c5` (no A4, A5, A6 or C4), and any path the expert
  settings do not allow editing. No red-flag, referral, sudden-death, blocklist, prompt or model value is reachable.
  A5 and A6 gains are left out on purpose.
- **Approving:** `ParamStore.saveEdited` stores a new utility version (`base:n` note, number above 1000) with the
  farmer's other edits kept; the version before stays stored and loadable. The proposal is recomputed under the
  write and refused if the counts changed. Nothing is written before the tap.
- **Review state:** `audit_log` entries `proposal_approve`, `proposal_decline`, `proposal_revert`: `ref_id` the path,
  `param_version` `n:<cases>` (and `;utility:<from>><to>`), payload hashed, no farm text. A pair that was approved,
  declined or taken back is shown again only after `reshow_after_cases` (3) more cases. Revert makes the version
  before the last approval active again (offered only while that approval is still the version in use).

## Private documents (P-07, T3-07, D-5)

Hardening (D-5): the import scan also reads every `readings()` of a text and matches longer terms loosely, so letters broken by spaces, marks, digits or drawn out are caught; a .docx is read by its zip headers with a hard output cap, with one-pass scans, and planning and reading run on a worker isolate; after a rename or delete the FTS5 index is merged (`optimize`) and `secure_delete` is on, so no word of a deleted document stays in the file or a backup.

Screens in `lib/features/library`: the list and the guides switch (`library_screen.dart`), "Tambah
dokumen" (`add_sheet.dart`: a file, or pasted text), the import form (`add_document_screen.dart`), one
document (`document_screen.dart`: held parts, rename, switch off, delete) and the shipped guides
(`builtin_screen.dart`). A source chip under a chat answer opens the quoted passage
(`lib/features/chat/sources.dart`) with a way to the document.

- **Files:** PDF (pdfrx), .docx and .txt, each up to 20 MB (`library_v2.json`). `.docx` text comes from
  `word/document.xml` in the zip with `archive` and plain pattern matching, no XML parser, so no entity or
  external reference is followed (`lib/domain/kb/file_text.dart`). Text is cleaned, split and scanned by the
  same code as the shipped guides (`planDocument`). A part the drug scan hits is stored,
  `excluded_from_answers`, never searched, embedded, sent or shown.
- **What leaves the phone, with a key:** at import the title and text of every part of an enabled document go
  once to the embedding model (queue in `LibraryStore.embedPending`, also run by the daily job); with a
  question, the matching parts go to the answer model as context. Without a key nothing is sent and the
  matching parts are shown. The privacy text on Library, LibraryEmpty and the import form says both. The
  provider stays behind `LlmProvider` (`lib/llm/llm_provider.dart`), which the import queue and the chat use.
- **Untrusted text:** document text is data for search and quotes. It is never put in the instructions of a
  prompt; the passages reach the model as quoted sources (D-4 handling).
- **Switches:** a document's `enabled` (a switched-off one is never searched or embedded) and the farm's
  `use_builtin_kb` (schema v10; off, the shipped file is not searched and the library starts blank).
- **Shipped guides:** `tool/kb_builder.dart` builds in only sources whose front matter says
  `licence_cleared: yes`; `--include-uncleared` writes to `build/kb-uncleared.sqlite`, never to assets. The file stays
  git-ignored.
- **Not stored:** page numbers, and which answers cited a document, so parts are "Bagian N" and a chip says
  "dokumen sudah dihapus" only while the answer is open. 

## Parameters and strings

- **Parameters** (thresholds, weights, curves, model IDs): versioned JSON in `assets/params/`, with
  the version in the file name; edits made on the phone are new rows in `param_set`
  (`lib/data/params`). Model prompts and answer shapes are in `lib/llm/prompts` and `schemas`.
- **Strings:** Indonesian, in `lib/l10n/app_id.arb`. `flutter pub get` (or `flutter gen-l10n`)
  generates the Dart next to it, which is not committed.
- **Look:** colours, type and shapes in `lib/app/theme.dart`, copied from the design system. Widgets
  read them from `Theme.of(context)`. The font and its licence are in `assets/fonts/`.

## Run

```
flutter pub get
dart run build_runner build      # drift, freezed and riverpod code
flutter run
dart run tool/kb_builder.dart    # starter knowledge base, needs tool/kb_builder/sources
```

A schema change bumps `schemaVersion` in `lib/data/database.dart`; follow the comment there for the
migration and `drift_schemas/`.

## Test

The first four are what CI runs (`.github/workflows/ci.yml`):

```
dart format --output=none --set-exit-if-changed .
flutter analyze
dart run tool/check_blocklist.dart
flutter test
flutter test eval/run_test.dart  # evals, by hand; see the file's header for live mode
```

Golden images are kept per operating system in `test/golden/goldens/`. After an intended visual
change run `flutter test --update-goldens test/golden`; take the Linux images from the
`golden-failures` artifact of a CI run.
