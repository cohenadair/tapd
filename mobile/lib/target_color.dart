import 'dart:math';

import 'package:flutter/painting.dart';

import 'managers/preference_manager.dart';
import 'target_palette.dart';

class TargetColor {
  /// How much darker a target's edge is than its center.
  static const _edgeDarkening = 0.243;

  /// Where along a target's radius its gradient colors are placed. The
  /// gradient darkens with the square of the distance from the center, so
  /// targets look slightly rounded.
  static const _gradientStops = [0.0, 0.25, 0.5, 0.75, 1.0];

  static const _veryEasyIndexes = [0, 2, 3, 4];

  /// For each target not in [_veryEasyIndexes], the one in it that it takes
  /// the place of when chosen.
  static const _veryEasyReplacements = {1: 2, 5: 4, 6: 4, 7: 3};

  /// Returns the gradient a target of [color] is painted with.
  static RadialGradient gradientFor(Color color) {
    return RadialGradient(
      colors: _gradientStops.map((stop) {
        var factor = 1 - _edgeDarkening * stop * stop;
        return Color.from(
          alpha: color.a,
          red: color.r * factor,
          green: color.g * factor,
          blue: color.b * factor,
        );
      }).toList(),
      stops: _gradientStops,
    );
  }

  static int _randomIndex({
    TargetColor? exclude,
  }) {
    var indexes =
        PreferenceManager.get.difficulty.colors().map((e) => e.index).toList();

    if (exclude != null) {
      indexes.remove(exclude.index);
    }

    return indexes[Random().nextInt(indexes.length)];
  }

  static List<TargetColor> all() => List.generate(
      TargetPalette.colorCount, (index) => TargetColor.from(index: index));

  /// Four targets that are easy to tell apart. If the player chose a
  /// different one, it takes the place of the one it looks most like, so
  /// there are always matching targets to tap.
  static List<TargetColor> veryEasy() {
    var chosen = _preferenceIndex();
    var replaced = _veryEasyReplacements[chosen];
    return _veryEasyIndexes
        .map((index) =>
            TargetColor.from(index: index == replaced ? chosen! : index))
        .toList();
  }

  final int index;

  /// Returns a [TargetColor] instance of the user-selected color, or a random
  /// [TargetColor] if there isn't one selected, or the selected one is no
  /// longer valid.
  TargetColor.fromPreferences({TargetColor? exclude})
      : index = _preferenceIndex() ?? _randomIndex(exclude: exclude);

  TargetColor.random({TargetColor? exclude})
      : index = _randomIndex(exclude: exclude);

  TargetColor.from({
    required int index,
  }) : index = RangeError.checkValueInInterval(
            index, 0, TargetPalette.colorCount - 1, "index");

  static int? _preferenceIndex() {
    var index = PreferenceManager.get.fixedColorIndex;
    return index == null || index < 0 || index >= TargetPalette.colorCount
        ? null
        : index;
  }

  @override
  bool operator ==(Object other) =>
      other is TargetColor && other.index == index;

  @override
  int get hashCode => index.hashCode;
}
