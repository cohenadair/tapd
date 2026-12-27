import 'dart:async';
import 'dart:io';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_type.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;
  late MockAudioPool buttonTapPool;
  late MockAudioPool targetCorrectPool;
  late MockAudioPool targetIncorrectPool;
  late MockAudioPool jewelShatterPool;
  late MockAudioPool fruitSquishPool;
  late MockAudioPool popupBestPool;
  late MockAudioPool popupNicePool;
  late MockAudioPool popupGreatPool;
  late MockAudioPool popupAwesomePool;
  late MockAudioPool popupAmazingPool;
  late MockAudioPool popupUnstoppablePool;
  late MockAudioPool popupLegendaryPool;
  late Map<String, MockAudioPool> animalPools;
  late MockAudioPlayer gamePlayer;
  late MockAudioPlayer menuPlayer;

  MockAudioPool stubAudioPool() {
    var result = MockAudioPool();
    when(result.start(volume: anyNamed("volume")))
        .thenAnswer((_) => Future.value(() async {}));
    when(result.dispose()).thenAnswer((_) async {});
    return result;
  }

  MockAudioPlayer stubAudioPlayer() {
    var result = MockAudioPlayer();
    var state = PlayerState.stopped;
    when(result.state).thenAnswer((_) => state);
    when(result.pause()).thenAnswer((_) async => state = PlayerState.paused);
    when(result.resume()).thenAnswer((_) async => state = PlayerState.playing);
    return result;
  }

  Future<void> initAudioManager() async {
    await AudioManager.get.init();
    verify(gamePlayer.pause()).called(1);
    verify(menuPlayer.pause()).called(1);
  }

  /// Starts the menu music, then clears the player interactions so tests only
  /// verify what happens after it.
  Future<void> playMenuMusic() async {
    await AudioManager.get.playMenuBackground();
    verify(menuPlayer.resume()).called(1);
    clearInteractions(menuPlayer);
    clearInteractions(gamePlayer);
  }

  void verifyNoMusicCalls() {
    verifyNever(menuPlayer.pause());
    verifyNever(menuPlayer.resume());
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  }

  void verifySoundPoolCreated(String file, int players) {
    verify(managers.audioPoolWrapper.create(
      source: argThat(
        predicate<AssetSource>((source) => source.path == file),
        named: "source",
      ),
      minPlayers: players,
      maxPlayers: players,
      playerMode: anyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: anyNamed("audioContext"),
    )).called(1);
  }

  List<dynamic> capturePlayerModes() {
    return verify(managers.audioPoolWrapper.create(
      source: anyNamed("source"),
      minPlayers: anyNamed("minPlayers"),
      maxPlayers: anyNamed("maxPlayers"),
      playerMode: captureAnyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: anyNamed("audioContext"),
    )).captured;
  }

  setUp(() {
    managers = StubbedManagers();
    when(managers.preferenceManager.targetType).thenReturn(TargetType.colors);
    buttonTapPool = stubAudioPool();
    targetCorrectPool = stubAudioPool();
    targetIncorrectPool = stubAudioPool();
    jewelShatterPool = stubAudioPool();
    fruitSquishPool = stubAudioPool();
    popupBestPool = stubAudioPool();
    popupNicePool = stubAudioPool();
    popupGreatPool = stubAudioPool();
    popupAwesomePool = stubAudioPool();
    popupAmazingPool = stubAudioPool();
    popupUnstoppablePool = stubAudioPool();
    popupLegendaryPool = stubAudioPool();
    animalPools = {};
    gamePlayer = stubAudioPlayer();
    menuPlayer = stubAudioPlayer();

    when(managers.flameAudioWrapper.loadAll(any))
        .thenAnswer((_) => Future.value([]));

    when(managers.flameAudioWrapper.audioCache).thenReturn(MockAudioCache());
    when(managers.audioPoolWrapper.create(
      source: anyNamed("source"),
      minPlayers: anyNamed("minPlayers"),
      maxPlayers: anyNamed("maxPlayers"),
      playerMode: anyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: anyNamed("audioContext"),
    )).thenAnswer((invocation) {
      var fileName = (invocation.namedArguments[#source] as AssetSource).path;
      switch (fileName) {
        case "button-tap.mp3":
          return Future.value(buttonTapPool);
        case "target-correct.mp3":
          return Future.value(targetCorrectPool);
        case "target-incorrect.mp3":
          return Future.value(targetIncorrectPool);
        case "jewel-shatter.mp3":
          return Future.value(jewelShatterPool);
        case "fruit-squish.mp3":
          return Future.value(fruitSquishPool);
        case "popup-best.mp3":
          return Future.value(popupBestPool);
        case "popup-nice.mp3":
          return Future.value(popupNicePool);
        case "popup-great.mp3":
          return Future.value(popupGreatPool);
        case "popup-awesome.mp3":
          return Future.value(popupAwesomePool);
        case "popup-amazing.mp3":
          return Future.value(popupAmazingPool);
        case "popup-unstoppable.mp3":
          return Future.value(popupUnstoppablePool);
        case "popup-legendary.mp3":
          return Future.value(popupLegendaryPool);
        default:
          if (fileName.startsWith("animal-")) {
            return Future.value(animalPools[fileName] = stubAudioPool());
          }
          fail("Unknown audio pool file name: $fileName");
      }
    });
    when(managers.flameAudioWrapper.loop(
      any,
      volume: anyNamed("volume"),
    )).thenAnswer((invocation) {
      var fileName = invocation.positionalArguments.first;
      switch (fileName) {
        case "bg-game.mp3":
          return Future.value(gamePlayer);
        case "bg-menu.mp3":
          return Future.value(menuPlayer);
        default:
          fail("Unknown audio player file name: $fileName");
      }
    });

    when(managers.fgbgWrapper.stream).thenAnswer((_) => const Stream.empty());

    when(managers.preferenceManager.stream)
        .thenAnswer((_) => const Stream.empty());
    when(managers.preferenceManager.isMusicOn).thenReturn(true);
    when(managers.preferenceManager.isSoundOn).thenReturn(true);

    when(managers.ioWrapper.isAndroid).thenReturn(false);

    AudioManager.suicide();
  });

  test("Sound effects don't request audio focus on Android", () async {
    when(managers.ioWrapper.isAndroid).thenReturn(true);

    await initAudioManager();

    var contexts = verify(managers.audioPoolWrapper.create(
      source: anyNamed("source"),
      minPlayers: anyNamed("minPlayers"),
      maxPlayers: anyNamed("maxPlayers"),
      playerMode: anyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: captureAnyNamed("audioContext"),
    )).captured;
    expect(contexts.length, 10);
    for (var context in contexts) {
      expect(
        (context as AudioContext).android.audioFocus,
        AndroidAudioFocus.none,
      );
    }
  });

  test("Sound effects use the default audio context on iOS", () async {
    await initAudioManager();

    var contexts = verify(managers.audioPoolWrapper.create(
      source: anyNamed("source"),
      minPlayers: anyNamed("minPlayers"),
      maxPlayers: anyNamed("maxPlayers"),
      playerMode: anyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: captureAnyNamed("audioContext"),
    )).captured;
    expect(contexts.length, 10);
    expect(contexts.every((context) => context == null), isTrue);
  });

  test("Sound effects use low latency players on Android", () async {
    when(managers.ioWrapper.isAndroid).thenReturn(true);
    await initAudioManager();

    var modes = capturePlayerModes();
    expect(modes.length, 10);
    expect(modes.every((mode) => mode == PlayerMode.lowLatency), isTrue);
  });

  test("Sound effects use media players on iOS", () async {
    await initAudioManager();

    var modes = capturePlayerModes();
    expect(modes.length, 10);
    expect(modes.every((mode) => mode == PlayerMode.mediaPlayer), isTrue);
  });

  test("Sound effect player is returned to its pool after playing on Android",
      () async {
    when(managers.ioWrapper.isAndroid).thenReturn(true);
    var stopped = false;
    when(targetCorrectPool.start(volume: anyNamed("volume")))
        .thenAnswer((_) => Future.value(() async => stopped = true));

    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    expect(stopped, isFalse);

    await Future.delayed(const Duration(milliseconds: 200));
    expect(stopped, isTrue);
  });

  test("Sound effect player isn't stopped manually on iOS", () async {
    var stopped = false;
    when(targetCorrectPool.start(volume: anyNamed("volume")))
        .thenAnswer((_) => Future.value(() async => stopped = true));

    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    await Future.delayed(const Duration(milliseconds: 200));

    expect(stopped, isFalse);
  });

  test("Rapid sound effects preload players so taps don't create new ones",
      () async {
    await initAudioManager();
    verifySoundPoolCreated("button-tap.mp3", 3);
    verifySoundPoolCreated("target-correct.mp3", 3);
  });

  test("Fruit sounds preload rapid players", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.fruit);
    await initAudioManager();
    verifySoundPoolCreated("fruit-squish.mp3", 3);
  });

  test("Jewel sounds preload extra players since they're long", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.jewels);
    await initAudioManager();
    verifySoundPoolCreated("jewel-shatter.mp3", 5);
  });

  test("Other sound effects preload a single player", () async {
    await initAudioManager();
    verifySoundPoolCreated("target-incorrect.mp3", 1);
    verifySoundPoolCreated("popup-best.mp3", 1);
  });

  test("Music is paused when app is backgrounded", () async {
    var controller = StreamController<FGBGType>.broadcast();
    when(managers.fgbgWrapper.stream).thenAnswer((_) => controller.stream);

    await initAudioManager();
    await playMenuMusic();
    controller.add(FGBGType.background);
    await Future.delayed(const Duration(milliseconds: 50));

    verify(menuPlayer.pause()).called(1);
    verifyNever(menuPlayer.resume());
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("Music is resumed when app is foregrounded", () async {
    var controller = StreamController<FGBGType>.broadcast();
    when(managers.fgbgWrapper.stream).thenAnswer((_) => controller.stream);

    await initAudioManager();
    await playMenuMusic();
    controller.add(FGBGType.background);
    await Future.delayed(const Duration(milliseconds: 50));
    controller.add(FGBGType.foreground);
    await Future.delayed(const Duration(milliseconds: 50));

    verify(menuPlayer.pause()).called(1);
    verify(menuPlayer.resume()).called(1);
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("Paused music stays paused when app is foregrounded", () async {
    var controller = StreamController<FGBGType>.broadcast();
    when(managers.fgbgWrapper.stream).thenAnswer((_) => controller.stream);

    await initAudioManager();
    await AudioManager.get.playGameBackground();
    await AudioManager.get.pauseMusic();
    clearInteractions(menuPlayer);
    clearInteractions(gamePlayer);

    controller.add(FGBGType.background);
    await Future.delayed(const Duration(milliseconds: 50));
    controller.add(FGBGType.foreground);
    await Future.delayed(const Duration(milliseconds: 50));

    verifyNoMusicCalls();
  });

  Future<void> resumeApp() async {
    var onResume = verify(managers.appLifecycleWrapper
            .listen(onResume: captureAnyNamed("onResume")))
        .captured
        .single as void Function();
    onResume();
    await Future.delayed(const Duration(milliseconds: 50));
  }

  test("Resuming the app on iOS activates the session and music", () async {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    await initAudioManager();
    await playMenuMusic();
    await resumeApp();

    verifyInOrder([
      managers.audioSessionWrapper.activate(),
      menuPlayer.resume(),
    ]);
  });

  test("Resuming the app leaves paused music paused", () async {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    await initAudioManager();
    clearInteractions(managers.audioSessionWrapper);
    await resumeApp();

    verify(managers.audioSessionWrapper.activate()).called(1);
    verifyNoMusicCalls();
  });

  test("Session isn't activated if music and sound are off", () async {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    when(managers.preferenceManager.isMusicOn).thenReturn(false);
    when(managers.preferenceManager.isSoundOn).thenReturn(false);
    await initAudioManager();
    await resumeApp();
    verifyNever(managers.audioSessionWrapper.activate());
  });

  test("Session isn't activated on Android", () async {
    when(managers.ioWrapper.isIOS).thenReturn(false);
    await initAudioManager();
    await resumeApp();
    verifyNever(managers.audioSessionWrapper.activate());
  });

  test("A session activation error doesn't stop music resuming", () async {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    when(managers.audioSessionWrapper.activate())
        .thenAnswer((_) => Future.error(Exception("Busy")));
    await initAudioManager();
    await playMenuMusic();
    await resumeApp();
    verify(menuPlayer.resume()).called(1);
  });

  /// Makes the next [count] loads of the correct hit sound fail.
  void failCorrectHitLoads(int count) {
    var failures = count;
    when(managers.audioPoolWrapper.create(
      source: argThat(
        predicate<AssetSource>((source) => source.path == "target-correct.mp3"),
        named: "source",
      ),
      minPlayers: anyNamed("minPlayers"),
      maxPlayers: anyNamed("maxPlayers"),
      playerMode: anyNamed("playerMode"),
      audioCache: anyNamed("audioCache"),
      audioContext: anyNamed("audioContext"),
    )).thenAnswer((_) => failures-- > 0
        ? Future.error(Exception("No players"))
        : Future.value(targetCorrectPool));
  }

  /// Fails the first [failures] session activations.
  void failActivations(int failures) {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    when(managers.audioSessionWrapper.activate()).thenAnswer((_) =>
        failures-- > 0 ? Future.error(Exception("Busy")) : Future.value());
  }

  testWidgets("A failed session activation is retried and restarts music",
      (tester) async {
    failActivations(1);
    await AudioManager.get.init();
    await AudioManager.get.playMenuBackground();
    clearInteractions(menuPlayer);
    clearInteractions(managers.audioSessionWrapper);

    await tester.pump(const Duration(seconds: 1));
    verify(managers.audioSessionWrapper.activate()).called(1);
    verify(menuPlayer.resume()).called(1);

    // No more retries after one succeeds.
    await tester.pump(const Duration(minutes: 1));
    verifyNever(managers.audioSessionWrapper.activate());
  });

  testWidgets("Retrying the session leaves paused music paused",
      (tester) async {
    failActivations(1);
    await AudioManager.get.init();
    clearInteractions(menuPlayer);
    clearInteractions(gamePlayer);

    await tester.pump(const Duration(seconds: 1));
    verify(managers.audioSessionWrapper.activate()).called(2);
    verifyNoMusicCalls();
  });

  testWidgets("Session activation stops retrying after the last delay",
      (tester) async {
    failActivations(100);
    await AudioManager.get.init();
    await tester.pump(const Duration(minutes: 1));
    verify(managers.audioSessionWrapper.activate()).called(4);
  });

  testWidgets("Session isn't retried if music and sound are turned off",
      (tester) async {
    failActivations(1);
    await AudioManager.get.init();
    when(managers.preferenceManager.isMusicOn).thenReturn(false);
    when(managers.preferenceManager.isSoundOn).thenReturn(false);

    await tester.pump(const Duration(minutes: 1));
    verify(managers.audioSessionWrapper.activate()).called(1);
  });

  testWidgets("Resuming the app replaces a pending session retry",
      (tester) async {
    failActivations(1);
    await AudioManager.get.init();
    var onResume = verify(managers.appLifecycleWrapper
            .listen(onResume: captureAnyNamed("onResume")))
        .captured
        .single as void Function();
    onResume();

    await tester.pump(const Duration(minutes: 1));
    verify(managers.audioSessionWrapper.activate()).called(2);
  });

  testWidgets("Backgrounding the app cancels a session retry", (tester) async {
    var controller = StreamController<FGBGType>.broadcast();
    when(managers.fgbgWrapper.stream).thenAnswer((_) => controller.stream);
    failActivations(1);
    await AudioManager.get.init();
    controller.add(FGBGType.background);

    await tester.pump(const Duration(minutes: 1));
    verify(managers.audioSessionWrapper.activate()).called(1);
  });

  testWidgets(
      "Sounds that failed to load are loaded when a session retry works",
      (tester) async {
    failActivations(1);
    failCorrectHitLoads(1);
    await AudioManager.get.init();
    clearInteractions(managers.audioPoolWrapper);

    await tester.pump(const Duration(seconds: 1));
    verifySoundPoolCreated("target-correct.mp3", 3);
  });

  for (var key in [
    PreferenceManager.keyMusicOn,
    PreferenceManager.keySoundOn
  ]) {
    test("Changing $key activates the session", () async {
      var controller = StreamController<String>.broadcast();
      when(managers.preferenceManager.stream)
          .thenAnswer((_) => controller.stream);
      when(managers.ioWrapper.isIOS).thenReturn(true);

      await initAudioManager();
      clearInteractions(managers.audioSessionWrapper);
      controller.add(key);
      await Future.delayed(const Duration(milliseconds: 50));

      verify(managers.audioSessionWrapper.activate()).called(1);
    });
  }

  test("Tapping the wrong animal plays its call and the failure sound",
      () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.animals);
    await initAudioManager();
    await AudioManager.get.playIncorrectHit(1);
    await Future.delayed(const Duration(milliseconds: 50));

    verify(animalPools["animal-cat.mp3"]!.start(volume: anyNamed("volume")))
        .called(1);
    verify(targetIncorrectPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("Missing an animal only plays the failure sound", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.animals);
    await initAudioManager();
    await AudioManager.get.playIncorrectHit();

    for (var pool in animalPools.values) {
      verifyNever(pool.start(volume: anyNamed("volume")));
    }
    verify(targetIncorrectPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("Non-music preferences update is a no-op", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);

    await initAudioManager();
    when(managers.preferenceManager.isMusicOn).thenReturn(true);
    controller.add(PreferenceManager.keyDifficulty);
    await Future.delayed(const Duration(milliseconds: 50));

    verifyNever(menuPlayer.resume());
    verifyNever(gamePlayer.resume());
  });

  test("Music is paused when turned off in preferences", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    when(managers.preferenceManager.isMusicOn).thenReturn(true);

    await initAudioManager();
    await playMenuMusic();
    when(managers.preferenceManager.isMusicOn).thenReturn(false);
    controller.add(PreferenceManager.keyMusicOn);
    await Future.delayed(const Duration(milliseconds: 50));

    verify(menuPlayer.pause()).called(1);
    verifyNever(menuPlayer.resume());
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("Music is resumed when turned on in preferences", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    when(managers.preferenceManager.isMusicOn).thenReturn(false);

    await initAudioManager();
    when(managers.preferenceManager.isMusicOn).thenReturn(true);
    controller.add(PreferenceManager.keyMusicOn);
    await Future.delayed(const Duration(milliseconds: 50));

    verifyNever(menuPlayer.pause());
    verify(menuPlayer.resume()).called(1);
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("onButtonPressed plays sound and relays input", () async {
    await initAudioManager();

    var called = false;
    var callback = AudioManager.get.onButtonPressed(() => called = true);
    callback();

    expect(called, true);
    verify(buttonTapPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("resumeMusic in game", () async {
    await initAudioManager();

    await AudioManager.get.playGameBackground();
    verifyNever(menuPlayer.pause());
    verifyNever(menuPlayer.resume());
    verify(gamePlayer.resume()).called(1);
    verifyNever(gamePlayer.pause());
  });

  test("resumeMusic in menu", () async {
    await initAudioManager();

    await AudioManager.get.playMenuBackground();
    verify(menuPlayer.resume()).called(1);
    verifyNever(menuPlayer.pause());
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("resumeMusic pauses the other player", () async {
    await initAudioManager();
    await playMenuMusic();

    await AudioManager.get.playGameBackground();
    verify(menuPlayer.pause()).called(1);
    verify(gamePlayer.resume()).called(1);
  });

  test("resumeMusic is a no-op if the player is already playing", () async {
    await initAudioManager();
    await playMenuMusic();

    await AudioManager.get.resumeMusic();
    verifyNoMusicCalls();
  });

  test("resumeMusic resumes a player paused outside of AudioManager", () async {
    await initAudioManager();
    await playMenuMusic();

    // Simulates the platform pausing the player, such as on audio focus loss.
    when(menuPlayer.state).thenReturn(PlayerState.paused);

    await AudioManager.get.resumeMusic();
    verify(menuPlayer.resume()).called(1);
    verifyNever(gamePlayer.pause());
    verifyNever(gamePlayer.resume());
  });

  test("Overlapping resumeMusic calls leave only the last player playing",
      () async {
    await initAudioManager();
    await playMenuMusic();

    // Holds the menu player's pause, so the next call starts while the first
    // is still pausing.
    var pauseCompleter = Completer<void>();
    when(menuPlayer.pause()).thenAnswer((_) => pauseCompleter.future);

    var toGame = AudioManager.get.playGameBackground();
    var toMenu = AudioManager.get.playMenuBackground();
    pauseCompleter.complete();
    await Future.wait([toGame, toMenu]);

    verifyNever(gamePlayer.resume());
    verify(menuPlayer.resume()).called(1);
  });

  test("Sound effect durations cover each file", () async {
    for (var MapEntry(key: file, value: duration)
        in AudioManager.soundEffectDurations.entries) {
      var info = await Process.run("afinfo", ["assets/audio/$file"]);
      var seconds = double.parse(RegExp(r"estimated duration: ([\d.]+)")
          .firstMatch(info.stdout as String)!
          .group(1)!);
      expect(duration.inMicroseconds, greaterThan(seconds * 1000000),
          reason: file);
    }
  }, skip: Platform.isMacOS ? false : "Requires macOS's afinfo");

  test("pauseMusic pauses the playing player", () async {
    await initAudioManager();
    await playMenuMusic();

    await AudioManager.get.pauseMusic();
    verify(menuPlayer.pause()).called(1);
    verifyNever(gamePlayer.pause());
  });

  test("pauseMusic is a no-op if nothing is playing", () async {
    await initAudioManager();

    await AudioManager.get.pauseMusic();
    verifyNoMusicCalls();
  });

  test("resumeMusic resumes after pauseMusic", () async {
    await initAudioManager();
    await playMenuMusic();
    await AudioManager.get.pauseMusic();

    await AudioManager.get.resumeMusic();
    verify(menuPlayer.resume()).called(1);
  });

  test("Sound not played when turned off", () async {
    when(managers.preferenceManager.isSoundOn).thenReturn(false);

    await initAudioManager();

    var called = false;
    var callback = AudioManager.get.onButtonPressed(() => called = true);
    callback();

    expect(called, true);
    verifyNever(buttonTapPool.start(volume: anyNamed("volume")));
  });

  test("Music not played when turned off", () async {
    when(managers.preferenceManager.isMusicOn).thenReturn(false);

    await initAudioManager();
    await AudioManager.get.playGameBackground();

    verifyNoMusicCalls();
  });

  test("resumeMusic pauses music that's playing after it's turned off",
      () async {
    await initAudioManager();
    await playMenuMusic();
    when(managers.preferenceManager.isMusicOn).thenReturn(false);

    await AudioManager.get.resumeMusic();
    verify(menuPlayer.pause()).called(1);
    verifyNever(menuPlayer.resume());
  });

  test("Incorrect hit pauses music", () async {
    await initAudioManager();
    await playMenuMusic();
    await AudioManager.get.playIncorrectHit();

    verify(menuPlayer.pause()).called(1);
    verify(targetIncorrectPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("Correct hit plays right sound", () async {
    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    verify(targetCorrectPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("Correct hit on a jewel plays the shatter sound", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.jewels);
    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    verify(jewelShatterPool.start(volume: anyNamed("volume"))).called(1);
    verifyNever(targetCorrectPool.start(volume: anyNamed("volume")));
  });

  test("Correct hit on fruit plays the squish sound", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.fruit);
    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    verify(fruitSquishPool.start(volume: anyNamed("volume"))).called(1);
    verifyNever(targetCorrectPool.start(volume: anyNamed("volume")));
  });

  test("Correct hit on an animal plays that animal's call", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.animals);
    await initAudioManager();
    await AudioManager.get.playCorrectHit(1);
    verify(animalPools["animal-cat.mp3"]!.start(volume: anyNamed("volume")))
        .called(1);
    verifyNever(
        animalPools["animal-pig.mp3"]!.start(volume: anyNamed("volume")));
    verifyNever(targetCorrectPool.start(volume: anyNamed("volume")));
  });

  test("Animal calls load at startup if animals are chosen", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.animals);
    await initAudioManager();
    expect(animalPools.length, 8);
  });

  test("Animal calls aren't loaded for other targets", () async {
    await initAudioManager();
    expect(animalPools, isEmpty);
  });

  test("Animal calls load once when animals are chosen later", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    await initAudioManager();
    clearInteractions(managers.audioPoolWrapper);

    when(managers.preferenceManager.targetType).thenReturn(TargetType.animals);
    controller.add(PreferenceManager.keyTargetType);
    controller.add(PreferenceManager.keyTargetType);
    await Future.delayed(const Duration(milliseconds: 50));

    expect(capturePlayerModes().length, 8);
    verifyNever(menuPlayer.resume());
  });

  Future<void> changeTargetType(
      StreamController<String> controller, TargetType type) async {
    when(managers.preferenceManager.targetType).thenReturn(type);
    controller.add(PreferenceManager.keyTargetType);
    await Future.delayed(const Duration(milliseconds: 50));
  }

  test("Choosing another target unloads sounds it doesn't make", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    await initAudioManager();

    await changeTargetType(controller, TargetType.jewels);

    verify(targetCorrectPool.dispose()).called(1);
    verifyNever(targetIncorrectPool.dispose());
    verifyNever(buttonTapPool.dispose());
    verifySoundPoolCreated("jewel-shatter.mp3", 5);
  });

  test("Sounds shared with the new target stay loaded", () async {
    var controller = StreamController<String>.broadcast();
    when(managers.preferenceManager.stream)
        .thenAnswer((_) => controller.stream);
    await initAudioManager();

    await changeTargetType(controller, TargetType.fruit);

    verify(targetCorrectPool.dispose()).called(1);
    verifyNever(targetIncorrectPool.dispose());
    verifySoundPoolCreated("target-incorrect.mp3", 1);
  });

  test("A sound that failed to load is tried again when played", () async {
    failCorrectHitLoads(1);
    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    verify(targetCorrectPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("A sound that can't be loaded is skipped", () async {
    failCorrectHitLoads(2);
    await initAudioManager();
    await AudioManager.get.playCorrectHit(0);
    verifyNever(targetCorrectPool.start(volume: anyNamed("volume")));
  });

  test("Incorrect hit on a jewel pauses music and plays the failure sound",
      () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.jewels);
    await initAudioManager();
    await playMenuMusic();
    await AudioManager.get.playIncorrectHit();
    verify(menuPlayer.pause()).called(1);
    verify(targetIncorrectPool.start(volume: anyNamed("volume"))).called(1);
    verifyNever(jewelShatterPool.start(volume: anyNamed("volume")));
  });

  test("The session is activated on iOS before any sound is loaded", () async {
    when(managers.ioWrapper.isIOS).thenReturn(true);
    await initAudioManager();
    verify(managers.audioSessionWrapper.activate()).called(1);
  });

  test("Breaking a jewel plays the shatter sound", () async {
    when(managers.preferenceManager.targetType).thenReturn(TargetType.jewels);
    await initAudioManager();
    await AudioManager.get.playBreak();
    verify(jewelShatterPool.start(volume: anyNamed("volume"))).called(1);
  });

  test("Breaking other targets is silent", () async {
    await initAudioManager();
    await AudioManager.get.playBreak();
    verifyNever(jewelShatterPool.start(volume: anyNamed("volume")));
  });

  test("Each popup plays its own sound", () async {
    await initAudioManager();
    var pools = {
      GamePopup.nice: popupNicePool,
      GamePopup.great: popupGreatPool,
      GamePopup.awesome: popupAwesomePool,
      GamePopup.amazing: popupAmazingPool,
      GamePopup.unstoppable: popupUnstoppablePool,
      GamePopup.legendary: popupLegendaryPool,
      GamePopup.newBest: popupBestPool,
    };

    for (var popup in GamePopup.values) {
      await AudioManager.get.playPopup(popup);
    }

    for (var pool in pools.values) {
      verify(pool.start(volume: anyNamed("volume"))).called(1);
    }
  });

  test("Rewards play the new best's fanfare", () async {
    await initAudioManager();
    await AudioManager.get.playReward();
    verify(popupBestPool.start(volume: anyNamed("volume"))).called(1);
  });
}
