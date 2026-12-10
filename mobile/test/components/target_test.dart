import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/game.dart';
import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/jewel_shatter.dart';
import 'package:mobile/components/jewel_sparkle.dart';
import 'package:mobile/components/target.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/target_color.dart';
import 'package:mobile/target_jewel.dart';
import 'package:mobile/target_skin.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';

main() {
  late MockTargetBoard board;
  late MockTapdGame game;
  late MockTapdWorld world;
  late StubbedManagers managers;

  setUp(() {
    board = MockTargetBoard();
    when(board.position).thenReturn(NotifyingVector2.zero());
    when(board.parent).thenReturn(World());
    when(board.anchor).thenReturn(Anchor.topLeft);
    when(board.scale).thenReturn(NotifyingVector2.all(1));
    when(board.angle).thenReturn(0);
    world = MockTapdWorld();

    game = MockTapdGame();
    when(game.world).thenReturn(world);
    when(game.size).thenReturn(Vector2(400, 1000));
    when(game.hasLayout).thenReturn(true);

    managers = StubbedManagers();

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.preferenceManager.didOnboard).thenReturn(true);
  });

  Target buildTarget() {
    var target = Target(Vector2(0, 0), 50, board);
    target.world = world;
    target.game = game;
    return target;
  }

  void stubDifferentWorldColor(Target target) {
    when(world.color).thenAnswer((_) {
      var color = TargetColor.random();
      while (color == target.color) {
        color = TargetColor.random();
      }
      return color;
    });
  }

  Future<Target> buildLoadedTarget() async {
    WidgetsFlutterBinding.ensureInitialized();
    var target = buildTarget();
    await target.onLoad();
    return target;
  }

  /// Marks [target] as having passed the bottom of the screen.
  void passBottom(Target target) {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);
    target.position.y = game.size.y + target.height + 1;
    target.update(0);
  }

  /// Sets up [target] so its next update fades it, which shows whether its
  /// update ran.
  void stubFadeOnUpdate(Target target) {
    when(world.color).thenReturn(target.color);
    target.updateMissTolerance(target.absolutePosition.y - 1);
  }

  /// Taps [target] while it isn't the world's color, and finishes the pulse
  /// that follows, which ends the run.
  void hitIncorrectlyAndFinishPulse(Target target) {
    stubDifferentWorldColor(target);
    when(world.scrollingPaused).thenReturn(false);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});
    when(board.priority = any).thenAnswer((_) {});
    when(world.scrollingPaused = any).thenAnswer((_) {});
    when(board.add(any)).thenAnswer((_) {});
    target.onTapDown(MockTapDownEvent());
    target.children.whereType<ScaleEffect>().last.onComplete?.call();
  }

  /// Stubs a skin that shatters targets when they're broken.
  MockTargetSkin stubBreakingSkin() {
    var skin = MockTargetSkin();
    when(skin.breakEffect(index: anyNamed("index"), radius: anyNamed("radius")))
        .thenAnswer((_) => JewelShatter(jewel: TargetJewel.of(0), radius: 1));
    when(managers.preferenceManager.targetSkin).thenReturn(skin);
    return skin;
  }

  test("render paints the target with the player's skin", () async {
    var skin = MockTargetSkin();
    when(managers.preferenceManager.targetSkin).thenReturn(skin);
    var target = await buildLoadedTarget();
    var canvas = MockCanvas();
    target.render(canvas);
    verify(skin.paint(
      canvas,
      index: target.color.index,
      center: const Offset(50, 50),
      radius: 48.5,
      opacity: 1,
    )).called(1);
  });

  test("render paints a faded target faded", () async {
    var skin = MockTargetSkin();
    when(managers.preferenceManager.targetSkin).thenReturn(skin);
    var target = await buildLoadedTarget();
    stubFadeOnUpdate(target);
    target.update(0);
    target.render(MockCanvas());
    verify(skin.paint(
      any,
      index: anyNamed("index"),
      center: anyNamed("center"),
      radius: anyNamed("radius"),
      opacity: 0.5,
    )).called(1);
  });

  test("render uses the current skin each frame", () async {
    var target = await buildLoadedTarget();
    var skin = MockTargetSkin();
    when(managers.preferenceManager.targetSkin).thenReturn(skin);
    target.render(MockCanvas());
    verify(skin.paint(
      any,
      index: anyNamed("index"),
      center: anyNamed("center"),
      radius: anyNamed("radius"),
      opacity: anyNamed("opacity"),
    )).called(1);
  });

  test("renderTree skips a target above the screen", () async {
    var target = await buildLoadedTarget();
    target.position.y = -target.height - 1;
    var canvas = MockCanvas();
    target.renderTree(canvas);
    verifyNever(canvas.drawCircle(any, any, any));
  });

  test("renderTree skips a target below the screen", () async {
    var target = await buildLoadedTarget();
    target.position.y = game.size.y + target.height + 1;
    var canvas = MockCanvas();
    target.renderTree(canvas);
    verifyNever(canvas.drawCircle(any, any, any));
  });

  test("renderTree draws a target on the screen", () async {
    var target = await buildLoadedTarget();
    target.position.y = game.size.y / 2;
    var canvas = MockCanvas();
    target.renderTree(canvas);
    verify(canvas.drawCircle(any, any, any)).called(1);
  });

  test("renderTree uses the board's position", () async {
    when(board.position).thenReturn(NotifyingVector2(0, -2000));
    var target = await buildLoadedTarget();
    target.position.y = game.size.y / 2;
    var canvas = MockCanvas();
    target.renderTree(canvas);
    verifyNever(canvas.drawCircle(any, any, any));
  });

  test("updateTree skips a target above the screen", () async {
    var target = await buildLoadedTarget();
    stubFadeOnUpdate(target);
    target.position.y = -target.height - 1;
    target.updateTree(0);
    expect(target.opacity, 1);
  });

  test("updateTree skips a target below the screen that passed the bottom",
      () async {
    var target = await buildLoadedTarget();
    passBottom(target);
    stubFadeOnUpdate(target);
    target.updateTree(0);
    expect(target.opacity, 1);
  });

  test("updateTree updates a target that passed the bottom if it's visible",
      () async {
    var target = await buildLoadedTarget();
    passBottom(target);
    stubFadeOnUpdate(target);
    target.position.y = game.size.y / 2;
    target.updateTree(0);
    expect(target.opacity, closeTo(0.5, 0.01));
  });

  test("updateTree updates a target below the screen that hasn't passed",
      () async {
    var target = await buildLoadedTarget();
    target.position.y = game.size.y + target.height + 1;
    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);
    target.updateTree(0);
    verify(world.handleTargetMissed(any, any)).called(1);
  });

  test("onTapDown is a no-op when paused", () {
    when(world.scrollingPaused).thenReturn(true);

    var target = buildTarget();
    target.onTapDown(MockTapDownEvent());
    verifyNever(world.color);
  });

  test("onTapDown is a no-op if already hit", () {
    var target = buildTarget();
    when(world.scrollingPaused).thenReturn(false);
    when(world.color).thenReturn(target.color);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});

    // Initial hit.
    target.onTapDown(MockTapDownEvent());
    verify(world.color).called(1);

    // Next hit.
    target.onTapDown(MockTapDownEvent());
    verifyNever(world.color);
  });

  test("onTapDown is a no-op if user isn't onboarded", () {
    when(managers.preferenceManager.didOnboard).thenReturn(false);

    var target = buildTarget();
    when(world.scrollingPaused).thenReturn(false);
    when(world.color).thenReturn(target.color);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});

    target.onTapDown(MockTapDownEvent());
    verifyNever(world.color);
  });

  test("Correct hit", () {
    var target = buildTarget();
    when(world.scrollingPaused).thenReturn(false);
    when(world.color).thenReturn(target.color);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});

    target.onTapDown(MockTapDownEvent());
    var result =
        verify(world.handleTargetHit(isCorrect: captureAnyNamed("isCorrect")));
    result.called(1);
    expect(result.captured.first, true);
  });

  test("Incorrect hit", () {
    var target = buildTarget();
    stubDifferentWorldColor(target);
    when(world.scrollingPaused).thenReturn(false);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});
    when(board.priority = any).thenAnswer((_) {});
    when(world.scrollingPaused = any).thenAnswer((_) {});

    // Verify updated state.
    target.onTapDown(MockTapDownEvent());
    expect(target.priority, 1);

    var result = verify(board.priority = captureAny);
    result.called(1);
    expect(result.captured.first, 1);

    result = verify(world.scrollingPaused = captureAny);
    result.called(1);
    expect(result.captured.first, true);

    // Trigger pulse animation completion and verify state is reset.
    expect(target.children.last is ScaleEffect, isTrue);
    (target.children.last as ScaleEffect).onComplete?.call();

    expect(target.priority, 0);

    result = verify(board.priority = captureAny);
    result.called(1);
    expect(result.captured.first, 0);

    result =
        verify(world.handleTargetHit(isCorrect: captureAnyNamed("isCorrect")));
    result.called(1);
    expect(result.captured.first, false);

    verify(managers.audioManager.playIncorrectHit(any)).called(1);
    verify(managers.audioManager.playBreak()).called(1);
  });

  test("update is a no-op if passed the bottom of the screen", () {
    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    // Initial update to set _isPassedBottom to true.
    target.update(0);
    verify(world.handleTargetMissed(any, any)).called(1);

    // Next update that exits early.
    target.update(0);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update is a no-op when still on the screen", () {
    buildTarget().update(0);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update is a no-op if the difficulty allows missed targets", () {
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);

    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;
    target.update(0);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update is a no-op if color doesn't match", () {
    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;

    stubDifferentWorldColor(target);

    target.update(0);
    verify(world.color).called(1);
    verifyNever(world.scrollingPaused);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update is a no-op if already hit", () {
    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    // Mark target as hit.
    target.onTapDown(MockTapDownEvent());
    var result =
        verify(world.handleTargetHit(isCorrect: captureAnyNamed("isCorrect")));
    result.called(1);
    expect(result.captured.first, true);
    verify(world.scrollingPaused).called(1);
    verify(world.color).called(1);

    // Verify early exit.
    target.update(0);
    verify(world.color).called(1);
    verifyNever(world.scrollingPaused);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update is a no-op if scrolling is paused", () {
    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(true);

    // Verify early exit.
    target.update(0);
    verify(world.scrollingPaused).called(1);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("update handles target missed", () {
    var target = buildTarget();
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    // Verify early exit.
    target.update(0);
    verify(world.handleTargetMissed(any, any)).called(1);
  });

  test("update is a no-op if the miss is tolerated", () {
    var target = buildTarget();
    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    target.update(0);
    verifyNever(world.handleTargetMissed(any, any));
  });

  test("updateMissTolerance revokes tolerance for a target above y", () {
    var target = buildTarget();
    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.updateMissTolerance(target.absolutePosition.y + 1);
    target.position.y = game.size.y + target.height + 1;

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    target.update(0);
    verify(world.handleTargetMissed(any, any)).called(1);
  });

  test("Tolerated target matching the current color is faded", () async {
    var target = await buildLoadedTarget();
    when(world.color).thenReturn(target.color);

    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.update(0);
    expect(target.opacity, closeTo(0.5, 0.01));
  });

  test("Tolerated target of another color isn't faded", () async {
    var target = await buildLoadedTarget();
    stubDifferentWorldColor(target);

    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.update(0);
    expect(target.opacity, 1);
  });

  test("Faded target is restored when the current color changes", () async {
    var target = await buildLoadedTarget();
    when(world.color).thenReturn(target.color);
    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.update(0);
    expect(target.opacity, closeTo(0.5, 0.01));

    stubDifferentWorldColor(target);
    target.update(0);
    expect(target.opacity, 1);
  });

  test("reset clears miss tolerance and fading", () async {
    var target = await buildLoadedTarget();
    when(world.color).thenAnswer((_) => target.color);
    when(world.scrollingPaused).thenReturn(false);
    target.updateMissTolerance(target.absolutePosition.y - 1);
    target.update(0);
    expect(target.opacity, closeTo(0.5, 0.01));

    target.reset();
    expect(target.opacity, 1);

    target.position.y = game.size.y + target.height + 1;
    target.update(0);
    verify(world.handleTargetMissed(any, any)).called(1);
  });

  test("reset", () async {
    WidgetsFlutterBinding.ensureInitialized();
    var target = buildTarget();

    when(world.color).thenReturn(target.color);
    when(world.scrollingPaused).thenReturn(false);

    // Mark target as hit.
    target.onTapDown(MockTapDownEvent());
    var result =
        verify(world.handleTargetHit(isCorrect: captureAnyNamed("isCorrect")));
    result.called(1);
    expect(result.captured.first, true);

    expect(target.children.whereType<ScaleEffect>(), isNotEmpty);
    target.scale.setValues(0.2, 0.2);

    target.reset();
    expect(target.children.whereType<ScaleEffect>(), isEmpty);
    expect(target.scale, Vector2.all(1));
  });

  test("reset leaves an incorrect hit pulse to finish", () {
    when(world.scrollingPaused = any).thenAnswer((_) {});
    when(board.priority = any).thenAnswer((_) {});
    var target = buildTarget();

    target.pulse();
    var pulse = target.children.whereType<ScaleEffect>().single;

    target.reset();
    expect(target.children, contains(pulse));
  });

  test("pulse", () {
    when(world.scrollingPaused = any).thenAnswer((_) {});
    var target = buildTarget();
    target.pulse();
    verify(world.scrollingPaused = any).called(1);
  });

  test("resetIfEndedRun resets a target that ended the run", () {
    var target = buildTarget();
    stubDifferentWorldColor(target);
    when(world.scrollingPaused).thenReturn(false);
    when(world.scrollingPaused = any).thenAnswer((_) {});
    when(board.priority = any).thenAnswer((_) {});
    target.onTapDown(MockTapDownEvent());

    expect(target.endedRun, isTrue);

    target.resetIfEndedRun();
    expect(target.endedRun, isFalse);
  });

  test("resetIfEndedRun is a no-op if the target didn't end the run", () async {
    var target = await buildLoadedTarget();
    stubFadeOnUpdate(target);
    target.update(0);
    target.resetIfEndedRun();
    // Resetting would have cleared the fade.
    expect(target.opacity, closeTo(0.5, 0.01));
  });

  test("Correct hit adds the skin's hit effect at the target's center", () {
    when(managers.preferenceManager.targetSkin).thenReturn(JewelSkin());
    var target = Target(Vector2(30, 40), 50, board)
      ..world = world
      ..game = game;
    when(world.scrollingPaused).thenReturn(false);
    when(world.color).thenReturn(target.color);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});
    when(board.add(any)).thenAnswer((_) {});

    target.onTapDown(MockTapDownEvent());
    var effect = verify(board.add(captureAny)).captured.single;
    expect(effect, isA<JewelSparkle>());
    expect((effect as JewelSparkle).position, Vector2(30, 40));
  });

  test("Correct hit adds nothing to the board for a skin without a hit effect",
      () {
    var target = buildTarget();
    when(world.scrollingPaused).thenReturn(false);
    when(world.color).thenReturn(target.color);
    when(world.handleTargetHit(isCorrect: anyNamed("isCorrect")))
        .thenAnswer((_) {});

    target.onTapDown(MockTapDownEvent());
    verifyNever(board.add(any));
  });

  test("Ending the run breaks a target whose skin has a break effect", () {
    var skin = stubBreakingSkin();
    var target = buildTarget();
    hitIncorrectlyAndFinishPulse(target);

    expect(target.isBroken, isTrue);
    expect(verify(board.add(captureAny)).captured.single, isA<JewelShatter>());

    target.render(MockCanvas());
    verifyNever(skin.paint(
      any,
      index: anyNamed("index"),
      center: anyNamed("center"),
      radius: anyNamed("radius"),
      opacity: anyNamed("opacity"),
    ));
  });

  test(
      "Ending the run leaves a target unbroken for a skin without a break effect",
      () {
    var target = buildTarget();
    hitIncorrectlyAndFinishPulse(target);
    expect(target.isBroken, isFalse);
    verifyNever(board.add(any));
  });

  test("reset unbreaks the target", () {
    stubBreakingSkin();
    var target = buildTarget();
    hitIncorrectlyAndFinishPulse(target);
    expect(target.isBroken, isTrue);

    target.reset();
    expect(target.isBroken, isFalse);
  });

  test("A breaking target doesn't end the run until it has broken", () {
    stubBreakingSkin();
    hitIncorrectlyAndFinishPulse(buildTarget());
    verifyNever(world.handleTargetHit(isCorrect: anyNamed("isCorrect")));
  });

  testWithFlameGame("The run ends once the break effect finishes",
      (flameGame) async {
    stubBreakingSkin();
    var target = buildTarget();
    hitIncorrectlyAndFinishPulse(target);
    var effect = verify(board.add(captureAny)).captured.single as JewelShatter;

    await flameGame.ensureAdd(effect);
    flameGame.update(1);
    flameGame.update(0);
    await effect.removed;

    verify(world.handleTargetHit(isCorrect: false)).called(1);
  });

  test("A broken target ignores taps", () {
    stubBreakingSkin();
    var target = buildTarget();
    hitIncorrectlyAndFinishPulse(target);
    clearInteractions(managers.audioManager);

    target.onTapDown(MockTapDownEvent());
    verifyNever(managers.audioManager.playIncorrectHit(any));
  });
}
