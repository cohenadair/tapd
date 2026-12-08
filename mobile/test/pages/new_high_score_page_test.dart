import 'package:confetti/confetti.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/pages/new_high_score_page.dart';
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

    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.preferenceManager.isSoundOn).thenReturn(false);
    when(managers.statsManager.currentHighScore).thenReturn(72);
    when(managers.confettiWrapper
            .newConfettiController(duration: anyNamed("duration")))
        .thenAnswer((invocation) => ConfettiController(
            duration: invocation.namedArguments[#duration] as Duration));

    world = MockTapdWorld();
    when(world.bestAtStart).thenReturn(58);
    when(world.runDifficulty).thenReturn(Difficulty.normal);

    game = MockTapdGame();
    when(game.world).thenReturn(world);
  });

  // The confetti loops forever, so these tests pump frames rather than
  // settling.
  Future<void> pumpPage(WidgetTester tester) async {
    await pumpContext(tester, (_) => NewHighScorePage(game));
    await tester.pump();
  }

  testWidgets("Score and difficulty are shown", (tester) async {
    await pumpPage(tester);
    expect(find.text("New High Score"), findsOneWidget);
    expect(find.text("72"), findsOneWidget);
    expect(find.text("Normal"), findsOneWidget);
  });

  testWidgets("Button labels shrink instead of wrapping", (tester) async {
    await pumpContext(tester, (_) => NewHighScorePage(game));
    for (var label in ["Share", "Continue"]) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(FittedBox)),
        findsOneWidget,
      );
    }
  });

  testWidgets("Old best is shown", (tester) async {
    await pumpPage(tester);
    expect(find.text("Old best: 58"), findsOneWidget);
  });

  testWidgets("Old best is hidden on a first score", (tester) async {
    when(world.bestAtStart).thenReturn(0);
    await pumpPage(tester);
    expect(find.textContaining("Old best"), findsNothing);
  });

  testWidgets("Confetti plays", (tester) async {
    await pumpPage(tester);
    expect(
      tester
          .widget<ConfettiWidget>(find.byType(ConfettiWidget))
          .confettiController
          .state,
      ConfettiControllerState.playing,
    );
  });

  testWidgets("Share shares the score", (tester) async {
    var isShared = false;
    when(managers.shareWrapper.share(
      any,
      files: anyNamed("files"),
      fileNameOverrides: anyNamed("fileNameOverrides"),
      sharePositionOrigin: anyNamed("sharePositionOrigin"),
    )).thenAnswer((_) async {
      isShared = true;
      return const ShareResult("", ShareResultStatus.success);
    });
    await pumpPage(tester);

    await tester.ensureVisible(find.text("Share"));
    await tester.pump();
    await tapAndShare(tester, find.text("Share"), isShared: () => isShared);

    verify(managers.shareWrapper.share(
      "I scored 72 on Normal in Tapd! Can you beat me? https://tapd.ca",
      files: anyNamed("files"),
      fileNameOverrides: anyNamed("fileNameOverrides"),
      sharePositionOrigin: anyNamed("sharePositionOrigin"),
    )).called(1);
  });

  testWidgets("Continue closes the page", (tester) async {
    await pumpContext(
      tester,
      (context) => TextButton(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => NewHighScorePage(game))),
        child: const Text("Open"),
      ),
    );
    await tester.tap(find.text("Open"));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NewHighScorePage), findsOneWidget);

    await tester.ensureVisible(find.text("Continue"));
    await tester.tap(find.text("Continue"));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NewHighScorePage), findsNothing);
  });

  testWidgets("There's no app bar or close button", (tester) async {
    await pumpPage(tester);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(CloseButton), findsNothing);
  });

  testWidgets("Confetti doesn't play when motion is reduced", (tester) async {
    when(managers.accessibilityFeatures.reduceMotion).thenReturn(true);
    await pumpPage(tester);
    expect(
      tester
          .widget<ConfettiWidget>(find.byType(ConfettiWidget))
          .confettiController
          .state,
      isNot(ConfettiControllerState.playing),
    );
  });
}
