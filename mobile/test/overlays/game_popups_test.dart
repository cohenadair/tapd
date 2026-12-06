import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/overlays/game_popups.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late MockTapdWorld world;
  late StreamController<GamePopup> controller;

  setUp(() {
    StubbedManagers();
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
}
