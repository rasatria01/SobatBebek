# CSV history format (D-04)

One file holds the daily history of **one cohort**. The cohort is chosen in the app (cohort screen,
"Impor riwayat (CSV)"), so the file has no cohort column. The cohort must be open, and its arrival
date and starting bird count must be set to match the start of the history.

Example: [`sample-history.csv`](sample-history.csv) (made-up data for a cohort of 100 birds that
arrived on 1 December 2025).

## Columns

The first row holds the column titles, in any order. Capital letters do not matter and a space
counts as `_`. Only `tanggal` is required; a column that is left out is unobserved on every day.
Any other title rejects the file.

| Title | Meaning | Accepted values |
|---|---|---|
| `tanggal` | Date of the record | `31/01/2026`, `31-01-2026`, `1/2/2026` (day first) or `2026-01-31` |
| `telur_utuh` | Whole eggs | whole number |
| `telur_retak` | Cracked eggs | whole number |
| `pakan_kg` | Total feed, kg | `16`, `16,5`, `16.25` |
| `mati` | Birds died | whole number |
| `afkir` | Birds culled or moved out | whole number |
| `masuk` | Birds added | whole number |
| `catatan` | Note | text, one line |

- Whole numbers have 1 to 6 digits and no thousands separator (`1250`, not `1.250`).
- Feed has at most 2 decimals, so that `1.250` or `1,250` cannot be read as thousands.
- Two-digit years, month names, times after the date, `-` and other placeholders are rejected.
- Month-first dates (`01/31/2026`) are not supported. All slash and dash dates are read day first.

## Missing data

- An empty cell is **unobserved**. It is never read as 0. Write `0` only when the count was zero.
- A day without a row stays without a record. Nothing is filled in.
- A row with no value besides the date is left out, and the app says how many were.
- A row that is entirely empty is ignored.

## File

- UTF-8, with or without a byte order mark ("CSV UTF-8" in a spreadsheet app).
- Columns separated by `;` or `,`. The title row decides: if it contains `;`, that is the separator.
- In a comma-separated file a decimal comma must be quoted (`"16,5"`).
- CRLF or LF line endings. No line breaks inside a cell.
- A row may not have more cells than the title row, not even empty ones.
- In a comma-separated file every row must have exactly as many cells as the title row. In a
  semicolon-separated file, trailing empty cells may be left out. Entirely empty rows are ignored in
  both.
- Columns without a title are allowed only if they are empty in every row.
- At most 1 MB.

## What the import does

- All or nothing. Every problem is listed with its spreadsheet row number (the title row is row 1);
  if there is any, nothing is saved.
- A date may appear once in the file, between the cohort's arrival date and today.
- **A day that already has a record is never overwritten or merged.** It rejects the file, also when
  the record holds only the birds written by an "itik masuk" or "itik dipindah" event. Remove that
  row from the file and, if needed, edit the day in the app. Importing the same file twice is
  therefore rejected too.
- The same warnings as in daily entry are shown per row (more eggs, deaths or culls than live
  birds; feed per bird outside the usual band). They do not block: the farmer confirms with
  "Tetap impor" and the days are saved flagged.
- `mati`, `afkir` and `masuk` go into the bird ledger of the day, like typed values. No events are
  created, so do not log an event for birds that the file already counts.
