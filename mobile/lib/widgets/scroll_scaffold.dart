import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';

class ScrollScaffold extends StatelessWidget {
  final List<Widget> Function(BuildContext) childBuilder;
  final PreferredSizeWidget? appBar;
  final bool extendBodyBehindAppBar;

  /// The space around the children, inside the safe area.
  final EdgeInsets padding;

  const ScrollScaffold({
    required this.childBuilder,
    this.appBar,
    this.extendBodyBehindAppBar = false,
    this.padding = insetsDefault,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: SafeArea(
                child: Padding(
                  padding: padding,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: childBuilder(context),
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
