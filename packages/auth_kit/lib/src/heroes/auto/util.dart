// Small SVG helpers the auto scenes need on top of kit.dart (owned by the auto porter):
// tight bounding boxes (SVG's objectBoundingBox is the tight geometry box, Skia's getBounds is the
// control-point box), exact objectBoundingBox linear gradients (the gradient space is scaled with
// the box, so a diagonal on a non-square box is skewed as SVG draws it), dashes, and the filter
// region clip (x −p%, width 100 + 2p % of the box) of an SVG <filter>.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../engine/svg.dart';

final Map<String, Rect> _tight = {};

/// The tight geometry box of [p] (SVG getBBox), sampled along the outline.
Rect tightBounds(Path p) {
  var l = double.infinity,
      t = double.infinity,
      r = -double.infinity,
      b = -double.infinity;
  for (final m in p.computeMetrics()) {
    final n = math.max(8, (m.length / .5).ceil());
    for (var i = 0; i <= n; i++) {
      final tg = m.getTangentForOffset(m.length * i / n);
      if (tg == null) continue;
      final o = tg.position;
      l = math.min(l, o.dx);
      t = math.min(t, o.dy);
      r = math.max(r, o.dx);
      b = math.max(b, o.dy);
    }
  }
  if (l == double.infinity) return p.getBounds();
  return Rect.fromLTRB(l, t, r, b);
}

/// The tight box of (static) SVG path data [d], cached.
Rect dBounds(String d) => _tight.putIfAbsent(d, () => tightBounds(svgPath(d)));

/// `<linearGradient x1 y1 x2 y2>` (objectBoundingBox) over [b], exactly as SVG maps it.
ui.Gradient bbLinear(
  Rect b,
  double x1,
  double y1,
  double x2,
  double y2,
  List<Color> colors,
  List<double> stops,
) {
  final m = Matrix4.identity()
    ..translateByDouble(b.left, b.top, 0, 1)
    ..scaleByDouble(
      b.width == 0 ? 1 : b.width,
      b.height == 0 ? 1 : b.height,
      1,
      1,
    );
  return ui.Gradient.linear(
    Offset(x1, y1),
    Offset(x2, y2),
    colors,
    stops,
    TileMode.clamp,
    m.storage,
  );
}

/// A radial gradient over [b] (svgRadial).
ui.Gradient bbRadial(
  Rect b,
  double cx,
  double cy,
  double r,
  List<Color> colors,
  List<double> stops,
) => svgRadial(b, Offset(cx, cy), r, colors, stops);

/// [p] dashed by [pattern] (user units), starting [offset] into the pattern (stroke-dashoffset).
Path dashPath(Path p, List<double> pattern, {double offset = 0}) {
  final out = Path();
  final period = pattern.fold(0.0, (a, x) => a + x);
  if (period <= 0) return p;
  for (final m in p.computeMetrics()) {
    // position along the pattern at the start of this subpath
    var phase = offset % period;
    if (phase < 0) phase += period;
    var i = 0;
    while (phase >= pattern[i]) {
      phase -= pattern[i];
      i = (i + 1) % pattern.length;
    }
    var d = 0.0;
    var left = pattern[i] - phase;
    while (d < m.length) {
      final e = math.min(m.length, d + left);
      if (i.isEven) out.addPath(m.extractPath(d, e), Offset.zero);
      d = e;
      i = (i + 1) % pattern.length;
      left = pattern[i];
    }
  }
  return out;
}

/// [p] dashed with `pathLength="1"`: the pattern and offset are fractions of the length.
Path dashUnit(Path p, List<double> pattern, {double offset = 0}) {
  final total = p.computeMetrics().fold(0.0, (a, m) => a + m.length);
  return dashPath(p, [
    for (final x in pattern) x * total,
  ], offset: offset * total);
}

/// An SVG `<filter x="-f" y="-f" width="1+2f" height="1+2f">` region of a shape whose box is [b]:
/// the filter's output is clipped to it.
Rect filterRegion(Rect b, double f) => Rect.fromLTRB(
  b.left - b.width * f,
  b.top - b.height * f,
  b.right + b.width * f,
  b.bottom + b.height * f,
);

/// Draws [draw] clipped to [r].
void clipped(Canvas canvas, Rect r, void Function() draw) {
  canvas.save();
  canvas.clipRect(r);
  draw();
  canvas.restore();
}

/// A circle's path (SVG `<circle>`: starts at the right, clockwise).
Path circlePath(double cx, double cy, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

/// `n.toFixed(k)` read back as a number.
double fx(double n, int k) => double.parse(n.toStringAsFixed(k));
