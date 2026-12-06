import 'dart:async';
import 'dart:math';

import 'package:adair_flutter_lib/res/style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/widgets/localized_material_app.dart';

/// Shows each [GamePopup] the world emits, popping in over the game and then
/// fading away. Taps pass through to the game.
class GamePopups extends StatefulWidget {
  final TapdWorld world;

  const GamePopups(this.world);

  @override
  State<GamePopups> createState() => _GamePopupsState();
}

class _GamePopupsState extends State<GamePopups> {
  static const _duration = Duration(milliseconds: 900);

  /// Where the popup is shown: centered, a little above the middle of the
  /// screen, away from where the player is usually tapping.
  static const _alignment = Alignment(0, -0.35);

  /// The fraction of [_duration] spent popping in.
  static const _popInFraction = 0.3;

  /// The fraction of [_duration] after which the popup starts to fade.
  static const _fadeStartFraction = 0.6;

  static const _startScale = 0.5;
  static const _shadowBlur = 8.0;

  late final StreamSubscription<GamePopup> _subscription;

  GamePopup? _popup;

  /// Changes with every popup, so a popup shown twice in a row animates
  /// again.
  var _popupCount = 0;

  @override
  void initState() {
    super.initState();
    _subscription = widget.world.popups.listen(_onPopup);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LocalizedMaterialApp((context) => _buildPopup(context)),
    );
  }

  Widget _buildPopup(BuildContext context) {
    var popup = _popup;
    if (popup == null) {
      return const SizedBox();
    }

    return Align(
      alignment: _alignment,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(_popupCount),
        tween: Tween(begin: 0, end: 1),
        duration: _duration,
        onEnd: () => setState(() => _popup = null),
        builder: (context, progress, child) => Opacity(
          opacity: _opacity(progress),
          child: Transform.scale(scale: _scale(progress), child: child),
        ),
        child: _buildText(context, popup),
      ),
    );
  }

  Widget _buildText(BuildContext context, GamePopup popup) {
    return Text(
      popup.text(context),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        color: popup == GamePopup.newBest ? colorCoin : colorLightText,
        fontWeight: fontWeightBoldTitle,
        shadows: const [Shadow(color: Colors.black, blurRadius: _shadowBlur)],
      ),
    );
  }

  double _scale(double progress) {
    var popIn = min(progress / _popInFraction, 1.0);
    return _startScale +
        (1 - _startScale) * Curves.easeOutBack.transform(popIn);
  }

  double _opacity(double progress) {
    if (progress < _fadeStartFraction) {
      return 1;
    }
    return 1 - (progress - _fadeStartFraction) / (1 - _fadeStartFraction);
  }

  void _onPopup(GamePopup popup) {
    if (!mounted) {
      return;
    }
    setState(() {
      _popup = popup;
      _popupCount++;
    });
  }
}
