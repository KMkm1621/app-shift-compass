import 'dart:ui' show FrameTiming, PlatformDispatcher, TimingsCallback;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Device-adaptive motion quality.
///
/// `AppMotionTier.start()` (called in main) watches the first ~90 rendered
/// frames after start-up. When the 90th-percentile build or raster time
/// misses the 60 fps budget, the app switches to **lite**: blur and particle
/// effects step down, durations shorten slightly and staggers get tighter —
/// the same choreography, cheaper to draw. Fast phones stay on full quality;
/// 120 Hz screens keep full fidelity. Debug builds (and the web preview) never
/// measure, so the preview shows the full design.
///
/// The builder's Tuning → Quality can force `full` or `lite`.
abstract final class AppMotionTier {
  static final ValueNotifier<bool> measuredLite = ValueNotifier<bool>(false);

  /// Display refresh rate (60 when unknown).
  static double get refreshRate {
    try {
      final displays = PlatformDispatcher.instance.displays;
      if (displays.isEmpty) return 60;
      final r = displays.first.refreshRate;
      return r > 0 ? r : 60;
    } catch (_) {
      return 60;
    }
  }

  static bool get highRefresh => refreshRate >= 90;

  /// Last measurement, for the motion report / debugging.
  static Duration? p90Build;
  static Duration? p90Raster;

  static bool _started = false;

  static void start({int sampleFrames = 90, Duration warmUp = const Duration(milliseconds: 800)}) {
    if (_started || kDebugMode || kIsWeb) return;
    _started = true;
    final clock = Stopwatch()..start();
    final build = <int>[];
    final raster = <int>[];
    late final TimingsCallback callback;
    callback = (List<FrameTiming> timings) {
      if (clock.elapsed < warmUp) return;
      for (final t in timings) {
        build.add(t.buildDuration.inMicroseconds);
        raster.add(t.rasterDuration.inMicroseconds);
      }
      if (build.length < sampleFrames) return;
      SchedulerBinding.instance.removeTimingsCallback(callback);
      final b = _p90(build);
      final r = _p90(raster);
      p90Build = Duration(microseconds: b);
      p90Raster = Duration(microseconds: r);
      const budget = 16667; // one 60 Hz frame, µs
      measuredLite.value = b > budget || r > budget;
    };
    SchedulerBinding.instance.addTimingsCallback(callback);
  }

  static int _p90(List<int> xs) {
    final s = [...xs]..sort();
    return s[((s.length - 1) * 0.9).round()];
  }
}
