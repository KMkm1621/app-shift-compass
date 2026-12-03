import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The kit's ease-out (`cubic-bezier(.23,1,.32,1)`, `--au-ease`, Splash `EASE.out`).
const Cubic kAuEase = Cubic(.23, 1, .32, 1);

/// The words' rise (`cubic-bezier(.16,1,.3,1)`).
const Cubic kAuWordEase = Cubic(.16, 1, .3, 1);

/// The leaving screen (`cubic-bezier(.4,0,1,1)`): an exit, so it speeds away.
const Cubic kAuExitEase = Cubic(.4, 0, 1, 1);

/// `--au-quick` and `--au-enter`.
const Duration kAuQuick = Duration(milliseconds: 160),
    kAuEnter = Duration(milliseconds: 220);

/// A spring as Splash `spring(stiffness, dampingRatio)` (mass 1) sampled into a
/// curve, with its settle time — the HTML's `linear(…)` easings.
class AuSpringCurve extends Curve {
  AuSpringCurve(double stiffness, double ratio) {
    final k = stiffness, c = 2 * ratio * math.sqrt(k);
    var x = 0.0, v = 0.0, t = 0.0;
    const dt = 1 / 600;
    final pts = <(double, double)>[];
    var last = 0.0;
    while (t < 3) {
      final a = -k * (x - 1) - c * v;
      v += a * dt;
      x += v * dt;
      t += dt;
      pts.add((t, x));
      if ((x - 1).abs() > .002 || v.abs() > .02) last = t;
    }
    final dur = math.max(.12, last);
    duration = Duration(milliseconds: (dur * 1000).round());
    const n = 40;
    for (var i = 0; i <= n; i++) {
      final target = i / n * dur;
      final p = pts.firstWhere((q) => q.$1 >= target, orElse: () => pts.last);
      _ys.add(
        i == 0
            ? 0
            : i == n
            ? 1
            : double.parse(p.$2.toStringAsFixed(4)),
      );
    }
  }
  final List<double> _ys = [];
  late final Duration duration;

  @override
  double transformInternal(double t) {
    final f = t * (_ys.length - 1);
    final i = f.floor().clamp(0, _ys.length - 2);
    return _ys[i] + (_ys[i + 1] - _ys[i]) * (f - i);
  }

  /// Splash `SPRING.snappy` (700, .9): no visible bounce.
  static final snappy = AuSpringCurve(700, .9);
}

/// Where a screen's entrance stands, for the blocks under it (engine.js `entrance`).
class AuEntrance extends InheritedWidget {
  const AuEntrance({
    super.key,
    required this.t,
    required this.first,
    required this.dir,
    required this.rtl,
    required this.reduced,
    required this.stage,
    required super.child,
  });

  /// Milliseconds since the screen was put in (a listenable that ticks).
  final ValueNotifier<double> t;
  final bool first, rtl, reduced, stage;
  final int dir;

  static AuEntrance? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuEntrance>();

  @override
  bool updateShouldNotify(AuEntrance o) =>
      o.t != t || o.first != first || o.dir != dir;
}

/// One block's entrance: it rises in (first screen) or slides from the side
/// it comes from, 40 ms after the one before (min(i, 3)); stage families
/// start at 100 ms, 30 ms apart; Reduce Motion fades only (160 ms).
///
/// Invariant: the entrance never changes the shape of the tree above [child]
/// (always `Opacity` › `Transform`, at rest 1 and zero), so a block's state
/// (a field's focus and input connection, a tick's animation) lives through
/// the end of its entrance.
class AuEnter extends StatelessWidget {
  const AuEnter({super.key, required this.i, required this.child, this.delay});
  final int i;

  /// An explicit delay (ms), else the family's stagger.
  final double? delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final e = AuEntrance.of(context);
    if (e == null) return child;
    return ValueListenableBuilder<double>(
      valueListenable: e.t,
      child: child,
      builder: (context, ms, child) {
        final (opacity, offset) = _at(e, ms);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(offset: offset, child: child),
        );
      },
    );
  }

  /// Where the block stands [ms] into its screen's entrance: (opacity, offset).
  (double, Offset) _at(AuEntrance e, double ms) {
    if (e.reduced) return (auClamp(ms / 160, 0, 1), Offset.zero);
    final s = e.rtl ? -1 : 1;
    final double d, dx, dy;
    if (e.stage) {
      d = delay ?? math.min(140, 100 + i * 30).toDouble();
      dx = e.first ? 0 : 14.0 * e.dir * s;
      dy = e.first ? 18 : 0;
    } else {
      d = delay ?? math.min(i, 3) * 40.0;
      dx = e.first ? 0 : 18.0 * e.dir * s;
      dy = e.first ? 14 : 0;
    }
    final p = kAuEase.transform(auClamp((ms - d) / 360, 0, 1));
    if (p >= 1) return (1, Offset.zero);
    return (p, Offset(dx * (1 - p), dy * (1 - p)));
  }
}

/// A value that follows [target] over [duration] on [curve] (a CSS
/// `transition`); jumps when [duration] is zero (stills, Reduce Motion).
class AuTween extends StatelessWidget {
  const AuTween({
    super.key,
    required this.target,
    required this.duration,
    this.curve = kAuEase,
    required this.builder,
    this.child,
  });
  final double target;
  final Duration duration;
  final Curve curve;
  final Widget Function(BuildContext context, double v, Widget? child) builder;
  final Widget? child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: target),
    duration: duration,
    curve: curve,
    builder: builder,
    child: child,
  );
}

double auClamp(double x, double lo, double hi) =>
    x < lo ? lo : (x > hi ? hi : x);
