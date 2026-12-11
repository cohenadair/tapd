import 'dart:async' as async;
import 'dart:math';

import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/managers/coins_manager.dart';
import 'package:mobile/managers/orientation_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/purchases_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/utils/keys.dart';

import 'components/miss_tolerance_line.dart';
import 'components/target.dart';
import 'components/target_board.dart';
import 'effects/target_board_rewind_effect.dart';
import 'managers/audio_manager.dart';
import 'target_color.dart';
import 'utils/overlay_utils.dart';

class TapdWorld extends World with HasGameRef, Notifier {
  /// The length of the "get ready" countdown shown after a run is continued.
  static const _continueCountdownSeconds = 5;

  /// How often, in seconds, the continue countdown decrements.
  static const _continueTickSeconds = 1.0;

  /// Scales [Difficulty.missToleranceFactor] for the line placed when a run is
  /// continued. The countdown gives the player time to prepare, so the line is
  /// placed closer to the bottom of the screen.
  static const _continueMissToleranceScale = 0.5;

  /// How long after [play] scrolling starts. Starting a game removes the
  /// main menu or game over overlay, and their banner ad. On Android, removing
  /// the ad's native view blocks the main thread for several frames, so
  /// scrolling starts after it, while nothing on the screen is moving.
  static const _playScrollDelaySeconds = 0.2;

  /// How often, in seconds, [fps] is updated, so it's readable and doesn't
  /// rebuild the scoreboard every frame.
  static const _fpsRefreshSeconds = 0.5;

  final _board1Key = ComponentKey.unique();
  final _board2Key = ComponentKey.unique();

  /// Measures the FPS, while it's shown. A new one is made each time it's
  /// shown, so its average doesn't include frames from before it was hidden.
  FpsComponent? _fpsComponent;

  /// Seconds since [fps] was last updated.
  var _fpsElapsed = 0.0;

  /// The FPS, rounded, while it's shown; null while it's hidden. The
  /// scoreboard shows it, because the game is drawn under the scoreboard.
  final fps = ValueNotifier<int?>(null);

  late double _speed;
  late int _colorResetMod;
  late TargetColor _color;

  var _score = 0;

  /// The correct taps this run, which drive the streaks. Unlike [_score],
  /// it isn't affected by a developer's score multiplier.
  var _hits = 0;
  var _scrollingPaused = true;
  var shouldShowNewHighScore = false;

  /// True if the ad for continuing couldn't be shown, until the game over menu
  /// tells the player.
  var didContinueAdFail = false;

  /// If set, marks where the current color "starts". Targets below it when it
  /// was placed are allowed to be missed. This prevents an immediate loss
  /// after a color change (or continue) due to the current color already
  /// being near the bottom of the screen.
  MissToleranceLine? _missToleranceLine;

  /// True once the current run has been continued. Each run can only be
  /// continued once. Reset when a new game starts.
  var _hasUsedContinue = false;

  /// Ticks the continue countdown. This is driven by [update] rather than the
  /// wall clock, so it doesn't run while the game is paused, such as when the
  /// app is in the background.
  Timer? _continueTimer;

  /// Starts scrolling after [_playScrollDelaySeconds]. Driven by [update],
  /// like [_continueTimer].
  Timer? _playTimer;

  /// The seconds remaining in the "get ready" countdown shown after a run is
  /// continued.
  final continueSecondsLeft = ValueNotifier<int>(_continueCountdownSeconds);

  /// The current difficulty's high score when the run started, so passing it
  /// can be celebrated once.
  var _bestAtStart = 0;
  late Difficulty _runDifficulty;

  /// The current difficulty's high score when the run started, before this
  /// run's score could replace it.
  int get bestAtStart => _bestAtStart;

  /// The difficulty of the run, which is still shown after the player picks
  /// another on the game over menu.
  Difficulty get runDifficulty => _runDifficulty;

  var _didBeatBest = false;

  /// The number of times the target has changed during the current run.
  var _targetChanges = 0;

  final _popupController = async.StreamController<GamePopup>.broadcast();

  /// The coins earned by the last run that ended, including any bonus.
  var _runCoins = 0;

  var _didDoubleRunCoins = false;

  var _didGetAdFreeBonus = false;

  double? instructionsY;

  /// Emits a [GamePopup] to celebrate the player's progress during a run.
  Stream<GamePopup> get popups => _popupController.stream;

  int get runCoins => _runCoins;

  bool get didDoubleRunCoins => _didDoubleRunCoins;

  /// True if ads had been removed when the last run ended, so [runCoins]
  /// includes the ad-free bonus.
  bool get didGetAdFreeBonus => _didGetAdFreeBonus;

  /// True if the coins earned by the last run can be doubled by watching an
  /// ad. Players who purchased "Remove Ads" already earn double.
  bool get canDoubleRunCoins =>
      _runCoins > 0 &&
      !_didDoubleRunCoins &&
      !PurchasesManager.get.hasRemovedAds;

  double get speed => _speed;

  TargetColor get color => _color;

  int get score => _score;

  Difficulty get _difficulty => PreferenceManager.get.difficulty;

  /// A run can be continued once. The Very Easy difficulty doesn't offer a
  /// continue at all. Players who have purchased "Remove Ads" are still offered
  /// a continue; it just doesn't involve an ad.
  bool get _canOfferContinue =>
      _difficulty != Difficulty.veryEasy && !_hasUsedContinue;

  bool get scrollingPaused => _scrollingPaused;

  set scrollingPaused(bool paused) {
    // Pausing or resuming, such as with the scoreboard's pause button, takes
    // over from a pending start after [play].
    _playTimer = null;
    _scrollingPaused = paused;
    _updateFpsComponent();
    if (_scrollingPaused) {
      AudioManager.get.pauseMusic();
    } else {
      AudioManager.get.resumeMusic();
    }

    // Lets listeners, such as the scoreboard's pause button, stay in sync.
    notifyListeners();
  }

  @override
  void onLoad() {
    scrollingPaused = true;
    _resetForNewGame();

    game.overlays.add(overlayIdScoreboard);
    game.overlays.add(overlayIdGamePopups);
    game.overlays.add(overlayIdMainMenu);
    AudioManager.get.playMenuBackground();

    add(TargetBoard(
      verticalStartFactor: 2,
      otherBoardKey: _board2Key,
      key: _board1Key,
      isUpdater: true,
    ));
    add(TargetBoard(
      verticalStartFactor: 1,
      otherBoardKey: _board1Key,
      key: _board2Key,
      isUpdater: false,
    ));

    _updateFpsComponent();
    PreferenceManager.get.stream.listen((_) => _updateFpsComponent());
  }

  @override
  void update(double dt) {
    _showInstructionsIfNeeded();
    _continueTimer?.update(dt);
    _playTimer?.update(dt);
    _updateFps(dt);
  }

  @override
  void onRemove() {
    fps.dispose();
    _popupController.close();
    super.onRemove();
  }

  void handleTargetHit({required bool isCorrect}) {
    if (isCorrect) {
      // The amount of speed added after each touch is dependent on the screen
      // size to narrow the difficulty gap between different devices.
      _speed += game.size.y * _difficulty.incSpeedBy;
      _hits++;
      _score += PreferenceManager.get.scoreMultiplier;

      var isBeatingBest =
          !_didBeatBest && _bestAtStart > 0 && _score > _bestAtStart;
      if (isBeatingBest) {
        _didBeatBest = true;
        _showPopup(GamePopup.newBest);
      }

      if (_hits % _colorResetMod == 0) {
        // A chosen color never changes, but the streak still advances.
        if (!_difficulty.canChooseColor) {
          // Ensure color always changes.
          _color = TargetColor.random(exclude: _color);
          _placeMissToleranceLine(_difficulty.missToleranceFactor);
        }
        _updateColorResetMod();

        // Passing the high score is the bigger news.
        _targetChanges++;
        if (!isBeatingBest) {
          _showPopup(GamePopup.forTargetChange(_targetChanges));
        }
      } else if (!isBeatingBest) {
        // Otherwise, only the popup's sound is played.
        AudioManager.get.playCorrectHit(_color.index);
      }
    } else if (_canOfferContinue) {
      // The run isn't over until the player declines the continue, or fails to
      // watch its ad. Scrolling must stay paused while the offer is shown, in
      // case the player resumed it while the incorrect target was pulsing.
      scrollingPaused = true;
      AnalyticsWrapper.get.logEvent(name: "continue_offered");
      game.overlays.add(overlayIdContinueOffer);
    } else {
      scrollingPaused = true;
      _endRun();
    }

    notifyListeners();
  }

  void _showPopup(GamePopup popup) {
    _popupController.add(popup);
    AudioManager.get.playPopup(popup);
  }

  void handleTargetMissed(Target target, TargetBoard board) {
    scrollingPaused = true;

    board.add(TargetBoardRewindEffect(
      game: game,
      onComplete: () => target.pulse(),
    ));
    _targetBoard(board.otherBoardKey).add(TargetBoardRewindEffect(game: game));
  }

  void play() {
    AudioManager.get.playGameBackground();
    AnalyticsWrapper.get.logEvent(name: "game_played");
    OrientationManager.get.lockCurrent();

    _targetBoard(_board1Key).resetForNewGame();
    _targetBoard(_board2Key).resetForNewGame();

    _resetForNewGame(exclude: _color);
    _playTimer = Timer(_playScrollDelaySeconds, onTick: _onPlayTimerTick);
    _updateFpsComponent();
    notifyListeners();

    game.overlays.removeAll([overlayIdMainMenu, overlayIdGameOver]);
  }

  /// Ends the run after the player declined the continue offered by
  /// [handleTargetHit], or was unable to watch the ad it requires.
  void declineContinue() {
    if (!game.overlays.isActive(overlayIdContinueOffer)) {
      return;
    }

    game.overlays.remove(overlayIdContinueOffer);
    _endRun();
  }

  /// Resumes the current run, from exactly where it ended, after the player
  /// watched an ad (or immediately, if they purchased "Remove Ads"). Unlike
  /// [play], the score, speed, color, and board are left untouched. A
  /// [MissToleranceLine] is placed immediately, and gameplay resumes after a
  /// countdown.
  void continueRun() {
    if (!game.overlays.isActive(overlayIdContinueOffer)) {
      return;
    }

    AnalyticsWrapper.get.logEvent(name: "continue_used");
    _hasUsedContinue = true;

    for (var target in game.descendants().whereType<Target>()) {
      target.resetIfEndedRun();
    }

    continueSecondsLeft.value = _continueCountdownSeconds;

    game.overlays.remove(overlayIdContinueOffer);
    game.overlays.add(overlayIdContinueCountdown);
    _placeMissToleranceLine(
        _difficulty.missToleranceFactor * _continueMissToleranceScale);

    _continueTimer = Timer(
      _continueTickSeconds,
      repeat: true,
      onTick: _onContinueTick,
    );
  }

  /// Earns the last run's coins again, after the player watched an ad to
  /// double them.
  void doubleRunCoins() {
    if (!canDoubleRunCoins) {
      return;
    }
    CoinsManager.get.earn(_runCoins);
    _runCoins *= 2;
    _didDoubleRunCoins = true;
    AnalyticsWrapper.get.logEvent(name: "run_coins_doubled");
    notifyListeners();
  }

  void hideInstructions() {
    game.overlays.remove(overlayIdInstructions);
    PreferenceManager.get.didOnboard = true;
  }

  void _showInstructionsIfNeeded() {
    if (PreferenceManager.get.didOnboard ||
        scrollingPaused ||
        instructionsY == null) {
      return;
    }

    var target = game.findByKey(keyInstructionsTarget);
    if (target == null) {
      return;
    }

    if ((target as Target).absoluteTopLeftPosition.y >= instructionsY!) {
      scrollingPaused = true;
      game.overlays.add(overlayIdInstructions);
    }
  }

  TargetBoard _targetBoard(ComponentKey key) =>
      game.findByKey(key) as TargetBoard;

  /// Shows the FPS counter if it's turned on, except during the delay after
  /// [play]. The frames dropped while the overlays are removed are expected,
  /// so they aren't shown to the player.
  void _updateFpsComponent() {
    if (!PreferenceManager.get.isFpsOn || _playTimer != null) {
      _fpsComponent?.removeFromParent();
      _fpsComponent = null;
      fps.value = null;
      return;
    }

    if (_fpsComponent != null) {
      return;
    }

    _fpsComponent = FpsComponent();
    _fpsElapsed = 0;
    add(_fpsComponent!);
  }

  /// Publishes the measured FPS every [_fpsRefreshSeconds] while it's shown.
  /// [_updateFpsComponent] clears it when it's hidden.
  void _updateFps(double dt) {
    var component = _fpsComponent;
    if (component == null) {
      return;
    }

    _fpsElapsed += dt;
    if (_fpsElapsed < _fpsRefreshSeconds) {
      return;
    }
    _fpsElapsed = 0;

    // Infinite until a frame with time has been measured.
    fps.value = component.fps.isFinite ? component.fps.round() : null;
  }

  void _onPlayTimerTick() {
    _playTimer = null;
    scrollingPaused = false;
  }

  void _onContinueTick() {
    continueSecondsLeft.value--;
    if (continueSecondsLeft.value > 0) {
      return;
    }

    _continueTimer = null;
    _resumeAfterContinue();
  }

  void _resumeAfterContinue() {
    game.overlays.remove(overlayIdContinueCountdown);
    scrollingPaused = false;
    notifyListeners();
  }

  void _endRun() {
    game.overlays.add(overlayIdGameOver);
    StatsManager.get.incCurrentGamesPlayed();
    AudioManager.get.playMenuBackground();
    OrientationManager.get.reset();
    shouldShowNewHighScore = StatsManager.get.updateCurrentHighScore(score);

    _runCoins = CoinsManager.get.withBonus(_difficulty.coinsForScore(score));
    _didDoubleRunCoins = false;
    _didGetAdFreeBonus = PurchasesManager.get.hasRemovedAds;
    CoinsManager.get.earn(_runCoins);
  }

  /// Places a [MissToleranceLine], in the current color, [factor] of the
  /// screen height up from the bottom, snapped to the row boundary above it.
  /// Targets below the line can be missed without ending the run.
  void _placeMissToleranceLine(double factor) {
    if (_difficulty.canMissTargets) {
      return;
    }

    _removeMissToleranceLine();

    var y = game.size.y * (1 - factor);
    for (var board in children.whereType<TargetBoard>()) {
      var rowY = board.rowBoundaryAbove(y);
      if (rowY == null) {
        continue;
      }

      for (var target in game.descendants().whereType<Target>()) {
        target.updateMissTolerance(rowY);
      }

      _missToleranceLine = MissToleranceLine(
        color: _color,
        width: board.size.x,
        y: rowY - board.absolutePosition.y,
      );
      board.add(_missToleranceLine!);
      return;
    }
  }

  void _removeMissToleranceLine() {
    _missToleranceLine?.removeFromParent();
    _missToleranceLine = null;
  }

  void _updateColorResetMod() {
    var min = _difficulty.streakRange.$1;
    var max = _difficulty.streakRange.$2;
    _colorResetMod = min == max ? min : min + Random().nextInt(max - min);
  }

  void _resetForNewGame({TargetColor? exclude}) {
    _speed = _difficulty.startSpeed;
    _color = TargetColor.fromPreferences(exclude: exclude);
    _score = 0;
    _hits = 0;
    _removeMissToleranceLine();
    _hasUsedContinue = false;
    _bestAtStart = StatsManager.get.currentHighScore;
    _runDifficulty = _difficulty;
    _didBeatBest = false;
    _targetChanges = 0;
    _continueTimer = null;
    _playTimer = null;
    _updateColorResetMod();
  }
}
