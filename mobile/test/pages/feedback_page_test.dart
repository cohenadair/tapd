import 'package:adair_flutter_lib/pages/feedback_page.dart' as lib;
import 'package:adair_flutter_lib/utils/root.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/pages/feedback_page.dart';
import 'package:mobile/utils/dimens.dart';
import 'package:mobile/widgets/audio_close_button.dart';
import 'package:mockito/mockito.dart';

import '../../../../adair-flutter-lib/test/test_utils/testable.dart';
import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() async {
    managers = StubbedManagers();
  });

  lib.FeedbackPage sharedPage(WidgetTester tester) =>
      tester.widget<lib.FeedbackPage>(find.byType(lib.FeedbackPage));

  testWidgets("The shared page has Tapd's width and close button", (
    tester,
  ) async {
    await pumpContext(tester, (_) => const FeedbackPage());
    expect(sharedPage(tester).maxWidth, columnMaxWidth);
    expect(sharedPage(tester).leading, isA<AudioCloseButton>());
    expect(sharedPage(tester).databasePath, isNull);
  });

  testWidgets("Button taps play a sound", (tester) async {
    await pumpContext(tester, (_) => const FeedbackPage());
    var tapped = false;
    sharedPage(tester).wrapOnPressed!(() => tapped = true)();
    expect(tapped, isTrue);
    verify(managers.audioManager.onButtonPressed(any)).called(greaterThan(0));
  });

  testWidgets("The library is given the page's context", (tester) async {
    await pumpContext(tester, (_) => const FeedbackPage());
    expect(
      Root.get.buildContext,
      tester.element(find.byType(FeedbackPage)),
    );
  });
}
