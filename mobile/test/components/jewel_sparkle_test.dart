import 'dart:math';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/jewel_sparkle.dart';
import 'package:mobile/target_jewel.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';

void main() {
  late MockCanvas canvas;

  setUp(() {
    canvas = MockCanvas();
  });

  JewelSparkle buildSparkle() =>
      JewelSparkle(jewel: TargetJewel.of(0), radius: 10, random: Random(1));

  double farthestSparkle() {
    var captured = verify(canvas.translate(captureAny, captureAny)).captured;
    var farthest = 0.0;
    for (var i = 0; i < captured.length; i += 2) {
      var x = captured[i] as double;
      var y = captured[i + 1] as double;
      farthest = max(farthest, sqrt(x * x + y * y));
    }
    return farthest;
  }

  test("render draws every sparkle, alternating white and the jewel's color",
      () {
    buildSparkle().render(canvas);
    var paints =
        verify(canvas.drawPath(any, captureAny)).captured.cast<Paint>();
    expect(paints.length, 6);
    expect(paints[0].color, isSameColorAs(Colors.white));
    expect(paints[1].color, isSameColorAs(TargetJewel.of(0).tableColor));
  });

  test("render draws nothing once the sparkles have shrunk away", () {
    var sparkle = buildSparkle()..update(0.4);
    sparkle.render(canvas);
    verifyNever(canvas.drawPath(any, any));
  });

  test("Sparkles fly outward over time", () {
    var sparkle = buildSparkle();
    sparkle.render(canvas);
    var start = farthestSparkle();
    sparkle.update(0.2);
    sparkle.render(canvas);
    expect(farthestSparkle(), greaterThan(start));
  });

  testWithFlameGame("Sparkle removes itself when done", (game) async {
    var sparkle = buildSparkle();
    await game.ensureAdd(sparkle);

    game.update(0.39);
    await game.ready();
    expect(sparkle.isMounted, isTrue);

    game.update(0.02);
    await game.ready();
    expect(sparkle.isMounted, isFalse);
  });
}
