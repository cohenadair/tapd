import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

import 'components/jewel_shatter.dart';
import 'components/jewel_sparkle.dart';
import 'target_color.dart';
import 'target_jewel.dart';
import 'target_shape.dart';
import 'target_sticker.dart';
import 'utils/colors.dart';
import 'utils/motion.dart';

/// Draws targets. Everything that shows a target (the game, the scoreboard,
/// and settings) draws it through the player's current skin, from
/// `PreferenceManager.targetSkin`. A new kind of target, such as a sticker
/// pack, is added as a new skin, without changing the game or its widgets.
///
/// A skin only changes how a target slot looks. The game itself only deals
/// in slots ([TargetColor.index]), and taps are always detected within the
/// target's circle, whatever a skin draws there.
abstract class TargetSkin {
  /// The main color of the target for the slot at [index], for things drawn
  /// to match it, such as a `MissToleranceLine`.
  Color colorOf(int index);

  /// The pixels added to a target's radius when it's drawn outside the game,
  /// such as in previews, where there's room around it. Lets a skin that's
  /// drawn smaller than its circle look closer to the size of a colored
  /// target.
  double get previewRadiusBonus => 0;

  /// How big the scoreboard draws the current target, as a fraction of the
  /// size of a target in the game. Smaller than 1 leaves a ring of glass
  /// around the target, so it doesn't blend into the targets behind it.
  double get scoreboardSizeFactor => 0.8;

  /// Draws the target for the slot at [index] within the circle at [center]
  /// with [radius]. [opacity] fades the whole target.
  void paint(
    Canvas canvas, {
    required int index,
    required Offset center,
    required double radius,
    double opacity = 1,
  });

  /// The effect shown where the target for the slot at [index] was hit
  /// correctly, or null for none. [radius] is the radius of the target's
  /// circle. The effect is centered on its position and removes itself when
  /// done.
  PositionComponent? hitEffect({required int index, required double radius}) =>
      null;

  /// The effect shown in place of the target for the slot at [index] when it
  /// ends the run, or null for none. The target is hidden while the effect
  /// plays, until it's reset. Otherwise the same as [hitEffect].
  PositionComponent? breakEffect({
    required int index,
    required double radius,
  }) =>
      null;
}

/// Circles filled with a palette's [colors].
class PaletteSkin extends TargetSkin {
  final List<Color> colors;

  /// The circle every fill is built for. Targets are scaled to their size
  /// when drawn, so one fill serves every size.
  static final _unitBounds = Rect.fromCircle(center: Offset.zero, radius: 1);

  /// Paints shared by every target drawn with this skin, keyed by slot and
  /// opacity. Building a gradient shader is expensive, so each is built only
  /// once.
  final _fills = <(int, double), Paint>{};

  PaletteSkin(this.colors);

  @override
  Color colorOf(int index) => colors[index];

  @override
  void paint(
    Canvas canvas, {
    required int index,
    required Offset center,
    required double radius,
    double opacity = 1,
  }) {
    // Drawn as a unit circle around the origin, so a fill's shader can be
    // reused at any position and size.
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius)
      ..drawCircle(Offset.zero, 1, _fill(index, opacity))
      ..restore();
  }

  Paint _fill(int index, double opacity) {
    return _fills.putIfAbsent((index, opacity), () {
      return Paint()
        ..shader =
            TargetColor.gradientFor(colors[index]).createShader(_unitBounds)
        // When a shader is set, only the color's opacity is used.
        ..color = Colors.black.withValues(alpha: opacity);
    });
  }
}

/// A different [TargetShape] for each slot, all in one light color, with no
/// circle behind them.
class ShapeSkin extends TargetSkin {
  static const _color = colorShape;

  /// Shapes are drawn a little smaller than their circle, so neighboring
  /// shapes don't touch.
  static const _sizeFactor = 0.85;

  /// Paints shared by every shape, keyed by opacity.
  final _paints = <double, Paint>{};

  @override
  Color colorOf(int _) => _color;

  @override
  void paint(
    Canvas canvas, {
    required int index,
    required Offset center,
    required double radius,
    double opacity = 1,
  }) {
    TargetShape.draw(
      canvas,
      index: index,
      center: center,
      radius: radius * _sizeFactor,
      paint: _paints.putIfAbsent(
          opacity, () => Paint()..color = _color.withValues(alpha: opacity)),
    );
  }
}

/// A different [TargetJewel] for each slot, with no circle behind them.
class JewelSkin extends TargetSkin {
  /// Jewels are drawn a little smaller than their circle, so neighboring
  /// jewels don't touch.
  static const _sizeFactor = 0.92;

  static const _sparkleColor = Color(0xE6FFFFFF);

  /// Adds 2 pixels to a jewel's width in previews, where neighboring targets
  /// are further apart than in the game.
  static const _previewRadiusBonus = 1.0;

  /// Paints shared by every target drawn with this skin, keyed by slot and
  /// opacity, in drawing order.
  final _paints = <(int, double), _JewelPaints>{};

  @override
  Color colorOf(int index) => TargetJewel.of(index).color;

  @override
  double get previewRadiusBonus => _previewRadiusBonus;

  /// Jewels have outlines, and are already drawn smaller than their circle.
  @override
  double get scoreboardSizeFactor => 1;

  @override
  void paint(
    Canvas canvas, {
    required int index,
    required Offset center,
    required double radius,
    double opacity = 1,
  }) {
    var jewel = TargetJewel.of(index);
    var paints = _paints.putIfAbsent(
        (index, opacity), () => _JewelPaints(jewel, opacity, _sparkleColor));

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius * _sizeFactor);
    for (var i = 0; i < jewel.facets.length; i++) {
      canvas.drawPath(jewel.facets[i].$1, paints.facets[i]);
    }
    canvas
      ..drawPath(jewel.table, paints.table)
      ..drawPath(jewel.sparkle, paints.sparkle)
      ..drawPath(jewel.outline, paints.outline)
      ..restore();
  }

  /// Sparkles burst from the jewel, unless motion is reduced.
  @override
  PositionComponent? hitEffect({required int index, required double radius}) =>
      isMotionReduced
          ? null
          : JewelSparkle(jewel: TargetJewel.of(index), radius: radius);

  /// The jewel shatters, unless motion is reduced.
  @override
  PositionComponent? breakEffect({
    required int index,
    required double radius,
  }) =>
      isMotionReduced
          ? null
          : JewelShatter(
              jewel: TargetJewel.of(index),
              radius: radius * _sizeFactor,
            );
}

/// A different [TargetSticker] for each slot, with no circle behind them.
abstract class StickerSkin extends TargetSkin {
  static final _bounds =
      Rect.fromCircle(center: Offset.zero, radius: TargetSticker.extent);

  final List<TargetSticker> _stickers;

  /// The paints used to fade a whole sticker, keyed by opacity.
  final _fades = <double, Paint>{};

  StickerSkin(this._stickers);

  @override
  Color colorOf(int index) => _stickers[index].color;

  @override
  void paint(
    Canvas canvas, {
    required int index,
    required Offset center,
    required double radius,
    double opacity = 1,
  }) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(radius / TargetSticker.extent);
    // Faded as one picture, so a sticker's lower layers don't show through
    // its upper ones.
    var isFaded = opacity < 1;
    if (isFaded) {
      canvas.saveLayer(
        _bounds,
        _fades.putIfAbsent(opacity,
            () => Paint()..color = Colors.black.withValues(alpha: opacity)),
      );
    }
    _stickers[index].draw(canvas);
    if (isFaded) {
      canvas.restore();
    }
    canvas.restore();
  }
}

/// A different fruit for each slot.
class FruitSkin extends StickerSkin {
  FruitSkin() : super(TargetSticker.fruit);
}

/// A different animal for each slot.
class AnimalSkin extends StickerSkin {
  AnimalSkin() : super(TargetSticker.animals);
}

class _JewelPaints {
  final List<Paint> facets;
  final Paint table;
  final Paint sparkle;
  final Paint outline;

  _JewelPaints(TargetJewel jewel, double opacity, Color sparkleColor)
      : facets = jewel.facets
            .map((facet) => _fill(facet.$2, opacity))
            .toList(growable: false),
        table = _fill(jewel.tableColor, opacity),
        sparkle = _fill(sparkleColor, opacity),
        outline = _fill(jewel.outlineColor, opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = jewel.outlineWidth
          ..strokeJoin = StrokeJoin.round;

  static Paint _fill(Color color, double opacity) =>
      Paint()..color = color.withValues(alpha: color.a * opacity);
}
