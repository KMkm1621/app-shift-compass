import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// SVG path data (`d="…"`) → a [Path], in the SVG's own user units. Every
/// command of SVG 1.1 (M L H V C S Q T A Z, absolute and relative, implicit
/// repeats and `1.5.5`-style numbers), so a scene's paths are copied from the
/// HTML verbatim. Parsed paths are cached by their string.
Path svgPath(String d) => _cache.putIfAbsent(d, () => _parse(d));
final Map<String, Path> _cache = {};

Path _parse(String d) {
  final p = Path();
  final toks = RegExp(
    r'[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?',
  ).allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  var cmd = '';
  double x = 0, y = 0, sx = 0, sy = 0; // current and subpath start
  double? cx2, cy2; // last control point (for S / T)
  String last = '';
  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(toks[i++]);
  bool flag() {
    // arc flags may be written without separators ("a5 5 0 011 1")
    final t = toks[i];
    if (t.length > 1 && (t[0] == '0' || t[0] == '1') && !t.contains('.')) {
      toks[i] = t.substring(1);
      return t[0] == '1';
    }
    i++;
    return t == '1';
  }

  while (i < toks.length) {
    if (isCmd(toks[i])) {
      cmd = toks[i++];
    } else if (cmd == '') {
      i++;
      continue;
    }
    final rel = cmd == cmd.toLowerCase();
    final c = cmd.toUpperCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (c) {
      case 'M':
        x = ox + n();
        y = oy + n();
        p.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L'; // following pairs are line-tos
        cx2 = null;
      case 'L':
        x = ox + n();
        y = oy + n();
        p.lineTo(x, y);
        cx2 = null;
      case 'H':
        x = ox + n();
        p.lineTo(x, y);
        cx2 = null;
      case 'V':
        y = oy + n();
        p.lineTo(x, y);
        cx2 = null;
      case 'C':
        final x1 = ox + n(), y1 = oy + n(), x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx2 = x2;
        cy2 = y2;
      case 'S':
        final x1 = (last == 'C' || last == 'S') && cx2 != null
            ? 2 * x - cx2
            : x;
        final y1 = (last == 'C' || last == 'S') && cy2 != null
            ? 2 * y - cy2
            : y;
        final x2 = ox + n(), y2 = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(x1, y1, x2, y2, x, y);
        cx2 = x2;
        cy2 = y2;
      case 'Q':
        final x1 = ox + n(), y1 = oy + n();
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx2 = x1;
        cy2 = y1;
      case 'T':
        final x1 = (last == 'Q' || last == 'T') && cx2 != null
            ? 2 * x - cx2
            : x;
        final y1 = (last == 'Q' || last == 'T') && cy2 != null
            ? 2 * y - cy2
            : y;
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(x1, y1, x, y);
        cx2 = x1;
        cy2 = y1;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag(), sweep = flag();
        final ex = ox + n(), ey = oy + n();
        if (rx == 0 || ry == 0) {
          p.lineTo(ex, ey);
        } else {
          p.arcToPoint(
            Offset(ex, ey),
            radius: Radius.elliptical(rx.abs(), ry.abs()),
            rotation: rot,
            largeArc: large,
            clockwise: sweep,
          );
        }
        x = ex;
        y = ey;
        cx2 = null;
      case 'Z':
        p.close();
        x = sx;
        y = sy;
        cx2 = null;
    }
    last = c;
  }
  return p;
}

/// A path drawn up to [t] of its length (SVG `pathLength="1"` with
/// `stroke-dasharray: 1; stroke-dashoffset: 1 - t`). Every contour is cut at
/// the same fraction of the whole length, in order, as one dash would.
Path svgTrim(Path path, double t) {
  if (t >= 1) return path;
  final out = Path();
  if (t <= 0) return out;
  final ms = path.computeMetrics().toList();
  final total = ms.fold(0.0, (a, m) => a + m.length);
  var left = total * t;
  for (final m in ms) {
    if (left <= 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
    left -= m.length;
  }
  return out;
}

/// One shape of a vector drawing in its viewBox units: a path with a fill
/// and/or a stroke. [paint] draws it onto a canvas already scaled to the
/// viewBox.
class SvgShape {
  const SvgShape(
    this.d, {
    this.fill,
    this.stroke,
    this.width = 1,
    this.cap = StrokeCap.butt,
    this.join = StrokeJoin.miter,
    this.opacity = 1,
  });
  final String d;
  final Color? fill, stroke;
  final double width, opacity;
  final StrokeCap cap;
  final StrokeJoin join;

  void paint(Canvas canvas, {double draw = 1, double alpha = 1}) {
    final path = svgPath(d);
    final a = opacity * alpha;
    if (fill != null) {
      canvas.drawPath(
        path,
        Paint()..color = fill!.withValues(alpha: fill!.a * a),
      );
    }
    if (stroke != null) {
      canvas.drawPath(
        svgTrim(path, draw),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = cap
          ..strokeJoin = join
          ..color = stroke!.withValues(alpha: stroke!.a * a),
      );
    }
  }
}

/// Fits a [vb]-sized viewBox into [size] as SVG's default
/// `preserveAspectRatio="xMidYMid meet"` does: returns the canvas transform.
void svgFit(Canvas canvas, Size size, Size vb) {
  final s = math.min(size.width / vb.width, size.height / vb.height);
  canvas.translate(
    (size.width - vb.width * s) / 2,
    (size.height - vb.height * s) / 2,
  );
  canvas.scale(s);
}

/// An SVG `<linearGradient x1 y1 x2 y2>` in objectBoundingBox units over [bounds].
ui.Gradient svgLinear(
  Rect bounds,
  Offset from,
  Offset to,
  List<Color> colors,
  List<double> stops,
) => ui.Gradient.linear(
  Offset(
    bounds.left + from.dx * bounds.width,
    bounds.top + from.dy * bounds.height,
  ),
  Offset(
    bounds.left + to.dx * bounds.width,
    bounds.top + to.dy * bounds.height,
  ),
  colors,
  stops,
);

/// An SVG `<radialGradient cx cy r>` in objectBoundingBox units over [bounds]
/// (an ellipse on a non-square box, as SVG draws it).
ui.Gradient svgRadial(
  Rect bounds,
  Offset c,
  double r,
  List<Color> colors,
  List<double> stops,
) {
  final m = Matrix4.identity()
    ..translateByDouble(
      bounds.left + c.dx * bounds.width,
      bounds.top + c.dy * bounds.height,
      0,
      1,
    )
    ..scaleByDouble(bounds.width * r, bounds.height * r, 1, 1);
  return ui.Gradient.radial(
    Offset.zero,
    1,
    colors,
    stops,
    TileMode.clamp,
    m.storage,
  );
}
