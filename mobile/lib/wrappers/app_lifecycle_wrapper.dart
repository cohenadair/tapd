import 'package:flutter/widgets.dart';

class AppLifecycleWrapper {
  static var _instance = AppLifecycleWrapper._();

  static AppLifecycleWrapper get get => _instance;

  @visibleForTesting
  static void set(AppLifecycleWrapper manager) => _instance = manager;

  AppLifecycleWrapper._();

  AppLifecycleListener listen({required VoidCallback onResume}) =>
      AppLifecycleListener(onResume: onResume);
}
