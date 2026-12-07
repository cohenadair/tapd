import 'package:adair_flutter_lib/wrappers/local_notifications_wrapper.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mockito/mockito.dart';
import 'package:timezone/timezone.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';
import '../test_utils/test_utils.dart';

void main() {
  late StubbedManagers managers;
  late MockLocalNotificationsWrapper wrapper;
  late MockFlutterLocalNotificationsPlugin plugin;
  late MockIOSFlutterLocalNotificationsPlugin iosPlugin;
  late MockAndroidFlutterLocalNotificationsPlugin androidPlugin;

  setUp(() async {
    managers = StubbedManagers();

    plugin = MockFlutterLocalNotificationsPlugin();
    when(plugin.initialize(any)).thenAnswer((_) => Future.value(true));
    when(plugin.cancel(any)).thenAnswer((_) => Future.value());
    when(plugin.zonedSchedule(
      any,
      any,
      any,
      any,
      any,
      androidScheduleMode: anyNamed("androidScheduleMode"),
    )).thenAnswer((_) => Future.value());

    iosPlugin = MockIOSFlutterLocalNotificationsPlugin();
    when(iosPlugin.requestPermissions(
      alert: anyNamed("alert"),
      sound: anyNamed("sound"),
    )).thenAnswer((_) => Future.value(true));

    androidPlugin = MockAndroidFlutterLocalNotificationsPlugin();
    when(androidPlugin.requestNotificationsPermission())
        .thenAnswer((_) => Future.value(true));
    // Mockito can't tell calls apart by their type argument, so one stub
    // answers for both platforms.
    when(plugin.resolvePlatformSpecificImplementation()).thenAnswer(
        (invocation) => invocation.typeArguments.single ==
                IOSFlutterLocalNotificationsPlugin
            ? iosPlugin
            : androidPlugin);

    wrapper = MockLocalNotificationsWrapper();
    when(wrapper.newInstance()).thenReturn(plugin);
    LocalNotificationsWrapper.set(wrapper);

    when(managers.platformWrapper.isAndroid).thenReturn(false);
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(true);
    when(managers.dailyRewardManager.isAvailable).thenReturn(false);
    when(managers.dailyRewardManager.nextStreakDay).thenReturn(3);
    when(managers.timeManager.currentDateTime)
        .thenReturn(TZDateTime(UTC, 2026, 12, 6, 15, 30));

    NotificationManager.suicide();
    await NotificationManager.get.init();
  });

  Future<Strings> strings(WidgetTester tester) async =>
      Strings.of(await pumpContext(tester, (_) => const SizedBox()));

  TZDateTime verifyScheduled() {
    var result = verify(plugin.zonedSchedule(
      0,
      "Your daily reward is ready!",
      "Claim +30 coins and keep your streak going.",
      captureAny,
      any,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    ));
    result.called(1);
    return result.captured.single as TZDateTime;
  }

  testWidgets("Reminder is tomorrow at the time it was claimed",
      (tester) async {
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    expect(verifyScheduled(), TZDateTime(UTC, 2026, 12, 7, 15, 30));
  });

  testWidgets("Reminder follows a developer's reward interval", (tester) async {
    when(managers.dailyRewardManager.nextIntervalRewardTimestamp).thenReturn(
        TZDateTime(UTC, 2026, 12, 6, 23, 40).millisecondsSinceEpoch);
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    expect(verifyScheduled(), TZDateTime(UTC, 2026, 12, 6, 23, 40));
  });

  testWidgets("Reminder isn't sent early in the morning", (tester) async {
    when(managers.timeManager.currentDateTime)
        .thenReturn(TZDateTime(UTC, 2026, 12, 6, 2, 15));
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    expect(verifyScheduled(), TZDateTime(UTC, 2026, 12, 7, 9));
  });

  testWidgets("Reminder isn't sent late at night", (tester) async {
    when(managers.timeManager.currentDateTime)
        .thenReturn(TZDateTime(UTC, 2026, 12, 31, 23, 45));
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    expect(verifyScheduled(), TZDateTime(UTC, 2027, 1, 1, 21));
  });

  testWidgets("Reminder is cancelled if reminders are off", (tester) async {
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(false);
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    verify(plugin.cancel(0)).called(1);
    verifyNever(plugin.zonedSchedule(any, any, any, any, any,
        androidScheduleMode: anyNamed("androidScheduleMode")));
  });

  testWidgets("Reminder is cancelled if today's reward isn't claimed",
      (tester) async {
    when(managers.dailyRewardManager.isAvailable).thenReturn(true);
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    verify(plugin.cancel(0)).called(1);
  });

  testWidgets("Scheduling errors are caught", (tester) async {
    when(plugin.zonedSchedule(any, any, any, any, any,
            androidScheduleMode: anyNamed("androidScheduleMode")))
        .thenThrow(PlatformException(code: "error"));
    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    expect(tester.takeException(), isNull);
  });

  testWidgets("Nothing is scheduled if initializing fails", (tester) async {
    when(plugin.initialize(any)).thenThrow(PlatformException(code: "error"));
    NotificationManager.suicide();
    await NotificationManager.get.init();

    await NotificationManager.get
        .updateDailyRewardReminder(await strings(tester));
    verifyNever(plugin.cancel(any));
    verifyNever(plugin.zonedSchedule(any, any, any, any, any,
        androidScheduleMode: anyNamed("androidScheduleMode")));
  });

  testWidgets("Turning reminders on asks for permission on iOS",
      (tester) async {
    await NotificationManager.get
        .setDailyRewardRemindersOn(true, await strings(tester));
    verify(iosPlugin.requestPermissions(alert: true, sound: true)).called(1);
    verify(managers.preferenceManager.isDailyRewardRemindersOn = true)
        .called(1);
    verifyScheduled();
  });

  testWidgets("Turning reminders on asks for permission on Android",
      (tester) async {
    when(managers.platformWrapper.isAndroid).thenReturn(true);
    await NotificationManager.get
        .setDailyRewardRemindersOn(true, await strings(tester));
    verify(androidPlugin.requestNotificationsPermission()).called(1);
    verify(managers.preferenceManager.isDailyRewardRemindersOn = true)
        .called(1);
  });

  testWidgets("Reminders stay off if permission is denied", (tester) async {
    when(iosPlugin.requestPermissions(
      alert: anyNamed("alert"),
      sound: anyNamed("sound"),
    )).thenAnswer((_) => Future.value(false));
    await NotificationManager.get
        .setDailyRewardRemindersOn(true, await strings(tester));
    verify(managers.preferenceManager.isDailyRewardRemindersOn = false)
        .called(1);
  });

  testWidgets("Turning reminders off doesn't ask for permission",
      (tester) async {
    when(managers.preferenceManager.isDailyRewardRemindersOn).thenReturn(false);
    await NotificationManager.get
        .setDailyRewardRemindersOn(false, await strings(tester));
    verifyNever(iosPlugin.requestPermissions(
      alert: anyNamed("alert"),
      sound: anyNamed("sound"),
    ));
    verify(managers.preferenceManager.isDailyRewardRemindersOn = false)
        .called(1);
    verify(plugin.cancel(0)).called(1);
  });
}
