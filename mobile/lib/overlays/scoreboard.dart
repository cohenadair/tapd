import 'dart:async';
import 'dart:math';

import 'package:adair_flutter_lib/res/dimen.dart';
import 'package:adair_flutter_lib/res/style.dart';
import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/components/target.dart';
import 'package:mobile/l10n/gen/strings.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/utils/keys.dart';
import 'package:mobile/utils/target_utils.dart';
import 'package:mobile/utils/theme.dart';
import 'package:mobile/widgets/glass_container.dart';

import '../managers/audio_manager.dart';
import '../managers/preference_manager.dart';
import '../tapd_world.dart';
import '../target_color.dart';
import '../utils/colors.dart';
import '../widgets/target_circle.dart';

/// Where the widgets floating over the top of the game go, and how big they
/// are. Phones and tablets get different sizes, because the same sizes look
/// tiny next to a tablet's much larger targets.
class _HudLayout {
  /// The game is this wide, or wider, on a tablet.
  static const _tabletMinWidth = 600.0;
  static const _phoneControlSize = 54.0;
  static const _tabletControlSize = 88.0;

  /// The space above and below the widgets, outside the safe area.
  static const _verticalMargin = paddingSmall;

  /// The glass around the current target, beyond the size of a target.
  static const _targetGlassPadding = 6.0;

  /// A pill with the control's height is about this many times as wide.
  static const _pillAspectRatio = 1.45;

  /// The pause icon, as a fraction of the pause button's size.
  static const _iconSizeFactor = 0.7;

  /// The FPS counter, as a fraction of the pause button's size.
  static const _fpsSizeFactor = 0.55;

  final bool isTablet;

  /// The height of the score and FPS pills, and the pause button's size.
  final double controlSize;

  final double iconSize;

  final double fpsHeight;

  /// The space between the edge of the screen's safe area and the widgets
  /// closest to it.
  final double sideMargin;

  /// The space between the FPS counter and the pause button.
  final double fpsGap = paddingSmall;

  /// The distance from the top of the game to the top of the current
  /// target's glass.
  final double top;

  /// The size of the current target's glass, which doesn't change with the
  /// target's skin.
  final double targetGlassSize;

  /// The size of a target in the game, which the current target matches.
  final double targetSize;

  /// The distance from the top of the game to the bottom of the widgets.
  final double bottom;

  final EdgeInsets safePadding;

  /// How far along the current target's glass its gradient reaches its
  /// darkest color, so it looks like the score's glass, which is smaller.
  final double targetGradientEnd;

  _HudLayout._({
    required this.isTablet,
    required this.controlSize,
    required this.sideMargin,
    required this.top,
    required this.targetGlassSize,
    required this.targetSize,
    required this.safePadding,
  })  : iconSize = controlSize * _iconSizeFactor,
        fpsHeight = controlSize * _fpsSizeFactor,
        bottom = top + targetGlassSize + _verticalMargin,
        targetGradientEnd = min(
          1,
          controlSize *
              sqrt(1 + _pillAspectRatio * _pillAspectRatio) /
              (targetGlassSize * sqrt2),
        );

  factory _HudLayout(Vector2 gameSize, EdgeInsets safePadding) {
    var isTablet = gameSize.x >= _tabletMinWidth;
    var targetSize = targetDiameterForRect(gameSize.toRect()) - Target.padding;
    return _HudLayout._(
      isTablet: isTablet,
      controlSize: isTablet ? _tabletControlSize : _phoneControlSize,
      sideMargin: isTablet ? paddingLarge : paddingDefault,
      top: safePadding.top + _verticalMargin,
      targetGlassSize: targetSize + _targetGlassPadding * 2,
      targetSize: targetSize,
      safePadding: safePadding,
    );
  }

  /// The distance from the top of the game to the top of the score pill and
  /// pause button, which are centered on the current target's glass.
  double get controlTop => top + (targetGlassSize - controlSize) / 2;

  double get fpsTop => top + (targetGlassSize - fpsHeight) / 2;

  double get minPillWidth => controlSize * _pillAspectRatio;

  double get leftMargin => safePadding.left + sideMargin;

  double get rightMargin => safePadding.right + sideMargin;
}

/// The score, current target, and pause button, floating over the game
/// instead of in a bar, so targets scroll behind them. Only the pause button
/// takes taps, so a target under any other widget can still be tapped.
class Scoreboard extends StatefulWidget {
  final TapdGame game;

  const Scoreboard(this.game);

  @override
  State<Scoreboard> createState() => _ScoreboardState();
}

class _ScoreboardState extends State<Scoreboard> {
  static const _fpsHorizontalPadding = paddingMedium;

  late ComponentsNotifier<TapdWorld> _worldNotifier;
  late bool _isPaused;

  TapdGame get _game => widget.game;

  _HudLayout get _layout =>
      _HudLayout(_game.size, MediaQuery.of(context).padding);

  @override
  void initState() {
    super.initState();
    _isPaused = _game.world.scrollingPaused;

    // Keeps the pause button in sync with the world, which can pause itself.
    _worldNotifier = _game.componentsNotifier<TapdWorld>()
      ..addListener(_onWorldUpdated);

    // Targets in the instructions have to start below the widgets.
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _game.world.instructionsY = _layout.bottom);
  }

  @override
  void dispose() {
    _worldNotifier.removeListener(_onWorldUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var layout = _layout;
    return Theme(
      data: appTheme(context),
      child: SizedBox(
        width: _game.size.x,
        height: layout.bottom,
        child: Stack(
          children: [
            Positioned.fill(child: _buildCurrentTarget(layout)),
            _buildFps(layout),
            _buildPauseButton(layout),
          ],
        ),
      ),
    );
  }

  /// In a layer of its own, with the other widgets, so painting the score
  /// and FPS doesn't repaint the glass of the others. The glass never
  /// changes, so each layer is painted once.
  Widget _buildCurrentTarget(_HudLayout layout) =>
      RepaintBoundary(child: _CurrentTarget(_game, layout));

  /// Beside the pause button. Its own layer keeps its updates, twice a
  /// second, from repainting the rest.
  Widget _buildFps(_HudLayout layout) {
    return Positioned(
      top: layout.fpsTop,
      right: layout.rightMargin + layout.controlSize + layout.fpsGap,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: ValueListenableBuilder<int?>(
            valueListenable: _game.world.fps,
            builder: (_, fps, __) => _buildFpsText(fps, layout),
          ),
        ),
      ),
    );
  }

  Widget _buildFpsText(int? fps, _HudLayout layout) {
    if (fps == null) {
      return const SizedBox();
    }
    return GlassContainer(
      width: layout.fpsHeight,
      height: layout.fpsHeight,
      horizontalPadding: _fpsHorizontalPadding,
      // Just the number: it's a debugging aid, so it isn't localized.
      child: Text(
        "$fps",
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(color: colorLightText, fontWeight: fontWeightBold),
      ),
    );
  }

  Widget _buildPauseButton(_HudLayout layout) {
    return Positioned(
      top: layout.controlTop,
      right: layout.rightMargin,
      child: RepaintBoundary(
        child: GlassContainer(
          width: layout.controlSize,
          height: layout.controlSize,
          isCircle: true,
          // The button's ink is drawn on the glass, not under it.
          child: Material(
            type: MaterialType.transparency,
            child: IconButton(
              key: keyPauseResume,
              icon: Icon(
                _isPaused ? Icons.play_arrow : Icons.pause,
                semanticLabel: _pauseLabel,
              ),
              iconSize: layout.iconSize,
              padding: insetsZero,
              constraints:
                  BoxConstraints.tight(Size.square(layout.controlSize)),
              // The world notifies its listeners when paused, updating the
              // icon.
              onPressed: AudioManager.get.onButtonPressed(() =>
                  _game.world.scrollingPaused = !_game.world.scrollingPaused),
            ),
          ),
        ),
      ),
    );
  }

  /// The scoreboard isn't under the app's localizations, so strings are
  /// looked up directly. These two are the same in every English variant.
  String get _pauseLabel {
    var strings = lookupStrings(const Locale("en"));
    return _isPaused ? strings.scoreboardResume : strings.scoreboardPause;
  }

  /// The world notifies on every target hit, but only pausing changes this
  /// widget.
  void _onWorldUpdated() {
    if (_game.world.scrollingPaused == _isPaused) {
      return;
    }
    setState(() => _isPaused = _game.world.scrollingPaused);
  }
}

/// The score, at the start of the top, and the target to tap, in its center.
class _CurrentTarget extends StatefulWidget {
  final TapdGame game;
  final _HudLayout layout;

  const _CurrentTarget(this.game, this.layout);

  @override
  State<_CurrentTarget> createState() => _CurrentTargetState();
}

class _CurrentTargetState extends State<_CurrentTarget> {
  static const _scoreHorizontalPaddingFactor = 0.4;

  late ComponentsNotifier<TapdWorld> _worldNotifier;
  late StreamSubscription<String> _preferenceSub;
  late TargetColor _color;
  late int _score;

  TapdWorld get _world => widget.game.world;

  _HudLayout get _layout => widget.layout;

  @override
  void initState() {
    super.initState();
    _color = _world.color;
    _score = _world.score;
    _worldNotifier = widget.game.componentsNotifier<TapdWorld>()
      ..addListener(_onWorldUpdated);

    // Repaint with the new colors or target type when the player changes them.
    _preferenceSub = PreferenceManager.get.stream
        .where(PreferenceManager.isTargetAppearanceKey)
        .listen((_) => setState(() {}));
  }

  @override
  void dispose() {
    _worldNotifier.removeListener(_onWorldUpdated);
    _preferenceSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          _buildScore(),
          _buildTarget(),
        ],
      ),
    );
  }

  Widget _buildScore() {
    return Positioned(
      left: _layout.leftMargin,
      top: _layout.controlTop,
      child: GlassContainer(
        key: keyScoreboardScoreGlass,
        width: _layout.minPillWidth,
        height: _layout.controlSize,
        horizontalPadding: _layout.controlSize * _scoreHorizontalPaddingFactor,
        child: Text(
          _score.toString(),
          key: keyScoreboardScore,
          style: _scoreStyle,
        ),
      ),
    );
  }

  TextStyle? get _scoreStyle {
    var textTheme = Theme.of(context).textTheme;
    return (_layout.isTablet
            ? textTheme.displaySmall
            : textTheme.headlineMedium)
        ?.copyWith(color: colorLightText, fontWeight: fontWeightBoldTitle);
  }

  Widget _buildTarget() {
    return Positioned(
      top: _layout.top,
      left: 0,
      right: 0,
      child: Center(
        child: GlassContainer(
          width: _layout.targetGlassSize,
          height: _layout.targetGlassSize,
          isCircle: true,
          gradientEnd: _layout.targetGradientEnd,
          child: TargetCircle(
            _color.index,
            key: keyCurrentTarget,
            size: _layout.targetSize *
                PreferenceManager.get.targetSkin.scoreboardSizeFactor,
          ),
        ),
      ),
    );
  }

  /// The world also notifies when paused, which doesn't change this widget.
  void _onWorldUpdated() {
    if (_world.color == _color && _world.score == _score) {
      return;
    }
    setState(() {
      _color = _world.color;
      _score = _world.score;
    });
  }
}
