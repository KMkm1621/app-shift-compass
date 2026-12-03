// Small SVG helpers the social scenes need beyond scene_kit.dart: shapes built
// as SVG builds them (where the outline starts, for dashes), dashing, and the
// `translateX` jolt every social-2 scene shares.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';

/// An SVG `<circle>` / `<ellipse>` outline: starts at (cx + rx, cy) and runs clockwise (as SVG does, for dashes).
Path svgEllipsePath(double cx, double cy, double rx, double ry) => Path()
  ..moveTo(cx + rx, cy)
  ..arcToPoint(Offset(cx - rx, cy), radius: Radius.elliptical(rx, ry))
  ..arcToPoint(Offset(cx + rx, cy), radius: Radius.elliptical(rx, ry))
  ..close();

/// An SVG `<rect rx ry>` outline: starts at (x + rx, y) and runs clockwise.
Path svgRectPath(
  double x,
  double y,
  double w,
  double h,
  double rx, [
  double? ry,
]) {
  var a = rx, b = ry ?? rx;
  a = math.min(a, w / 2);
  b = math.min(b, h / 2);
  final p = Path()..moveTo(x + a, y);
  p.lineTo(x + w - a, y);
  if (a > 0) {
    p.arcToPoint(Offset(x + w, y + b), radius: Radius.elliptical(a, b));
  }
  p.lineTo(x + w, y + h - b);
  if (a > 0) {
    p.arcToPoint(Offset(x + w - a, y + h), radius: Radius.elliptical(a, b));
  }
  p.lineTo(x + a, y + h);
  if (a > 0) {
    p.arcToPoint(Offset(x, y + h - b), radius: Radius.elliptical(a, b));
  }
  p.lineTo(x, y + b);
  if (a > 0) p.arcToPoint(Offset(x + a, y), radius: Radius.elliptical(a, b));
  p.close();
  return p;
}

/// `stroke-dasharray: on off` (with `stroke-dashoffset`), contour by contour.
Path dashed(Path src, double on, double off, {double offset = 0}) {
  final out = Path(), period = on + off;
  for (final m in src.computeMetrics()) {
    var d = -(offset % period);
    while (d < m.length) {
      final a = math.max(0.0, d), b = math.min(m.length, d + on);
      if (b > a) out.addPath(m.extractPath(a, b), Offset.zero);
      d += period;
    }
  }
  return out;
}

/// A line drawn from its start to [v] of its length (`pathLength="1"`, dash `1 1`, offset `1 − v`).
Path lineTo01(double x1, double y1, double x2, double y2, double v) {
  final p = Path();
  if (v <= 0) return p;
  final k = math.min(1.0, v);
  return p
    ..moveTo(x1, y1)
    ..lineTo(x1 + (x2 - x1) * k, y1 + (y2 - y1) * k);
}

/// The social-2 jolt: `.sc-all` shakes `translateX(0 −6 5 −3 1.5 0)` over 420 ms.
double socialJolt(AuHeroFrame f) => erring(f)
    ? kf(sub(f, 420, 420), const [
        (0, 0),
        (.2, -6),
        (.4, 5),
        (.6, -3),
        (.8, 1.5),
        (1, 0),
      ])
    : 0;

/// `toFixed(n)` as the JS writes attributes.
double fx(double v, int n) {
  final m = math.pow(10, n);
  return (v * m).round() / m;
}
