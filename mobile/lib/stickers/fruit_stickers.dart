import 'package:material_ui/material_ui.dart';

import 'sticker_layers.dart';

List<StickerLayer> appleLayers() => [
      stickerStroke(
          Path()
            ..moveTo(0, -38)
            ..quadraticBezierTo(2, -44, 6, -46),
          const Color(0xFF6D4C41),
          4),
      stickerFill(
          Path()
            ..moveTo(4, -38)
            ..quadraticBezierTo(20, -50, 32, -42)
            ..quadraticBezierTo(20, -32, 4, -38)
            ..close(),
          const Color(0xFF66BB6A)),
      stickerFill(
          Path()
            ..moveTo(0, -26)
            ..cubicTo(-12, -36, -44, -34, -44, -2)
            ..cubicTo(-44, 24, -22, 44, -8, 40)
            ..cubicTo(-4, 39, 4, 39, 8, 40)
            ..cubicTo(22, 44, 44, 24, 44, -2)
            ..cubicTo(44, -34, 12, -36, 0, -26)
            ..close(),
          const Color(0xFFE53935)),
      stickerFill(
          stickerRotated(
              stickerEllipse(-24, -8, 6, 11), 20, const Offset(-24, -8)),
          const Color(0x59FFFFFF)),
    ];

List<StickerLayer> orangeLayers() => [
      stickerFill(stickerCircle(0, 4, 42), const Color(0xFFFB8C00)),
      stickerFill(stickerCircle(-14, 14, 1.8), const Color(0xFFD46F00)),
      stickerFill(stickerCircle(10, 22, 1.8), const Color(0xFFD46F00)),
      stickerFill(stickerCircle(22, 4, 1.8), const Color(0xFFD46F00)),
      stickerFill(stickerCircle(-4, 28, 1.8), const Color(0xFFD46F00)),
      stickerFill(
          Path()
            ..moveTo(0, -38)
            ..quadraticBezierTo(14, -50, 26, -42)
            ..quadraticBezierTo(14, -32, 0, -38)
            ..close(),
          const Color(0xFF43A047)),
      stickerFill(stickerCircle(0, -37, 3), const Color(0xFF6D4C41)),
      stickerFill(
          stickerRotated(
              stickerEllipse(-20, -12, 6, 11), 30, const Offset(-20, -12)),
          const Color(0x4CFFFFFF)),
    ];

List<StickerLayer> lemonLayers() => [
      stickerFill(stickerRotated(stickerCircle(-43, 0, 6), -25),
          const Color(0xFFFDD835)),
      stickerFill(stickerRotated(stickerCircle(43, 0, 6), -25),
          const Color(0xFFFDD835)),
      stickerFill(
          stickerRotated(
              Path()
                ..moveTo(-42, 0)
                ..cubicTo(-42, -22, -22, -32, 0, -32)
                ..cubicTo(22, -32, 42, -22, 42, 0)
                ..cubicTo(42, 22, 22, 32, 0, 32)
                ..cubicTo(-22, 32, -42, 22, -42, 0)
                ..close(),
              -25),
          const Color(0xFFFDD835)),
      stickerFill(stickerRotated(stickerEllipse(-14, -14, 12, 5), -25),
          const Color(0x59FFFFFF)),
    ];

List<StickerLayer> pearLayers() => [
      stickerStroke(
          Path()
            ..moveTo(0, -36)
            ..quadraticBezierTo(2, -44, 4, -48),
          const Color(0xFF6D4C41),
          4),
      stickerFill(
          Path()
            ..moveTo(3, -40)
            ..quadraticBezierTo(-12, -50, -22, -42)
            ..quadraticBezierTo(-10, -34, 3, -40)
            ..close(),
          const Color(0xFF43A047)),
      stickerFill(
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
      stickerFill(
          stickerRotated(
              stickerEllipse(-16, 12, 5, 11), 15, const Offset(-16, 12)),
          const Color(0x4CFFFFFF)),
    ];

List<StickerLayer> blueberryLayers() => [
      ..._berry(0, -18),
      ..._berry(-20, 14),
      ..._berry(20, 14),
      _calyx(0, -18),
      _calyx(-20, 14),
      _calyx(20, 14),
    ];

List<StickerLayer> _berry(double x, double y) => [
      stickerFill(stickerCircle(x, y, 22), const Color(0xFF3F6FD8)),
      stickerStroke(stickerCircle(x, y, 22), const Color(0xFF24438E), 2),
    ];

/// The little crown on a blueberry.
StickerLayer _calyx(double x, double y) => stickerFill(
    Path()
      ..addPolygon([
        Offset(x, y - 6),
        Offset(x + 3, y),
        Offset(x, y + 6),
        Offset(x - 3, y),
      ], true)
      ..addPolygon([
        Offset(x - 6, y),
        Offset(x, y - 3),
        Offset(x + 6, y),
        Offset(x, y + 3),
      ], true),
    const Color(0xFF24438E));

List<StickerLayer> grapesLayers() => [
      stickerStroke(
          Path()
            ..moveTo(0, -30)
            ..lineTo(2, -46),
          const Color(0xFF6D4C41),
          4),
      stickerFill(
          Path()
            ..moveTo(2, -40)
            ..quadraticBezierTo(18, -50, 30, -40)
            ..quadraticBezierTo(16, -30, 2, -40)
            ..close(),
          const Color(0xFF43A047)),
      for (var (x, y) in const [
        (-24.0, -18.0),
        (0.0, -18.0),
        (24.0, -18.0),
        (-12.0, 3.0),
        (12.0, 3.0),
        (0.0, 24.0),
      ])
        ..._grape(x, y),
    ];

List<StickerLayer> _grape(double x, double y) => [
      stickerFill(stickerCircle(x, y, 12), const Color(0xFF8E44AD)),
      stickerStroke(stickerCircle(x, y, 12), const Color(0xFF5E2A75), 2),
    ];

List<StickerLayer> watermelonLayers() => [
      _slice(48, const Color(0xFF2E7D32)),
      _slice(42, const Color(0xFFE8F5E9)),
      _slice(38, const Color(0xFFFF6F91)),
      _seed(-18, 4),
      _seed(0, 8),
      _seed(18, 4),
      _seed(-8, 18),
      _seed(10, 19),
    ];

/// Moves a watermelon's parts up, so the slice is centered.
const _watermelonShift = Offset(0, -12);

StickerLayer _slice(double radius, Color color) => stickerFill(
    (Path()
          ..moveTo(-radius, -8)
          ..arcToPoint(Offset(radius, -8),
              radius: Radius.circular(radius), clockwise: false)
          ..close())
        .shift(_watermelonShift),
    color);

StickerLayer _seed(double x, double y) => stickerFill(
    stickerEllipse(x, y, 2.5, 4).shift(_watermelonShift),
    const Color(0xFF2B2B2B));

List<StickerLayer> coconutLayers() => [
      stickerFill(stickerCircle(0, 0, 43), const Color(0xFF6D4C41)),
      stickerFill(stickerCircle(0, 0, 34), const Color(0xFFFFF8E1)),
      stickerFill(stickerCircle(0, 0, 24), const Color(0xFFF5EBD0)),
      stickerStroke(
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
