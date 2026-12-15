// O-02 (D-4) records packet: the only records of the farm a question carries.
// The sheet that shows the farmer what is sent and the request are both made
// from this one object, and a reply may use no number that is not in it. No
// farm name or location; a blank value stays null, never 0. Pure Dart.

/// One day of a batch; what was not recorded is null.
typedef RecordDay = ({
  String date,
  double? layPct,
  int? eggs,
  double? feedKg,
  int? deaths,
});

/// The result of the app's own check, where there is a case.
typedef CheckResult = ({
  String cause,
  String? confidence,
  List<({String title, String plan})> steps,
});

/// [value] as written in Indonesian, with at most [decimals] decimals.
String idNumber(num value, {int decimals = 1}) {
  var text = value.toStringAsFixed(decimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return text.replaceAll('.', ',');
}

// Words of a farm name that name no farm in particular.
const _common = {
  'kandang',
  'peternakan',
  'ternak',
  'farm',
  'bebek',
  'itik',
  'usaha',
  'mitra',
  'kelompok',
  'petelur',
  'unit',
  'dagang',
};

class RecordsPacket {
  const RecordsPacket({
    required this.batch,
    required this.ageWeeks,
    required this.liveBirds,
    required this.hdp7,
    required this.change,
    required this.days,
    this.check,
  });

  final String batch;
  final int? ageWeeks;
  final int liveBirds;

  /// Laying % of the last 7 days, and its change in the app's words.
  final double? hdp7;
  final String? change;

  /// Oldest first, one for every day of the window.
  final List<RecordDay> days;
  final CheckResult? check;

  /// This packet with every whole-word [name] in its texts replaced by [by],
  /// for the farm name, which is never sent.
  RecordsPacket without(String name, String by) {
    final wanted = name.trim();
    if (wanted.isEmpty) return this;
    // The whole name, and each of its words that is not one any farm has.
    final words = {
      wanted,
      for (final w in wanted.split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
        if (w.runes.length >= 4 && !_common.contains(w.toLowerCase())) w,
    };
    final pattern = RegExp(
      '(?<![\\p{L}\\p{N}])(?:${words.map(RegExp.escape).join('|')})'
      '(?![\\p{L}\\p{N}])',
      caseSensitive: false,
      unicode: true,
    );
    String clean(String text) => text.replaceAll(pattern, by);
    return RecordsPacket(
      batch: clean(batch),
      ageWeeks: ageWeeks,
      liveBirds: liveBirds,
      hdp7: hdp7,
      change: change,
      days: days,
      check: switch (check) {
        null => null,
        final c => (
          cause: clean(c.cause),
          confidence: c.confidence,
          steps: [
            for (final s in c.steps)
              (title: clean(s.title), plan: clean(s.plan)),
          ],
        ),
      },
    );
  }

  /// What is sent, every number written as the farmer sees it.
  Map<String, Object?> toJson() => {
    'kelompok': batch,
    'umur_minggu': ageWeeks,
    'itik_hidup': liveBirds,
    'persen_bertelur_rata_rata_tujuh_hari': _percent(hdp7),
    'perubahan_dari_pekan_sebelumnya': change,
    'catatan_harian': [
      for (final d in days)
        {
          'tanggal': d.date,
          'persen_bertelur': _percent(d.layPct),
          'telur_butir': d.eggs,
          'pakan_kg': d.feedKg == null
              ? null
              : idNumber(d.feedKg!, decimals: 2),
          'itik_mati': d.deaths,
        },
    ],
    if (check case final c?)
      'pemeriksaan': {
        'dugaan': c.cause,
        'keyakinan': c.confidence,
        'langkah': [
          for (final s in c.steps) {'judul': s.title, 'rencana': s.plan},
        ],
      },
  };

  static String? _percent(double? value) =>
      value == null ? null : '${idNumber(value)}%';
}
