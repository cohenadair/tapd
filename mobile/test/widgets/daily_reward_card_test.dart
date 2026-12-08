import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/daily_reward_card.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.platformWrapper.isDebug).thenReturn(true);
    when(managers.platformWrapper.isAndroid).thenReturn(true);
    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    when(managers.dailyRewardManager.streakDay).thenReturn(3);
    when(managers.dailyRewardManager.nextStreakDay).thenReturn(4);
    when(managers.dailyRewardManager.claim(multiplier: anyNamed("multiplier")))
        .thenReturn(30);
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(true);
  });

  Future<void> pumpCard(WidgetTester tester) async {
    await pumpContext(
      tester,
      (_) => const Scaffold(body: DailyRewardCard()),
    );
  }

  testWidgets("Day numbers shrink to fit their circles", (tester) async {
    await pumpCard(tester);
    expect(
      find.ancestor(of: find.text("4"), matching: find.byType(FittedBox)),
      findsOneWidget,
    );
  });

  testWidgets("Available reward is offered", (tester) async {
    await pumpCard(tester);
    expect(find.text("Daily Reward · Day 3"), findsOneWidget);
    expect(find.text("+30 coins"), findsOneWidget);
    expect(find.text("Claim"), findsOneWidget);
    expect(find.byType(RewardedAdButton), findsOneWidget);
  });

  testWidgets("Ad option is hidden if ads were removed", (tester) async {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    await pumpCard(tester);
    expect(find.text("Claim"), findsOneWidget);
    expect(find.byType(RewardedAdButton), findsNothing);
  });

  testWidgets("Claim is a text button beside the ad option", (tester) async {
    await pumpCard(tester);
    expect(find.widgetWithText(TextButton, "Claim"), findsOneWidget);
    expect(find.widgetWithText(FilledButton, "Claim"), findsNothing);
  });

  testWidgets("Claim is the main button without the ad option", (tester) async {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    await pumpCard(tester);
    await tapAndSettle(tester, find.widgetWithText(FilledButton, "Claim"));
    verify(managers.dailyRewardManager.claim(multiplier: 1)).called(1);
  });

  testWidgets("Claim claims the reward", (tester) async {
    await pumpCard(tester);
    await tapAndSettle(tester, find.text("Claim"));
    verify(managers.dailyRewardManager.claim(multiplier: 1)).called(1);
    verify(managers.audioManager.playReward()).called(1);
    verify(managers.analyticsWrapper.logEvent(
      name: "daily_reward_claimed",
      parameters: anyNamed("parameters"),
    )).called(1);
  });

  testWidgets("Claiming updates the reminder", (tester) async {
    await pumpCard(tester);
    await tapAndSettle(tester, find.text("Claim"));
    verify(managers.notificationManager.updateDailyRewardReminder(any))
        .called(1);
    expect(find.text("Reminders"), findsNothing);
  });

  testWidgets("First claim asks about reminders", (tester) async {
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(null);
    await pumpCard(tester);
    await tapAndSettle(tester, find.text("Claim"));
    expect(find.text("Reminders"), findsOneWidget);

    await tapAndSettle(tester, find.text("Remind Me"));
    verify(managers.notificationManager.setDailyRewardRemindersOn(true, any))
        .called(1);
  });

  testWidgets("Declining reminders turns them off", (tester) async {
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(null);
    await pumpCard(tester);
    await tapAndSettle(tester, find.text("Claim"));
    await tapAndSettle(tester, find.text("Not Now"));
    verify(managers.preferenceManager.isDailyRewardRemindersOn = false)
        .called(1);
    verifyNever(
        managers.notificationManager.setDailyRewardRemindersOn(any, any));
  });

  testWidgets("Nothing is logged if the reward was already claimed",
      (tester) async {
    when(managers.dailyRewardManager.claim(multiplier: anyNamed("multiplier")))
        .thenReturn(0);
    await pumpCard(tester);
    await tapAndSettle(tester, find.text("Claim"));
    verifyNever(managers.audioManager.playReward());
    verifyNever(managers.analyticsWrapper.logEvent(
      name: anyNamed("name"),
      parameters: anyNamed("parameters"),
    ));
  });

  testWidgets("Watching the ad claims five times the reward", (tester) async {
    await pumpCard(tester);
    tester.widget<RewardedAdButton>(find.byType(RewardedAdButton)).onRewarded();
    verify(managers.dailyRewardManager.claim(multiplier: 5)).called(1);
    verify(managers.audioManager.playReward()).called(1);
  });

  testWidgets("Claimed reward shows tomorrow's", (tester) async {
    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    await pumpCard(tester);
    expect(find.text("Come back tomorrow for +40"), findsOneWidget);
    expect(find.text("Claim"), findsNothing);
  });

  /// The decoration of the streak day labelled [day].
  BoxDecoration dayDecoration(WidgetTester tester, String day) {
    var container = tester.widget<Container>(
        find.ancestor(of: find.text(day), matching: find.byType(Container)));
    return container.decoration as BoxDecoration;
  }

  testWidgets("Streak shows past days claimed and today outlined",
      (tester) async {
    await pumpCard(tester);
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    expect(dayDecoration(tester, "3").color, isNull);
    expect(dayDecoration(tester, "3").border, isNotNull);
    expect(dayDecoration(tester, "4").border, isNull);
    // The last day shows a gift instead of its number.
    expect(find.text("7"), findsNothing);
  });

  testWidgets("Streak shows today claimed once it's claimed", (tester) async {
    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    await pumpCard(tester);
    expect(find.byIcon(Icons.check), findsNWidgets(3));
    expect(find.text("3"), findsNothing);
  });

  testWidgets("Streak's last day is checked when claimed", (tester) async {
    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    when(managers.dailyRewardManager.streakDay).thenReturn(7);
    await pumpCard(tester);
    expect(find.byIcon(Icons.check), findsNWidgets(7));
  });

  testWidgets("Claimed days use the coin color", (tester) async {
    await pumpCard(tester);
    var container = tester.widget<Container>(find
        .ancestor(
            of: find.byIcon(Icons.check), matching: find.byType(Container))
        .first);
    expect((container.decoration as BoxDecoration).color, colorCoin);
  });

  testWidgets("Space below the claim buttons matches the sides",
      (tester) async {
    await pumpContext(
      tester,
      (_) => const Scaffold(
        // Unbounded height, as in the menu, so the card isn't stretched.
        body: Column(children: [DailyRewardCard()]),
      ),
    );

    var card = tester.getRect(find.byType(Card));
    var button = tester.getRect(find
        .descendant(
            of: find.byType(RewardedAdButton), matching: find.byType(Material))
        .first);
    expect(card.bottom - button.bottom, card.right - button.right);
  });

  testWidgets("A reward interval refreshes the card as time passes",
      (tester) async {
    when(managers.preferenceManager.rewardIntervalMinutes).thenReturn(10);
    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    await pumpCard(tester);
    expect(find.text("Claim"), findsNothing);

    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text("Claim"), findsOneWidget);
  });
}
