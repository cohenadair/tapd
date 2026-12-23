import 'dart:io';
import 'dart:isolate';

import 'package:adair_flutter_lib/adair_flutter_lib_app_config.dart';
import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:adair_install_attribution/install_attribution_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flame/flame.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/orientation_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/properties_manager.dart';
import 'package:mobile/managers/stats_manager.dart';

import 'firebase_options.dart';
import 'managers/purchases_manager.dart';
import 'tapd_game.dart';
import 'tapd_game_widget.dart';
import 'tapd_world.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AdairFlutterLibAppConfig.get.init(
    appName: "Tapd",
    logPrefix: "Tapd",
    appStoreId: "1019522139",
    themeMode: () => ThemeMode.dark,
  );
  AppReviewManager.get.configure(eventThreshold: 15);
  GoogleFonts.config.allowRuntimeFetching = false;

  // Firebase.
  const isFirebaseEnabled = kReleaseMode;

  void killFirebaseApp() {
    if (isFirebaseEnabled) {
      exit(1);
    }
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Analytics.
  await AnalyticsWrapper.get.setAnalyticsCollectionEnabled(isFirebaseEnabled);

  // Crashlytics.
  await FirebaseCrashlytics.instance
      .setCrashlyticsCollectionEnabled(isFirebaseEnabled);

  // Pass all uncaught "fatal" errors from the framework to Crashlytics.
  FlutterError.onError = (details) async {
    await FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    killFirebaseApp();
  };

  // Catch non-Flutter errors.
  Isolate.current.addErrorListener(RawReceivePort((pair) async {
    await FirebaseCrashlytics.instance.recordError(
      pair.first,
      pair.last,
      fatal: true,
      printDetails: true,
    );
    killFirebaseApp();
  }).sendPort);

  // Pass all uncaught asynchronous errors that aren't handled by the Flutter
  // framework to Crashlytics.
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance
        .recordError(
          error,
          stack,
          fatal: true,
          printDetails: true,
        )
        .then((_) => killFirebaseApp());
    return true;
  };

  // Init game settings.
  await Flame.device.fullScreen();
  await OrientationManager.get.reset();

  // Init singletons.
  // Tapd is treated as a children's app, so Google Play's Families Policy
  // requires ads to be flagged as child-directed, regardless of AdMob console
  // settings. Must be set before the SDK is initialized.
  await MobileAds.instance.updateRequestConfiguration(
    RequestConfiguration(
      ageRestrictedTreatment: AgeRestrictedTreatment.child,
      maxAdContentRating: MaxAdContentRating.g,
    ),
  );
  await MobileAds.instance.initialize();
  await PreferenceManager.get.init();
  await ContactInfoManager.get.init();
  await ContactInfoManager.get.migrate(
    name: PreferenceManager.get.userName,
    email: PreferenceManager.get.userEmail,
  );
  await PropertiesManager.get.init();
  await PurchasesManager.get.init();
  await AudioManager.get.init();
  await StatsManager.get.init();
  await TimeManager.get.init();
  await AppReviewManager.get.init();
  await NotificationManager.get.init();
  await InstallAttributionManager.get.init();

  final myGame = TapdGame(world: TapdWorld());
  runApp(TapdGameWidget(myGame));
}
