import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/target_palette.dart';
import 'package:mobile/target_skin.dart';
import 'package:mobile/target_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceManager {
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

  late final SharedPreferences _prefs;

  /// Cached [targetColors]; null until read, and after it changes.
  List<Color>? _targetColors;

  /// Cached [targetSkin]; null until read, and after it changes.
  TargetSkin? _targetSkin;

  final _controller = StreamController<String>.broadcast();

  Stream<String> get stream => _controller.stream;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _prefs.remove(_legacyKeyLives);
  }

  Difficulty get difficulty => Difficulty
      .values[_prefs.getInt(keyDifficulty) ?? Difficulty.normal.index];

  set difficulty(Difficulty value) => _setInt(keyDifficulty, value.index);

  /// The chosen target, which is kept whatever the difficulty, but only
  /// used in a difficulty that allows one. See [fixedColorIndex].
  int? get colorIndex => _prefs.getInt(keyColorIndex);

  /// The chosen target, if the player's difficulty allows one; otherwise
  /// null, meaning targets are random.
  int? get fixedColorIndex => difficulty.canChooseColor ? colorIndex : null;

  set colorIndex(int? value) {
    if (value == null) {
      _remove(keyColorIndex);
    } else {
      _setInt(keyColorIndex, value);
    }
  }

  TargetPalette get targetPalette => _enumValue(
      keyTargetPalette, TargetPalette.values, TargetPalette.standard);

  /// The player's custom target colors, or null if they haven't made any, or
  /// the stored colors are invalid.
  List<Color>? get customColors {
    var values = _prefs.getStringList(keyCustomColors);
    if (values == null || values.length != TargetPalette.colorCount) {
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
      _setInt(keyTargetPalette, palette.index);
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
    // Not [_remove]: [_setTargetAppearance] notifies once for both.
    _prefs.remove(keyTargetType);
    _setTargetAppearance(TargetPalette.standard, null);
  }

  TargetType get targetType =>
      _enumValue(keyTargetType, TargetType.values, TargetType.colors);

  /// Does nothing if [value] is already the target type.
  set targetType(TargetType value) {
    if (value == targetType) {
      return;
    }
    _setInt(keyTargetType, value.index);
  }

  /// Draws targets the way the player has chosen. Cached, like
  /// [targetColors], until how targets look changes.
  TargetSkin get targetSkin => _targetSkin ??= targetType.skin(targetColors);

  /// True if a key changes how targets look.
  static bool isTargetAppearanceKey(String key) =>
      key == keyTargetPalette || key == keyCustomColors || key == keyTargetType;

  set userName(String? value) => _setString(keyUserName, value ?? "");

  String? get userName => _prefs.getString(keyUserName);

  set userEmail(String? value) => _setString(keyUserEmail, value ?? "");

  String? get userEmail => _prefs.getString(keyUserEmail);

  bool get isSoundOn => _prefs.getBool(keySoundOn) ?? true;

  set isSoundOn(bool value) => _setBool(keySoundOn, value);

  bool get isMusicOn => _prefs.getBool(keyMusicOn) ?? true;

  set isMusicOn(bool value) => _setBool(keyMusicOn, value);

  bool get isFpsOn => _prefs.getBool(keyFpsOn) ?? false;

  set isFpsOn(bool value) => _setBool(keyFpsOn, value);

  Map<int, DifficultyStats> get difficultyStats =>
      _jsonMap(keyDifficultyStats).map((key, value) =>
          MapEntry(int.parse(key), DifficultyStats.fromJson(value)));

  set difficultyStats(Map<int, DifficultyStats> value) => _setJsonMap(
      keyDifficultyStats,
      value.map((key, stats) => MapEntry(key.toString(), stats.toJson())));

  /// The player's coin balance.
  int get coins => _prefs.getInt(keyCoins) ?? 0;

  set coins(int value) => _setInt(keyCoins, value);

  /// The indexes of the values the player has unlocked with coins, stored
  /// under [key], such as [keyUnlockedPalettes]. Free values are never
  /// stored.
  Set<int> unlockedIndexes(String key) =>
      (_prefs.getStringList(key) ?? []).map(int.tryParse).nonNulls.toSet();

  void setUnlockedIndexes(String key, Set<int> value) =>
      _setStringList(key, value.map((e) => e.toString()).toList());

  /// The day, counted from the Unix epoch, the daily reward was last claimed,
  /// or null if it never has been.
  int? get dailyRewardDay => _prefs.getInt(keyDailyRewardDay);

  set dailyRewardDay(int? value) {
    if (value == null) {
      _remove(keyDailyRewardDay);
    } else {
      _setInt(keyDailyRewardDay, value);
    }
  }

  /// When the daily reward was last claimed, in milliseconds since the Unix
  /// epoch, or null if it hasn't been since this was first stored.
  int? get dailyRewardTimestamp => _prefs.getInt(keyDailyRewardTimestamp);

  set dailyRewardTimestamp(int? value) {
    if (value == null) {
      _remove(keyDailyRewardTimestamp);
    } else {
      _setInt(keyDailyRewardTimestamp, value);
    }
  }

  /// A developer's replacement for the day between daily rewards, in minutes;
  /// null to keep them daily.
  int? get rewardIntervalMinutes => _prefs.getInt(keyRewardIntervalMinutes);

  set rewardIntervalMinutes(int? value) {
    if (value == null) {
      _remove(keyRewardIntervalMinutes);
    } else {
      _setInt(keyRewardIntervalMinutes, value);
    }
  }

  /// A developer's multiplier for the points each correct target tap earns;
  /// 1 for the normal score.
  int get scoreMultiplier => _prefs.getInt(keyScoreMultiplier) ?? 1;

  set scoreMultiplier(int value) => _setInt(keyScoreMultiplier, value);

  /// The day of the streak the last claimed daily reward was for.
  int get dailyRewardStreak => _prefs.getInt(keyDailyRewardStreak) ?? 0;

  set dailyRewardStreak(int value) => _setInt(keyDailyRewardStreak, value);

  /// Whether the player is reminded when their next daily reward is ready;
  /// null if they haven't been asked.
  bool? get isDailyRewardRemindersOn =>
      _prefs.getBool(keyDailyRewardRemindersOn);

  set isDailyRewardRemindersOn(bool? value) =>
      _setBool(keyDailyRewardRemindersOn, value ?? false);

  bool get didOnboard => _prefs.getBool(keyDidOnboard) ?? false;

  set didOnboard(bool value) => _setBool(keyDidOnboard, value);

  void _setInt(String key, int value) {
    _prefs.setInt(key, value);
    _notify(key);
  }

  void _setString(String key, String value) {
    _prefs.setString(key, value);
    _notify(key);
  }

  void _setBool(String key, bool value) {
    _prefs.setBool(key, value);
    _notify(key);
  }

  void _setStringList(String key, List<String> value) {
    _prefs.setStringList(key, value);
    _notify(key);
  }

  void _setJsonMap(String key, Map<String, Map<String, dynamic>> json) {
    _prefs.setString(key, jsonEncode(json));
    _notify(key);
  }

  Map<String, Map<String, dynamic>> _jsonMap(String key) {
    return (jsonDecode(_prefs.getString(key) ?? "{}") as Map<String, dynamic>)
        .map((key, value) => MapEntry(key, value as Map<String, dynamic>));
  }

  /// The value of [values] stored at [key]. A missing or unknown index, such
  /// as one saved by a newer version, falls back to [fallback] rather than
  /// crashing the game.
  T _enumValue<T extends Enum>(String key, List<T> values, T fallback) {
    var index = _prefs.getInt(key);
    return index == null || index < 0 || index >= values.length
        ? fallback
        : values[index];
  }

  void _remove(String key) {
    _prefs.remove(key);
    _notify(key);
  }

  /// Writes the palette and custom colors together, notifying listeners once,
  /// so they never see one changed without the other.
  void _setTargetAppearance(TargetPalette palette, List<Color>? colors) {
    if (colors == null) {
      _prefs.remove(keyCustomColors);
    } else {
      _prefs.setStringList(
          keyCustomColors, colors.map((e) => e.toARGB32().toString()).toList());
    }
    _prefs.setInt(keyTargetPalette, palette.index);
    _notify(keyTargetPalette);
  }

  void _notify(String key) {
    if (isTargetAppearanceKey(key)) {
      _targetColors = null;
      _targetSkin = null;
    }
    _controller.add(key);
  }
}
