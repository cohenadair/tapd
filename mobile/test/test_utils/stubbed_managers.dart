import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/email_manager.dart';
import 'package:adair_flutter_lib/managers/permissions_manager.dart';
import 'package:adair_flutter_lib/wrappers/crashlytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/device_info_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/in_app_review_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/io_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/permission_handler_wrapper.dart';
import 'package:adair_flutter_lib/managers/properties_manager.dart' as lib;
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/connection_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/orientation_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/properties_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/managers/rewarded_ad_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/wrappers/audio_pool_wrapper.dart';
import 'package:mobile/wrappers/banner_ad_wrapper.dart';
import 'package:mobile/wrappers/confetti_wrapper.dart';
import 'package:mobile/wrappers/app_lifecycle_wrapper.dart';
import 'package:mobile/wrappers/audio_session_wrapper.dart';
import 'package:mobile/wrappers/fgbg_wrapper.dart';
import 'package:mobile/wrappers/flame_audio_wrapper.dart';
import 'package:mobile/wrappers/flame_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/package_info_wrapper.dart';
import 'package:mobile/wrappers/platform_dispatcher_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/purchases_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/share_wrapper.dart';
import 'package:mobile/wrappers/rewarded_ad_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../mocks/mocks.mocks.dart';

class StubbedManagers {
  late final MockAdairFlutterLibAppConfig appConfig;
  late final MockAppReviewManager appReviewManager;
  late final MockContactInfoManager contactInfoManager;
  late final MockEmailManager emailManager;
  late final MockLibPropertiesManager libPropertiesManager;

  late final MockTimeManager timeManager;

  late final MockAudioManager audioManager;
  late final MockCoinsManager coinsManager;
  late final MockDailyRewardManager dailyRewardManager;
  late final MockNotificationManager notificationManager;
  late final MockOrientationManager orientationManager;
  late final MockPreferenceManager preferenceManager;
  late final MockPropertiesManager propertiesManager;
  late final MockPurchasesManager purchasesManager;
  late final MockStatsManager statsManager;

  late final MockAnalyticsWrapper analyticsWrapper;
  late final MockAppLifecycleWrapper appLifecycleWrapper;
  late final MockAudioPoolWrapper audioPoolWrapper;
  late final MockAudioSessionWrapper audioSessionWrapper;
  late final MockBannerAdWrapper bannerAdWrapper;
  late final MockCrashlyticsWrapper crashlyticsWrapper;
  late final MockDeviceInfoWrapper deviceInfoWrapper;
  late final MockFgbgWrapper fgbgWrapper;
  late final MockFlameWrapper flameWrapper;
  late final MockFlameAudioWrapper flameAudioWrapper;
  late final MockInAppReviewWrapper inAppReviewWrapper;
  late final MockConnectionWrapper connectionWrapper;
  late final MockConfettiWrapper confettiWrapper;
  late final MockPackageInfoWrapper packageInfoWrapper;
  late final MockIoWrapper ioWrapper;
  late final MockShareWrapper shareWrapper;
  late final MockPlatformDispatcherWrapper platformDispatcherWrapper;
  late final MockAccessibilityFeatures accessibilityFeatures;
  late final MockPurchasesWrapper purchasesWrapper;
  late final MockRewardedAdWrapper rewardedAdWrapper;
  late final MockPermissionHandlerWrapper permissionHandlerWrapper;
  late final MockPermissionsManager permissionsManager;
  late final MockUrlLauncherWrapper urlLauncherWrapper;

  StubbedManagers() {
    appConfig = MockAdairFlutterLibAppConfig();
    when(appConfig.appName).thenReturn("Tapd");
    when(appConfig.appStoreId).thenReturn("123456789");
    when(appConfig.logPrefix).thenReturn("Tapd");
    when(appConfig.themeMode).thenReturn(() => ThemeMode.dark);
    AdairFlutterLibAppConfig.set(appConfig);

    appReviewManager = MockAppReviewManager();
    when(appReviewManager.onQualifyingEventOccurred(skip: anyNamed("skip")))
        .thenAnswer((_) => Future.value());
    AppReviewManager.set(appReviewManager);

    contactInfoManager = MockContactInfoManager();
    when(contactInfoManager.name).thenReturn(null);
    when(contactInfoManager.email).thenReturn(null);
    ContactInfoManager.set(contactInfoManager);

    emailManager = MockEmailManager();
    EmailManager.set(emailManager);

    libPropertiesManager = MockLibPropertiesManager();
    lib.PropertiesManager.set(libPropertiesManager);

    timeManager = MockTimeManager();
    when(timeManager.currentTimestamp).thenReturn(0);
    TimeManager.set(timeManager);

    coinsManager = MockCoinsManager();
    when(coinsManager.stream).thenAnswer((_) => const Stream.empty());
    when(coinsManager.balance).thenReturn(0);
    when(coinsManager.withBonus(any)).thenAnswer(
        (invocation) => invocation.positionalArguments.first as int);
    when(coinsManager.isUnlocked(any)).thenReturn(true);
    when(coinsManager.canUnlockAny(any)).thenReturn(false);
    CoinsManager.set(coinsManager);

    dailyRewardManager = MockDailyRewardManager();
    when(dailyRewardManager.stream).thenAnswer((_) => const Stream.empty());
    when(dailyRewardManager.isAvailable).thenReturn(false);
    when(dailyRewardManager.streakDay).thenReturn(1);
    when(dailyRewardManager.nextStreakDay).thenReturn(2);
    when(dailyRewardManager.nextIntervalRewardTimestamp).thenReturn(null);
    when(dailyRewardManager.coinsForStreakDay(any)).thenAnswer(
        (invocation) => (invocation.positionalArguments.first as int) * 10);
    DailyRewardManager.set(dailyRewardManager);

    notificationManager = MockNotificationManager();
    NotificationManager.set(notificationManager);

    audioManager = MockAudioManager();
    when(audioManager.onButtonPressed(any)).thenAnswer(
        (invocation) => invocation.positionalArguments.first ?? () {});
    AudioManager.set(audioManager);

    orientationManager = MockOrientationManager();
    when(orientationManager.stream).thenAnswer((_) => const Stream.empty());
    OrientationManager.set(orientationManager);

    preferenceManager = MockPreferenceManager();
    when(preferenceManager.init()).thenAnswer((_) => Future.value());
    when(preferenceManager.stream).thenAnswer((_) => const Stream.empty());
    when(preferenceManager.isDailyRewardRemindersOn).thenReturn(false);
    when(preferenceManager.colorIndex).thenReturn(null);
    when(preferenceManager.fixedColorIndex).thenReturn(null);
    when(preferenceManager.rewardIntervalMinutes).thenReturn(null);
    when(preferenceManager.scoreMultiplier).thenReturn(1);
    when(preferenceManager.dailyRewardTimestamp).thenReturn(null);
    when(preferenceManager.targetPalette).thenReturn(TargetPalette.standard);
    when(preferenceManager.targetColors)
        .thenReturn(TargetPalette.standard.colors!);
    when(preferenceManager.customColors).thenReturn(null);
    when(preferenceManager.colorsFor(any)).thenAnswer((invocation) =>
        (invocation.positionalArguments.first as TargetPalette).colors ??
        TargetPalette.standard.colors!);
    when(preferenceManager.targetType).thenReturn(TargetType.colors);
    when(preferenceManager.targetSkin)
        .thenReturn(PaletteSkin(TargetPalette.standard.colors!));
    PreferenceManager.set(preferenceManager);

    propertiesManager = MockPropertiesManager();
    when(propertiesManager.init()).thenAnswer((_) => Future.value());
    when(propertiesManager.adRewardedUnitIdAndroid)
        .thenReturn("rewarded-id-android");
    when(propertiesManager.adRewardedUnitIdIos).thenReturn("rewarded-id-ios");
    PropertiesManager.set(propertiesManager);

    purchasesManager = MockPurchasesManager();
    when(purchasesManager.init()).thenAnswer((_) => Future.value());
    when(purchasesManager.stream).thenAnswer((_) => const Stream.empty());
    when(purchasesManager.hasRemovedAds).thenReturn(false);
    when(purchasesManager.removeAdsPackage()).thenAnswer((_) => Future.value());
    PurchasesManager.set(purchasesManager);

    statsManager = MockStatsManager();
    StatsManager.set(statsManager);

    appLifecycleWrapper = MockAppLifecycleWrapper();
    when(appLifecycleWrapper.listen(onResume: anyNamed("onResume")))
        .thenReturn(MockAppLifecycleListener());
    AppLifecycleWrapper.set(appLifecycleWrapper);

    audioSessionWrapper = MockAudioSessionWrapper();
    when(audioSessionWrapper.activate()).thenAnswer((_) => Future.value());
    AudioSessionWrapper.set(audioSessionWrapper);

    fgbgWrapper = MockFgbgWrapper();
    when(fgbgWrapper.stream).thenAnswer((_) => const Stream.empty());
    FgbgWrapper.set(fgbgWrapper);

    flameWrapper = MockFlameWrapper();
    FlameWrapper.set(flameWrapper);

    flameAudioWrapper = MockFlameAudioWrapper();
    FlameAudioWrapper.set(flameAudioWrapper);

    analyticsWrapper = MockAnalyticsWrapper();
    AnalyticsWrapper.set(analyticsWrapper);

    audioPoolWrapper = MockAudioPoolWrapper();
    AudioPoolWrapper.set(audioPoolWrapper);

    bannerAdWrapper = MockBannerAdWrapper();
    BannerAdWrapper.set(bannerAdWrapper);
    when(bannerAdWrapper.hidesBanner).thenReturn(false);

    crashlyticsWrapper = MockCrashlyticsWrapper();
    CrashlyticsWrapper.set(crashlyticsWrapper);

    deviceInfoWrapper = MockDeviceInfoWrapper();
    DeviceInfoWrapper.set(deviceInfoWrapper);

    inAppReviewWrapper = MockInAppReviewWrapper();
    InAppReviewWrapper.set(inAppReviewWrapper);

    connectionWrapper = MockConnectionWrapper();
    ConnectionWrapper.set(connectionWrapper);

    confettiWrapper = MockConfettiWrapper();
    ConfettiWrapper.set(confettiWrapper);

    packageInfoWrapper = MockPackageInfoWrapper();
    when(packageInfoWrapper.fromPlatform()).thenAnswer(
      (_) => Future.value(
        PackageInfo(
          buildNumber: "5",
          appName: "Test",
          version: "2.7.0",
          packageName: "test.com",
        ),
      ),
    );
    PackageInfoWrapper.set(packageInfoWrapper);

    ioWrapper = MockIoWrapper();
    when(ioWrapper.isIOS).thenReturn(false);
    IoWrapper.set(ioWrapper);

    shareWrapper = MockShareWrapper();
    ShareWrapper.set(shareWrapper);

    platformDispatcherWrapper = MockPlatformDispatcherWrapper();
    accessibilityFeatures = MockAccessibilityFeatures();
    when(accessibilityFeatures.reduceMotion).thenReturn(false);
    when(accessibilityFeatures.disableAnimations).thenReturn(false);
    when(platformDispatcherWrapper.accessibilityFeatures)
        .thenReturn(accessibilityFeatures);
    PlatformDispatcherWrapper.set(platformDispatcherWrapper);

    purchasesWrapper = MockPurchasesWrapper();
    PurchasesWrapper.set(purchasesWrapper);

    urlLauncherWrapper = MockUrlLauncherWrapper();
    UrlLauncherWrapper.set(urlLauncherWrapper);

    rewardedAdWrapper = MockRewardedAdWrapper();
    when(rewardedAdWrapper.load(
      adUnitId: anyNamed("adUnitId"),
      request: anyNamed("request"),
      rewardedAdLoadCallback: anyNamed("rewardedAdLoadCallback"),
    )).thenAnswer((_) => Future.value());
    RewardedAdWrapper.set(rewardedAdWrapper);

    permissionHandlerWrapper = MockPermissionHandlerWrapper();
    when(permissionHandlerWrapper.isNotificationDenied)
        .thenAnswer((_) => Future.value(true));
    PermissionHandlerWrapper.set(permissionHandlerWrapper);

    permissionsManager = MockPermissionsManager();
    when(permissionsManager.requestNotification())
        .thenAnswer((_) => Future.value(true));
    PermissionsManager.set(permissionsManager);

    // A real manager, since it only passes calls on to mocked wrappers.
    RewardedAdManager.reset();
  }
}
