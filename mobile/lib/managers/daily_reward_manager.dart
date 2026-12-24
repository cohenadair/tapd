import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'dart:math';

import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';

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

  /// Multiplies the reward for players who watch an ad. Players who purchased
  /// "Remove Ads" get it without watching one.
  static const bonusMultiplier = 5;

  /// The streak day at which the reward stops growing.
  static const maxStreakDay = 7;

  /// Emits whenever a reward is claimed, or how often there's one changes.
  /// Uses the claim's timestamp because the streak can stay the same, such as
  /// at [maxStreakDay], and unchanged preferences don't notify.
  /// Filtered once, so rebuilding a listener doesn't resubscribe it.
  late final Stream<String> stream = PreferenceManager.get.stream.where((key) =>
      key == PreferenceManager.keyDailyRewardTimestamp ||
      key == PreferenceManager.keyRewardIntervalMinutes);

  /// True if today's reward hasn't been claimed.
  /// A date before the last claim, such as after changing time zones or the
  /// device's clock, doesn't count as a new day.
  bool get isAvailable => (_periodsSinceClaim ?? 1) > 0;

  /// When the next reward is ready, if a developer's interval is set and a
  /// reward has been claimed; otherwise null.
  int? get nextIntervalRewardTimestamp {
    var interval = _intervalMilliseconds;
    var claimed = PreferenceManager.get.dailyRewardTimestamp;
    return interval == null || claimed == null ? null : claimed + interval;
  }

  /// The streak day of today's reward, whether or not it's been claimed.
  int get streakDay {
    var periods = _periodsSinceClaim;
    var lastStreak = PreferenceManager.get.dailyRewardStreak;
    if (periods != null && periods <= 0) {
      return lastStreak;
    }
    if (periods == 1) {
      return min(lastStreak + 1, maxStreakDay);
    }
    return 1;
  }

  /// The streak day of tomorrow's reward, if today's is claimed.
  int get nextStreakDay => min(streakDay + 1, maxStreakDay);

  /// The coins for the reward on [day] of the streak, including the
  /// "Remove Ads" bonus.
  int coinsForStreakDay(int day) =>
      day *
      coinsPerStreakDay *
      (PurchasesManager.get.hasRemovedAds ? bonusMultiplier : 1);

  /// Claims today's reward, multiplied by [multiplier], such as after the
  /// player watched an ad. Returns the coins earned, which is 0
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
    // Last, because it notifies [stream].
    PreferenceManager.get.dailyRewardTimestamp =
        TimeManager.get.currentTimestamp;
    AnalyticsWrapper.get.logEvent(
      name: "daily_reward_claimed",
      parameters: {"streak_day": day, "multiplier": multiplier},
    );
    return coins;
  }

  /// The whole days since the reward was last claimed, or whole intervals if
  /// a developer's interval is set; null if it hasn't been claimed.
  int? get _periodsSinceClaim {
    var interval = _intervalMilliseconds;
    if (interval == null) {
      var lastDay = PreferenceManager.get.dailyRewardDay;
      return lastDay == null ? null : _today - lastDay;
    }

    var claimed = PreferenceManager.get.dailyRewardTimestamp;
    return claimed == null
        ? null
        : (TimeManager.get.currentTimestamp - claimed) ~/ interval;
  }

  int? get _intervalMilliseconds {
    var minutes = PreferenceManager.get.rewardIntervalMinutes;
    return minutes == null ? null : minutes * Duration.millisecondsPerMinute;
  }

  /// Today's date in the player's time zone, as days since the Unix epoch.
  int get _today {
    var now = TimeManager.get.currentDateTime;
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }
}
