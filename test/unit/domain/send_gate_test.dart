// R4 O-02 (D-4): what the farmer's own words allow to leave the phone.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/safety/send_gate.dart';

import '../../support/chat_seed.dart';
import '../../support/record_app.dart';

void main() {
  bool stops(String text) =>
      screenMessage(text, redFlagWords(), diskBlocklist()).mustNotSend;

  test('R4 O-02 sick or dead ducks are never sent', () {
    for (final text in [
      'Dua itik saya lemas dan tidak mau makan, kenapa?',
      'itik saya sakit',
      'ada bebek yang mati kemarin',
      'bebek saya kejang',
      'banyak itik mati mendadak',
      'tidak bertelur dan lesu',
    ]) {
      expect(stops(text), isTrue, reason: text);
    }
  });

  test('R4 O-02 a question about a treatment is never sent', () {
    expect(stops('obatnya apa ya'), isTrue);
    expect(stops('boleh pakai ${blockedWord()}?'), isTrue);
  });

  test('R4 O-02 an ordinary question is let through', () {
    for (final text in [
      'Kenapa telur kelompok ini turun?',
      'Bagaimana mengatur pakan itik petelur?',
      'tidak ada yang sakit, kenapa telur turun?',
    ]) {
      expect(stops(text), isFalse, reason: text);
    }
  });
}
