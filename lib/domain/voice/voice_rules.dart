// P2 (T4-01) voice notes: the limits of a recording and what is made of its
// transcript. The transcript is untrusted text the farmer reads and corrects
// before it is sent; nothing here sends it. Pure Dart.
import '../kb/library.dart' show cleanText;

class VoiceRules {
  const VoiceRules({
    required this.maxSeconds,
    required this.minSeconds,
    required this.maxBytes,
    required this.sampleRate,
    required this.mime,
    required this.minLetters,
  });

  factory VoiceRules.fromJson(Map<String, dynamic> json) {
    if (json
        case {
          'max_seconds': {'v': final int maxSeconds},
          'min_seconds': {'v': final int minSeconds},
          'max_bytes': {'v': final int maxBytes},
          'sample_rate': {'v': final int sampleRate},
          'mime': {'v': final String mime},
          'min_letters': {'v': final int minLetters},
        }
        when minSeconds >= 0 &&
            maxSeconds >= minSeconds &&
            maxSeconds > 0 &&
            maxBytes > 0 &&
            sampleRate >= 8000 &&
            mime.startsWith('audio/') &&
            minLetters >= 1) {
      return VoiceRules(
        maxSeconds: maxSeconds,
        minSeconds: minSeconds,
        maxBytes: maxBytes,
        sampleRate: sampleRate,
        mime: mime,
        minLetters: minLetters,
      );
    }
    throw const FormatException(
      'transcribe: needs max_seconds, min_seconds, max_bytes, sample_rate, an '
      'audio mime and min_letters',
    );
  }

  final int maxSeconds;
  final int minSeconds;
  final int maxBytes;
  final int sampleRate;
  final String mime;
  final int minLetters;

  /// Whether a recording of [seconds] is long enough to be sent.
  bool longEnough(int seconds) => seconds >= minSeconds;

  /// Whether a recording file of [bytes] may be sent.
  bool fitsSize(int bytes) => bytes > 0 && bytes <= maxBytes;
}

final _spaces = RegExp(r'\s+');
final _letter = RegExp(r'\p{L}', unicode: true);

/// The transcript to show in the text box, at most [maxChars] characters, cut
/// at a word if it is longer; null if nothing but noise came back (no text, or
/// fewer than [VoiceRules.minLetters] letters).
String? cleanTranscript(
  String text,
  VoiceRules rules, {
  required int maxChars,
}) {
  final flat = cleanText(text).replaceAll(_spaces, ' ').trim();
  if (_letter.allMatches(flat).length < rules.minLetters) return null;
  final runes = flat.runes.toList();
  if (runes.length <= maxChars) return flat;
  final cut = String.fromCharCodes(runes.take(maxChars));
  final space = cut.lastIndexOf(' ');
  return (space > maxChars ~/ 2 ? cut.substring(0, space) : cut).trimRight();
}
