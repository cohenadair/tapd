import 'package:material_ui/material_ui.dart';

/// Text kept on one line, shrinking to fit instead of breaking a word, such
/// as with large text.
class OneLineText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const OneLineText(this.text, {this.style});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, style: style),
    );
  }
}
