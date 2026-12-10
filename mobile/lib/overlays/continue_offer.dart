import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/managers/rewarded_ad_manager.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/utils/text_utils.dart';
import 'package:mobile/widgets/overlay_scaffold.dart';

/// Offers the player a chance to continue the run they just lost. Players who
/// haven't purchased "Remove Ads" continue by watching a rewarded ad, which is
/// loaded as soon as the offer is shown; those who have continue immediately.
/// Declining, or being unable to watch the ad, ends the run.
class ContinueOffer extends StatefulWidget {
  final TapdGame game;

  const ContinueOffer(this.game);

  @override
  State<ContinueOffer> createState() => _ContinueOfferState();
}

class _ContinueOfferState extends State<ContinueOffer> {
  static const _backgroundOpacity = 0.85;

  /// The size of the indicator drawn by [Loading], which is its default size.
  static const _loadingSize = 20.0;
  static const _loadingSlotHeight = _loadingSize + paddingSmall * 2;

  /// True once the player has pressed the continue button. The ad is shown as
  /// soon as it's available.
  var _isWaitingForAd = false;

  RewardedAdRequest? _request;

  TapdWorld get _world => widget.game.world;

  bool get _hasRemovedAds => PurchasesManager.get.hasRemovedAds;

  @override
  void initState() {
    super.initState();

    if (!_hasRemovedAds) {
      RewardedAdManager.get.preload();
    }
  }

  @override
  void dispose() {
    // So the ad isn't shown over the game over menu once it loads.
    RewardedAdManager.get.cancel(_request);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OverlayScaffold(
      backgroundOpacity: _backgroundOpacity,
      builder: (context) => SafeArea(
        // Scrolls if it doesn't fit, such as with large text on a small phone.
        child: Center(
          child: SingleChildScrollView(
            padding: insetsDefault,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTitle(context),
                _buildScore(context),
                _buildMessage(context),
                _buildLoading(),
                _buildContinueButton(context),
                _buildDeclineButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    // Shrinks instead of breaking the word, such as with large text.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: DisplayLargeText(
        Strings.of(context).continueOfferTitle,
        isBold: true,
      ),
    );
  }

  Widget _buildScore(BuildContext context) {
    return Padding(
      padding: insetsVerticalDefault,
      child: Text(
        _world.score.toString(),
        style: Theme.of(context).textTheme.displayMedium,
      ),
    );
  }

  Widget _buildMessage(BuildContext context) {
    return Text(
      _hasRemovedAds
          ? Strings.of(context).continueOfferMessageNoAd
          : Strings.of(context).continueOfferMessage,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return FilledButton(
      onPressed: _isWaitingForAd
          ? null
          : AudioManager.get.onButtonPressed(_onContinue),
      child: Text(
        _hasRemovedAds
            ? Strings.of(context).continueLabel
            : Strings.of(context).continueOfferWatchAd,
      ),
    );
  }

  // Space for the indicator is always reserved so the layout doesn't shift
  // when the player is waiting for the ad.
  Widget _buildLoading() {
    return Padding(
      padding: insetsDefault,
      child: SizedBox(
        height: _loadingSlotHeight,
        child: Center(child: Loading.minimized(isShowing: _isWaitingForAd)),
      ),
    );
  }

  Widget _buildDeclineButton(BuildContext context) {
    return TextButton(
      // Always enabled so the player can back out while waiting for the ad.
      onPressed: AudioManager.get.onButtonPressed(_decline),
      child: Text(Strings.of(context).continueOfferDecline),
    );
  }

  void _decline() => _world.declineContinue();

  void _onContinue() {
    if (_hasRemovedAds) {
      _world.continueRun();
      return;
    }

    setState(() => _isWaitingForAd = true);
    RewardedAdManager.get.show(_request = RewardedAdRequest(
      onClosed: _onAdClosed,
      onUnavailable: _onAdUnavailable,
    ));
  }

  /// This overlay's snackbar would disappear with it, so the game over menu
  /// tells the player.
  void _onAdUnavailable() {
    _world.didContinueAdFail = true;
    _decline();
  }

  /// The run is only continued once the ad is closed so the countdown isn't
  /// hidden behind the ad. If the ad is closed before the reward is earned,
  /// the run is over.
  void _onAdClosed(bool didEarnReward) {
    if (didEarnReward) {
      _world.continueRun();
    } else {
      _decline();
    }
  }
}
