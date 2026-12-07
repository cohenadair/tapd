import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/preference_switch_tile.dart';

/// Testing tools for developers. See `PurchasesManager.checkDeveloperAccess`
/// for who can open it.
class DeveloperPage extends StatelessWidget {
  static const _coinsToAdd = 10000;

  const DeveloperPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.of(context).developerTitle),
        actions: const [
          Padding(padding: insetsRightDefault, child: CoinBalance()),
        ],
      ),
      body: ListView(
        children: [
          _buildFps(context),
          _buildAddCoins(context),
          _buildReset(context),
        ],
      ),
    );
  }

  Widget _buildFps(BuildContext context) {
    return PreferenceSwitchTile(
      label: Strings.of(context).settingsFps,
      value: () => PreferenceManager.get.isFpsOn,
      setValue: (value) => PreferenceManager.get.isFpsOn = value,
    );
  }

  Widget _buildAddCoins(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).developerAddCoins(_coinsToAdd)),
      contentPadding: insetsHorizontalDefault,
      onTap: AudioManager.get.onButtonPressed(
        () => CoinsManager.get.earn(_coinsToAdd),
      ),
    );
  }

  Widget _buildReset(BuildContext context) {
    return ListTile(
      title: Text(Strings.of(context).developerResetTitle),
      contentPadding: insetsHorizontalDefault,
      onTap: AudioManager.get.onButtonPressed(
        () => showContinueDialog(
          context,
          Strings.of(context).developerResetTitle,
          Strings.of(context).developerResetMessage,
          onDismissed: CoinsManager.get.reset,
        ),
      ),
    );
  }
}
