// R3 R4 case screens at 360 dp (T2-06). Per operating system, as the entry
// screens; see record_golden_test.dart.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/case_seed.dart';
import '../support/record_app.dart';
import 'tolerant_comparator.dart';

void main() {
  /// Opens the case from the home screen, on a 360 dp wide screen.
  Future<void> open(
    WidgetTester tester,
    String entry,
    double height, {
    bool switched = false,
    int? deaths,
  }) async {
    useTolerantGoldens('case_golden_test.dart');
    usePhone(tester);
    tester.view.physicalSize = Size(360, height);
    final seed = await seedCase(
      feed: switched,
      switched: switched,
      deaths: deaths,
    );
    addTearDown(seed.db.close);
    await pumpRecordApp(tester, seed.db, params: caseParams());
    await openTab(tester, l10n.navFlocks);
    await tapText(tester, entry);
  }

  Future<void> matches(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/${Platform.operatingSystem}/$name.png'),
  );

  testWidgets('R3 case with a likely cause and ranked actions', (tester) async {
    await open(tester, l10n.caseStatusRecommended, 2320, switched: true);
    await matches('case_360');
  });

  testWidgets('R3 K-02 unclear case with its question', (tester) async {
    await open(tester, l10n.caseStatusAsked, 2550);
    await matches('case_question_360');
  });

  testWidgets('R4 referral with the same day contact', (tester) async {
    await open(tester, l10n.caseStatusReferred, 1150, deaths: 5);
    await matches('case_referral_360');
  });
}
