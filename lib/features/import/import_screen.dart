// P1 CSV history import (D-04): pick a file, read the row report, confirm.
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/section_card.dart';
import '../../app/widgets/screen_header.dart';
import '../../core/logger.dart';
import '../../data/import/history_csv.dart';
import '../../data/import/history_import.dart';
import '../../data/record_store.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';

/// A chosen file; [bytes] is null when it is too large to read.
typedef PickedCsv = ({String name, Uint8List? bytes});

/// Opens the system file picker; null if nothing was chosen.
final csvPickerProvider = Provider<Future<PickedCsv?> Function()>(
  (ref) => () async {
    // Any type: file sources on Android disagree on what a CSV file is.
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      // Counted while reading: a file source may not report a size.
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in file.readAsByteStream()) {
        bytes.add(chunk);
        if (bytes.length > maxCsvBytes) return (name: file.name, bytes: null);
      }
      return (name: file.name, bytes: bytes.takeBytes());
    } finally {
      // The picker leaves a copy of the farm's records in the cache.
      await FilePicker.clearTemporaryFiles();
    }
  },
);

typedef _Checked = ({
  String name,
  ImportReport report,
  RecordStore store,
  EntryParams params,
});

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen(this.cohortId, {super.key});

  final String cohortId;

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  _Checked? _checked;
  bool _busy = false;

  Future<void> _pick() async {
    if (_busy) return; // a second tap can land before the rebuild
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).importOpenFailed;
    final pick = ref.read(csvPickerProvider);
    setState(() => _busy = true);
    try {
      final file = await pick();
      if (file == null || !mounted) return;
      setState(() => _checked = null);
      final store = await ref.read(recordStoreProvider.future);
      final report = switch (file.bytes) {
        final bytes? => await checkHistory(store, widget.cohortId, bytes),
        null => rejectedFile(ImportProblem.tooBig),
      };
      final params = (await store.thresholds()).entry;
      if (!mounted) return;
      setState(
        () => _checked = (
          name: file.name,
          report: report,
          store: store,
          params: params,
        ),
      );
    } catch (error, stack) {
      Logger().error('import file failed', error, stack);
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import(ImportReport report) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    final done = AppLocalizations.of(context).importDone(report.rows.length);
    final controller = ref.read(recordControllerProvider);
    setState(() => _busy = true);
    final saved = await trySave(
      context,
      () => controller.write(
        (store) => importHistory(store, widget.cohortId, report),
      ),
    );
    if (!mounted) return;
    // After a failure the records may differ from what was checked, so the
    // file has to be picked again.
    setState(() {
      _checked = null;
      _busy = false;
    });
    if (saved) {
      messenger.showSnackBar(SnackBar(content: Text(done)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) => whenReady(
    context,
    ref.watch(cohortsProvider),
    (all) => _build(
      context,
      all.firstWhere((s) => s.cohort.id == widget.cohortId).cohort.name,
      all,
    ),
  );

  Widget _build(BuildContext context, String name, List<CohortSummary> all) {
    final l10n = AppLocalizations.of(context);
    final checked = _checked;
    final report = checked?.report;
    final ready = report != null && report.errors.isEmpty;
    final lines = checked == null
        ? const <String>[]
        : _lines(
            context,
            checked,
            all.firstWhere((s) => s.cohort.id == widget.cohortId),
          );
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: ScreenHeader(l10n.importTitle(name)),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // Built lazily: a bad file can have a problem on every row.
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lines.length + 1,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: i > 0
                        ? Text(lines[i - 1])
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(l10n.importIntro),
                              const SizedBox(height: 8),
                              SectionCard(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHigh,
                                children: [Text(l10n.importRules)],
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: _busy ? null : _pick,
                                child: Text(l10n.importPick),
                              ),
                              if (_busy) const LinearProgressIndicator(),
                            ],
                          ),
                  ),
                ),
              ),
              if (ready)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _busy ? null : () => _import(report),
                      child: Text(
                        report.warnings.isEmpty
                            ? l10n.importSave
                            : l10n.importSaveAnyway,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The report as text, one entry per paragraph.
  List<String> _lines(
    BuildContext context,
    _Checked checked,
    CohortSummary summary,
  ) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final report = checked.report;
    if (report.errors.isNotEmpty) {
      final from = dates.formatMediumDate(summary.cohort.arrivalDate);
      final to = dates.formatMediumDate(checked.store.lastDay(summary.cohort));
      return [
        l10n.importFile(checked.name),
        l10n.importRejected(report.errors.length),
        for (final e in report.errors)
          switch (e.row) {
            final row? => l10n.importRow(
              row,
              _problem(l10n, dates, e, from, to),
            ),
            null => _problem(l10n, dates, e, from, to),
          },
      ];
    }
    return [
      l10n.importFile(checked.name),
      l10n.importReady(
        report.rows.length,
        dates.formatMediumDate(report.rows.first.date),
        dates.formatMediumDate(report.rows.last.date),
      ),
      if (report.skipped > 0) l10n.importSkipped(report.skipped),
      if (report.warnings.isNotEmpty) l10n.importCheckRows,
      for (final w in report.warnings)
        for (final found in w.found)
          l10n.importRowDate(
            w.row.row,
            dates.formatMediumDate(w.row.date),
            entryWarningText(
              l10n,
              found,
              liveStart: w.liveStart,
              params: checked.params,
              feedKg: w.row.values.feedKg,
            ),
          ),
    ];
  }

  String _problem(
    AppLocalizations l10n,
    MaterialLocalizations dates,
    ImportIssue e,
    String from,
    String to,
  ) {
    final raw = e.value ?? '';
    final value = raw.length > 30 ? '${raw.substring(0, 30)}…' : raw;
    final column = e.column ?? '';
    final date = switch (e.date) {
      final d? => dates.formatMediumDate(d),
      null => '',
    };
    return switch (e.problem) {
      ImportProblem.tooBig => l10n.importErrTooBig,
      ImportProblem.notText => l10n.importErrNotText,
      ImportProblem.noRows => l10n.importErrNoRows,
      ImportProblem.noDateColumn => l10n.importErrNoDateColumn,
      ImportProblem.unknownColumn => l10n.importErrUnknownColumn(value),
      ImportProblem.repeatedColumn => l10n.importErrRepeatedColumn(value),
      ImportProblem.extraCells => l10n.importErrExtraCells,
      ImportProblem.missingCells => l10n.importErrMissingCells,
      ImportProblem.untitled => l10n.importErrUntitled,
      ImportProblem.lineBreak => l10n.importErrLineBreak,
      ImportProblem.badDate => l10n.importErrDate(value),
      ImportProblem.badCount => l10n.importErrCount(column, value),
      ImportProblem.badFeed => l10n.importErrFeed(column, value),
      ImportProblem.repeatedDate => l10n.importErrRepeatedDate(date, e.other!),
      ImportProblem.outsideLife => l10n.importErrOutside(date, from, to),
      ImportProblem.dayTaken => l10n.importErrTaken(date),
    };
  }
}
