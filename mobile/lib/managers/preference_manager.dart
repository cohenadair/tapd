import 'dart:convert';

import 'package:adair_flutter_lib/managers/shared_preference_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_type.dart';

class PreferenceManager extends SharedPreferenceManager {
  static var _instance = PreferenceManager._();

  static PreferenceManager get get => _instance;

  @visibleForTesting
  static void set(PreferenceManager manager) => _instance = manager;

  @visibleForTesting
  static void suicide() => _instance = PreferenceManager._();

  PreferenceManager._();

  static const keyDifficulty = "difficulty";
  static const keyColorIndex = "color_index";
  static const keyUserName = "user_name";
  static const keyUserEmail = "user_email";
  static const keyMusicOn = "is_music_on";
  static const keySoundOn = "is_sound_on";

  /// Not the key of the "Show FPS" setting players used to have, so anyone
  /// who turned it on isn't left unable to turn it off.
  static const keyFpsOn = "preferenceKeyDeveloperFpsOn";
  static const keyDifficultyStats = "difficulty_stats";
  static const keyDidOnboard = "did_onboard_user";
  static const keyTargetPalette = "target_palette";
  static const keyCustomColors = "custom_colors";
  static const keyTargetType = "target_type";
  static const keyCoins = "coins";
  static const keyUnlockedPalettes = "unlocked_palettes";
  static const keyUnlockedTargetTypes = "unlocked_target_types";
  static const keyDailyRewardDay = "daily_reward_day";
  static const keyDailyRewardStreak = "daily_reward_streak";
  static const keyDailyRewardTimestamp = "daily_reward_timestamp";
  static const keyRewardIntervalMinutes = "developer_reward_interval_minutes";
  static const keyScoreMultiplier = "developer_score_multiplier";
  static const keyDailyRewardRemindersOn = "daily_reward_reminders_on";

  /// The key previously used to store the number of lives a player had. It is
  /// only referenced to clear stale values left over from before lives were
  /// removed, and can be deleted once enough releases have shipped.
  static const _legacyKeyLives = "lives";

  /// Cached [targetColors]; null until read, and after it changes.
  List<Color>? _targetColors;

  /// Cached [targetSkin]; null until read, and after it changes.
  TargetSkin? _targetSkin;

  @override
  Future<void> init() async {
    await super.init();
    await putLocal(_legacyKeyLives, null);
  }

  Difficulty get difficulty =>
      Difficulty.values[preferences[keyDifficulty] ?? Difficulty.normal.index];

  set difficulty(Difficulty value) => put(keyDifficulty, value.index);

  /// The chosen target, which is kept whatever the difficulty, but only
  /// used in a difficulty that allows one. See [fixedColorIndex].
  int? get colorIndex => preferences[keyColorIndex];

  /// The chosen target, if the player's difficulty allows one; otherwise
  /// null, meaning targets are random.
  int? get fixedColorIndex => difficulty.canChooseColor ? colorIndex : null;

  set colorIndex(int? value) => put(keyColorIndex, value);

  TargetPalette get targetPalette => _enumValue(
      keyTargetPalette, TargetPalette.values, TargetPalette.standard);

  /// The player's custom target colors, or null if they haven't made any, or
  /// the stored colors are invalid.
  List<Color>? get customColors {
    var values = stringList(keyCustomColors);
    if (values.length != TargetPalette.colorCount) {
      return null;
    }

    var colors = values.map(int.tryParse).toList();
    return colors.contains(null)
        ? null
        : colors.map((value) => Color(value!)).toList();
  }

  /// The colors targets are painted with, from the selected palette. Read for
  /// every target the game paints, so it's cached until the palette or
  /// custom colors change.
  ///
  /// Falls back to the standard colors if the custom palette is selected but
  /// its stored colors are missing or invalid.
  List<Color> get targetColors => _targetColors ??= List.unmodifiable(
      targetPalette.colors ?? customColors ?? TargetPalette.standard.colors!);

  /// The colors [palette] has, or would start from if selected now: before
  /// any custom colors exist, [TargetPalette.custom] starts from the current
  /// colors.
  List<Color> colorsFor(TargetPalette palette) =>
      palette.colors ?? customColors ?? targetColors;

  /// Selects [palette]. Does nothing if it's already selected.
  void selectTargetPalette(TargetPalette palette) {
    if (palette == targetPalette) {
      return;
    }
    if (palette == TargetPalette.custom && customColors == null) {
      _setTargetAppearance(palette, colorsFor(palette));
    } else {
      put(keyTargetPalette, palette.index);
    }
  }

  /// Changes the color at [index] and switches to the custom palette, which
  /// starts from the current colors. Does nothing if [index] already has
  /// [color].
  void setCustomColor(int index, Color color) {
    if (targetColors[index] == color) {
      return;
    }
    _setTargetAppearance(
      TargetPalette.custom,
      List.of(targetColors)..[index] = color,
    );
  }

  /// Sets every custom color to its standard color, keeping the custom
  /// palette selected. Does nothing if they already are.
  void useDefaultCustomColors() {
    if (targetPalette == TargetPalette.custom &&
        listEquals(customColors, TargetPalette.standard.colors)) {
      return;
    }
    _setTargetAppearance(TargetPalette.custom, TargetPalette.standard.colors);
  }

  /// Goes back to colored targets in the standard palette, and forgets any
  /// custom colors.
  void resetTargetAppearance() {
    // Not [put]: [_setTargetAppearance] notifies once for both.
    putLocal(keyTargetType, null);
    _setTargetAppearance(TargetPalette.standard, null);
  }

  TargetType get targetType =>
      _enumValue(keyTargetType, TargetType.values, TargetType.colors);

  /// Does nothing if [value] is already the target type.
  set targetType(TargetType value) {
    if (value == targetType) {
      return;
    }
    put(keyTargetType, value.index);
  }

  /// Draws targets the way the player has chosen. Cached, like
  /// [targetColors], until how targets look changes.
  TargetSkin get targetSkin => _targetSkin ??= targetType.skin(targetColors);

  /// True if a key changes how targets look.
  static bool isTargetAppearanceKey(String key) =>
      key == keyTargetPalette || key == keyCustomColors || key == keyTargetType;

  String? get userName => preferences[keyUserName];

  String? get userEmail => preferences[keyUserEmail];

  bool get isSoundOn => preferences[keySoundOn] ?? true;

  set isSoundOn(bool value) => put(keySoundOn, value);

  bool get isMusicOn => preferences[keyMusicOn] ?? true;

  set isMusicOn(bool value) => put(keyMusicOn, value);

  bool get isFpsOn => preferences[keyFpsOn] ?? false;

  set isFpsOn(bool value) => put(keyFpsOn, value);

  Map<int, DifficultyStats> get difficultyStats =>
      _jsonMap(keyDifficultyStats).map((key, value) =>
          MapEntry(int.parse(key), DifficultyStats.fromJson(value)));

  set difficultyStats(Map<int, DifficultyStats> value) => _setJsonMap(
      keyDifficultyStats,
      value.map((key, stats) => MapEntry(key.toString(), stats.toJson())));

  /// The player's coin balance.
  int get coins => preferences[keyCoins] ?? 0;

  set coins(int value) => put(keyCoins, value);

  /// The indexes of the values the player has unlocked with coins, stored
  /// under [key], such as [keyUnlockedPalettes]. Free values are never
  /// stored.
  Set<int> unlockedIndexes(String key) =>
      stringList(key).map(int.tryParse).nonNulls.toSet();

  void setUnlockedIndexes(String key, Set<int> value) =>
      put(key, value.map((e) => e.toString()).toList());

  /// The day, counted from the Unix epoch, the daily reward was last claimed,
  /// or null if it never has been.
  int? get dailyRewardDay => preferences[keyDailyRewardDay];

  set dailyRewardDay(int? value) => put(keyDailyRewardDay, value);

  /// When the daily reward was last claimed, in milliseconds since the Unix
  /// epoch, or null if it hasn't been since this was first stored.
  int? get dailyRewardTimestamp => preferences[keyDailyRewardTimestamp];

  set dailyRewardTimestamp(int? value) => put(keyDailyRewardTimestamp, value);

  /// A developer's replacement for the day between daily rewards, in minutes;
  /// null to keep them daily.
  int? get rewardIntervalMinutes => preferences[keyRewardIntervalMinutes];

  set rewardIntervalMinutes(int? value) => put(keyRewardIntervalMinutes, value);

  /// A developer's multiplier for the points each correct target tap earns;
  /// 1 for the normal score.
  int get scoreMultiplier => preferences[keyScoreMultiplier] ?? 1;

  set scoreMultiplier(int value) => put(keyScoreMultiplier, value);

  /// The day of the streak the last claimed daily reward was for.
  int get dailyRewardStreak => preferences[keyDailyRewardStreak] ?? 0;

  set dailyRewardStreak(int value) => put(keyDailyRewardStreak, value);

  /// Whether the player is reminded when their next daily reward is ready;
  /// null if they haven't been asked.
  bool? get isDailyRewardRemindersOn => preferences[keyDailyRewardRemindersOn];

  set isDailyRewardRemindersOn(bool? value) =>
      put(keyDailyRewardRemindersOn, value ?? false);

  bool get didOnboard => preferences[keyDidOnboard] ?? false;

  set didOnboard(bool value) => put(keyDidOnboard, value);

  void _setJsonMap(String key, Map<String, Map<String, dynamic>> json) {
    put(key, jsonEncode(json));
  }

  Map<String, Map<String, dynamic>> _jsonMap(String key) {
    return (jsonDecode(preferences[key] ?? "{}") as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, value as Map<String, dynamic>));
  }

  /// The value of [values] stored at [key]. A missing or unknown index, such
  /// as one saved by a newer version, falls back to [fallback] rather than
  /// crashing the game.
  T _enumValue<T extends Enum>(String key, List<T> values, T fallback) {
    int? index = preferences[key];
    return index == null || index < 0 || index >= values.length
        ? fallback
        : values[index];
  }

  /// Writes the palette and custom colors together, notifying listeners once,
  /// so they never see one changed without the other.
  void _setTargetAppearance(TargetPalette palette, List<Color>? colors) {
    putLocal(
        keyCustomColors, colors?.map((e) => e.toARGB32().toString()).toList());
    putLocal(keyTargetPalette, palette.index);
    notify(keyTargetPalette);
  }

  @override
  @protected
  void notify(String key) {
    if (isTargetAppearanceKey(key)) {
      _targetColors = null;
      _targetSkin = null;
    }
    super.notify(key);
  }
}
