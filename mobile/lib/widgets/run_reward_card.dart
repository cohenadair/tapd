import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/utils/text_utils.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/reward_card.dart';
import 'package:mobile/widgets/rewarded_ad_button.dart';

/// The coins earned by the run that just ended, which players who haven't
/// purchased "Remove Ads" can double by watching an ad.
class RunRewardCard extends StatefulWidget {
  final TapdWorld world;

  const RunRewardCard(this.world);

  @override
  State<RunRewardCard> createState() => _RunRewardCardState();
}

class _RunRewardCardState extends State<RunRewardCard> {
  TapdWorld get _world => widget.world;

  @override
  Widget build(BuildContext context) {
    if (_world.runCoins <= 0) {
      return const SizedBox();
    }

    return RewardCard(
      icon: const CoinIcon(),
      title:
          TitleMediumBoldText(Strings.of(context).coinsEarned(_world.runCoins)),
      subtitle: _subtitle(),
      actions: _buildActions(),
    );
  }

  List<Widget> _buildActions() {
    if (!_world.canDoubleRunCoins) {
      return const [];
    }

    return [
      RewardedAdButton(
        label: Strings.of(context).coinsDoubleWithAd,
        onRewarded: _onRewarded,
      ),
    ];
  }

  String _subtitle() {
    if (PurchasesManager.get.hasRemovedAds) {
      return Strings.of(context).coinsAdFreeBonus;
    }
    return _world.canDoubleRunCoins
        ? Strings.of(context).coinsDoubleMessage
        : Strings.of(context).coinsDoubled;
  }

  void _onRewarded() {
    _world.doubleRunCoins();
    if (!mounted) {
      return;
    }
    setState(() {});
  }
}
