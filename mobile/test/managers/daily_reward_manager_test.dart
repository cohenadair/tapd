import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart';

import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  // 2026-12-06, as days since the Unix epoch.
  const today = 20793;

  setUp(() {
    managers = StubbedManagers();
    when(managers.timeManager.currentDateTime)
        .thenReturn(TZDateTime.utc(2026, 12, 6, 15, 30));
    when(managers.preferenceManager.dailyRewardDay).thenReturn(null);
    when(managers.preferenceManager.dailyRewardStreak).thenReturn(0);
    DailyRewardManager.suicide();
  });

  void stubLastClaim(int day, int streak) {
    when(managers.preferenceManager.dailyRewardDay).thenReturn(day);
    when(managers.preferenceManager.dailyRewardStreak).thenReturn(streak);
  }

  void stubInterval({int? claimedMinutesAgo, int streak = 3}) {
    var now = DateTime.utc(2026, 12, 6, 15, 30).millisecondsSinceEpoch;
    when(managers.timeManager.currentTimestamp).thenReturn(now);
    when(managers.preferenceManager.rewardIntervalMinutes).thenReturn(10);
    when(managers.preferenceManager.dailyRewardStreak).thenReturn(streak);
    when(managers.preferenceManager.dailyRewardTimestamp).thenReturn(
        claimedMinutesAgo == null
            ? null
            : now - claimedMinutesAgo * Duration.millisecondsPerMinute);
  }

  test("Reward is available if never claimed", () {
    expect(DailyRewardManager.get.isAvailable, true);
    expect(DailyRewardManager.get.streakDay, 1);
  });

  test("Reward isn't available if claimed today", () {
    stubLastClaim(today, 3);
    expect(DailyRewardManager.get.isAvailable, false);
    expect(DailyRewardManager.get.streakDay, 3);
  });

  test("A claim dated in the future doesn't count as a new day", () {
    stubLastClaim(today + 1, 3);
    expect(DailyRewardManager.get.isAvailable, false);
    expect(DailyRewardManager.get.streakDay, 3);
    expect(DailyRewardManager.get.claim(), 0);
  });

  test("Streak grows when claimed yesterday", () {
    stubLastClaim(today - 1, 3);
    expect(DailyRewardManager.get.isAvailable, true);
    expect(DailyRewardManager.get.streakDay, 4);
  });

  test("Streak stops growing at the max day", () {
    stubLastClaim(today - 1, DailyRewardManager.maxStreakDay);
    expect(DailyRewardManager.get.streakDay, DailyRewardManager.maxStreakDay);
  });

  test("Streak starts over after a missed day", () {
    stubLastClaim(today - 2, 5);
    expect(DailyRewardManager.get.streakDay, 1);
  });

  test("nextStreakDay is the day after", () {
    stubLastClaim(today, 3);
    expect(DailyRewardManager.get.nextStreakDay, 4);
  });

  test("nextStreakDay stops at the max day", () {
    stubLastClaim(today, DailyRewardManager.maxStreakDay);
    expect(
        DailyRewardManager.get.nextStreakDay, DailyRewardManager.maxStreakDay);
  });

  test("coinsForStreakDay is multiplied if ads were removed", () {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(true);
    expect(DailyRewardManager.get.coinsForStreakDay(3), 150);
  });

  test("coinsForStreakDay isn't multiplied with ads", () {
    when(managers.purchasesManager.hasRemovedAds).thenReturn(false);
    expect(DailyRewardManager.get.coinsForStreakDay(3), 30);
  });

  test("claim does nothing if already claimed today", () {
    stubLastClaim(today, 3);
    expect(DailyRewardManager.get.claim(), 0);
    verifyNever(managers.coinsManager.earn(any));
    verifyNever(managers.preferenceManager.dailyRewardDay = any);
  });

  test("claim earns coins and saves the streak", () {
    stubLastClaim(today - 1, 2);
    when(managers.purchasesManager.hasRemovedAds).thenReturn(false);
    when(managers.timeManager.currentTimestamp).thenReturn(1000);
    expect(DailyRewardManager.get.claim(multiplier: 2), 60);
    verify(managers.coinsManager.earn(60)).called(1);
    verify(managers.preferenceManager.dailyRewardDay = today).called(1);
    verify(managers.preferenceManager.dailyRewardStreak = 3).called(1);
    verify(managers.preferenceManager.dailyRewardTimestamp = 1000).called(1);
    verify(managers.analyticsWrapper.logEvent(
      name: "daily_reward_claimed",
      parameters: {"streak_day": 3, "multiplier": 2},
    )).called(1);
  });

  test("stream only emits claims", () async {
    when(managers.preferenceManager.stream).thenAnswer(
        (_) => Stream.fromIterable(["coins", "daily_reward_timestamp"]));
    expect(await DailyRewardManager.get.stream.toList(),
        ["daily_reward_timestamp"]);
  });

  test("Interval reward is available if never claimed", () {
    stubInterval();
    expect(DailyRewardManager.get.isAvailable, true);
    expect(DailyRewardManager.get.streakDay, 1);
    expect(DailyRewardManager.get.nextIntervalRewardTimestamp, isNull);
  });

  test("Interval reward isn't available before the interval passes", () {
    stubInterval(claimedMinutesAgo: 9);
    expect(DailyRewardManager.get.isAvailable, false);
    expect(DailyRewardManager.get.streakDay, 3);
  });

  test("Interval streak grows after one interval", () {
    stubInterval(claimedMinutesAgo: 10);
    expect(DailyRewardManager.get.isAvailable, true);
    expect(DailyRewardManager.get.streakDay, 4);
  });

  test("Interval streak starts over after a missed interval", () {
    stubInterval(claimedMinutesAgo: 20);
    expect(DailyRewardManager.get.streakDay, 1);
  });

  test("Next interval reward is one interval after the claim", () {
    stubInterval(claimedMinutesAgo: 4);
    expect(
      DailyRewardManager.get.nextIntervalRewardTimestamp,
      DateTime.utc(2026, 12, 6, 15, 36).millisecondsSinceEpoch,
    );
  });

  test("There's no next interval timestamp for daily rewards", () {
    expect(DailyRewardManager.get.nextIntervalRewardTimestamp, isNull);
  });

  test("stream emits once per claim when the streak stays the same", () async {
    SharedPreferences.setMockInitialValues({
      "daily_reward_day": today - 1,
      "daily_reward_streak": DailyRewardManager.maxStreakDay,
      "daily_reward_timestamp": 1000,
    });
    PreferenceManager.suicide();
    await PreferenceManager.get.init();
    when(managers.purchasesManager.hasRemovedAds).thenReturn(false);
    when(managers.timeManager.currentTimestamp).thenReturn(2000);

    var events = 0;
    var sub = DailyRewardManager.get.stream.listen((_) => events++);
    expect(DailyRewardManager.get.claim(), greaterThan(0));
    await Future.delayed(Duration.zero);

    expect(events, 1);
    expect(DailyRewardManager.get.isAvailable, isFalse);
    expect(DailyRewardManager.get.streakDay, DailyRewardManager.maxStreakDay);
    await sub.cancel();
  });
}
