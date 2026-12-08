import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/pages/new_high_score_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/unlockable.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/share_utils.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/daily_reward_card.dart';
import 'package:mobile/widgets/menu_title.dart';
import 'package:mobile/widgets/remove_ads_card.dart';
import 'package:mobile/widgets/run_reward_card.dart';
import 'package:mobile/wrappers/in_app_review_wrapper.dart';

import '../managers/audio_manager.dart';
import '../managers/coins_manager.dart';
import '../managers/daily_reward_manager.dart';
import '../managers/stats_manager.dart';
import '../pages/feedback_page.dart';
import '../utils/page_utils.dart';
import '../widgets/ad_banner.dart';
import '../widgets/localized_material_app.dart';
import '../widgets/scroll_scaffold.dart';

class Menu extends StatefulWidget {
  final TapdGame game;
  final _MenuData _data;

  Menu.main(this.game) : _data = _MainMenuData();

  Menu.gameOver(this.game) : _data = _GameOverMenuData();

  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> {
  static const _scoreSize = 100.0;
  static const _playHeight = 72.0;
  static const _playIconSize = 40.0;
  static const _gamesPlayedReviewThreshold = 15;
  static const _badgeSize = 10.0;

  /// Puts the badge on its button's rounded outline.
  static const _badgeOffset = Offset(-1, 2);

  /// Everything on the targets page that's unlocked with coins.
  static const _targetUnlockables = <Unlockable>[
    ...TargetType.values,
    ...TargetPalette.values,
  ];

  final _difficultyMenuKey = GlobalKey<PopupMenuButtonState<Difficulty>>();

  BuildContext? _navigatorContext;

  /// Whether today's daily reward is offered after a run, as well as the
  /// run's coins. Decided once, so claiming it here shows it as claimed
  /// rather than removing the card.
  late final bool _offersDailyReward;

  _MenuData get _data => widget._data;

  TapdGame get _game => widget.game;

  @override
  void initState() {
    super.initState();
    _offersDailyReward = DailyRewardManager.get.isAvailable;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _showPostGameIfNeeded());
  }

  @override
  Widget build(BuildContext context) {
    return LocalizedMaterialApp(
      (context) => ScrollScaffold(
        // Less space on top, so the top bar sits close to the top of the
        // screen.
        padding: insetsDefault.copyWith(top: paddingSmall),
        childBuilder: (context) {
          _navigatorContext ??= context;
          return [
            _buildAdBanner(),
            _buildTopBar(context),
            const Spacer(),
            _buildTitle(context),
            _buildScore(),
            _buildBestGap(context),
            _buildShareButton(context),
            _buildScoreSpacer(),
            _buildPlayButton(context),
            _buildOptions(context),
            _buildReward(),
            _buildStats(),
            _buildRemoveAdsCard(),
            const Spacer(),
            _buildFeedbackButton(context),
          ];
        },
      ),
    );
  }

  Widget _buildAdBanner() {
    return const Padding(
      padding: insetsBottomSmall,
      child: AdBanner(),
    );
  }

  /// The coin balance and settings, out of the way of the main actions.
  Widget _buildTopBar(BuildContext context) {
    return _MenuSection(
      padding: insetsBottomDefault,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CoinBalance(onTap: () => _openTargets(context)),
          _buildSettingsButton(context),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return _data.title(context);
  }

  Widget _buildScore() {
    if (_data.hideScore) {
      return Container();
    }

    return Text(
      _game.world.score.toString(),
      style: const TextStyle(fontSize: _scoreSize),
    );
  }

  /// How the run compares to the player's best, to encourage another try.
  Widget _buildBestGap(BuildContext context) {
    if (_data.hideScore) {
      return const SizedBox();
    }

    var score = _game.world.score;
    if (score <= 0) {
      return const SizedBox();
    }

    var best = StatsManager.get.currentHighScore;
    var isBest = score >= best;
    return Text(
      isBest
          ? Strings.of(context).menuNewBest
          : Strings.of(context).menuBestGap(best - score),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: isBest ? colorCoin : null,
            fontWeight: fontWeightBold,
          ),
    );
  }

  Widget _buildShareButton(BuildContext context) {
    if (_data.hideScore || _game.world.score <= 0) {
      return const SizedBox();
    }

    // A Builder, so the share sheet can be anchored to the button on iPads.
    return Padding(
      padding: insetsVerticalSmall,
      child: Builder(
        builder: (buttonContext) => TextButton.icon(
          onPressed: AudioManager.get.onButtonPressed(
              () => shareScore(buttonContext, _game.world.score)),
          icon: const Icon(Icons.ios_share),
          label: Text(Strings.of(context).menuShare),
        ),
      ),
    );
  }

  /// On the main menu, the title floats in the space above the play button.
  /// After a run, the score stays with the play button: with the share
  /// button's padding, they're as far apart as the cards below are from each
  /// other.
  Widget _buildScoreSpacer() {
    if (!_data.hideScore) {
      return const SizedBox(height: paddingSmall);
    }
    return const Spacer();
  }

  /// Hides itself once ads are removed.
  Widget _buildRemoveAdsCard() {
    return const _MenuSection(
      padding: insetsVerticalSmall,
      child: RemoveAdsCard(),
    );
  }

  /// A big button, so starting a game is the obvious next step.
  Widget _buildPlayButton(BuildContext context) {
    return _MenuSection(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(_playHeight),
          textStyle: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: fontWeightBold),
        ),
        onPressed: AudioManager.get.onButtonPressed(_game.world.play),
        icon: const Icon(Icons.play_arrow_rounded, size: _playIconSize),
        label: Text(_data.playText(context)),
      ),
    );
  }

  /// The difficulty and targets, the two things players change between
  /// games. They split the width of the sections around them.
  ///
  /// Only padded on top: buttons already have space around them for their
  /// tap targets, which the next section's padding adds to, so this keeps the
  /// gaps above and below them equal.
  Widget _buildOptions(BuildContext context) {
    return _MenuSection(
      padding: insetsTopSmall,
      child: Row(
        spacing: paddingSmall,
        children: [
          Expanded(child: _buildDifficultyButton(context)),
          Expanded(child: _buildTargetsButton(context)),
        ],
      ),
    );
  }

  /// Outlined in the app's color, to match the buttons' icons and text.
  ButtonStyle _optionStyle(BuildContext context) {
    return OutlinedButton.styleFrom(
      side: BorderSide(color: Theme.of(context).colorScheme.primary),
    );
  }

  Widget _buildDifficultyButton(BuildContext context) {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) => PopupMenuButton<Difficulty>(
        key: _difficultyMenuKey,
        // The button inside opens the menu itself, so its ink stays inside
        // its shape. This one's ink would draw on the menu behind it, past
        // its edges.
        enabled: false,
        tooltip: Strings.of(context).menuDifficulty,
        initialValue: PreferenceManager.get.difficulty,
        onOpened: AudioManager.get.onButtonPressed(),
        onSelected: (difficulty) => difficulty.select(),
        itemBuilder: (context) => Difficulty.values
            .map((difficulty) => PopupMenuItem(
                  value: difficulty,
                  child: Text(difficulty.displayName(context)),
                ))
            .toList(),
        child: OutlinedButton.icon(
          style: _optionStyle(context),
          icon: const Icon(Icons.speed),
          label: _buildDifficultyLabel(context),
          onPressed: () => _difficultyMenuKey.currentState?.showButtonMenu(),
        ),
      ),
    );
  }

  /// The difficulty, with a drop-down arrow that's part of the button, so
  /// tapping it opens the menu too.
  Widget _buildDifficultyLabel(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      // Makes the gap before the arrow look the same as the one after the
      // button's icon. The two icons have different blank space built in.
      spacing: paddingTiny,
      children: [
        Flexible(
          child: _buildOptionText(
            PreferenceManager.get.difficulty.displayName(context),
          ),
        ),
        const Icon(Icons.arrow_drop_down),
      ],
    );
  }

  /// Shrinks instead of breaking a word, such as with large text.
  Widget _buildOptionText(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1),
    );
  }

  /// Badged in gold when the player has enough coins to unlock new targets.
  Widget _buildTargetsButton(BuildContext context) {
    // CoinsManager.stream only emits on change, so a plain StreamBuilder
    // builds from the current balance before the first change.
    return StreamBuilder(
      stream: CoinsManager.get.stream,
      builder: (context, _) => Badge(
        isLabelVisible: CoinsManager.get.canUnlockAny(_targetUnlockables),
        backgroundColor: colorCoin,
        // An empty label, because badges without one can't be moved.
        label: const SizedBox(),
        largeSize: _badgeSize,
        padding: insetsZero,
        offset: _badgeOffset,
        child: Tooltip(
          message: Strings.of(context).menuTargets,
          // The badge doesn't pass its width on to its child.
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: _optionStyle(context),
              icon: const Icon(Icons.adjust),
              label: _buildOptionText(Strings.of(context).menuTargets),
              onPressed:
                  AudioManager.get.onButtonPressed(() => _openTargets(context)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackButton(BuildContext context) {
    return TextButton(
      onPressed: AudioManager.get
          .onButtonPressed(() => present(context, const FeedbackPage())),
      child: Text(Strings.of(context).menuFeedback),
    );
  }

  Widget _buildSettingsButton(BuildContext context) {
    return IconButton(
      tooltip: Strings.of(context).settingsTitle,
      icon: const Icon(Icons.settings),
      onPressed: AudioManager.get
          .onButtonPressed(() => present(context, SettingsPage())),
    );
  }

  Widget _buildStats() {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        var best = StatsManager.get.currentHighScore;
        return _MenuSection(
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

  /// The main menu offers the daily reward. After a run, its coins are shown,
  /// along with the daily reward if it hasn't been claimed today.
  Widget _buildReward() {
    if (_data.hideScore) {
      return _buildRewardCard(const DailyRewardCard());
    }

    return Column(
      children: [
        _buildRunReward(),
        _buildGameOverDailyReward(),
      ],
    );
  }

  /// Left out entirely when the run earned nothing, so its padding doesn't
  /// leave a gap.
  Widget _buildRunReward() {
    if (_game.world.runCoins <= 0) {
      return const SizedBox();
    }
    return _buildRewardCard(RunRewardCard(_game.world));
  }

  Widget _buildGameOverDailyReward() {
    if (!_offersDailyReward) {
      return const SizedBox();
    }
    return _buildRewardCard(const DailyRewardCard());
  }

  Widget _buildRewardCard(Widget card) {
    return Padding(
      padding: insetsVerticalSmall,
      child: card,
    );
  }

  void _openTargets(BuildContext context) =>
      present(context, TargetAppearancePage());

  Future<void> _showPostGameIfNeeded() async {
    // High score page.
    if (_game.world.shouldShowNewHighScore && _navigatorContext != null) {
      present(_navigatorContext!, NewHighScorePage(_game));
      _game.world.shouldShowNewHighScore = false;
      return;
    }

    // In-app review dialog.
    if (await InAppReviewWrapper.get.isAvailable() &&
        StatsManager.get.gamesPlayed > 0 &&
        StatsManager.get.gamesPlayed % _gamesPlayedReviewThreshold == 0) {
      InAppReviewWrapper.get.requestReview();
    }
  }
}

abstract class _MenuData {
  bool get hideScore;

  String playText(BuildContext context);

  Widget title(BuildContext context);
}

class _MainMenuData implements _MenuData {
  @override
  bool get hideScore => true;

  @override
  String playText(BuildContext context) => Strings.of(context).menuMainPlay;

  @override
  Widget title(BuildContext context) {
    return Padding(
      padding: insetsBottomDefault,
      child: MenuTitle(Strings.of(context).gameTitle),
    );
  }
}

class _GameOverMenuData implements _MenuData {
  @override
  bool get hideScore => false;

  @override
  String playText(BuildContext context) =>
      Strings.of(context).menuGameOverPlayAgain;

  @override
  Widget title(BuildContext context) {
    return MenuTitle(
      Strings.of(context).menuGameOverTitle,
      missesLast: true,
    );
  }
}

/// Gives a menu section the same width as the cards.
class _MenuSection extends StatelessWidget {
  static const _maxWidth = 400.0;

  final Widget child;
  final EdgeInsets padding;

  const _MenuSection({
    required this.child,
    this.padding = insetsZero,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Padding(
        padding: padding,
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// One stat, its value large above its label.
class _StatTile extends StatelessWidget {
  static const _radius = 14.0;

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
        decoration: BoxDecoration(
          color: colorCard,
          borderRadius: BorderRadius.circular(_radius),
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
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        value,
        maxLines: 1,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: valueColor,
              fontWeight: fontWeightBold,
            ),
      ),
    );
  }

  /// One line, shrunk to fit if needed, so the tile's height doesn't depend
  /// on the label; the menu measures its height before laying it out.
  Widget _buildLabel(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
