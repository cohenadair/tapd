import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mockito/mockito.dart';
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

  test("Reward is available if never claimed", () {
    expect(DailyRewardManager.get.isAvailable, true);
    expect(DailyRewardManager.get.streakDay, 1);
  });

  test("Reward isn't available if claimed today", () {
    stubLastClaim(today, 3);
    expect(DailyRewardManager.get.isAvailable, false);
    expect(DailyRewardManager.get.streakDay, 3);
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

  test("coinsForStreakDay includes the bonus", () {
    when(managers.coinsManager.withBonus(30)).thenReturn(60);
    expect(DailyRewardManager.get.coinsForStreakDay(3), 60);
  });

  test("claim does nothing if already claimed today", () {
    stubLastClaim(today, 3);
    expect(DailyRewardManager.get.claim(), 0);
    verifyNever(managers.coinsManager.earn(any));
    verifyNever(managers.preferenceManager.dailyRewardDay = any);
  });

  test("claim earns coins and saves the streak", () {
    stubLastClaim(today - 1, 2);
    expect(DailyRewardManager.get.claim(multiplier: 2), 60);
    verify(managers.coinsManager.earn(60)).called(1);
    verify(managers.preferenceManager.dailyRewardDay = today).called(1);
    verify(managers.preferenceManager.dailyRewardStreak = 3).called(1);
  });

  test("stream only emits claims", () async {
    when(managers.preferenceManager.stream).thenAnswer(
        (_) => Stream.fromIterable(["coins", "daily_reward_streak"]));
    expect(
        await DailyRewardManager.get.stream.toList(), ["daily_reward_streak"]);
  });
}
