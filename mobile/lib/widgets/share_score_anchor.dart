import 'package:material_ui/material_ui.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/managers/audio_manager.dart';
import 'package:mobile/utils/share_utils.dart';

/// Wraps a button that shares [score], so the share sheet can be anchored to
/// it on iPads. [builder] is given what to do when the button is pressed.
class ShareScoreAnchor extends StatelessWidget {
  final int score;
  final Difficulty difficulty;
  final Widget Function(VoidCallback onPressed) builder;

  const ShareScoreAnchor({
    required this.score,
    required this.difficulty,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (buttonContext) => builder(AudioManager.get.onButtonPressed(
        () => shareScore(buttonContext, score, difficulty),
      )),
    );
  }
}
