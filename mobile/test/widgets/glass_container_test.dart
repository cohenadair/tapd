import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/glass_container.dart';

import '../test_utils/test_utils.dart';

void main() {
  BoxDecoration decoration(WidgetTester tester) => tester
      .widget<DecoratedBox>(find.descendant(
          of: find.byType(GlassContainer), matching: find.byType(DecoratedBox)))
      .decoration as BoxDecoration;

  testWidgets("Circle has the size of its height", (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: GlassContainer(width: 10, height: 80, isCircle: true),
      ),
    );
    expect(tester.getSize(find.byType(GlassContainer)), const Size(80, 80));
    expect(decoration(tester).shape, BoxShape.circle);
  });

  testWidgets("Pill is at least as wide as asked, and as tall as asked",
      (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: GlassContainer(width: 100, height: 50, child: Text("1")),
      ),
    );
    expect(tester.getSize(find.byType(GlassContainer)), const Size(100, 50));
    expect(decoration(tester).borderRadius, BorderRadius.circular(25));
  });

  testWidgets("Pill grows to fit its child", (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: GlassContainer(
          width: 20,
          height: 50,
          horizontalPadding: 10,
          child: SizedBox(width: 100, height: 10),
        ),
      ),
    );
    expect(tester.getSize(find.byType(GlassContainer)), const Size(120, 50));
  });

  testWidgets("Gradient is translucent and ends where asked", (tester) async {
    await pumpContext(
      tester,
      (_) => const Center(
        child: GlassContainer(width: 50, height: 50, gradientEnd: 0.6),
      ),
    );
    var gradient = decoration(tester).gradient as LinearGradient;
    expect(gradient.colors, [colorGlassStart, colorGlassEnd]);
    expect(gradient.stops, [0, 0.6]);
    expect(colorGlassStart.a, lessThan(1));
    expect(colorGlassEnd.a, lessThan(1));
  });
}
