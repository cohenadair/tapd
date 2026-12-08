import 'package:material_ui/material_ui.dart';

import 'sticker_layers.dart';

List<StickerLayer> pigLayers() => [
      stickerFill(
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
      stickerFill(stickerCircle(0, 4, 41), const Color(0xFFF7A1C4)),
      stickerFill(stickerEllipse(0, 15, 17, 12), const Color(0xFFE57FAA)),
      stickerFill(stickerEllipse(-6, 15, 3, 4.5), const Color(0xFF9C3D66)),
      stickerFill(stickerEllipse(6, 15, 3, 4.5), const Color(0xFF9C3D66)),
      stickerFill(stickerCircle(-15, -9, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(15, -9, 4.5), const Color(0xFF2B2B2B)),
    ];

List<StickerLayer> catLayers() => [
      stickerFill(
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
      stickerFill(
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
      stickerFill(stickerEllipse(0, 6, 40, 36), const Color(0xFFF28C28)),
      stickerFill(stickerEllipse(-14, 0, 5, 7), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(14, 0, 5, 7), const Color(0xFF2B2B2B)),
      stickerFill(
          Path()
            ..moveTo(-5, 12)
            ..lineTo(5, 12)
            ..lineTo(0, 18)
            ..close(),
          const Color(0xFFE8577A)),
      stickerStroke(
          Path()
            ..moveTo(0, 18)
            ..quadraticBezierTo(-5, 24, -10, 21)
            ..moveTo(0, 18)
            ..quadraticBezierTo(5, 24, 10, 21),
          const Color(0xFF2B2B2B),
          2),
      stickerStroke(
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

List<StickerLayer> duckLayers() => [
      stickerFill(
          Path()
            ..moveTo(-6, -36)
            ..quadraticBezierTo(-4, -50, 3, -40)
            ..quadraticBezierTo(8, -50, 12, -36)
            ..close(),
          const Color(0xFFFFD54F)),
      stickerFill(stickerCircle(0, -2, 39), const Color(0xFFFFD54F)),
      stickerFill(stickerCircle(-13, -10, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(13, -10, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(0, 16, 23, 10), const Color(0xFFFF9800)),
      stickerStroke(
          Path()
            ..moveTo(-18, 16)
            ..lineTo(18, 16),
          const Color(0xFFC66900),
          2),
    ];

List<StickerLayer> frogLayers() => [
      stickerFill(stickerCircle(-22, -26, 15), const Color(0xFF5DBB4C)),
      stickerFill(stickerCircle(22, -26, 15), const Color(0xFF5DBB4C)),
      stickerFill(stickerEllipse(0, 6, 45, 32), const Color(0xFF5DBB4C)),
      stickerFill(stickerCircle(-22, -28, 9), const Color(0xFFFFFFFF)),
      stickerFill(stickerCircle(22, -28, 9), const Color(0xFFFFFFFF)),
      stickerFill(stickerCircle(-21, -27, 5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(21, -27, 5), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(-28, 14, 7, 4), const Color(0xFFF48FB1)),
      stickerFill(stickerEllipse(28, 14, 7, 4), const Color(0xFFF48FB1)),
      stickerStroke(
          Path()
            ..moveTo(-24, 8)
            ..quadraticBezierTo(0, 28, 24, 8),
          const Color(0xFF2E6B27),
          3),
    ];

List<StickerLayer> penguinLayers() => [
      stickerFill(stickerCircle(0, 0, 43), const Color(0xFF1F2A44)),
      stickerStroke(stickerCircle(0, 0, 43), const Color(0xFF6B7DA3), 2),
      stickerFill(stickerCircle(-13, 4, 18), const Color(0xFFF4F6FA)),
      stickerFill(stickerCircle(13, 4, 18), const Color(0xFFF4F6FA)),
      stickerFill(stickerEllipse(0, 18, 22, 18), const Color(0xFFF4F6FA)),
      stickerFill(stickerCircle(-12, 0, 4.5), const Color(0xFF1F2A44)),
      stickerFill(stickerCircle(12, 0, 4.5), const Color(0xFF1F2A44)),
      stickerFill(
          Path()
            ..moveTo(-8, 11)
            ..lineTo(8, 11)
            ..lineTo(0, 22)
            ..close(),
          const Color(0xFFFFA726)),
    ];

List<StickerLayer> mouseLayers() => [
      stickerFill(stickerCircle(-28, -24, 19), const Color(0xFFA7A9AC)),
      stickerFill(stickerCircle(28, -24, 19), const Color(0xFFA7A9AC)),
      stickerFill(stickerCircle(-28, -24, 11), const Color(0xFFF4B6C2)),
      stickerFill(stickerCircle(28, -24, 11), const Color(0xFFF4B6C2)),
      stickerFill(stickerEllipse(0, 10, 32, 30), const Color(0xFFA7A9AC)),
      stickerFill(stickerCircle(-11, 4, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(11, 4, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(0, 18, 5), const Color(0xFFE8577A)),
      stickerStroke(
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

List<StickerLayer> dogLayers() => [
      stickerFill(stickerEllipse(0, 0, 34, 38), const Color(0xFFC68B59)),
      stickerFill(
          stickerRotated(
              stickerEllipse(-36, -2, 12, 26), 15, const Offset(-36, -2)),
          const Color(0xFF7A4E2D)),
      stickerFill(
          stickerRotated(
              stickerEllipse(36, -2, 12, 26), -15, const Offset(36, -2)),
          const Color(0xFF7A4E2D)),
      stickerFill(stickerEllipse(0, 18, 18, 14), const Color(0xFFF0D9C0)),
      stickerFill(stickerCircle(-13, -8, 5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(13, -8, 5), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(0, 10, 8, 6), const Color(0xFF2B2B2B)),
      stickerStroke(
          Path()
            ..moveTo(0, 15)
            ..lineTo(0, 21)
            ..moveTo(-7, 23)
            ..quadraticBezierTo(0, 28, 7, 23),
          const Color(0xFF2B2B2B),
          2),
    ];

List<StickerLayer> cowLayers() => [
      stickerFill(
          stickerRotated(
              stickerEllipse(-24, -38, 5, 10), -30, const Offset(-24, -38)),
          const Color(0xFFE8D9B5)),
      stickerFill(
          stickerRotated(
              stickerEllipse(24, -38, 5, 10), 30, const Offset(24, -38)),
          const Color(0xFFE8D9B5)),
      stickerFill(
          stickerRotated(
              stickerEllipse(-38, -14, 12, 7), 20, const Offset(-38, -14)),
          const Color(0xFFF5F5F0)),
      stickerFill(
          stickerRotated(
              stickerEllipse(38, -14, 12, 7), -20, const Offset(38, -14)),
          const Color(0xFFF5F5F0)),
      stickerFill(stickerEllipse(0, 2, 32, 40), const Color(0xFFF5F5F0)),
      stickerFill(stickerEllipse(-16, -20, 10, 8), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(20, -14, 7, 10), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(-13, 0, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerCircle(10, 2, 4.5), const Color(0xFF2B2B2B)),
      stickerFill(stickerEllipse(0, 24, 25, 15), const Color(0xFFF4B6C2)),
      stickerFill(stickerEllipse(-9, 24, 3.5, 4.5), const Color(0xFF9C3D66)),
      stickerFill(stickerEllipse(9, 24, 3.5, 4.5), const Color(0xFF9C3D66)),
    ];
