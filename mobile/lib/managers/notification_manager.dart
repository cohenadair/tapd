import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/managers/notification_manager_base.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:timezone/timezone.dart';

/// Reminds players, with local notifications, when their next daily reward
/// is ready, if they've turned reminders on.
class NotificationManager extends NotificationManagerBase {
  static var _instance = NotificationManager._();

  static NotificationManager get get => _instance;

  @visibleForTesting
  static void set(NotificationManager manager) => _instance = manager;

  @visibleForTesting
  static void suicide() => _instance = NotificationManager._();

  NotificationManager._();

  static const _log = Log("NotificationManager");

  static const _idDailyReward = 0;
  static const _channelIdDailyReward = "daily_reward";

  /// Reminders are sent at the time of day the reward was claimed, but never
  /// before this hour, or after [_latestHour], so players aren't woken up.
  static const _earliestHour = 9;
  static const _latestHour = 21;

  /// Public so it can be awaited at startup.
  @override
  Future<void> init() => super.init();

  /// Turns daily reward reminders on or off. Turning them on asks for
  /// permission to send notifications, and leaves them off if it isn't
  /// granted. Returns whether reminders are now on.
  Future<bool> setDailyRewardRemindersOn(bool isOn, Strings strings) async {
    var isGranted =
        isOn && await requestPermissionIfNeeded(showPermissionPage: false);
    PreferenceManager.get.isDailyRewardRemindersOn = isGranted;
    await updateDailyRewardReminder(strings);
    return isGranted;
  }

  /// Schedules a reminder for when tomorrow's daily reward is ready, if
  /// reminders are on and today's reward is claimed. Otherwise, cancels it.
  Future<void> updateDailyRewardReminder(Strings strings) async {
    var rewards = DailyRewardManager.get;
    if (PreferenceManager.get.isDailyRewardRemindersOn != true ||
        rewards.isAvailable) {
      return _cancelDailyRewardReminder();
    }

    try {
      await zonedSchedule(
        id: _idDailyReward,
        title: strings.notificationDailyRewardTitle,
        body: strings.notificationDailyRewardBody(
            rewards.coinsForStreakDay(rewards.nextStreakDay)),
        scheduledDate: _dailyRewardReminderTime(),
        details: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelIdDailyReward,
            strings.notificationChannelDailyReward,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // Exact alarms need their own permission, and a reminder that's a
        // few minutes late is fine.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on PlatformException catch (e, stackTrace) {
      _log.e(
        e,
        reason: "Error scheduling daily reward reminder",
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _cancelDailyRewardReminder() async {
    try {
      await cancel(id: _idDailyReward);
    } on PlatformException catch (e, stackTrace) {
      _log.e(
        e,
        reason: "Error cancelling daily reward reminder",
        stackTrace: stackTrace,
      );
    }
  }

  /// Tomorrow, at the time it is now, kept between [_earliestHour] and
  /// [_latestHour]. If a developer's reward interval is set, exactly when the
  /// next reward is ready.
  TZDateTime _dailyRewardReminderTime() {
    var now = TimeManager.get.currentDateTime;
    var next = DailyRewardManager.get.nextIntervalRewardTimestamp;
    if (next != null) {
      return TZDateTime.fromMillisecondsSinceEpoch(now.location, next);
    }

    var hour = now.hour.clamp(_earliestHour, _latestHour);
    return TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + 1,
      hour,
      hour == now.hour ? now.minute : 0,
    );
  }
}
