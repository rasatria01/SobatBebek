// An invented records packet of the answer checks (O-02).
import 'package:sobat_bebek/domain/orchestrator/records_packet.dart';

RecordsPacket testPacket({String batch = 'Mojosari Maret'}) => RecordsPacket(
  batch: batch,
  ageWeeks: 33,
  liveBirds: 412,
  hdp7: 61.5,
  change: 'turun 8,0 poin',
  days: const [
    (date: '9 Mar', layPct: 61.5, eggs: 61, feedKg: 16.25, deaths: 0),
    (date: '10 Mar', layPct: null, eggs: null, feedKg: null, deaths: null),
  ],
  check: (
    cause: 'Pakan diganti mendadak (Sukamaju)',
    confidence: null,
    steps: [(title: 'Ganti pelan', plan: 'Campur selama 7 hari.')],
  ),
);
