import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/target_palette.dart';

/// Tracks the coins players earn by playing, and what they spend them on.
class CoinsManager {
  static var _instance = CoinsManager._();

  static CoinsManager get get => _instance;

  @visibleForTesting
  static void set(CoinsManager manager) => _instance = manager;

  @visibleForTesting
  static void suicide() => _instance = CoinsManager._();

  CoinsManager._();

  /// Players who purchased "Remove Ads" earn this many times the coins.
  static const adFreeMultiplier = 2;

  /// Emits whenever [balance] or the unlocked palettes change.
  Stream<String> get stream => PreferenceManager.get.stream.where((key) =>
      key == PreferenceManager.keyCoins ||
      key == PreferenceManager.keyUnlockedPalettes);

  int get balance => PreferenceManager.get.coins;

  /// [base] coins, multiplied by [adFreeMultiplier] if the player purchased
  /// "Remove Ads".
  int withBonus(int base) =>
      PurchasesManager.get.hasRemovedAds ? base * adFreeMultiplier : base;

  /// Adds [amount] coins to the balance. Does nothing if [amount] isn't
  /// positive.
  void earn(int amount) {
    if (amount <= 0) {
      return;
    }
    PreferenceManager.get.coins = balance + amount;
  }

  bool isUnlocked(TargetPalette palette) =>
      palette.isFree ||
      PreferenceManager.get.unlockedPaletteIndexes.contains(palette.index);

  bool canAfford(TargetPalette palette) => balance >= palette.price;

  /// Spends [TargetPalette.price] coins to unlock [palette]. Returns true if
  /// [palette] is unlocked afterwards, and false if the player can't afford
  /// it.
  bool unlock(TargetPalette palette) {
    if (isUnlocked(palette)) {
      return true;
    }
    if (!canAfford(palette)) {
      return false;
    }

    PreferenceManager.get.coins = balance - palette.price;
    PreferenceManager.get.unlockedPaletteIndexes = {
      ...PreferenceManager.get.unlockedPaletteIndexes,
      palette.index,
    };
    return true;
  }
}
