import 'package:material_ui/material_ui.dart';

const colorGame = Color(0xFF333333);
const colorCard = Color(0xFF404040);
const colorLightText = Color(0xFFFAF9F6);

/// Light enough to read as small text on [colorGame].
const colorErrorText = Color(0xFFEF9A9A);

/// Dark enough for [colorLightText] to be read on it.
const colorErrorBackground = Color(0xFFC62828);

/// The app's lavender, lightened enough to read as small text on [colorCard].
const colorPrimaryOnCard = Color(0xFFD0ACFF);

/// The translucent, dark grey glass of the widgets floating over the game: a
/// diagonal gradient from [colorGlassStart] to [colorGlassEnd], a light rim,
/// and a soft shadow.
const colorGlassStart = Color(0xF0737382);
const colorGlassEnd = Color(0xDB26262C);
const colorGlassRim = Color(0x47FFFFFF);
const colorGlassShadow = Color(0x59000000);

/// Shapes are a little dimmer than text, so a screen full of them is easier on
/// the eyes against [colorGame], while still standing out clearly.
const colorShape = Color(0xFFC2C0BA);
const colorCoin = Color(0xFFFFC107);

/// Text and icons drawn on [colorCoin].
const colorOnCoin = Color(0xFF3A2A00);

/// Something not yet reached, such as a later day of a reward streak.
const colorUpcoming = Color(0xFF555555);
