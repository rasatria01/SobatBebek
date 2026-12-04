// K-03 groundwork (T1-07): typed content of one parameter version.
//
// The shapes are validated by the lib/domain parsers; this only picks the
// parser for a kind and checks the version envelope.
import 'dart:convert';

import '../../background/reminder_rules.dart';
import '../../domain/curve/curve.dart';
import '../../domain/evidence/params.dart';
import '../../domain/evidence/weather.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../domain/indicators/indicators.dart';
import '../../domain/orchestrator/daily_pipeline.dart';
import '../../domain/orchestrator/planner.dart';
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/catalog.dart';
import '../../domain/reasoning/learning.dart';
import '../../domain/reasoning/utility.dart';
import '../../domain/record_types.dart';
import '../../domain/safety/blocklist.dart';
import '../../llm/llm_params.dart';

sealed class ParamContent {
  const ParamContent();
}

final class BnContent extends ParamContent {
  const BnContent(this.evidence, this.network);

  final EvidenceParams evidence;

  /// K1; null only in version 1, which predates the network.
  final BnParams? network;
}

final class ThresholdsContent extends ParamContent {
  const ThresholdsContent(this.indicators, this.entry, this.curve);

  final IndicatorParams indicators;
  final EntryParams entry;
  final CurveParams curve;
}

final class CurvesContent extends ParamContent {
  const CurvesContent(this.profiles);

  /// By profile id.
  final Map<String, BreedCurve> profiles;
}

final class AlertsContent extends ParamContent {
  const AlertsContent(this.alerts);

  final AlertParams alerts;
}

final class WeatherContent extends ParamContent {
  const WeatherContent(this.weather);

  /// D-05.
  final WeatherParams weather;
}

final class RemindersContent extends ParamContent {
  const RemindersContent(this.reminders);

  final ReminderParams reminders;
}

final class ActionsContent extends ParamContent {
  const ActionsContent(this.catalog);

  /// R1, with the numbers of K3 and R4.
  final ActionCatalog catalog;
}

final class UtilityContent extends ParamContent {
  const UtilityContent(this.utility);

  /// R2 and K-02.
  final UtilityParams utility;
}

final class PlanContent extends ParamContent {
  const PlanContent(this.plan);

  /// R3, and the days of deaths R4 reads.
  final PlanParams plan;
}

final class LearningContent extends ParamContent {
  const LearningContent(this.learning);

  /// O-05 and K4.
  final LearningParams learning;
}

final class LlmContent extends ParamContent {
  const LlmContent(this.llm);

  /// O-06: model IDs and quota budgets.
  final LlmParams llm;
}

/// Parses the JSON text of version [version] of [kind]. Throws FormatException
/// if it is not a JSON object, names another version or fails the kind's shape.
/// An action catalog also needs the [blocklist] to be checked against, and is
/// rejected without one.
ParamContent parseParams(
  ParamKind kind,
  int version,
  String text, {
  Blocklist? blocklist,
}) {
  final json = jsonDecode(text);
  if (version < 1 ||
      json is! Map<String, dynamic> ||
      json['version'] != version) {
    throw FormatException(
      '${kind.code} v$version: needs a JSON object with "version": $version',
    );
  }
  return switch (kind) {
    ParamKind.bn => BnContent(
      EvidenceParams.fromJson(json),
      version == 1 && !json.containsKey('network')
          ? null
          : BnParams.fromJson(json),
    ),
    ParamKind.thresholds => ThresholdsContent(
      IndicatorParams.fromJson(json),
      EntryParams.fromJson(json),
      CurveParams.fromJson(json),
    ),
    ParamKind.curves => CurvesContent(breedCurvesFromJson(json)),
    ParamKind.alerts => AlertsContent(AlertParams.fromJson(json)),
    ParamKind.weather => WeatherContent(WeatherParams.fromJson(json)),
    ParamKind.reminders => RemindersContent(reminderParamsFromJson(json)),
    ParamKind.actions => ActionsContent(
      ActionCatalog.fromJson(
        json,
        blocklist ?? (throw const FormatException('actions: no blocklist')),
      ),
    ),
    ParamKind.utility => UtilityContent(UtilityParams.fromJson(json)),
    ParamKind.plan => PlanContent(PlanParams.fromJson(json)),
    ParamKind.learning => LearningContent(LearningParams.fromJson(json)),
    ParamKind.llm => LlmContent(LlmParams.fromJson(json)),
  };
}
