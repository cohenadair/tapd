import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/utils/log.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/utils/ad_utils.dart';
import 'package:mobile/wrappers/rewarded_ad_wrapper.dart';

/// What to do with the outcome of [RewardedAdManager.show].
class RewardedAdRequest {
  /// The ad was shown and closed. [didEarnReward] is false if it was closed
  /// early.
  final void Function(bool didEarnReward) onClosed;

  /// No ad could be loaded or shown.
  final VoidCallback onUnavailable;

  /// Another request replaced this one while its ad was still loading.
  final VoidCallback? onReplaced;

  RewardedAdRequest({
    required this.onClosed,
    required this.onUnavailable,
    this.onReplaced,
  });
}

/// Keeps one rewarded ad loaded, shared by everything that offers one, so
/// screens with several offers don't each load their own.
class RewardedAdManager {
  static var _instance = RewardedAdManager._();

  static RewardedAdManager get get => _instance;

  @visibleForTesting
  static void set(RewardedAdManager manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = RewardedAdManager._();

  RewardedAdManager._();

  static const _log = Log("RewardedAdManager");

  /// Rewarded ads expire an hour after they're loaded.
  static const _maxAdAge = Duration(hours: 1);

  /// The loaded ad, if it hasn't been shown yet.
  RewardedAd? _ad;

  var _loadedAt = 0;
  var _isLoading = false;
  var _didLoadFail = false;

  /// The request to show the ad as soon as it loads.
  RewardedAdRequest? _pending;

  /// Loads an ad, unless one is ready or already loading, so it's usually
  /// ready by the time it's asked for.
  void preload() {
    _discardExpiredAd();
    if (_ad != null || _isLoading) {
      return;
    }

    _isLoading = true;
    _didLoadFail = false;
    RewardedAdWrapper.get.load(
      adUnitId: rewardedAdUnitId(),
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: _onAdLoaded,
        onAdFailedToLoad: _onAdFailedToLoad,
      ),
    );
  }

  /// Shows an ad, as soon as one is loaded if necessary. If the last load
  /// failed, [request] is told right away, and another ad is loaded for next
  /// time.
  void show(RewardedAdRequest request) {
    _discardExpiredAd();

    final ad = _ad;
    if (ad != null) {
      _present(ad, request);
    } else if (_didLoadFail) {
      request.onUnavailable();
      preload();
    } else {
      var replaced = _pending;
      _pending = request;
      replaced?.onReplaced?.call();
      preload();
    }
  }

  /// Stops waiting to show [request]'s ad, such as when the screen asking for
  /// it is closed. The ad is kept for the next request.
  void cancel(RewardedAdRequest? request) {
    if (_pending == request) {
      _pending = null;
    }
  }

  void _discardExpiredAd() {
    if (_ad == null ||
        TimeManager.get.currentTimestamp - _loadedAt <
            _maxAdAge.inMilliseconds) {
      return;
    }
    _ad?.dispose();
    _ad = null;
  }

  void _onAdLoaded(RewardedAd ad) {
    _isLoading = false;

    var request = _pending;
    _pending = null;
    if (request == null) {
      _ad = ad;
      _loadedAt = TimeManager.get.currentTimestamp;
    } else {
      _present(ad, request);
    }
  }

  void _onAdFailedToLoad(LoadAdError error) {
    _log.d("Error loading ad: $error");
    _isLoading = false;
    _didLoadFail = true;

    var request = _pending;
    _pending = null;
    request?.onUnavailable();
  }

  void _present(RewardedAd ad, RewardedAdRequest request) {
    _ad = null;
    var didEarnReward = false;
    AudioManager.get.pauseMusic();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        request.onClosed(didEarnReward);
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _log.d("Error showing ad: $error");
        ad.dispose();
        request.onUnavailable();
        preload();
      },
    );

    ad.show(onUserEarnedReward: (_, __) => didEarnReward = true);
  }
}
