// R4 O-02 (D-4): what the farmer's own words allow to leave the phone.
import 'dart:convert';
import 'dart:io';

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

  test('R4 O-02 everyday words for a sick or dead duck are never sent', () {
    for (final text in [
      'bebek saya meninggal',
      'itik ane wafat 4 ekor',
      'itik saya sekarat',
      'bebek saya keracunan',
      'itik saya demam',
      'itik kena koksi',
      'itik saya kena kolera',
      'itik saya kena ND',
      'itik saya kena AI',
      'itik saya kena flu',
      'itik saya kena snot',
      'itik saya cacingan',
      'itik saya terkena virus',
      'itik saya terinfeksi bakteri',
      'itik saya tidak sehat',
      'itik saya kurang sehat',
      'itik saya pincang',
      'itik saya luka',
      'itik saya bersin bersin',
      'itik saya mogok makan',
      'itik saya tidak mau minum',
      'bebek sy skt',
      'itik saya sakid',
      'itik saya sakiet',
      'gimana biar bebek gak ngorok lagi',
      'cara supaya bebek tidak mencret lagi',
      'agar itik tidak kejang lagi',
      'cara mencegah itik ngorok',
      'itik saya ngantuk terus',
      'itik saya diam saja dan tidak mau bergerak',
      'itik saya kurus dan bulunya rontok',
      'itik saya lesu',
    ]) {
      expect(stops(text), isTrue, reason: text);
    }
  });

  test('R4 O-02 disguised words are never sent (M6)', () {
    final med = blockedWord();
    for (final text in [
      'itik saya s\u0430kit', // Cyrillic a
      'bebek saya sa\u200Bkit', // zero width
      'bebek saya s a k i t',
      'bebek saya s4kit',
      'bebek saya sakiiit',
      'bebek saya m a t i',
      'bebek saya m4ti 5 ekor',
      'apa ${med.split('').join(' ')} cacing',
      'apa ${med.replaceFirst('o', '0')} cacing',
      'apa ${med.replaceFirst('a', 'aaa')} cacing',
      'apa ${med.replaceFirst('o', '\u043E')} cacing', // lookalike letter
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
      'air mati tiga hari',
      'lampu mati dua belas jam',
      'angka kematian 5 persen itu wajar',
      'bebek kakinya kaku',
      'telur umur 40 minggu 63 persen berapa?',
      'kandang A 25 derajat, pakan 120 gram',
      'cara menyimpan telur asin',
    ]) {
      expect(stops(text), isFalse, reason: text);
    }
  });

  test('R4 O-02 no grounding question of the eval is held back', () {
    final set = jsonDecode(
      File('eval/sets/grounding_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final c in (set['cases'] as List).cast<Map<String, dynamic>>()) {
      final question = c['question'] as String;
      expect(stops(question), isFalse, reason: question);
    }
  });
}
