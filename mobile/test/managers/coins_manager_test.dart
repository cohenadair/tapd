import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_type.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() {
    managers = StubbedManagers();
    when(managers.preferenceManager.coins).thenReturn(300);
    when(managers.preferenceManager.unlockedIndexes(any)).thenReturn({});
    CoinsManager.suicide();
  });

  test("balance reads preferences", () {
    expect(CoinsManager.get.balance, 300);
  });

  test("earn adds to the balance", () {
    CoinsManager.get.earn(25);
    verify(managers.preferenceManager.coins = 325).called(1);
  });

  test("earn does nothing for a non-positive amount", () {
    CoinsManager.get.earn(0);
    verifyNever(managers.preferenceManager.coins = any);
  });

  test("withBonus doubles coins if ads were removed", () {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    expect(CoinsManager.get.withBonus(10), 20);
  });

  test("withBonus keeps coins if ads weren't removed", () {
    expect(CoinsManager.get.withBonus(10), 10);
  });

  test("Free palettes are unlocked", () {
    expect(CoinsManager.get.isUnlocked(TargetPalette.standard), true);
  });

  test("Purchased palettes are unlocked", () {
    when(managers.preferenceManager
            .unlockedIndexes(PreferenceManager.keyUnlockedPalettes))
        .thenReturn({TargetPalette.neon.index});
    expect(CoinsManager.get.isUnlocked(TargetPalette.neon), true);
  });

  test("Unpurchased palettes are locked", () {
    expect(CoinsManager.get.isUnlocked(TargetPalette.neon), false);
  });

  test("canAfford compares the balance with the price", () {
    expect(CoinsManager.get.canAfford(TargetPalette.neon), true);
    expect(CoinsManager.get.canAfford(TargetPalette.ocean), false);
  });

  test("canUnlockAny is true for a locked, affordable item", () {
    expect(
      CoinsManager.get
          .canUnlockAny([TargetPalette.standard, TargetPalette.neon]),
      true,
    );
  });

  test("canUnlockAny is false for items that are too expensive", () {
    expect(
      CoinsManager.get.canUnlockAny([TargetPalette.ocean, TargetType.jewels]),
      false,
    );
  });

  test("canUnlockAny is false for items already unlocked", () {
    when(managers.preferenceManager
            .unlockedIndexes(PreferenceManager.keyUnlockedPalettes))
        .thenReturn({TargetPalette.neon.index});
    expect(CoinsManager.get.canUnlockAny([TargetPalette.neon]), false);
  });

  test("unlock does nothing for an unlocked palette", () {
    expect(CoinsManager.get.unlock(TargetPalette.standard), true);
    verifyNever(managers.preferenceManager.coins = any);
  });

  test("unlock fails if the player can't afford it", () {
    expect(CoinsManager.get.unlock(TargetPalette.ocean), false);
    verifyNever(managers.preferenceManager.coins = any);
    verifyNever(managers.preferenceManager.setUnlockedIndexes(any, any));
  });

  test("unlock spends coins and saves the palette", () {
    when(managers.preferenceManager
            .unlockedIndexes(PreferenceManager.keyUnlockedPalettes))
        .thenReturn({TargetPalette.ocean.index});
    expect(CoinsManager.get.unlock(TargetPalette.neon), true);
    verify(managers.preferenceManager.coins = 50).called(1);
    verify(managers.preferenceManager.setUnlockedIndexes(
      PreferenceManager.keyUnlockedPalettes,
      {TargetPalette.ocean.index, TargetPalette.neon.index},
    )).called(1);
  });

  test("Free target types are unlocked", () {
    expect(CoinsManager.get.isUnlocked(TargetType.shapes), true);
  });

  test("Target types are read from their own key", () {
    when(managers.preferenceManager
            .unlockedIndexes(PreferenceManager.keyUnlockedPalettes))
        .thenReturn({TargetType.jewels.index});
    expect(CoinsManager.get.isUnlocked(TargetType.jewels), false);

    when(managers.preferenceManager
            .unlockedIndexes(PreferenceManager.keyUnlockedTargetTypes))
        .thenReturn({TargetType.jewels.index});
    expect(CoinsManager.get.isUnlocked(TargetType.jewels), true);
  });

  test("unlock spends coins and saves the target type", () {
    when(managers.preferenceManager.coins).thenReturn(7550);
    expect(CoinsManager.get.unlock(TargetType.jewels), true);
    verify(managers.preferenceManager.coins = 50).called(1);
    verify(managers.preferenceManager.setUnlockedIndexes(
      PreferenceManager.keyUnlockedTargetTypes,
      {TargetType.jewels.index},
    )).called(1);
  });

  test("stream only emits coin and unlock changes", () async {
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => Stream.fromIterable([
              "coins",
              "difficulty",
              "unlocked_palettes",
              "unlocked_target_types",
            ]));
    expect(
      await CoinsManager.get.stream.toList(),
      ["coins", "unlocked_palettes", "unlocked_target_types"],
    );
  });

  test("reset empties the balance", () {
    CoinsManager.get.reset();
    verify(managers.preferenceManager.coins = 0).called(1);
  });

  test("reset locks palettes and target types", () {
    CoinsManager.get.reset();
    verify(managers.preferenceManager
        .setUnlockedIndexes(PreferenceManager.keyUnlockedPalettes, {}));
    verify(managers.preferenceManager
        .setUnlockedIndexes(PreferenceManager.keyUnlockedTargetTypes, {}));
  });

  test("reset goes back to the standard targets", () {
    CoinsManager.get.reset();
    verify(managers.preferenceManager.resetTargetAppearance()).called(1);
  });
}
