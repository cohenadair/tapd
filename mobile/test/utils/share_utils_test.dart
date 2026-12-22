import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/utils/share_utils.dart';
import 'package:mockito/mockito.dart';
import 'package:share_plus/share_plus.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.shareWrapper.share(any)).thenAnswer(
        (_) async => const ShareResult("", ShareResultStatus.success));
  });

  Future<void> share(WidgetTester tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    // Drawing the image needs real async work.
    await tester.runAsync(() => shareScore(context, 72, Difficulty.normal));
  }

  ShareParams verifyShared() {
    var params = verify(managers.shareWrapper.share(captureAny)).captured.single
        as ShareParams;
    expect(params.text,
        "I scored 72 on Normal in Tapd! Can you beat me? https://tapd.ca");
    return params;
  }

  testWidgets("Score is shared with an image", (tester) async {
    await share(tester);

    var params = verifyShared();
    var files = params.files!;
    expect(files.length, 1);
    var bytes = await tester.runAsync(files.single.readAsBytes);
    expect(bytes!.sublist(1, 4), "PNG".codeUnits);
    expect(files.single.mimeType, "image/png");
    expect(params.fileNameOverrides, ["tapd-score.png"]);
  });

  testWidgets("Share errors are caught", (tester) async {
    when(managers.shareWrapper.share(any))
        .thenThrow(Exception("No share sheet"));

    await share(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Sharing is logged", (tester) async {
    await share(tester);
    verify(managers.analyticsWrapper.logEvent(name: "score_shared")).called(1);
  });
}
