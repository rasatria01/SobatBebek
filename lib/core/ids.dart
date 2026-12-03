import 'dart:math';

import 'clock.dart';

/// UUIDv7 ids (RFC 9562). Ids from one generator sort in creation order, even
/// within one millisecond or if the clock steps back (12-bit counter in rand_a).
class IdGenerator {
  IdGenerator({this.clock = const SystemClock(), Random? random})
    : _random = random ?? Random.secure();

  final Clock clock;
  final Random _random;
  int _lastMs = -1;
  int _counter = 0;

  String next() {
    var ms = clock.nowUtc().millisecondsSinceEpoch;
    if (ms > _lastMs) {
      _counter = _random.nextInt(0x800); // top half left free for increments
    } else {
      ms = _lastMs;
      if (++_counter > 0xfff) {
        ms++;
        _counter = 0;
      }
    }
    _lastMs = ms;

    final time = _hex(ms, 12);
    final variant = _hex(0x8000 | _random.nextInt(0x4000), 4);
    final tail =
        _hex(_random.nextInt(0x1000000), 6) +
        _hex(_random.nextInt(0x1000000), 6);
    return '${time.substring(0, 8)}-${time.substring(8)}-'
        '7${_hex(_counter, 3)}-$variant-$tail';
  }

  static String _hex(int value, int width) =>
      value.toRadixString(16).padLeft(width, '0');
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// Whether [id] has the shape of a UUID, so that it can name a file.
bool isUuid(String id) => _uuid.hasMatch(id);
