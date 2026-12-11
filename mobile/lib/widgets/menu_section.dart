import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/dimens.dart';

/// Gives a menu section the same width as the cards: the content column.
class MenuSection extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const MenuSection({
    required this.child,
    this.padding = insetsZero,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: columnMaxWidth),
      child: Padding(
        padding: padding,
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
