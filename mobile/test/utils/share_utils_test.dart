import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/utils/share_utils.dart';
import 'package:mobile/widgets/share_score_image.dart';
import 'package:mockito/mockito.dart';
import 'package:share_plus/share_plus.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(managers.shareWrapper.share(
      any,
      files: anyNamed("files"),
      fileNameOverrides: anyNamed("fileNameOverrides"),
      sharePositionOrigin: anyNamed("sharePositionOrigin"),
    )).thenAnswer(
        (_) async => const ShareResult("", ShareResultStatus.success));
  });

  Future<void> share(WidgetTester tester) async {
    await pumpContext(
      tester,
      (context) => TextButton(
        onPressed: () => shareScore(context, 72),
        child: const Text("Share"),
      ),
    );
    await tapAndSettle(tester, find.text("Share"));
  }

  VerificationResult verifyShared() => verify(managers.shareWrapper.share(
        "I scored 72 on Normal in Tapd! Can you beat me? https://tapd.ca",
        files: captureAnyNamed("files"),
        fileNameOverrides: captureAnyNamed("fileNameOverrides"),
        sharePositionOrigin: anyNamed("sharePositionOrigin"),
      ));

  testWidgets("Score is shared with an image", (tester) async {
    when(managers.widgetImageWrapper.toPng(
      any,
      view: anyNamed("view"),
      size: anyNamed("size"),
      pixelRatio: anyNamed("pixelRatio"),
    )).thenAnswer((_) => Future.value(Uint8List.fromList([1, 2, 3])));

    await share(tester);

    var captured = verifyShared().captured;
    var files = captured[0] as List<XFile>;
    expect(files.length, 1);
    expect(await files.single.readAsBytes(), [1, 2, 3]);
    expect(files.single.mimeType, "image/png");
    expect(captured[1], ["tapd-score.png"]);

    var widget = verify(managers.widgetImageWrapper.toPng(
      captureAny,
      view: anyNamed("view"),
      size: ShareScoreImage.size,
      pixelRatio: ShareScoreImage.pixelRatio,
    )).captured.single as Widget;
    // The image takes the app's theme and localizations with it.
    expect(widget, isA<MediaQuery>());
  });

  testWidgets("Score is shared as text if the image can't be drawn",
      (tester) async {
    when(managers.widgetImageWrapper.toPng(
      any,
      view: anyNamed("view"),
      size: anyNamed("size"),
      pixelRatio: anyNamed("pixelRatio"),
    )).thenThrow(Exception("Can't draw"));

    await share(tester);

    expect(verifyShared().captured, [null, null]);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Share errors are caught", (tester) async {
    when(managers.shareWrapper.share(
      any,
      files: anyNamed("files"),
      fileNameOverrides: anyNamed("fileNameOverrides"),
      sharePositionOrigin: anyNamed("sharePositionOrigin"),
    )).thenThrow(Exception("No share sheet"));

    await share(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("Sharing is logged", (tester) async {
    await share(tester);
    verify(managers.analyticsWrapper.logEvent(name: "score_shared")).called(1);
  });
}
