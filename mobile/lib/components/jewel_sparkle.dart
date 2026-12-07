import 'dart:math';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../target_jewel.dart';

/// A burst of four-pointed sparkles that fly out from a jewel that was hit
/// correctly, shrinking as they go. Removes itself when done.
///
/// Centered on its position, so it's placed at the center of the target.
class JewelSparkle extends PositionComponent {
  static const _count = 6;
  static const _duration = 0.4;

  /// How far the sparkles start and end from the center, relative to the
  /// target's radius.
  static const _startDistance = 0.3;
  static const _endDistance = 1.4;

  /// How big each sparkle starts, relative to the target's radius.
  static const _sparkleSize = 0.35;

  /// How far each sparkle's direction is randomly turned, in radians, so
  /// bursts don't all look the same.
  static const _angleJitter = 0.4;

  /// How much each sparkle turns over the burst, in radians.
  static const _spin = pi / 2;

  /// The width of a sparkle's waist, relative to its length.
  static const _starWaist = 0.25;

  /// A four-pointed star in a unit circle. Built once, since it never
  /// changes.
  static final _star = _buildStar();

  final double _radius;

  /// The direction each sparkle flies, in radians.
  final List<double> _angles;

  /// Every other sparkle is white, and the rest are the jewel's color.
  final List<Paint> _paints;

  var _elapsed = 0.0;

  JewelSparkle({
    required TargetJewel jewel,
    required double radius,
    Random? random,
  })  : _radius = radius,
        _angles = _randomAngles(random ?? Random()),
        _paints = List.generate(
          _count,
          (i) => Paint()..color = i.isEven ? Colors.white : jewel.tableColor,
          growable: false,
        ),
        super(anchor: Anchor.center);

  @visibleForTesting
  double get progress => min(_elapsed / _duration, 1);

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    var t = progress;
    // Ease out, so sparkles burst quickly and slow down.
    var eased = 1 - pow(1 - t, 3);
    var distance =
        _radius * (_startDistance + (_endDistance - _startDistance) * eased);
    var size = _radius * _sparkleSize * (1 - t);
    if (size <= 0) {
      return;
    }

    for (var i = 0; i < _count; i++) {
      canvas
        ..save()
        ..translate(cos(_angles[i]) * distance, sin(_angles[i]) * distance)
        ..rotate(_spin * t)
        ..scale(size)
        ..drawPath(_star, _paints[i])
        ..restore();
    }
  }

  static List<double> _randomAngles(Random random) =>
      List.generate(_count, (i) {
        var jitter = (random.nextDouble() * 2 - 1) * _angleJitter;
        return i * 2 * pi / _count + jitter;
      }, growable: false);

  static Path _buildStar() {
    var path = Path();
    const points = 4;
    for (var i = 0; i < points * 2; i++) {
      var radius = i.isEven ? 1.0 : _starWaist;
      var angle = -pi / 2 + i * pi / points;
      var x = cos(angle) * radius;
      var y = sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }
}
