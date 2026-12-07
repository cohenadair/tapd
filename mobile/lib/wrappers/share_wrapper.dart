import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

class ShareWrapper {
  static var _instance = ShareWrapper._();

  static ShareWrapper get get => _instance;

  @visibleForTesting
  static void set(ShareWrapper manager) => _instance = manager;

  ShareWrapper._();

  Future<ShareResult> share(
    String text, {
    List<XFile>? files,
    List<String>? fileNameOverrides,
    Rect? sharePositionOrigin,
  }) {
    return SharePlus.instance.share(ShareParams(
      text: text,
      files: files,
      fileNameOverrides: fileNameOverrides,
      sharePositionOrigin: sharePositionOrigin,
    ));
  }
}
