// T1-03, D-07: waiting for the other connection's write lock.
//
// SQLite's busy_timeout adds up the sleeps it asked for, not the time passed.
// A signal cuts a sleep short, and the Dart profiler (on under flutter test and
// in debug and profile builds) sends them all the time: on Linux, and so on
// Android, a 5 s wait can then give up within a tenth of a second. So a
// transaction refused its lock is begun again until that time has really passed.
import 'package:drift/drift.dart';
// The error a background isolate sends back is only declared there.
// ignore: experimental_member_use
import 'package:drift/remote.dart';
import 'package:sqlite3/common.dart';

const lockWait = Duration(seconds: 5);

const _sqliteBusy = 5;

mixin WaitsForWriteLock on DatabaseConnectionUser {
  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) async {
    final waited = Stopwatch()..start();
    while (true) {
      var begun = false;
      try {
        return await super.transaction(() {
          begun = true;
          return action();
        }, requireNew: requireNew);
      } catch (error) {
        // Only a transaction that never began: [action] runs once at most.
        if (begun || !_isBusy(error) || waited.elapsed >= lockWait) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }
  }
}

bool _isBusy(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => _isBusy(remoteCause),
  SqliteException(:final resultCode) => resultCode == _sqliteBusy,
  _ => false,
};
