import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/unlockable.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/menu_section.dart';
import 'package:mobile/widgets/one_line_text.dart';

/// The difficulty and targets, the two things players change between games.
/// They split the width of the sections around them.
class MenuOptions extends StatefulWidget {
  final VoidCallback onTargetsPressed;

  const MenuOptions({required this.onTargetsPressed});

  @override
  State<MenuOptions> createState() => _MenuOptionsState();
}

class _MenuOptionsState extends State<MenuOptions> {
  static const _badgeSize = 10.0;

  /// Puts the badge on its button's rounded outline.
  static const _badgeOffset = Offset(-1, 2);

  /// Everything on the targets page that's unlocked with coins.
  static const _targetUnlockables = <Unlockable>[
    ...TargetType.values,
    ...TargetPalette.values,
  ];

  final _difficultyMenuKey = GlobalKey<PopupMenuButtonState<Difficulty>>();

  /// Only padded on top: buttons already have space around them for their
  /// tap targets, which the next section's padding adds to, so this keeps the
  /// gaps above and below them equal.
  @override
  Widget build(BuildContext context) {
    return MenuSection(
      padding: insetsTopSmall,
      child: Row(
        spacing: paddingSmall,
        children: [
          Expanded(child: _buildDifficultyButton(context)),
          Expanded(child: _buildTargetsButton(context)),
        ],
      ),
    );
  }

  /// Outlined in the app's color, to match the buttons' icons and text.
  ButtonStyle _optionStyle(BuildContext context) {
    return OutlinedButton.styleFrom(
      side: BorderSide(color: Theme.of(context).colorScheme.primary),
    );
  }

  Widget _buildDifficultyButton(BuildContext context) {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) => PopupMenuButton<Difficulty>(
        key: _difficultyMenuKey,
        // The button inside opens the menu itself, so its ink stays inside
        // its shape. This one's ink would draw on the menu behind it, past
        // its edges.
        enabled: false,
        tooltip: Strings.of(context).menuDifficulty,
        initialValue: PreferenceManager.get.difficulty,
        onOpened: AudioManager.get.onButtonPressed(),
        onSelected: (value) => PreferenceManager.get.difficulty = value,
        itemBuilder: (context) => Difficulty.values
            .map((difficulty) => PopupMenuItem(
                  value: difficulty,
                  child: Text(difficulty.displayName(context)),
                ))
            .toList(),
        child: OutlinedButton.icon(
          style: _optionStyle(context),
          icon: const Icon(Icons.speed),
          label: _buildDifficultyLabel(context),
          onPressed: () => _difficultyMenuKey.currentState?.showButtonMenu(),
        ),
      ),
    );
  }

  /// The difficulty, with a drop-down arrow that's part of the button, so
  /// tapping it opens the menu too.
  Widget _buildDifficultyLabel(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      // Makes the gap before the arrow look the same as the one after the
      // button's icon. The two icons have different blank space built in.
      spacing: paddingTiny,
      children: [
        Flexible(
          child: OneLineText(
            PreferenceManager.get.difficulty.displayName(context),
          ),
        ),
        const Icon(Icons.arrow_drop_down),
      ],
    );
  }

  /// Badged in gold when the player has enough coins to unlock new targets.
  Widget _buildTargetsButton(BuildContext context) {
    // CoinsManager.stream only emits on change, so a plain StreamBuilder
    // builds from the current balance before the first change.
    return StreamBuilder(
      stream: CoinsManager.get.stream,
      builder: (context, _) => Badge(
        isLabelVisible: CoinsManager.get.canUnlockAny(_targetUnlockables),
        backgroundColor: colorCoin,
        // An empty label, because badges without one can't be moved.
        label: const SizedBox(),
        largeSize: _badgeSize,
        padding: insetsZero,
        offset: _badgeOffset,
        child: Tooltip(
          message: Strings.of(context).menuTargets,
          // The badge doesn't pass its width on to its child.
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: _optionStyle(context),
              icon: const Icon(Icons.adjust),
              label: OneLineText(Strings.of(context).menuTargets),
              onPressed:
                  AudioManager.get.onButtonPressed(widget.onTargetsPressed),
            ),
          ),
        ),
      ),
    );
  }
}
