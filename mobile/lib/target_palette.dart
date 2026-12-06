import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/unlockable.dart';

/// The sets of colors targets can be painted with.
///
/// Note that the palette indexes are stored in preferences and should *not*
/// be changed.
enum TargetPalette with Unlockable {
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

  /// Fluorescent, highlighter colors that avoid the standard palette's
  /// primary hues. Unlocked with coins.
  neon(
    price: 250,
    colors: [
      Color(0xFFFF2E88),
      Color(0xFFFF6A13),
      Color(0xFFFFD300),
      Color(0xFFCCFF00),
      Color(0xFF39FF88),
      Color(0xFF2EB8FF),
      Color(0xFF7B2CFF),
      Color(0xFFFFFFFF),
    ],
  ),

  /// Cool sea colors with a few warm beach accents. Unlocked with coins.
  ocean(
    price: 500,
    colors: [
      Color(0xFF00E5C7),
      Color(0xFF1E90FF),
      Color(0xFFA7E8FF),
      Color(0xFF2ECC71),
      Color(0xFFFF7F50),
      Color(0xFFF4D58D),
      Color(0xFF9B7BFF),
      Color(0xFFFFFFFF),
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
    ocean,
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

  @override
  final int price;

  const TargetPalette({required this.colors, this.price = 0});

  @override
  String get unlockedKey => PreferenceManager.keyUnlockedPalettes;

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
      case TargetPalette.ocean:
        return Strings.of(context).targetPaletteOcean;
      case TargetPalette.pastel:
        return Strings.of(context).targetPalettePastel;
    }
  }
}
