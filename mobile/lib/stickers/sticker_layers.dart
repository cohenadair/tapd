import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// One flat part of a sticker.
typedef StickerLayer = (Path, Paint);

StickerLayer stickerFill(Path path, Color color) =>
    (path, Paint()..color = color);

StickerLayer stickerStroke(Path path, Color color, double width) => (
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );

Path stickerCircle(double x, double y, double radius) =>
    stickerEllipse(x, y, radius, radius);

Path stickerEllipse(double x, double y, double radiusX, double radiusY) =>
    Path()
      ..addOval(Rect.fromCenter(
        center: Offset(x, y),
        width: radiusX * 2,
        height: radiusY * 2,
      ));

/// [path] turned clockwise by [degrees] around [about].
Path stickerRotated(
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
