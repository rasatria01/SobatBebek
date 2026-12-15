# Architecture

SobatBebek is a Flutter app (Android first) with no backend: records live in SQLite on the phone.
The rules every change must keep are in `CLAUDE.md`; the plan is in `docs/TASKS.md`.

## Layers

Screens (`features`) call Riverpod controllers and services, which use `data` to store and `domain`
to decide. `domain` is pure Dart: no Flutter, drift, dio or LLM imports.

| Folder | What lives there |
| --- | --- |
| `lib/app` | App widget, routes, theme and logo mark, notifications |
| `lib/core` | Clock, UUIDv7 ids, logger, result type, audit log |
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
