import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/widgets/color_picker.dart';
import 'package:mobile/widgets/single_target_picker.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();

    when(managers.preferenceManager.stream)
        .thenAnswer((_) => const Stream.empty());
    when(managers.preferenceManager.difficulty).thenReturn(Difficulty.veryEasy);
    when(managers.preferenceManager.colorIndex).thenReturn(null);
  });

  testWidgets("Explains the setting without needing a tap", (tester) async {
    await pumpContext(
        tester, (_) => const Scaffold(body: SingleTargetPicker()));
    expect(find.text("Very Easy Difficulty"), findsOneWidget);
    expect(find.textContaining("one target every time"), findsOneWidget);
  });

  testWidgets("Targets are hidden when random is chosen", (tester) async {
    await pumpContext(
        tester, (_) => const Scaffold(body: SingleTargetPicker()));
    expect(find.byType(ColorPicker), findsNothing);
  });

  testWidgets("Targets are shown when one is chosen", (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(2);
    await pumpContext(
        tester, (_) => const Scaffold(body: SingleTargetPicker()));
    expect(find.byType(ColorPicker), findsOneWidget);
  });

  testWidgets("Choosing a single target selects the first", (tester) async {
    await pumpContext(
        tester, (_) => const Scaffold(body: SingleTargetPicker()));
    await tapAndSettle(tester, find.text("Always this one"));
    verify(managers.preferenceManager.colorIndex = 0).called(1);
  });

  testWidgets("Choosing random clears the target", (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(2);
    await pumpContext(
        tester, (_) => const Scaffold(body: SingleTargetPicker()));
    await tapAndSettle(tester, find.text("Random"));
    verify(managers.preferenceManager.colorIndex = null).called(1);
  });
}
