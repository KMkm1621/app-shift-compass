import 'package:flutter/material.dart';

import 'app_draw_check.dart';
import 'app_haptics.dart';
import 'app_motion.dart';
import 'app_success.dart';

/// How big a moment is.
enum CelebrationLevel { small, medium, big }

/// Celebration that matches the achievement: the 1st order and the 100th
/// order should not feel the same, and the 5th habit ticked today is not the
/// first streak ever.
abstract final class AppCelebration {
  /// Counts that deserve the big moment.
  static const Set<int> milestones = <int>{10, 25, 50, 100, 250, 500};

  static DateTime? _lastBig;

  /// Visible for tests.
  static void resetForTest() => _lastBig = null;

  static bool isMilestone(int n) => milestones.contains(n) || (n >= 1000 && n % 1000 == 0);

  /// Picks the level from what happened.
  ///
  /// - **big**: the first time ever, a milestone count, a personal best, or
  ///   everything for today done (`done == total`).
  /// - **medium**: every 5th time, or a streak of 3+.
  /// - **small**: everything else — a quick tick, not a party.
  ///
  /// A second big moment within 10 minutes plays as medium (no confetti
  /// fatigue).
  static CelebrationLevel levelFor({
    int count = 1,
    bool firstTime = false,
    bool personalBest = false,
    int? done,
    int? total,
    int streak = 0,
    DateTime? now,
  }) {
    final t = now ?? DateTime.now();
    final allDone = done != null && total != null && total > 0 && done >= total;
    CelebrationLevel level;
    if (firstTime || personalBest || allDone || isMilestone(count)) {
      level = CelebrationLevel.big;
    } else if ((count > 0 && count % 5 == 0) || streak >= 3) {
      level = CelebrationLevel.medium;
    } else {
      level = CelebrationLevel.small;
    }
    if (level == CelebrationLevel.big) {
      final last = _lastBig;
      if (last != null && t.difference(last) < const Duration(minutes: 10)) return CelebrationLevel.medium;
      _lastBig = t;
    }
    return level;
  }
}

/// Plays the celebration for [level]:
/// small = a check that draws itself + a light tick; medium = the app's
/// success moment without confetti; big = the success moment with confetti
/// (not at night, not under reduced motion — `AppSuccess` handles both).
///
/// ```dart
/// AppCelebrate(level: AppCelebration.levelFor(count: orders, firstTime: orders == 1))
/// ```
class AppCelebrate extends StatefulWidget {
  const AppCelebrate({
    super.key,
    required this.level,
    this.size = 88,
    this.color,
    this.delay = Duration.zero,
    this.semanticLabel = 'Done',
  });

  final CelebrationLevel level;
  final double size;
  final Color? color;
  final Duration delay;
  final String semanticLabel;

  @override
  State<AppCelebrate> createState() => _AppCelebrateState();
}

class _AppCelebrateState extends State<AppCelebrate> {
  @override
  void initState() {
    super.initState();
    // AppSuccess plays its own success haptic; the small tick gets a light one.
    if (widget.level == CelebrationLevel.small) AppHaptics.selection();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.level) {
      CelebrationLevel.small => SizedBox.square(
          dimension: widget.size,
          child: Center(
            child: AppDrawCheck(
              size: widget.size * 0.45,
              color: widget.color,
              delay: widget.delay,
              semanticLabel: widget.semanticLabel,
            ),
          ),
        ),
      CelebrationLevel.medium => AppSuccess(
          size: widget.size,
          color: widget.color,
          delay: widget.delay,
          confetti: false,
          semanticLabel: widget.semanticLabel,
        ),
      CelebrationLevel.big => AppSuccess(
          size: widget.size * 1.15,
          color: widget.color,
          delay: widget.delay,
          confetti: !AppMotion.lite,
          semanticLabel: widget.semanticLabel,
        ),
    };
  }
}
