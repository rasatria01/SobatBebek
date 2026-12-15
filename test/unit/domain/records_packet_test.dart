// O-02 (D-4): the records sent with a question: invented numbers only.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/orchestrator/records_packet.dart';

import '../../support/packet.dart';

void main() {
  test('O-02 a blank day stays blank, never 0', () {
    final days = testPacket().toJson()['catatan_harian']! as List;
    expect(days.last, {
      'tanggal': '10 Mar',
      'persen_bertelur': null,
      'telur_butir': null,
      'pakan_kg': null,
      'itik_mati': null,
    });
    expect(days.first, {
      'tanggal': '9 Mar',
      'persen_bertelur': '61,5%',
      'telur_butir': 61,
      'pakan_kg': '16,25',
      'itik_mati': 0,
    });
  });

  test('O-02 numbers are written the Indonesian way', () {
    expect(idNumber(40), '40');
    expect(idNumber(84.26), '84,3');
    expect(idNumber(11, decimals: 2), '11');
  });

  test('O-02 the farm name is taken out of every text', () {
    final clean = testPacket(batch: 'Sukamaju 2')
        .without('sukamaju', 'peternakan');
    expect('${clean.toJson()}'.toLowerCase(), isNot(contains('sukamaju')));
    expect(clean.batch, 'peternakan 2');
    // No name, nothing to take out.
    expect(testPacket().without(' ', 'x').batch, testPacket().batch);
  });

  test('O-02 a distinctive word of the farm name is taken out too (L8)', () {
    final clean = testPacket(batch: 'Sukamaju Mei')
        .without('Peternakan Sukamaju Makmur', 'peternakan');
    expect(clean.batch, 'peternakan Mei');
    // A word of the name that any farm has is not a name.
    final generic = testPacket(batch: 'Kandang Itik')
        .without('Itik Jaya Farm', 'x');
    expect(generic.batch, 'Kandang Itik');
    expect(generic.without('Itik Jaya Farm', 'x').batch, 'Kandang Itik');
  });
}
