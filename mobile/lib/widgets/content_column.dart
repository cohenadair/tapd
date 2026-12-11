import 'package:material_ui/material_ui.dart';

import '../utils/dimens.dart';

/// Centers [child] in a column that's no wider than [columnMaxWidth], so
/// every page lines up the same on a tablet. Align to the top of the screen.
class ContentColumn extends StatelessWidget {
  final Widget child;

  const ContentColumn({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: columnMaxWidth),
        child: child,
      ),
    );
  }
}
