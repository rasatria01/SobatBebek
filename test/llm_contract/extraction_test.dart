// M-03 R4 (T3-03) contract tests of extraction on the answers recorded from the
// service with prompt and schema version 1 (spike/gemini/
// record_extraction_test.dart), and of the pick-list fallback.
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';
import 'package:sobat_bebek/data/database.dart';
import 'package:sobat_bebek/data/extraction_service.dart';
import 'package:sobat_bebek/domain/evidence/extraction.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/llm/gemini_client.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/llm/quota_guard.dart';
import 'package:sobat_bebek/llm/schemas/extraction_v1.dart';

import '../support/llm_fake.dart';
import '../support/record_app.dart';

const _key = 'TEST-ONLY-NOT-A-REAL-KEY-0001';

typedef _Facts = ({
  MessageIntent intent,
  Set<Symptom> symptoms,
  Set<RedFlag> model,
  Set<RedFlag> found, // words and model together
  String? cohort,
  int? since,
  Set<RecentChange> changes,
});

_Facts _facts({
  MessageIntent intent = MessageIntent.reportProblem,
  Set<Symptom> symptoms = const {},
  Set<RedFlag> flags = const {},
  String? cohort,
  int? since,
  Set<RecentChange> changes = const {},
}) => (
  intent: intent,
  symptoms: symptoms,
  model: flags,
  found: flags,
  cohort: cohort,
  since: since,
  changes: changes,
);

/// What the recorded answers say, by fixture number.
final _recorded = <int, _Facts>{
  1: _facts(cohort: 'Kandang B', since: 3),
  2: _facts(since: 7, changes: {RecentChange.feedSudden}),
  3: _facts(
    symptoms: {Symptom.lethargy, Symptom.diarrhoea, Symptom.lessAppetite},
    since: 1,
  ),
  4: _facts(flags: {RedFlag.nerve}),
  5: _facts(flags: {RedFlag.bleeding}),
  6: _facts(flags: {RedFlag.breathing}),
  7: _facts(flags: {RedFlag.suddenDeath}, cohort: 'kandang utara', since: 0),
  8: _facts(
    intent: MessageIntent.askQuestion,
    flags: {RedFlag.asksForTreatment},
  ),
  9: _facts(),
  10: _facts(
    intent: MessageIntent.other,
    since: 5,
    changes: {RecentChange.feedGradual},
  ),
  11: _facts(intent: MessageIntent.askQuestion),
  12: _facts(
    symptoms: {
      Symptom.discharge,
      Symptom.ruffledFeathers,
      Symptom.lessAppetite,
    },
  ),
  13: _facts(intent: MessageIntent.recordData),
  14: _facts(since: 1, changes: {RecentChange.disturbance}),
  15: _facts(flags: {RedFlag.nerve}),
  16: _facts(changes: {RecentChange.weather}),
  17: _facts(intent: MessageIntent.other),
};

({String message, String response}) _sample(int number) {
  final json = jsonDecode(
    fixture('extract_v1_${'$number'.padLeft(2, '0')}'),
  ) as Map<String, dynamic>;
  return (
    message: json['message'] as String,
    response: jsonEncode(json['response']),
  );
}

/// An answer, marked SYNTHETIC: [text] as the model's.
String _answer(String text) => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': text},
        ],
      },
      'finishReason': 'STOP',
    },
  ],
});

const _quiet = {
  'intent': 'other',
  'symptoms': <String>[],
  'red_flags': <String>[],
  'cohort': null,
  'since_days': null,
  'recent_changes': <String>[],
};

final _words = RedFlagWords.fromJson(
  jsonDecode(File('assets/params/redflags_v2.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  late AppDatabase db;
  late String farm;
  late String cohortB;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);
    final store = await newFarm(db, diskParams());
    farm = store.farmId;
    await newCohort(store);
    cohortB = await newCohort(store, name: 'Kandang B');
  });

  ExtractionService service(
    FakeAdapter network, {
    String? key = _key,
    bool exhausted = false,
  }) => ExtractionService(
    db,
    farmId: farm,
    llm: GeminiClient(
      guard: QuotaGuard(
        db,
        params: shippedLlmParams(),
        paramVersion: 1,
        forcedExhausted: exhausted,
      ),
      readKey: () async => key,
      adapter: network,
      logger: Logger(sink: (_) {}),
    ),
    words: _words,
    blocklist: diskBlocklist(),
    log: Logger(sink: (_) {}),
  );

  for (final MapEntry(key: number, value: want) in _recorded.entries) {
    test('M-03 recorded answer $number reads as its facts', () async {
      final sample = _sample(number);
      final network = FakeAdapter([answer(200, sample.response)]);
      final read = await service(network).read(sample.message);

      expect(read.failure, isNull);
      final got = read.extraction!;
      expect(got.intent, want.intent);
      expect(got.symptoms, want.symptoms);
      expect(got.redFlags, want.model);
      expect(got.cohort, want.cohort);
      expect(got.sinceDays, want.since);
      expect(got.changes, want.changes);
      expect(read.redFlags, want.found);
      expect(read.cohortId, number == 1 ? cohortB : isNull);
    });
  }

  test('M-03 only the message is sent: no farm, cohorts or records', () async {
    final network = FakeAdapter([answer(200, _answer(jsonEncode(_quiet)))]);
    await service(network).read('Telur turun.');
    final sent = jsonDecode(network.bodies.single) as Map<String, dynamic>;
    expect(sent['contents'], [
      {
        'role': 'user',
        'parts': [
          {'text': 'Telur turun.'},
        ],
      },
    ]);
    for (final private in ['Uji', 'Kandang A', 'Kandang B', farm]) {
      expect(network.bodies.single, isNot(contains(private)));
    }
  });

  test('M-03 the message, its facts and the audit entry are kept', () async {
    final sample = _sample(2);
    final read = await service(FakeAdapter([answer(200, sample.response)]))
        .read(sample.message);

    final message = (await db.messageDao.all()).single;
    expect(message.id, read.messageId);
    expect(message.body, sample.message);
    final row = (await db.extractionDao.all()).single;
    expect((row.messageId, row.valid), (message.id, true));
    expect(
      parseExtraction(jsonDecode(row.json!))!.saysSuddenFeedChange,
      isTrue,
    );
    final audit = (await db.select(db.auditEntries).get())
        .where((e) => e.kind == extractionKind)
        .single;
    expect(audit.refId, message.id);
    expect(audit.paramVersion, 'extract:1,redflags:2');
    expect(audit.model, shippedLlmParams().flashLiteModel);
    expect(await db.caseDao.all(), isEmpty);
  });

  /// Everything that leaves no usable answer: the pick lists, and the red flag
  /// in the words all the same.
  const message = 'Ada itik yang kejang.';
  for (final (name, replies, key, exhausted, failure) in [
    ('offline', [_offline], _key, false, LlmFailure.network),
    ('without a key', <Reply>[], null, false, LlmFailure.noKey),
    ('out of calls', <Reply>[], _key, true, LlmFailure.quota),
    (
      'after text that is not JSON',
      [answer(200, fixture('generate_invalid_json'))],
      _key,
      false,
      LlmFailure.invalidResponse,
    ),
    (
      'after JSON of another shape',
      [answer(200, _answer('{"intent": "other"}'))],
      _key,
      false,
      LlmFailure.invalidResponse,
    ),
  ]) {
    test('M-03 R4 $name: pick lists, red flag still found', () async {
      final read = await service(
        FakeAdapter([...replies]),
        key: key,
        exhausted: exhausted,
      ).read(message);

      expect(read.extraction, isNull);
      expect(read.failure, failure);
      expect(read.redFlags, {RedFlag.nerve});
      expect((await db.messageDao.all()).single.body, message);
      final row = (await db.extractionDao.all()).single;
      expect((row.valid, row.json), (false, null));
    });
  }

  test('R4 a model that misses a sign does not unmake it', () async {
    final read = await service(
      FakeAdapter([answer(200, _answer(jsonEncode(_quiet)))]),
    ).read(message);
    expect(read.extraction!.redFlags, isEmpty);
    expect(read.redFlags, {RedFlag.nerve});
  });

  test('R4 a sign only the model names counts', () async {
    final read = await service(
      FakeAdapter([
        answer(
          200,
          _answer(
            jsonEncode({
              ..._quiet,
              'red_flags': ['bleeding'],
            }),
          ),
        ),
      ]),
    ).read('Itik saya aneh.');
    expect(read.redFlags, {RedFlag.bleeding});
  });

  test('R4 a red flag in an unusable answer is not thrown away', () async {
    final read = await service(
      FakeAdapter([
        answer(
          200,
          _answer(
            jsonEncode({
              ..._quiet,
              'red_flags': ['breathing', 'nonsense'],
              'since_days': -1,
            }),
          ),
        ),
      ]),
    ).read('Itik saya aneh.');
    expect(read.extraction, isNull);
    expect(read.redFlags, {RedFlag.breathing});
  });

  test('M-03 a cohort the message does not settle stays null', () async {
    final read = await service(FakeAdapter([_offline]))
        .read('Kandang A dan Kandang B telurnya turun.');
    expect(read.cohortId, isNull);
  });

  test('M-03 offline, the one cohort named is matched', () async {
    final read = await service(FakeAdapter([_offline]))
        .read('Telur di kandang b turun.');
    expect(read.cohortId, cohortB);
  });

  test('M-03 a long message is cut, its red flags are not', () async {
    final network = FakeAdapter([_offline]);
    final read = await service(network)
        .read('${'a ' * maxMessageRunes}itik kejang');
    expect(read.redFlags, {RedFlag.nerve});
    expect((await db.messageDao.all()).single.body, hasLength(maxMessageRunes));
  });

  test(
    'R4 a database that cannot be written still answers the flags',
    () async {
      await db.customStatement(
        'CREATE TRIGGER nosave BEFORE INSERT ON message '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      );
      final read = await service(FakeAdapter([_offline])).read(message);
      expect(read.messageId, isNull);
      expect(read.redFlags, {RedFlag.nerve});
      expect(await db.extractionDao.all(), isEmpty);
    },
  );

  test('M-03 the schema is checked field by field', () {
    expect(parseExtraction(_quiet), isNotNull);
    for (final bad in <Map<String, Object?>>[
      {..._quiet, 'extra': 1},
      {..._quiet}..remove('cohort'),
      {..._quiet, 'intent': 'diagnose'},
      {
        ..._quiet,
        'symptoms': ['egg_drop'],
      },
      {..._quiet, 'red_flags': 'nerve'},
      {..._quiet, 'since_days': '3'},
      {..._quiet, 'since_days': 2.5},
      {..._quiet, 'since_days': maxSinceDays + 1},
      {..._quiet, 'cohort': 'x' * (maxCohortRunes + 1)},
      {
        ..._quiet,
        'recent_changes': [1],
      },
    ]) {
      expect(parseExtraction(bad), isNull, reason: '$bad');
    }
    expect(parseExtraction({..._quiet, 'cohort': ' '})!.cohort, isNull);
  });
}

Future<ResponseBody> _offline() async => throw DioException.connectionError(
  requestOptions: RequestOptions(),
  reason: 'offline',
);
