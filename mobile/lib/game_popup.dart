import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';

/// Short messages that pop up over the game to celebrate the player's
/// progress during a run.
enum GamePopup {
  nice,
  great,
  awesome,
  amazing,
  unstoppable,
  legendary,

  /// The player passed their high score.
  newBest;

  /// The popups shown as the target changes during a run, in order. Once
  /// they run out, the last one repeats.
  static const _streak = [
    nice,
    great,
    awesome,
    amazing,
    unstoppable,
    legendary
  ];

  /// The popup for the [count]th target change of a run, starting at 1.
  static GamePopup forTargetChange(int count) =>
      _streak[min(max(count, 1), _streak.length) - 1];

  String text(BuildContext context) {
    switch (this) {
      case GamePopup.nice:
        return Strings.of(context).popupNice;
      case GamePopup.great:
        return Strings.of(context).popupGreat;
      case GamePopup.awesome:
        return Strings.of(context).popupAwesome;
      case GamePopup.amazing:
        return Strings.of(context).popupAmazing;
      case GamePopup.unstoppable:
        return Strings.of(context).popupUnstoppable;
      case GamePopup.legendary:
        return Strings.of(context).popupLegendary;
      case GamePopup.newBest:
        return Strings.of(context).popupNewBest;
    }
  }
}
