import 'package:adair_flutter_lib/pages/feedback_page.dart' as lib;
import 'package:adair_flutter_lib/utils/root.dart';
import 'package:material_ui/material_ui.dart';

import '../managers/audio_manager.dart';
import '../utils/dimens.dart';
import '../widgets/audio_close_button.dart';

/// The shared feedback page, with Tapd's width and button sounds.
class FeedbackPage extends StatelessWidget {
  const FeedbackPage();

  @override
  Widget build(BuildContext context) {
    // The shared library looks up its strings with this context, and Tapd
    // has no single app-wide widget that could set it.
    Root.get.buildContext = context;

    return lib.FeedbackPage(
      maxWidth: columnMaxWidth,
      leading: const AudioCloseButton(),
      wrapOnPressed: AudioManager.get.onButtonPressed,
    );
  }
}
