import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/rewarded_ad_manager.dart';
import 'package:mobile/utils/alert_utils.dart';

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
  /// True once the player has pressed the button, until the ad is closed or
  /// can't be shown.
  var _isWaitingForAd = false;

  RewardedAdRequest? _request;

  @override
  void initState() {
    super.initState();
    RewardedAdManager.get.preload();
  }

  @override
  void dispose() {
    RewardedAdManager.get.cancel(_request);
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
    setState(() => _isWaitingForAd = true);
    RewardedAdManager.get.show(_request = RewardedAdRequest(
      onClosed: _onAdClosed,
      onUnavailable: _onAdUnavailable,
      onReplaced: _stopWaiting,
    ));
  }

  void _onAdClosed(bool didEarnReward) {
    AudioManager.get.resumeMusic();
    // Given even if the button has since been removed, since it was earned.
    if (didEarnReward) {
      widget.onRewarded();
    }
    _stopWaiting();
  }

  void _onAdUnavailable() {
    // The music was paused if the ad failed while being shown.
    AudioManager.get.resumeMusic();
    if (!mounted) {
      return;
    }
    _stopWaiting();
    showErrorSnackBar(context, Strings.of(context).coinsAdUnavailable);
  }

  void _stopWaiting() {
    if (!mounted) {
      return;
    }
    setState(() => _isWaitingForAd = false);
  }
}
