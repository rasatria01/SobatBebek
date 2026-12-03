// P1 daily entry flow for three cohorts (D-02) on a device, with a real
// database file and the bundled parameters:
// flutter test integration_test -d <device>
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sobat_bebek/data/database.dart';

import '../test/support/entry_flow.dart';
import '../test/support/record_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('P1 D-02 three cohorts are logged for today', (tester) async {
    // A file of its own, so a rerun starts empty and real data is untouched.
    final db = AppDatabase(
      driftDatabase(name: 'it_${DateTime.now().microsecondsSinceEpoch}'),
      clock: const FixedClock(),
    );
    addTearDown(db.close);

    await runEntryFlow(tester, db);
  });
}
