# SobatBebek — Asisten Rekomendasi Itik Petelur

Flutter app (Android first), no backend. Helps one duck-egg farmer find why
a cohort's HDP dropped and what to try first. Spec: "SobatBebek — PRD and System
Design" (PRD, System design, Build guidelines tabs).

## Hard rules (never break)
- The LLM never produces numbers, causes or actions. Numbers come from
  lib/domain; the LLM only extracts to JSON and words a facts packet using
  placeholders like {{n:hdp7}} and {{A3}}.
- No drug, dose, antibiotic or vaccine content anywhere, including tests and
  fixtures. Red-flag cases go to the referral gate (R4).
- Farmer-added documents go through the same drug scan at import; flagged
  chunks are stored but excluded_from_answers.
- Core features must work offline with no API key.
- Missing data is null, never 0 and never imputed.
- lib/domain is pure Dart: no flutter, drift, dio or llm imports.
- Parameters (thresholds, priors, noisy-OR weights, utilities, curves,
  prompts, model IDs) are versioned data in assets/params or param_set.
- Every table row has farm_id, a UUIDv7 id, updated_at, deleted_at.
- API keys live only in flutter_secure_storage; never log or export them.
- UI text is Indonesian, in lib/l10n/app_id.arb. No codes (E1, C2) on screen.

## Layout
lib/domain/{indicators,evidence,curve,reasoning,retrieval,orchestrator}
lib/llm (only place that knows Gemini/Groq), lib/data (drift),
lib/features/* (screens + Riverpod controllers), tool/kb_builder (Dart CLI, reuses lib/domain/kb).

## Commands
- flutter test                 # unit, scenarios, backtest, llm_contract, golden
- dart run build_runner build  # drift, freezed, riverpod codegen
- dart run tool/kb_builder.dart   # rebuild the starter assets/kb/kb.sqlite
- flutter test eval/run_test.dart  # evals; --dart-define=EVAL_MODE=live needs SOBATBEBEK_DEV_GEMINI_KEY

## Before finishing a task
- Code, writing and architecture stay clean and easy to hand off to a human developer.
- Tests added or updated, all green; scenario suite and backtest pass.
- New strings in ARB; audit_log written if the feature gives advice.
- Checked offline and with the quota guard forced to exhausted.
- Component code (P1, M1, K1, R2…) in file header and test names.
