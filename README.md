# SobatBebek

Asisten rekomendasi itik petelur (Flutter, Android). See `CLAUDE.md` for rules and layout, `docs/TASKS.md` for the plan.

```
flutter pub get
flutter test
flutter run
```

## Test build with example data

Put CSV histories (`docs/csv-format.md`, one cohort per file) and optionally a matching breed
profile `curve.json` in `assets/demo/` (never committed), then:

```
flutter build apk --release --dart-define=SOBATBEBEK_DEMO=true
```

On a database without cohorts the app creates them, with the newest day moved to yesterday.
