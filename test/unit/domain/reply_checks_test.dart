// O-02 R4 (D-4): the checks of a free answer before it is shown.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/orchestrator/records_packet.dart';
import 'package:sobat_bebek/domain/safety/reply_checks.dart';

import '../../support/answer_seed.dart';
import '../../support/packet.dart';
import '../../support/record_app.dart';

void main() {
  ReplyFault? check(String reply, {RecordsPacket? records}) => checkReply(
    reply,
    records: records,
    rules: answerRules(),
    blocklist: diskBlocklist(),
  );
  ReplyFault? sent(String reply) => check(reply, records: testPacket());

  test('O-02 numbers of the records pass, however they are written', () {
    for (final reply in [
      'Rata-rata 61,5% dari 412 ekor, umur 33 minggu.',
      'Pada 9 Mar telur 61 butir, pakan 16,25 kg, itik mati 0.',
      'Pada 9 Maret bertelur 61,50 persen.',
      'Turun 8 poin. Campur selama 7 hari.',
      'Telur turun, coba perhatikan pakan dan air minum.',
    ]) {
      expect(sent(reply), isNull, reason: reply);
    }
  });

  test('O-02 a number that was not sent is refused', () {
    for (final reply in [
      'Biasanya 70% itik bertelur.',
      'Turun 8,5 poin.',
      'Beri 17 kg pakan.',
      'Pada 11 Mar telur turun.',
      'Pada 10 April telur turun.',
      // A number of the records is not a percentage of them.
      'Bertelur 33%.',
      'Sekitar 412 persen.',
      'Tunggu dua minggu.',
      'Setengah itik Anda.',
      'Angka 61.5 tidak dikenal.',
      'Ada 1.412 ekor.',
    ]) {
      expect(sent(reply), ReplyFault.number, reason: reply);
    }
  });

  test('O-02 a general question allows no number at all', () {
    expect(check('Itik petelur perlu air bersih setiap hari.'), isNull);
    for (final reply in ['Beri 160 gram.', 'Mulai umur 20 minggu.']) {
      expect(check(reply), ReplyFault.number, reason: reply);
    }
  });

  test('O-02 empty, too long, odd characters and blocked words', () {
    expect(check('  \n '), ReplyFault.empty);
    expect(check('a' * 1001), ReplyFault.length);
    expect(check('a' * 1000), isNull);
    // A digit of another script, and a lookalike letter.
    expect(sent('Telur ٧ butir'), ReplyFault.character);
    expect(check('Obаt'), ReplyFault.character);
    expect(check('Coba beri ${blockedWord()}.'), ReplyFault.unsafe);
  });

  test('O-02 the shipped limits are read, broken ones are not', () {
    expect(answerRules().version, 3);
    expect(() => ReplyRules.fromJson({'version': 3}), throwsFormatException);
  });
}
