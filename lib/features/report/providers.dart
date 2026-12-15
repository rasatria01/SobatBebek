// O-03 weekly report (T4-03): the report the screen shows and the PDF is made
// of. Both read the same one, so the PDF is what was on screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../data/database.dart';
import '../cage/providers.dart';
import '../case/providers.dart';
import '../record/providers.dart';
import 'weekly_report_loader.dart';

/// The 7 days ending [weeksBack] weeks before today; 0 is the last 7 days.
final weeklyReportProvider = FutureProvider.autoDispose
    .family<LoadedReport, int>((ref, weeksBack) async {
      final db = ref.watch(databaseProvider);
      // Cases and flags arrive on their own; until then the report is made
      // without what they add (no vet line), and made again when they come.
      final cases =
          ref.watch(casesProvider(null)).value ?? const <CaseRecord>[];
      final flags =
          ref.watch(vetFlagsProvider).value ?? const VetFlags(unreadable: true);
      final unjudged = ref.watch(unjudgedCasesProvider);
      return loadWeeklyReport(
        db,
        to: db.clock.today().subtract(Duration(days: 7 * weeksBack)),
        cases: cases,
        flags: flags,
        unjudged: unjudged,
      );
    });
