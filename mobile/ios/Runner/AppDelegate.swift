import AVFoundation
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
    registerAudioSessionChannel(engineBridge.applicationRegistrar.messenger())
  }

  // The audio plugin sets the session's category once at launch and never
  // activates it again, so the game does it after returning from the
  // background. See AudioManager.
  private func registerAudioSessionChannel(_ messenger: FlutterBinaryMessenger) {
    FlutterMethodChannel(name: "tapd/audio_session", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "activate" else {
          result(FlutterMethodNotImplemented)
          return
        }
        do {
          let session = AVAudioSession.sharedInstance()
          try session.setCategory(.playback)
          try session.setActive(true)
          result(nil)
        } catch {
          // The description alone, such as "Session activation failed", doesn't
          // say why it failed.
          result(
            FlutterError(
              code: "AudioSessionError", message: error.localizedDescription,
              details: (error as NSError).code))
        }
      }
  }
}
