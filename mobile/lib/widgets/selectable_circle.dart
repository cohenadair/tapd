import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A circle the player can tap to select, outlined while selected, such as a
/// `TargetCircle` or `ColorCircle`.
class SelectableCircle extends StatelessWidget {
  /// The width of the outline, which is always reserved, so the circle is
  /// this much smaller than [size] on each side.
  static const borderSize = 2.0;

  final Widget circle;

  /// Read by screen readers, since a circle has no text of its own.
  final String label;

  /// The circle's width and height; null to fill its parent, such as a grid
  /// cell. A smaller circle still has a full size tap area around it.
  final double? size;

  /// The width of the tap area, if it should be narrower than the full size,
  /// such as in a tight row of small circles. Its height is still full size.
  final double? tapWidth;
  final bool isSelected;

  /// Called when tapped; null when the circle can't be selected.
  final VoidCallback? onTap;

  const SelectableCircle(
    this.circle, {
    required this.label,
    this.size,
    this.tapWidth,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        // So the space around a small circle is tappable too.
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: _buildTapArea(context),
      ),
    );
  }

  Widget _buildTapArea(BuildContext context) {
    if (size == null) {
      return _buildCircle(context);
    }

    var fullSize = max(size!, kMinInteractiveDimension);
    return SizedBox(
      width: tapWidth ?? fullSize,
      height: fullSize,
      child: Center(child: _buildCircle(context)),
    );
  }

  Widget _buildCircle(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          width: borderSize,
        ),
      ),
      child: circle,
    );
  }
}
