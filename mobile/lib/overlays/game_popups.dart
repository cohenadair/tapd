import 'dart:async';
import 'dart:math';

import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/game_popup.dart';
import 'package:mobile/tapd_world.dart';
import 'package:mobile/utils/colors.dart';
import 'package:mobile/utils/theme.dart';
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

  /// The glow of the text, in its own color.
  static const _glowBlur = 12.0;
  static const _glowAlpha = 0.6;

  /// The dark halo behind the text, so it stands out from the targets.
  static const _haloAlpha = 0.45;
  static const _haloBlur = 32.0;
  static const _haloSpread = 8.0;
  static const _haloRadius = 100.0;

  /// The ring that ripples out from behind the text and fades away.
  static const _ringSize = 220.0;
  static const _ringWidth = 3.0;
  static const _ringAlpha = 0.6;
  static const _ringStartScale = 0.6;
  static const _ringEndScale = 1.4;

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
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _buildRing(context, popup, progress),
              Transform.scale(scale: _scale(progress), child: child),
            ],
          ),
        ),
        child: _buildHalo(context, popup),
      ),
    );
  }

  Widget _buildRing(
    BuildContext context,
    GamePopup popup,
    double progress,
  ) {
    var ringProgress = Curves.easeOut.transform(progress);
    return Transform.scale(
      scale: _ringStartScale + (_ringEndScale - _ringStartScale) * ringProgress,
      child: Container(
        width: _ringSize,
        height: _ringSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _color(context, popup)
                .withValues(alpha: _ringAlpha * (1 - ringProgress)),
            width: _ringWidth,
          ),
        ),
      ),
    );
  }

  Widget _buildHalo(BuildContext context, GamePopup popup) {
    var dark = Colors.black.withValues(alpha: _haloAlpha);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_haloRadius),
        boxShadow: [
          BoxShadow(
            color: dark,
            blurRadius: _haloBlur,
            spreadRadius: _haloSpread,
          ),
        ],
      ),
      child: Padding(
        padding: insetsHorizontalDefault,
        child: _buildText(context, popup),
      ),
    );
  }

  Widget _buildText(BuildContext context, GamePopup popup) {
    var color = _color(context, popup);
    return Text(
      popup.text(context),
      textAlign: TextAlign.center,
      style: boldTitleStyle(Theme.of(context).textTheme.displayMedium).copyWith(
        color: color,
        shadows: [
          Shadow(
            color: color.withValues(alpha: _glowAlpha),
            blurRadius: _glowBlur,
          ),
        ],
      ),
    );
  }

  /// Climbs from white to lavender to gold as the streak grows.
  ///
  /// Takes the popup's own [context], which is under its
  /// [LocalizedMaterialApp] and theme.
  Color _color(BuildContext context, GamePopup popup) {
    switch (popup) {
      case GamePopup.nice:
      case GamePopup.great:
        return colorLightText;
      case GamePopup.awesome:
      case GamePopup.amazing:
        return Theme.of(context).colorScheme.primary;
      case GamePopup.unstoppable:
      case GamePopup.legendary:
      case GamePopup.newBest:
        return colorCoin;
    }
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
