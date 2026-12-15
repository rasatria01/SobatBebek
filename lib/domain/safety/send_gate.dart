// R4 (D-4) send gate: what the farmer's own words allow to leave the phone. A
// message about a red flag, a sick or dead duck or a treatment is answered with
// the vet message and is never sent, not even to be read. Pure Dart.
import '../reasoning/red_flags.dart';
import 'blocklist.dart';

typedef Screening = ({Set<RedFlag> flags, bool illness});

extension ScreeningGate on Screening {
  bool get mustNotSend => flags.isNotEmpty || illness;
}

/// [flags] also hold what the blocklist refuses, as a request for treatment.
Screening screenMessage(String text, RedFlagWords words, Blocklist blocklist) =>
    (flags: words.find(text, blocklist), illness: words.mentionsIllness(text));
