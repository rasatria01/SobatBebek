// P1 CSV history import (D-04): one file into one cohort, all or nothing.
// Rows are checked against the cohort as typed entries are; a day that already
// has a record rejects the file, so nothing is ever overwritten.
import '../../domain/indicators/entry_checks.dart';
import '../record_store.dart';
import 'history_csv.dart';

/// A row that can be imported but should be looked at first.
typedef RowWarning = ({
  HistoryRow row,
  int liveStart,
  List<EntryWarning> found,
});

typedef ImportReport = ({
  List<HistoryRow> rows, // oldest first
  List<ImportIssue> errors, // by row; any of them rejects the whole file
  List<RowWarning> warnings,
  int skipped,
});

/// The report of a file that could not be read at all.
ImportReport rejectedFile(ImportProblem problem) => (
  rows: const [],
  errors: [importIssue(problem)],
  warnings: const [],
  skipped: 0,
);

Map<DateTime, DayValues> _days(List<HistoryRow> rows) => {
  for (final r in rows) r.date: r.values,
};

/// Reads [bytes] and reports on every row. Writes nothing. [shift] moves every
/// date, for the example data of a test build.
Future<ImportReport> checkHistory(
  RecordStore store,
  String cohortId,
  List<int> bytes, {
  Duration shift = Duration.zero,
}) async {
  final parsed = parseHistoryCsv(bytes);
  final rows = [
    for (final r in parsed.rows)
      (row: r.row, date: r.date.add(shift), values: r.values),
  ]..sort((a, b) => a.date.compareTo(b.date));
  final check = await store.checkDays(cohortId, _days(rows));
  ImportIssue on(ImportProblem problem, HistoryRow r) =>
      importIssue(problem, row: r.row, date: r.date);
  final errors = [
    ...parsed.errors,
    for (final r in rows)
      if (check.outside.contains(r.date))
        on(ImportProblem.outsideLife, r)
      else if (check.taken.contains(r.date))
        on(ImportProblem.dayTaken, r),
  ]..sort((a, b) => (a.row ?? 0).compareTo(b.row ?? 0));
  return (
    rows: rows,
    errors: errors,
    warnings: [
      for (final r in rows)
        if (check.warnings[r.date] case final w?)
          (row: r, liveStart: w.liveStart, found: w.warnings),
    ],
    skipped: parsed.skipped,
  );
}

/// Writes the rows of a report without errors, in one transaction.
Future<void> importHistory(
  RecordStore store,
  String cohortId,
  ImportReport report,
) async {
  if (report.errors.isNotEmpty) throw StateError('the file was rejected');
  return store.addDays(cohortId, _days(report.rows));
}
