import Flutter
import GoogleMobileAds
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Lets flutter_local_notifications show daily reward reminders while the
    // game is open.
    UNUserNotificationCenter.current().delegate = self

    // Keeps the game in charge of its audio session. Otherwise, the ads SDK
    // switches it to an "ambient" category while a muted video ad (such as a
    // banner) plays, which the silent switch mutes, and hands audio back to
    // other apps when its videos stop. Either silences the game's music and
    // sound effects until something resets the session.
    MobileAds.shared.audioVideoManager.isAudioSessionApplicationManaged = true
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
