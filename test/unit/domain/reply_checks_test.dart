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

  test('O-02 the day of a date is not a number the records allow (H1)', () {
    for (final reply in [
      'Tambah pakan 5 kg selama 7 hari.',
      'Biasanya produksi pulih dalam 10 hari.',
      'Beri makan 3 kali sehari.',
      'Kurangi pakan 10 persen.',
      'Pada 9 Mar tambah 10 butir.',
    ]) {
      expect(sent(reply), isNotNull, reason: reply);
    }
    expect(sent('Pada 10 Mar tidak ada catatan.'), isNull);
  });

  test('O-02 numbers spelled or disguised are refused (H3)', () {
    for (final reply in [
      'Kurangi pakan duapuluh persen.',
      'Kurangi pakan seperlima.',
      'Kurangi pakan sepersepuluh.',
      'Tambah pakan satu kilo.',
      'Naikkan protein sebanyak dua puluh persen.',
      'Reduce feed by ten percent.',
      'Itik butuh protein sixteen percent.',
      'Reduce feed by twenty five percent.',
      'Tambahkan selusin butir.',
      'Itik mulai bertelur umur limabulan.',
      'Beri pakan siji kilo.',
      'Beri pakan telung kali.',
      'Produksi 63,1% normalnya 9O% pada umur ini.',
      'Pakan IV kg per hari.',
      'Kurangi pakan 1/2 kilo.',
      'Kurangi pakan d u a kali.',
    ]) {
      expect(sent(reply), isNotNull, reason: reply);
      expect(check(reply), isNotNull, reason: reply);
    }
    // Plain words that only look like a number word.
    expect(
      check('Tempat pakan harus bersih, tanpa empati berlebihan.'),
      isNull,
    );
    expect(check('Telur dan sempat ribut.'), isNull);
  });

  test('O-02 treatment wording next to a sick duck is refused (M5)', () {
    for (final reply in [
      'Itik yang lemas bisa diberi ramuan kunyit di air minum.',
      'Beri air gula dan elektrolit sampai itik pulih.',
      'Bebek sakit biasanya sembuh dengan racikan herbal.',
    ]) {
      expect(check(reply), ReplyFault.unsafe, reason: reply);
    }
    expect(check('Pakan herbal bukan topik di sini.'), isNull);
  });

  test('O-02 a blocked word spaced or in digits is refused (M5, M6)', () {
    final w = blockedWord();
    expect(check('Coba ${w.split('').join(' ')}.'), ReplyFault.unsafe);
    expect(check('Coba ${w.replaceFirst('o', '0')}.'), ReplyFault.unsafe);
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
