import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/tapd_game.dart';
import 'package:mobile/tapd_world.dart';

import '../managers/audio_manager.dart';
import '../managers/preference_manager.dart';
import '../target_color.dart';
import '../target_skin.dart';
import 'target_board.dart';

class Target extends PositionComponent
    with HasGameRef<TapdGame>, HasWorldReference<TapdWorld>, TapCallbacks {
  static const _scaleDownBy = 0.20;
  static const _scaleDownDuration = 0.12; // Matches sound effect length.
  static const _scaleUpBy = 1.5;
  static const _scaleUpDuration = 0.3;

  /// The space between adjacent targets. Also used as the thickness of a
  /// [MissToleranceLine] so it fits exactly between two rows.
  static const padding = 3.0;

  /// The opacity of targets that match the current color but can be missed
  /// without ending the run.
  static const _missToleratedOpacity = 0.5;

  final TargetBoard _board;

  /// The center of the painted circle, in local coordinates.
  final Offset _center;

  /// The radius of the painted circle, which leaves [padding] between it and
  /// adjacent targets.
  final double _circleRadius;

  /// The effect scaling this target down after a correct hit, if any.
  Effect? _hitEffect;

  var _isPassedBottom = false;
  var _wasHit = false;

  /// True if this target ended the run and is hidden behind the skin's
  /// [TargetSkin.breakEffect], until it's reset.
  var _isBroken = false;

  /// True if this target is the one that ended the current run, either by
  /// being tapped when it shouldn't have been, or by being missed.
  var _endedRun = false;
  var _color = TargetColor.random();

  /// True if this target can scroll off the screen without ending the run.
  /// Set when a [MissToleranceLine] is placed above this target.
  var _isMissTolerated = false;

  /// True if this target is currently faded to [_missToleratedOpacity].
  var _isFaded = false;

  TargetColor get color => _color;

  @visibleForTesting
  double get opacity => _isFaded ? _missToleratedOpacity : 1;

  @visibleForTesting
  bool get endedRun => _endedRun;

  @visibleForTesting
  bool get isBroken => _isBroken;

  /// The absolute Y position of this target's center. Unlike
  /// [absolutePosition], this doesn't allocate, so it's cheap to use every
  /// frame. Only correct while neither the board nor its parent is
  /// transformed, which [onLoad] asserts.
  double get _absoluteY => _board.position.y + position.y;

  bool get _isAboveScreen => _absoluteY + height < 0;

  bool get _isBelowScreen => _absoluteY - height > game.size.y;

  Target(
    Vector2 position,
    double radius,
    TargetBoard board, {
    super.key,
  })  : _board = board,
        _center = Offset(radius, radius),
        _circleRadius = radius - padding / 2,
        super(
          position: position,
          size: Vector2(radius * 2, radius * 2),
          anchor: Anchor.center,
        );

  @override
  FutureOr<void> onLoad() {
    assert(
      _board.parent is! PositionComponent &&
          _board.anchor == Anchor.topLeft &&
          _board.scale == Vector2.all(1) &&
          _board.angle == 0,
      "_absoluteY doesn't account for the board's transform",
    );
    return super.onLoad();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (world.scrollingPaused ||
        _wasHit ||
        _isBroken ||
        !PreferenceManager.get.didOnboard) {
      return;
    }

    if (_color == world.color) {
      _handleCorrectHit();
      _wasHit = true;
    } else {
      _handleIncorrectHit(tappedIndex: _color.index);
    }
  }

  /// Skips targets that have nothing to update, which is most of them, since
  /// each board is taller than the screen. Targets below the screen are still
  /// updated until they've passed the bottom, so misses are detected.
  @override
  void updateTree(double dt) {
    if (_isAboveScreen || (_isPassedBottom && _isBelowScreen)) {
      return;
    }
    super.updateTree(dt);
  }

  /// Skips targets that aren't visible. The margin, a full target height,
  /// leaves room for a target pulsing near the edge of the screen.
  @override
  void renderTree(Canvas canvas) {
    if (_isAboveScreen || _isBelowScreen) {
      return;
    }
    super.renderTree(canvas);
  }

  @override
  void update(double dt) {
    // Must happen before the on-screen check below, which returns early for
    // every on-screen target.
    _updateFade();

    if (_isPassedBottom || _absoluteY - height <= game.size.y) {
      // Target is still on the screen, or passed the bottom, where it's no
      // longer relevant.
      return;
    } else {
      _isPassedBottom = true;
    }

    if (PreferenceManager.get.difficulty.canMissTargets) {
      return;
    }

    if (_isMissTolerated) {
      return;
    }

    if (color == world.color && !_wasHit && !world.scrollingPaused) {
      world.handleTargetMissed(this, _board);
    }
  }

  /// Read from preferences every frame, so a change to how targets look
  /// shows right away, even mid-game.
  @override
  void render(Canvas canvas) {
    if (_isBroken) {
      return;
    }
    PreferenceManager.get.targetSkin.paint(
      canvas,
      index: _color.index,
      center: _center,
      radius: _circleRadius,
      opacity: opacity,
    );
  }

  void _handleCorrectHit() {
    add(_hitEffect = ScaleEffect.by(
      Vector2.all(_scaleDownBy),
      EffectController(duration: _scaleDownDuration),
    ));
    _addToBoard(PreferenceManager.get.targetSkin
        .hitEffect(index: _color.index, radius: _circleRadius));

    world.handleTargetHit(isCorrect: true);
  }

  void _handleIncorrectHit({int? tappedIndex}) {
    AudioManager.get.playIncorrectHit(tappedIndex);
    _endedRun = true;

    // Pulse the target 3 times so the user knows what they did wrong.
    add(ScaleEffect.by(
      Vector2.all(_scaleUpBy),
      SequenceEffectController([
        LinearEffectController(_scaleUpDuration),
        ReverseLinearEffectController(_scaleUpDuration),
        LinearEffectController(_scaleUpDuration),
        ReverseLinearEffectController(_scaleUpDuration),
        LinearEffectController(_scaleUpDuration),
        ReverseLinearEffectController(_scaleUpDuration),
      ]),
      onComplete: () {
        priority = 0;
        _board.priority = priority;
        _break();
      },
    ));
    priority = 1;
    _board.priority = priority;
    world.scrollingPaused = true;
  }

  /// Replaces this target with the skin's [TargetSkin.breakEffect], if it
  /// has one, and ends the run once it has played.
  void _break() {
    AudioManager.get.playBreak();

    var effect = PreferenceManager.get.targetSkin
        .breakEffect(index: _color.index, radius: _circleRadius);
    if (effect == null) {
      world.handleTargetHit(isCorrect: false);
      return;
    }

    _isBroken = true;
    _addToBoard(effect);
    effect.removed.then((_) => world.handleTargetHit(isCorrect: false));
  }

  /// Adds [effect] to the board at this target's center, so it scrolls with
  /// the board and isn't scaled with this target. Does nothing if [effect] is
  /// null.
  void _addToBoard(PositionComponent? effect) {
    if (effect == null) {
      return;
    }
    _board.add(effect..position.setFrom(position));
  }

  /// Fades miss-tolerated targets that match the current color, so players can
  /// see which matching targets they don't have to tap. Tolerated targets of
  /// other colors stay opaque, since tapping them still ends the run.
  void _updateFade() => _isFaded = _isMissTolerated && _color == world.color;

  void reset() {
    // A hit target is left scaled down. Setting the scale directly, rather
    // than with an effect, keeps resetting every target on a board cheap.
    // An unfinished hit effect is removed first, since it would otherwise
    // continue scaling the target once it's updated again. Other effects, such
    // as the incorrect hit pulse, are left to finish, since their completion
    // ends the run.
    _hitEffect?.removeFromParent();
    _hitEffect = null;
    scale.setValues(1, 1);

    _isPassedBottom = false;
    _wasHit = false;
    _endedRun = false;
    _isBroken = false;
    _isMissTolerated = false;
    _isFaded = false;
    _color = TargetColor.random();
  }

  /// Puts this target back in a fresh, untapped state if it's the one that
  /// ended the run. Used when a run is continued, so the target doesn't end
  /// the run again as soon as gameplay resumes.
  void resetIfEndedRun() {
    if (_endedRun) {
      reset();
    }
  }

  /// Allows this target to scroll off the screen without ending the run if
  /// it's below the absolute [y] position of a newly placed
  /// [MissToleranceLine], and revokes that allowance otherwise. Targets only
  /// end up above a new line after a rewind moves them back up.
  void updateMissTolerance(double y) => _isMissTolerated = _absoluteY > y;

  void pulse() => _handleIncorrectHit();
}
