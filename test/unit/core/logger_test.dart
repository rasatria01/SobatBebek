import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/logger.dart';

void main() {
  late List<String> lines;
  late Logger log;

  setUp(() {
    lines = [];
    log = Logger(sink: lines.add);
  });

  test('logger masks a registered secret in message, error and stack', () {
    log.addSecret('s3cr3t-value');
    log.error(
      'call with s3cr3t-value failed',
      Exception('s3cr3t-value rejected'),
      StackTrace.fromString('at s3cr3t-value'),
    );
    expect(lines.single, isNot(contains('s3cr3t-value')));
    expect(lines.single, contains('[REDACTED]'));
  });

  test('logger masks unregistered key shapes', () {
    // Fake values, assembled so secret scanners ignore this file.
    final fake = 'x' * 30;
    for (final text in [
      'AIza$fake',
      'gsk_$fake',
      'Authorization: Bearer $fake',
      'https://example.test/v1?key=$fake',
      '{x-goog-api-key: $fake}',
      '{"api_key":"$fake"}',
      'gemini_api_key=$fake',
      'Authorization: Bearer  $fake',
      'Authorization: Basic $fake',
      'authorization: Token $fake',
      'apiKey:  $fake',
      'geminiKey=$fake',
      '{key: $fake, alt: json}',
      '{\\"api_key\\":\\"$fake\\"}',
      'AQ.$fake',
    ]) {
      log.info(text);
      expect(lines.last, isNot(contains(fake)), reason: text);
    }
  });

  test('logger shares secrets between instances, longest first', () {
    Logger(sink: lines.add)
      ..addSecret('inner-secret')
      ..addSecret('inner-secret-and-more');
    log.info('v=inner-secret-and-more');
    expect(lines.single, 'INFO v=[REDACTED]');
  });

  test('logger leaves ordinary text alone', () {
    log.warn('cohort saved: key count 3');
    expect(lines.single, 'WARN cohort saved: key count 3');
  });
}
