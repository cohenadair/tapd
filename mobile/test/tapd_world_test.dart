import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/components/miss_tolerance_line.dart';
import 'package:mobile/components/target.dart';
import 'package:mobile/components/target_board.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/effects/target_board_rewind_effect.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/overlays/instructions.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/tapd_game_widget.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/utils/overlay_utils.dart';
import 'package:mockito/mockito.dart';

import 'mocks/mocks.mocks.dart';
import 'test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  late TapdGame game;
  late TapdWorld world;

  setUp(() {
    managers = StubbedManagers();

    var bannerAd = MockBannerAd();
    when(bannerAd.load()).thenAnswer((_) => Future.value());
    when(managers.bannerAdWrapper.newAd(
      size: anyNamed("size"),
      adUnitId: anyNamed("adUnitId"),
      listener: anyNamed("listener"),
      request: anyNamed("request"),
    )).thenReturn(bannerAd);

    when(managers.platformWrapper.isDebug).thenReturn(true);
    when(managers.platformWrapper.isAndroid).thenReturn(true);

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.preferenceManager.fixedColorIndex).thenReturn(null);
    when(managers.preferenceManager.isFpsOn).thenReturn(false);
    when(managers.preferenceManager.didOnboard).thenReturn(true);

    when(managers.propertiesManager.adBannerUnitIdAndroid)
        .thenReturn("test-id-android");
    when(managers.propertiesManager.adBannerUnitIdIos)
        .thenReturn("test-id-ios");
    when(managers.propertiesManager.adRewardedUnitIdAndroid)
        .thenReturn("test-rewarded-id-android");
    when(managers.propertiesManager.adRewardedUnitIdIos)
        .thenReturn("test-rewarded-id-ios");

    when(managers.statsManager.currentHighScore).thenReturn(0);
    when(managers.statsManager.currentGamesPlayed).thenReturn(0);
    when(managers.statsManager.gamesPlayed).thenReturn(0);
    when(managers.statsManager.updateCurrentHighScore(any)).thenReturn(false);

    when(managers.inAppReviewWrapper.isAvailable())
        .thenAnswer((_) => Future.value(false));

    world = TapdWorld();
    game = TapdGame(world: world);
  });

  Future<void> pumpWorld(WidgetTester tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
  }

  Future<void> pumpOffer(WidgetTester tester) async {
    await pumpWorld(tester);
    world.handleTargetHit(isCorrect: false);
  }

  Future<void> pumpCountdown(WidgetTester tester) async {
    await pumpOffer(tester);
    world.continueRun();
  }

  /// Boards start above the screen. Moves them so the lower one covers the
  /// screen, where a [MissToleranceLine] can be placed.
  void moveBoardsOnScreen() {
    var boards = world.children.whereType<TargetBoard>().toList();
    boards[0].position.y = -boards[0].size.y;
    boards[1].position.y = 0;
  }

  Iterable<MissToleranceLine> lines() => world.children
      .whereType<TargetBoard>()
      .expand((board) => board.children.whereType<MissToleranceLine>());

  int lineCount() => lines().length;

  Future<void> changeColor(WidgetTester tester) async {
    for (var i = 1; i <= 10; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    await tester.pump();
  }

  testWidgets("onLoad", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    expect(game.overlays.activeOverlays.contains(overlayIdMainMenu), true);
    expect(game.overlays.activeOverlays.contains(overlayIdScoreboard), true);
    expect(world.children.whereType<FpsComponent>().length, 0);
    expect(world.children.whereType<TargetBoard>().length, 2);

    verify(managers.audioManager.playMenuBackground()).called(1);
  });

  testWidgets("FPS component is shown", (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    expect(world.children.whereType<FpsComponent>().length, 1);
  });

  testWidgets("FPS component is added/removed on preference change",
      (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    when(managers.preferenceManager.isFpsOn).thenReturn(true);

    // Verify FPS is already shown.
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 1);

    // Turn FPS off.
    when(managers.preferenceManager.isFpsOn).thenReturn(false);
    controller.add("");
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 0);

    // Turn FPS back on.
    when(managers.preferenceManager.isFpsOn).thenReturn(true);
    controller.add("");
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 1);
  });

  testWidgets("FPS is published on update while shown", (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    var component = world.children.whereType<FpsComponent>().single
      ..update(0.1);
    world.update(0.5);
    expect(world.fps.value, isNotNull);
    expect(world.fps.value, component.fps.round());
  });

  testWidgets("FPS isn't published before the refresh interval",
      (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.children.whereType<FpsComponent>().single.update(0.1);
    world.update(0.4);
    expect(world.fps.value, isNull);

    world.update(0.1);
    expect(world.fps.value, isNotNull);
  });

  testWidgets("FPS is null until a frame has been timed", (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    // The game's first frame takes no time, so its FPS is infinite.
    expect(world.children.whereType<FpsComponent>().single.fps.isFinite, false);
    world.update(0.5);
    expect(world.fps.value, isNull);
  });

  testWidgets("FPS is null while hidden", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.update(0.1);
    expect(world.fps.value, isNull);
  });

  testWidgets("FPS is cleared when hidden", (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    when(managers.preferenceManager.isFpsOn).thenReturn(true);
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
    world.fps.value = 60;

    when(managers.preferenceManager.isFpsOn).thenReturn(false);
    controller.add("");
    await tester.pump();
    expect(world.fps.value, isNull);
  });

  testWidgets("FPS is disposed when the world is removed", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.removeFromParent();
    await tester.pump();
    expect(() => world.fps.addListener(() {}), throwsFlutterError);
  });

  testWidgets("Correct hit without color change", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    var startSpeed = world.speed;
    var startScore = world.score;
    var startColor = world.color;
    var notified = false;
    game.componentsNotifier<TapdWorld>().addListener(() => notified = true);
    world.handleTargetHit(isCorrect: true);

    expect(world.speed > startSpeed, true);
    expect(world.score > startScore, true);
    expect(world.color == startColor, true);
    expect(notified, true);
    verify(managers.audioManager.playCorrectHit(any)).called(1);
    verifyNever(managers.audioManager.playIncorrectHit(any));
  });

  testWidgets("Correct hit is worth the score multiplier", (tester) async {
    when(managers.preferenceManager.scoreMultiplier).thenReturn(100);
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    var startColor = world.color;
    for (var i = 1; i <= 9; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    // The streak counts taps, not points.
    expect(world.score, 900);
    expect(world.color == startColor, true);
  });

  testWidgets("Correct hit with color change", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    var startColor = world.color;
    for (var i = 1; i <= 10; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    expect(world.color != startColor, true);
    // The tap that changes the target only plays the popup's sound.
    verify(managers.audioManager.playPopup(GamePopup.nice)).called(1);
    verify(managers.audioManager.playCorrectHit(any)).called(9);
    verifyNever(managers.audioManager.playIncorrectHit(any));
  });

  testWidgets("Color change places a miss tolerance line", (tester) async {
    await pumpWorld(tester);
    moveBoardsOnScreen();

    await changeColor(tester);
    expect(lineCount(), 1);
  });

  testWidgets("Color change places no line if no board reaches it",
      (tester) async {
    await pumpWorld(tester);

    await changeColor(tester);
    expect(lineCount(), 0);
  });

  testWidgets("Color change replaces the previous line", (tester) async {
    await pumpWorld(tester);
    moveBoardsOnScreen();

    await changeColor(tester);
    await changeColor(tester);
    expect(lineCount(), 1);
  });

  testWidgets("Play removes the miss tolerance line", (tester) async {
    await pumpWorld(tester);
    moveBoardsOnScreen();
    await changeColor(tester);
    expect(lineCount(), 1);

    world.play();
    await tester.pump();
    expect(lineCount(), 0);
  });

  testWidgets("Correct hit with Very Easy color set", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);
    when(managers.preferenceManager.fixedColorIndex).thenReturn(1);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    var startColor = world.color;
    for (var i = 1; i <= 10; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    expect(world.color == startColor, true);
    // The tenth tap plays the first streak popup's sound instead.
    verify(managers.audioManager.playCorrectHit(any)).called(9);
    verify(managers.audioManager.playPopup(GamePopup.nice)).called(1);
    verifyNever(managers.audioManager.playIncorrectHit(any));
  });

  testWidgets("Incorrect hit ends game", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    // Reset counter.
    verify(managers.audioManager.playMenuBackground()).called(1);

    var startSpeed = world.speed;
    var startScore = world.score;
    var startColor = world.color;
    var notified = false;
    game.componentsNotifier<TapdWorld>().addListener(() => notified = true);
    world.handleTargetHit(isCorrect: false);
    world.declineContinue();

    expect(world.speed == startSpeed, true);
    expect(world.score == startScore, true);
    expect(world.color == startColor, true);
    expect(game.overlays.activeOverlays.contains(overlayIdGameOver), true);
    expect(notified, true);
    verify(managers.audioManager.playMenuBackground()).called(1);
    verify(managers.statsManager.updateCurrentHighScore(any)).called(1);
    verify(managers.statsManager.incCurrentGamesPlayed()).called(1);
    verify(managers.orientationManager.reset()).called(1);
    verifyNever(managers.audioManager.playCorrectHit(any));

    await tester.pump();
    expect(find.text("Game Over"), findsOneWidget);
  });

  testWidgets("Incorrect hit ends game for Very Easy difficulty",
      (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    // Reset counter.
    verify(managers.audioManager.playMenuBackground()).called(1);

    world.handleTargetHit(isCorrect: false);
    verify(managers.audioManager.playMenuBackground()).called(1);
    verifyNever(managers.audioManager.playCorrectHit(any));
    verify(managers.statsManager.updateCurrentHighScore(any)).called(1);
    verify(managers.statsManager.incCurrentGamesPlayed()).called(1);
  });

  testWidgets("The run keeps its difficulty when another is chosen",
      (tester) async {
    await pumpWorld(tester);
    world.play();

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
    expect(world.runDifficulty, Difficulty.normal);
  });

  testWidgets("Target missed ends game", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
    await tester.pump(); // Second pump ensures children are loaded.

    var board = world.children.whereType<TargetBoard>().first;
    var target = board.children.whereType<Target>().first;
    world.handleTargetMissed(target, board);
    await tester.pump();

    expect(world.scrollingPaused, true);
    expect(board.children.whereType<TargetBoardRewindEffect>().length, 1);
    expect(
      (game.findByKey(board.otherBoardKey) as TargetBoard)
          .children
          .whereType<TargetBoardRewindEffect>()
          .length,
      1,
    );

    // Verify target's "pulse" is invoked.
    await tester.pump(const Duration(milliseconds: 300));
    expect(board.priority, 1);

    verify(managers.audioManager.playIncorrectHit(any)).called(1);
    verifyNever(managers.audioManager.playCorrectHit(any));
  });

  testWidgets("Play starts the game", (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(600, 1000);

    var notified = false;
    game.componentsNotifier<TapdWorld>().addListener(() => notified = true);

    await tester.pumpWidget(TapdGameWidget(game));
    var startColor = world.color;

    world.play();

    expect(world.children.whereType<TargetBoard>().first.position.y, -3600);
    expect(world.children.whereType<TargetBoard>().last.position.y, -1800);
    expect(world.speed, 4.0);
    expect(world.color != startColor, true);
    expect(world.score, 0);
    expect(world.scrollingPaused, true);
    expect(notified, true);
    expect(game.overlays.activeOverlays.length, 2); // Scoreboard and popups.

    verify(managers.audioManager.playGameBackground()).called(1);
    verify(managers.orientationManager.lockCurrent()).called(1);
  });

  testWidgets("Play starts scrolling after a delay", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.play();
    world.update(0.19);
    expect(world.scrollingPaused, true);

    world.update(0.01);
    expect(world.scrollingPaused, false);
  });

  testWidgets("Pausing during the play delay isn't overridden", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.play();
    world.update(0.1);

    // Resumed, then paused again, before the delay ends.
    world.scrollingPaused = false;
    world.scrollingPaused = true;

    world.update(0.2);
    expect(world.scrollingPaused, true);
  });

  testWidgets("FPS component is hidden during the play delay", (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
    var fpsBefore = world.children.whereType<FpsComponent>().single;

    world.play();
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 0);

    world.update(0.2);
    await tester.pump();
    expect(
      world.children.whereType<FpsComponent>().single,
      isNot(fpsBefore),
    );
  });

  testWidgets("FPS component is shown if paused during the play delay",
      (tester) async {
    when(managers.preferenceManager.isFpsOn).thenReturn(true);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.play();
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 0);

    world.scrollingPaused = true;
    await tester.pump();
    expect(world.children.whereType<FpsComponent>().length, 1);
  });

  testWidgets("Pausing/resuming stops/plays music", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();
    verify(managers.audioManager.pauseMusic()).called(1); // From onLoad.

    world.scrollingPaused = true;
    verify(managers.audioManager.pauseMusic()).called(1);
    verifyNever(managers.audioManager.resumeMusic());

    world.scrollingPaused = false;
    verify(managers.audioManager.resumeMusic()).called(1);
    verifyNever(managers.audioManager.pauseMusic());
  });

  testWidgets("Hiding instructions updates preferences", (tester) async {
    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.hideInstructions();
    verify(managers.preferenceManager.didOnboard = true).called(1);
  });

  testWidgets("Show instructions exits early if already onboarded",
      (tester) async {
    when(managers.preferenceManager.didOnboard).thenReturn(true);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump();

    world.play();
    await tester.pump();

    expect(game.overlays.activeOverlays.length, 2); // Scoreboard and popups.
  });

  testWidgets("Instructions are shown", (tester) async {
    when(managers.preferenceManager.didOnboard).thenReturn(false);

    await tester.pumpWidget(TapdGameWidget(game));
    await tester.pump(const Duration(milliseconds: 50));

    world.play();

    // Delay so instructions are shown.
    await tester.pump(const Duration(milliseconds: 3000));

    // Trigger start rendering of instructions.
    await tester.pump();

    // Fade in duration.
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(Instructions), findsOneWidget);
  });

  testWidgets("Incorrect hit offers continue", (tester) async {
    await pumpOffer(tester);

    expect(game.overlays.isActive(overlayIdContinueOffer), true);
    expect(game.overlays.isActive(overlayIdGameOver), false);
    expect(world.scrollingPaused, true);
    verify(managers.analyticsWrapper.logEvent(name: "continue_offered"))
        .called(1);
    verifyNever(managers.statsManager.incCurrentGamesPlayed());
  });

  testWidgets("Incorrect hit pauses scrolling if it was resumed",
      (tester) async {
    await pumpWorld(tester);
    world.scrollingPaused = false;

    world.handleTargetHit(isCorrect: false);
    expect(world.scrollingPaused, true);
  });

  testWidgets("Incorrect hit pauses scrolling if run ends", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);
    await pumpWorld(tester);
    world.scrollingPaused = false;

    world.handleTargetHit(isCorrect: false);
    expect(world.scrollingPaused, true);
  });

  testWidgets("Setting scrolling paused notifies listeners", (tester) async {
    await pumpWorld(tester);

    var notified = false;
    game.componentsNotifier<TapdWorld>().addListener(() => notified = true);
    world.scrollingPaused = false;
    expect(notified, true);
  });

  testWidgets("Declining continue ends the run", (tester) async {
    await pumpOffer(tester);

    world.declineContinue();

    expect(game.overlays.isActive(overlayIdContinueOffer), false);
    expect(game.overlays.isActive(overlayIdGameOver), true);
    verify(managers.statsManager.incCurrentGamesPlayed()).called(1);
  });

  testWidgets("Declining continue does nothing without an offer",
      (tester) async {
    await pumpWorld(tester);

    world.declineContinue();

    expect(game.overlays.isActive(overlayIdGameOver), false);
    verifyNever(managers.statsManager.incCurrentGamesPlayed());
  });

  testWidgets("Continuing does nothing without an offer", (tester) async {
    await pumpWorld(tester);

    world.continueRun();

    expect(game.overlays.isActive(overlayIdContinueCountdown), false);
    verifyNever(managers.analyticsWrapper.logEvent(name: "continue_used"));
  });

  testWidgets("Continuing starts the countdown", (tester) async {
    await pumpCountdown(tester);

    expect(game.overlays.isActive(overlayIdContinueOffer), false);
    expect(game.overlays.isActive(overlayIdContinueCountdown), true);
    expect(world.continueSecondsLeft.value, 5);
    expect(world.scrollingPaused, true);
    verify(managers.analyticsWrapper.logEvent(name: "continue_used")).called(1);
    verifyNever(managers.statsManager.incCurrentGamesPlayed());
  });

  testWidgets("Continuing places a miss tolerance line", (tester) async {
    await pumpOffer(tester);
    moveBoardsOnScreen();

    world.continueRun();
    await tester.pump();

    expect(lineCount(), 1);
    expect(world.scrollingPaused, true);
  });

  testWidgets("Continue line is placed below the color change line",
      (tester) async {
    await pumpWorld(tester);
    moveBoardsOnScreen();
    await changeColor(tester);
    var colorLineY = lines().single.absolutePosition.y;

    world.handleTargetHit(isCorrect: false);
    world.continueRun();
    await tester.pump();

    expect(lines().single.absolutePosition.y, greaterThan(colorLineY));
  });

  testWidgets("Continuing resets the target that ended the run",
      (tester) async {
    await pumpWorld(tester);
    await tester.pump(); // Ensures children are loaded.

    var target = game.descendants().whereType<Target>().first..pulse();
    world.handleTargetHit(isCorrect: false);
    expect(target.endedRun, isTrue);

    world.continueRun();
    expect(target.endedRun, isFalse);
  });

  testWidgets("Continue countdown ticks with game updates", (tester) async {
    await pumpCountdown(tester);

    world.update(0.5);
    expect(world.continueSecondsLeft.value, 5);

    world.update(0.5);
    expect(world.continueSecondsLeft.value, 4);
    expect(world.scrollingPaused, true);
    expect(game.overlays.isActive(overlayIdContinueCountdown), true);
  });

  testWidgets("Continue countdown resumes the game when finished",
      (tester) async {
    await pumpCountdown(tester);

    var notified = false;
    game.componentsNotifier<TapdWorld>().addListener(() => notified = true);

    for (var i = 0; i < 5; i++) {
      world.update(1);
    }

    expect(world.continueSecondsLeft.value, 0);
    expect(game.overlays.isActive(overlayIdContinueCountdown), false);
    expect(world.scrollingPaused, false);
    expect(notified, true);

    // The timer stops once the countdown finishes.
    world.update(1);
    expect(world.continueSecondsLeft.value, 0);
  });

  testWidgets("Continue is only offered once per run", (tester) async {
    await pumpCountdown(tester);
    for (var i = 0; i < 5; i++) {
      world.update(1);
    }

    world.handleTargetHit(isCorrect: false);

    expect(game.overlays.isActive(overlayIdContinueOffer), false);
    expect(game.overlays.isActive(overlayIdGameOver), true);
  });

  testWidgets("Continue is offered again in a new game", (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(600, 1000);

    await pumpCountdown(tester);
    for (var i = 0; i < 5; i++) {
      world.update(1);
    }

    world.play();
    world.handleTargetHit(isCorrect: false);

    expect(game.overlays.isActive(overlayIdContinueOffer), true);
  });

  testWidgets("Play discards a running continue countdown", (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(600, 1000);

    await pumpCountdown(tester);
    world.play();

    world.update(1);
    expect(world.continueSecondsLeft.value, 5);
  });

  Future<void> endRunWithScore(WidgetTester tester, int score) async {
    await pumpWorld(tester);
    world.play();
    for (var i = 0; i < score; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    world.handleTargetHit(isCorrect: false);
    world.declineContinue();
  }

  testWidgets("Ending a run earns coins", (tester) async {
    when(managers.coinsManager.withBonus(10)).thenReturn(20);
    await endRunWithScore(tester, 10);

    expect(world.runCoins, 20);
    verify(managers.coinsManager.earn(20)).called(1);
  });

  testWidgets("Run coins can be doubled once", (tester) async {
    await endRunWithScore(tester, 10);
    verify(managers.coinsManager.earn(10)).called(1);
    expect(world.canDoubleRunCoins, true);
    expect(world.didDoubleRunCoins, false);
    expect(world.didGetAdFreeBonus, false);

    world.doubleRunCoins();
    expect(world.didDoubleRunCoins, true);
    expect(world.runCoins, 20);
    expect(world.canDoubleRunCoins, false);
    verify(managers.coinsManager.earn(10)).called(1);

    world.doubleRunCoins();
    expect(world.runCoins, 20);
    verifyNever(managers.coinsManager.earn(any));
  });

  testWidgets("Run coins can't be doubled if ads were removed", (tester) async {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    await endRunWithScore(tester, 10);
    expect(world.canDoubleRunCoins, false);
  });

  testWidgets("Ad-free bonus is remembered from when the run ended",
      (tester) async {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    await endRunWithScore(tester, 10);
    expect(world.didGetAdFreeBonus, true);

    when(managers.purchasesManager.hasRemovedAds).thenReturn(false);
    expect(world.didGetAdFreeBonus, true);
  });

  testWidgets("Run coins can't be doubled if none were earned", (tester) async {
    await endRunWithScore(tester, 0);
    expect(world.canDoubleRunCoins, false);
  });

  testWidgets("Target changes emit streak popups", (tester) async {
    var popups = <GamePopup>[];
    world.popups.listen(popups.add);
    await pumpWorld(tester);
    world.play();

    await changeColor(tester);
    await changeColor(tester);

    expect(popups, [GamePopup.nice, GamePopup.great]);
    verify(managers.audioManager.playPopup(GamePopup.nice)).called(1);
    verify(managers.audioManager.playPopup(GamePopup.great)).called(1);
  });

  testWidgets("Streak popups are emitted with a fixed color", (tester) async {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);
    when(managers.preferenceManager.fixedColorIndex).thenReturn(1);
    var popups = <GamePopup>[];
    world.popups.listen(popups.add);
    await pumpWorld(tester);
    world.play();

    var startColor = world.color;
    for (var i = 1; i <= 20; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    await tester.pump();

    expect(world.color == startColor, true);
    expect(popups, [GamePopup.nice, GamePopup.great]);
  });

  testWidgets("Passing the high score emits a popup once", (tester) async {
    when(managers.statsManager.currentHighScore).thenReturn(3);
    var popups = <GamePopup>[];
    world.popups.listen(popups.add);
    await pumpWorld(tester);
    world.play();

    for (var i = 0; i < 6; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    await tester.pump();

    expect(popups, [GamePopup.newBest]);
    verify(managers.audioManager.playPopup(GamePopup.newBest)).called(1);
  });

  testWidgets("New best popup replaces a streak popup", (tester) async {
    when(managers.statsManager.currentHighScore).thenReturn(9);
    var popups = <GamePopup>[];
    world.popups.listen(popups.add);
    await pumpWorld(tester);
    world.play();

    await changeColor(tester);

    expect(popups, [GamePopup.newBest]);
    verify(managers.audioManager.playPopup(GamePopup.newBest)).called(1);
    verifyNever(managers.audioManager.playPopup(GamePopup.nice));
  });

  testWidgets("No new best popup without a high score", (tester) async {
    var popups = <GamePopup>[];
    world.popups.listen(popups.add);
    await pumpWorld(tester);
    world.play();

    for (var i = 0; i < 5; i++) {
      world.handleTargetHit(isCorrect: true);
    }
    await tester.pump();

    expect(popups, isEmpty);
    verifyNever(managers.audioManager.playPopup(any));
  });

  testWidgets("Beating the best only plays the popup's sound", (tester) async {
    when(managers.statsManager.currentHighScore).thenReturn(1);
    await pumpWorld(tester);

    world.handleTargetHit(isCorrect: true);
    clearInteractions(managers.audioManager);
    world.handleTargetHit(isCorrect: true);

    verify(managers.audioManager.playPopup(GamePopup.newBest)).called(1);
    verifyNever(managers.audioManager.playCorrectHit(any));
  });
}
