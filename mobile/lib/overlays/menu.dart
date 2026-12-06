import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/pages/new_high_score_page.dart';
import 'package:mobile/pages/settings_page.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/text_utils.dart';
import 'package:mobile/widgets/coin_balance.dart';
import 'package:mobile/widgets/daily_reward_card.dart';
import 'package:mobile/widgets/remove_ads_card.dart';
import 'package:mobile/widgets/run_reward_card.dart';
import 'package:mobile/wrappers/in_app_review_wrapper.dart';
import 'package:mobile/wrappers/share_wrapper.dart';

import '../log.dart';
import '../managers/audio_manager.dart';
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
  static const _log = Log("_MenuState");
  static const _scoreSize = 100.0;
  static const _gamesPlayedReviewThreshold = 15;

  BuildContext? _navigatorContext;

  _MenuData get _data => widget._data;

  TapdGame get _game => widget.game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _showPostGameIfNeeded());
  }

  @override
  Widget build(BuildContext context) {
    return LocalizedMaterialApp(
      (context) => ScrollScaffold(
        childBuilder: (context) {
          _navigatorContext ??= context;
          return [
            const Spacer(),
            _buildAdBanner(),
            _buildCoinBalance(context),
            const Spacer(),
            _buildTitle(context),
            _buildScore(),
            _buildBestGap(context),
            _buildShareButton(context),
            const Spacer(),
            _buildReward(),
            const Spacer(),
            _buildPlayButton(context),
            _buildTargetsButton(context),
            _buildFeedbackButton(context),
            _buildSettingsButton(context),
            const Spacer(),
            _buildStats(),
            const Spacer(),
            _buildRemoveAdsCard(),
            const Spacer(),
          ];
        },
      ),
    );
  }

  Widget _buildAdBanner() {
    return const Padding(
      padding: insetsBottomDefault,
      child: AdBanner(),
    );
  }

  Widget _buildCoinBalance(BuildContext context) {
    return Padding(
      padding: insetsBottomSmall,
      child: CoinBalance(onTap: () => _openTargets(context)),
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
    return Builder(
      builder: (buttonContext) => TextButton.icon(
        onPressed:
            AudioManager.get.onButtonPressed(() => _share(buttonContext)),
        icon: const Icon(Icons.ios_share),
        label: Text(Strings.of(context).menuShare),
      ),
    );
  }

  /// Daily rewards are claimed from the main menu, and a run's coins are
  /// shown after it ends.
  Widget _buildReward() {
    return Padding(
      padding: insetsVerticalSmall,
      child: _data.hideScore
          ? const DailyRewardCard()
          : RunRewardCard(_game.world),
    );
  }

  Widget _buildTargetsButton(BuildContext context) {
    return FilledButton(
      onPressed: AudioManager.get.onButtonPressed(() => _openTargets(context)),
      child: Text(Strings.of(context).menuTargets),
    );
  }

  Widget _buildPlayButton(BuildContext context) {
    return FilledButton(
      onPressed: AudioManager.get.onButtonPressed(_game.world.play),
      child: Text(_data.playText(context)),
    );
  }

  Widget _buildFeedbackButton(BuildContext context) {
    return FilledButton(
      onPressed: AudioManager.get
          .onButtonPressed(() => present(context, const FeedbackPage())),
      child: Text(Strings.of(context).menuFeedback),
    );
  }

  Widget _buildSettingsButton(BuildContext context) {
    return FilledButton(
      onPressed: AudioManager.get
          .onButtonPressed(() => present(context, SettingsPage())),
      child: Text(Strings.of(context).settingsTitle),
    );
  }

  Widget _buildRemoveAdsCard() {
    return const RemoveAdsCard();
  }

  Widget _buildStats() {
    return StreamBuilder(
      stream: PreferenceManager.get.stream,
      builder: (context, _) {
        return Padding(
          padding: insetsVerticalDefault,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TitleMediumText(Strings.of(context).menuDifficulty),
                  TitleMediumText(Strings.of(context).menuHighScore),
                  TitleMediumText(
                    Strings.of(context).menuGamesInDifficulty(
                      PreferenceManager.get.difficulty.displayName(context),
                    ),
                  ),
                  TitleMediumText(Strings.of(context).menuAllGames),
                ],
              ),
              Column(children: [
                PaddedColonText(),
                PaddedColonText(),
                PaddedColonText(),
                PaddedColonText(),
              ]),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleMediumBoldText(
                    PreferenceManager.get.difficulty.displayName(context),
                  ),
                  TitleMediumBoldText(
                    StatsManager.get.currentHighScore > 0
                        ? StatsManager.get.currentHighScore.toString()
                        : Strings.of(context).none,
                  ),
                  TitleMediumBoldText(
                    StatsManager.get.currentGamesPlayed.toString(),
                  ),
                  TitleMediumBoldText(
                    StatsManager.get.gamesPlayed.toString(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _openTargets(BuildContext context) =>
      present(context, TargetAppearancePage());

  Future<void> _share(BuildContext buttonContext) async {
    var box = buttonContext.findRenderObject() as RenderBox?;
    var text = Strings.of(buttonContext).menuShareText(
      _game.world.score,
      PreferenceManager.get.difficulty.displayName(buttonContext),
    );
    AnalyticsWrapper.get.logEvent(name: "score_shared");

    try {
      await ShareWrapper.get.share(
        text,
        sharePositionOrigin:
            box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (e, stackTrace) {
      _log.e(stackTrace, "Error sharing score: $e");
    }
  }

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
    return Column(
      children: [
        DisplayLargeText(Strings.of(context).gameTitle),
        const SizedBox(height: paddingSmall),
        Text(
          Strings.of(context).gameSubtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: paddingSmall),
      ],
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
    return DisplayLargeText(Strings.of(context).menuGameOverTitle);
  }
}
