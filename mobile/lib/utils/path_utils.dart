import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The corners of a star with [points] points around [center], starting at
/// the top and alternating between [radius] and [innerRadius].
List<Offset> starPoints(
  int points, {
  required double innerRadius,
  double radius = 1,
  Offset center = Offset.zero,
}) =>
    List.generate(points * 2, (i) {
      var reach = i.isEven ? radius : innerRadius;
      var angle = -pi / 2 + i * pi / points;
      return center + Offset(cos(angle) * reach, sin(angle) * reach);
    });
