import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';

import '../utils/colors.dart';
import '../utils/theme.dart';
import 'menu_title.dart';

/// The image shared with a score: the game's logo, the score in gold, its
/// difficulty, and a challenge to beat it.
class ShareScoreImage extends StatelessWidget {
  /// The image's size, before it's scaled up to [pixelRatio].
  static const size = Size(360, 360);
  static const pixelRatio = 3.0;

  static const _sizeScore = 110.0;

  /// Removes the extra space above and below the score's digits, so it fits
  /// with the rest of the image.
  static const _scoreLineHeight = 1.0;
  static const _url = "tapd.ca";

  final int score;

  // Reads PreferenceManager in build().
  // ignore: prefer_const_constructors_in_immutables
  ShareScoreImage(this.score);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colorGame,
      child: Padding(
        padding: insetsDefault,
        child: Column(
          children: [
            MenuTitle(Strings.of(context).gameTitle),
            _buildScore(),
            _buildDifficulty(context),
            const Spacer(),
            _buildChallenge(context),
            _buildUrl(context),
          ],
        ),
      ),
    );
  }

  Widget _buildScore() {
    // Scaled down, so long scores fit.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        score.toString(),
        style: const TextStyle(
          fontSize: _sizeScore,
          height: _scoreLineHeight,
          color: colorCoin,
        ),
      ),
    );
  }

  /// Drawn like a chip. A [Chip] can't be used: its ink needs a global key,
  /// which doesn't work in the separate tree the image is drawn in.
  Widget _buildDifficulty(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: colorCard,
        borderRadius: m3CardBorderRadius,
      ),
      child: Padding(
        padding: insetsHorizontalDefaultVerticalSmall,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed),
            const SizedBox(width: paddingSmall),
            Text(
              PreferenceManager.get.difficulty.displayName(context),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallenge(BuildContext context) {
    return Text(
      Strings.of(context).shareImageChallenge,
      textAlign: TextAlign.center,
      style: boldTitleStyle(Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _buildUrl(BuildContext context) {
    return Text(
      _url,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}
