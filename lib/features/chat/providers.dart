// O-02 (T3-08, D-4) chat: its providers and controller. The red-flag words run
// on every message first, with or without a key or a network (R4).
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../domain/orchestrator/question_pipeline.dart';
import '../../domain/reasoning/red_flags.dart';
import '../../domain/safety/reply_checks.dart';
import '../../domain/orchestrator/records_packet.dart';
import '../../l10n/app_localizations.dart';
import '../../llm/quota_guard.dart';
import '../case/providers.dart';
import '../record/providers.dart';
import '../settings/ai/providers.dart';
import 'records_reader.dart';

/// The shipped answer rules and red-flag words; a change is a new file named
/// here.
const answerRulesAsset = 'assets/params/answer_v3.json';
const redFlagWordsAsset = 'assets/params/redflags_v4.json';

Future<Map<String, dynamic>> _asset(String path) async =>
    jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;

final answerRulesProvider = FutureProvider<ReplyRules>(
  (ref) async => ReplyRules.fromJson(await _asset(answerRulesAsset)),
);

final redFlagWordsProvider = FutureProvider<RedFlagWords>(
  (ref) async => RedFlagWords.fromJson(await _asset(redFlagWordsAsset)),
);

/// For the "Mode hemat" badge; the argument is the fuller answer switch.
final chatModeProvider = FutureProvider.autoDispose.family<LlmMode, bool>(
  (ref, fuller) async =>
      (await ref.watch(quotaGuardProvider.future)).mode(fuller: fuller),
);

/// The batch living in a kandang; null if it is empty.
Future<String?> cohortInCage(AppDatabase db, String cageId) async =>
    (await (db.placementDao.selectLive()..where((t) => t.cageId.equals(cageId)))
            .getSingleOrNull())
        ?.cohortId;

/// What a question with the kandang [cageId] attached sends of its records, as
/// of now; null if it is empty. The case is the one a question would be
/// answered from, if there is one already.
final attachedRecordsProvider = FutureProvider.autoDispose
    .family<RecordsPacket?, String>((ref, cageId) async {
      final db = ref.watch(databaseProvider);
      final farm = (await ref.watch(farmProvider.future))!;
      final cohortId = await cohortInCage(db, cageId);
      if (cohortId == null) return null;
      final cases = await ref.watch(caseServiceProvider.future);
      final l10n = lookupAppLocalizations(const Locale('id'));
      // As the question pipeline decides: a check goes only with a drop.
      final reading = await (await ref.watch(dailyRunnerProvider.future))
          .readingFor(cohortId);
      final caseId =
          reading == RecordsReading.dropping ||
              reading == RecordsReading.steadyButReported
          ? await cases.caseForQuestion(cohortId)
          : null;
      return readRecords(
        db,
        farmId: farm.id,
        cohortId: cohortId,
        l10n: l10n,
        blocklist: await ref.watch(blocklistProvider.future),
        view: caseId == null
            ? null
            : await cases.view(caseId, cohortFallback: l10n.caseCohortFallback),
      );
    });
