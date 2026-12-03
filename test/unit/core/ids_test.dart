import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/core/clock.dart';
import 'package:sobat_bebek/core/ids.dart';

class _Clock implements Clock {
  _Clock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

void main() {
  final format = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  test('UUIDv7 has the version, variant and millisecond timestamp', () {
    // 0x017F22E279B0 ms is the RFC 9562 UUIDv7 example instant.
    final clock = _Clock(
      DateTime.fromMillisecondsSinceEpoch(0x017F22E279B0, isUtc: true),
    );
    final id = IdGenerator(clock: clock).next();
    expect(id, matches(format));
    expect(id, startsWith('017f22e2-79b0-7'));
  });

  test('UUIDv7 ordering: a later millisecond sorts after', () {
    final clock = _Clock(DateTime.utc(2026));
    final ids = IdGenerator(clock: clock);
    final first = ids.next();
    clock.now = clock.now.add(const Duration(milliseconds: 1));
    expect(ids.next().compareTo(first), isPositive);
  });

  test('UUIDv7 ordering holds within one millisecond and past the counter', () {
    final ids = IdGenerator(clock: _Clock(DateTime.utc(2026)));
    // More than 4096, so the 12-bit counter must overflow into the timestamp.
    final made = List.generate(10000, (_) => ids.next());
    expect(made, orderedEquals([...made]..sort()));
    expect(made.toSet(), hasLength(made.length));
    expect(made, everyElement(matches(format)));
  });

  test('UUIDv7 ordering holds when the clock steps back', () {
    final clock = _Clock(DateTime.utc(2026, 1, 2));
    final ids = IdGenerator(clock: clock);
    final first = ids.next();
    clock.now = DateTime.utc(2026, 1, 1);
    expect(ids.next().compareTo(first), isPositive);
  });
}
