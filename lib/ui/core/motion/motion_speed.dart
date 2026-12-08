import 'package:flutter/material.dart';

/// Player-selectable motion speed used for table animations.
///
/// `normal` runs at the durations listed in `docs/design/design-contract.md`.
/// `fast` trims animations and the pauses between moves to three quarters:
/// quicker, still readable. `reduced` is for players who motion bothers:
/// cards fade in where they land instead of travelling, curves go linear,
/// idle pulses stop, and the pauses between moves stay at normal length so
/// every move can still be followed.
enum MotionSpeed {
  /// Default speed.
  normal(1.0, pace: 1.0),

  /// Quick-but-still-animated speed.
  fast(0.75, pace: 0.75),

  /// Reduced motion: cards fade in place, linear curves, no idle pulses,
  /// normal pacing.
  reduced(0.6, pace: 1.0);

  const MotionSpeed(this.multiplier, {required this.pace});

  /// Animation duration multiplier vs. the design-doc normal value. Reduced
  /// motion's fades are shorter than the travel they replace.
  final double multiplier;

  /// Multiplier for the pauses between moves (a CPU's read pause, the beat
  /// after a meld), which give the player time to see each move.
  final double pace;

  /// Restores the enum from its persisted name.
  static MotionSpeed fromName(String? name) {
    for (final value in MotionSpeed.values) {
      if (value.name == name) {
        return value;
      }
    }
    return MotionSpeed.normal;
  }
}

/// Resolved motion settings shared down the widget tree.
///
/// Created by [MotionScope] so widgets can query a single [Duration] without
/// re-deriving the multiplier on every frame. The [reduced] flag is true when
/// either the user picked [MotionSpeed.reduced] or the OS reported
/// `MediaQuery.disableAnimations` (per WCAG `prefers-reduced-motion`).
@immutable
class MotionSettings {
  /// Creates resolved motion settings.
  const MotionSettings({required this.speed, required this.osReducedMotion});

  /// User-selected speed.
  final MotionSpeed speed;

  /// True when the platform reports `MediaQuery.disableAnimations`.
  final bool osReducedMotion;

  /// Effective speed once OS reduced-motion is applied.
  MotionSpeed get effectiveSpeed =>
      osReducedMotion ? MotionSpeed.reduced : speed;

  /// Convenience flag.
  bool get reduced => effectiveSpeed == MotionSpeed.reduced;

  /// Scales an animation's base duration by the effective multiplier.
  Duration scale(Duration base) {
    final ms = (base.inMilliseconds * effectiveSpeed.multiplier).round();
    return Duration(milliseconds: ms);
  }

  /// Scales a pause between moves by the effective pace.
  Duration pace(Duration base) {
    final ms = (base.inMilliseconds * effectiveSpeed.pace).round();
    return Duration(milliseconds: ms);
  }

  /// Returns the curve to use for a given base curve, swapping to linear in
  /// reduced mode so easing does not introduce additional movement.
  Curve curve(Curve base) => reduced ? Curves.linear : base;

  @override
  bool operator ==(Object other) {
    return other is MotionSettings &&
        other.speed == speed &&
        other.osReducedMotion == osReducedMotion;
  }

  @override
  int get hashCode => Object.hash(speed, osReducedMotion);
}

/// Opacity of a reduced-motion card that fades in where it lands, at
/// animation progress [value] (0..1): fully shown by 40% so the card reads
/// for the rest of the beat.
double reducedMotionFadeIn(double value) =>
    (value / 0.4).clamp(0.0, 1.0).toDouble();

/// Inherited motion scope.
///
/// Wrap the app shell once with [MotionScope] and any descendant widget can
/// call `MotionScope.of(context)` to scale durations and choose curves
/// without holding a reference to the preferences repository.
class MotionScope extends InheritedWidget {
  /// Creates a motion scope.
  const MotionScope({super.key, required this.settings, required super.child});

  /// Resolved settings exposed to descendants.
  final MotionSettings settings;

  /// Reads the nearest [MotionSettings] (falls back to normal speed +
  /// OS-aware reduced flag pulled from the ambient [MediaQuery]).
  static MotionSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    if (scope != null) {
      return scope.settings;
    }
    final disable = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return MotionSettings(speed: MotionSpeed.normal, osReducedMotion: disable);
  }

  @override
  bool updateShouldNotify(covariant MotionScope oldWidget) {
    return oldWidget.settings != settings;
  }
}

/// Canonical animation durations used across the table.
///
/// All values are the `Normal` speed from `docs/design/direction.md`. Call
/// `MotionSettings.scale(...)` (via [MotionScope.of]) to apply the speed
/// multiplier where the animation actually runs.
abstract final class TableMotion {
  /// CPU read-pause before any action becomes visible.
  static const cpuReadPause = Duration(milliseconds: 360);

  /// CPU move tween duration.
  static const cpuMove = Duration(milliseconds: 140);

  /// CPU card-flight duration in normal turn pacing (a draw, a taken
  /// discard, a throw). Long enough that the card visibly travels between
  /// the pile and the seat instead of popping into the hand.
  static const cpuFlight = Duration(milliseconds: 440);

  /// Fast CPU read-pause before each visible action. Kept tight so quiet
  /// draw/discard turns feel snappy; meaningful actions get their own dwell
  /// via [cpuPostMeldDwell].
  static const fastCpuReadPause = Duration(milliseconds: 220);

  /// Fast CPU pause between visible actions.
  static const fastCpuActionGap = Duration(milliseconds: 160);

  /// Fast CPU card-flight duration. Still a readable trip: fast mode trims
  /// pauses between actions, not the card's travel.
  static const fastCpuFlight = Duration(milliseconds: 340);

  /// Extra dwell after a CPU meld or cover so the player can absorb the new
  /// table-side cards (and any joker-declaration cue) before the next action.
  /// The meld flight itself supplies the visual beat; this dwell only covers
  /// the chip-reading window once the cards have landed.
  static const cpuPostMeldDwell = Duration(milliseconds: 520);

  /// Fast-mode dwell after a CPU meld or cover.
  static const fastCpuPostMeldDwell = Duration(milliseconds: 380);

  /// Full duration of the multi-card "set leaving the hand for the table"
  /// flight (the fan of cards travelling from a seat's hand to its meld
  /// lane). Long enough to read each card in the fan, short enough not to
  /// drag the turn pacing.
  static const meldFlightNormal = Duration(milliseconds: 450);

  /// Fast-mode duration for the multi-card meld flight.
  static const meldFlightFast = Duration(milliseconds: 280);

  /// Gap between successive set-flights when a single play-meld action
  /// produces more than one meld (e.g. an opening that drops two sets at
  /// once). Gives the eye a beat to land on the previous set before the
  /// next leaves the hand.
  static const meldInterSetDelayNormal = Duration(milliseconds: 440);

  /// Fast-mode inter-set delay.
  static const meldInterSetDelayFast = Duration(milliseconds: 280);

  /// Fifty heat pulse on claim.
  static const fiftyHeatPulse = Duration(milliseconds: 1400);

  /// Splash dwell time before crossfading to the home screen.
  static const splashDwell = Duration(milliseconds: 1200);
}
