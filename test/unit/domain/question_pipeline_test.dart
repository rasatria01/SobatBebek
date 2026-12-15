// O-02 R4 (T3-08, D-4): the order of the question pipeline, with steps that
// only note that they were taken.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/evidence/extraction.dart';
import 'package:sobat_bebek/domain/orchestrator/question_pipeline.dart';
import 'package:sobat_bebek/domain/photo/photo_rules.dart';
import 'package:sobat_bebek/domain/photo/photo_signs.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';
import 'package:sobat_bebek/domain/safety/send_gate.dart';

/// The steps that reach the network.
const _network = ['read model', 'photos', 'retrieve', 'answer'];

class _Steps implements QuestionSteps<String, String> {
  _Steps({
    this.words = const {},
    this.illness = false,
    this.cohorts = const ['a'],
    this.naming = const [],
    this.extraction,
    this.readFlags = const {},
    this.vet = const [],
    this.broken = false,
    this.holding = false,
    this.holdingOnly,
    this.found = RecordsReading.dropping,
    this.vetBroken = false,
    this.photos,
    this.readCohort,
  });

  /// The batch the model finds in the words, when the words only name it.
  final String? readCohort;

  /// What the photos show; null: they could not be read.
  final PhotoReading? photos;

  /// A hold is already in force.
  final bool holding;

  /// A hold is in force for this batch only.
  final String? holdingOnly;
  final RecordsReading found;

  /// The check for a case that sends to the vet fails.
  final bool vetBroken;

  final Set<RedFlag> words;
  final bool illness;
  final List<String> cohorts;

  /// The batch the words name.
  final List<String> naming;
  final Extraction? extraction;
  final Set<RedFlag> readFlags;

  /// What each check of the batch finds, in turn.
  final List<String?> vet;

  /// Everything but the words fails.
  final bool broken;
  final taken = <String>[];
  AnswerRequest<String>? asked;
  var _checks = 0;

  T _take<T>(String step, T value) {
    taken.add(step);
    if (broken) throw StateError(step);
    return value;
  }

  @override
  Screening screen(String text) => (flags: words, illness: illness);

  @override
  Future<List<String>> named(String text) async => _take('named', naming);

  @override
  Future<QuestionRead> read(String text, {required bool useModel}) async =>
      _take('read${useModel ? ' model' : ''}', (
        extraction: useModel ? extraction : null,
        redFlags: useModel ? readFlags : words,
        cohortId: useModel ? readCohort : null,
      ));

  @override
  Future<PhotoReading?> readPhotos() async => _take('photos', photos);

  @override
  Future<List<String>> activeCohorts() async => _take('cohorts', cohorts);

  @override
  Future<String> hold(Set<RedFlag> flags, String? cohortId) async =>
      _take('hold', 'hold');

  @override
  Future<String> signsCase(
    String holdId,
    String cohortId,
    Extraction? extraction,
  ) async => _take('signs', 'case');

  @override
  Future<bool> held(String? cohortId) async => _take(
    'held $cohortId',
    holding || (holdingOnly != null && holdingOnly == cohortId),
  );

  @override
  Future<String?> vetCase(String cohortId) async {
    if (vetBroken) throw StateError('vet');
    return _take('vet', _checks < vet.length ? vet[_checks++] : null);
  }

  @override
  Future<RecordsReading> records(
    String cohortId,
    Extraction? extraction,
  ) async => _take('records', found);

  @override
  Future<String> caseFor(String cohortId, Extraction? extraction) async =>
      _take('case', 'case');

  @override
  Future<String> retrieve(
    String? caseId,
    String text, {
    required bool fuller,
  }) async => _take('retrieve', 'sources');

  @override
  Future<String> answer(AnswerRequest<String> request) async {
    asked = request;
    return _take('answer', 'answer ${request.sources}');
  }
}

Extraction _extraction(
  MessageIntent intent, {
  Set<Symptom> symptoms = const {},
}) => Extraction(
  intent: intent,
  symptoms: symptoms,
  redFlags: const {},
  cohort: null,
  sinceDays: null,
  changes: const {},
);

void main() {
  bool sent(_Steps steps) => steps.taken.any(_network.contains);

  test('O-02 gate, extract, records, case, gate, retrieve, answer', () async {
    final steps = _Steps();
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect((outcome as QuestionAnswered).answer, 'answer sources');
    expect(steps.taken, [
      'named',
      'held a',
      'vet',
      'read model',
      'records',
      'case',
      'held a',
      'vet',
      'retrieve',
      'answer',
    ]);
    expect(steps.asked!.attached, 'a');
    expect(steps.asked!.caseId, 'case');
  });

  test('O-02 without a kandang no records are read or sent', () async {
    final steps = _Steps();
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionAnswered).cohortId, isNull);
    expect(steps.asked!.attached, isNull);
    expect(steps.asked!.records, isNull);
    expect(steps.taken, isNot(contains('records')));
    expect(steps.taken, isNot(contains('case')));
    // The only batch is still asked whether it must go to the vet.
    expect(steps.taken, contains('held a'));
  });

  test('O-02 a general question needs no batch at all', () async {
    for (final cohorts in [
      <String>[],
      ['a', 'b'],
    ]) {
      final steps = _Steps(cohorts: cohorts);
      expect(await runQuestion(steps, 'x'), isA<QuestionAnswered>());
    }
  });

  for (final (name, steps) in [
    ('a red flag', _Steps(words: {RedFlag.nerve})),
    ('a sick or dead duck', _Steps(illness: true)),
    ('a held kandang', _Steps(holding: true)),
    ('an open vet case', _Steps(vet: ['v'])),
    ('a check that fails', _Steps(vetBroken: true)),
  ]) {
    test('R4 O-02 $name: the vet, and nothing is sent', () async {
      final outcome = await runQuestion(steps, 'x', attached: 'a');
      expect((outcome as QuestionGated).unsent, isTrue);
      expect(sent(steps), isFalse, reason: '${steps.taken}');
    });
  }

  test('R4 O-02 every batch the words name is checked (M7)', () async {
    // "b" is held, the question is about "a" but names "b" too.
    final steps = _Steps(
      cohorts: ['a', 'b'],
      naming: ['a', 'b'],
      holdingOnly: 'b',
    );
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect(outcome, isA<QuestionGated>());
    expect((outcome as QuestionGated).cohortId, 'b');
    expect(sent(steps), isFalse);
    expect(steps.taken, containsAll(['held a', 'held b']));
  });

  test('O-02 a model that read nothing gets no answer call (M4)', () async {
    final steps = _Steps(); // the model gave no extraction
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect((outcome as QuestionAnswered).request.unread, isTrue);
    final read = _Steps(extraction: _extraction(MessageIntent.askQuestion));
    final ok = await runQuestion(read, 'x', attached: 'a');
    expect((ok as QuestionAnswered).request.unread, isFalse);
  });

  test('R4 O-02 a hold of every batch stops a general question', () async {
    final steps = _Steps(cohorts: ['a', 'b'], holding: true);
    expect(await runQuestion(steps, 'x'), isA<QuestionGated>());
    expect(steps.taken, contains('held null'));
    expect(sent(steps), isFalse);
  });

  test('R4 O-02 a kandang named in the words is checked first', () async {
    final steps = _Steps(cohorts: ['a', 'b'], naming: ['b'], vet: ['v']);
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionGated).cohortId, 'b');
    expect(sent(steps), isFalse);
  });

  test('R4 O-02 a flag of the words holds, then finds the case', () async {
    final steps = _Steps(words: {RedFlag.nerve});
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionGated).caseId, 'case');
    // The hold comes before the case of its signs.
    expect(steps.taken, ['named', 'cohorts', 'read', 'hold', 'signs']);
  });

  test('R4 O-02 sickness without a sign leaves no hold', () async {
    final steps = _Steps(illness: true);
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionGated).holdId, isNull);
    expect(steps.taken, isNot(contains('hold')));
  });

  test('R4 O-02 the words gate even if every other step fails', () async {
    final outcome = await runQuestion(
      _Steps(words: {RedFlag.bleeding}, broken: true),
      'x',
    );
    expect((outcome as QuestionGated).flags, {RedFlag.bleeding});
  });

  for (final (name, steps) in [
    ('a flag', _Steps(readFlags: {RedFlag.breathing})),
    (
      'a symptom',
      _Steps(
        extraction: _extraction(
          MessageIntent.reportProblem,
          symptoms: {Symptom.lethargy},
        ),
      ),
    ),
  ]) {
    test('R4 O-02 $name only the model reads: no answer call', () async {
      final outcome = await runQuestion(steps, 'x', attached: 'a');
      expect((outcome as QuestionGated).unsent, isFalse);
      expect(steps.taken, isNot(contains('answer')));
      expect(steps.taken, isNot(contains('retrieve')));
    });
  }

  test('R4 O-02 symptoms of the model are kept on a case', () async {
    final steps = _Steps(
      extraction: _extraction(
        MessageIntent.reportProblem,
        symptoms: {Symptom.diarrhoea},
      ),
      vet: [null, 'v'],
    );
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect((outcome as QuestionGated).caseId, 'v');
    expect(steps.taken, containsAllInOrder(['read model', 'case', 'vet']));
  });

  test('R4 O-02 a case that sends to the vet once opened', () async {
    final steps = _Steps(vet: [null, 'v']);
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect((outcome as QuestionGated).caseId, 'v');
    expect(steps.taken, isNot(contains('retrieve')));
  });

  group('M3 photos', () {
    final rules = PhotoRules.fromJson(
      jsonDecode(File('assets/params/photo_v1.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    PhotoReading reading(Map<String, double> signs) => PhotoReading.of([
      for (final e in signs.entries) (code: e.key, confidence: e.value),
    ], rules);

    test('M3 R4 a photo waits for the gates: held, nothing is sent', () async {
      final steps = _Steps(
        holding: true,
        photos: reading({'ruffled_feathers': 0.9}),
      );
      final outcome = await runQuestion(
        steps,
        'lihat ini',
        attached: 'a',
        photo: true,
      );
      expect(outcome, isA<QuestionGated>());
      expect(steps.taken, isNot(contains('photos')));
      expect(sent(steps), isFalse);
    });

    test('M3 R4 a red-flag sign at any confidence goes to the vet', () async {
      final steps = _Steps(photos: reading({'neck_twisted': 0.2}));
      final outcome = await runQuestion(
        steps,
        'lihat ini',
        attached: 'a',
        photo: true,
      );
      expect(outcome, isA<QuestionGated>());
      expect((outcome as QuestionGated).flags, {RedFlag.nerve});
      expect(steps.taken, containsAllInOrder(['photos', 'hold', 'signs']));
      expect(steps.taken, isNot(contains('answer')));
    });

    test('M3 a sure sign is a symptom of a sick duck: to the vet', () async {
      final steps = _Steps(photos: reading({'droppings_watery': 0.8}));
      final outcome = await runQuestion(
        steps,
        'kenapa telur turun',
        attached: 'a',
        photo: true,
      );
      expect(outcome, isA<QuestionGated>());
      expect(steps.taken, containsAllInOrder(['read model', 'photos', 'case']));
      expect(steps.taken, isNot(contains('answer')));
    });

    test('M3 R4 words naming a held batch stop the photo too', () async {
      // No kandang attached, two batches, and the held one only loosely named.
      final steps = _Steps(
        cohorts: const ['a', 'b'],
        holdingOnly: 'b',
        readCohort: 'b',
        photos: reading({'ruffled_feathers': 0.9}),
      );
      final outcome = await runQuestion(
        steps,
        'itik di kandang belakang lesu',
        photo: true,
      );
      expect(outcome, isA<QuestionGated>());
      expect((outcome as QuestionGated).cohortId, 'b');
      expect(steps.taken, isNot(contains('photos')));
      expect(steps.taken, isNot(contains('answer')));
    });

    test('M3 R4 red flags in the words stop the photo too', () async {
      final steps = _Steps(
        readFlags: {RedFlag.nerve},
        photos: reading({'ruffled_feathers': 0.9}),
      );
      final outcome = await runQuestion(
        steps,
        'leher itik terpuntir',
        attached: 'a',
        photo: true,
      );
      expect(outcome, isA<QuestionGated>());
      expect(steps.taken, isNot(contains('photos')));
    });

    test('M3 a sure sign with no kandang attached is still the vet', () async {
      final steps = _Steps(photos: reading({'droppings_watery': 0.8}));
      for (final text in ['', 'kenapa telur turun']) {
        final outcome = await runQuestion(steps, text, photo: true);
        expect(outcome, isA<QuestionGated>(), reason: text);
      }
      expect(steps.taken, isNot(contains('answer')));
    });

    test(
      'M3 a sign below the confidence is not evidence: it is answered',
      () async {
        final steps = _Steps(photos: reading({'droppings_watery': 0.5}));
        final outcome = await runQuestion(
          steps,
          'kenapa telur turun',
          attached: 'a',
          photo: true,
        );
        expect(outcome, isA<QuestionAnswered>());
      },
    );

    test('M3 a photo alone: no message is read, nothing is answered', () async {
      for (final photos in [
        null,
        PhotoReading.none,
        reading({'ruffled_feathers': 0.4}),
      ]) {
        final steps = _Steps(photos: photos);
        final outcome = await runQuestion(
          steps,
          '',
          attached: 'a',
          photo: true,
        );
        expect(outcome, isA<QuestionPhoto>());
        expect(steps.taken, isNot(contains('read model')));
        expect(steps.taken, isNot(contains('answer')));
      }
    });

    test(
      'M3 a photo that cannot be read: the words are still answered',
      () async {
        final steps = _Steps();
        final outcome = await runQuestion(
          steps,
          'kenapa telur turun',
          attached: 'a',
          photo: true,
        );
        expect(outcome, isA<QuestionAnswered>());
      },
    );
  });

  test('O-02 a message without a word asks no model', () async {
    for (final text in ['??!', '\u{1F986}\u{1F95A}']) {
      final steps = _Steps();
      expect(await runQuestion(steps, text), isA<QuestionNotAsked>());
      expect(steps.taken, ['read']);
    }
  });

  for (final records in [RecordsReading.missing, RecordsReading.quiet]) {
    test('O-02 records ${records.name}: answered without a case', () async {
      final steps = _Steps(found: records);
      await runQuestion(steps, 'x', attached: 'a');
      expect(steps.asked!.caseId, isNull);
      expect(steps.asked!.records, records);
      expect(steps.taken, isNot(contains('case')));
    });
  }

  test('O-02 a message that asks nothing gets no answer', () async {
    final steps = _Steps(extraction: _extraction(MessageIntent.recordData));
    final outcome = await runQuestion(steps, 'x', attached: 'a');
    expect((outcome as QuestionNotAsked).isRecordData, isTrue);
    expect(steps.taken, ['named', 'held a', 'vet', 'read model']);
  });
}
