// T1-03 D-07 the app and the job on one file: a refused write lock is waited
// for by the clock, since SQLite's own wait can be cut short.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

void main() {
  late AppDatabase holder, waiter;

  setUp(() async {
    final dir = Directory.systemTemp.createTempSync('sb_lock');
    AppDatabase open() => AppDatabase(
      NativeDatabase.createInBackground(
        File('${dir.path}/db.sqlite'),
        // No wait of SQLite's own: the worst a signal can make of it.
        setup: (db) => db
          ..execute('PRAGMA busy_timeout = 0')
          ..execute('PRAGMA journal_mode = WAL'),
      ),
    );
    holder = open();
    await holder.farmDao.all();
    waiter = open();
    await waiter.farmDao.all();
    addTearDown(() async {
      await holder.close();
      await waiter.close();
      dir.deleteSync(recursive: true);
    });
  });

  test('T1-03 D-07 a transaction waits for the lock and runs once', () async {
    for (final begin in [
      waiter.transaction<void>,
      waiter.cohortDao.transaction<void>,
    ]) {
      var released = false, runs = 0;
      late Future<void> second;
      await holder.transaction(() async {
        await holder.farmDao.all();
        second = begin(() async {
          expect(released, isTrue);
          runs++;
        });
        await Future<void>.delayed(const Duration(milliseconds: 300));
        released = true;
      });
      await second;
      expect(runs, 1);
    }
  });

  test(
    'T1-03 D-07 a failure inside a transaction is not tried again',
    () async {
      var runs = 0;
      await expectLater(
        waiter.transaction(() async {
          runs++;
          await waiter.customStatement('SELECT * FROM no_such_table');
        }),
        throwsA(anything),
      );
      expect(runs, 1);
    },
  );
}
