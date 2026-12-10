import 'dart:math';

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import '../target_jewel.dart';

/// A jewel breaking apart: each of its facets, and its table, flies away from
/// the center, spinning and falling as it fades. Removes itself when done.
///
/// Centered on its position, so it's placed at the center of the target.
class JewelShatter extends PositionComponent {
  static const _duration = 0.7;

  /// How fast shards fly out, in jewel radii per second, and how much faster
  /// a shard can randomly be.
  static const _speed = 2.2;
  static const _speedJitter = 0.8;

  /// How fast shards fall, in jewel radii per second squared.
  static const _gravity = 6.0;

  /// The fastest a shard spins, in radians per second, either way.
  static const _maxSpin = 6.0;

  /// The table sits at the center, so it has no direction to fly in. It
  /// drifts in a random direction, this much slower than the facets.
  static const _tableSpeedFactor = 0.3;

  /// How close to the center a shard's middle must be for it to be treated
  /// as centered.
  static const _centeredTolerance = 0.01;

  /// How much thinner a shard's edge is than the jewel's outline.
  static const _edgeWidthFactor = 0.6;

  /// The radius the jewel is drawn at, which every shard is scaled by.
  final double _radius;

  final List<_Shard> _shards;
  final Paint _edge;

  var _elapsed = 0.0;

  JewelShatter({
    required TargetJewel jewel,
    required double radius,
    Random? random,
  })  : _radius = radius,
        _shards = _buildShards(jewel, random ?? Random()),
        _edge = Paint()
          ..color = jewel.outlineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = jewel.outlineWidth * _edgeWidthFactor
          ..strokeJoin = StrokeJoin.round,
        super(anchor: Anchor.center);

  @visibleForTesting
  int get shardCount => _shards.length;

  /// How fast each shard flies, in jewel radii per second. The table is
  /// last.
  @visibleForTesting
  List<Offset> get shardVelocities =>
      _shards.map((shard) => shard.velocity).toList();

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
    var t = progress * _duration;
    // Fade slowly at first, so the break is seen before the shards vanish.
    var opacity = 1 - pow(progress, 2).toDouble();
    if (opacity <= 0) {
      return;
    }
    _edge.color = _edge.color.withValues(alpha: opacity);

    canvas
      ..save()
      ..scale(_radius);
    var fall = _gravity * t * t / 2;
    for (var shard in _shards) {
      shard.paint.color =
          shard.color.withValues(alpha: shard.color.a * opacity);
      canvas
        ..save()
        ..translate(
          shard.center.dx + shard.velocity.dx * t,
          shard.center.dy + shard.velocity.dy * t + fall,
        )
        ..rotate(shard.spin * t)
        ..translate(-shard.center.dx, -shard.center.dy)
        ..drawPath(shard.path, shard.paint)
        ..drawPath(shard.path, _edge)
        ..restore();
    }
    canvas.restore();
  }

  static List<_Shard> _buildShards(TargetJewel jewel, Random random) {
    var pieces = [...jewel.facets, (jewel.table, jewel.tableColor)];
    return pieces.map((piece) {
      var center = piece.$1.getBounds().center;
      var speed = _speed + random.nextDouble() * _speedJitter;
      Offset direction;
      if (center.distance < _centeredTolerance) {
        var angle = random.nextDouble() * 2 * pi;
        direction = Offset(cos(angle), sin(angle)) * _tableSpeedFactor;
      } else {
        direction = center / center.distance;
      }
      return _Shard(
        path: piece.$1,
        color: piece.$2,
        center: center,
        velocity: direction * speed,
        spin: (random.nextDouble() * 2 - 1) * _maxSpin,
      );
    }).toList(growable: false);
  }
}

class _Shard {
  final Path path;
  final Color color;

  /// The middle of the shard, in the jewel's unit circle, which it spins
  /// around.
  final Offset center;

  /// How far the shard moves each second, in jewel radii.
  final Offset velocity;

  /// How fast the shard spins, in radians per second.
  final double spin;

  /// Reused every frame, with only its color's opacity changing.
  final Paint paint = Paint();

  _Shard({
    required this.path,
    required this.color,
    required this.center,
    required this.velocity,
    required this.spin,
  });
}
