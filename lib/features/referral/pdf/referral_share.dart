// R4 referral summary (T2-07 · O-04): makes the PDF, hands it to the share sheet
// and keeps it once a target was chosen. It is made anew for every share, from
// the records and the rules of that moment. Offline, no LLM.
import 'dart:io';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/clock.dart';
import '../../../core/logger.dart';
import '../../../data/backup/backup.dart';
import '../../../data/converters.dart';
import '../../../l10n/app_localizations.dart';
import '../../case/providers.dart';
import '../../record/providers.dart';
import 'referral_document.dart';
import 'referral_pdf.dart';

/// Hands the PDF to the share sheet.
final referralShareProvider =
    Provider<Future<ShareResultStatus> Function(File)>(
      (ref) =>
          (file) async => (await SharePlus.instance.share(
            ShareParams(files: [XFile(file.path, mimeType: 'application/pdf')]),
          )).status,
    );

final referralPdfControllerProvider = Provider<ReferralPdfController>(
  ReferralPdfController.new,
);

class ReferralPdfController {
  ReferralPdfController(this._ref);

  final Ref _ref;

  /// Throws if the summary cannot be made or handed over; nothing is stored
  /// then, nor when the farmer closes the share sheet.
  Future<ShareResultStatus> share(String caseId) async {
    final db = _ref.read(databaseProvider);
    final send = _ref.read(referralShareProvider);
    final blocklist = await _ref.read(blocklistProvider.future);
    final service = await _ref.read(caseServiceProvider.future);
    final doc = await referralDocument(
      db,
      caseId,
      l10n: lookupAppLocalizations(const Locale('id')),
      blocklist: blocklist,
    );
    final bytes = await referralPdf(doc);
    final temp = await Directory.systemTemp.createTemp(shareTempPrefix);
    try {
      final date = const LocalDateConverter().toSql(db.clock.today());
      final file = File('${temp.path}/rujukan-sobatbebek-$date.pdf');
      await file.writeAsBytes(bytes, flush: true);
      final status = await send(file);
      if (status != ShareResultStatus.dismissed) {
        try {
          await service.recordReferralShare(
            caseId,
            ruleIds: doc.ruleIds,
            text: doc.text,
            // Without word from the phone it does not count as shared.
            pdf: status == ShareResultStatus.success ? bytes : null,
          );
        } catch (error, stack) {
          // The file may be out; that must not read as a failure.
          Logger().error('referral share not recorded', error, stack);
        }
      }
      return status;
    } finally {
      await deleteQuietly(temp);
    }
  }
}
