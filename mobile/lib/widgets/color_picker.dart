import 'package:adair_flutter_lib/res/anim.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_color.dart';
import 'package:mobile/utils/style.dart';

import '../managers/audio_manager.dart';
import 'selectable_circle.dart';
import 'target_circle.dart';

class ColorPicker extends StatelessWidget {
  static const _colorSize = 30.0;

  /// Splits the targets into two even rows.
  static const _columns = 4;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        var isEnabled = PreferenceManager.get.difficulty.canChooseColor;
        var index = PreferenceManager.get.colorIndex;
        var selectedColor =
            index == null ? null : TargetColor.from(index: index);

        // Without this, a tight width from the parent (such as a ListTile's
        // subtitle) overrides the SizedBox's width.
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedOpacity(
            opacity: isEnabled ? 1.0 : opacityDisabled,
            duration: animDurationDefault,
            // No spacing: each circle's tap area already has space around it.
            child: SizedBox(
              width: _columns * kMinInteractiveDimension,
              child: Wrap(
                children: TargetColor.all().indexed.map((e) {
                  return _buildColor(
                    context,
                    e.$2,
                    number: e.$1 + 1,
                    isSelected: e.$2 == selectedColor,
                    isEnabled: isEnabled,
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildColor(
    BuildContext context,
    TargetColor color, {
    required int number,
    required bool isSelected,
    required bool isEnabled,
  }) {
    return SelectableCircle(
      TargetCircle(color.index),
      label: Strings.of(context).targetChoiceLabel(
        PreferenceManager.get.targetType.chooseTitle(context),
        number,
      ),
      size: _colorSize,
      isSelected: isSelected,
      onTap: isEnabled
          ? AudioManager.get.onButtonPressed(() => PreferenceManager
              .get.colorIndex = isSelected ? null : color.index)
          : null,
    );
  }
}
