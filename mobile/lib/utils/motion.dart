import '../wrappers/platform_dispatcher_wrapper.dart';

/// True if the player asked the system for less motion: "Reduce Motion" on
/// iOS, or "Remove animations" on Android. Decorative motion is then left
/// out; motion that shows what happened in the game is kept.
bool get isMotionReduced {
  var features = PlatformDispatcherWrapper.get.accessibilityFeatures;
  return features.reduceMotion || features.disableAnimations;
}
