import 'package:material_ui/material_ui.dart';
import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/overlays/menu.dart';
import 'package:mobile/pages/feedback_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/widgets/ad_banner.dart';
import 'package:mobile/widgets/audio_close_button.dart';
import 'package:mobile/widgets/daily_reward_card.dart';
import 'package:mobile/widgets/run_reward_card.dart';
import 'package:mobile/widgets/remove_ads_card.dart';
import 'package:mockito/mockito.dart';
import 'package:share_plus/share_plus.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;
  late MockTapdGame game;
  late MockTapdWorld world;

  setUp(() {
    managers = StubbedManagers();

    var banner = MockBannerAd();
    when(banner.dispose()).thenAnswer((_) => Future.value());
    when(banner.load()).thenAnswer((_) => Future.value());
    when(managers.bannerAdWrapper.newAd(
      size: anyNamed("size"),
      adUnitId: anyNamed("adUnitId"),
      listener: anyNamed("listener"),
      request: anyNamed("request"),
    )).thenReturn(banner);

    when(managers.ioWrapper.isDebug).thenReturn(true);
    when(managers.ioWrapper.isAndroid).thenReturn(true);

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.preferenceManager.colorIndex).thenReturn(null);
    when(managers.preferenceManager.isMusicOn).thenReturn(false);
    when(managers.preferenceManager.isSoundOn).thenReturn(false);
    when(managers.preferenceManager.isFpsOn).thenReturn(false);

    when(managers.propertiesManager.adBannerUnitIdAndroid)
        .thenReturn("test-id-android");
    when(managers.propertiesManager.adBannerUnitIdIos)
        .thenReturn("test-id-ios");

    when(managers.purchasesWrapper.getOfferings())
        .thenAnswer((_) => Future.value(MockOfferings()));

    when(managers.statsManager.currentHighScore).thenReturn(0);
    when(managers.statsManager.currentGamesPlayed).thenReturn(0);
    when(managers.statsManager.gamesPlayed).thenReturn(0);

    world = MockTapdWorld();
    when(world.play()).thenAnswer((_) {});
    when(world.shouldShowNewHighScore).thenReturn(false);
    when(world.didContinueAdFail).thenReturn(false);
    when(world.bestAtStart).thenReturn(0);
    when(world.runDifficulty).thenReturn(Difficulty.normal);
    when(world.score).thenReturn(0);
    when(world.runCoins).thenReturn(0);
    when(world.canDoubleRunCoins).thenReturn(false);
    when(world.didDoubleRunCoins).thenReturn(false);
    when(world.didGetAdFreeBonus).thenReturn(false);

    game = MockTapdGame();
    when(game.world).thenReturn(world);
  });

  testWidgets("Score is hidden", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    verifyNever(world.score);
  });

  testWidgets("Score is shown", (tester) async {
    when(world.score).thenReturn(77);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("77"), findsOneWidget);
  });

  testWidgets("Play button starts the game", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.text("Play"));
    verify(world.play()).called(1);
  });

  testWidgets("Play button is enabled", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("Play"), findsOneWidget);
  });

  testWidgets("Option button labels don't wrap with large text",
      (tester) async {
    await pumpContext(
      tester,
      (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(3)),
        child: Menu.main(game),
      ),
    );

    for (var label in ["Targets", "Normal"]) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(FittedBox)),
        findsOneWidget,
      );
    }
    // The layout errors from the large text.
    tester.takeException();
  });

  testWidgets("Remove Ads card is shown below the stats", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();

    expect(find.text("One-time purchase"), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(RemoveAdsCard)).dy,
      greaterThan(tester.getBottomLeft(find.text("Games (Normal)")).dy),
    );
    expect(
      tester.getBottomLeft(find.byType(RemoveAdsCard)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.text("Send Feedback")).dy),
    );
  });

  testWidgets("Remove Ads card fits on a narrow screen", (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();

    // A layout overflow would fail the test with an exception.
    expect(tester.takeException(), isNull);
    expect(find.text("One-time purchase"), findsOneWidget);
  });

  testWidgets("Ad banner is at the top", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();

    expect(
      tester.getBottomLeft(find.byType(AdBanner)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byTooltip("Settings")).dy),
    );
  });

  testWidgets("Ad banner is left out when hidden", (tester) async {
    when(managers.bannerAdWrapper.hidesBanner).thenReturn(true);
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();

    expect(find.byType(AdBanner), findsNothing);
  });

  testWidgets("Settings button opens settings page", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.byTooltip("Settings"));
    expect(find.byType(SettingsPage), findsOneWidget);
  });

  testWidgets("Difficulty button changes the difficulty", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.text("Normal"));
    await tapAndSettle(tester, find.text("Easy").last);

    verify(managers.preferenceManager.difficulty = Difficulty.easy).called(1);
  });

  testWidgets("Difficulty button's arrow opens the menu", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.byIcon(Icons.arrow_drop_down));
    expect(find.text("Very Easy"), findsOneWidget);
  });

  testWidgets("Feedback button opens the feedback page", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.ensureVisible(find.text("Send Feedback"));
    await tapAndSettle(tester, find.text("Send Feedback"));
    expect(find.byType(FeedbackPage), findsOneWidget);
  });

  testWidgets("Difficulty text is shown", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("Hard"), findsOneWidget);
  });

  testWidgets("High score text shows none", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    when(managers.statsManager.currentHighScore).thenReturn(0);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("None"), findsOneWidget);
  });

  testWidgets("High score text shrinks instead of wrapping", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    when(managers.statsManager.currentHighScore).thenReturn(0);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(
      find.ancestor(of: find.text("None"), matching: find.byType(FittedBox)),
      findsOneWidget,
    );
  });

  testWidgets("High score text shows value", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    when(managers.statsManager.currentHighScore).thenReturn(50);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("50"), findsOneWidget);
  });

  testWidgets("Games played text is shown", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    when(managers.statsManager.currentGamesPlayed).thenReturn(25);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("Games (Hard)"), findsOneWidget);
    expect(find.text("25"), findsOneWidget);
  });

  testWidgets("All games text is shown", (tester) async {
    when(managers.statsManager.currentGamesPlayed).thenReturn(25);
    when(managers.statsManager.gamesPlayed).thenReturn(40);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("All Games"), findsOneWidget);
    expect(find.text("40"), findsOneWidget);
  });

  testWidgets("Text updates when difficulty changes", (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);

    // Test initial value.
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    when(managers.statsManager.currentHighScore).thenReturn(50);
    when(managers.statsManager.currentGamesPlayed).thenReturn(25);
    when(managers.statsManager.gamesPlayed).thenReturn(40);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.text("Hard"), findsOneWidget);
    expect(find.text("Normal"), findsNothing);
    expect(find.text("50"), findsOneWidget);
    expect(find.text("25"), findsOneWidget);
    expect(find.text("40"), findsOneWidget);

    // Update value.
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.statsManager.currentHighScore).thenReturn(60);
    when(managers.statsManager.currentGamesPlayed).thenReturn(30);
    when(managers.statsManager.gamesPlayed).thenReturn(45);
    controller.add("");
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text("Hard"), findsNothing);
    expect(find.text("Normal"), findsOneWidget);
    expect(find.text("Games (Hard)"), findsNothing);
    expect(find.text("Games (Normal)"), findsOneWidget);
    expect(find.text("60"), findsOneWidget);
    expect(find.text("30"), findsOneWidget);
    expect(find.text("40"), findsNothing);
    expect(find.text("45"), findsOneWidget);
  });

  testWidgets("Tells the player if the ad to continue failed", (tester) async {
    when(world.didContinueAdFail).thenReturn(true);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    await tester.pumpAndSettle();

    expect(find.text("No ad is available right now. Please try again later."),
        findsOneWidget);
    verify(world.didContinueAdFail = false).called(1);
  });

  testWidgets("High score page is not shown", (tester) async {
    when(world.shouldShowNewHighScore).thenReturn(false);
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pump();

    // Verify NewHighScorePage.initState() is not called instead of checking if
    // widget is visible: the confetti infinite animation doesn't allow
    // pumpAndSettle.
    verifyNever(managers.confettiWrapper
        .newConfettiController(duration: anyNamed("duration")));
    verify(world.shouldShowNewHighScore).called(1);
  });

  testWidgets("High score page is shown", (tester) async {
    when(world.shouldShowNewHighScore).thenReturn(true);
    when(world.score).thenReturn(50);

    when(managers.confettiWrapper.newConfettiController(
      duration: anyNamed("duration"),
    )).thenReturn(ConfettiController(duration: const Duration(seconds: 5)));

    await pumpContext(tester, (context) => Menu.gameOver(game));
    await tester.pump();

    // Verify NewHighScorePage.initState() is called instead of checking if
    // widget is visible: the confetti infinite animation doesn't allow
    // pumpAndSettle.
    verify(managers.confettiWrapper.newConfettiController(
      duration: anyNamed("duration"),
    )).called(1);
    verify(world.shouldShowNewHighScore = false).called(1);
  });

  testWidgets("Finished game counts towards the review prompt", (tester) async {
    await pumpContext(tester, (context) => Menu.gameOver(game));
    await tester.pump();
    verify(managers.appReviewManager.onQualifyingEventOccurred()).called(1);
  });

  testWidgets("Main menu doesn't count towards the review prompt",
      (tester) async {
    when(managers.statsManager.gamesPlayed).thenReturn(15);
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pump();
    verifyNever(managers.appReviewManager.onQualifyingEventOccurred());
  });

  testWidgets("Review prompt waits for the high score page to close",
      (tester) async {
    when(world.shouldShowNewHighScore).thenReturn(true);
    when(world.score).thenReturn(50);
    when(managers.confettiWrapper.newConfettiController(
      duration: anyNamed("duration"),
    )).thenReturn(ConfettiController(duration: const Duration(seconds: 5)));

    // The confetti's endless animation doesn't allow pumpAndSettle.
    await pumpContext(tester, (context) => Menu.gameOver(game));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    verifyNever(managers.appReviewManager.onQualifyingEventOccurred());

    await tester.ensureVisible(find.text("Continue"));
    await tester.tap(find.text("Continue"));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    verify(managers.appReviewManager.onQualifyingEventOccurred()).called(1);
  });

  testWidgets("Rate button opens the store listing", (tester) async {
    when(managers.inAppReviewWrapper.openStoreListing(
      appStoreId: anyNamed("appStoreId"),
    )).thenAnswer((_) => Future.value());

    await pumpContext(tester, (context) => Menu.main(game));
    await ensureVisibleAndSettle(tester, find.text("Rate"));
    await tapAndSettle(tester, find.text("Rate"));

    verify(managers.inAppReviewWrapper.openStoreListing(
      appStoreId: "123456789",
    )).called(1);
  });

  testWidgets("Rate button shows an error after the feedback page was open",
      (tester) async {
    when(managers.inAppReviewWrapper.openStoreListing(
      appStoreId: anyNamed("appStoreId"),
    )).thenThrow(Exception("No store"));

    await pumpContext(tester, (context) => Menu.gameOver(game));
    await ensureVisibleAndSettle(tester, find.text("Send Feedback"));
    await tapAndSettle(tester, find.text("Send Feedback"));
    await tapAndSettle(tester, find.byType(AudioCloseButton));
    await tapAndSettle(tester, find.text("Rate"));

    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets("Main menu offers the daily reward", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.byType(DailyRewardCard), findsOneWidget);
    expect(find.byType(RunRewardCard), findsNothing);
  });

  testWidgets("Game over shows the run's coins", (tester) async {
    when(world.runCoins).thenReturn(5);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.byType(RunRewardCard), findsOneWidget);
    expect(find.byType(DailyRewardCard), findsNothing);
  });

  testWidgets("Game over offers an unclaimed daily reward", (tester) async {
    when(world.runCoins).thenReturn(5);
    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.byType(RunRewardCard), findsOneWidget);
    expect(find.byType(DailyRewardCard), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(DailyRewardCard)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(RunRewardCard)).dy),
    );
  });

  testWidgets("Daily reward stays after it's claimed on game over",
      (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.dailyRewardManager.stream)
        .thenAnswer((_) => controller.stream);
    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    await pumpContext(tester, (context) => Menu.gameOver(game));

    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    controller.add("");
    await tester.pump();

    expect(find.byType(DailyRewardCard), findsOneWidget);
    expect(find.textContaining("Come back tomorrow"), findsOneWidget);
  });

  testWidgets("Game over shows the gap to the high score", (tester) async {
    when(world.score).thenReturn(40);
    when(world.bestAtStart).thenReturn(50);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("10 away from your best"), findsOneWidget);
  });

  testWidgets("Game over celebrates being 1 away", (tester) async {
    when(world.score).thenReturn(49);
    when(world.bestAtStart).thenReturn(50);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("Just 1 away from your best!"), findsOneWidget);
  });

  testWidgets("Game over calls out a tied best", (tester) async {
    when(world.score).thenReturn(50);
    when(world.bestAtStart).thenReturn(50);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("You tied your best!"), findsOneWidget);
    expect(find.text("New best!"), findsNothing);
  });

  testWidgets("Game over celebrates a new best", (tester) async {
    when(world.score).thenReturn(51);
    when(world.bestAtStart).thenReturn(50);
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("New best!"), findsOneWidget);
  });

  testWidgets("Gap and share are hidden for a score of 0", (tester) async {
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.text("New best!"), findsNothing);
    expect(find.text("Share Score"), findsNothing);
  });

  testWidgets("Share shares the score", (tester) async {
    when(world.score).thenReturn(42);
    var isShared = false;
    when(managers.shareWrapper.share(any)).thenAnswer((_) async {
      isShared = true;
      return const ShareResult("", ShareResultStatus.success);
    });
    await pumpContext(tester, (context) => Menu.gameOver(game));

    await tapAndShare(tester, find.text("Share Score"),
        isShared: () => isShared);

    var params = verify(managers.shareWrapper.share(captureAny)).captured.single
        as ShareParams;
    expect(params.text,
        "I scored 42 on Normal in Tapd! Can you beat me? https://tapd.ca");
    verify(managers.analyticsWrapper.logEvent(name: "score_shared")).called(1);
  });

  testWidgets("Targets button opens the targets page", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.text("Targets"));
    expect(find.byType(TargetAppearancePage), findsOneWidget);
  });

  testWidgets("Targets button is badged when targets can be unlocked",
      (tester) async {
    when(managers.coinsManager.canUnlockAny(any)).thenReturn(true);
    await pumpContext(tester, (context) => Menu.main(game));
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, true);
  });

  testWidgets("Targets button isn't badged when nothing can be unlocked",
      (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, false);
  });

  testWidgets("Coin balance opens the targets page", (tester) async {
    when(managers.coinsManager.balance).thenReturn(987);
    await pumpContext(tester, (context) => Menu.main(game));
    await tapAndSettle(tester, find.text("987"));
    expect(find.byType(TargetAppearancePage), findsOneWidget);
  });

  testWidgets("Gaps above and below the option buttons are equal",
      (tester) async {
    await pumpContext(tester, (_) => Menu.main(game));
    await tester.pumpAndSettle();

    var play = tester.getRect(find
        .ancestor(of: find.text("Play"), matching: find.byType(Material))
        .first);
    var button = tester.getRect(find
        .descendant(
            of: find.ancestor(
                of: find.byIcon(Icons.speed),
                matching: find.bySubtype<OutlinedButton>()),
            matching: find.byType(Material))
        .first);
    var card = tester.getRect(find
        .descendant(
            of: find.byType(DailyRewardCard), matching: find.byType(Card))
        .first);
    expect(button.top - play.bottom, card.top - button.bottom);
  });

  testWidgets("Game over without coins leaves out the run's coins",
      (tester) async {
    await pumpContext(tester, (context) => Menu.gameOver(game));
    expect(find.byType(RunRewardCard), findsNothing);
  });

  testWidgets("Gaps around the option buttons are equal on game over",
      (tester) async {
    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    await pumpContext(tester, (_) => Menu.gameOver(game));
    await tester.pumpAndSettle();

    var play = tester.getRect(find
        .ancestor(of: find.text("Play Again"), matching: find.byType(Material))
        .first);
    var button = tester.getRect(find
        .descendant(
            of: find.ancestor(
                of: find.byIcon(Icons.speed),
                matching: find.bySubtype<OutlinedButton>()),
            matching: find.byType(Material))
        .first);
    var card = tester.getRect(find
        .descendant(
            of: find.byType(DailyRewardCard), matching: find.byType(Card))
        .first);
    expect(button.top - play.bottom, card.top - button.bottom);
  });

  testWidgets("Targets button has a tooltip", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    expect(find.byTooltip("Targets"), findsOneWidget);
  });

  testWidgets("Difficulty arrow is next to its label", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byIcon(Icons.arrow_drop_down)).left -
          tester.getRect(find.text("Normal")).right,
      paddingTiny,
    );
  });

  testWidgets("Option buttons are outlined and equally wide", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    await tester.pumpAndSettle();

    Finder button(IconData icon) => find.ancestor(
        of: find.byIcon(icon), matching: find.bySubtype<OutlinedButton>());
    expect(
      tester.getSize(button(Icons.speed)).width,
      tester.getSize(button(Icons.adjust)).width,
    );
  });

  testWidgets("Option buttons are outlined in the theme color", (tester) async {
    await pumpContext(tester, (context) => Menu.main(game));
    var primary =
        Theme.of(tester.element(find.text("Normal"))).colorScheme.primary;
    var buttons =
        tester.widgetList<OutlinedButton>(find.bySubtype<OutlinedButton>());
    expect(buttons.length, 2);
    for (var button in buttons) {
      expect(button.style?.side?.resolve({})?.color, primary);
    }
  });
}
