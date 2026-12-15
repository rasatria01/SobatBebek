// O-03 weekly report (T4-03): makes the PDF and hands it to the share sheet,
// the same sheet and the same renderer as the referral summary. The PDF is not
// kept; a share writes one audit entry, as the referral summary does. It is
// made anew for every share. Offline, no LLM.
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart' show ShareResultStatus;

import '../../core/audit_log.dart';
import '../../core/logger.dart';
import '../../data/backup/backup.dart';
import '../../data/converters.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../referral/pdf/referral_pdf.dart';
import '../referral/pdf/referral_share.dart' show referralShareProvider;
import 'providers.dart';
import 'weekly_report_document.dart';

/// A weekly report (O-03) left through the share sheet, or may have; the hash
/// covers the report's text, as for a referral summary. The PDF is not kept.
const weeklyReportShareKind = 'weekly_report_share';

final reportShareProvider = Provider<ReportShare>(ReportShare.new);

class ReportShare {
  ReportShare(this._ref);

  final Ref _ref;

  Future<({ReportDocument doc, List<int> pdf, String farmId})> _make(
    int weeksBack, {
    bool compress = true,
  }) async {
    final loaded = await _ref.read(weeklyReportProvider(weeksBack).future);
    final doc = weeklyReportDocument(
      loaded.report,
      farmName: loaded.farmName,
      l10n: lookupAppLocalizations(const Locale('id')),
      blocklist: await _ref.read(blocklistProvider.future),
    );
    return (
      doc: doc,
      pdf: await blocksPdf(doc.blocks, footer: doc.footer, compress: compress),
      farmId: loaded.farmId,
    );
  }

  /// The PDF of the week [weeksBack] weeks back, [compress] false for tests.
  Future<List<int>> bytes(int weeksBack, {bool compress = true}) async =>
      (await _make(weeksBack, compress: compress)).pdf;

  /// Throws if the report cannot be made or handed over; nothing is logged
  /// then, nor when the farmer closes the share sheet.
  Future<ShareResultStatus> share(int weeksBack) async {
    final send = _ref.read(referralShareProvider);
    final db = _ref.read(databaseProvider);
    final made = await _make(weeksBack);
    final temp = await Directory.systemTemp.createTemp(shareTempPrefix);
    try {
      final to = (await _ref.read(weeklyReportProvider(weeksBack).future))
          .report
          .to;
      final file = File(
        '${temp.path}/laporan-mingguan-sobatbebek-'
        '${const LocalDateConverter().toSql(to)}.pdf',
      );
      await file.writeAsBytes(made.pdf, flush: true);
      final status = await send(file);
      if (status != ShareResultStatus.dismissed) {
        try {
          await AuditLogWriter(db).append(
            farmId: made.farmId,
            kind: weeklyReportShareKind,
            payload: made.doc.text,
          );
        } catch (error, stack) {
          // The file may be out; that must not read as a failure.
          Logger().error('weekly report share not recorded', error, stack);
        }
      }
      return status;
    } finally {
      await deleteQuietly(temp);
    }
  }
}
