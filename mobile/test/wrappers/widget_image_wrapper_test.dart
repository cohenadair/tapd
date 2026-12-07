import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/wrappers/widget_image_wrapper.dart';

import '../test_utils/test_utils.dart';

void main() {
  testWidgets("Widget is drawn to a PNG at the pixel ratio", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());

    var bytes = await tester.runAsync(() => WidgetImageWrapper.get.toPng(
          const ColoredBox(color: Colors.red),
          view: View.of(context),
          size: const Size(10, 20),
          pixelRatio: 2,
        ));

    expect(bytes, isNotNull);
    // PNG signature, then the IHDR chunk's width and height.
    expect(bytes!.sublist(1, 4), "PNG".codeUnits);
    var header = ByteData.sublistView(bytes, 16, 24);
    expect(header.getUint32(0), 20);
    expect(header.getUint32(4), 40);
  });
}
