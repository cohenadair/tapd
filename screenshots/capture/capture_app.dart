/// Tapd's app-side capture entrypoint. `screenshots/capture` runs it on each
/// simulator/emulator with `flutter run`, then takes the actual (native,
/// full-resolution) screenshots and recordings. See README.md.
///
/// Nothing in the app is changed for this: singletons are seeded through
/// their own setters, and the pieces that would be loud, slow, or show real
/// ads (audio, banner ads) are replaced with stubs through the app's wrappers.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:adair_flutter_lib/managers/app_review_manager.dart';
import 'package:adair_flutter_lib/managers/time_manager.dart';
import 'package:adair_flutter_lib/utils/page.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/purchases_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flame/flame.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/target.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/firebase_options.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/orientation_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/managers/properties_manager.dart';
import 'package:mobile/managers/stats_manager.dart';
import 'package:mobile/pages/new_high_score_page.dart';
import 'package:mobile/pages/target_appearance_page.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/tapd_game_widget.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/utils/overlay_utils.dart';
import 'package:mobile/widgets/scroll_scaffold.dart';
import 'package:mobile/wrappers/audio_pool_wrapper.dart';
import 'package:mobile/wrappers/banner_ad_wrapper.dart';
import 'package:mobile/wrappers/flame_audio_wrapper.dart';
import 'package:screenshots_capture/screenshots_capture.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runCaptures(_TapdCapture());

class _TapdCapture implements CaptureApp, VideoCaptureApp {
  /// Time for the game's first frames after it's pumped.
  static const _loadDelay = Duration(milliseconds: 1500);

  /// How long after [TapdWorld.play] scrolling starts, plus a little.
  static const _playStartDelay = Duration(milliseconds: 500);

  static const _frame = Duration(milliseconds: 16);

  /// More games than a run ever plays, so the review prompt never covers a
  /// capture.
  static const _reviewThreshold = 1000000;

  /// How many frames the bot waits for a paused game before giving up.
  static const _maxPausedFrames = 180;

  /// The pause between the bot's taps. It speeds up with the game, so this is
  /// a range.
  static const _tapGapMin = 70;
  static const _tapGapMax = 150;

  /// How long a tapped target is left alone. Targets that were hit stay in
  /// place, shrunken, until they scroll off the screen.
  static const _retapAfter = Duration(seconds: 8);

  /// How far above the bottom edge a target's center must be to be tapped.
  /// Targets are missed once they're completely off the screen, so even ones
  /// half off it can be tapped.
  static const _bottomMargin = 2.0;

  /// Used until the scoreboard reports where its widgets end.
  static const _defaultTopMargin = 150.0;

  final _random = Random(7);
  final _tapped = <Target, DateTime>{};

  /// The last pointer ID used by [_sendTap], clear of the test framework's.
  var _pointer = 1000;

  late Map<String, dynamic> _seed;
  var _isInitialized = false;

  TapdGame? _game;

  TapdWorld get _world => _game!.world;

  /// Reads the seed, and clears whatever the app stored before.
  @override
  Future<void> seed(Directory bundle) async {
    _seed =
        jsonDecode(File("${bundle.path}/seed.json").readAsStringSync())
            as Map<String, dynamic>;
  }

  @override
  Future<void> launch(WidgetTester tester, String locale) async {
    // Like main(), without crash reporting, ads, purchases, sound, and the
    // review prompt.
    AppReviewManager.get.configure(eventThreshold: _reviewThreshold);
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AnalyticsWrapper.get.setAnalyticsCollectionEnabled(false);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    await Flame.device.fullScreen();
    await OrientationManager.get.reset();

    // ignore: invalid_use_of_visible_for_testing_member
    PurchasesWrapper.set(_OfflinePurchasesWrapper());
    // ignore: invalid_use_of_visible_for_testing_member
    BannerAdWrapper.set(_SilentBannerAdWrapper());
    // ignore: invalid_use_of_visible_for_testing_member
    FlameAudioWrapper.set(_FakeFlameAudioWrapper());
    // ignore: invalid_use_of_visible_for_testing_member
    AudioPoolWrapper.set(_FakeAudioPoolWrapper());

    await (await SharedPreferences.getInstance()).clear();
    await PreferenceManager.get.init();
    await PropertiesManager.get.init();
    await TimeManager.get.init();
    await AudioManager.get.init();
    _isInitialized = true;

    await _startOver(tester, const {});
  }

  @override
  Future<void> show(WidgetTester tester, Map<String, dynamic> capture) async {
    assert(_isInitialized);
    await _startOver(tester, capture);

    switch (capture["screen"] as String) {
      case "menu":
        await _warmUp(tester, capture);
      case "game":
        await _showGame(tester, capture);
      case "targets":
        await _openTargets(tester);
      case "high_score":
        await _showHighScore(tester, capture);
      default:
        throw ArgumentError("Unknown screen ${capture["screen"]}");
    }
  }

  @override
  Future<void> play(
    WidgetTester tester,
    Map<String, dynamic> capture,
    VideoLog log,
  ) async {
    _activeLog = log;
    try {
      switch (capture["scene"] as String) {
        case "gameplay":
          await _playScene(tester, capture, log);
        default:
          throw ArgumentError("Unknown scene ${capture["scene"]}");
      }
    } finally {
      _activeLog = null;
    }
  }

  // Screens.

  /// Shows a run in progress: [capture]'s `hits` correct taps in, then paused.
  Future<void> _showGame(
    WidgetTester tester,
    Map<String, dynamic> capture,
  ) async {
    _world.play();
    await _pumpFor(tester, _playStartDelay);
    await _bot(tester, hits: capture["hits"] as int);
    _world.scrollingPaused = true;
    await settle(tester);
  }

  Future<void> _openTargets(WidgetTester tester) async {
    present(
      tester.element(find.byType(ScrollScaffold).first),
      const TargetAppearancePage(),
    );
    await _pumpFor(tester, _loadDelay);
  }

  /// Plays [capture]'s `hits` correct taps, then ends the run on purpose,
  /// which opens the new high score page.
  Future<void> _showHighScore(
    WidgetTester tester,
    Map<String, dynamic> capture,
  ) async {
    _world.play();
    await _pumpFor(tester, _playStartDelay);
    await _bot(tester, hits: capture["hits"] as int);

    var wrong = _targets()
        .where((e) => e.color != _world.color && _isTappable(e))
        .toList();
    if (wrong.isEmpty) {
      throw StateError("No wrong target to end the run with");
    }
    await _tap(tester, wrong.first);
    await waitUntil(
      tester,
      () => _game!.overlays.isActive(overlayIdContinueOffer),
      description: "the continue offer",
    );
    _world.declineContinue();
    await waitFor(tester, find.byType(NewHighScorePage));
    await _pumpFor(tester, _loadDelay);
  }

  // Videos.

  /// For a clip that starts mid-run: plays [capture]'s `warmupHits` correct
  /// taps, then pauses, so the clip starts with the game already moving fast
  /// and full of targets to tap.
  Future<void> _warmUp(
    WidgetTester tester,
    Map<String, dynamic> capture,
  ) async {
    var hits = capture["warmupHits"] as int?;
    if (hits == null) {
      return;
    }
    _world.play();
    await _pumpFor(tester, _playStartDelay);
    await _bot(tester, hits: hits);
    _world.scrollingPaused = true;
    await settle(tester);
  }

  Future<void> _playScene(
    WidgetTester tester,
    Map<String, dynamic> capture,
    VideoLog log,
  ) async {
    if (capture["warmupHits"] == null) {
      await _pumpFor(
        tester,
        Duration(
          milliseconds: ((capture["menuSeconds"] as num) * 1000).round(),
        ),
      );
      log.event("play");
      _world.play();
      await _pumpFor(tester, _playStartDelay);
    } else {
      log.event("resume");
      _world.scrollingPaused = false;
    }
    var hits = await _bot(
      tester,
      duration: Duration(
        milliseconds: ((capture["seconds"] as num) * 1000).round(),
      ),
      log: log,
    );
    log.event("end", {"hits": hits});
  }

  // The bot.

  /// Plays like a person who's good at the game: taps the matching target
  /// nearest the bottom, again and again. Stops after [hits] correct taps or
  /// [duration], whichever is given, or when the run ends. Returns the number
  /// of taps.
  Future<int> _bot(
    WidgetTester tester, {
    int? hits,
    Duration? duration,
    VideoLog? log,
  }) async {
    var stopwatch = Stopwatch()..start();
    var count = 0;
    var pausedFrames = 0;
    while ((hits == null || count < hits) &&
        (duration == null || stopwatch.elapsed < duration)) {
      if (_game!.overlays.isActive(overlayIdGameOver) ||
          _game!.overlays.isActive(overlayIdContinueOffer)) {
        break;
      }

      // Paused after a miss, until the run ends.
      if (_world.scrollingPaused) {
        await tester.pump(_frame);
        if (++pausedFrames > _maxPausedFrames) {
          break;
        }
        continue;
      }
      pausedFrames = 0;

      var matching =
          _targets()
              .where((e) => e.color == _world.color && _isTappable(e))
              .where(
                (e) =>
                    DateTime.now().difference(_tapped[e] ?? _epoch) >
                    _retapAfter,
              )
              .toList()
            ..sort((a, b) => b.absoluteCenter.y.compareTo(a.absoluteCenter.y));
      if (matching.isEmpty) {
        await tester.pump(_frame);
        continue;
      }

      await _tap(tester, matching.first);
      count++;
      log?.event("tap", {"score": _world.score});
      await _pumpFor(
        tester,
        Duration(
          milliseconds:
              _tapGapMin + _random.nextInt(_tapGapMax - _tapGapMin + 1),
        ),
      );
    }
    return count;
  }

  static final _epoch = DateTime.fromMillisecondsSinceEpoch(0);

  Iterable<Target> _targets() => _game!.descendants().whereType<Target>();

  bool _isTappable(Target target) {
    var y = target.absoluteCenter.y;
    // The scoreboard's widgets float over the top of the screen, and the
    // pause button takes taps there, so targets are only tapped below them.
    return y > (_world.instructionsY ?? _defaultTopMargin) &&
        y < _game!.size.y - _bottomMargin;
  }

  Future<void> _tap(WidgetTester tester, Target target) async {
    _tapped[target] = DateTime.now();
    var center = target.absoluteCenter;
    var score = _world.score;
    _sendTap(tester, Offset(center.x, center.y));
    if (_world.score == score) {
      captureLog(
        "Tap at (${center.x.round()}, ${center.y.round()}) didn't score: "
        "target ${target.color.index}, current ${_world.color.index}, "
        "game ${_game!.size}, paused ${_world.scrollingPaused}",
      );
    }
  }

  /// Taps without [WidgetTester.tapAt], which paints a crosshair over every
  /// tap. Events sent as if from the device aren't painted.
  void _sendTap(WidgetTester tester, Offset position) {
    var binding = tester.binding as LiveTestWidgetsFlutterBinding;
    var propagates = binding.shouldPropagateDevicePointerEvents;
    binding.shouldPropagateDevicePointerEvents = true;
    var pointer = ++_pointer;
    binding.handlePointerEvent(
      PointerDownEvent(pointer: pointer, position: position),
    );
    binding.handlePointerEvent(
      PointerUpEvent(pointer: pointer, position: position),
    );
    binding.shouldPropagateDevicePointerEvents = propagates;
  }

  // Setup.

  /// Applies the seed and [capture]'s overrides, and pumps a new game, on its
  /// main menu.
  Future<void> _startOver(
    WidgetTester tester,
    Map<String, dynamic> capture,
  ) async {
    await tester.pumpWidget(const SizedBox());
    _tapped.clear();
    await _applySeed(capture);

    _game = TapdGame(world: TapdWorld());
    await tester.pumpWidget(TapdGameWidget(_game!));
    await _pumpFor(tester, _loadDelay);
    await settle(tester);
  }

  /// Sets what the player has. [overrides] replace the seed's preferences,
  /// by name.
  Future<void> _applySeed(Map<String, dynamic> overrides) async {
    var json = {
      ...(_seed["preferences"] as Map<String, dynamic>),
      for (var key in _seed["preferences"].keys)
        if (overrides.containsKey(key)) key: overrides[key],
    };
    var prefs = PreferenceManager.get;

    prefs.difficulty = Difficulty.values.byName(json["difficulty"] as String);
    prefs.coins = json["coins"] as int;
    prefs.isMusicOn = json["isMusicOn"] as bool;
    prefs.isSoundOn = json["isSoundOn"] as bool;
    prefs.didOnboard = overrides["didOnboard"] as bool? ?? true;
    prefs.isFpsOn = overrides["fpsOn"] as bool? ?? false;

    prefs.setUnlockedIndexes(PreferenceManager.keyUnlockedPalettes, {
      for (var name in (json["unlockedPalettes"] as List).cast<String>())
        TargetPalette.values.byName(name).index,
    });
    prefs.setUnlockedIndexes(PreferenceManager.keyUnlockedTargetTypes, {
      for (var name in (json["unlockedTargetTypes"] as List).cast<String>())
        TargetType.values.byName(name).index,
    });
    prefs.selectTargetPalette(
      TargetPalette.values.byName(json["palette"] as String),
    );
    prefs.targetType = TargetType.values.byName(json["targetType"] as String);

    // Yesterday's reward was claimed, so today's is waiting.
    var now = TimeManager.get.currentDateTime;
    var today =
        DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    prefs.dailyRewardDay = today - 1;
    prefs.dailyRewardStreak = json["dailyRewardStreak"] as int;

    var stats = _seed["stats"] as Map<String, dynamic>;
    prefs.difficultyStats = {
      for (var difficulty in Difficulty.values)
        difficulty.index: DifficultyStats(
          difficultyIndex: difficulty.index,
          highScore: stats[difficulty.name]["highScore"] as int,
          gamesPlayed: stats[difficulty.name]["gamesPlayed"] as int,
        ),
    };
    // ignore: invalid_use_of_visible_for_testing_member
    StatsManager.suicide();
    await StatsManager.get.init();
  }

  /// Pumps for [duration] of real time, since the game runs live.
  Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
    var end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(_frame);
    }
  }
}

/// Where the fake audio reports what would have been heard, while a video is
/// being recorded. The sounds are mixed in afterwards, since simulators and
/// emulators don't record audio.
VideoLog? _activeLog;

/// RevenueCat as if the device were offline: nothing is configured, so the
/// player has no purchases, and the Remove Ads card has no price to show.
class _OfflinePurchasesWrapper implements PurchasesWrapper {
  static final _error = PlatformException(code: "offline");

  @override
  Future<Offerings> getOfferings() => Future.error(_error);

  @override
  Future<CustomerInfo> getCustomerInfo() => Future.error(_error);

  @override
  void setLogLevel(LogLevel level) {}

  @override
  Future<void> configure(String apiKey) async {}

  @override
  void addCustomerInfoUpdateListener(Function(CustomerInfo) listener) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A banner ad that never loads, so screenshots don't show test ads, and no
/// room is left for it.
class _SilentBannerAdWrapper implements BannerAdWrapper {
  @override
  bool get hidesBanner => true;

  @override
  BannerAd newAd({
    required AdSize size,
    required String adUnitId,
    required BannerAdListener listener,
    required AdRequest request,
  }) => _SilentBannerAd(
    size: size,
    adUnitId: adUnitId,
    listener: listener,
    request: request,
  );

  @override
  Widget newWidget({required AdWithView ad}) => const SizedBox();
}

class _SilentBannerAd extends BannerAd {
  _SilentBannerAd({
    required super.size,
    required super.adUnitId,
    required super.listener,
    required super.request,
  });

  @override
  Future<void> load() async {}
}

class _FakeFlameAudioWrapper implements FlameAudioWrapper {
  @override
  Future<List<Uri>> loadAll(List<String> fileNames) async => [];

  @override
  Future<AudioPlayer> loop(String file, {double volume = 1.0}) async =>
      _FakePlayer(file);

  @override
  AudioCache get audioCache => FlameAudio.audioCache;
}

class _FakeAudioPoolWrapper implements AudioPoolWrapper {
  @override
  Future<AudioPool> create({
    required Source source,
    required int maxPlayers,
    AudioCache? audioCache,
    AudioContext? audioContext,
    int minPlayers = 1,
    PlayerMode playerMode = PlayerMode.mediaPlayer,
  }) async => _FakePool((source as AssetSource).path);
}

class _FakePool implements AudioPool {
  final String file;

  _FakePool(this.file);

  @override
  Future<StopFunction> start({double volume = 1.0}) async {
    _activeLog?.event("sound", {"file": file});
    return () async {};
  }

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePlayer implements AudioPlayer {
  final String file;

  @override
  var state = PlayerState.paused;

  _FakePlayer(this.file);

  @override
  Future<void> resume() async {
    if (state != PlayerState.playing) {
      _activeLog?.event("music", {"file": file, "isOn": true});
    }
    state = PlayerState.playing;
  }

  @override
  Future<void> pause() async {
    if (state == PlayerState.playing) {
      _activeLog?.event("music", {"file": file, "isOn": false});
    }
    state = PlayerState.paused;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
