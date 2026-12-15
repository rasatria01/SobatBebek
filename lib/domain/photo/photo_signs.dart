// M3 (T4-02, M-04, E8): what a photo showed, as signs from the fixed list with
// a confidence. Never a diagnosis, a cause or advice. Only a sign with enough
// confidence is evidence E8; one below is shown as "belum pasti" and nothing
// else; a red-flag sign goes to the referral gate (R4). Pure Dart.
import '../reasoning/red_flags.dart';
import 'photo_rules.dart';

/// One sign from the list of the rules, and how sure the model said it was.
typedef SeenSign = ({String code, double confidence});

/// [a] and [b] together, the higher confidence where both name a sign.
List<SeenSign> mergeSeen(Iterable<SeenSign> a, Iterable<SeenSign> b) {
  final best = <String, double>{};
  for (final s in [...a, ...b]) {
    if (s.confidence > (best[s.code] ?? -1)) best[s.code] = s.confidence;
  }
  return [
    for (final MapEntry(:key, :value) in best.entries)
      (code: key, confidence: value),
  ];
}

class PhotoReading {
  const PhotoReading(this.signs, this.redFlags, this._minConfidence);

  /// Reads what the photos showed; [seen] holds only codes of [rules].
  factory PhotoReading.of(Iterable<SeenSign> seen, PhotoRules rules) {
    final signs = [...seen]
      ..sort((a, b) {
        final byConfidence = b.confidence.compareTo(a.confidence);
        return byConfidence != 0 ? byConfidence : a.code.compareTo(b.code);
      });
    final flags = <RedFlag>{
      for (final s in signs)
        if (rules.sign(s.code)?.redFlag case final flag?
            when s.confidence >= rules.redFlagMinConfidence)
          flag,
    };
    return PhotoReading(signs, flags, rules.minConfidence);
  }

  /// Nothing was seen, or the answer could not be used.
  static const none = PhotoReading([], {}, 1);

  /// Every sign named, the most sure first.
  final List<SeenSign> signs;

  /// R4: the red flags the photos show, at any confidence the rules allow.
  final Set<RedFlag> redFlags;
  final double _minConfidence;

  /// The signs sure enough to be evidence E8.
  List<SeenSign> get visible => [
    for (final s in signs)
      if (s.confidence >= _minConfidence) s,
  ];

  /// Named, but not sure enough: shown to the farmer, never used.
  List<SeenSign> get unsure => [
    for (final s in signs)
      if (s.confidence < _minConfidence) s,
  ];
}
