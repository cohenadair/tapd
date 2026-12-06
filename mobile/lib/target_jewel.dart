import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'target_type.dart';

/// The jewels of [TargetType.jewels] targets: a different cut and color for
/// each target slot, so they're told apart by both.
///
/// Each jewel is drawn as facets around a flat top (its table), shaded as if
/// lit from the top left, with a sparkle on the table.
class TargetJewel {
  /// How far the table is from the center, relative to the outline.
  static const _tableScale = 0.52;

  /// How much the most lit and most shaded facets move toward white and
  /// black.
  static const _maxShade = 0.38;

  /// How much lighter than the jewel its table is.
  static const _tableLightness = 0.18;

  /// How far every jewel reaches from its center, in a unit circle.
  static const _extent = 0.95;

  static const _outlineWidth = 0.05;
  static const _outlineDarkness = 0.45;
  static const _sparkleRadius = 0.2;
  static const _sparkleInnerRadius = 0.05;
  static const _sparkleOffset = Offset(-0.22, -0.26);

  /// Where the light comes from: the top left.
  static const _light = Offset(-0.6, -0.8);

  static const _ruby = Color(0xFFE0115F);
  static const _citrine = Color(0xFFFF8C1A);
  static const _topaz = Color(0xFFFFC83D);
  static const _emerald = Color(0xFF2ECC71);
  static const _sapphire = Color(0xFF2A6FDB);
  static const _amethyst = Color(0xFFA463E0);
  static const _aquamarine = Color(0xFF4FE3E0);
  static const _diamond = Color(0xFFE3F2FF);

  /// One jewel per target slot. Built once, since they never change.
  static final _jewels = List<TargetJewel>.unmodifiable([
    TargetJewel._(_ruby, _round()),
    TargetJewel._(_citrine, _heart()),
    TargetJewel._(_topaz, _trillion()),
    TargetJewel._(_emerald, _emeraldCut()),
    TargetJewel._(_sapphire, _marquise()),
    TargetJewel._(_amethyst, _hexagon()),
    TargetJewel._(_aquamarine, _pear()),
    TargetJewel._(_diamond, _brilliant()),
  ]);

  static TargetJewel of(int index) => _jewels[index];

  @visibleForTesting
  static int get count => _jewels.length;

  /// The jewel's main color.
  final Color color;

  /// The jewel's edge, in a unit circle centered on the origin.
  final Path outline;

  /// The flat top of the jewel.
  final Path table;

  /// A four-pointed sparkle on the table.
  final Path sparkle;

  /// The facets between the outline and the table, each with its shaded
  /// color.
  final List<(Path, Color)> facets;

  TargetJewel._(this.color, List<Offset> points)
      : outline = _polygon(_fit(points)),
        table = _polygon(_table(_fit(points))),
        sparkle = _sparkle(),
        facets = _facets(_fit(points), color);

  Color get tableColor => Color.lerp(color, Colors.white, _tableLightness)!;

  Color get outlineColor => Color.lerp(color, Colors.black, _outlineDarkness)!;

  double get outlineWidth => _outlineWidth;

  /// Centers [points] and scales them to reach [_extent], so every jewel is
  /// the same size, whatever its shape.
  static List<Offset> _fit(List<Offset> points) {
    var xs = points.map((p) => p.dx);
    var ys = points.map((p) => p.dy);
    var center = Offset(
      (xs.reduce(min) + xs.reduce(max)) / 2,
      (ys.reduce(min) + ys.reduce(max)) / 2,
    );
    var centered = points.map((p) => p - center).toList();
    var reach = centered.map((p) => p.distance).reduce(max);
    return centered.map((p) => p * (_extent / reach)).toList();
  }

  static List<Offset> _table(List<Offset> outline) =>
      outline.map((p) => p * _tableScale).toList();

  static Path _polygon(List<Offset> points) => Path()..addPolygon(points, true);

  static List<(Path, Color)> _facets(List<Offset> outline, Color color) {
    var table = _table(outline);
    var light = _light / _light.distance;
    var facets = <(Path, Color)>[];
    for (var i = 0; i < outline.length; i++) {
      var next = (i + 1) % outline.length;
      var middle = (outline[i] + outline[next]) / 2;
      var facing = middle / middle.distance;
      var brightness = facing.dx * light.dx + facing.dy * light.dy;
      var shaded = brightness >= 0
          ? Color.lerp(color, Colors.white, brightness * _maxShade)!
          : Color.lerp(color, Colors.black, -brightness * _maxShade)!;
      facets.add((
        _polygon([outline[i], outline[next], table[next], table[i]]),
        shaded,
      ));
    }
    return List.unmodifiable(facets);
  }

  static Path _sparkle() {
    var path = Path();
    const points = 4;
    for (var i = 0; i < points * 2; i++) {
      var radius = i.isEven ? _sparkleRadius : _sparkleInnerRadius;
      var angle = -pi / 2 + i * pi / points;
      var point =
          _sparkleOffset + Offset(cos(angle) * radius, sin(angle) * radius);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  static List<Offset> _regular(int sides, {double startAngle = 0}) =>
      List.generate(sides, (i) {
        var angle = startAngle + i * 2 * pi / sides;
        return Offset(cos(angle), sin(angle));
      });

  /// A round cut.
  static List<Offset> _round() => _regular(12);

  /// A heart, from the classic parametric heart curve.
  static List<Offset> _heart() {
    const samples = 20;
    return List.generate(samples, (i) {
      var t = i * 2 * pi / samples;
      return Offset(
        16 * pow(sin(t), 3).toDouble(),
        -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)),
      );
    });
  }

  /// A triangle with slightly rounded sides.
  static List<Offset> _trillion() {
    const sideBulge = 0.62;
    return List.generate(6, (i) {
      var angle = -pi / 2 + i * pi / 3;
      var radius = i.isEven ? 1.0 : sideBulge;
      return Offset(cos(angle) * radius, sin(angle) * radius);
    });
  }

  /// A tall rectangle with cut corners.
  static List<Offset> _emeraldCut() => const [
        Offset(-0.5, -0.9),
        Offset(0.5, -0.9),
        Offset(0.72, -0.68),
        Offset(0.72, 0.68),
        Offset(0.5, 0.9),
        Offset(-0.5, 0.9),
        Offset(-0.72, 0.68),
        Offset(-0.72, -0.68),
      ];

  /// A tall oval with pointed ends.
  static List<Offset> _marquise() {
    const halfWidth = 0.62;
    const steps = 7;
    var right = List.generate(steps, (i) {
      var y = -1 + 2 * i / (steps - 1);
      return Offset(halfWidth * (1 - y * y), y);
    });
    var left =
        right.sublist(1, steps - 1).reversed.map((p) => Offset(-p.dx, p.dy));
    return [...right, ...left];
  }

  /// A hexagon with points at its sides.
  static List<Offset> _hexagon() => _regular(6);

  /// A teardrop, pointed at the top.
  static List<Offset> _pear() {
    const bodyCenter = Offset(0, 0.28);
    const bodyRadius = 0.66;
    const steps = 11;
    // The round bottom, from the right of the tip around to its left.
    var body = List.generate(steps, (i) {
      var angle = -pi / 6 + i * (pi + pi / 3) / (steps - 1);
      return bodyCenter + Offset(cos(angle), sin(angle)) * bodyRadius;
    });
    return [const Offset(0, -1), ...body];
  }

  /// The classic diamond: a flat crown over a pointed base.
  static List<Offset> _brilliant() => const [
        Offset(-0.55, -0.7),
        Offset(0.55, -0.7),
        Offset(1, -0.25),
        Offset(0, 0.95),
        Offset(-1, -0.25),
      ];
}
