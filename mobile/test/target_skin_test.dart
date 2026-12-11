import 'test_utils/stubbed_managers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/jewel_shatter.dart';
import 'package:mobile/components/jewel_sparkle.dart';
import 'package:mobile/target_jewel.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_sticker.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mockito/mockito.dart';

import 'mocks/mocks.mocks.dart';

void main() {
  late MockCanvas canvas;

  setUp(() {
    canvas = MockCanvas();
  });

  void paint(TargetSkin skin, {double opacity = 1, double radius = 5}) {
    skin.paint(
      canvas,
      index: 2,
      center: const Offset(10, 20),
      radius: radius,
      opacity: opacity,
    );
  }

  Paint fill() =>
      verify(canvas.drawCircle(Offset.zero, 1, captureAny)).captured.last
          as Paint;

  test("PaletteSkin color is the slot's palette color", () {
    expect(PaletteSkin(TargetPalette.standard.colors!).colorOf(2),
        isSameColorAs(TargetPalette.standard.colors![2]));
  });

  test("PaletteSkin is drawn smaller on the scoreboard", () {
    expect(
        PaletteSkin(TargetPalette.standard.colors!).scoreboardSizeFactor, 0.8);
  });

  test("Every skin but jewels is drawn smaller on the scoreboard", () {
    expect(ShapeSkin().scoreboardSizeFactor, 0.8);
    expect(FruitSkin().scoreboardSizeFactor, 0.8);
    expect(AnimalSkin().scoreboardSizeFactor, 0.8);
  });

  test("Jewels are drawn at full size on the scoreboard", () {
    expect(JewelSkin().scoreboardSizeFactor, 1);
  });

  test("PaletteSkin fills the target's circle with its gradient", () {
    paint(PaletteSkin(TargetPalette.standard.colors!));
    verify(canvas.translate(10, 20)).called(1);
    verify(canvas.scale(5)).called(1);
    var circlePaint = fill();
    expect(circlePaint.shader, isNotNull);
    expect(circlePaint.color.a, 1);
    verify(canvas.restore()).called(1);
  });

  test("PaletteSkin fades the fill", () {
    paint(PaletteSkin(TargetPalette.standard.colors!), opacity: 0.5);
    expect(fill().color.a, closeTo(0.5, 0.01));
  });

  test("PaletteSkin reuses fills for the same slot and opacity", () {
    var skin = PaletteSkin(TargetPalette.standard.colors!);
    paint(skin);
    var first = fill();
    paint(skin);
    expect(fill(), same(first));
    paint(skin, opacity: 0.5);
    expect(fill(), isNot(same(first)));
  });

  test("PaletteSkin reuses fills across target sizes", () {
    var skin = PaletteSkin(TargetPalette.standard.colors!);
    paint(skin);
    var first = fill();
    paint(skin, radius: 20);
    expect(fill(), same(first));
  });

  test("ShapeSkin color is the shape color for every slot", () {
    expect(ShapeSkin().colorOf(0), isSameColorAs(colorShape));
    expect(ShapeSkin().colorOf(7), isSameColorAs(colorShape));
  });

  test("ShapeSkin draws the slot's shape, a little smaller than its circle",
      () {
    paint(ShapeSkin());
    verify(canvas.translate(10, 20)).called(1);
    expect(verify(canvas.scale(captureAny)).captured.single,
        closeTo(5 * 0.85, 0.001));
    expect(
        (verify(canvas.drawPath(any, captureAny)).captured.single as Paint)
            .color,
        isSameColorAs(colorShape));
    verifyNever(canvas.drawCircle(any, any, any));
  });

  test("ShapeSkin fades the shape", () {
    paint(ShapeSkin(), opacity: 0.5);
    expect(
        (verify(canvas.drawPath(any, captureAny)).captured.single as Paint)
            .color
            .a,
        closeTo(0.5, 0.01));
  });

  test("ShapeSkin reuses paints for the same opacity", () {
    var skin = ShapeSkin();
    paint(skin);
    var first = verify(canvas.drawPath(any, captureAny)).captured.single;
    paint(skin);
    expect(
        verify(canvas.drawPath(any, captureAny)).captured.single, same(first));
    paint(skin, opacity: 0.5);
    expect(verify(canvas.drawPath(any, captureAny)).captured.single,
        isNot(same(first)));
  });

  List<Paint> drawnPaints() =>
      verify(canvas.drawPath(any, captureAny)).captured.cast<Paint>();

  test("Only JewelSkin grows in previews", () {
    expect(PaletteSkin(TargetPalette.standard.colors!).previewRadiusBonus, 0);
    expect(ShapeSkin().previewRadiusBonus, 0);
    expect(JewelSkin().previewRadiusBonus, 1);
  });

  test("JewelSkin color is the slot's jewel color", () {
    expect(JewelSkin().colorOf(4), isSameColorAs(TargetJewel.of(4).color));
  });

  test("JewelSkin draws facets, table, sparkle, and outline, with no circle",
      () {
    paint(JewelSkin());
    verify(canvas.translate(10, 20)).called(1);
    expect(verify(canvas.scale(captureAny)).captured.single,
        closeTo(5 * 0.92, 0.001));
    expect(drawnPaints().length, TargetJewel.of(2).facets.length + 3);
    verifyNever(canvas.drawCircle(any, any, any));
    verify(canvas.restore()).called(1);
  });

  test("JewelSkin fades every part", () {
    paint(JewelSkin(), opacity: 0.5);
    for (var paint in drawnPaints()) {
      expect(paint.color.a, lessThanOrEqualTo(0.51));
    }
  });

  test("JewelSkin reuses paints for the same slot and opacity", () {
    var skin = JewelSkin();
    paint(skin);
    var first = drawnPaints().first;
    paint(skin);
    expect(drawnPaints().first, same(first));
    paint(skin, opacity: 0.5);
    expect(drawnPaints().first, isNot(same(first)));
  });

  test("hitEffect is null for skins without one", () {
    expect(
        PaletteSkin(TargetPalette.standard.colors!)
            .hitEffect(index: 2, radius: 5),
        isNull);
    expect(ShapeSkin().hitEffect(index: 2, radius: 5), isNull);
  });

  test("breakEffect is null for skins without one", () {
    expect(
        PaletteSkin(TargetPalette.standard.colors!)
            .breakEffect(index: 2, radius: 5),
        isNull);
    expect(ShapeSkin().breakEffect(index: 2, radius: 5), isNull);
  });

  test("Sticker skins use their sticker's color", () {
    expect(FruitSkin().colorOf(4), TargetSticker.fruit[4].color);
    expect(AnimalSkin().colorOf(4), TargetSticker.animals[4].color);
  });

  test("Sticker skins don't grow in previews", () {
    expect(FruitSkin().previewRadiusBonus, 0);
    expect(AnimalSkin().previewRadiusBonus, 0);
  });

  test("A sticker is scaled to its circle", () {
    paint(FruitSkin());
    verify(canvas.scale(any)).called(1);
    expect(drawnPaints().length, TargetSticker.fruit[2].paths.length);
  });

  test("An opaque sticker doesn't use a layer", () {
    paint(AnimalSkin());
    verifyNever(canvas.saveLayer(any, any));
  });

  test("A faded sticker is faded as one layer", () {
    paint(AnimalSkin(), opacity: 0.5);
    var layer = verify(canvas.saveLayer(any, captureAny)).captured.single;
    expect((layer as Paint).color.a, closeTo(0.5, 0.01));
    // The layer, the sticker's offset, and the skin's transform.
    verify(canvas.restore()).called(3);
  });

  test("Sticker skins have no effects", () {
    expect(FruitSkin().hitEffect(index: 2, radius: 5), isNull);
    expect(AnimalSkin().breakEffect(index: 2, radius: 5), isNull);
  });

  test("JewelSkin sparkles when hit", () {
    expect(JewelSkin().hitEffect(index: 2, radius: 5), isA<JewelSparkle>());
  });

  test("JewelSkin shatters when broken", () {
    expect(JewelSkin().breakEffect(index: 2, radius: 5), isA<JewelShatter>());
  });

  test("JewelSkin has no effects when motion is reduced", () {
    var managers = StubbedManagers();
    when(managers.accessibilityFeatures.reduceMotion).thenReturn(true);
    expect(JewelSkin().hitEffect(index: 2, radius: 5), isNull);
    expect(JewelSkin().breakEffect(index: 2, radius: 5), isNull);
  });
}
