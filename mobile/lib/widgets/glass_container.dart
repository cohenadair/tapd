import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/colors.dart';

/// A translucent, dark grey, gradient surface for the controls that float
/// over the game, such as the scoreboard's widgets.
///
/// It's deliberately cheap: a constant fill with no backdrop blur, because
/// the game scrolls under it every frame, so a blur would have to be redone
/// on every frame. The fill, rim, and shadow never change, so inside a
/// [RepaintBoundary] (the scoreboard adds them) it's painted once.
class GlassContainer extends StatelessWidget {
  static const _rimWidth = 1.0;
  static const _shadowOffset = Offset(0, 4);
  static const _shadowBlur = 12.0;

  /// The width of a circle, and the minimum width of a pill, which grows to
  /// fit its [child].
  final double width;

  /// The height of a pill, and the size of a circle, which ignores [width]
  /// for its height.
  final double height;

  /// True for a circle with a diameter of [height]; false for a pill.
  final bool isCircle;

  /// How far along the container's diagonal the gradient reaches its
  /// darkest color, from 0 to 1. A large container gives it a lower value
  /// than a small one, so both look like the same material, rather than
  /// the gradient stretching to each one's size.
  final double gradientEnd;

  /// The space between a pill's edges and its [child].
  final double horizontalPadding;

  final Widget? child;

  const GlassContainer({
    super.key,
    required this.width,
    required this.height,
    this.isCircle = false,
    this.gradientEnd = 1,
    this.horizontalPadding = 0,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(height / 2),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [colorGlassStart, colorGlassEnd],
          stops: [0, gradientEnd],
        ),
        border: Border.all(color: colorGlassRim, width: _rimWidth),
        boxShadow: const [
          BoxShadow(
            color: colorGlassShadow,
            offset: _shadowOffset,
            blurRadius: _shadowBlur,
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: isCircle
            ? BoxConstraints.tightFor(width: height, height: height)
            : BoxConstraints(
                minWidth: width,
                minHeight: height,
                maxHeight: height,
              ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );
  }
}
