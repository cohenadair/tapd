import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';

import '../managers/audio_manager.dart';
import '../managers/coins_manager.dart';
import '../managers/preference_manager.dart';
import '../target_palette.dart';
import '../target_skin.dart';
import '../target_type.dart';
import '../unlockable.dart';
import '../utils/alert_utils.dart';
import '../utils/colors.dart';
import '../utils/dimens.dart';
import '../widgets/audio_close_button.dart';
import '../widgets/coin_balance.dart';
import '../widgets/circle_grid.dart';
import '../widgets/color_circle.dart';
import '../widgets/single_target_picker.dart';
import '../widgets/target_appearance_builder.dart';
import '../widgets/target_circle.dart';
import '../widgets/custom_colors_sheet.dart';
import '../widgets/target_row.dart';

/// Lets players choose the type of targets and, for colored targets, a
/// palette and, for the custom palette, individual colors. Some types and
/// palettes are unlocked with coins.
class TargetAppearancePage extends StatefulWidget {
  const TargetAppearancePage();

  @override
  State<TargetAppearancePage> createState() => _TargetAppearancePageState();
}

class _TargetAppearancePageState extends State<TargetAppearancePage> {
  static const _previewTargetSize = 48.0;
  static const _paletteTargetSize = 20.0;
  static const _previewElevation = 0.0;

  /// The blank space a title's line has above its letters, which the row's
  /// bottom padding matches so the row looks as padded below as above.
  static const _titleLeading = 5.5;

  /// The target slots in the preview, arranged like a few rows of a game.
  static const _previewSlots = [0, 3, 5, 1, 6, 2, 7, 4, 2, 0, 4, 6];
  static const _previewColumns = 4;

  /// Each type's skin, kept so its paints aren't rebuilt with the page. Only
  /// good for [_skinColors].
  final _skins = <TargetType, TargetSkin>{};

  var _skinColors = <Color>[];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AudioCloseButton(),
        title: Text(Strings.of(context).targetsTitle),
        actions: const [
          Padding(
            padding: insetsRightDefault,
            child: CoinBalance(),
          ),
        ],
      ),
      body: TargetAppearanceBuilder(
        // Unlocking changes coins rather than how targets look, so it needs
        // its own rebuild. CoinsManager.stream only emits on change, so a
        // plain StreamBuilder builds from what's unlocked before then.
        builder: (_) => StreamBuilder(
          stream: CoinsManager.get.stream,
          builder: (_, __) => _buildBody(),
        ),
      ),
    );
  }

  /// Only the sides are inset: the page scrolls under the bottom inset, and
  /// the reset button's padding keeps it above the inset.
  Widget _buildBody() {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              _buildPreview(),
              _buildHeader(Strings.of(context).targetAppearanceType),
              ...TargetType.displayOrder.map(_buildTypeOption),
              _buildColorOptions(),
              const SingleTargetPicker(),
            ],
          ),
          _buildResetButton(),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Center(
      child: ConstrainedBox(
        // So the preview doesn't grow with a tablet's width, which would
        // push the options off the screen.
        constraints: const BoxConstraints(maxWidth: cardMaxWidth),
        child: Card(
          color: colorCard,
          elevation: _previewElevation,
          margin: insetsDefault,
          child: Padding(
            padding: insetsDefault,
            child: CircleGrid(
              _previewSlots
                  .map((slot) => Center(
                        child: TargetCircle(slot, size: _previewTargetSize),
                      ))
                  .toList(),
              columns: _previewColumns,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: insetsHorizontalDefaultTopSmall,
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _buildTypeOption(TargetType type) {
    var skin = _skin(type);
    return _buildOption(
      title: type.displayName(context),
      subtitle: Padding(
        padding: insetsTopSmall,
        child: TargetRow(
          List.generate(
            TargetPalette.colorCount,
            (slot) => TargetCircle(slot, skin: skin),
          ),
          size: _paletteTargetSize,
        ),
      ),
      isSelected: PreferenceManager.get.targetType == type,
      trailing: _buildPrice(type),
      onTap: () => _onTypeTapped(type),
    );
  }

  TargetSkin _skin(TargetType type) {
    var colors = PreferenceManager.get.targetColors;
    if (!listEquals(colors, _skinColors)) {
      _skins.clear();
      _skinColors = [...colors];
    }
    return _skins.putIfAbsent(type, () => type.skin(_skinColors));
  }

  void _onTypeTapped(TargetType type) {
    _selectUnlocking(
      type,
      name: type.displayName(context),
      message: Strings.of(context).unlockTargetTypeMessage(type.price),
      event: "target_type_unlocked",
      parameters: {"target_type": type.name},
      select: () => PreferenceManager.get.targetType = type,
    );
  }

  /// Palettes and colors only apply to colored targets.
  Widget _buildColorOptions() {
    if (PreferenceManager.get.targetType != TargetType.colors) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(Strings.of(context).targetAppearancePalette),
        ...TargetPalette.displayOrder.map(_buildPaletteOption),
      ],
    );
  }

  Widget _buildPaletteOption(TargetPalette palette) {
    return _buildOption(
      title: palette.displayName(context),
      subtitle: Padding(
        padding: insetsTopSmall,
        child: TargetRow(
          PreferenceManager.get
              .colorsFor(palette)
              .map(ColorCircle.new)
              .toList(),
          size: _paletteTargetSize,
        ),
      ),
      isSelected: PreferenceManager.get.targetPalette == palette,
      trailing: _buildPrice(palette),
      onTap: () => _onPaletteTapped(palette),
    );
  }

  /// Shown in place of the checkmark on options that are still locked.
  Widget? _buildPrice(Unlockable item) {
    if (CoinsManager.get.isUnlocked(item)) {
      return null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock),
        const SizedBox(width: paddingSmall),
        const CoinIcon(),
        const SizedBox(width: paddingTiny),
        Text(
          item.price.toString(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

  /// Individual colors can only be changed in the custom palette, so tapping
  /// it also opens them. Unlocking it only selects it.
  void _onPaletteTapped(TargetPalette palette) {
    var wasUnlocked = CoinsManager.get.isUnlocked(palette);
    _selectUnlocking(
      palette,
      name: palette.displayName(context),
      message: Strings.of(context).unlockPaletteMessage(palette.price),
      event: "palette_unlocked",
      parameters: {"palette": palette.name},
      select: () {
        PreferenceManager.get.selectTargetPalette(palette);
        if (wasUnlocked && palette == TargetPalette.custom) {
          CustomColorsSheet.show(context);
        }
      },
    );
  }

  /// Calls [select] if [item] is unlocked. Otherwise, asks to spend coins on
  /// it, named [name] and explained by [message], or says how many more coins
  /// are needed. Once bought, [event] is logged and [select] is called.
  void _selectUnlocking(
    Unlockable item, {
    required String name,
    required String message,
    required String event,
    required Map<String, Object> parameters,
    required VoidCallback select,
  }) {
    var coins = CoinsManager.get;
    if (coins.isUnlocked(item)) {
      select();
      return;
    }

    if (!coins.canAfford(item)) {
      showInfoDialog(
        context,
        Strings.of(context).unlockNotEnoughTitle,
        Strings.of(context).unlockNotEnoughMessage(item.price - coins.balance),
      );
      return;
    }

    showContinueDialog(
      context,
      Strings.of(context).unlockTitle(name),
      message,
      onDismissed: () {
        if (coins.unlock(item)) {
          AnalyticsWrapper.get.logEvent(name: event, parameters: parameters);
          select();
        }
      },
    );
  }

  /// Only the checkmark marks the selected option; the row's text keeps its
  /// normal color. [trailing], if set, replaces the checkmark.
  Widget _buildOption({
    required String title,
    Widget? subtitle,
    required bool isSelected,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: insetsHorizontalDefault,
      minVerticalPadding: paddingMedium,
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: _titleLeading),
              child: subtitle,
            ),
      trailing: trailing ??
          (isSelected
              ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
              : null),
      onTap: AudioManager.get.onButtonPressed(onTap),
    );
  }

  /// Asks first, since custom colors can't be brought back.
  void _confirmReset() {
    showContinueDialog(
      context,
      Strings.of(context).targetAppearanceResetTitle,
      Strings.of(context).targetAppearanceResetMessage,
      continueLabel: Strings.of(context).targetAppearanceReset,
      onDismissed: PreferenceManager.get.resetTargetAppearance,
    );
  }

  /// Resets everything on the page, so it's at the bottom of the page rather
  /// than in one of its sections: after the options, or at the bottom of the
  /// screen when they don't fill it.
  Widget _buildResetButton() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: insetsDefault.copyWith(
            bottom: paddingDefault + MediaQuery.of(context).padding.bottom,
          ),
          child: FilledButton(
            onPressed: AudioManager.get.onButtonPressed(_confirmReset),
            child: Text(Strings.of(context).targetAppearanceReset),
          ),
        ),
      ),
    );
  }
}
