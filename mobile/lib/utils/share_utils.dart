import 'dart:typed_data';

import 'package:adair_flutter_lib/utils/log.dart';
import 'package:adair_flutter_lib/wrappers/analytics_wrapper.dart';
import 'package:adair_flutter_lib/wrappers/share_wrapper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/difficulty.dart';
import 'package:mobile/widgets/share_score_image.dart';
import 'package:mobile/utils/widget_image_utils.dart';
import 'package:share_plus/share_plus.dart';

const _log = Log("ShareUtils");
const _imageName = "tapd-score.png";
const _imageMimeType = "image/png";

/// Shares [score], set on [difficulty], as text and an image.
/// [buttonContext] is the tapped button's, so the share sheet is anchored to
/// it on iPads.
Future<void> shareScore(
  BuildContext buttonContext,
  int score,
  Difficulty difficulty,
) async {
  var box = buttonContext.findRenderObject() as RenderBox?;
  var origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  var text = Strings.of(buttonContext).menuShareText(
    score,
    difficulty.displayName(buttonContext),
  );
  AnalyticsWrapper.get.logEvent(name: "score_shared");

  var image = await _scoreImage(buttonContext, score, difficulty);
  try {
    await ShareWrapper.get.share(
      ShareParams(
        text: text,
        files: image == null
            ? null
            : [XFile.fromData(image, mimeType: _imageMimeType)],
        fileNameOverrides: image == null ? null : [_imageName],
        sharePositionOrigin: origin,
      ),
    );
  } catch (e, stackTrace) {
    _log.e(e, reason: "Error sharing score", stackTrace: stackTrace);
  }
}

/// A [ShareScoreImage] of [score], or null if it can't be drawn, so the
/// score is still shared as text.
Future<Uint8List?> _scoreImage(
  BuildContext context,
  int score,
  Difficulty difficulty,
) async {
  // The image is built in its own tree, so it takes this context's theme and
  // localizations with it.
  var image = MediaQuery(
    data: const MediaQueryData(
      size: ShareScoreImage.size,
      devicePixelRatio: ShareScoreImage.pixelRatio,
    ),
    child: Localizations.override(
      context: context,
      child: InheritedTheme.captureAll(
        context,
        Material(child: ShareScoreImage(score, difficulty)),
      ),
    ),
  );

  try {
    return await widgetToPng(
      image,
      view: View.of(context),
      size: ShareScoreImage.size,
      pixelRatio: ShareScoreImage.pixelRatio,
    );
  } catch (e, stackTrace) {
    _log.e(e, reason: "Error drawing score image", stackTrace: stackTrace);
    return null;
  }
}
