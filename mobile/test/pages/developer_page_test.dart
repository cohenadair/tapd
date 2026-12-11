import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/pages/developer_page.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
  });

  Future<void> openResetDialog(WidgetTester tester) async {
    await pumpContext(tester, (_) => const DeveloperPage());
    await tapAndSettle(tester, find.text("Reset Coins and Unlocks"));
  }

  testWidgets("Choosing a score multiplier saves it", (tester) async {
    await pumpContext(tester, (_) => const DeveloperPage());
    await tapAndSettle(tester, find.text("1x"));
    await tapAndSettle(tester, find.text("100x").last);

    verify(managers.preferenceManager.scoreMultiplier = 100).called(1);
  });

  testWidgets("Adds coins", (tester) async {
    await pumpContext(tester, (_) => const DeveloperPage());
    await tapAndSettle(tester, find.text("Add 10000 Coins"));
    verify(managers.coinsManager.earn(10000)).called(1);
  });

  testWidgets("Continuing resets coins", (tester) async {
    await openResetDialog(tester);
    await tapAndSettle(tester, find.text("Continue"));
    verify(managers.coinsManager.reset()).called(1);
  });

  testWidgets("Cancelling keeps coins", (tester) async {
    await openResetDialog(tester);
    await tapAndSettle(tester, find.text("Cancel"));
    verifyNever(managers.coinsManager.reset());
  });

  testWidgets("Choosing a reward interval reschedules the reminder",
      (tester) async {
    await pumpContext(tester, (_) => const DeveloperPage());
    await tapAndSettle(tester, find.text("Daily"));
    await tapAndSettle(tester, find.text("10 min").last);

    verify(managers.preferenceManager.rewardIntervalMinutes = 10).called(1);
    verify(managers.notificationManager.updateDailyRewardReminder(any))
        .called(1);
  });
}
