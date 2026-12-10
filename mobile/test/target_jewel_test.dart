import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/target_jewel.dart';
import 'package:mobile/target_palette.dart';

void main() {
  test("Every target slot has a jewel", () {
    expect(TargetJewel.count, TargetPalette.colorCount);
  });

  test("Every jewel has its own color", () {
    var colors =
        List.generate(TargetJewel.count, (i) => TargetJewel.of(i).color);
    expect(colors.toSet().length, TargetJewel.count);
  });

  test("Every jewel fits within its circle", () {
    for (var i = 0; i < TargetJewel.count; i++) {
      var bounds = TargetJewel.of(i).outline.getBounds();
      for (var corner in [bounds.topLeft, bounds.bottomRight]) {
        expect(corner.dx.abs(), lessThanOrEqualTo(1), reason: "Jewel $i");
        expect(corner.dy.abs(), lessThanOrEqualTo(1), reason: "Jewel $i");
      }
    }
  });

  test("Facets lit from the top left are lighter than those below", () {
    // The emerald cut's first facet is along its top edge, and its fifth is
    // along its bottom edge.
    var facets = TargetJewel.of(3).facets;
    expect(facets[0].$2.computeLuminance(),
        greaterThan(facets[4].$2.computeLuminance()));
  });

  test("Table is lighter than the jewel, and the outline darker", () {
    var jewel = TargetJewel.of(0);
    var luminance = jewel.color.computeLuminance();
    expect(jewel.tableColor.computeLuminance(), greaterThan(luminance));
    expect(jewel.outlineColor.computeLuminance(), lessThan(luminance));
  });

  test("Every jewel can be drawn", () {
    var canvas = Canvas(PictureRecorder());
    for (var i = 0; i < TargetJewel.count; i++) {
      var jewel = TargetJewel.of(i);
      for (var facet in jewel.facets) {
        canvas.drawPath(facet.$1, Paint()..color = facet.$2);
      }
      canvas
        ..drawPath(jewel.table, Paint())
        ..drawPath(jewel.sparkle, Paint())
        ..drawPath(jewel.outline, Paint());
    }
  });
}
