// O-02 (T3-08): the order of the question pipeline, with steps that only note
// that they were taken.
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/evidence/extraction.dart';
import 'package:sobat_bebek/domain/orchestrator/question_pipeline.dart';
import 'package:sobat_bebek/domain/reasoning/red_flags.dart';

class _Steps implements QuestionSteps<String, String> {
  _Steps({
    this.words = const {},
    this.cohorts = const ['a'],
    this.extraction,
    this.vet = const [],
    this.broken = false,
    this.holding = false,
    this.found = RecordsReading.dropping,
    this.vetBroken = false,
  });

  /// A hold is already in force.
  final bool holding;
  final RecordsReading found;

  /// The check for a case that sends to the vet fails.
  final bool vetBroken;

  final Set<RedFlag> words;
  final List<String> cohorts;
  final Extraction? extraction;

  /// What each check of the cohort finds, in turn.
  final List<String?> vet;

  /// Everything but the words fails.
  final bool broken;
  final taken = <String>[];
  var _checks = 0;

  T _take<T>(String step, T value) {
    taken.add(step);
    if (broken) throw StateError(step);
    return value;
  }

  @override
  Set<RedFlag> screen(String text) => words;

  @override
  Future<QuestionRead> read(String text, {required bool useModel}) async =>
      _take('read${useModel ? ' model' : ''}', (
        extraction: extraction,
        redFlags: words,
        cohortId: null,
      ));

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
  Future<bool> held(String? cohortId) async => _take('held', holding);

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
    String caseId,
    String text, {
    required bool fuller,
  }) async => _take('retrieve', 'sources');

  @override
  Future<String> answer(
    String caseId,
    String? sources, {
    required bool fuller,
    required bool noDrop,
  }) async => _take('answer', 'answer $sources');
}

Extraction _extraction(MessageIntent intent, {String? cohort}) => Extraction(
  intent: intent,
  symptoms: const {},
  redFlags: const {},
  cohort: cohort,
  sinceDays: null,
  changes: const {},
);

void main() {
  test('O-02 extract, gate, case, gate, retrieve, answer', () async {
    final steps = _Steps();
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionAnswered).answer, 'answer sources');
    expect(steps.taken, [
      'cohorts',
      'read model',
      'cohorts',
      'held',
      'vet',
      'records',
      'case',
      'vet',
      'retrieve',
      'answer',
    ]);
  });

  test('R4 O-02 a flag of the words gates before any model', () async {
    final steps = _Steps(words: {RedFlag.nerve});
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionGated).caseId, 'case');
    // The hold comes before the case of its signs.
    expect(steps.taken, ['read', 'cohorts', 'hold', 'signs']);
  });

  test('R4 O-02 the words gate even if every other step fails', () async {
    final outcome = await runQuestion(
      _Steps(words: {RedFlag.bleeding}, broken: true),
      'x',
    );
    expect((outcome as QuestionGated).flags, {RedFlag.bleeding});
  });

  for (final (name, vet, taken) in [
    ('before', ['v'], <String>[]),
    ('once opened', [null, 'v'], ['case', 'vet']),
  ]) {
    test('R4 O-02 a case that sends to the vet $name: no answer', () async {
      final steps = _Steps(vet: vet);
      final outcome = await runQuestion(steps, 'x');
      expect((outcome as QuestionGated).caseId, 'v');
      expect(steps.taken, [
        'cohorts',
        'read model',
        'cohorts',
        'held',
        'vet',
        if (taken.isNotEmpty) 'records',
        ...taken,
      ]);
    });
  }

  test('O-02 an unsettled cohort is asked for', () async {
    for (final steps in [
      _Steps(cohorts: ['a', 'b']),
      // Another cohort than the only one is named.
      _Steps(extraction: _extraction(MessageIntent.askQuestion, cohort: 'z')),
    ]) {
      expect(await runQuestion(steps, 'x'), isA<QuestionNeedsCohort>());
      expect(steps.taken, ['cohorts', 'read model', 'cohorts', 'held']);
    }
  });

  test('O-02 without a cohort or a word, no model is asked', () async {
    final none = _Steps(cohorts: []);
    expect(await runQuestion(none, 'x'), isA<QuestionNoCohort>());
    expect(none.taken, ['cohorts', 'read']);
    for (final text in ['??!', '\u{1F986}\u{1F95A}']) {
      final steps = _Steps();
      expect(await runQuestion(steps, text), isA<QuestionNotAsked>());
      expect(steps.taken, ['read']);
    }
  });

  test('R4 O-02 a hold, or a check that fails: the vet, no advice', () async {
    final held = _Steps(holding: true);
    expect(await runQuestion(held, 'x'), isA<QuestionGated>());
    expect(held.taken.last, 'held');
    final broken = _Steps(vetBroken: true);
    final outcome = await runQuestion(broken, 'x');
    expect((outcome as QuestionGated).unjudged, isTrue);
    expect(broken.taken.last, 'held');
  });

  for (final records in [RecordsReading.missing, RecordsReading.quiet]) {
    test('O-02 records ${records.name}: no case, no answer', () async {
      final steps = _Steps(found: records);
      final outcome = await runQuestion(steps, 'x');
      expect((outcome as QuestionNoAdvice).records, records);
      expect(steps.taken.last, 'records');
    });
  }

  test('O-02 a message that asks nothing opens no case', () async {
    final steps = _Steps(extraction: _extraction(MessageIntent.recordData));
    final outcome = await runQuestion(steps, 'x');
    expect((outcome as QuestionNotAsked).isRecordData, isTrue);
    expect(steps.taken, ['cohorts', 'read model', 'cohorts', 'held', 'vet']);
  });
}
