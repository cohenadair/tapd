import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/utils/colors.dart';

/// The player's coin balance, kept up to date as it changes. Tappable if
/// [onTap] is set.
class CoinBalance extends StatelessWidget {
  final VoidCallback? onTap;

  const CoinBalance({this.onTap});

  @override
  Widget build(BuildContext context) {
    // CoinsManager.stream only emits on change, so a plain StreamBuilder
    // builds from the current balance before the first change.
    return StreamBuilder(
      stream: CoinsManager.get.stream,
      builder: (context, _) => _buildChip(context),
    );
  }

  Widget _buildChip(BuildContext context) {
    var balance = CoinsManager.get.balance;
    return Semantics(
      label: Strings.of(context).coinsBalanceLabel(balance),
      child: onTap == null
          ? Chip(
              avatar: const CoinIcon(),
              label: _buildLabel(context, balance),
              backgroundColor: colorCard,
              side: BorderSide.none,
              padding: insetsHorizontalSmall,
            )
          : ActionChip(
              avatar: const CoinIcon(),
              label: _buildLabel(context, balance),
              backgroundColor: colorCard,
              side: BorderSide.none,
              padding: insetsHorizontalSmall,
              onPressed: AudioManager.get.onButtonPressed(onTap),
            ),
    );
  }

  Widget _buildLabel(BuildContext context, int balance) {
    return ExcludeSemantics(
      child: Text(
        balance.toString(),
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: fontWeightBold),
      ),
    );
  }
}

/// The icon used wherever coins are shown.
class CoinIcon extends StatelessWidget {
  final double? size;

  const CoinIcon({this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.monetization_on, color: colorCoin, size: size);
  }
}
