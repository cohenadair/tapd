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

  /// Points along each sticker's outline, after it's centered.
  Iterable<Offset> outline(TargetSticker sticker) sync* {
    for (var metric in sticker.paths.expand((path) => path.computeMetrics())) {
      for (var distance = 0.0; distance < metric.length; distance++) {
        yield metric.getTangentForOffset(distance)!.position - sticker.center;
      }
    }
  }

  test("Every sticker fits within its square once centered", () {
    for (var entry in all.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        for (var point in outline(entry.value[i])) {
          expect(max(point.dx.abs(), point.dy.abs()),
              lessThanOrEqualTo(TargetSticker.extent + 0.001),
              reason: "${entry.key} $i");
        }
      }
    }
  });

  test("Round stickers are centered on their bodies", () {
    // The orange's body is a circle 4 below its origin, under its leaf.
    expect(TargetSticker.fruit[1].center.dy, closeTo(4, 0.01));
    // The duck's, 2 above.
    expect(TargetSticker.animals[2].center.dy, closeTo(-2, 0.01));
  });

  test("Stickers with no single body are centered on everything drawn", () {
    // Grapes are a bunch of small circles under a stem.
    var grapes = TargetSticker.fruit[5];
    var points = outline(grapes).toList();
    var top = points.map((p) => p.dy).reduce(min);
    var bottom = points.map((p) => p.dy).reduce(max);
    expect(top + bottom, closeTo(0, 1));
  });

  test("draw paints every layer", () {
    var canvas = MockCanvas();
    var sticker = TargetSticker.fruit.first;
    sticker.draw(canvas);
    verify(canvas.drawPath(any, any)).called(sticker.paths.length);
  });
}
