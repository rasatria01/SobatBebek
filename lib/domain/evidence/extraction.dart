// M-03 (T3-03): what a farmer's message says, as typed facts. It feeds E7 and E9
// (P1) and the referral gate (R4). Nothing mentioned is unknown, never "no".
// Pure Dart; the shape asked of the model is in lib/llm/schemas.
import '../reasoning/red_flags.dart';
import '../record_types.dart';

enum MessageIntent implements Coded {
  reportProblem('report_problem'),
  askQuestion('ask_question'),
  recordData('record_data'),
  other('other');

  const MessageIntent(this.code);

  @override
  final String code;
}

/// The signs of E7. Red-flag signs are [RedFlag]s and never enter the network.
enum Symptom implements Coded {
  diarrhoea('diarrhoea'),
  lethargy('lethargy'),
  lessAppetite('less_appetite'),
  ruffledFeathers('ruffled_feathers'),
  discharge('eye_or_nose_discharge');

  const Symptom(this.code);

  @override
  final String code;
}

enum RecentChange implements Coded {
  feedSudden('feed_sudden'),
  feedGradual('feed_gradual'),
  feedUnclear('feed_unclear'),
  moved('moved'),
  weather('weather'),
  disturbance('disturbance'),
  other('other');

  const RecentChange(this.code);

  @override
  final String code;
}

class Extraction {
  const Extraction({
    required this.intent,
    required this.symptoms,
    required this.redFlags,
    required this.cohort,
    required this.sinceDays,
    required this.changes,
  });

  final MessageIntent intent;
  final Set<Symptom> symptoms;
  final Set<RedFlag> redFlags;

  /// The pen or group as the message names it. Never shown; see [cohortNamed].
  final String? cohort;

  /// Days since the trouble began; null if the message does not say.
  final int? sinceDays;
  final Set<RecentChange> changes;

  /// E9: what the farmer says about a sudden feed change.
  bool? get saysSuddenFeedChange => changes.contains(RecentChange.feedSudden)
      ? true
      : changes.contains(RecentChange.feedGradual)
      ? false
      : null;
}

final _generic = RegExp(r'\b(?:kandang|kelompok)\b');
final _space = RegExp(r'\s+');

String _plain(String text) => text.toLowerCase().replaceAll(_space, ' ').trim();

String _bare(String name) => _plain(_plain(name).replaceAll(_generic, ' '));

/// Every one of [names] (by id) whose whole name stands in [message], with or
/// without a word such as "kandang" in front of a bare one.
List<String> allNamedIn(Map<String, String> names, String message) {
  final text = _plain(message);
  bool stands(String name) {
    final whole = _plain(name);
    return whole.isNotEmpty &&
        RegExp(
          '(?<![\\p{L}\\p{N}])${RegExp.escape(whole)}(?![\\p{L}\\p{N}])',
          unicode: true,
        ).hasMatch(text);
  }

  return [
    for (final MapEntry(:key, :value) in names.entries)
      if (stands(value)) key,
  ];
}

/// The one cohort of [names] (by id) that is meant: the one [hint] names, with
/// or without a word such as "kandang", or without a hint the one whose whole
/// name stands in [message]. Null if none or more than one: never a guess.
String? cohortNamed(
  Map<String, String> names, {
  required String message,
  String? hint,
}) {
  final text = _plain(message);
  bool meant(String name) {
    final whole = _plain(name);
    if (whole.isEmpty) return false;
    if (hint != null) {
      return _plain(hint) == whole ||
          _bare(hint).isNotEmpty && _bare(hint) == _bare(name);
    }
    return RegExp(
      '(?<![\\p{L}\\p{N}])${RegExp.escape(whole)}(?![\\p{L}\\p{N}])',
      unicode: true,
    ).hasMatch(text);
  }

  final found = [
    for (final MapEntry(:key, :value) in names.entries)
      if (meant(value)) key,
  ];
  return found.length == 1 ? found.single : null;
}
