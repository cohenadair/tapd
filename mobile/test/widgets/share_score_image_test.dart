import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/widgets/menu_title.dart';
import 'package:mobile/widgets/share_score_image.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.hard);
  });

  testWidgets("Image shows the score, difficulty, and challenge",
      (tester) async {
    await pumpContext(
      tester,
      (_) => Material(
        child: SizedBox.fromSize(
          size: ShareScoreImage.size,
          child: ShareScoreImage(72),
        ),
      ),
    );
    expect(find.byType(MenuTitle), findsOneWidget);
    expect(find.text("Tapd"), findsOneWidget);
    expect(find.text("72"), findsOneWidget);
    expect(find.text("Hard"), findsOneWidget);
    expect(find.text("Can you beat me?"), findsOneWidget);
    expect(find.text("tapd.ca"), findsOneWidget);
  });
}
