import 'package:flame/palette.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/managers/preference_manager.dart';
import 'package:mobile/target_color.dart';
import 'package:mobile/target_palette.dart';
import 'package:mockito/mockito.dart';

import 'mocks/mocks.mocks.dart';

void main() {
  late MockPreferenceManager preferenceManager;

  setUp(() {
    preferenceManager = MockPreferenceManager();
    when(preferenceManager.difficulty).thenReturn(Difficulty.normal);
    when(preferenceManager.fixedColorIndex).thenReturn(null);
    when(preferenceManager.targetColors)
        .thenReturn(TargetPalette.standard.colors!);
    PreferenceManager.set(preferenceManager);
  });

  test("random excludes input", () {
    // Not a perfect test, but changes of 1000 random colors not producing the
    // same as the previous is very low in a collection of 8 colors.
    var exclude = TargetColor.random();
    for (var i = 0; i < 1000; i++) {
      var color = TargetColor.random(exclude: exclude);
      expect(color, isNot(exclude));
    }
  });

  test("fromPreferences valid value", () {
    when(preferenceManager.fixedColorIndex).thenReturn(1);

    expect(TargetColor.fromPreferences().index, 1);
  });

  test("fromPreferences null value", () {
    when(preferenceManager.fixedColorIndex).thenReturn(null);

    TargetColor.fromPreferences();
    verify(preferenceManager.fixedColorIndex).called(1);
  });

  test("fromPreferences out of range value falls back to random", () {
    when(preferenceManager.fixedColorIndex).thenReturn(8);

    var color = TargetColor.fromPreferences();
    expect(color.index, inInclusiveRange(0, 7));
  });

  test("from index", () {
    expect(TargetColor.from(index: 1).index, 1);
  });

  test("from out of range index throws", () {
    expect(() => TargetColor.from(index: 8), throwsRangeError);
    expect(() => TargetColor.from(index: -1), throwsRangeError);
  });

  test("all returns correct number of colors", () {
    expect(TargetColor.all().length, 8);
  });

  test("gradientFor darkens toward the edge", () {
    var colors = TargetColor.gradientFor(BasicPalette.red.color).colors;
    expect(colors.first, isSameColorAs(BasicPalette.red.color));
    expect((colors.last.r * 255).round(), 193);
    expect(colors.last.g, 0);
    expect(colors.last.b, 0);
  });

  test("gradientFor starts at the given color", () {
    const color = Color(0xFF123456);
    expect(TargetColor.gradientFor(color).colors.first, isSameColorAs(color));
  });

  test("veryEasy swaps in a chosen target for the one most like it", () {
    for (var (chosen, indexes) in [
      (1, [0, 1, 3, 4]),
      (5, [0, 2, 3, 5]),
      (6, [0, 2, 3, 6]),
      (7, [0, 2, 7, 4]),
    ]) {
      when(preferenceManager.fixedColorIndex).thenReturn(chosen);
      expect(TargetColor.veryEasy().map((e) => e.index), indexes);
    }
  });

  test("veryEasy is unchanged when the chosen target is already in it", () {
    when(preferenceManager.fixedColorIndex).thenReturn(3);
    expect(TargetColor.veryEasy().map((e) => e.index), [0, 2, 3, 4]);
  });
}
