import 'dart:math';

import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/preference_manager.dart';

/// A coin reward players can claim once a day. Claiming on consecutive days
/// builds a streak, which grows the reward up to [maxStreakDay]; missing a
/// day starts the streak over.
class DailyRewardManager {
  static var _instance = DailyRewardManager._();

  static DailyRewardManager get get => _instance;

  @visibleForTesting
  static void set(DailyRewardManager manager) => _instance = manager;

  @visibleForTesting
  static void suicide() => _instance = DailyRewardManager._();

  DailyRewardManager._();

  /// The coins earned per day of the streak.
  static const coinsPerStreakDay = 10;

  /// The streak day at which the reward stops growing.
  static const maxStreakDay = 7;

  /// Emits whenever a reward is claimed.
  Stream<String> get stream => PreferenceManager.get.stream
      .where((key) => key == PreferenceManager.keyDailyRewardStreak);

  /// True if today's reward hasn't been claimed.
  bool get isAvailable => PreferenceManager.get.dailyRewardDay != _today;

  /// The streak day of today's reward, whether or not it's been claimed.
  int get streakDay {
    var lastDay = PreferenceManager.get.dailyRewardDay;
    var lastStreak = PreferenceManager.get.dailyRewardStreak;
    if (lastDay == _today) {
      return lastStreak;
    }
    if (lastDay == _today - 1) {
      return min(lastStreak + 1, maxStreakDay);
    }
    return 1;
  }

  /// The streak day of tomorrow's reward, if today's is claimed.
  int get nextStreakDay => min(streakDay + 1, maxStreakDay);

  /// The coins for the reward on [day] of the streak, including the
  /// "Remove Ads" bonus.
  int coinsForStreakDay(int day) =>
      CoinsManager.get.withBonus(day * coinsPerStreakDay);

  /// Claims today's reward, multiplied by [multiplier], such as after the
  /// player watched an ad to double it. Returns the coins earned, which is 0
  /// if today's reward was already claimed.
  int claim({int multiplier = 1}) {
    if (!isAvailable) {
      return 0;
    }

    var day = streakDay;
    var coins = coinsForStreakDay(day) * multiplier;
    CoinsManager.get.earn(coins);
    PreferenceManager.get.dailyRewardDay = _today;
    PreferenceManager.get.dailyRewardStreak = day;
    return coins;
  }

  /// Today's date in the player's time zone, as days since the Unix epoch.
  int get _today {
    var now = TimeManager.get.currentDateTime;
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }
}
