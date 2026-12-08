import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:adair_flutter_lib/widgets/empty_or.dart';
import 'package:adair_flutter_lib/widgets/loading.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/daily_reward_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/utils/colors.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// A card that offers the "Remove Ads" purchase as an upgrade: an icon, its
/// perks on their own lines, and its price on a coin-colored button, in one
/// row. Below the button, it says the purchase is only made once. Nothing is
/// shown if the user has already purchased it. If the product couldn't be
/// loaded (for example, when offline), the button is still shown without a
/// price, and loading is retried when it is pressed.
class RemoveAdsCard extends StatefulWidget {
  const RemoveAdsCard();

  @override
  State<RemoveAdsCard> createState() => _RemoveAdsCardState();
}

class _RemoveAdsCardState extends State<RemoveAdsCard> {
  static const _maxWidth = 400.0;
  static const _iconBackgroundAlpha = 0.18;

  /// The largest text scale at which the perks and button fit in one row.
  static const _maxRowTextScale = 1.5;

  Package? _package;

  var _isPurchasing = false;

  @override
  void initState() {
    super.initState();

    // The package is only needed for the price on the purchase button.
    if (!PurchasesManager.get.hasRemovedAds) {
      _loadPackage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: PurchasesManager.get.stream,
      builder: (context, _) {
        if (PurchasesManager.get.hasRemovedAds) {
          return const SizedBox();
        }

        return _buildCard();
      },
    );
  }

  Widget _buildCard() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Card(
        color: colorCard,
        elevation: 0,
        margin: insetsZero,
        child: Padding(
          padding: insetsDefault,
          child: _buildContent(),
        ),
      ),
    );
  }

  /// The perks take whatever width the icon and button leave, wrapping
  /// onto more lines as needed. With large text, the button doesn't fit
  /// beside them, so it moves below.
  Widget _buildContent() {
    var scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(1) <= _maxRowTextScale) {
      return Row(
        children: [
          _buildIcon(),
          const SizedBox(width: paddingDefault),
          Expanded(child: _buildPerks()),
          const SizedBox(width: paddingSmall),
          _buildPurchase(),
        ],
      );
    }

    return Column(
      children: [
        _buildIcon(),
        const SizedBox(height: paddingSmall),
        _buildPerks(),
        const SizedBox(height: paddingSmall),
        _buildPurchase(),
      ],
    );
  }

  Widget _buildIcon() {
    return CircleAvatar(
      backgroundColor: colorCoin.withValues(alpha: _iconBackgroundAlpha),
      foregroundColor: colorCoin,
      child: const Icon(Icons.workspace_premium),
    );
  }

  Widget _buildPerks() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPerk(Strings.of(context).menuRemoveAdsNoAds),
        _buildBonusPerk(
          CoinsManager.adFreeMultiplier,
          Strings.of(context).menuRemoveAdsGameCoins,
        ),
        _buildBonusPerk(
          DailyRewardManager.bonusMultiplier,
          Strings.of(context).menuRemoveAdsDailyReward,
        ),
      ],
    );
  }

  /// A perk that multiplies coins, with its [multiplier] highlighted in the
  /// coin color. [label] builds the whole line around it.
  Widget _buildBonusPerk(int multiplier, String Function(String) label) {
    var bonus = Strings.of(context).menuRemoveAdsMultiplier(multiplier);
    var parts = label(bonus).split(bonus);
    return _buildPerk(
      parts.first,
      highlighted: bonus,
      suffix: parts.skip(1).join(bonus),
    );
  }

  Widget _buildPerk(String text, {String? highlighted, String? suffix}) {
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        children: [
          TextSpan(text: text),
          TextSpan(
            text: highlighted,
            style: const TextStyle(
              color: colorCoin,
              fontWeight: fontWeightBold,
            ),
          ),
          TextSpan(text: suffix),
        ],
      ),
    );
  }

  Widget _buildPurchase() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildButtonRow(),
        _buildOneTimeNote(),
      ],
    );
  }

  /// The loading indicator is beside the button, rather than the note, which
  /// can be wider than the button.
  Widget _buildButtonRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLoading(),
        // So a very large price label wraps rather than overflowing.
        Flexible(child: _buildButton()),
      ],
    );
  }

  Widget _buildOneTimeNote() {
    return Text(
      Strings.of(context).menuRemoveAdsOneTime,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }

  Widget _buildButton() {
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: colorCoin,
        foregroundColor: colorOnCoin,
      ),
      onPressed:
          _isPurchasing ? null : AudioManager.get.onButtonPressed(_purchase),
      child: _buildLabel(),
    );
  }

  Widget _buildLabel() {
    // Only the size is set, so the button's text color and weight are kept.
    return Text(
      _label(),
      style: TextStyle(
        fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
      ),
    );
  }

  Widget _buildLoading() {
    return EmptyOr(
      isShowing: _isPurchasing,
      padding: insetsRightSmall,
      builder: (_) => const Loading.minimized(),
    );
  }

  String _label() {
    final package = _package;
    if (package == null) {
      return Strings.of(context).menuRemoveAdsBuy;
    }
    return package.storeProduct.priceString;
  }

  Future<void> _loadPackage() async {
    final package = await PurchasesManager.get.removeAdsPackage();
    if (!mounted) {
      return;
    }
    setState(() => _package = package);
  }

  Future<void> _purchase() async {
    if (_isPurchasing) {
      return;
    }

    setState(() => _isPurchasing = true);

    final result = await PurchasesManager.get.purchaseRemoveAds();

    if (result == RemoveAdsResult.purchased) {
      AnalyticsWrapper.get.logEvent(name: "remove_ads_purchased");
    }

    if (!mounted) {
      return;
    }

    _showResult(result);
    setState(() => _isPurchasing = false);
  }

  void _showResult(RemoveAdsResult result) {
    switch (result) {
      case RemoveAdsResult.unavailable:
        showErrorSnackBar(context, Strings.of(context).menuRemoveAdsError);
      case RemoveAdsResult.error:
        showErrorSnackBar(
            context, Strings.of(context).menuRemoveAdsPurchaseError);
      case RemoveAdsResult.pending:
        showInfoDialog(
          context,
          Strings.of(context).menuRemoveAdsTitle,
          Strings.of(context).purchasePending,
        );
      case RemoveAdsResult.purchased:
      case RemoveAdsResult.alreadyOwned:
      case RemoveAdsResult.notPurchased:
        // Nothing to show; the card hides itself once ads are removed, and a
        // cancelled purchase needs no message.
        break;
    }
  }
}
