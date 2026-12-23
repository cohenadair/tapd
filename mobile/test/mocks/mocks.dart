import 'dart:ui';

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
import 'package:adair_flutter_lib/wrappers/local_notifications_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/url_launcher_wrapper.dart';
import 'package:confetti/confetti.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:mobile/components/target.dart';
import 'package:mobile/components/target_board.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/orientation_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/properties_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/target_skin.dart';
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
import 'package:mockito/annotations.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

@GenerateMocks([ShareWrapper])
@GenerateMocks([AccessibilityFeatures])
@GenerateMocks([AdairFlutterLibAppConfig])
@GenerateMocks([AnalyticsWrapper])
@GenerateMocks([AndroidBuildVersion])
@GenerateMocks([AndroidDeviceInfo])
@GenerateMocks([AppReviewManager])
@GenerateMocks([AudioCache])
@GenerateMocks([AudioManager])
@GenerateMocks([AudioPlayer])
@GenerateMocks([AppLifecycleListener])
@GenerateMocks([AppLifecycleWrapper])
@GenerateMocks([AudioPool])
@GenerateMocks([AudioSessionWrapper])
@GenerateMocks([AudioPoolWrapper])
@GenerateMocks([BannerAd])
@GenerateMocks([BannerAdWrapper])
@GenerateMocks([Canvas])
@GenerateMocks([CoinsManager])
@GenerateMocks([CrashlyticsWrapper])
@GenerateMocks([DailyRewardManager])
@GenerateMocks([TapdGame])
@GenerateMocks([TapdWorld])
@GenerateMocks([], customMocks: [MockSpec<ComponentsNotifier>()])
@GenerateMocks([ConnectionWrapper])
@GenerateMocks([ConfettiController])
@GenerateMocks([ConfettiWrapper])
@GenerateMocks([CustomerInfo])
@GenerateMocks([DeviceInfoWrapper])
@GenerateMocks([ContactInfoManager])
@GenerateMocks([EmailManager])
@GenerateMocks([EntitlementInfo])
@GenerateMocks([FgbgWrapper])
@GenerateMocks([FlameWrapper])
@GenerateMocks([FlameAudioWrapper])
@GenerateMocks([FlutterLocalNotificationsPlugin])
@GenerateMocks([FlutterView])
@GenerateMocks([InAppReviewWrapper])
@GenerateMocks([LocalNotificationsWrapper])
@GenerateMocks([NotificationManager])
@GenerateMocks([Offering])
@GenerateMocks([Offerings])
@GenerateMocks([OrientationManager])
@GenerateMocks([Package])
@GenerateMocks([PackageInfoWrapper])
@GenerateMocks([PlatformDispatcher])
@GenerateMocks([PlatformDispatcherWrapper])
@GenerateMocks([PlatformException])
@GenerateMocks([IoWrapper])
@GenerateMocks([PreferenceManager])
@GenerateMocks([], customMocks: [
  MockSpec<lib.PropertiesManager>(as: #MockLibPropertiesManager),
])
@GenerateMocks([PropertiesManager])
@GenerateMocks([PurchaseResult])
@GenerateMocks([PurchasesManager])
@GenerateMocks([PurchasesWrapper])
@GenerateMocks([RewardedAd])
@GenerateMocks([RewardedAdWrapper])
@GenerateMocks([SharedPreferences])
@GenerateMocks([StatsManager])
@GenerateMocks([StoreProduct])
@GenerateMocks([TapDownEvent])
@GenerateMocks([Target])
@GenerateMocks([TargetBoard])
@GenerateMocks([TargetSkin])
@GenerateMocks([TimeManager])
@GenerateMocks([UrlLauncherWrapper])
@GenerateMocks([Viewport])
@GenerateMocks([PermissionHandlerWrapper])
@GenerateMocks([PermissionsManager])
main() {}
