import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/target_color.dart';
import 'package:mobile/widgets/color_picker.dart';
import 'package:mobile/widgets/target_circle.dart';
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

  Finder findCircles() {
    return find.byWidgetPredicate((widget) =>
        widget is Container &&
        (widget.decoration as BoxDecoration).shape == BoxShape.circle);
  }

  testWidgets("Colors are as big and tight as other target rows",
      (tester) async {
    await pumpContext(tester, (_) => ColorPicker());
    var first = tester.getRect(find.byType(TargetCircle).at(0));
    var second = tester.getRect(find.byType(TargetCircle).at(1));
    expect(first.size, const Size.square(20));
    expect(second.left - first.right, 4);
  });

  testWidgets("Picker is one row, scaled to fit a narrow list tile",
      (tester) async {
    await pumpContext(
      tester,
      (_) => Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: ListTile(subtitle: ColorPicker()),
          ),
        ),
      ),
    );

    var centers = List.generate(
        TargetColor.all().length, (i) => tester.getCenter(findCircles().at(i)));
    expect(centers.map((e) => e.dy).toSet().length, 1);
    var tile = tester.getRect(find.byType(ListTile));
    expect(centers.first.dx, greaterThan(tile.left));
    expect(centers.last.dx, lessThan(tile.right));
  });

  testWidgets("Picker shows selected color", (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(2); // Yellow.
    var context = await pumpContext(tester, (_) => ColorPicker());

    var colors = tester
        .widgetList<Container>(find.byWidgetPredicate((widget) =>
            widget is Container &&
            widget.constraints?.minWidth == 24 &&
            widget.constraints?.minHeight == 24))
        .toList();
    expect(colors.length, 8);
    expect(
      (colors[2].decoration as BoxDecoration).border!.bottom.color,
      Theme.of(context).colorScheme.primary,
    );
  });

  testWidgets("Picker shows no selected color when preferences is null",
      (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(null);
    await pumpContext(tester, (_) => ColorPicker());

    var colors = tester
        .widgetList<Container>(find.byWidgetPredicate((widget) =>
            widget is Container &&
            widget.constraints?.minWidth == 24 &&
            widget.constraints?.minHeight == 24))
        .toList();
    expect(colors.length, 8);

    // No check icons are visible.
    for (var widget in colors.sublist(1)) {
      expect(
        (widget.decoration as BoxDecoration).border!.bottom.color,
        Colors.transparent,
      );
    }
  });

  testWidgets("All expected colors are shown", (tester) async {
    await pumpContext(tester, (_) => ColorPicker());
    expect(findCircles(), findsNWidgets(TargetColor.all().length));
  });

  testWidgets("Picking a color updates preferences", (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(null);
    await pumpContext(tester, (_) => ColorPicker());

    // Select.
    await tapAndSettle(tester, findCircles().first);
    var result = verify(managers.preferenceManager.colorIndex = captureAny);
    result.called(1);
    expect(result.captured.first, 0);
  });

  testWidgets("Picking a color sets preferences to null", (tester) async {
    when(managers.preferenceManager.colorIndex).thenReturn(0);
    await pumpContext(tester, (_) => ColorPicker());

    // Deselect.
    await tapAndSettle(tester, findCircles().first);
    var result = verify(managers.preferenceManager.colorIndex = captureAny);
    result.called(1);
    expect(result.captured.first, isNull);
  });

  testWidgets("Colors are drawn as their slots' targets", (tester) async {
    await pumpContext(tester, (_) => ColorPicker());
    expect(
      tester
          .widgetList<TargetCircle>(find.byType(TargetCircle))
          .map((e) => e.index),
      [0, 1, 2, 3, 4, 5, 6, 7],
    );
  });

  testWidgets("Circles are labelled by target type and number", (tester) async {
    await pumpContext(tester, (_) => ColorPicker());
    expect(find.bySemanticsLabel("Colour 1"), findsOneWidget);
    expect(find.bySemanticsLabel("Colour 4"), findsOneWidget);
  });
}
