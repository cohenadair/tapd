import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/widgets/menu_title.dart';
import 'package:mobile/widgets/target_circle.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  setUp(() {
    StubbedManagers();
  });

  testWidgets("Shows the title under a row of targets", (tester) async {
    await pumpContext(tester, (_) => const MenuTitle("Tapd"));
    expect(find.text("Tapd"), findsOneWidget);
    expect(find.byType(TargetCircle), findsNWidgets(5));
    expect(find.byKey(const ValueKey("MissedTarget")), findsNothing);
  });

  testWidgets("A title too wide for the screen stays on one line",
      (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: SizedBox(width: 200, child: MenuTitle("Game Over")),
      ),
    );

    var paragraph =
        tester.renderObject<RenderParagraph>(find.text("Game Over"));
    expect(
      paragraph
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 9),
          )
          .map((box) => box.top)
          .toSet(),
      hasLength(1),
    );
  });

  testWidgets("Draws the last target as missed", (tester) async {
    await pumpContext(
      tester,
      (_) => const MenuTitle("Game Over", missesLast: true),
    );
    expect(find.byType(TargetCircle), findsNWidgets(4));
    expect(find.byKey(const ValueKey("MissedTarget")), findsOneWidget);
  });
}
