import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/menu_section.dart';
import 'package:mobile/widgets/one_line_text.dart';

/// The player's high score and games played, kept up to date.
class MenuStats extends StatelessWidget {
  const MenuStats();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        var best = StatsManager.get.currentHighScore;
        return MenuSection(
          padding: insetsVerticalSmall,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StatTile(
                  label: Strings.of(context).menuHighScore,
                  value: best > 0 ? best.toString() : Strings.of(context).none,
                  valueColor: colorCoin,
                ),
                const SizedBox(width: paddingSmall),
                _StatTile(
                  label: Strings.of(context).menuGamesInDifficulty(
                    PreferenceManager.get.difficulty.displayName(context),
                  ),
                  value: StatsManager.get.currentGamesPlayed.toString(),
                ),
                const SizedBox(width: paddingSmall),
                _StatTile(
                  label: Strings.of(context).menuAllGames,
                  value: StatsManager.get.gamesPlayed.toString(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// One stat, its value large above its label.
class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: colorCard,
          borderRadius: m3CardBorderRadius,
        ),
        child: Padding(
          padding: insetsSmall,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildValue(context),
              _buildLabel(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Shrunk to fit rather than broken mid-word, such as with large text.
  Widget _buildValue(BuildContext context) {
    return OneLineText(
      value,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: valueColor,
            fontWeight: fontWeightBold,
          ),
    );
  }

  /// One line, shrunk to fit if needed, so the tile's height doesn't depend
  /// on the label; the menu measures its height before laying it out.
  Widget _buildLabel(BuildContext context) {
    return OneLineText(
      label,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
