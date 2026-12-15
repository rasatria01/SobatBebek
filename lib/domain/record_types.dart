// Value sets of stored records, shared by lib/data and the domain code.

/// A value stored under a fixed text code, independent of its Dart name.
abstract interface class Coded {
  String get code;
}

enum EventType implements Coded {
  feedChangeSudden('feed_change_sudden'),
  feedChangeGradual('feed_change_gradual'),
  birdsAdded('birds_added'),
  moved('moved'), // ducks into another batch; old records only
  vaccination('vaccination'), // a log entry only
  other('other'),
  kandangMove('kandang_move'); // marks a move between kandang (D-2)

  const EventType(this.code);

  /// Those the farmer can log: moves are between kandang, on their own screen.
  /// What can still be entered. The two kinds of move are written elsewhere
  /// or no more (D-2).
  static final loggable = [
    for (final type in values)
      if (type != moved && type != kandangMove) type,
  ];

  @override
  final String code;
}

/// Floor of a kandang.
enum CageType implements Coded {
  litter('lantai_sekam'),
  raised('panggung'),
  range('umbaran');

  const CageType(this.code);

  @override
  final String code;
}

enum WeatherSource implements Coded {
  bmkgForecast('bmkg_forecast'),
  openMeteo('open_meteo');

  const WeatherSource(this.code);

  @override
  final String code;
}

/// M1 early-warning status of a cohort on a day.
enum CohortStatus implements Coded {
  normal('normal'),
  waspada('waspada'),
  turun('turun');

  const CohortStatus(this.code);

  @override
  final String code;
}

enum ParamKind implements Coded {
  bn('bn'),
  actions('actions'),
  utility('utility'),
  thresholds('thresholds'),
  curves('curves'),
  alerts('alerts'),
  weather('weather'),
  reminders('reminders'),
  plan('plan'),
  learning('learning'),
  llm('llm');

  const ParamKind(this.code);

  @override
  final String code;
}

/// What opened a case.
enum CaseTrigger implements Coded {
  alert('alert'),
  question('question');

  const CaseTrigger(this.code);

  @override
  final String code;
}

/// open: not assessed yet; asked: a follow-up question waits for its answer.
enum CaseStatus implements Coded {
  open('open'),
  asked('asked'),
  recommended('recommended'),
  referred('referred'),
  closed('closed');

  const CaseStatus(this.code);

  @override
  final String code;
}

/// O-05: what the farmer did with the top action.
enum DecisionChoice implements Coded {
  accept('accept'),
  modify('modify'),
  reject('reject');

  const DecisionChoice(this.code);

  @override
  final String code;
}

/// M4: how a farmer's document came in (T3-07).
enum KbOrigin implements Coded {
  pdf('pdf'),
  text('text'),
  photo('photo'),
  docx('docx'),
  txt('txt');

  const KbOrigin(this.code);

  @override
  final String code;
}

/// Who wrote a message (M-03). Of the chat (O-02): an answer of the app, and
/// the app sending to the vet (R4).
enum MessageRole implements Coded {
  farmer('farmer'),
  app('app'),
  vet('vet');

  const MessageRole(this.code);

  @override
  final String code;
}
