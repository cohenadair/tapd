import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/wrappers/local_notifications_wrapper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/wrappers/platform_wrapper.dart';
import 'package:timezone/timezone.dart';

import '../log.dart';

/// Reminds players, with local notifications, when their next daily reward
/// is ready, if they've turned reminders on.
class NotificationManager {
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

  late final FlutterLocalNotificationsPlugin _plugin;
  var _isInitialized = false;

  Future<void> init() async {
    _plugin = LocalNotificationsWrapper.get.newInstance();
    try {
      await _plugin.initialize(
        const InitializationSettings(
          iOS: DarwinInitializationSettings(
            // Permission is requested when reminders are turned on.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          android: AndroidInitializationSettings("ic_notification"),
        ),
      );
      _isInitialized = true;
    } on PlatformException catch (e, stackTrace) {
      // Reminders are non-essential, so this shouldn't stop the game from
      // starting.
      _log.e(stackTrace, "Error initializing notifications: $e");
    }
  }

  /// Turns daily reward reminders on or off. Turning them on asks for
  /// permission to send notifications, and leaves them off if it isn't
  /// granted.
  Future<void> setDailyRewardRemindersOn(bool isOn, Strings strings) async {
    PreferenceManager.get.isDailyRewardRemindersOn =
        isOn && await _requestPermission();
    await updateDailyRewardReminder(strings);
  }

  /// Schedules a reminder for when tomorrow's daily reward is ready, if
  /// reminders are on and today's reward is claimed. Otherwise, cancels it.
  Future<void> updateDailyRewardReminder(Strings strings) async {
    if (!_isInitialized) {
      return;
    }

    var rewards = DailyRewardManager.get;
    if (PreferenceManager.get.isDailyRewardRemindersOn != true ||
        rewards.isAvailable) {
      return _plugin.cancel(_idDailyReward);
    }

    try {
      await _plugin.zonedSchedule(
        _idDailyReward,
        strings.notificationDailyRewardTitle,
        strings.notificationDailyRewardBody(
            rewards.coinsForStreakDay(rewards.nextStreakDay)),
        _dailyRewardReminderTime(),
        NotificationDetails(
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
      _log.e(stackTrace, "Error scheduling daily reward reminder: $e");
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

  Future<bool> _requestPermission() async {
    if (!_isInitialized) {
      return false;
    }

    bool? isGranted;
    if (PlatformWrapper.get.isAndroid) {
      isGranted = await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } else {
      isGranted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, sound: true);
    }
    return isGranted ?? false;
  }
}
