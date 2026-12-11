import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/dimens.dart';

/// A page of children in a column no wider than [columnMaxWidth], that
/// scrolls if it's taller than the screen.
class ScrollScaffold extends StatelessWidget {
  final List<Widget> Function(BuildContext) childBuilder;

  /// The space around the children, inside the safe area.
  final EdgeInsets padding;

  /// Whether the children are centered vertically, if there's room to spare.
  /// Otherwise, they start at the top of the screen.
  final bool centersContent;

  const ScrollScaffold({
    required this.childBuilder,
    this.padding = insetsDefault,
    this.centersContent = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: SafeArea(
                child: Padding(
                  padding: padding,
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: columnMaxWidth),
                      child: Column(
                        mainAxisAlignment: centersContent
                            ? MainAxisAlignment.center
                            : MainAxisAlignment.start,
                        children: childBuilder(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
