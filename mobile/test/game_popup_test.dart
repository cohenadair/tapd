import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/game_popup.dart';

import 'test_utils/test_utils.dart';

void main() {
  test("forTargetChange follows the streak", () {
    expect(GamePopup.forTargetChange(1), GamePopup.nice);
    expect(GamePopup.forTargetChange(3), GamePopup.awesome);
    expect(GamePopup.forTargetChange(6), GamePopup.legendary);
  });

  test("forTargetChange repeats the last popup", () {
    expect(GamePopup.forTargetChange(20), GamePopup.legendary);
  });

  test("forTargetChange clamps counts below 1", () {
    expect(GamePopup.forTargetChange(0), GamePopup.nice);
  });

  testWidgets("text", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(GamePopup.nice.text(context), "Nice!");
    expect(GamePopup.great.text(context), "Great!");
    expect(GamePopup.awesome.text(context), "Awesome!");
    expect(GamePopup.amazing.text(context), "Amazing!");
    expect(GamePopup.unstoppable.text(context), "Unstoppable!");
    expect(GamePopup.legendary.text(context), "Legendary!");
    expect(GamePopup.newBest.text(context), "New Best!");
  });
}
