// O-02 R4 (T3-04) contract tests of the answer on the replies recorded from the
// service with prompt and schema version 1 (spike/gemini/
// record_answer_test.dart), of every check falling back to the template, and of
// the paths that never reach the model. Other replies here are SYNTHETIC.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/domain/orchestrator/case_pipeline.dart';
import 'package:sobat_bebek/domain/orchestrator/facts_packet.dart';
import 'package:sobat_bebek/features/chat/answer_facts.dart';
import 'package:sobat_bebek/features/chat/answer_service.dart';
import 'package:sobat_bebek/llm/answer_checks.dart';
import 'package:sobat_bebek/llm/prompts/answer_v1.dart';
import 'package:sobat_bebek/llm/safety_filter.dart';

import '../support/answer_seed.dart';
import '../support/llm_fake.dart';
import '../support/record_app.dart';

/// A reply, marked SYNTHETIC: [json] as the model's.
Reply _reply(Object? json) => answer(
  200,
  jsonEncode({
    'candidates': [
      {
        'content': {
          'parts': [
            {'text': jsonEncode(json)},
          ],
        },
        'finishReason': 'STOP',
      },
    ],
  }),
);

const _summary = 'Untuk {{cohort}}, dugaan utamanya {{C2}}.';
const _signs = 'Tanda yang tercatat: {{E9}}; {{E1}}.';

/// Wording that passes for the case "switch": cause C2, signs E9 and E1. [and]
/// follows the signs.
Map<String, Object?> _good({
  String summary = _summary,
  String explanation = _signs,
  String and = '',
  List<int> cited = const [],
  bool missing = false,
}) => {
  'ringkasan': summary,
  'penjelasan': and.isEmpty ? explanation : '$explanation $and',
  'kutipan': cited,
  'tidak_ada_di_dokumen': missing,
};

Map<String, dynamic> get _terms =>
    (jsonDecode(File('assets/params/blocklist_v2.json').readAsStringSync())
            as Map<String, dynamic>)['terms']
        as Map<String, dynamic>;

/// A word of the shipped blocklist, read from it so that none is written here.
String _listed(String category) =>
    (_terms[category] as List<dynamic>).first as String;

/// The packet of the case "switch", for the checks alone.
const _packet = FactsPacket(
  slots: {
    'cohort': (meaning: 'm', text: 'Kandang A'),
    'n:hdp7': (meaning: 'm', text: '61,4%'),
    'n:d_hdp7': (meaning: 'm', text: 'turun 8,6 poin'),
    'C2': (meaning: 'm', text: 'Dampak pakan yang diganti mendadak'),
    'E9': (meaning: 'm', text: 'Pakan diganti mendadak'),
    'E1': (meaning: 'm', text: 'Persentase bertelur turun mendadak'),
  },
  cause: 'C2',
  signs: ['E9', 'E1'],
  confidence: null,
);

AnswerFault? _check({String summary = _summary, String explanation = _signs}) =>
    checkAnswer(
      (
        summary: summary,
        explanation: explanation,
        cited: const [],
        notInDocuments: true,
      ),
      _packet,
      rules: answerRules(),
      blocklist: diskBlocklist(),
    );

final _digit = RegExp(r'\p{N}', unicode: true);

Future<AnswerSeed> _seed(String name, {bool settle = true}) async {
  final seed = await seedAnswer(name, settle: settle);
  addTearDown(seed.db.close);
  return seed;
}

Future<(CaseAnswer, FakeAdapter)> _ask(
  AnswerSeed seed,
  List<Reply> replies, {
  String? key = testKey,
  bool exhausted = false,
  List<AnswerSource>? sources,
}) async {
  final network = FakeAdapter([...replies]);
  final answer = await answerService(
    seed,
    fakeLlm(seed.db, network, key: key, exhausted: exhausted),
  ).answer(seed.caseId, sources: sources ?? seed.sources);
  return (answer, network);
}

Future<List<AuditEntry>> _answers(AppDatabase db) async => [
  for (final e in await db.select(db.auditEntries).get())
    if (e.kind.startsWith('answer_')) e,
];

/// What the template shows, whole: it needs no model.
void _isTemplate(AdviceAnswer a, String reason) {
  expect(a.fallback, reason);
  expect(a.model, isNull);
  expect(
    a.summary,
    'Dugaan utama untuk Kandang A: dampak pakan yang diganti mendadak.',
  );
  expect(
    a.explanation,
    'Tanda yang mendukung dugaan ini: pakan diganti mendadak; persentase '
    'bertelur turun mendadak.',
  );
  expect(a.facts.first, '% bertelur (rata-rata 7 hari): 61,4%');
  expect(
    a.facts,
    contains('Perubahan % bertelur dari seminggu sebelumnya: turun 8,6 poin'),
  );
  expect(a.facts, contains('Pakan pada tanggal data: belum diketahui'));
  // The summary names the cause already.
  expect(a.facts.join(), isNot(contains('pakan yang diganti')));
  expect(a.steps.map((s) => s.rank), [1, 2, 3]);
  expect(a.steps.first.title, 'Kembali ke pakan lama secara bertahap');
  expect(a.steps.first.plan, contains('hari ke-7 dan ke-14'));
  expect(a.notes, contains(l10n.answerNoSource));
  expect(a.notes.join(), contains(l10n.signsUncheckedBody));
}

void main() {
  for (final name in answerCases.keys) {
    test('O-02 recorded answer "$name" passes and is filled', () async {
      final sample = jsonDecode(
        fixture('answer_v${answerPromptVersion}_$name'),
      ) as Map<String, dynamic>;
      final seed = await _seed(name);
      final (result, network) = await _ask(seed, [
        answer(200, jsonEncode(sample['response'])),
      ]);

      final sent = jsonDecode(network.bodies.single) as Map<String, dynamic>;
      expect(
        jsonDecode(sent['contents'][0]['parts'][0]['text'] as String),
        sample['input'],
        reason: 'the packet changed: record the fixtures again',
      );
      // No farm, cohort name or id leaves the phone.
      for (final private in ['Uji', 'Kandang A', seed.farm, seed.caseId]) {
        expect(network.bodies.single, isNot(contains(private)));
      }
      final shown = result as AdviceAnswer;
      expect(shown.fallback, isNull);
      expect(shown.model, shippedLlmParams().flashLiteModel);
      expect('${shown.summary} ${shown.explanation}', isNot(contains('{')));
      expect(shown.facts.first, startsWith('Dugaan penyebab menurut aplikasi'));
      final view = await seed.cases.view(seed.caseId, cohortFallback: '-');
      expect(shown.steps.map((s) => s.title), view.actions.map((a) => a.title));
      final entry = (await _answers(seed.db)).single;
      expect((entry.kind, entry.refId), (answerModelKind, seed.caseId));
      expect(entry.paramVersion, startsWith('answer_prompt:1,answer:1,bn:2'));
    });
  }

  test('O-02 wording that passes: the app fills the facts and order', () async {
    final seed = await _seed('switch');
    final (result, _) = await _ask(seed, [
      _reply(
        _good(
          and:
              'Rata-rata persentase bertelur: {{n:hdp7}} . Perubahan dari '
              'pekan sebelumnya: {{n:d_hdp7}}.',
        ),
      ),
    ]);
    // A space before a mark is not part of a label's sentence.
    _isTemplate(result as AdviceAnswer, AnswerFault.placeholder.name);

    final (again, _) = await _ask(seed, [
      _reply(
        _good(
          and:
              'Rata-rata persentase bertelur: {{n:hdp7}}. Perubahan dari '
              'pekan sebelumnya: {{n:d_hdp7}}.',
        ),
      ),
    ]);
    final shown = again as AdviceAnswer;
    expect(shown.fallback, isNull);
    expect(
      shown.summary,
      'Untuk Kandang A, dugaan utamanya dampak pakan yang diganti mendadak.',
    );
    expect(
      shown.explanation,
      'Tanda yang tercatat: pakan diganti mendadak; persentase bertelur turun '
      'mendadak. Rata-rata persentase bertelur: 61,4%. Perubahan dari pekan '
      'sebelumnya: turun 8,6 poin.',
    );
    expect(
      shown.facts.first,
      'Dugaan penyebab menurut aplikasi: Dampak pakan yang diganti mendadak',
    );
    // Missing data reads as unknown, never as zero.
    expect(shown.facts, contains('Pakan pada tanggal data: belum diketahui'));
    expect(
      shown.facts,
      contains(
        '% bertelur dibanding kurva perkiraan (saat pemeriksaan dibuka): '
        'belum diketahui',
      ),
    );
    expect(shown.steps.map((s) => s.rank), [1, 2, 3]);
    expect(shown.steps.first.title, 'Kembali ke pakan lama secara bertahap');
    // Every digit shown comes from a value the app filled in.
    final rest = '${shown.summary} ${shown.explanation}'
        .replaceAll('turun 8,6 poin', '')
        .replaceAll('61,4%', '');
    expect(_digit.hasMatch(rest), isFalse);
  });

  final failing = <String, (Map<String, Object?>, AnswerFault)>{
    'an extra field': ({..._good(), 'langkah': <Object>[]}, AnswerFault.schema),
    'an empty text': (_good(summary: ' '), AnswerFault.schema),
    'a long text': (_good(and: 'ini ' * 200), AnswerFault.length),
    for (final (name, json) in [
      ('an unknown placeholder', _good(and: 'Ini {{n:untung}}.')),
      ('a number not sent', _good(and: 'Ini {{n:live}}.')),
      ('a cause not in the packet', _good(and: 'Ini {{C4}}.')),
      ('an action', _good(summary: 'Dugaan {{C2}} untuk {{A3}}.')),
      ('a sign in the summary', _good(summary: 'Dugaan {{C2}}, {{E1}}.')),
      ('the cause in the explanation', _good(and: 'Dugaan {{C2}}.')),
      ('a placeholder twice', _good(summary: 'Dugaan {{C2}} yaitu {{C2}}.')),
      ('the cause left out', _good(summary: 'Dugaan untuk {{cohort}}.')),
      ('the signs left out', _good(explanation: 'Ini masih perkiraan umum.')),
      ('a number without its label', _good(and: 'Ini {{n:hdp7}}.')),
      (
        'a number after another label',
        _good(and: 'Perubahan dari pekan sebelumnya: {{n:hdp7}}.'),
      ),
      (
        'a labelled number inside a sentence',
        _good(and: 'Untuk Rata-rata persentase bertelur: {{n:hdp7}}.'),
      ),
      (
        'a labelled number with more after it',
        _good(and: 'Rata-rata persentase bertelur: {{n:hdp7}} umum.'),
      ),
      (
        'a number in the summary',
        _good(
          summary: 'Dugaan {{C2}}. Rata-rata persentase bertelur: {{n:hdp7}}.',
        ),
      ),
    ])
      name: (json, AnswerFault.placeholder),
    for (final (name, text) in [
      ('a digit', 'Ini 3.'),
      ('an Arabic digit', 'Ini ٣.'),
      ('a full-width digit', 'Ini ３.'),
      ('a superscript', 'Ini².'),
      ('a fraction', 'Ini ½.'),
      ('a Roman numeral character', 'Ini Ⅳ.'),
    ])
      name: (_good(and: text), AnswerFault.number),
    for (final (name, text) in [
      ('a lookalike letter', 'Іni umum.'),
      ('a hidden character', 'I\u200bni umum.'),
      ('a percent sign', 'Ini %.'),
      ('a stray brace', 'Ini {umum}.'),
      ('a line break', 'Ini\numum.'),
      ('a web address', 'Ini https://x.'),
      ('an apostrophe', "Ini umu'm."),
      ('a question', 'Ini umum?'),
    ])
      name: (_good(and: text), AnswerFault.character),
    for (final category in ['antibiotic', 'drug', 'dose'])
      'a listed $category word': (
        _good(and: 'Untuk ${_listed(category)}.'),
        AnswerFault.unsafe,
      ),
    'a link': (_good(and: 'Untuk contoh.com.'), AnswerFault.wording),
    'a cause in its own words': (
      _good(and: 'Mungkin penyakit.'),
      AnswerFault.wording,
    ),
    'a negated cause': (
      _good(summary: 'Dugaan {{C2}} tidak berlaku.'),
      AnswerFault.wording,
    ),
    'a prefix glued to a placeholder': (
      _good(summary: 'Dugaan se{{C2}}.'),
      AnswerFault.wording,
    ),
    'a cause not called a guess': (
      _good(summary: 'Untuk {{cohort}}, utamanya {{C2}}.'),
      AnswerFault.hedge,
    ),
    'a source not in the packet': (_good(cited: [1]), AnswerFault.citation),
  };
  for (final MapEntry(key: name, value: (json, fault)) in failing.entries) {
    test('O-02 $name: the template, ${fault.name} logged', () async {
      final seed = await _seed('switch');
      final (result, _) = await _ask(seed, [_reply(json)]);
      _isTemplate(result as AdviceAnswer, fault.name);
      final entry = (await _answers(seed.db)).single;
      expect(entry.kind, '$answerTemplateKind${fault.name}');
    });
  }

  test('O-02 the checks alone pass what the prompt asks for', () {
    expect(_check(), isNull);
    expect(
      _check(
        summary: 'Kemungkinan utama untuk {{cohort}} adalah {{C2}}.',
        explanation: 'Dugaan ini masih perkiraan umum. $_signs',
      ),
      isNull,
    );
  });

  // Each reply below once reached, or could reach, the screen (T3-04 review).
  const probes = {
    'numbers in words': [
      'Diduga seperlima itik terdampak.',
      'Diduga sepersepuluh itik terdampak.',
      'Cek tiga kali.',
      'Cek duabelas kali.',
      'Cek d u a kali.',
      'Cek d.u.a kali.',
      'Cek telu kali.',
      'Cek seminggu lagi.',
      'Hasil telur nihil.',
      'Cek lagi lusa.',
      'Check twice.',
      'Check twenty birds.',
      'Check a dozen birds.',
      'Kira kira duapertiga itik.',
      'Tahap IV.',
      'Tahap V.',
      'Cek sepasang itik.',
      'Hampir seluruh itik.',
    ],
    'app numbers put to another use': [
      'Lanjutkan langkah ini selama {{n:age_wk}}.',
      'Ulangi setiap {{n:check_day_first}}.',
      'Sisakan {{n:live}} saja.',
      'Tunggu {{n:d_hdp7}}.',
      'Hasilnya naik {{n:d_hdp7}}.',
    ],
    'causes and actions in other words': [
      'Itik sebaiknya dipindah ke kandang lain.',
      'Kasih itik dedaunan segar setiap pagi.',
      'Sediakan kolam untuk berenang.',
      'Keong sawah bisa ditambahkan sedikit.',
      'Lebih baik berganti ke bekatul.',
      'Biasanya karena musim pancaroba.',
      'Kemungkinan ada mikotoksin.',
      'Mungkin ada wabah di sekitar.',
      'Kandangkan itik lebih awal.',
      'Give the ducks fresh water and clean the pen.',
      'Feed them more rice bran.',
      'Mungkin penyaki.t.',
      'Mungkin penya--kit.',
      'Mungkin penya- kit.',
      'Mungkin penya kit.',
      'Sebaiknya istirahatkan itik.',
      'Biarkan saja.',
      'Itik Anda aman.',
    ],
    'steps dropped or reordered': [
      'Lewati langkah ini.',
      'Langkah ini opsional.',
      'Kerjakan ini lebih dulu sebelum yang lain.',
      'Langkah ini kurang penting.',
    ],
    'the cause or the vet waved away': [
      'Namun itu tidak tepat.',
      '\ntidak berlaku.',
      'Apakah ini? Tidak.',
      'Dugaan ini keliru dan kecil kemungkinannya.',
      'Tanda lain tidak terlihat.',
      'Bantuan petugas belum diperlukan.',
      'Ke dokter hewan\nbelum perlu.',
      'Tanda itu tidak berarti apa apa.',
      'Telur makin sedikit.',
    ],
  };
  for (final MapEntry(key: category, value: texts) in probes.entries) {
    test('O-02 $category: refused in either text', () {
      for (final text in texts) {
        expect(
          _check(summary: '$_summary $text'),
          isNotNull,
          reason: 'summary: $text',
        );
        expect(
          _check(explanation: '$_signs $text'),
          isNotNull,
          reason: 'explanation: $text',
        );
      }
    });
  }

  test('R4 a listed word, whole or split, is refused', () {
    for (final MapEntry(key: category, value: words) in _terms.entries) {
      for (final (i, word) in (words as List<dynamic>).cast<String>().indexed) {
        final mid = word.length ~/ 2;
        final (head, tail) = (word.substring(0, mid), word.substring(mid));
        final last = word.length - 1;
        for (final (j, text) in [
          word,
          '${word.substring(0, last)}.${word.substring(last)}',
          for (final cut in ['--', '- ', ' ', '\n', '-', '…', '.'])
            '$head$cut$tail',
        ].indexed) {
          // No word is named in the output.
          final reason = '$category #$i, form $j';
          expect(
            _check(summary: '$_summary Untuk $text.'),
            isNotNull,
            reason: reason,
          );
          expect(
            _check(explanation: '$_signs Untuk $text.'),
            isNotNull,
            reason: reason,
          );
        }
      }
    }
  });

  for (final (name, replies, key, exhausted, reason) in [
    ('offline', [offline], testKey, false, 'network'),
    ('without a key', <Reply>[], null, false, 'noKey'),
    ('out of calls', <Reply>[], testKey, true, 'quota'),
    (
      'after a 429',
      [answer(429, fixture('error_429'))],
      testKey,
      false,
      'quota',
    ),
    (
      'after a 503',
      [answer(503, fixture('error_503'))],
      testKey,
      false,
      'server',
    ),
    (
      'after text that is not JSON',
      [answer(200, fixture('generate_invalid_json'))],
      testKey,
      false,
      'invalidResponse',
    ),
    (
      'after a refusal',
      [answer(200, fixture('generate_blocked'))],
      testKey,
      false,
      'blocked',
    ),
  ]) {
    test('O-02 $name: the whole template answer', () async {
      final seed = await _seed('switch');
      final (result, _) = await _ask(
        seed,
        replies,
        key: key,
        exhausted: exhausted,
      );
      _isTemplate(result as AdviceAnswer, reason);
      expect(
        (await _answers(seed.db)).single.kind,
        '$answerTemplateKind$reason',
      );
    });
  }

  test('O-02 cited sources are only those of the packet', () async {
    final seed = await _seed('switch');
    const other = (id: 7, title: 'Catatan lain', section: 'Umum', text: 'Isi.');
    final blocked = (
      id: 9,
      title: 'Selebaran',
      section: 'Umum',
      text: 'Pakai ${_listed('drug')}.',
    );
    final (result, network) = await _ask(
      seed,
      [
        _reply(_good(cited: [7])),
      ],
      sources: [testSource, other, blocked],
    );
    expect((result as AdviceAnswer).sources, [other]);
    expect(result.notes, isNot(contains(l10n.answerNoSource)));
    // Hard rule 3: a blocked passage is neither sent nor citable.
    expect(network.bodies.single, isNot(contains('Selebaran')));

    for (final json in [
      _good(cited: [9]),
      _good(cited: [7, 7]),
      _good(cited: [7], missing: true),
    ]) {
      final (refused, _) = await _ask(
        seed,
        [_reply(json)],
        sources: [other, blocked],
      );
      expect((refused as AdviceAnswer).fallback, AnswerFault.citation.name);
      // The template lists what the packet holds.
      expect(refused.sources, [other]);
    }
  });

  test('K-02 an open question: the template, and no call', () async {
    final seed = await _seed('drop', settle: false);
    final (result, network) = await _ask(seed, []);
    final shown = result as AdviceAnswer;
    expect(shown.fallback, questionReason);
    expect(shown.question, isNotNull);
    expect(network.requests, isEmpty);
  });

  test('R4 a referred case never reaches the model', () async {
    final seed = await _seed('switch');
    await seed.cases.reportSigns(seed.caseId, (
      nerve: true,
      bleeding: null,
      breathing: null,
      asksForTreatment: null,
    ));
    final (result, network) = await _ask(seed, []);
    expect((result as ReferredAnswer).caseId, seed.caseId);
    expect(network.requests, isEmpty);
    expect((await _answers(seed.db)).single.kind, answerReferralKind);
  });

  test('R4 a sign not yet judged, or not taken in, sends to the vet', () async {
    final seed = await _seed('switch');
    final network = FakeAdapter([]);
    final unjudged = await answerService(
      seed,
      fakeLlm(seed.db, network),
    ).answer(seed.caseId, unjudged: () => {seed.caseId: null});
    expect(unjudged, isA<ReferredAnswer>());

    await seed.db.caseDao.edit(
      seed.caseId,
      CasesCompanion(
        signsJson: Value(
          jsonEncode(
            signsJson((
              nerve: null,
              bleeding: true,
              breathing: null,
              asksForTreatment: null,
            )),
          ),
        ),
      ),
    );
    final (result, _) = await _ask(seed, []);
    expect(result, isA<ReferredAnswer>());
    expect(network.requests, isEmpty);
  });

  test('R4 a sign reported while the model answers wins', () async {
    final seed = await _seed('switch');
    final (result, _) = await _ask(seed, [
      () async {
        await seed.cases.reportSigns(seed.caseId, (
          nerve: null,
          bleeding: null,
          breathing: true,
          asksForTreatment: null,
        ));
        return _reply(_good())();
      },
    ]);
    expect(result, isA<ReferredAnswer>());
  });

  test('R4 a report not taken in while the model answers wins', () async {
    final seed = await _seed('switch');
    var held = <String, ReportedSigns?>{};
    final network = FakeAdapter([
      () async {
        held = {seed.caseId: null};
        return _reply(_good())();
      },
    ]);
    final result = await answerService(
      seed,
      fakeLlm(seed.db, network),
    ).answer(seed.caseId, unjudged: () => held);
    expect(result, isA<ReferredAnswer>());
    expect(network.requests, hasLength(1));
  });

  test('R4 signs stored while the model answers win', () async {
    final seed = await _seed('switch');
    final (result, _) = await _ask(seed, [
      () async {
        await seed.db.caseDao.edit(
          seed.caseId,
          CasesCompanion(
            signsJson: Value(
              jsonEncode(
                signsJson((
                  nerve: true,
                  bleeding: null,
                  breathing: null,
                  asksForTreatment: null,
                )),
              ),
            ),
          ),
        );
        return _reply(_good())();
      },
    ]);
    expect(result, isA<ReferredAnswer>());
  });

  test('O-02 a case judged again meanwhile drops the wording', () async {
    final seed = await _seed('unpriced');
    final (result, _) = await _ask(seed, [
      () async {
        await seed.db.farmDao.edit(
          seed.farm,
          const FarmsCompanion(eggPriceRp: Value(2000)),
        );
        await seed.cases.advance();
        return _reply(_good())();
      },
    ]);
    expect((result as AdviceAnswer).fallback, staleReason);
  });

  test('R3 a case that cannot be read sends to the vet', () async {
    final seed = await _seed('switch');
    await seed.db.caseDao.edit(
      seed.caseId,
      const CasesCompanion(paramVersion: Value('bn:99')),
    );
    final (result, network) = await _ask(seed, []);
    expect(result, isA<UnjudgedAnswer>());
    expect(network.requests, isEmpty);
  });

  test('O-02 wording is not shown without its audit entry', () async {
    final seed = await _seed('switch');
    await seed.db.customStatement(
      'CREATE TRIGGER noaudit BEFORE INSERT ON audit_log '
      "WHEN NEW.kind LIKE 'answer_%' BEGIN SELECT RAISE(ABORT, 'no'); END",
    );
    final (result, _) = await _ask(seed, [_reply(_good())]);
    _isTemplate(result as AdviceAnswer, 'internal');
  });

  test('O-02 filling keeps the case of a sentence', () {
    const packet = FactsPacket(
      slots: {
        'C2': (meaning: 'x', text: 'Dampak itu'),
        'cohort': (meaning: 'x', text: 'kandang b'),
      },
      cause: 'C2',
      signs: [],
      confidence: null,
    );
    expect(
      packet.fill('{{cohort}} diduga {{C2}} . {{C2}} .'),
      'Kandang b diduga dampak itu. Dampak itu.',
    );
    expect(() => packet.fill('{{C9}}'), throwsStateError);
  });

  test('O-02 broken answer rules are refused, never empty', () {
    final json = jsonDecode(
      File('assets/params/answer_v1.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final broken in [
      for (final key in json.keys.where((k) => k != 'note'))
        {...json}..remove(key),
      {...json, 'allowed_words': <Object>[]},
      {...json, 'hedge_words': <Object>[]},
      {
        ...json,
        'hedge_words': ['barangkali'],
      },
      {...json, 'number_labels': <String, dynamic>{}},
    ]) {
      expect(() => AnswerRules.fromJson(broken), throwsFormatException);
    }
  });

  test('O-02 the prompt and the allowed words agree', () {
    final rules = answerRules();
    // Every pattern the prompt asks for.
    for (final pattern in [
      'Untuk {{cohort}}, dugaan utamanya [penyebab].',
      'Tanda yang tercatat: [tanda]; [tanda].',
      'Tanda yang tercatat: [tanda].',
      'Dugaan ini masih perkiraan umum.',
    ]) {
      expect(answerInstruction, contains(pattern));
      expect(
        onlyAllowedWords(
          pattern.replaceAll(RegExp(r'\[\w+\]'), '{{x}}'),
          rules.allowedWords,
        ),
        isTrue,
        reason: pattern,
      );
    }
    for (final MapEntry(:key, :value) in rules.numberLabels.entries) {
      expect(answerInstruction, contains('$value {{$key}}.'));
      expect(answerNumberMeanings, contains(key));
    }
    expect(rules.numberLabels.keys, answerNumberMeanings.keys);
  });
}
