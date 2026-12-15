// M3 (T4-02, P-05): the limits of a photo and the list of visible signs, from
// assets/params/photo_v1.json. Pure Dart.
import '../reasoning/red_flags.dart';

/// One sign the model may name: only what can be seen, never a cause. Each is a
/// sign of a sick duck, so a sure one sends to the vet like a typed symptom.
class PhotoSignDef {
  const PhotoSignDef(this.code, {this.redFlag});

  final String code;

  /// Goes to the referral gate (R4) at once.
  final RedFlag? redFlag;
}

class PhotoRules {
  const PhotoRules({
    required this.maxPhotos,
    required this.maxPixels,
    required this.minSide,
    required this.maxSide,
    required this.jpegQuality,
    required this.analysisSide,
    required this.minSharpness,
    required this.minBrightness,
    required this.maxBrightness,
    required this.minConfidence,
    required this.redFlagMinConfidence,
    required this.maxSigns,
    required this.signs,
  });

  /// Throws FormatException on a file that cannot be used, so a broken file is
  /// never read as "no limit".
  factory PhotoRules.fromJson(Map<String, dynamic> json) {
    Never bad() => throw const FormatException('photo: bad file');
    num number(String key) => json[key] is Map && (json[key] as Map)['v'] is num
        ? (json[key] as Map)['v'] as num
        : bad();
    final defs = json['signs'];
    if (defs is! List || defs.isEmpty) bad();
    final signs = <PhotoSignDef>[
      for (final d in defs)
        if (d case {'code': final String code})
          PhotoSignDef(
            code,
            redFlag: d['red_flag'] == null
                ? null
                : RedFlag.values
                          .where((f) => f.code == d['red_flag'])
                          .firstOrNull ??
                      bad(),
          )
        else
          bad(),
    ];
    final rules = PhotoRules(
      maxPhotos: number('max_photos').toInt(),
      maxPixels: number('max_pixels').toInt(),
      minSide: number('min_side').toInt(),
      maxSide: number('max_side').toInt(),
      jpegQuality: number('jpeg_quality').toInt(),
      analysisSide: number('analysis_side').toInt(),
      minSharpness: number('min_sharpness').toDouble(),
      minBrightness: number('min_brightness').toDouble(),
      maxBrightness: number('max_brightness').toDouble(),
      minConfidence: number('min_confidence').toDouble(),
      redFlagMinConfidence: number('red_flag_min_confidence').toDouble(),
      maxSigns: number('max_signs').toInt(),
      signs: signs,
    );
    if (rules.maxPhotos < 1 ||
        rules.maxPixels < 1 ||
        rules.minSide < 1 ||
        rules.maxSide < rules.minSide ||
        rules.jpegQuality < 1 ||
        rules.jpegQuality > 100 ||
        rules.analysisSide < 16 ||
        rules.minSharpness < 0 ||
        rules.minBrightness < 0 ||
        rules.maxBrightness <= rules.minBrightness ||
        rules.maxBrightness > 255 ||
        rules.minConfidence <= 0 ||
        rules.minConfidence > 1 ||
        rules.redFlagMinConfidence < 0 ||
        rules.redFlagMinConfidence > 1 ||
        rules.maxSigns < 1 ||
        {for (final s in signs) s.code}.length != signs.length) {
      bad();
    }
    return rules;
  }

  final int maxPhotos;

  /// Width times height a file may claim in its header; above it, not decoded.
  final int maxPixels;
  final int minSide;
  final int maxSide;
  final int jpegQuality;
  final int analysisSide;

  /// Variance of the Laplacian of the grey copy; lower is blurry.
  final double minSharpness;

  /// Mean grey level 0..255; outside the two is too dark or washed out.
  final double minBrightness;
  final double maxBrightness;

  /// Evidence E8 needs this much confidence.
  final double minConfidence;

  /// A red-flag sign counts from this confidence, usually any.
  final double redFlagMinConfidence;
  final int maxSigns;
  final List<PhotoSignDef> signs;

  PhotoSignDef? sign(String code) =>
      signs.where((s) => s.code == code).firstOrNull;
}
