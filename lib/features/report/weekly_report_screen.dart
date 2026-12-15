// O-03 weekly report (T4-03): the week as the PDF will carry it, with the way
// to share it. Missing figures read "belum dicatat", never 0.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../core/logger.dart';
import '../../domain/report/weekly_report.dart';
import '../../l10n/app_localizations.dart';
import '../dashboard/trend_chart.dart' show decimal;
import '../record/widgets.dart';
import '../referral/pdf/pdf_blocks.dart' show pdfDate;
import 'providers.dart';
import 'report_share.dart';
import 'weekly_report_document.dart' show groupedInt;

class WeeklyReportScreen extends ConsumerStatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  ConsumerState<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  int _weeksBack = 0;
  bool _busy = false;

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(reportShareProvider);
    setState(() => _busy = true);
    String said;
    try {
      said = switch (await controller.share(_weeksBack)) {
        ShareResultStatus.success => l10n.reportShared,
        ShareResultStatus.dismissed => l10n.reportNotShared,
        ShareResultStatus.unavailable => l10n.reportShareUnknown,
      };
    } catch (error, stack) {
      Logger().error('weekly report not shared', error, stack);
      said = l10n.reportShareFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(said)));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => whenReady(
    context,
    ref.watch(weeklyReportProvider(_weeksBack)),
    (loaded) => _build(context, loaded.report, loaded.firstDay),
  );

  Widget _build(BuildContext context, WeeklyReport report, DateTime? firstDay) {
    final l10n = AppLocalizations.of(context);
    String count(int? n) => n == null ? l10n.reportNotRecorded : groupedInt(n);
    String pct(double? v) =>
        v == null ? l10n.reportNotRecorded : l10n.percent(decimal(v));
    final canGoBack = firstDay != null && firstDay.isBefore(report.from);
    return Scaffold(
      appBar: ScreenHeader(l10n.reportScreenTitle),
      body: ScreenBody(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.reportPrevWeek,
                icon: const Icon(Icons.chevron_left),
                onPressed: canGoBack
                    ? () => setState(() => _weeksBack++)
                    : null,
              ),
              Expanded(
                child: Text(
                  l10n.reportWeek(pdfDate(report.from), pdfDate(report.to)),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: l10n.reportNextWeek,
                icon: const Icon(Icons.chevron_right),
                onPressed: _weeksBack > 0
                    ? () => setState(() => _weeksBack--)
                    : null,
              ),
            ],
          ),
          if (report.isEmpty)
            Text(l10n.reportEmpty)
          else ...[
            SectionCard(
              title: l10n.reportTotal,
              children: [
                Text(l10n.reportHdpLine(pct(report.hdp7))),
                Text(l10n.reportDeathsLine(count(report.deaths))),
                if (report.partial) Text(l10n.reportPartial),
              ],
            ),
            for (final c in report.cohorts)
              ListRow(
                title: c.name,
                subtitle:
                    '${l10n.reportHdpLine(pct(c.hdp7))}\n'
                    '${l10n.reportDeathsLine(count(c.deaths))}',
              ),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: const Icon(Icons.share),
              label: Text(l10n.reportShare),
            ),
            Text(
              l10n.reportShareNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
