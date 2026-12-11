import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/notification_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/content_column.dart';

/// Testing tools for developers. See `PurchasesManager.checkDeveloperAccess`
/// for who can open it.
class DeveloperPage extends StatelessWidget {
  static const _coinsToAdd = 10000;

  /// The reward intervals offered, in minutes; null is the normal, daily one.
  static const _rewardIntervals = <int?>[null, 1, 5, 10, 20, 60];

  /// The score multipliers offered; 1 is the normal score.
  static const _scoreMultipliers = <int>[1, 10, 100, 1000];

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
      body: ContentColumn(
        child: ListView(
          children: [
            _buildRewardInterval(context),
            _buildScoreMultiplier(context),
            _buildAddCoins(context),
            _buildReset(context),
          ],
        ),
      ),
    );
  }

  /// How often the daily reward, and its reminder, come around.
  Widget _buildRewardInterval(BuildContext context) {
    // The stream only signals changes and has no initial value, which
    // AsyncBuilder would show as loading.
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) => ListTile(
        title: Text(Strings.of(context).developerRewardInterval),
        contentPadding: insetsHorizontalDefault,
        trailing: DropdownButton<int?>(
          value: PreferenceManager.get.rewardIntervalMinutes,
          items: _rewardIntervals
              .map((minutes) => DropdownMenuItem(
                    value: minutes,
                    child: Text(minutes == null
                        ? Strings.of(context).developerRewardIntervalDaily
                        : Strings.of(context)
                            .developerRewardIntervalMinutes(minutes)),
                  ))
              .toList(),
          onChanged: (minutes) {
            PreferenceManager.get.rewardIntervalMinutes = minutes;
            NotificationManager.get
                .updateDailyRewardReminder(Strings.of(context));
          },
        ),
      ),
    );
  }

  /// What each correct target tap is worth, so high scores can be reached
  /// quickly.
  Widget _buildScoreMultiplier(BuildContext context) {
    // The stream only signals changes and has no initial value, which
    // AsyncBuilder would show as loading.
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) => ListTile(
        title: Text(Strings.of(context).developerScoreMultiplier),
        contentPadding: insetsHorizontalDefault,
        trailing: DropdownButton<int>(
          value: PreferenceManager.get.scoreMultiplier,
          items: _scoreMultipliers
              .map((multiplier) => DropdownMenuItem(
                    value: multiplier,
                    child: Text(Strings.of(context)
                        .developerScoreMultiplierValue(multiplier)),
                  ))
              .toList(),
          onChanged: (multiplier) {
            if (multiplier == null) {
              return;
            }
            PreferenceManager.get.scoreMultiplier = multiplier;
          },
        ),
      ),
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
