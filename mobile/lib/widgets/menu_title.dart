import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/colors.dart';
import '../utils/theme.dart';
import 'target_appearance_builder.dart';
import 'target_circle.dart';
import 'target_row.dart';

/// A menu's bold title, under a row of the player's targets as a logo.
class MenuTitle extends StatelessWidget {
  static const _targetCount = 5;
  static const _targetSize = 28.0;
  static const _missedBorderWidth = 2.0;

  final String text;

  /// Draws the last target as an empty outline, as if the player missed it,
  /// such as when the game is over.
  final bool missesLast;

  const MenuTitle(this.text, {this.missesLast = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTargets(),
        _buildText(context),
      ],
    );
  }

  Widget _buildTargets() {
    return Padding(
      padding: insetsBottomSmall,
      child: TargetAppearanceBuilder(
        builder: (_) => TargetRow(
          List.generate(_targetCount, _buildTarget),
          size: _targetSize,
        ),
      ),
    );
  }

  Widget _buildTarget(int index) {
    if (!missesLast || index < _targetCount - 1) {
      return TargetCircle(index);
    }

    return const DecoratedBox(
      key: ValueKey("MissedTarget"),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.fromBorderSide(
          BorderSide(color: colorShape, width: _missedBorderWidth),
        ),
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    // Shrinks instead of breaking a word, such as with large text.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: boldTitleStyle(Theme.of(context).textTheme.displayLarge),
      ),
    );
  }
}
