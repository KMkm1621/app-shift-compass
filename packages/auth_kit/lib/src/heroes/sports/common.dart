// Small helpers the sports scenes share on top of auto/kit.dart (owned by the sports porter).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';

/// sports.js `bez(p, t)`: a point on the cubic Bézier [p] (4 points).
(double, double) bez(List<(double, double)> p, double t) {
  final u = 1 - t;
  double at(double Function((double, double)) k) =>
      u * u * u * k(p[0]) +
      3 * u * u * t * k(p[1]) +
      3 * u * t * t * k(p[2]) +
      t * t * t * k(p[3]);
  return (at((e) => e.$1), at((e) => e.$2));
}

/// The one-off jolt's progress (0..1), or null when no jolt runs: the error is not offline and the
/// hero's error clock [f] is still inside the [ms] long animation.
double? joltOf(AuHeroFrame f, int errorMs, int ms) {
  final k = f.errKind;
  if (k == null || k == 'offline' || f.err >= 1) return null;
  final e = runOf(f.err, errorMs, ms);
  return e >= 1 ? null : e;
}

/// The error pill's drop-in progress (260 ms; 1 when over or for stills).
double errIn(AuHeroFrame f, int errorMs) =>
    f.errKind == null ? 1 : runOf(f.err, errorMs, 260);

/// A gradient stop colour with an SVG `stop-opacity`.
Color so(int argb, double o) => Color(argb).withValues(alpha: o);

/// A radial `cx=.5 cy=.5 r=.5` fade from [c] at [o] to [c] at [o1] over [b] (the scenes' shadows,
/// pools and glows).
ui.Gradient fade(Rect b, Color c, double o, [double o1 = 0]) => svgRadial(
  b,
  const Offset(.5, .5),
  .5,
  [c.withValues(alpha: o), c.withValues(alpha: o1)],
  const [0, 1],
);

/// `skewX(a)` (degrees).
void skewX(Canvas canvas, double deg) =>
    canvas.skew(math.tan(deg * math.pi / 180), 0);

/// `n.toFixed(k)` read back.
double tf(double n, int k) => double.parse(n.toStringAsFixed(k));
