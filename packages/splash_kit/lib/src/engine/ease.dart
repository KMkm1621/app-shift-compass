import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// The kit's curves — the same values as `Splash.EASE` in engine.js (and
/// Halo Motion in Flutter).
abstract final class Ease {
  static const Curve out = Cubic(.23, 1, .32, 1);
  static const Curve inOut = Cubic(.77, 0, .175, 1);
  static const Curve drawer = Cubic(.32, .72, 0, 1);
  static const Curve emphasized = Cubic(.05, .7, .1, 1);
  static const Curve exit = Cubic(.4, 0, .2, 1);
  static const Curve pop = Cubic(.34, 1.56, .64, 1);
  static const Curve linear = Curves.linear;

  /// Gravity, `FALL` in the variant files: speeds up into a landing (only
  /// for things that fall).
  static const Curve fall = Cubic(.55, 0, .85, .45);

  /// `cubic-bezier(a, b, c, d)` written inline in a splash.
  static Curve cb(double a, double b, double c, double d) => Cubic(a, b, c, d);

  /// CSS `steps(n, end)` (or `steps(n, start)` with [start]): the value
  /// jumps in [n] equal steps — `steps(1, end)` holds a keyframe segment's
  /// start value until its end. Also as a keyframe easing (`Kf(ease:)`).
  static Curve steps(int n, {bool start = false}) => StepsCurve(n, start: start);
}

/// CSS `steps(n, end | start)` ([Ease.steps]). Unlike Flutter's
/// [Curve.transform], t = 0 with `start` is already the first step (CSS).
class StepsCurve extends Curve {
  const StepsCurve(this.n, {this.start = false});
  final int n;
  final bool start;

  @override
  double transform(double t) => transformInternal(t);

  @override
  double transformInternal(double t) {
    if (t >= 1) return 1;
    if (t < 0) return 0;
    final k = start ? (t * n).floor() + 1 : (t * n).floor();
    return math.min(k, n) / n;
  }
}

/// A spring as a sampled curve plus its settle time — a straight port of
/// `spring()` in engine.js (the same Euler steps, the same 41 points), so the
/// Flutter motion matches the CSS `linear()` easing exactly.
class Spring {
  Spring._(this.durationMs, this.curve, this.overshoot);

  factory Spring(double stiffness, double dampingRatio) {
    final k = stiffness, c = 2 * dampingRatio * math.sqrt(k);
    double x = 0, v = 0, t = 0;
    const dt = 1 / 600;
    final ts = <double>[], xs = <double>[];
    double last = 0, peak = 0;
    while (t < 3) {
      final a = -k * (x - 1) - c * v;
      v += a * dt;
      x += v * dt;
      t += dt;
      ts.add(t);
      xs.add(x);
      if (x > peak) peak = x;
      if ((x - 1).abs() > .002 || v.abs() > .02) last = t;
    }
    final dur = last < .12 ? .12 : last;
    const n = 40;
    final out = <double>[];
    for (var i = 0; i <= n; i++) {
      final target = (i / n) * dur;
      var j = ts.indexWhere((q) => q >= target);
      if (j < 0) j = ts.length - 1;
      out.add(i == 0 ? 0 : i == n ? 1 : double.parse(xs[j].toStringAsFixed(4)));
    }
    return Spring._((dur * 1000).round(), PointsCurve(out), peak - 1);
  }

  final int durationMs;
  final Curve curve;
  final double overshoot;

  static final Spring pop = Spring(800, .6);
  static final Spring soft = Spring(380, .8);
  static final Spring snappy = Spring(700, .9);
  static final Spring slow = Spring(200, .8);

}
/// CSS `linear(p0, p1, …, pn)` with evenly spaced points.
class PointsCurve extends Curve {
  const PointsCurve(this.points);
  final List<double> points;

  @override
  double transform(double t) {
    if (t <= 0) return points.first;
    if (t >= 1) return points.last;
    final f = t * (points.length - 1);
    final i = f.floor();
    final r = f - i;
    return points[i] + (points[i + 1] - points[i]) * r;
  }

  @override
  double transformInternal(double t) => transform(t);
}
