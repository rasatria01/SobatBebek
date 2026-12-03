// R3 case screens (T2-06): the fixed wording of causes, signs, answers and
// rules. No code reaches the screen.
import '../../domain/reasoning/bn.dart';
import '../../domain/reasoning/referral.dart';
import '../../domain/reasoning/utility.dart';
import '../../domain/reasoning/voi.dart';
import '../../l10n/app_localizations.dart';

String causeText(AppLocalizations l10n, Cause cause) => switch (cause) {
  Cause.c1 => l10n.causeFeed,
  Cause.c2 => l10n.causeFeedChange,
  Cause.c3 => l10n.causeStress,
  Cause.c4 => l10n.causeIllness,
  Cause.c5 => l10n.causeAge,
};

String confidenceText(AppLocalizations l10n, Confidence confidence) =>
    switch (confidence) {
      Confidence.tinggi => l10n.confidenceHigh,
      Confidence.sedang => l10n.confidenceMedium,
      Confidence.rendah => l10n.confidenceLow,
    };

/// What an observed sign said.
String evidenceText(AppLocalizations l10n, EvidenceId id, bool abnormal) {
  final (yes, no) = switch (id) {
    EvidenceId.e1 => (l10n.evidenceDrop, l10n.evidenceNoDrop),
    EvidenceId.e2 => (l10n.evidenceBelowExpected, l10n.evidenceAsExpected),
    EvidenceId.e3 => (l10n.evidenceCracks, l10n.evidenceNoCracks),
    EvidenceId.e4 => (l10n.evidenceFeedOff, l10n.evidenceFeedUsual),
    EvidenceId.e5 => (l10n.evidenceDeaths, l10n.evidenceNoDeaths),
    EvidenceId.e6 => (l10n.evidenceWeather, l10n.evidenceNoWeather),
    EvidenceId.e7 => (l10n.evidenceSymptoms, l10n.evidenceNoSymptoms),
    EvidenceId.e8 => (l10n.evidenceVisual, l10n.evidenceNoVisual),
    EvidenceId.e9 => (l10n.evidenceSwitched, l10n.evidenceNotSwitched),
  };
  return abnormal ? yes : no;
}

/// The question about a sign with a pick list ([questionAnswers]); the feed
/// change one asks about the last [feedChangeDays] days. E3, a count, is never
/// asked of an alert case (see CaseService.answer).
String questionText(
  AppLocalizations l10n,
  EvidenceId id, {
  required int feedChangeDays,
}) => switch (id) {
  EvidenceId.e9 => l10n.questionFeedChange(feedChangeDays),
  EvidenceId.e7 => l10n.questionSymptoms,
  EvidenceId.e4 => l10n.questionFeedFinished,
  EvidenceId.e6 => l10n.questionWeather,
  _ => throw ArgumentError.value(id, 'id', 'no pick list'),
};

String answerText(AppLocalizations l10n, QuestionAnswer answer) =>
    switch (answer) {
      QuestionAnswer.feedNotChanged => l10n.answerFeedNotChanged,
      QuestionAnswer.feedChangedSuddenly => l10n.answerFeedChangedSuddenly,
      QuestionAnswer.feedChangedGradually => l10n.answerFeedChangedGradually,
      QuestionAnswer.symptomsPresent => l10n.answerSymptomsPresent,
      QuestionAnswer.symptomsAbsent => l10n.answerSymptomsAbsent,
      QuestionAnswer.ateAsUsual => l10n.answerAteAsUsual,
      QuestionAnswer.ateLess => l10n.answerAteLess,
      QuestionAnswer.ateMore => l10n.answerAteMore,
      QuestionAnswer.yes => l10n.answerYes,
      QuestionAnswer.no => l10n.answerNo,
      QuestionAnswer.unknown => l10n.answerUnknown,
    };

String uncheckedText(AppLocalizations l10n, ReferralRule rule) =>
    switch (rule) {
      ReferralRule.suddenDeaths => l10n.uncheckedDeaths,
      ReferralRule.nerveSigns => l10n.uncheckedNerve,
      ReferralRule.illnessLikely => l10n.uncheckedIllness,
      ReferralRule.bleedingOrBreathing => l10n.uncheckedBleedingBreathing,
      ReferralRule.asksForTreatment => l10n.uncheckedTreatment,
    };
