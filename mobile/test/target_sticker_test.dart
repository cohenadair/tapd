import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_sticker.dart';
import 'package:mockito/mockito.dart';

import 'mocks/mocks.mocks.dart';

void main() {
  var all = {
    "Fruit": TargetSticker.fruit,
    "Animals": TargetSticker.animals,
  };

  test("Every target slot has a sticker", () {
    for (var stickers in all.values) {
      expect(stickers.length, TargetPalette.colorCount);
    }
  });

  test("Every sticker in a set has its own color", () {
    for (var stickers in all.values) {
      expect(stickers.map((s) => s.color).toSet().length, stickers.length);
    }
  });

  test("Every sticker fits within its square", () {
    for (var entry in all.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        // Points along each path, because the bounds of a turned oval are
        // bigger than the oval itself.
        for (var metric
            in entry.value[i].paths.expand((path) => path.computeMetrics())) {
          for (var distance = 0.0; distance < metric.length; distance++) {
            var point = metric.getTangentForOffset(distance)!.position;
            expect(max(point.dx.abs(), point.dy.abs()),
                lessThanOrEqualTo(TargetSticker.extent),
                reason: "${entry.key} $i");
          }
        }
      }
    }
  });

  test("draw paints every layer", () {
    var canvas = MockCanvas();
    var sticker = TargetSticker.fruit.first;
    sticker.draw(canvas);
    verify(canvas.drawPath(any, any)).called(sticker.paths.length);
  });
}
