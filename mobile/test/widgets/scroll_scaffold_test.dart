import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/dimens.dart';
import 'package:mobile/widgets/scroll_scaffold.dart';

void main() {
  const wideSize = Size(1376, 2400);
  const phoneSize = Size(390, 700);
  const key = Key("content");

  Future<void> pump(
    WidgetTester tester, {
    required Size size,
    bool centersContent = true,
    double height = 100,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ScrollScaffold(
          centersContent: centersContent,
          childBuilder: (_) => [
            SizedBox(key: key, width: double.infinity, height: height),
          ],
        ),
      ),
    );
  }

  testWidgets("Content is no wider than the column", (tester) async {
    await pump(tester, size: wideSize);
    expect(tester.getSize(find.byKey(key)).width, columnMaxWidth);
    expect(tester.getCenter(find.byKey(key)).dx, wideSize.width / 2);
  });

  testWidgets("Content fills a narrow screen", (tester) async {
    await pump(tester, size: phoneSize);
    // Less the padding on each side.
    expect(tester.getSize(find.byKey(key)).width, phoneSize.width - 32);
  });

  testWidgets("Content is centered vertically", (tester) async {
    await pump(tester, size: wideSize);
    expect(tester.getCenter(find.byKey(key)).dy, wideSize.height / 2);
  });

  testWidgets("Content starts at the top when not centered", (tester) async {
    await pump(tester, size: wideSize, centersContent: false);
    expect(tester.getTopLeft(find.byKey(key)).dy, lessThan(40));
  });

  testWidgets("Content taller than the screen scrolls", (tester) async {
    await pump(tester, size: phoneSize, height: 2000);
    expect(tester.getTopLeft(find.byKey(key)).dy, lessThan(40));
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -500));
    await tester.pump();
    expect(tester.getTopLeft(find.byKey(key)).dy, lessThan(-400));
  });
}
