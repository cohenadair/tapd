import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/theme.dart';

void main() {
  test("Bold title style uses Quicksand Bold and keeps the style's size", () {
    var style = boldTitleStyle(const TextStyle(fontSize: 10));
    expect(style.fontWeight, FontWeight.w700);
    expect(style.fontSize, 10);
    expect(style.fontFamily, contains("Quicksand"));
  });
}
