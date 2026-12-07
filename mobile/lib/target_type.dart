import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/unlockable.dart';

import 'target_skin.dart';

/// The kinds of targets players can choose from. Each is drawn by its own
/// [TargetSkin].
///
/// Note that the indexes are stored in preferences and should *not* be
/// changed. Some types are unlocked with coins.
enum TargetType with Unlockable {
  /// Circles in the selected palette's colors.
  colors,

  /// Plain shapes, one for each target slot, with no color.
  shapes,

  /// Jewels, each with its own cut and color. Unlocked with coins.
  jewels(price: 7500),

  /// Fruit, each with its own shape and color. Unlocked with coins.
  fruit(price: 2500),

  /// Animal faces. Unlocked with coins.
  animals(price: 5000);

  /// The order types are listed in: free ones first, then by price.
  static const displayOrder = [colors, shapes, fruit, animals, jewels];

  @override
  final int price;

  const TargetType({this.price = 0});

  @override
  String get unlockedKey => PreferenceManager.keyUnlockedTargetTypes;

  /// The skin that draws this type of target, using [colors] for types that
  /// are colored.
  TargetSkin skin(List<Color> colors) {
    switch (this) {
      case TargetType.colors:
        return PaletteSkin(colors);
      case TargetType.shapes:
        return ShapeSkin();
      case TargetType.jewels:
        return JewelSkin();
      case TargetType.fruit:
        return FruitSkin();
      case TargetType.animals:
        return AnimalSkin();
    }
  }

  String displayName(BuildContext context) {
    switch (this) {
      case TargetType.colors:
        return Strings.of(context).targetTypeColors;
      case TargetType.shapes:
        return Strings.of(context).targetTypeShapes;
      case TargetType.jewels:
        return Strings.of(context).targetTypeJewels;
      case TargetType.fruit:
        return Strings.of(context).targetTypeFruit;
      case TargetType.animals:
        return Strings.of(context).targetTypeAnimals;
    }
  }

  /// The title of the setting that picks one target to always use.
  String chooseTitle(BuildContext context) {
    switch (this) {
      case TargetType.colors:
        return Strings.of(context).settingsChooseColorTitle;
      case TargetType.shapes:
        return Strings.of(context).settingsChooseShapeTitle;
      case TargetType.jewels:
        return Strings.of(context).settingsChooseJewelTitle;
      case TargetType.fruit:
        return Strings.of(context).settingsChooseFruitTitle;
      case TargetType.animals:
        return Strings.of(context).settingsChooseAnimalTitle;
    }
  }

  /// Explains the setting that picks one target to always use.
  String chooseMessage(BuildContext context) {
    switch (this) {
      case TargetType.colors:
        return Strings.of(context).settingsChooseColorMessage;
      case TargetType.shapes:
        return Strings.of(context).settingsChooseShapeMessage;
      case TargetType.jewels:
        return Strings.of(context).settingsChooseJewelMessage;
      case TargetType.fruit:
        return Strings.of(context).settingsChooseFruitMessage;
      case TargetType.animals:
        return Strings.of(context).settingsChooseAnimalMessage;
    }
  }
}
