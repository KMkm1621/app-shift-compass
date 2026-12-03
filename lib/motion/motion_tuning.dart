/// Per-app motion tuning set from the builder (Preview → Feel → Tuning).
///
/// The values live in `motion_tuning.g.dart`, which the FlutterGo host
/// rewrites; feature code never edits them. Defaults change nothing.
library;

/// Haptics level; [style] follows the app's motion style.
enum MotionHapticsLevel { style, none, light, rich }

/// Effect quality. [auto] measures the device's first frames and drops to
/// lite on a phone that can't hold 60 fps (see `AppMotionTier`).
enum MotionQuality { auto, full, lite }

class MotionTuning {
  const MotionTuning({
    this.speed = 1.0,
    this.familiarity = true,
    this.haptics = MotionHapticsLevel.style,
    this.quality = MotionQuality.auto,
    this.situational = true,
    this.sounds = false,
  });

  /// Duration multiplier: 0.85 faster · 1.0 as designed · 1.2 slower.
  final double speed;

  /// Entrances calm down on repeat visits to a screen (`AppFamiliarity`).
  final bool familiarity;
  final MotionHapticsLevel haptics;
  final MotionQuality quality;

  /// Motion fits the moment: night, large text, low power (`AppMotionContext`).
  final bool situational;

  /// Feedback tokens also play UI sounds (`AppSound`).
  final bool sounds;
}
