import 'package:flutter/services.dart';

import 'app_motion.dart';

/// The sound half of a feedback token. Same names as `AppHaptics`.
enum SoundCue { tap, selection, threshold, commit, success, warning, error }

/// Sound, motion and vibration as one: every `AppHaptics.*` token also plays
/// its sound cue, so a moment that moves and buzzes also sounds right —
/// designed together, never three separate decisions.
///
/// Off unless the builder's Tuning → "Sounds" is on, and muted at night
/// (`AppMotion.sounds`). Short UI sounds need a player the app provides:
///
/// ```dart
/// // main(), with audioplayers and assets/sounds/*.wav (fluttergo-motion-system §9e)
/// AppSound.player = (cue) => AudioPlayer().play(AssetSource('sounds/${cue.name}.wav'), volume: 0.4);
/// ```
///
/// Without a player, taps and selections fall back to the platform click.
abstract final class AppSound {
  /// Plays one cue (set in `main()` once the app has sound assets).
  static void Function(SoundCue cue)? player;

  static void play(SoundCue cue) {
    if (!AppMotion.sounds) return;
    final p = player;
    if (p != null) {
      try {
        p(cue);
      } catch (_) {
        // A missing asset must never break a tap.
      }
      return;
    }
    if (cue == SoundCue.tap || cue == SoundCue.selection) {
      SystemSound.play(SystemSoundType.click);
    }
  }
}
