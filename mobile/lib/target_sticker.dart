import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'target_type.dart';

typedef _Layer = (Path, Paint);

/// A small picture used as a target, such as a fruit or an animal: one per
/// target slot, told apart by both shape and color.
///
/// A sticker is drawn as flat layers, back to front, in a square from -50 to
/// 50 on each axis.
class TargetSticker {
  /// How far a sticker's square reaches from its center.
  static const extent = 50.0;

  /// The stickers of [TargetType.fruit] targets.
  static final fruit = List<TargetSticker>.unmodifiable([
    TargetSticker._(const Color(0xFFE53935), _apple()),
    TargetSticker._(const Color(0xFFFB8C00), _orange()),
    TargetSticker._(const Color(0xFFFDD835), _lemon()),
    TargetSticker._(const Color(0xFF9CCC65), _pear()),
    TargetSticker._(const Color(0xFF3F6FD8), _blueberry()),
    TargetSticker._(const Color(0xFF8E44AD), _grapes()),
    TargetSticker._(const Color(0xFFFF6F91), _watermelon()),
    TargetSticker._(const Color(0xFFA1745F), _coconut()),
  ]);

  /// The stickers of [TargetType.animals] targets.
  static final animals = List<TargetSticker>.unmodifiable([
    TargetSticker._(const Color(0xFFF7A1C4), _pig()),
    TargetSticker._(const Color(0xFFF28C28), _cat()),
    TargetSticker._(const Color(0xFFFFD54F), _duck()),
    TargetSticker._(const Color(0xFF5DBB4C), _frog()),
    TargetSticker._(const Color(0xFF6B7DA3), _penguin()),
    TargetSticker._(const Color(0xFFA7A9AC), _mouse()),
    TargetSticker._(const Color(0xFFC68B59), _dog()),
    TargetSticker._(const Color(0xFFF5F5F0), _cow()),
  ]);

  /// The sticker's main color.
  final Color color;

  final List<_Layer> _layers;

  TargetSticker._(this.color, this._layers);

  @visibleForTesting
  List<Path> get paths => _layers.map((layer) => layer.$1).toList();

  /// Draws the sticker centered on the origin, [extent] units to each side.
  void draw(Canvas canvas) {
    for (var layer in _layers) {
      canvas.drawPath(layer.$1, layer.$2);
    }
  }

  static _Layer _fill(Path path, Color color) => (path, Paint()..color = color);

  static _Layer _stroke(Path path, Color color, double width) => (
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );

  static Path _circle(double x, double y, double radius) =>
      _ellipse(x, y, radius, radius);

  static Path _ellipse(double x, double y, double radiusX, double radiusY) =>
      Path()
        ..addOval(Rect.fromCenter(
          center: Offset(x, y),
          width: radiusX * 2,
          height: radiusY * 2,
        ));

  /// [path] turned clockwise by [degrees] around [about].
  static Path _rotated(
    Path path,
    double degrees, [
    Offset about = Offset.zero,
  ]) {
    var radians = degrees * pi / 180;
    var c = cos(radians);
    var s = sin(radians);
    // A column-major 4x4 matrix.
    return path.transform(Float64List.fromList([
      c, s, 0, 0, //
      -s, c, 0, 0, //
      0, 0, 1, 0, //
      about.dx - c * about.dx + s * about.dy,
      about.dy - s * about.dx - c * about.dy,
      0, 1, //
    ]));
  }

  static List<_Layer> _apple() => [
        _stroke(
            Path()
              ..moveTo(0, -38)
              ..quadraticBezierTo(2, -44, 6, -46),
            const Color(0xFF6D4C41),
            4),
        _fill(
            Path()
              ..moveTo(4, -38)
              ..quadraticBezierTo(20, -50, 32, -42)
              ..quadraticBezierTo(20, -32, 4, -38)
              ..close(),
            const Color(0xFF66BB6A)),
        _fill(
            Path()
              ..moveTo(0, -26)
              ..cubicTo(-12, -36, -44, -34, -44, -2)
              ..cubicTo(-44, 24, -22, 44, -8, 40)
              ..cubicTo(-4, 39, 4, 39, 8, 40)
              ..cubicTo(22, 44, 44, 24, 44, -2)
              ..cubicTo(44, -34, 12, -36, 0, -26)
              ..close(),
            const Color(0xFFE53935)),
        _fill(_rotated(_ellipse(-24, -8, 6, 11), 20, const Offset(-24, -8)),
            const Color(0x59FFFFFF)),
      ];

  static List<_Layer> _orange() => [
        _fill(_circle(0, 4, 42), const Color(0xFFFB8C00)),
        _fill(_circle(-14, 14, 1.8), const Color(0xFFD46F00)),
        _fill(_circle(10, 22, 1.8), const Color(0xFFD46F00)),
        _fill(_circle(22, 4, 1.8), const Color(0xFFD46F00)),
        _fill(_circle(-4, 28, 1.8), const Color(0xFFD46F00)),
        _fill(
            Path()
              ..moveTo(0, -38)
              ..quadraticBezierTo(14, -50, 26, -42)
              ..quadraticBezierTo(14, -32, 0, -38)
              ..close(),
            const Color(0xFF43A047)),
        _fill(_circle(0, -37, 3), const Color(0xFF6D4C41)),
        _fill(_rotated(_ellipse(-20, -12, 6, 11), 30, const Offset(-20, -12)),
            const Color(0x4CFFFFFF)),
      ];

  static List<_Layer> _lemon() => [
        _fill(_rotated(_circle(-43, 0, 6), -25), const Color(0xFFFDD835)),
        _fill(_rotated(_circle(43, 0, 6), -25), const Color(0xFFFDD835)),
        _fill(
            _rotated(
                Path()
                  ..moveTo(-42, 0)
                  ..cubicTo(-42, -22, -22, -32, 0, -32)
                  ..cubicTo(22, -32, 42, -22, 42, 0)
                  ..cubicTo(42, 22, 22, 32, 0, 32)
                  ..cubicTo(-22, 32, -42, 22, -42, 0)
                  ..close(),
                -25),
            const Color(0xFFFDD835)),
        _fill(
            _rotated(_ellipse(-14, -14, 12, 5), -25), const Color(0x59FFFFFF)),
      ];

  static List<_Layer> _pear() => [
        _stroke(
            Path()
              ..moveTo(0, -36)
              ..quadraticBezierTo(2, -44, 4, -48),
            const Color(0xFF6D4C41),
            4),
        _fill(
            Path()
              ..moveTo(3, -40)
              ..quadraticBezierTo(-12, -50, -22, -42)
              ..quadraticBezierTo(-10, -34, 3, -40)
              ..close(),
            const Color(0xFF43A047)),
        _fill(
            Path()
              ..moveTo(0, -36)
              ..cubicTo(-12, -36, -14, -22, -18, -12)
              ..cubicTo(-30, 0, -36, 12, -32, 26)
              ..cubicTo(-28, 40, -14, 46, 0, 46)
              ..cubicTo(14, 46, 28, 40, 32, 26)
              ..cubicTo(36, 12, 30, 0, 18, -12)
              ..cubicTo(14, -22, 12, -36, 0, -36)
              ..close(),
            const Color(0xFF9CCC65)),
        _fill(_rotated(_ellipse(-16, 12, 5, 11), 15, const Offset(-16, 12)),
            const Color(0x4CFFFFFF)),
      ];

  static List<_Layer> _blueberry() => [
        _fill(_circle(0, -18, 22), const Color(0xFF3F6FD8)),
        _stroke(_circle(0, -18, 22), const Color(0xFF24438E), 2),
        _fill(_circle(-20, 14, 22), const Color(0xFF3F6FD8)),
        _stroke(_circle(-20, 14, 22), const Color(0xFF24438E), 2),
        _fill(_circle(20, 14, 22), const Color(0xFF3F6FD8)),
        _stroke(_circle(20, 14, 22), const Color(0xFF24438E), 2),
        _fill(
            Path()
              ..moveTo(0, -24)
              ..lineTo(3, -18)
              ..lineTo(0, -12)
              ..lineTo(-3, -18)
              ..close()
              ..moveTo(-6, -18)
              ..lineTo(0, -21)
              ..lineTo(6, -18)
              ..lineTo(0, -15)
              ..close(),
            const Color(0xFF24438E)),
        _fill(
            Path()
              ..moveTo(-20, 8)
              ..lineTo(-17, 14)
              ..lineTo(-20, 20)
              ..lineTo(-23, 14)
              ..close()
              ..moveTo(-26, 14)
              ..lineTo(-20, 11)
              ..lineTo(-14, 14)
              ..lineTo(-20, 17)
              ..close(),
            const Color(0xFF24438E)),
        _fill(
            Path()
              ..moveTo(20, 8)
              ..lineTo(23, 14)
              ..lineTo(20, 20)
              ..lineTo(17, 14)
              ..close()
              ..moveTo(14, 14)
              ..lineTo(20, 11)
              ..lineTo(26, 14)
              ..lineTo(20, 17)
              ..close(),
            const Color(0xFF24438E)),
      ];

  static List<_Layer> _grapes() => [
        _stroke(
            Path()
              ..moveTo(0, -30)
              ..lineTo(2, -46),
            const Color(0xFF6D4C41),
            4),
        _fill(
            Path()
              ..moveTo(2, -40)
              ..quadraticBezierTo(18, -50, 30, -40)
              ..quadraticBezierTo(16, -30, 2, -40)
              ..close(),
            const Color(0xFF43A047)),
        _fill(_circle(-24, -18, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(-24, -18, 12), const Color(0xFF5E2A75), 2),
        _fill(_circle(0, -18, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(0, -18, 12), const Color(0xFF5E2A75), 2),
        _fill(_circle(24, -18, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(24, -18, 12), const Color(0xFF5E2A75), 2),
        _fill(_circle(-12, 3, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(-12, 3, 12), const Color(0xFF5E2A75), 2),
        _fill(_circle(12, 3, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(12, 3, 12), const Color(0xFF5E2A75), 2),
        _fill(_circle(0, 24, 12), const Color(0xFF8E44AD)),
        _stroke(_circle(0, 24, 12), const Color(0xFF5E2A75), 2),
      ];

  static List<_Layer> _watermelon() => [
        _fill(
            (Path()
                  ..moveTo(-48, -8)
                  ..arcToPoint(const Offset(48, -8),
                      radius: const Radius.circular(48), clockwise: false)
                  ..close())
                .shift(const Offset(0, -12)),
            const Color(0xFF2E7D32)),
        _fill(
            (Path()
                  ..moveTo(-42, -8)
                  ..arcToPoint(const Offset(42, -8),
                      radius: const Radius.circular(42), clockwise: false)
                  ..close())
                .shift(const Offset(0, -12)),
            const Color(0xFFE8F5E9)),
        _fill(
            (Path()
                  ..moveTo(-38, -8)
                  ..arcToPoint(const Offset(38, -8),
                      radius: const Radius.circular(38), clockwise: false)
                  ..close())
                .shift(const Offset(0, -12)),
            const Color(0xFFFF6F91)),
        _fill(_ellipse(-18, 4, 2.5, 4).shift(const Offset(0, -12)),
            const Color(0xFF2B2B2B)),
        _fill(_ellipse(0, 8, 2.5, 4).shift(const Offset(0, -12)),
            const Color(0xFF2B2B2B)),
        _fill(_ellipse(18, 4, 2.5, 4).shift(const Offset(0, -12)),
            const Color(0xFF2B2B2B)),
        _fill(_ellipse(-8, 18, 2.5, 4).shift(const Offset(0, -12)),
            const Color(0xFF2B2B2B)),
        _fill(_ellipse(10, 19, 2.5, 4).shift(const Offset(0, -12)),
            const Color(0xFF2B2B2B)),
      ];

  static List<_Layer> _coconut() => [
        _fill(_circle(0, 0, 43), const Color(0xFF6D4C41)),
        _fill(_circle(0, 0, 34), const Color(0xFFFFF8E1)),
        _fill(_circle(0, 0, 24), const Color(0xFFF5EBD0)),
        _stroke(
            Path()
              ..moveTo(-38, -16)
              ..lineTo(-42, -20)
              ..moveTo(-30, -32)
              ..lineTo(-33, -37)
              ..moveTo(38, 14)
              ..lineTo(42, 18)
              ..moveTo(28, 34)
              ..lineTo(31, 39)
              ..moveTo(-36, 22)
              ..lineTo(-41, 24),
            const Color(0xFF4E342E),
            2),
      ];

  static List<_Layer> _pig() => [
        _fill(
            Path()
              ..moveTo(-34, -18)
              ..lineTo(-38, -46)
              ..lineTo(-12, -34)
              ..close()
              ..moveTo(34, -18)
              ..lineTo(38, -46)
              ..lineTo(12, -34)
              ..close(),
            const Color(0xFFE57FAA)),
        _fill(_circle(0, 4, 41), const Color(0xFFF7A1C4)),
        _fill(_ellipse(0, 15, 17, 12), const Color(0xFFE57FAA)),
        _fill(_ellipse(-6, 15, 3, 4.5), const Color(0xFF9C3D66)),
        _fill(_ellipse(6, 15, 3, 4.5), const Color(0xFF9C3D66)),
        _fill(_circle(-15, -9, 4.5), const Color(0xFF2B2B2B)),
        _fill(_circle(15, -9, 4.5), const Color(0xFF2B2B2B)),
      ];

  static List<_Layer> _cat() => [
        _fill(
            Path()
              ..moveTo(-38, -6)
              ..lineTo(-34, -46)
              ..lineTo(-8, -30)
              ..close()
              ..moveTo(38, -6)
              ..lineTo(34, -46)
              ..lineTo(8, -30)
              ..close(),
            const Color(0xFFF28C28)),
        _fill(
            Path()
              ..moveTo(-31, -18)
              ..lineTo(-30, -37)
              ..lineTo(-16, -28)
              ..close()
              ..moveTo(31, -18)
              ..lineTo(30, -37)
              ..lineTo(16, -28)
              ..close(),
            const Color(0xFFFFC9A3)),
        _fill(_ellipse(0, 6, 40, 36), const Color(0xFFF28C28)),
        _fill(_ellipse(-14, 0, 5, 7), const Color(0xFF2B2B2B)),
        _fill(_ellipse(14, 0, 5, 7), const Color(0xFF2B2B2B)),
        _fill(
            Path()
              ..moveTo(-5, 12)
              ..lineTo(5, 12)
              ..lineTo(0, 18)
              ..close(),
            const Color(0xFFE8577A)),
        _stroke(
            Path()
              ..moveTo(0, 18)
              ..quadraticBezierTo(-5, 24, -10, 21)
              ..moveTo(0, 18)
              ..quadraticBezierTo(5, 24, 10, 21),
            const Color(0xFF2B2B2B),
            2),
        _stroke(
            Path()
              ..moveTo(-20, 15)
              ..lineTo(-44, 11)
              ..moveTo(-20, 20)
              ..lineTo(-44, 23)
              ..moveTo(20, 15)
              ..lineTo(44, 11)
              ..moveTo(20, 20)
              ..lineTo(44, 23),
            const Color(0xFFFFE7D1),
            2),
      ];

  static List<_Layer> _duck() => [
        _fill(
            Path()
              ..moveTo(-6, -36)
              ..quadraticBezierTo(-4, -50, 3, -40)
              ..quadraticBezierTo(8, -50, 12, -36)
              ..close(),
            const Color(0xFFFFD54F)),
        _fill(_circle(0, -2, 39), const Color(0xFFFFD54F)),
        _fill(_circle(-13, -10, 4.5), const Color(0xFF2B2B2B)),
        _fill(_circle(13, -10, 4.5), const Color(0xFF2B2B2B)),
        _fill(_ellipse(0, 16, 23, 10), const Color(0xFFFF9800)),
        _stroke(
            Path()
              ..moveTo(-18, 16)
              ..lineTo(18, 16),
            const Color(0xFFC66900),
            2),
      ];

  static List<_Layer> _frog() => [
        _fill(_circle(-22, -26, 15), const Color(0xFF5DBB4C)),
        _fill(_circle(22, -26, 15), const Color(0xFF5DBB4C)),
        _fill(_ellipse(0, 6, 45, 32), const Color(0xFF5DBB4C)),
        _fill(_circle(-22, -28, 9), const Color(0xFFFFFFFF)),
        _fill(_circle(22, -28, 9), const Color(0xFFFFFFFF)),
        _fill(_circle(-21, -27, 5), const Color(0xFF2B2B2B)),
        _fill(_circle(21, -27, 5), const Color(0xFF2B2B2B)),
        _fill(_ellipse(-28, 14, 7, 4), const Color(0xFFF48FB1)),
        _fill(_ellipse(28, 14, 7, 4), const Color(0xFFF48FB1)),
        _stroke(
            Path()
              ..moveTo(-24, 8)
              ..quadraticBezierTo(0, 28, 24, 8),
            const Color(0xFF2E6B27),
            3),
      ];

  static List<_Layer> _penguin() => [
        _fill(_circle(0, 0, 43), const Color(0xFF1F2A44)),
        _stroke(_circle(0, 0, 43), const Color(0xFF6B7DA3), 2),
        _fill(_circle(-13, 4, 18), const Color(0xFFF4F6FA)),
        _fill(_circle(13, 4, 18), const Color(0xFFF4F6FA)),
        _fill(_ellipse(0, 18, 22, 18), const Color(0xFFF4F6FA)),
        _fill(_circle(-12, 0, 4.5), const Color(0xFF1F2A44)),
        _fill(_circle(12, 0, 4.5), const Color(0xFF1F2A44)),
        _fill(
            Path()
              ..moveTo(-8, 11)
              ..lineTo(8, 11)
              ..lineTo(0, 22)
              ..close(),
            const Color(0xFFFFA726)),
      ];

  static List<_Layer> _mouse() => [
        _fill(_circle(-28, -24, 19), const Color(0xFFA7A9AC)),
        _fill(_circle(28, -24, 19), const Color(0xFFA7A9AC)),
        _fill(_circle(-28, -24, 11), const Color(0xFFF4B6C2)),
        _fill(_circle(28, -24, 11), const Color(0xFFF4B6C2)),
        _fill(_ellipse(0, 10, 32, 30), const Color(0xFFA7A9AC)),
        _fill(_circle(-11, 4, 4.5), const Color(0xFF2B2B2B)),
        _fill(_circle(11, 4, 4.5), const Color(0xFF2B2B2B)),
        _fill(_circle(0, 18, 5), const Color(0xFFE8577A)),
        _stroke(
            Path()
              ..moveTo(-8, 20)
              ..lineTo(-40, 14)
              ..moveTo(-8, 24)
              ..lineTo(-40, 28)
              ..moveTo(8, 20)
              ..lineTo(40, 14)
              ..moveTo(8, 24)
              ..lineTo(40, 28),
            const Color(0xFFE0E0E0),
            2),
      ];

  static List<_Layer> _dog() => [
        _fill(_ellipse(0, 0, 34, 38), const Color(0xFFC68B59)),
        _fill(_rotated(_ellipse(-36, -2, 12, 26), 15, const Offset(-36, -2)),
            const Color(0xFF7A4E2D)),
        _fill(_rotated(_ellipse(36, -2, 12, 26), -15, const Offset(36, -2)),
            const Color(0xFF7A4E2D)),
        _fill(_ellipse(0, 18, 18, 14), const Color(0xFFF0D9C0)),
        _fill(_circle(-13, -8, 5), const Color(0xFF2B2B2B)),
        _fill(_circle(13, -8, 5), const Color(0xFF2B2B2B)),
        _fill(_ellipse(0, 10, 8, 6), const Color(0xFF2B2B2B)),
        _stroke(
            Path()
              ..moveTo(0, 15)
              ..lineTo(0, 21)
              ..moveTo(-7, 23)
              ..quadraticBezierTo(0, 28, 7, 23),
            const Color(0xFF2B2B2B),
            2),
      ];

  static List<_Layer> _cow() => [
        _fill(_rotated(_ellipse(-24, -38, 5, 10), -30, const Offset(-24, -38)),
            const Color(0xFFE8D9B5)),
        _fill(_rotated(_ellipse(24, -38, 5, 10), 30, const Offset(24, -38)),
            const Color(0xFFE8D9B5)),
        _fill(_rotated(_ellipse(-38, -14, 12, 7), 20, const Offset(-38, -14)),
            const Color(0xFFF5F5F0)),
        _fill(_rotated(_ellipse(38, -14, 12, 7), -20, const Offset(38, -14)),
            const Color(0xFFF5F5F0)),
        _fill(_ellipse(0, 2, 32, 40), const Color(0xFFF5F5F0)),
        _fill(_ellipse(-16, -20, 10, 8), const Color(0xFF2B2B2B)),
        _fill(_ellipse(20, -14, 7, 10), const Color(0xFF2B2B2B)),
        _fill(_circle(-13, 0, 4.5), const Color(0xFF2B2B2B)),
        _fill(_circle(10, 2, 4.5), const Color(0xFF2B2B2B)),
        _fill(_ellipse(0, 24, 25, 15), const Color(0xFFF4B6C2)),
        _fill(_ellipse(-9, 24, 3.5, 4.5), const Color(0xFF9C3D66)),
        _fill(_ellipse(9, 24, 3.5, 4.5), const Color(0xFF9C3D66)),
      ];
}
