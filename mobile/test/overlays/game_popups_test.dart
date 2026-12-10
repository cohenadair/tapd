import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/overlays/game_popups.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;
  late MockTapdWorld world;
  late StreamController<GamePopup> controller;

  setUp(() {
    managers = StubbedManagers();
    controller = StreamController<GamePopup>.broadcast();
    world = MockTapdWorld();
    when(world.popups).thenAnswer((_) => controller.stream);
  });

  tearDown(() => controller.close());

  testWidgets("Popup is shown, then hidden", (tester) async {
    await pumpContext(tester, (_) => GamePopups(world));
    await tester.pumpAndSettle();
    expect(find.text("Nice!"), findsNothing);

    controller.add(GamePopup.nice);
    await tester.pump();
    await tester.pump();
    expect(find.text("Nice!"), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text("Nice!"), findsNothing);
  });

  testWidgets("A new popup replaces the current one", (tester) async {
    await pumpContext(tester, (_) => GamePopups(world));
    await tester.pumpAndSettle();

    controller.add(GamePopup.nice);
    await tester.pump();
    controller.add(GamePopup.newBest);
    await tester.pump();
    await tester.pump();

    expect(find.text("Nice!"), findsNothing);
    expect(find.text("New Best!"), findsOneWidget);
  });

  testWidgets("Popup color climbs with the streak", (tester) async {
    await pumpContext(tester, (_) => GamePopups(world));
    await tester.pumpAndSettle();

    Future<Color?> colorOf(GamePopup popup, String text) async {
      controller.add(popup);
      await tester.pump();
      await tester.pump();
      return tester.widget<Text>(find.text(text)).style?.color;
    }

    expect(await colorOf(GamePopup.nice, "Nice!"), colorLightText);
    var amazing = await colorOf(GamePopup.amazing, "Amazing!");
    expect(
      amazing,
      Theme.of(tester.element(find.text("Amazing!"))).colorScheme.primary,
    );
    expect(await colorOf(GamePopup.legendary, "Legendary!"), colorCoin);
    expect(await colorOf(GamePopup.newBest, "New Best!"), colorCoin);
  });

  testWidgets("Popup only fades when motion is reduced", (tester) async {
    when(managers.accessibilityFeatures.reduceMotion).thenReturn(true);
    await pumpContext(tester, (_) => GamePopups(world));
    await tester.pumpAndSettle();

    controller.add(GamePopup.nice);
    await tester.pump();
    await tester.pump();

    expect(find.text("Nice!"), findsOneWidget);
    expect(
      find.ancestor(of: find.text("Nice!"), matching: find.byType(Stack)),
      isNot(findsWidgets),
    );
    await tester.pumpAndSettle();
    expect(find.text("Nice!"), findsNothing);
  });

  testWidgets("Popup stays readable with animations off", (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpContext(tester, (_) => GamePopups(world));
    await tester.pumpAndSettle();

    controller.add(GamePopup.nice);
    // The animation starts timing on its first frame.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("Nice!"), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
