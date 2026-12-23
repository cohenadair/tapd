import 'package:adair_flutter_lib/res/style.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';

const _colorScheme = ColorScheme.dark(
  surface: colorGame,
  onSurface: colorLightText,
  error: colorErrorText,
  onError: colorGame,
);

/// [style] in the bundled Quicksand Bold. The theme's font family only
/// registers Quicksand Regular, so a heavier weight would otherwise be
/// synthesized from it and look only slightly bolder.
TextStyle boldTitleStyle(TextStyle? style) =>
    GoogleFonts.quicksand(textStyle: style, fontWeight: fontWeightBoldTitle);

/// A gold [FilledButton], for the few actions that should stand out from the
/// rest of the menu.
final coinButtonStyle = FilledButton.styleFrom(
  backgroundColor: colorCoin,
  foregroundColor: colorOnCoin,
);

ThemeData appTheme(BuildContext context) {
  return ThemeData(
    colorScheme: _colorScheme,
    scaffoldBackgroundColor: _colorScheme.surface,
    canvasColor: _colorScheme.surface,
    fontFamily: GoogleFonts.quicksand().fontFamily,
    fontFamilyFallback: GoogleFonts.quicksand().fontFamilyFallback,
    appBarTheme: AppBarTheme(
      iconTheme: IconThemeData(
        color: _colorScheme.primary,
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: _colorScheme.primary,
    ),
    iconTheme: IconThemeData(
      color: _colorScheme.primary,
    ),
  );
}
