import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/dimens.dart';

/// The flat card behind everything about coins.
class CoinCard extends StatelessWidget {
  static const _elevation = 0.0;

  final EdgeInsets padding;
  final Widget child;

  const CoinCard({this.padding = insetsDefault, required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: columnMaxWidth),
      child: Card(
        color: colorCard,
        elevation: _elevation,
        margin: insetsZero,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// An icon on a faint coin-colored circle, at the start of a [CoinCard].
class CoinCardIcon extends StatelessWidget {
  static const _backgroundAlpha = 0.18;

  final Widget icon;

  const CoinCardIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: colorCoin.withValues(alpha: _backgroundAlpha),
      foregroundColor: colorCoin,
      child: icon,
    );
  }
}
