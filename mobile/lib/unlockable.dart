/// Something players unlock with coins, such as a palette or a type of
/// target. Values that are free never need unlocking.
mixin Unlockable on Enum {
  /// The number of coins needed to unlock this; 0 if it's free.
  int get price;

  /// The preference key that stores the indexes of the unlocked values of
  /// this enum.
  String get unlockedKey;

  bool get isFree => price == 0;
}
