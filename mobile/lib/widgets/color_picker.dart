import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_color.dart';

import '../managers/audio_manager.dart';
import 'selectable_circle.dart';
import 'target_circle.dart';

class ColorPicker extends StatelessWidget {
  /// The size of the targets in the other rows on the targets page.
  static const _targetSize = 20.0;

  /// Includes the outline, so the target itself is [_targetSize].
  static const _colorSize = _targetSize + SelectableCircle.borderSize * 2;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        var index = PreferenceManager.get.colorIndex;
        var selectedColor =
            index == null ? null : TargetColor.from(index: index);

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          // The outline's space is shifted off, so the first target lines up
          // with the first of the other rows.
          child: Transform.translate(
            offset: const Offset(-SelectableCircle.borderSize, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: TargetColor.all().indexed.map((e) {
                return _buildColor(
                  context,
                  e.$2,
                  number: e.$1 + 1,
                  isSelected: e.$2 == selectedColor,
                );
              }).toList(),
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
  }) {
    return SelectableCircle(
      TargetCircle(color.index),
      label: Strings.of(context).targetChoiceLabel(
        PreferenceManager.get.targetType.chooseTitle(context),
        number,
      ),
      size: _colorSize,
      // Kept as narrow as the circle, so the targets are as close together as
      // in the other rows. The tap area is still full height.
      tapWidth: _colorSize,
      isSelected: isSelected,
      onTap: AudioManager.get.onButtonPressed(() =>
          PreferenceManager.get.colorIndex = isSelected ? null : color.index),
    );
  }
}
