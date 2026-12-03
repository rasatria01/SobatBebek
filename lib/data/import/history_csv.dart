// P1 CSV history import (D-04): reads the file format of docs/csv-format.md.
// Anything that could be read two ways is an error on a named row. An empty
// cell is null (unobserved), never 0.
import 'dart:convert';

import 'package:csv/csv.dart';

import '../record_store.dart';

const maxCsvBytes = 1024 * 1024; // years of daily rows

const _dateColumn = 'tanggal';
const _countColumns = ['telur_utuh', 'telur_retak', 'mati', 'afkir', 'masuk'];
const _feedColumn = 'pakan_kg';
const _noteColumn = 'catatan';
const _valueColumns = [..._countColumns, _feedColumn, _noteColumn];

enum ImportProblem {
  tooBig,
  notText,
  noRows,
  noDateColumn,
  unknownColumn,
  repeatedColumn,
  extraCells,
  missingCells,
  untitled,
  lineBreak,
  badDate,
  badCount,
  badFeed,
  repeatedDate,
  outsideLife,
  dayTaken,
}

/// Why the file is rejected. [row] is the spreadsheet row (the titles are row
/// 1), null when the whole file is at fault. [value] is the text as typed, [date]
/// the day a readable date is rejected for, [other] the earlier row of a
/// repeated one.
typedef ImportIssue = ({
  ImportProblem problem,
  int? row,
  String? column,
  String? value,
  DateTime? date,
  int? other,
});

typedef HistoryRow = ({int row, DateTime date, DayValues values});

/// [skipped] counts the rows left out for holding no value besides a date.
typedef ParsedHistory = ({
  List<HistoryRow> rows,
  List<ImportIssue> errors,
  int skipped,
});

ImportIssue importIssue(
  ImportProblem problem, {
  int? row,
  String? column,
  String? value,
  DateTime? date,
  int? other,
}) => (
  problem: problem,
  row: row,
  column: column,
  value: value,
  date: date,
  other: other,
);

ParsedHistory _rejected(List<ImportIssue> errors) =>
    (rows: const [], errors: errors, skipped: 0);

ParsedHistory parseHistoryCsv(List<int> bytes) {
  ParsedHistory whole(ImportProblem p) => _rejected([importIssue(p)]);
  if (bytes.length > maxCsvBytes) return whole(ImportProblem.tooBig);
  final String text;
  try {
    text = utf8.decode(bytes); // drops a byte order mark
  } on FormatException {
    return whole(ImportProblem.notText);
  }
  if (text.contains('\u0000')) return whole(ImportProblem.notText);
  if (text.trim().isEmpty) return whole(ImportProblem.noRows);

  // Column titles hold neither mark, so the title row shows the separator.
  final titleLine = text.split(RegExp('[\r\n]')).first;
  final delimiter = titleLine.contains(';') ? ';' : ',';
  final table = CsvDecoder(
    fieldDelimiter: delimiter,
    skipEmptyLines: false, // so that row numbers match the spreadsheet
  ).convert(text.endsWith('\n') ? text : '$text\n');
  final raw = [
    for (final row in table) [for (final cell in row) '$cell'],
  ];
  // Looked for before trimming: an unclosed quote swallows the following rows
  // into one cell, sometimes leaving only a line break at one of its ends.
  bool broken(List<String> cells) =>
      cells.any((c) => c.contains('\n') || c.contains('\r'));
  if (broken(raw.first)) {
    return _rejected([importIssue(ImportProblem.lineBreak, row: 1)]);
  }
  final rows = [
    for (final row in raw) [for (final cell in row) cell.trim()],
  ];

  final titles = [
    for (final cell in rows.first) cell.toLowerCase().replaceAll(' ', '_'),
  ];
  if (!titles.contains(_dateColumn)) {
    return _rejected([importIssue(ImportProblem.noDateColumn, row: 1)]);
  }
  final titleErrors = [
    for (final (i, name) in titles.indexed)
      // Spreadsheets pad with untitled columns; those must stay empty.
      if (name.isNotEmpty)
        if (name != _dateColumn && !_valueColumns.contains(name))
          importIssue(ImportProblem.unknownColumn, row: 1, value: rows.first[i])
        else if (titles.indexOf(name) != i)
          importIssue(ImportProblem.repeatedColumn, row: 1, value: name),
  ];
  if (titleErrors.isNotEmpty) return _rejected(titleErrors);

  final result = <HistoryRow>[];
  final errors = <ImportIssue>[];
  final seen = <DateTime, int>{};
  var skipped = 0;
  for (var i = 1; i < rows.length; i++) {
    final cells = rows[i];
    final number = i + 1;
    void fail(
      ImportProblem problem, {
      String? column,
      String? value,
      DateTime? date,
      int? other,
    }) => errors.add(
      importIssue(
        problem,
        row: number,
        column: column,
        value: value,
        date: date,
        other: other,
      ),
    );

    if (broken(raw[i])) {
      fail(ImportProblem.lineBreak);
      continue;
    }
    if (cells.every((c) => c.isEmpty)) continue;
    // A decimal comma in a comma-separated file splits one number into two
    // cells and shifts the rest, so even an empty extra cell is refused.
    if (cells.length > titles.length) {
      fail(ImportProblem.extraCells);
      continue;
    }
    // In a comma file a short row is not trusted either: its cells may have
    // shifted too. Spreadsheets always write every column.
    if (delimiter == ',' && cells.length < titles.length) {
      fail(ImportProblem.missingCells);
      continue;
    }
    if (cells.indexed.any((c) => titles[c.$1].isEmpty && c.$2.isNotEmpty)) {
      fail(ImportProblem.untitled);
      continue;
    }
    String cell(String column) {
      final at = titles.indexOf(column);
      return at < 0 || at >= cells.length ? '' : cells[at];
    }

    // A day without any value is left out: no row, not a row of zeros.
    if (_valueColumns.every((c) => cell(c).isEmpty)) {
      skipped++;
      continue;
    }

    final before = errors.length;
    final typed = cell(_dateColumn);
    final date = _parseDate(typed);
    if (date == null) {
      fail(ImportProblem.badDate, value: typed);
    } else if (seen[date] case final other?) {
      fail(ImportProblem.repeatedDate, date: date, other: other);
    } else {
      seen[date] = number;
    }
    final counts = <String, int>{};
    for (final column in _countColumns) {
      final value = cell(column);
      if (value.isEmpty) continue;
      if (_count.hasMatch(value)) {
        counts[column] = int.parse(value);
      } else {
        fail(ImportProblem.badCount, column: column, value: value);
      }
    }
    final feed = cell(_feedColumn);
    if (feed.isNotEmpty && !_feed.hasMatch(feed)) {
      fail(ImportProblem.badFeed, column: _feedColumn, value: feed);
    }
    if (errors.length > before) continue;
    final note = cell(_noteColumn);
    result.add((
      row: number,
      date: date!,
      values: (
        eggsWhole: counts['telur_utuh'],
        eggsCracked: counts['telur_retak'],
        feedKg: feed.isEmpty ? null : double.parse(feed.replaceAll(',', '.')),
        deaths: counts['mati'],
        culls: counts['afkir'],
        added: counts['masuk'],
        note: note.isEmpty ? null : note,
      ),
    ));
  }
  if (result.isEmpty && errors.isEmpty) {
    errors.add(importIssue(ImportProblem.noRows));
  }
  return (rows: result, errors: errors, skipped: skipped);
}

final _count = RegExp(r'^[0-9]{1,6}$');
// Three digits after the mark could be thousands, so at most two.
final _feed = RegExp(r'^[0-9]{1,6}([.,][0-9]{1,2})?$');
final _isoDate = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$');
// Day first, as written in Indonesia.
final _dayFirstDate = RegExp(r'^([0-9]{1,2})([/-])([0-9]{1,2})\2([0-9]{4})$');

/// A date label (midnight UTC), or null if [text] is not a real calendar day in
/// one of the accepted forms.
DateTime? _parseDate(String text) {
  final int year, month, day;
  if (_isoDate.firstMatch(text) case final m?) {
    (year, month, day) = (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  } else if (_dayFirstDate.firstMatch(text) case final m?) {
    (year, month, day) = (int.parse(m[4]!), int.parse(m[3]!), int.parse(m[1]!));
  } else {
    return null;
  }
  final date = DateTime.utc(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
