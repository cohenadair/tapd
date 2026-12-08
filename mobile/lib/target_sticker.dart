import 'package:material_ui/material_ui.dart';

import 'stickers/animal_stickers.dart';
import 'stickers/fruit_stickers.dart';
import 'stickers/sticker_layers.dart';
import 'target_type.dart';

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
    TargetSticker._(const Color(0xFFE53935), appleLayers()),
    TargetSticker._(const Color(0xFFFB8C00), orangeLayers()),
    TargetSticker._(const Color(0xFFFDD835), lemonLayers()),
    TargetSticker._(const Color(0xFF9CCC65), pearLayers()),
    TargetSticker._(const Color(0xFF3F6FD8), blueberryLayers()),
    TargetSticker._(const Color(0xFF8E44AD), grapesLayers()),
    TargetSticker._(const Color(0xFFFF6F91), watermelonLayers()),
    TargetSticker._(const Color(0xFFA1745F), coconutLayers()),
  ]);

  /// The stickers of [TargetType.animals] targets.
  static final animals = List<TargetSticker>.unmodifiable([
    TargetSticker._(const Color(0xFFF7A1C4), pigLayers()),
    TargetSticker._(const Color(0xFFF28C28), catLayers()),
    TargetSticker._(const Color(0xFFFFD54F), duckLayers()),
    TargetSticker._(const Color(0xFF5DBB4C), frogLayers()),
    TargetSticker._(const Color(0xFF6B7DA3), penguinLayers()),
    TargetSticker._(const Color(0xFFA7A9AC), mouseLayers()),
    TargetSticker._(const Color(0xFFC68B59), dogLayers()),
    TargetSticker._(const Color(0xFFF5F5F0), cowLayers()),
  ]);

  /// The sticker's main color.
  final Color color;

  final List<StickerLayer> _layers;

  TargetSticker._(this.color, this._layers);

  @visibleForTesting
  List<Path> get paths => _layers.map((layer) => layer.$1).toList();

  /// Draws the sticker centered on the origin, [extent] units to each side.
  void draw(Canvas canvas) {
    for (var layer in _layers) {
      canvas.drawPath(layer.$1, layer.$2);
    }
  }
}
