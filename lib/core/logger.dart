/// The only way the app logs. Everything is redacted before it is written.
class Logger {
  Logger({void Function(String line)? sink}) : _sink = sink ?? _printLine;

  final void Function(String line) _sink;
  // Shared, so a key registered through one Logger is masked by all of them.
  static final _secrets = <String>{};

  static const _mask = '[REDACTED]';

  // Backstop for secrets nobody registered: Google and Groq key shapes, bearer
  // tokens, `?key=` URLs and key/token/authorization fields (also when the JSON
  // is escaped inside a string).
  static final _patterns = [
    RegExp(r'AIza[0-9A-Za-z_\-]{20,}'),
    RegExp(r'AQ\.[0-9A-Za-z_\-]{20,}'),
    RegExp(r'gsk_[0-9A-Za-z]{20,}'),
    RegExp(r'''(?<=Bearer\s+)[^\s"',}\\]+''', caseSensitive: false),
    RegExp(r'(?<=[?&]key=)[^&\s]+', caseSensitive: false),
    RegExp(
      r'''(?<=(?:key|token|secret|passphrase|authorization)\\?["']?\s*[:=]\s*\\?["']?(?:(?:Basic|Token)\s+)?)(?!(?:Bearer|Basic|Token)\b|\[REDACTED\])[^\s"'\\,&}]+''',
      caseSensitive: false,
    ),
  ];

  /// Register a key as soon as it is read, so it is masked in any shape.
  void addSecret(String secret) {
    if (secret.isNotEmpty) _secrets.add(secret);
  }

  String redact(String text) {
    var out = text;
    // Longest first, so a secret contained in another cannot leave a remainder.
    final secrets = _secrets.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final secret in secrets) {
      out = out.replaceAll(secret, _mask);
    }
    for (final pattern in _patterns) {
      out = out.replaceAll(pattern, _mask);
    }
    return out;
  }

  void info(String message) => _write('INFO', message);

  void warn(String message) => _write('WARN', message);

  void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _write('ERROR', [message, ?error, ?stackTrace].join('\n'));

  void _write(String level, String text) => _sink('$level ${redact(text)}');

  // ignore: avoid_print
  static void _printLine(String line) => print(line);
}
