import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_type.dart';

import 'test_utils/test_utils.dart';

void main() {
  testWidgets("displayName for colors", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.colors.displayName(context), "Colours");
  });

  testWidgets("displayName for shapes", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.shapes.displayName(context), "Shapes");
  });

  testWidgets("chooseTitle for colors", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.colors.chooseTitle(context), "Colour");
  });

  testWidgets("chooseTitle for shapes", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.shapes.chooseTitle(context), "Shape");
  });

  testWidgets("chooseMessage for colors", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.colors.chooseMessage(context),
        startsWith("Selecting a colour ensures"));
  });

  testWidgets("chooseMessage for shapes", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.shapes.chooseMessage(context),
        startsWith("Selecting a shape ensures"));
  });

  test("skin for colors paints the given colors", () {
    expect(
      (TargetType.colors.skin(TargetPalette.colorBlindFriendly.colors!)
              as PaletteSkin)
          .colors,
      TargetPalette.colorBlindFriendly.colors,
    );
  });

  test("skin for shapes draws shapes", () {
    expect(TargetType.shapes.skin(TargetPalette.standard.colors!),
        isA<ShapeSkin>());
  });

  testWidgets("displayName for jewels", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.jewels.displayName(context), "Jewels");
  });

  testWidgets("chooseTitle and chooseMessage for jewels", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.jewels.chooseTitle(context), "Jewel");
    expect(TargetType.jewels.chooseMessage(context),
        startsWith("Selecting a jewel ensures"));
  });

  test("skin for jewels draws jewels", () {
    expect(TargetType.jewels.skin(TargetPalette.standard.colors!),
        isA<JewelSkin>());
  });

  testWidgets("Strings for fruit", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.fruit.displayName(context), "Fruit");
    expect(TargetType.fruit.chooseTitle(context), "Fruit");
    expect(TargetType.fruit.chooseMessage(context),
        startsWith("Selecting a fruit ensures"));
  });

  testWidgets("Strings for animals", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetType.animals.displayName(context), "Animals");
    expect(TargetType.animals.chooseTitle(context), "Animal");
    expect(TargetType.animals.chooseMessage(context),
        startsWith("Selecting an animal ensures"));
  });

  test("skin for fruit draws fruit", () {
    expect(TargetType.fruit.skin(TargetPalette.standard.colors!),
        isA<FruitSkin>());
  });

  test("skin for animals draws animals", () {
    expect(TargetType.animals.skin(TargetPalette.standard.colors!),
        isA<AnimalSkin>());
  });

  test("Display order lists every type, from free to most expensive", () {
    expect(TargetType.displayOrder.toSet(), TargetType.values.toSet());
    var prices = TargetType.displayOrder.map((type) => type.price).toList();
    expect(prices, [...prices]..sort());
  });

  test("Stored indexes of the original types don't change", () {
    expect(TargetType.colors.index, 0);
    expect(TargetType.shapes.index, 1);
    expect(TargetType.jewels.index, 2);
  });

  test("Type prices", () {
    expect(TargetType.colors.isFree, true);
    expect(TargetType.shapes.isFree, true);
    expect(TargetType.fruit.price, 2500);
    expect(TargetType.animals.price, 5000);
    expect(TargetType.jewels.price, 7500);
    expect(TargetType.jewels.unlockedKey,
        PreferenceManager.keyUnlockedTargetTypes);
  });
}
