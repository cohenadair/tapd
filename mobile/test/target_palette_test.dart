import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/target_palette.dart';

import 'test_utils/test_utils.dart';

void main() {
  test("Every preset palette has colorCount colors", () {
    for (var palette in TargetPalette.values) {
      if (palette.colors == null) {
        continue;
      }
      expect(palette.colors!.length, TargetPalette.colorCount);
    }
  });

  test("Custom has no preset colors", () {
    expect(TargetPalette.custom.colors, isNull);
  });

  test("Swatches include every preset color", () {
    for (var color in [
      ...TargetPalette.standard.colors!,
      ...TargetPalette.colorBlindFriendly.colors!,
    ]) {
      expect(TargetPalette.swatches, contains(color));
    }
  });

  testWidgets("displayName for standard", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetPalette.standard.displayName(context), "Default");
  });

  testWidgets("displayName for colorBlindFriendly", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetPalette.colorBlindFriendly.displayName(context),
        "Colour-Blind Friendly");
  });

  testWidgets("displayName for custom", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetPalette.custom.displayName(context), "Custom");
  });

  test("displayOrder lists every palette once, with custom last", () {
    expect(TargetPalette.displayOrder.toSet(), TargetPalette.values.toSet());
    expect(TargetPalette.displayOrder.length, TargetPalette.values.length);
    expect(TargetPalette.displayOrder.last, TargetPalette.custom);
  });

  test("Only the coin palettes cost coins", () {
    expect(TargetPalette.standard.isFree, true);
    expect(TargetPalette.colorBlindFriendly.isFree, true);
    expect(TargetPalette.custom.isFree, true);
    expect(TargetPalette.neon.isFree, false);
    expect(TargetPalette.jewel.isFree, false);
    expect(TargetPalette.pastel.isFree, false);
  });

  test("Coin palettes have distinct colors", () {
    for (var palette in [
      TargetPalette.neon,
      TargetPalette.jewel,
      TargetPalette.pastel,
    ]) {
      expect(palette.colors!.toSet().length, TargetPalette.colorCount);
    }
  });

  testWidgets("displayName for coin palettes", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    expect(TargetPalette.neon.displayName(context), "Neon");
    expect(TargetPalette.jewel.displayName(context), "Jewel");
    expect(TargetPalette.pastel.displayName(context), "Pastel");
  });
}
