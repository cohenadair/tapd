import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/utils/ad_utils.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/wrappers/rewarded_ad_wrapper.dart';

import '../log.dart';

/// A button that shows a rewarded ad when pressed, and calls [onRewarded] once
/// the player has watched it and closed it. The ad is loaded as soon as the
/// button is shown, so it's usually ready by the time it's pressed. If no ad
/// can be shown, the player is told so.
class RewardedAdButton extends StatefulWidget {
  final String label;
  final VoidCallback onRewarded;

  const RewardedAdButton({
    required this.label,
    required this.onRewarded,
  });

  @override
  State<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class _RewardedAdButtonState extends State<RewardedAdButton> {
  static const _log = Log("_RewardedAdButtonState");

  /// The preloaded ad, if it has loaded and hasn't been shown yet.
  RewardedAd? _ad;

  var _didAdFail = false;

  /// True once the player has pressed the button. The ad is shown as soon as
  /// it's available.
  var _isWaitingForAd = false;

  var _didEarnReward = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed:
          _isWaitingForAd ? null : AudioManager.get.onButtonPressed(_onPressed),
      icon: _buildIcon(),
      label: Text(widget.label),
    );
  }

  Widget _buildIcon() {
    return _isWaitingForAd
        ? const Loading.minimized()
        : const Icon(Icons.smart_display);
  }

  void _onPressed() {
    final ad = _ad;
    if (ad != null) {
      _showAd(ad);
    } else if (_didAdFail) {
      _onAdUnavailable();
    } else {
      setState(() => _isWaitingForAd = true);
    }
  }

  void _loadAd() {
    RewardedAdWrapper.get.load(
      adUnitId: rewardedAdUnitId(),
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: _onAdLoaded,
        onAdFailedToLoad: _onAdFailedToLoad,
      ),
    );
  }

  void _onAdLoaded(RewardedAd ad) {
    // The button was removed while the ad was loading.
    if (!mounted) {
      ad.dispose();
      return;
    }

    if (_isWaitingForAd) {
      _showAd(ad);
    } else {
      _ad = ad;
    }
  }

  void _onAdFailedToLoad(LoadAdError error) {
    _log.d("Error loading ad: $error");
    _didAdFail = true;
    if (mounted && _isWaitingForAd) {
      _onAdUnavailable();
    }
  }

  void _showAd(RewardedAd ad) {
    _ad = null;
    AudioManager.get.pauseMusic();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _onAdClosed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _log.d("Error showing ad: $error");
        ad.dispose();
        _onAdUnavailable();
      },
    );

    ad.show(onUserEarnedReward: (_, __) => _didEarnReward = true);
  }

  void _onAdClosed() {
    AudioManager.get.resumeMusic();
    if (_didEarnReward) {
      widget.onRewarded();
    }
    if (!mounted) {
      return;
    }

    // Loads another ad, in case the button is still shown and pressed again.
    _didEarnReward = false;
    _didAdFail = false;
    setState(() => _isWaitingForAd = false);
    _loadAd();
  }

  void _onAdUnavailable() {
    if (!mounted) {
      return;
    }
    setState(() => _isWaitingForAd = false);
    showErrorSnackBar(context, Strings.of(context).coinsAdUnavailable);
  }
}
