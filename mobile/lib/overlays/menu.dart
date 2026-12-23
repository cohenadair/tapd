import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:adair_flutter_lib/utils/page.dart';
import 'package:adair_flutter_lib/utils/root.dart';
import 'package:adair_flutter_lib/utils/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/pages/new_high_score_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/utils/alert_utils.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/theme.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/daily_reward_card.dart';
import 'package:mobile/widgets/menu_options.dart';
import 'package:mobile/widgets/menu_section.dart';
import 'package:mobile/widgets/menu_stats.dart';
import 'package:mobile/widgets/menu_title.dart';
import 'package:mobile/widgets/remove_ads_card.dart';
import 'package:mobile/widgets/run_reward_card.dart';
import 'package:mobile/widgets/share_score_anchor.dart';
import 'package:mobile/wrappers/banner_ad_wrapper.dart';

import '../managers/audio_manager.dart';
import '../managers/daily_reward_manager.dart';
import '../pages/feedback_page.dart';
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

  /// The empty space on each side of the star within its icon. Taken off the
  /// leading padding, so it looks the same as the trailing padding.
  static const _rateIconInset = 1.5;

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
        centersContent: false,
        childBuilder: (context) {
          _navigatorContext ??= context;
          return [
            _buildAdBanner(),
            _buildTopBar(context),
            _buildTitle(context),
            _buildScore(),
            _buildBestGap(context),
            _buildShareButton(context),
            _buildScoreSpacer(),
            _buildPlayButton(context),
            _buildOptions(context),
            _buildReward(),
            const MenuStats(),
            _buildRemoveAdsCard(),
            _buildFooter(context),
          ];
        },
      ),
    );
  }

  Widget _buildAdBanner() {
    if (BannerAdWrapper.get.hidesBanner) {
      return const SizedBox();
    }

    return const Padding(
      padding: insetsBottomSmall,
      child: AdBanner(),
    );
  }

  /// The coin balance and settings, out of the way of the main actions.
  Widget _buildTopBar(BuildContext context) {
    return MenuSection(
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
      return const SizedBox();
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

    var oldBest = _game.world.bestAtStart;
    return Text(
      _bestGapMessage(context, score, oldBest),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: score > oldBest ? colorCoin : null,
            fontWeight: fontWeightBold,
          ),
    );
  }

  /// Compared with the best from before the run, since the high score already
  /// includes it.
  String _bestGapMessage(BuildContext context, int score, int oldBest) {
    if (score > oldBest) {
      return Strings.of(context).menuNewBest;
    }
    if (score == oldBest) {
      return Strings.of(context).menuTiedBest;
    }
    return Strings.of(context).menuBestGap(oldBest - score);
  }

  Widget _buildShareButton(BuildContext context) {
    if (_data.hideScore || _game.world.score <= 0) {
      return const SizedBox();
    }

    return Padding(
      padding: insetsVerticalSmall,
      child: ShareScoreAnchor(
        score: _game.world.score,
        difficulty: _game.world.runDifficulty,
        builder: (onPressed) => TextButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.ios_share),
          label: Text(Strings.of(context).menuShare),
        ),
      ),
    );
  }

  /// On the main menu, the title has room around it. After a run, the score
  /// stays with the play button: with the share button's padding, they're as
  /// far apart as the cards below are from each other.
  Widget _buildScoreSpacer() {
    return SizedBox(height: _data.hideScore ? paddingXL : paddingSmall);
  }

  /// Rebuilt with the menu's context, so the targets page opens over it.
  Widget _buildOptions(BuildContext context) {
    return MenuOptions(onTargetsPressed: () => _openTargets(context));
  }

  /// Hides itself once ads are removed.
  Widget _buildRemoveAdsCard() {
    return const MenuSection(
      padding: insetsVerticalSmall,
      child: RemoveAdsCard(),
    );
  }

  /// A big button, so starting a game is the obvious next step.
  Widget _buildPlayButton(BuildContext context) {
    return MenuSection(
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

  /// Wraps onto a second line if the buttons don't fit, such as with large
  /// text.
  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: insetsVerticalSmall,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: paddingSmall,
        runSpacing: paddingSmall,
        children: [
          _buildRateButton(context),
          _buildFeedbackButton(context),
        ],
      ),
    );
  }

  Widget _buildRateButton(BuildContext context) {
    return FilledButton.icon(
      style: coinButtonStyle.copyWith(
        padding: WidgetStatePropertyAll(
          (insetsMedium + insetsHorizontalMedium)
              .copyWith(left: paddingLarge - _rateIconInset),
        ),
      ),
      onPressed: AudioManager.get.onButtonPressed(() => _openStore(context)),
      icon: const Icon(Icons.star_border),
      label: Text(Strings.of(context).menuRate),
    );
  }

  Widget _buildFeedbackButton(BuildContext context) {
    return TextButton.icon(
      onPressed: AudioManager.get
          .onButtonPressed(() => present(context, const FeedbackPage())),
      icon: const Icon(Icons.chat_bubble_outline),
      label: Text(Strings.of(context).menuFeedback),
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
      present(context, const TargetAppearancePage());

  void _openStore(BuildContext context) {
    // The shared library looks up its error message with this context. Set
    // here, rather than while building, since the feedback page also sets it.
    Root.get.buildContext = context;
    openStoreListing(context);
  }

  Future<void> _showPostGameIfNeeded() async {
    // Ad failure notice.
    if (_game.world.didContinueAdFail && _navigatorContext != null) {
      _game.world.didContinueAdFail = false;
      showErrorSnackBar(
        _navigatorContext!,
        Strings.of(_navigatorContext!).coinsAdUnavailable,
      );
    }

    // High score page.
    if (_game.world.shouldShowNewHighScore && _navigatorContext != null) {
      _game.world.shouldShowNewHighScore = false;
      // Wait for the page to close, so a review prompt doesn't cover it.
      await present(_navigatorContext!, NewHighScorePage(_game));
    }

    // In-app review dialog. Only a finished game counts towards it, so it's
    // never shown when the app starts.
    if (_data.isGameOver) {
      await AppReviewManager.get.onQualifyingEventOccurred();
    }
  }
}

abstract class _MenuData {
  bool get isGameOver;

  bool get hideScore;

  String playText(BuildContext context);

  Widget title(BuildContext context);
}

class _MainMenuData implements _MenuData {
  @override
  bool get isGameOver => false;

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
  bool get isGameOver => true;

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
