// P1 daily entry flow for three cohorts (D-02). integration_test/ runs the same
// flow on a device.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/data/database.dart';

import '../support/entry_flow.dart';
import '../support/record_app.dart';

void main() {
  testWidgets('P1 D-02 three cohorts are logged for today', (tester) async {
    usePhone(tester);
    final db = AppDatabase(NativeDatabase.memory(), clock: const FixedClock());
    addTearDown(db.close);

    await runEntryFlow(tester, db, params: diskParams());
  });
}
