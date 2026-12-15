// M3 (T4-02): the words for why a photo was not added, and for the signs a photo
// showed. Every word comes from the ARB; the sign codes are the list of
// assets/params/photo_v1.json and are never shown.
import '../../../l10n/app_localizations.dart';
import 'photo_controller.dart';

/// [alsoRejected]: how many more photos than the one [notice] speaks of were
/// refused.
String photoNoticeText(
  AppLocalizations l10n,
  PhotoNotice notice, {
  int alsoRejected = 0,
}) {
  final words = _noticeWords(l10n, notice);
  return alsoRejected < 1
      ? words
      : '$words ${l10n.photoAlsoRejected(alsoRejected)}';
}

String _noticeWords(AppLocalizations l10n, PhotoNotice notice) =>
    switch (notice) {
      PhotoNotice.lost => l10n.photoLost,
      PhotoNotice.noKey => l10n.photoNoKey,
      PhotoNotice.quota => l10n.photoQuota,
      PhotoNotice.denied => l10n.photoDenied,
      PhotoNotice.failed => l10n.photoFailed,
      PhotoNotice.tooMany => l10n.photoTooMany,
      PhotoNotice.blurry => l10n.photoBlurry,
      PhotoNotice.dark => l10n.photoDark,
      PhotoNotice.washedOut => l10n.photoWashedOut,
      PhotoNotice.tooSmall => l10n.photoTooSmall,
      PhotoNotice.unreadable => l10n.photoUnreadable,
    };

/// What a sign of the list looks like, in the farmer's words; null for a code
/// not on the list (which cannot come out of the parser).
String? photoSignText(AppLocalizations l10n, String code) => switch (code) {
  'droppings_watery' => l10n.photoSignDroppingsWatery,
  'droppings_odd_colour' => l10n.photoSignDroppingsOddColour,
  'ruffled_feathers' => l10n.photoSignRuffledFeathers,
  'eye_or_nose_discharge' => l10n.photoSignDischarge,
  'drooping_posture' => l10n.photoSignDrooping,
  'neck_twisted' => l10n.photoSignNeckTwisted,
  'cannot_stand' => l10n.photoSignCannotStand,
  'blood_visible' => l10n.photoSignBlood,
  'open_beak_breathing' => l10n.photoSignBreathing,
  'several_dead_birds' => l10n.photoSignDeadBirds,
  _ => null,
};
