import 'dart:ui' show PlatformDispatcher;

/// Motion that fits the moment.
///
/// The same app should not move the same way at 2 am, in a walking user's
/// hand, on a phone at 5% battery, or for someone who reads with large text.
/// `AppMotion` reads these signals (unless Tuning → "Fit the moment" is off):
///
/// | Situation | Detected by | Motion |
/// |---|---|---|
/// | **night** (22:00–06:00 local) | the clock | ~10% slower, gentle haptics, no confetti |
/// | **comfort** (large or bold text) | the OS text settings | ~20% slower, firmer press feedback |
/// | **save energy** (low power / moving) | [lowPower] / [moving], set by the app | lite effects, shorter timing |
///
/// Battery saver and walking need a plugin the app may not have; an app that
/// has `battery_plus` / an activity plugin sets [lowPower] / [moving] from it.
abstract final class AppMotionContext {
  /// Battery saver is on (set from `battery_plus` when the app has it).
  static bool lowPower = false;

  /// The user is walking / in motion (set from an activity plugin).
  static bool moving = false;

  /// Overrides the clock in tests or for a "night mode" setting.
  static bool? nightOverride;

  /// Overrides the OS text settings in tests.
  static bool? comfortOverride;

  static bool get night {
    final o = nightOverride;
    if (o != null) return o;
    final h = DateTime.now().hour;
    return h >= 22 || h < 6;
  }

  /// Large (≥ 130%) or bold system text — usually a reader who wants calmer,
  /// clearer feedback.
  static bool get comfort {
    final o = comfortOverride;
    if (o != null) return o;
    try {
      final d = PlatformDispatcher.instance;
      return d.textScaleFactor >= 1.3 || d.accessibilityFeatures.boldText;
    } catch (_) {
      return false;
    }
  }

  static bool get saveEnergy => lowPower || moving;

  /// Duration multiplier from the situation (1 when nothing applies).
  static double get speedFactor => (night ? 1.1 : 1.0) * (comfort ? 1.2 : 1.0);
}
