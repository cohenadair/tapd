import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The native iOS audio session, implemented in AppDelegate.swift.
class AudioSessionWrapper {
  static var _instance = AudioSessionWrapper._();

  static AudioSessionWrapper get get => _instance;

  @visibleForTesting
  static void set(AudioSessionWrapper manager) => _instance = manager;

  AudioSessionWrapper._();

  static const _channel = MethodChannel("tapd/audio_session");

  Future<void> activate() => _channel.invokeMethod("activate");
}
