import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/dimens.dart';
import 'package:mobile/widgets/content_column.dart';

void main() {
  const key = Key("content");

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: ContentColumn(
            child: SizedBox(key: key, width: double.infinity, height: 50)),
      ),
    );
  }

  testWidgets("Is centered and no wider than the column", (tester) async {
    await pump(tester, const Size(1376, 2400));
    expect(tester.getSize(find.byKey(key)).width, columnMaxWidth);
    expect(tester.getCenter(find.byKey(key)).dx, 688);
  });

  testWidgets("Is anchored to the top", (tester) async {
    await pump(tester, const Size(1376, 2400));
    expect(tester.getTopLeft(find.byKey(key)).dy, 0);
  });

  testWidgets("Fills a narrow screen", (tester) async {
    await pump(tester, const Size(390, 700));
    expect(tester.getSize(find.byKey(key)).width, 390);
  });
}
