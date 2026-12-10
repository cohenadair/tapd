import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/widgets/color_picker.dart';

/// Lets players choose whether the Very Easy difficulty uses one target
/// every time, and which, or a random one. The targets are only shown when
/// one is wanted.
class SingleTargetPicker extends StatelessWidget {
  /// The target chosen when players switch to a single target, before they
  /// pick one.
  static const _defaultIndex = 0;

  /// Space above the helper text. With the targets' own space around them, it
  /// makes the gap below the targets match the one above them.
  static const _helperTopPadding = 2.0;

  /// Space above the helper text when there are no targets, so the gap below
  /// the buttons matches the one above them.
  static const _helperTopPaddingNoTargets = 7.0;

  const SingleTargetPicker();

  @override
  Widget build(BuildContext context) {
    // The stream only signals changes and has no initial value, which
    // AsyncBuilder would show as loading.
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        var isFixed = PreferenceManager.get.colorIndex != null;
        return Padding(
          padding: insetsHorizontalDefaultTopSmall,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              _buildChoices(context, isFixed: isFixed),
              _buildTargets(isFixed: isFixed),
              _buildHelper(context, isFixed: isFixed),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Text(
      Strings.of(context).targetAppearanceSingleHeader,
      style: Theme.of(context)
          .textTheme
          .titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    );
  }

  Widget _buildChoices(BuildContext context, {required bool isFixed}) {
    return Padding(
      // No bottom padding: the chips and the targets below them already have
      // space around them for tapping, which is what separates them from the
      // helper, so this matches the gap between the targets and the helper.
      padding: insetsTopSmall,
      child: Wrap(
        spacing: paddingSmall,
        children: [
          _buildChoice(
            context,
            Strings.of(context).targetAppearanceSingleFixed,
            isSelected: isFixed,
            index: _defaultIndex,
          ),
          _buildChoice(
            context,
            Strings.of(context).targetAppearanceSingleRandom,
            isSelected: !isFixed,
            index: null,
          ),
        ],
      ),
    );
  }

  Widget _buildChoice(
    BuildContext context,
    String label, {
    required bool isSelected,
    required int? index,
  }) {
    var colors = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      // The theme's default fills are derived from its secondary color, which
      // shows briefly while a chip changes state, so every state is set.
      color: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? colors.primary
            : Colors.transparent,
      ),
      surfaceTintColor: Colors.transparent,
      checkmarkColor: colors.onPrimary,
      labelStyle: isSelected ? TextStyle(color: colors.onPrimary) : null,
      onSelected: (_) => AudioManager.get.onButtonPressed(
        () => PreferenceManager.get.colorIndex = index,
      )(),
    );
  }

  Widget _buildTargets({required bool isFixed}) {
    if (!isFixed) {
      return const SizedBox();
    }
    return ColorPicker();
  }

  Widget _buildHelper(BuildContext context, {required bool isFixed}) {
    return Padding(
      padding: EdgeInsets.only(
        top: isFixed ? _helperTopPadding : _helperTopPaddingNoTargets,
      ),
      child: Text(
        Strings.of(context).targetAppearanceSingleHelper,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
