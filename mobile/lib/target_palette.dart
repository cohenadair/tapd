import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';

/// The sets of colors targets can be painted with.
///
/// Note that the palette indexes are stored in preferences and should *not*
/// be changed.
enum TargetPalette {
  standard(
    colors: [
      Color(0xFFFF0000),
      Color(0xFFFFA500),
      Color(0xFFFFFF00),
      Color(0xFF00FF00),
      Color(0xFF0000FF),
      Color(0xFF800080),
      Color(0xFFFF00FF),
      Color(0xFF00FFFF),
    ],
  ),

  /// Based on the Okabe-Ito palette, tuned so every pair of colors stays
  /// distinct on the game's dark background with protanopia, deuteranopia,
  /// and tritanopia, as well as normal color vision.
  colorBlindFriendly(
    colors: [
      Color(0xFFA56608),
      Color(0xFFD6A708),
      Color(0xFFD8FF8A),
      Color(0xFF309E73),
      Color(0xFF285AEF),
      Color(0xFF9C89AF),
      Color(0xFF9EE4FF),
      Color(0xFFEFE7DF),
    ],
  ),

  /// The player's own colors. Has no preset [colors]; they're stored in
  /// preferences.
  custom(colors: null),

  /// Bright, saturated colors. Unlocked with coins.
  neon(
    price: 250,
    colors: [
      Color(0xFFFF2079),
      Color(0xFFFF6B00),
      Color(0xFFFFF200),
      Color(0xFF39FF14),
      Color(0xFF00E5FF),
      Color(0xFF3D5AFE),
      Color(0xFFB026FF),
      Color(0xFFFFFFFF),
    ],
  ),

  /// Deep gemstone colors. Unlocked with coins.
  jewel(
    price: 500,
    colors: [
      Color(0xFFE0115F),
      Color(0xFFFF8C00),
      Color(0xFFFFD700),
      Color(0xFF50C878),
      Color(0xFF0F52BA),
      Color(0xFF9966CC),
      Color(0xFF40E0D0),
      Color(0xFFF5F5F5),
    ],
  ),

  /// Soft colors that are closer together, for an extra challenge. Unlocked
  /// with coins.
  pastel(
    price: 1000,
    colors: [
      Color(0xFFFF8A8A),
      Color(0xFFFFC48A),
      Color(0xFFFDFF9E),
      Color(0xFFA8F5A0),
      Color(0xFF8AEFFF),
      Color(0xFF8AAEFF),
      Color(0xFFC3A8FF),
      Color(0xFFFFA8F0),
    ],
  );

  /// The order palettes are listed in, which keeps the custom palette last,
  /// even though palettes added after it have higher indexes.
  static const displayOrder = [
    standard,
    colorBlindFriendly,
    neon,
    jewel,
    pastel,
    custom,
  ];

  /// The number of colors in every palette, and so the number of distinct
  /// target colors in the game.
  static const colorCount = 8;

  /// Colors a player can choose from when customizing a palette. Each stands
  /// out against the game's background, including with color vision
  /// deficiencies.
  static const swatches = [
    Color(0xFFFF0000),
    Color(0xFFD55E00),
    Color(0xFFFF7F50),
    Color(0xFFFFA500),
    Color(0xFFE69F00),
    Color(0xFFD6A708),
    Color(0xFFA56608),
    Color(0xFFFFFF00),
    Color(0xFFF0E442),
    Color(0xFFD8FF8A),
    Color(0xFF7CFC00),
    Color(0xFF00FF00),
    Color(0xFF309E73),
    Color(0xFF009E73),
    Color(0xFF00FFFF),
    Color(0xFF9EE4FF),
    Color(0xFF56B4E9),
    Color(0xFF4477FF),
    Color(0xFF285AEF),
    Color(0xFF0000FF),
    Color(0xFFAA44EE),
    Color(0xFF800080),
    Color(0xFF9C89AF),
    Color(0xFFFF00FF),
    Color(0xFFCC79A7),
    Color(0xFFFF69B4),
    Color(0xFFFFB6C1),
    Color(0xFFEFE7DF),
    Color(0xFFFFFFFF),
    Color(0xFFBBBBBB),
  ];

  /// The palette's preset colors, or null for [custom].
  final List<Color>? colors;

  /// The number of coins needed to unlock this palette; 0 if it's free.
  final int price;

  const TargetPalette({required this.colors, this.price = 0});

  bool get isFree => price == 0;

  String displayName(BuildContext context) {
    switch (this) {
      case TargetPalette.standard:
        return Strings.of(context).targetPaletteStandard;
      case TargetPalette.colorBlindFriendly:
        return Strings.of(context).targetPaletteColorBlindFriendly;
      case TargetPalette.custom:
        return Strings.of(context).targetPaletteCustom;
      case TargetPalette.neon:
        return Strings.of(context).targetPaletteNeon;
      case TargetPalette.jewel:
        return Strings.of(context).targetPaletteJewel;
      case TargetPalette.pastel:
        return Strings.of(context).targetPalettePastel;
    }
  }
}
