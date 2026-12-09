import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/text_utils.dart';

/// The player's coin balance, kept up to date as it changes. Tappable if
/// [onTap] is set.
class CoinBalance extends StatelessWidget {
  static const _padding = EdgeInsets.symmetric(
    horizontal: paddingDefault,
    vertical: paddingSmall,
  );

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

  /// Not a [Chip]: on Android, the home screen's tappable chip clipped and
  /// faded the end of its label.
  Widget _buildChip(BuildContext context) {
    var balance = CoinsManager.get.balance;
    return Semantics(
      label: Strings.of(context).coinsBalanceLabel(balance),
      button: onTap != null,
      child: Material(
        color: colorCard,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null ? null : AudioManager.get.onButtonPressed(onTap),
          child: Padding(
            padding: _padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(),
                const SizedBox(width: paddingSmall),
                ExcludeSemantics(
                  child: TitleMediumBoldText(balance.toString()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The icon used wherever coins are shown.
class CoinIcon extends StatelessWidget {
  const CoinIcon();

  @override
  Widget build(BuildContext context) {
    return const Icon(Icons.monetization_on, color: colorCoin);
  }
}
