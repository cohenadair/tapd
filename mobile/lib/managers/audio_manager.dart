import 'dart:async';

import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/wrappers/io_wrapper.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_type.dart';
import 'package:mobile/wrappers/app_lifecycle_wrapper.dart';
import 'package:mobile/wrappers/audio_pool_wrapper.dart';
import 'package:mobile/wrappers/audio_session_wrapper.dart';
import 'package:mobile/wrappers/fgbg_wrapper.dart';
import 'package:mobile/wrappers/flame_audio_wrapper.dart';

class AudioManager {
  static var _instance = AudioManager._();

  static AudioManager get get => _instance;

  @visibleForTesting
  static void set(AudioManager manager) => _instance = manager;

  @visibleForTesting
  static void suicide() => _instance = AudioManager._();

  AudioManager._();

  static const _log = Log("AudioManager");

  static const _fileGame = "bg-game.mp3";
  static const _fileMenu = "bg-menu.mp3";
  static const _fileButtonTap = "button-tap.mp3";
  static const _fileTargetCorrect = "target-correct.mp3";
  static const _fileTargetIncorrect = "target-incorrect.mp3";
  static const _fileJewelShatter = "jewel-shatter.mp3";
  static const _fileFruitSquish = "fruit-squish.mp3";
  static const _filePopupBest = "popup-best.mp3";
  static const _filePopupNice = "popup-nice.mp3";
  static const _filePopupGreat = "popup-great.mp3";
  static const _filePopupAwesome = "popup-awesome.mp3";
  static const _filePopupAmazing = "popup-amazing.mp3";
  static const _filePopupUnstoppable = "popup-unstoppable.mp3";
  static const _filePopupLegendary = "popup-legendary.mp3";

  /// The call of each [TargetType.animals] target, in the same order as the
  /// animals are drawn.
  static const _filesAnimal = [
    "animal-pig.mp3",
    "animal-cat.mp3",
    "animal-duck.mp3",
    "animal-frog.mp3",
    "animal-penguin.mp3",
    "animal-mouse.mp3",
    "animal-dog.mp3",
    "animal-cow.mp3",
  ];

  static const _volumeSoundEffectDefault = 1.0;
  static const _volumeMusicDefault = 0.25;

  /// How long each sound effect's player is held before it's returned to its
  /// pool. Slightly longer than each file, so a sound is never cut off. Only
  /// used on Android, where low latency players never report completion.
  ///
  /// These must be updated when a file changes; a test checks them against
  /// each file's actual length.
  @visibleForTesting
  static const soundEffectDurations = {
    _fileButtonTap: _durationButtonTap,
    _fileTargetCorrect: Duration(milliseconds: 150),
    _fileTargetIncorrect: Duration(milliseconds: 1400),
    _fileJewelShatter: Duration(milliseconds: 950),
    _fileFruitSquish: Duration(milliseconds: 900),
    _filePopupBest: _durationPopupBest,
    _filePopupNice: _durationPopupNice,
    _filePopupGreat: _durationPopupGreat,
    _filePopupAwesome: _durationPopupAwesome,
    _filePopupAmazing: _durationPopupAmazing,
    _filePopupUnstoppable: _durationPopupUnstoppable,
    _filePopupLegendary: _durationPopupLegendary,
    "animal-pig.mp3": Duration(milliseconds: 300),
    "animal-cat.mp3": Duration(milliseconds: 540),
    "animal-duck.mp3": Duration(milliseconds: 280),
    "animal-frog.mp3": Duration(milliseconds: 410),
    "animal-penguin.mp3": Duration(milliseconds: 460),
    "animal-mouse.mp3": Duration(milliseconds: 350),
    "animal-dog.mp3": Duration(milliseconds: 280),
    "animal-cow.mp3": Duration(milliseconds: 590),
  };

  static const _durationButtonTap = Duration(milliseconds: 300);
  static const _durationPopupBest = Duration(milliseconds: 1100);
  static const _durationPopupNice = Duration(milliseconds: 700);
  static const _durationPopupGreat = Duration(milliseconds: 800);
  static const _durationPopupAwesome = Duration(milliseconds: 1050);
  static const _durationPopupAmazing = Duration(milliseconds: 1150);
  static const _durationPopupUnstoppable = Duration(milliseconds: 1550);
  static const _durationPopupLegendary = Duration(milliseconds: 1900);

  /// The number of players preloaded for sound effects that can overlap when
  /// tapped in quick succession. A pool with no free player creates a new one,
  /// then releases it when the sound ends. On Android, both happen on the main
  /// thread, which delays the next tap.
  static const _rapidSoundEffectPlayers = 3;

  /// Like [_rapidSoundEffectPlayers], for sounds long enough that more of them
  /// are playing at once.
  static const _longRapidSoundEffectPlayers = 5;

  /// How long to wait before each retry of a failed session activation. iOS can
  /// briefly refuse one, such as while its audio service restarts.
  static const _sessionRetryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  /// On Android, every player requests audio focus by default, and a music
  /// player that loses focus is paused. Sound effects must not request focus,
  /// otherwise the first one played stops the background music.
  static final _soundEffectContextAndroid = AudioContext(
    android: const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
  );

  late final AudioPlayer _gamePlayer;
  late final AudioPlayer _menuPlayer;
  late final AudioPool _buttonTapPool;
  late final AudioPool _popupBestPool;
  late final AudioPool _popupNicePool;
  late final AudioPool _popupGreatPool;
  late final AudioPool _popupAwesomePool;
  late final AudioPool _popupAmazingPool;
  late final AudioPool _popupUnstoppablePool;
  late final AudioPool _popupLegendaryPool;

  /// The sounds of the chosen type of target, keyed by file. Only these are
  /// loaded, and they're swapped when another type is chosen. A pool is null
  /// if it failed to load.
  final _targetPools = <String, Future<AudioPool?>>{};

  var _gameState = _AudioManagerState.inMenu;

  /// The music player that's currently playing, if any. Each player call is a
  /// blocking platform call on Android's main thread, which also renders
  /// frames, so players are only called when the music actually changes.
  AudioPlayer? _playingPlayer;

  /// Whether music was playing when the app was backgrounded. Music is only
  /// resumed in the foreground if it was, so a paused game stays silent.
  var _wasMusicPlayingWhenBackgrounded = false;

  /// The next retry of a failed session activation, if any.
  Timer? _sessionRetryTimer;

  /// On Android, sound effects use SoundPool (low latency) players. Media
  /// players make several blocking calls per sound on the main thread, which
  /// also renders frames, causing dropped frames when targets are tapped.
  bool get _isLowLatency => IoWrapper.get.isAndroid;

  Future<void> init() async {
    // Before any sound is played. On iOS, a sound played before the session
    // is active can be dropped.
    await _activateSession();

    // Cache the sounds used with every type of target. Target sounds are
    // cached as their pools are created.
    await FlameAudioWrapper.get.loadAll([
      _fileGame,
      _fileMenu,
      _fileButtonTap,
      _filePopupBest,
      _filePopupNice,
      _filePopupGreat,
      _filePopupAwesome,
      _filePopupAmazing,
      _filePopupUnstoppable,
      _filePopupLegendary,
    ]);

    FgbgWrapper.get.stream.listen((type) {
      switch (type) {
        case FGBGType.foreground:
          if (_wasMusicPlayingWhenBackgrounded) {
            resumeMusic();
          }
        case FGBGType.background:
          // The session is activated again when the app resumes.
          _sessionRetryTimer?.cancel();
          _wasMusicPlayingWhenBackgrounded = _playingPlayer != null;
          pauseMusic();
      }
    });

    // Not FgbgWrapper, whose foreground event is sent before iOS lets the app
    // activate its audio session.
    AppLifecycleWrapper.get.listen(onResume: _onAppResumed);

    PreferenceManager.get.stream.listen((key) async {
      if (key == PreferenceManager.keyTargetType) {
        await _loadTargetSounds();
        return;
      }

      if (key == PreferenceManager.keySoundOn) {
        await _activateSession();
        return;
      }

      if (key != PreferenceManager.keyMusicOn) {
        return;
      }

      if (PreferenceManager.get.isMusicOn) {
        await _activateSession();
        resumeMusic();
      } else {
        pauseMusic();
      }
    });

    _gamePlayer = await _createMusicPlayer(_fileGame)
      ..pause();
    _menuPlayer = await _createMusicPlayer(_fileMenu)
      ..pause();

    _buttonTapPool = await _createSoundPool(
      _fileButtonTap,
      players: _rapidSoundEffectPlayers,
    );
    _popupBestPool = await _createSoundPool(_filePopupBest);
    _popupNicePool = await _createSoundPool(_filePopupNice);
    _popupGreatPool = await _createSoundPool(_filePopupGreat);
    _popupAwesomePool = await _createSoundPool(_filePopupAwesome);
    _popupAmazingPool = await _createSoundPool(_filePopupAmazing);
    _popupUnstoppablePool = await _createSoundPool(_filePopupUnstoppable);
    _popupLegendaryPool = await _createSoundPool(_filePopupLegendary);
    await _loadTargetSounds();
  }

  Future<void> _onAppResumed() async {
    await _activateSession();
    // Music resumed before the session was active may not be audible.
    await _playingPlayer?.resume();
  }

  /// iOS deactivates the game's audio session while it's in the background,
  /// and nothing else reactivates it, leaving music and sound effects silent.
  /// Skipped if both are off, since activating stops other apps' audio.
  ///
  /// A failure is retried after each of [_sessionRetryDelays], and is only
  /// logged as an error if every retry fails. [retries] is the number of
  /// retries so far. Returns true if the session was activated.
  Future<bool> _activateSession({int retries = 0}) async {
    _sessionRetryTimer?.cancel();

    if (!IoWrapper.get.isIOS ||
        (!PreferenceManager.get.isMusicOn &&
            !PreferenceManager.get.isSoundOn)) {
      return false;
    }

    try {
      await AudioSessionWrapper.get.activate();
      return true;
    } catch (e, stackTrace) {
      if (retries < _sessionRetryDelays.length) {
        _log.w("Audio session activation failed, retrying: $e");
        _sessionRetryTimer?.cancel();
        _sessionRetryTimer = Timer(
          _sessionRetryDelays[retries],
          () => _retrySession(retries + 1),
        );
      } else {
        _log.e(e,
            reason: "Error activating the audio session",
            stackTrace: stackTrace);
      }
      return false;
    }
  }

  Future<void> _retrySession(int retries) async {
    if (!await _activateSession(retries: retries)) {
      return;
    }
    // Music resumed before the session was active may not be audible, and
    // sounds may have failed to load.
    await _playingPlayer?.resume();
    await _loadTargetSounds();
  }

  VoidCallback onButtonPressed([VoidCallback? callback]) {
    return () {
      _playSound(_buttonTapPool, _durationButtonTap);
      callback?.call();
    };
  }

  Future<void> resumeMusic() async {
    if (!PreferenceManager.get.isMusicOn) {
      return pauseMusic();
    }

    var player = switch (_gameState) {
      _AudioManagerState.inGame => _gamePlayer,
      _AudioManagerState.inMenu => _menuPlayer,
    };
    // A player's state is cached in Dart, so checking it isn't a platform
    // call. It catches a player paused outside of this class, such as when the
    // app loses audio focus.
    if (player == _playingPlayer && player.state == PlayerState.playing) {
      return;
    }

    // Set before pausing, so a call made while pausing sees the new player.
    var previous = _playingPlayer;
    _playingPlayer = player;

    // Stop the other player before resuming the correct one.
    if (previous != null && previous != player) {
      await previous.pause();
    }

    // Another call may have changed or paused the music while pausing.
    if (_playingPlayer != player) {
      return;
    }
    return player.resume();
  }

  Future<void> pauseMusic() async {
    var player = _playingPlayer;
    if (player == null) {
      return;
    }
    _playingPlayer = null;
    return player.pause();
  }

  Future<void> playMenuBackground() {
    _gameState = _AudioManagerState.inMenu;
    return resumeMusic();
  }

  Future<void> playGameBackground() {
    _gameState = _AudioManagerState.inGame;
    return resumeMusic();
  }

  /// Plays the sound of hitting the target for the slot at [index]. Jewels,
  /// fruit, and animals have their own sounds.
  Future<void> playCorrectHit(int index) =>
      switch (PreferenceManager.get.targetType) {
        TargetType.jewels => _playTargetSound(_fileJewelShatter),
        TargetType.fruit => _playTargetSound(_fileFruitSquish),
        TargetType.animals => _playTargetSound(_filesAnimal[index]),
        _ => _playTargetSound(_fileTargetCorrect),
      };

  /// Stops the music as the run is about to end, and plays the failure sound.
  /// Jewels shatter later, with [playBreak].
  ///
  /// [index] is the slot of the target that was tapped, or null if a target was
  /// missed. A tapped animal also makes its call.
  Future<void> playIncorrectHit([int? index]) async {
    await pauseMusic();
    if (index != null &&
        PreferenceManager.get.targetType == TargetType.animals) {
      unawaited(_playTargetSound(_filesAnimal[index]));
    }
    return _playTargetSound(_fileTargetIncorrect);
  }

  /// Plays the sound of the target that ended the run breaking apart, for
  /// targets that break.
  Future<void> playBreak() async {
    if (PreferenceManager.get.targetType != TargetType.jewels) {
      return;
    }
    return _playTargetSound(_fileJewelShatter);
  }

  /// Plays a chime as [popup] appears. A new best, "Nice", "Amazing", and
  /// "Legendary" each have their own; the rest share a cheer.
  Future<void> playPopup(GamePopup popup) => switch (popup) {
        GamePopup.nice => _playSound(_popupNicePool, _durationPopupNice),
        GamePopup.great => _playSound(_popupGreatPool, _durationPopupGreat),
        GamePopup.awesome =>
          _playSound(_popupAwesomePool, _durationPopupAwesome),
        GamePopup.amazing =>
          _playSound(_popupAmazingPool, _durationPopupAmazing),
        GamePopup.unstoppable =>
          _playSound(_popupUnstoppablePool, _durationPopupUnstoppable),
        GamePopup.legendary =>
          _playSound(_popupLegendaryPool, _durationPopupLegendary),
        GamePopup.newBest => _playSound(_popupBestPool, _durationPopupBest),
      };

  /// Plays a fanfare as the player claims a reward, such as the daily
  /// reward. Shares the new best's fanfare.
  Future<void> playReward() => _playSound(_popupBestPool, _durationPopupBest);

  /// The sounds the chosen type of target makes.
  List<String> get _targetFiles => switch (PreferenceManager.get.targetType) {
        TargetType.jewels => const [_fileJewelShatter, _fileTargetIncorrect],
        TargetType.fruit => const [_fileFruitSquish, _fileTargetIncorrect],
        TargetType.animals => const [..._filesAnimal, _fileTargetIncorrect],
        _ => const [_fileTargetCorrect, _fileTargetIncorrect],
      };

  /// Loads the chosen type's sounds, and unloads any it doesn't make.
  Future<void> _loadTargetSounds() async {
    var files = _targetFiles;
    var unused =
        _targetPools.keys.where((file) => !files.contains(file)).toList();
    await Future.wait([
      for (var file in unused) _unload(_targetPools.remove(file)!),
      for (var file in files) _targetPool(file),
    ]);
  }

  Future<void> _unload(Future<AudioPool?> pool) async =>
      (await pool)?.dispose();

  /// The pool for [file], loading it if necessary.
  Future<AudioPool?> _targetPool(String file) =>
      _targetPools[file] ??= _createTargetPool(file);

  Future<AudioPool?> _createTargetPool(String file) async {
    try {
      return await _createSoundPool(file, players: _targetPlayers(file));
    } catch (e, stackTrace) {
      _log.e(e, reason: "Error loading $file", stackTrace: stackTrace);
      // Removed, so it's tried again the next time it's played.
      unawaited(_targetPools.remove(file));
      return null;
    }
  }

  int _targetPlayers(String file) => switch (file) {
        _fileJewelShatter => _longRapidSoundEffectPlayers,
        _fileTargetIncorrect => 1,
        // Including animals: one target is often tapped many times in a row.
        _ => _rapidSoundEffectPlayers,
      };

  Future<void> _playTargetSound(String file) async {
    var pool = await _targetPool(file);
    if (pool == null) {
      return;
    }
    return _playSound(pool, soundEffectDurations[file]!);
  }

  Future<void> _playSound(
    AudioPool pool,
    Duration duration, {
    double volume = _volumeSoundEffectDefault,
  }) async {
    if (!PreferenceManager.get.isSoundOn) {
      return;
    }
    var stop = await pool.start(volume: volume);

    // Low latency players never report completion, so the pool can't return
    // them on its own.
    if (_isLowLatency) {
      Timer(duration, stop);
    }
  }

  Future<AudioPool> _createSoundPool(String file, {int players = 1}) =>
      AudioPoolWrapper.get.create(
        source: AssetSource(file),
        audioCache: FlameAudioWrapper.get.audioCache,
        minPlayers: players,
        maxPlayers: players,
        playerMode:
            _isLowLatency ? PlayerMode.lowLatency : PlayerMode.mediaPlayer,
        audioContext:
            IoWrapper.get.isAndroid ? _soundEffectContextAndroid : null,
      );

  Future<AudioPlayer> _createMusicPlayer(String file) =>
      FlameAudioWrapper.get.loop(file, volume: _volumeMusicDefault);
}

enum _AudioManagerState {
  inGame,
  inMenu,
}
