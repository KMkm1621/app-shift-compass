import 'package:flutter/services.dart';

import 'app_motion.dart';
import 'app_sound.dart';

/// Haptic tokens: every motion moment that should be felt calls one of
/// these instead of `HapticFeedback.*`, so feel is as consistent as timing.
///
/// | Token       | When                                           |
/// |-------------|------------------------------------------------|
/// | `tap`       | a custom tappable fires (AppPressable)         |
/// | `selection` | toggle, picker tick, segmented change, tab     |
/// | `threshold` | a drag crosses its commit point (once)         |
/// | `commit`    | a gesture or action commits (swipe done, add)  |
/// | `success`   | a completion moment (AppSuccess, done check)   |
/// | `warning`   | a destructive confirm, a limit reached         |
/// | `error`     | a failed action (paired with AppShake + text)  |
///
/// Strength follows the app's haptics level (`AppMotion.haptics`): `none`
/// plays nothing, `light` keeps everything gentle, `rich` uses the stronger
/// impact for commit / success / error. One haptic per gesture.
abstract final class AppHaptics {
  static bool get _off => AppMotion.haptics == MotionHaptics.none;
  static bool get _rich => AppMotion.haptics == MotionHaptics.rich;

  // Each token is one moment for two senses: the vibration here and the
  // matching sound cue (`AppSound`, only when Tuning → Sounds is on).

  static void tap() {
    AppSound.play(SoundCue.tap);
    if (_off) return;
    _rich ? HapticFeedback.lightImpact() : HapticFeedback.selectionClick();
  }

  static void selection() {
    AppSound.play(SoundCue.selection);
    if (_off) return;
    HapticFeedback.selectionClick();
  }

  static void threshold() {
    AppSound.play(SoundCue.threshold);
    if (_off) return;
    HapticFeedback.selectionClick();
  }

  static void commit() {
    AppSound.play(SoundCue.commit);
    if (_off) return;
    _rich ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
  }

  static void success() {
    AppSound.play(SoundCue.success);
    if (_off) return;
    _rich ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
  }

  static void warning() {
    AppSound.play(SoundCue.warning);
    if (_off) return;
    HapticFeedback.mediumImpact();
  }

  static void error() {
    AppSound.play(SoundCue.error);
    if (_off) return;
    _rich ? HapticFeedback.heavyImpact() : HapticFeedback.mediumImpact();
  }
}
