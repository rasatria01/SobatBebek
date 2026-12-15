// R4 O-02 (D-4) send gate: what the farmer's own words allow to leave the phone.
// A message about a red flag, a sick or dead duck or a treatment is answered
// with the vet message and is never sent, not even to be read. Every reading of
// the words is scanned (see text_fold.dart), and words that hide behind a
// lookalike letter or an invisible mark fail closed. Pure Dart.
import '../reasoning/red_flags.dart';
import 'blocklist.dart';
import 'text_fold.dart';

typedef Screening = ({Set<RedFlag> flags, bool illness});

extension ScreeningGate on Screening {
  bool get mustNotSend => flags.isNotEmpty || illness;
}

/// [flags] also hold what the blocklist refuses, as a request for treatment.
Screening screenMessage(String text, RedFlagWords words, Blocklist blocklist) {
  final flags = <RedFlag>{};
  var illness = false;
  for (final reading in readings(text)) {
    flags.addAll(words.find(reading, blocklist));
    illness = illness || words.mentionsIllness(reading);
  }
  // What no reading can see through is not let through.
  if (Blocklist.hasLookalike(withoutEmojiMarks(text))) illness = true;
  return (flags: flags, illness: illness);
}
