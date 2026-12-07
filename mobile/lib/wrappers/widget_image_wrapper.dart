import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Draws widgets to images without showing them on screen, such as an image
/// to share.
class WidgetImageWrapper {
  static var _instance = WidgetImageWrapper._();

  static WidgetImageWrapper get get => _instance;

  @visibleForTesting
  static void set(WidgetImageWrapper manager) => _instance = manager;

  WidgetImageWrapper._();

  /// Draws [widget], laid out at [size], to a PNG [pixelRatio] times larger.
  /// [widget] is built in its own tree, so it must include any inherited
  /// widgets it needs, such as its theme. Global keys don't work in that
  /// tree, so neither do widgets that use them, such as [Ink], [Chip], and
  /// buttons.
  Future<Uint8List?> toPng(
    Widget widget, {
    required ui.FlutterView view,
    required Size size,
    required double pixelRatio,
  }) async {
    var boundary = RenderRepaintBoundary();
    var renderView = RenderView(
      view: view,
      // A direct child, so it's laid out at exactly the image's size.
      child: boundary,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(size),
        physicalConstraints: BoxConstraints.tight(size * pixelRatio),
        devicePixelRatio: pixelRatio,
      ),
    );
    var pipelineOwner = PipelineOwner()..rootNode = renderView;
    renderView.prepareInitialFrame();

    var focusManager = FocusManager();
    var buildOwner = BuildOwner(focusManager: focusManager);
    var root = RenderObjectToWidgetAdapter<RenderBox>(
      container: boundary,
      child: widget,
    ).attachToRenderTree(buildOwner);

    try {
      buildOwner
        ..buildScope(root)
        ..finalizeTree();
      pipelineOwner
        ..flushLayout()
        ..flushCompositingBits()
        ..flushPaint();

      var image = await boundary.toImage(pixelRatio: pixelRatio);
      var bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes?.buffer.asUint8List();
    } finally {
      // Unmount the tree, so its states, such as stream subscriptions, are
      // disposed.
      RenderObjectToWidgetAdapter<RenderBox>(container: boundary)
          .attachToRenderTree(buildOwner, root);
      buildOwner.finalizeTree();
      focusManager.dispose();
    }
  }
}
