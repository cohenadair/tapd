import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/reward_card.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';
import 'package:mobile/widgets/run_reward_card.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;
  late MockTapdWorld world;

  setUp(() {
    managers = StubbedManagers();
    when(managers.platformWrapper.isDebug).thenReturn(true);
    when(managers.platformWrapper.isAndroid).thenReturn(true);

    world = MockTapdWorld();
    when(world.runCoins).thenReturn(12);
    when(world.canDoubleRunCoins).thenReturn(true);
    when(world.didDoubleRunCoins).thenReturn(false);
    when(world.didGetAdFreeBonus).thenReturn(false);
  });

  Future<void> pumpCard(WidgetTester tester) async {
    await pumpContext(tester, (_) => Scaffold(body: RunRewardCard(world)));
  }

  testWidgets("Nothing is shown without coins", (tester) async {
    when(world.runCoins).thenReturn(0);
    await pumpCard(tester);
    expect(find.byType(RewardCard), findsNothing);
  });

  testWidgets("Coins can be doubled", (tester) async {
    await pumpCard(tester);
    expect(find.text("+12 coins"), findsOneWidget);
    expect(find.text("Watch a short ad to double them."), findsOneWidget);
    expect(find.text("Double It"), findsOneWidget);
  });

  testWidgets("Watching the ad doubles the coins", (tester) async {
    await pumpCard(tester);
    when(world.runCoins).thenReturn(24);
    when(world.canDoubleRunCoins).thenReturn(false);
    when(world.didDoubleRunCoins).thenReturn(true);
    tester.widget<RewardedAdButton>(find.byType(RewardedAdButton)).onRewarded();
    await tester.pumpAndSettle();

    verify(world.doubleRunCoins()).called(1);
    expect(find.text("+24 coins"), findsOneWidget);
    expect(find.text("Doubled!"), findsOneWidget);
    expect(find.byType(RewardedAdButton), findsNothing);
  });

  testWidgets("Removing ads after the run removes the ad button",
      (tester) async {
    var controller = StreamController<void>.broadcast();
    when(managers.purchasesManager.stream).thenAnswer((_) => controller.stream);
    await pumpCard(tester);

    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    when(world.canDoubleRunCoins).thenReturn(false);
    controller.add(null);
    await tester.pumpAndSettle();

    expect(find.text("+12 coins"), findsOneWidget);
    expect(find.byType(RewardedAdButton), findsNothing);
    // This run was neither doubled nor earned with the ad-free bonus.
    expect(find.text("Ad-free double coins"), findsNothing);
    expect(find.text("Doubled!"), findsNothing);
  });

  testWidgets("Ad-free bonus is shown if ads were removed", (tester) async {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    when(world.canDoubleRunCoins).thenReturn(false);
    when(world.didGetAdFreeBonus).thenReturn(true);
    await pumpCard(tester);
    expect(find.text("Ad-free double coins"), findsOneWidget);
    expect(find.byType(RewardedAdButton), findsNothing);
  });
}
