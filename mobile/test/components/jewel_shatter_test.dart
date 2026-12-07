import 'dart:math';

import 'package:flame_test/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/jewel_shatter.dart';
import 'package:mobile/target_jewel.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';

void main() {
  late MockCanvas canvas;

  setUp(() {
    canvas = MockCanvas();
  });

  JewelShatter buildShatter() =>
      JewelShatter(jewel: TargetJewel.of(0), radius: 10, random: Random(1));

  test("Every facet and the table become a shard", () {
    expect(buildShatter().shardCount, TargetJewel.of(0).facets.length + 1);
  });

  test("Facets fly away from the center", () {
    var velocities = buildShatter().shardVelocities;
    var facets = TargetJewel.of(0).facets;
    for (var i = 0; i < facets.length; i++) {
      var center = facets[i].$1.getBounds().center;
      var velocity = velocities[i];
      expect(center.dx * velocity.dx + center.dy * velocity.dy, greaterThan(0));
      expect(velocity.distance, greaterThanOrEqualTo(2.2));
    }
  });

  test("The centered table drifts slower than the facets", () {
    expect(buildShatter().shardVelocities.last.distance, lessThan(1));
  });

  test("render draws each shard filled and edged", () {
    buildShatter().render(canvas);
    verify(canvas.scale(10)).called(1);
    verify(canvas.drawPath(any, any))
        .called(2 * (TargetJewel.of(0).facets.length + 1));
  });

  test("Shards fade over time", () {
    var shatter = buildShatter()..update(0.35);
    shatter.render(canvas);
    var paints =
        verify(canvas.drawPath(any, captureAny)).captured.cast<Paint>();
    for (var paint in paints) {
      expect(paint.color.a, lessThan(0.8));
    }
  });

  test("render draws nothing once the shards have faded", () {
    var shatter = buildShatter()..update(0.7);
    shatter.render(canvas);
    verifyNever(canvas.drawPath(any, any));
  });

  testWithFlameGame("Shatter removes itself when done", (game) async {
    var shatter = buildShatter();
    await game.ensureAdd(shatter);

    game.update(0.69);
    await game.ready();
    expect(shatter.isMounted, isTrue);

    game.update(0.02);
    await game.ready();
    expect(shatter.isMounted, isFalse);
  });
}
