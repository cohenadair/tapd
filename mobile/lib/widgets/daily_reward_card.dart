import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/utils/text_utils.dart';
import 'package:mobile/widgets/reward_card.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';

/// Offers today's [DailyRewardManager] reward, which players who haven't
/// purchased "Remove Ads" can double by watching an ad. Once claimed, it shows
/// tomorrow's reward instead.
class DailyRewardCard extends StatelessWidget {
  /// Multiplies the reward when the player watches an ad.
  static const _adMultiplier = 2;

  const DailyRewardCard();

  @override
  Widget build(BuildContext context) {
    // Both streams only emit on change, so a plain StreamBuilder builds from
    // the current state before the first change.
    return StreamBuilder(
      stream: DailyRewardManager.get.stream,
      builder: (context, _) => StreamBuilder(
        stream: PurchasesManager.get.stream,
        builder: (context, _) => _buildCard(context),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    var manager = DailyRewardManager.get;
    var isAvailable = manager.isAvailable;
    return RewardCard(
      icon: const Icon(Icons.card_giftcard),
      title: TitleMediumBoldText(
          Strings.of(context).dailyRewardTitle(manager.streakDay)),
      subtitle: isAvailable
          ? Strings.of(context)
              .coinsEarned(manager.coinsForStreakDay(manager.streakDay))
          : Strings.of(context).dailyRewardClaimed(
              manager.coinsForStreakDay(manager.nextStreakDay)),
      actions: isAvailable ? _buildActions(context) : const [],
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    var claim = TextButton(
      onPressed: AudioManager.get.onButtonPressed(() => _claim(1)),
      child: Text(Strings.of(context).dailyRewardClaim),
    );

    if (PurchasesManager.get.hasRemovedAds) {
      return [claim];
    }

    return [
      claim,
      RewardedAdButton(
        label: Strings.of(context).dailyRewardClaimDouble,
        onRewarded: () => _claim(_adMultiplier),
      ),
    ];
  }

  void _claim(int multiplier) {
    var coins = DailyRewardManager.get.claim(multiplier: multiplier);
    if (coins <= 0) {
      return;
    }
    AnalyticsWrapper.get.logEvent(
      name: "daily_reward_claimed",
      parameters: {
        "streak_day": DailyRewardManager.get.streakDay,
        "multiplier": multiplier,
      },
    );
  }
}
