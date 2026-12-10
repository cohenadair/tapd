import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/unlockable.dart';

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

  /// Emits whenever [balance] or what's unlocked changes.
  /// Filtered once, so rebuilding a listener doesn't resubscribe it.
  late final Stream<String> stream = PreferenceManager.get.stream.where((key) =>
      key == PreferenceManager.keyCoins ||
      key == PreferenceManager.keyUnlockedPalettes ||
      key == PreferenceManager.keyUnlockedTargetTypes);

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

  /// Empties the balance, locks everything bought with coins, and goes back to
  /// the standard targets, since the selected ones may now be locked.
  void reset() {
    var prefs = PreferenceManager.get;
    prefs.coins = 0;
    prefs.setUnlockedIndexes(PreferenceManager.keyUnlockedPalettes, {});
    prefs.setUnlockedIndexes(PreferenceManager.keyUnlockedTargetTypes, {});
    prefs.resetTargetAppearance();
  }

  bool isUnlocked(Unlockable item) =>
      item.isFree ||
      PreferenceManager.get
          .unlockedIndexes(item.unlockedKey)
          .contains(item.index);

  bool canAfford(Unlockable item) => balance >= item.price;

  /// True if any of [items] is still locked and the player can afford it.
  bool canUnlockAny(Iterable<Unlockable> items) =>
      items.any((item) => !isUnlocked(item) && canAfford(item));

  /// Spends [Unlockable.price] coins to unlock [item]. Returns true if [item]
  /// is unlocked afterwards, and false if the player can't afford it.
  bool unlock(Unlockable item) {
    if (isUnlocked(item)) {
      return true;
    }
    if (!canAfford(item)) {
      return false;
    }

    var prefs = PreferenceManager.get;
    prefs.coins = balance - item.price;
    prefs.setUnlockedIndexes(item.unlockedKey, {
      ...prefs.unlockedIndexes(item.unlockedKey),
      item.index,
    });
    return true;
  }
}
