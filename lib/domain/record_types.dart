// Value sets of stored records, shared by lib/data and the domain code.

/// A value stored under a fixed text code, independent of its Dart name.
abstract interface class Coded {
  String get code;
}

enum EventType implements Coded {
  feedChangeSudden('feed_change_sudden'),
  feedChangeGradual('feed_change_gradual'),
  birdsAdded('birds_added'),
  moved('moved'),
  vaccination('vaccination'), // a log entry only
  other('other');

  const EventType(this.code);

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
  reminders('reminders');

  const ParamKind(this.code);

  @override
  final String code;
}
