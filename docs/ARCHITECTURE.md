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
| `lib/domain/curve`, `reasoning` | Laying curve and early warning; causes, rules, ranking, referral |
| `lib/domain/kb`, `retrieval` | Document chunking and search |
| `lib/domain/orchestrator`, `safety` | Daily, case and question pipelines; the drug blocklist |
| `lib/data` | Drift database, DAOs, services that run the pipelines, backup, import |
| `lib/llm` | The only code that knows the model providers; output checks and quota |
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
