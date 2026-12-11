import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/dimens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/widgets/color_circle.dart';
import 'package:mobile/widgets/target_circle.dart';
import 'package:mobile/widgets/custom_colors_sheet.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;

  const custom = [
    Color(0xFFFF0000),
    Color(0xFFD55E00),
    Color(0xFFFFFF00),
    Color(0xFF00FF00),
    Color(0xFF0000FF),
    Color(0xFFFF00FF),
    Color(0xFF00FFFF),
    Color(0xFFFFFFFF),
  ];

  setUp(() {
    managers = StubbedManagers();
  });

  // A tall view by default, so every row is built.
  Future<void> pumpPage(
    WidgetTester tester, {
    Size size = const Size(800, 2400),
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    await pumpContext(tester, (_) => const TargetAppearancePage());
  }

  Finder optionTile(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(ListTile));

  /// The "Colours" type tile.
  Finder colorsTypeTile() => find.byWidgetPredicate((widget) =>
      widget is ListTile && (widget.title as Text).data == "Colours");

  /// The colors shown in the palette tile called [name].
  List<Color> paletteColors(WidgetTester tester, String name) => tester
      .widgetList<ColorCircle>(find.descendant(
        of: optionTile(name),
        matching: find.byType(ColorCircle),
      ))
      .map((e) => e.color)
      .toList();

  /// The type tile called [name]; types are listed before palettes.
  Finder typeTile(String name) => optionTile(name).first;

  testWidgets("Title matches the Settings row", (tester) async {
    await pumpPage(tester);
    expect(find.widgetWithText(AppBar, "Targets"), findsOneWidget);
  });

  testWidgets("Preview isn't padded by the bottom inset", (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPadding);
    await pumpPage(tester);
    expect(tester.widget<GridView>(find.byType(GridView)).padding,
        EdgeInsets.zero);
  });

  testWidgets("Shows every palette", (tester) async {
    await pumpPage(tester);
    expect(find.text("Default"), findsOneWidget);
    expect(find.text("Colour-Blind Friendly"), findsOneWidget);
    expect(find.text("Custom"), findsOneWidget);
  });

  testWidgets("Selected palette has a check", (tester) async {
    when(managers.preferenceManager.targetPalette)
        .thenReturn(TargetPalette.colorBlindFriendly);
    await pumpPage(tester);
    expect(
      find.descendant(
        of: optionTile("Colour-Blind Friendly"),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    // One for the palette, one for the type.
    expect(find.byIcon(Icons.check), findsNWidgets(2));
  });

  testWidgets("Selected rows aren't highlighted, only checked", (tester) async {
    var context = await pumpContext(tester, (_) => const SizedBox());
    await pumpPage(tester);

    // Default and Colours are selected.
    for (var title in [
      find.text("Default"),
      find.descendant(of: colorsTypeTile(), matching: find.text("Colours")),
    ]) {
      expect(
        DefaultTextStyle.of(tester.element(title)).style.color,
        isNot(isSameColorAs(Theme.of(context).colorScheme.primary)),
      );
    }
    expect(
      tester
          .widgetList<Icon>(find.byIcon(Icons.check))
          .map((icon) => icon.color),
      everyElement(isSameColorAs(Theme.of(context).colorScheme.primary)),
    );
  });

  testWidgets("Tapping a palette selects it", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Colour-Blind Friendly"));
    verify(managers.preferenceManager
            .selectTargetPalette(TargetPalette.colorBlindFriendly))
        .called(1);
  });

  testWidgets("Custom palette shows its colors", (tester) async {
    when(managers.preferenceManager.colorsFor(TargetPalette.custom))
        .thenReturn(custom);
    await pumpPage(tester);
    expect(paletteColors(tester, "Custom"), custom);
  });

  testWidgets("Confirming Reset resets the page", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Reset"));
    verifyNever(managers.preferenceManager.resetTargetAppearance());

    await tapAndSettle(tester, find.widgetWithText(TextButton, "Reset"));
    verify(managers.preferenceManager.resetTargetAppearance()).called(1);
  });

  testWidgets("Cancelling Reset keeps the targets", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Reset"));
    expect(find.textContaining("custom colours are erased"), findsOneWidget);

    await tapAndSettle(tester, find.text("Cancel"));
    verifyNever(managers.preferenceManager.resetTargetAppearance());
  });

  testWidgets("Reset is shown for shapes", (tester) async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.shapes);
    await pumpPage(tester);
    expect(find.widgetWithText(FilledButton, "Reset"), findsOneWidget);
  });

  testWidgets("Tapping Custom selects it and opens its colors", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Custom"));
    verify(managers.preferenceManager.selectTargetPalette(TargetPalette.custom))
        .called(1);
    expect(find.byType(CustomColorsSheet), findsOneWidget);
  });

  testWidgets("Tapping a preset palette doesn't open the colors",
      (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Default"));
    expect(find.byType(CustomColorsSheet), findsNothing);
  });

  testWidgets("Reset is below the options, above the bottom inset",
      (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.resetPadding);
    await pumpPage(tester);
    var reset = find.widgetWithText(FilledButton, "Reset");
    expect(
      tester.getTopLeft(reset).dy,
      greaterThan(tester.getBottomLeft(optionTile("Custom")).dy),
    );
    expect(tester.getBottomLeft(reset).dy, 2400 - 34 - 16);
  });

  testWidgets("Reset scrolls after the options on a short screen",
      (tester) async {
    await pumpPage(tester, size: const Size(800, 600));
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, "Reset"),
      100,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester.getTopLeft(find.widgetWithText(FilledButton, "Reset")).dy,
      greaterThan(tester.getBottomLeft(optionTile("Custom")).dy),
    );
  });

  testWidgets("Shows every target type", (tester) async {
    await pumpPage(tester);
    expect(find.text("Type"), findsOneWidget);
    expect(colorsTypeTile(), findsOneWidget);
    expect(optionTile("Shapes"), findsOneWidget);
  });

  testWidgets("Selected target type is checked", (tester) async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.shapes);
    await pumpPage(tester);
    expect(
      find.descendant(
          of: optionTile("Shapes"), matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: colorsTypeTile(), matching: find.byIcon(Icons.check)),
      findsNothing,
    );
  });

  testWidgets("Tapping a target type selects it", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Shapes"));
    verify(managers.preferenceManager.targetType = TargetType.shapes).called(1);
  });

  testWidgets("Palettes are shown for colored targets", (tester) async {
    await pumpPage(tester);
    expect(find.text("Palette"), findsOneWidget);
    expect(find.text("Default"), findsOneWidget);
  });

  testWidgets("Colors are only shown in their sheet", (tester) async {
    when(managers.preferenceManager.targetPalette)
        .thenReturn(TargetPalette.custom);
    await pumpPage(tester);
    // Only the preview's targets use the player's skin; the type rows show
    // their own.
    expect(
      find.byWidgetPredicate(
          (widget) => widget is TargetCircle && widget.skin == null),
      findsNWidgets(12),
    );
  });

  testWidgets("Palettes and colors are hidden for shapes", (tester) async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.shapes);
    await pumpPage(tester);
    expect(find.text("Palette"), findsNothing);
    expect(find.text("Default"), findsNothing);
    expect(find.text("Custom"), findsNothing);
  });

  testWidgets("Page updates when preferences change", (tester) async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    await pumpPage(tester);
    expect(
      find.descendant(
          of: optionTile("Custom"), matching: find.byIcon(Icons.check)),
      findsNothing,
    );

    when(managers.preferenceManager.targetPalette)
        .thenReturn(TargetPalette.custom);
    controller.add(PreferenceManager.keyTargetPalette);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: optionTile("Custom"), matching: find.byIcon(Icons.check)),
      findsOneWidget,
    );
    await controller.close();
  });

  testWidgets("Locked palettes show their price", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetPalette.neon))
        .thenReturn(false);
    await pumpPage(tester);

    expect(
      find.descendant(of: optionTile("Neon"), matching: find.text("250")),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: optionTile("Neon"), matching: find.byIcon(Icons.lock)),
      findsOneWidget,
    );
  });

  testWidgets("Tapping an unaffordable palette explains why", (tester) async {
    when(managers.coinsManager.balance).thenReturn(100);
    when(managers.coinsManager.isUnlocked(TargetPalette.neon))
        .thenReturn(false);
    when(managers.coinsManager.canAfford(TargetPalette.neon)).thenReturn(false);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Neon"));

    expect(find.text("Not Enough Coins"), findsOneWidget);
    expect(find.textContaining("You need 150 more coins."), findsOneWidget);
    verifyNever(managers.preferenceManager.selectTargetPalette(any));
  });

  testWidgets("Unlocking a palette selects it", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetPalette.neon))
        .thenReturn(false);
    when(managers.coinsManager.canAfford(TargetPalette.neon)).thenReturn(true);
    when(managers.coinsManager.unlock(TargetPalette.neon)).thenReturn(true);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Neon"));
    expect(find.text("Unlock Neon?"), findsOneWidget);
    await tapAndSettle(tester, find.text("Continue"));

    verify(managers.coinsManager.unlock(TargetPalette.neon)).called(1);
    verify(managers.preferenceManager.selectTargetPalette(TargetPalette.neon))
        .called(1);
    verify(managers.analyticsWrapper.logEvent(
      name: "palette_unlocked",
      parameters: anyNamed("parameters"),
    )).called(1);
  });

  testWidgets("Nothing is selected if unlocking fails", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetPalette.neon))
        .thenReturn(false);
    when(managers.coinsManager.canAfford(TargetPalette.neon)).thenReturn(true);
    when(managers.coinsManager.unlock(TargetPalette.neon)).thenReturn(false);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Neon"));
    await tapAndSettle(tester, find.text("Continue"));

    verifyNever(managers.preferenceManager.selectTargetPalette(any));
  });

  testWidgets("Cancelling the unlock does nothing", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetPalette.neon))
        .thenReturn(false);
    when(managers.coinsManager.canAfford(TargetPalette.neon)).thenReturn(true);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Neon"));
    await tapAndSettle(tester, find.text("Cancel"));

    verifyNever(managers.coinsManager.unlock(any));
  });

  testWidgets("Coin balance is shown", (tester) async {
    when(managers.coinsManager.balance).thenReturn(321);
    await pumpPage(tester);
    expect(find.text("321"), findsOneWidget);
  });

  testWidgets("Each type previews its own targets", (tester) async {
    await pumpPage(tester);
    for (var (name, skinType) in [
      ("Colours", PaletteSkin),
      ("Shapes", ShapeSkin),
      ("Fruit", FruitSkin),
      ("Animals", AnimalSkin),
      ("Jewels", JewelSkin),
    ]) {
      var circles = tester.widgetList<TargetCircle>(find.descendant(
        of: typeTile(name),
        matching: find.byType(TargetCircle),
      ));
      expect(circles.length, TargetPalette.colorCount, reason: name);
      expect(circles.every((c) => c.skin.runtimeType == skinType), true,
          reason: name);
    }
  });

  testWidgets("Locked jewels show their price", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetType.jewels)).thenReturn(false);
    await pumpPage(tester);

    expect(
      find.descendant(of: typeTile("Jewels"), matching: find.text("7500")),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: typeTile("Jewels"), matching: find.byIcon(Icons.lock)),
      findsOneWidget,
    );
  });

  testWidgets("Tapping unaffordable jewels explains why", (tester) async {
    when(managers.coinsManager.balance).thenReturn(7450);
    when(managers.coinsManager.isUnlocked(TargetType.jewels)).thenReturn(false);
    when(managers.coinsManager.canAfford(TargetType.jewels)).thenReturn(false);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Jewels"));

    expect(find.text("Not Enough Coins"), findsOneWidget);
    expect(find.textContaining("You need 50 more coins."), findsOneWidget);
    verifyNever(managers.preferenceManager.targetType = any);
  });

  testWidgets("Unlocking jewels selects them", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetType.jewels)).thenReturn(false);
    when(managers.coinsManager.canAfford(TargetType.jewels)).thenReturn(true);
    when(managers.coinsManager.unlock(TargetType.jewels)).thenReturn(true);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Jewels"));
    expect(find.text("Unlock Jewels?"), findsOneWidget);
    expect(
        find.text("Spend 7500 coins to unlock these targets."), findsOneWidget);
    await tapAndSettle(tester, find.text("Continue"));

    verify(managers.preferenceManager.targetType = TargetType.jewels).called(1);
    verify(managers.analyticsWrapper.logEvent(
      name: "target_type_unlocked",
      parameters: {"target_type": "jewels"},
    )).called(1);
  });

  testWidgets("Jewels aren't selected if unlocking fails", (tester) async {
    when(managers.coinsManager.isUnlocked(TargetType.jewels)).thenReturn(false);
    when(managers.coinsManager.canAfford(TargetType.jewels)).thenReturn(true);
    when(managers.coinsManager.unlock(TargetType.jewels)).thenReturn(false);
    await pumpPage(tester);

    await tapAndSettle(tester, find.text("Jewels"));
    await tapAndSettle(tester, find.text("Continue"));

    verifyNever(managers.preferenceManager.targetType = any);
  });

  testWidgets("Unlocked jewels are selected right away", (tester) async {
    await pumpPage(tester);
    await tapAndSettle(tester, find.text("Jewels"));
    expect(find.text("Unlock Jewels?"), findsNothing);
    verify(managers.preferenceManager.targetType = TargetType.jewels).called(1);
  });

  testWidgets("Preview doesn't grow with a wide screen", (tester) async {
    await pumpPage(tester, size: const Size(1376, 2400));
    expect(tester.getSize(find.byType(Card)).width, columnMaxWidth);
    expect(tester.getCenter(find.byType(Card)).dx, 688);
  });
}
