import 'dart:math';

import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:confetti/confetti.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/motion.dart';
import 'package:mobile/utils/share_utils.dart';
import 'package:mobile/utils/theme.dart';
import 'package:mobile/wrappers/confetti_wrapper.dart';

import '../managers/audio_manager.dart';
import '../tapd_game.dart';
import '../widgets/scroll_scaffold.dart';

/// Celebrates a new high score with a trophy, the score in a gold card, and
/// confetti.
class NewHighScorePage extends StatefulWidget {
  final TapdGame game;

  const NewHighScorePage(this.game);

  @override
  State<NewHighScorePage> createState() => _NewHighScorePageState();
}

class _NewHighScorePageState extends State<NewHighScorePage> {
  static const _sizeScore = 150.0;
  static const _sizeTrophy = 64.0;
  static const _trophyBackgroundAlpha = 0.25;
  static const _cardBorderWidth = 3.0;
  static const _buttonHeight = 56.0;
  static const _confettiDirection = pi / 2;
  static const _confettiParticleCount = 15;
  static const _confettiDuration = Duration(seconds: 10);

  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiWrapper.get.newConfettiController(duration: _confettiDuration);
    if (!isMotionReduced) {
      _confettiController.play();
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ScrollScaffold(
          childBuilder: (context) => [
            _buildTrophy(),
            _buildTitle(),
            _buildScoreCard(),
            _buildOldBest(),
            const Spacer(),
            _buildButtons(),
          ],
        ),
        _buildConfetti(),
      ],
    );
  }

  Widget _buildConfetti() {
    return Align(
      alignment: Alignment.topCenter,
      child: ConfettiWidget(
        confettiController: _confettiController,
        blastDirection: _confettiDirection,
        blastDirectionality: BlastDirectionality.explosive,
        shouldLoop: true,
        numberOfParticles: _confettiParticleCount,
      ),
    );
  }

  Widget _buildTrophy() {
    return Container(
      padding: insetsLarge,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorCoin.withValues(alpha: _trophyBackgroundAlpha),
      ),
      child: const Icon(
        Icons.emoji_events,
        color: colorCoin,
        size: _sizeTrophy,
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: insetsVerticalDefault,
      child: Text(
        Strings.of(context).newHighScorePageTitle,
        textAlign: TextAlign.center,
        style: boldTitleStyle(Theme.of(context).textTheme.headlineLarge),
      ),
    );
  }

  /// The score, in gold, with the difficulty it was set on.
  Widget _buildScoreCard() {
    return Container(
      width: double.infinity,
      padding: insetsDefault,
      decoration: BoxDecoration(
        color: colorCard,
        border: Border.all(color: colorCoin, width: _cardBorderWidth),
        borderRadius: m3CardBorderRadius,
      ),
      child: Column(
        children: [
          _buildScore(),
          _buildDifficulty(),
        ],
      ),
    );
  }

  Widget _buildScore() {
    // Scaled down, so long scores fit on narrow screens.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        StatsManager.get.currentHighScore.toString(),
        maxLines: 1,
        style: const TextStyle(fontSize: _sizeScore, color: colorCoin),
      ),
    );
  }

  Widget _buildDifficulty() {
    return Chip(
      avatar: const Icon(Icons.speed),
      label: Text(PreferenceManager.get.difficulty.displayName(context)),
      backgroundColor: colorGame,
      side: BorderSide.none,
    );
  }

  /// Hidden on a player's first score, when there's no old best to beat.
  Widget _buildOldBest() {
    var oldBest = widget.game.world.bestAtStart;
    if (oldBest <= 0) {
      return const SizedBox();
    }

    return Padding(
      padding: insetsVerticalDefault,
      child: Text(
        Strings.of(context).newHighScorePageOldBest(oldBest),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Widget _buildButtons() {
    var style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(_buttonHeight),
      textStyle: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: fontWeightBold),
    );

    return Padding(
      padding: insetsVerticalDefault,
      child: Row(
        children: [
          Expanded(child: _buildShareButton(style)),
          const SizedBox(width: paddingDefault),
          Expanded(child: _buildContinueButton(style)),
        ],
      ),
    );
  }

  Widget _buildShareButton(ButtonStyle style) {
    // A Builder, so the share sheet can be anchored to the button on iPads.
    return Builder(
      builder: (buttonContext) => FilledButton.tonalIcon(
        style: style.copyWith(
          backgroundColor: const WidgetStatePropertyAll(colorCard),
          foregroundColor: const WidgetStatePropertyAll(colorLightText),
        ),
        onPressed: AudioManager.get.onButtonPressed(() => shareScore(
              buttonContext,
              StatsManager.get.currentHighScore,
            )),
        icon: const Icon(Icons.ios_share),
        label: _buildButtonText(Strings.of(context).newHighScorePageShare),
      ),
    );
  }

  Widget _buildContinueButton(ButtonStyle style) {
    return FilledButton(
      style: style,
      onPressed: AudioManager.get.onButtonPressed(Navigator.of(context).pop),
      child: _buildButtonText(Strings.of(context).continueLabel),
    );
  }

  /// Shrinks instead of breaking a word, such as with large text.
  Widget _buildButtonText(String text) {
    return FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
  }
}
