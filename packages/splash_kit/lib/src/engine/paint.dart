import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'args.dart';

/// CSS gradients interpolate their stops premultiplied (a stop with alpha
/// fades towards its neighbour's own hue: `#f80` → `transparent` stays
/// orange); Flutter's interpolate straight (through grey-black). This splits
/// each segment into [n] steps of premultiplied colour (`cmix`), for any
/// Flutter gradient: `final (cs, st) = premulStops(colors, stops);`.
/// [stops] null = spaced evenly. Opaque stops come back unchanged in look.
(List<Color>, List<double>) premulStops(List<Color> colors, List<double>? stops, {int n = 8}) {
  final st = stops ?? [for (var i = 0; i < colors.length; i++) colors.length == 1 ? 0.0 : i / (colors.length - 1)];
  if (colors.length < 2) return (colors, st);
  final cs = <Color>[], ss = <double>[];
  for (var i = 0; i < colors.length - 1; i++) {
    for (var k = 0; k < n; k++) {
      final t = k / n;
      cs.add(cmix(colors[i + 1], t, colors[i]));
      ss.add(st[i] + (st[i + 1] - st[i]) * t);
    }
  }
  cs.add(colors.last);
  ss.add(st.last);
  return (cs, ss);
}

/// CSS `radial-gradient(closest-side, c0, c1, …)` on a box: an ellipse that
/// touches the box's sides (Flutter's [RadialGradient] is a circle on the
/// shortest side). [at] is the centre (CSS `at x y`, fractions); [stops]
/// as in CSS (0..1 along the radius, null = spaced evenly).
///
/// A sized gradient, `radial-gradient(W% H% at X% Y%, …)`, is [size]:
/// `Size(W, H)` as fractions of the box (radii, as in CSS). A fade to
/// `transparent` is written as the colour at alpha 0 on each side (the
/// browser mixes premultiplied, so each side keeps its own hue).
class RadialGlow extends StatelessWidget {
  const RadialGlow({super.key, required this.colors, this.stops, this.at = const Offset(.5, .5), this.farthestCorner = false, this.size, this.premul = false}) : circle = false;

  /// CSS `radial-gradient(circle at X% Y%, …)`: a circle out to the box's
  /// farthest corner ([cssCircleFarthest]), measured on the painted box.
  const RadialGlow.circleAt({super.key, required this.colors, this.stops, this.at = const Offset(.5, .5), this.premul = false})
      : farthestCorner = false,
        size = null,
        circle = true;

  /// A `circle` (farthest-corner) instead of an ellipse ([RadialGlow.circleAt]).
  final bool circle;
  final List<Color> colors;
  final List<double>? stops;
  final Offset at;

  /// CSS default size (`farthest-corner`) instead of `closest-side`.
  final bool farthestCorner;

  /// Explicit radii (fractions of the box's width / height) instead of
  /// `closest-side` / `farthest-corner`.
  final Size? size;

  /// Mix the stops premultiplied, as CSS does ([premulStops]) — for stops
  /// of different alpha and hue (e.g. `color-mix(… , transparent)` stops).
  final bool premul;

  @override
  Widget build(BuildContext context) {
    final (cs, st) = premul ? premulStops(colors, stops) : (colors, stops);
    return CustomPaint(painter: _GlowPainter(cs, st, at, farthestCorner, size, circle), size: Size.infinite);
  }
}

/// The radius (px) of CSS `radial-gradient(circle at X% Y%, …)` on a [box]:
/// its default size, `farthest-corner` — the distance from the centre [at]
/// (fractions) to the box's farthest corner.
double cssCircleFarthest(Size box, Offset at) {
  final cx = at.dx * box.width, cy = at.dy * box.height;
  final dx = math.max(cx, box.width - cx), dy = math.max(cy, box.height - cy);
  return math.sqrt(dx * dx + dy * dy);
}

/// [cssCircleFarthest] as the radii fractions `RadialGlow(size:)`,
/// `CssRadialLayer(size:)` and `cssRadialShader(size:)` take.
Size cssCircleFarthestSize(Size box, Offset at) {
  final r = cssCircleFarthest(box, at);
  return Size(r / box.width, r / box.height);
}

/// The radii (px) of a CSS radial gradient's ellipse on a [box]: [size]
/// (fractions), else `closest-side`, or `farthest-corner` with [far].
(double, double) cssRadialRadii(Size box, Offset at, {Size? size, bool far = false}) {
  final c = Offset(at.dx * box.width, at.dy * box.height);
  if (size != null) return (size.width * box.width, size.height * box.height);
  if (far) {
    // farthest-corner ellipse keeps the closest-side aspect ratio, scaled
    // by √2 to reach the corner.
    final dx = (at.dx > .5 ? c.dx : box.width - c.dx), dy = (at.dy > .5 ? c.dy : box.height - c.dy);
    return (dx * 1.41421356, dy * 1.41421356);
  }
  return (at.dx > .5 ? box.width - c.dx : c.dx, at.dy > .5 ? box.height - c.dy : c.dy);
}

/// A CSS radial gradient's ellipse as a shader over a [box] (for painters
/// and `CssBackground` layers; see [RadialGlow] for the arguments).
Shader? cssRadialShader(Size box, List<Color> colors, List<double>? stops, {Offset at = const Offset(.5, .5), Size? size, bool far = false}) {
  final (rx, ry) = cssRadialRadii(box, at, size: size, far: far);
  if (rx <= 0 || ry <= 0) return null;
  final m = Matrix4.translationValues(at.dx * box.width, at.dy * box.height, 0)..scaleByDouble(1, ry / rx, 1, 1);
  return ui.Gradient.radial(Offset.zero, rx, colors, stops ?? [for (var i = 0; i < colors.length; i++) colors.length == 1 ? 0 : i / (colors.length - 1)], TileMode.clamp, m.storage);
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.colors, this.stops, this.at, this.far, this.sized, [this.circle = false]);
  final List<Color> colors;
  final List<double>? stops;
  final Offset at;
  final bool far;
  final Size? sized;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final c = Offset(at.dx * size.width, at.dy * size.height);
    double rx, ry;
    if (circle) {
      rx = ry = cssCircleFarthest(size, at);
    } else if (sized != null) {
      (rx, ry) = cssRadialRadii(size, at, size: sized);
    } else if (far) {
      // farthest-corner ellipse keeps the closest-side aspect ratio, scaled
      // by √2 to reach the corner.
      final dx = (at.dx > .5 ? c.dx : size.width - c.dx), dy = (at.dy > .5 ? c.dy : size.height - c.dy);
      rx = dx * 1.41421356;
      ry = dy * 1.41421356;
    } else {
      rx = (at.dx > .5 ? size.width - c.dx : c.dx);
      ry = (at.dy > .5 ? size.height - c.dy : c.dy);
    }
    if (rx <= 0 || ry <= 0) return;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1, ry / rx);
    final shader = RadialGradient(colors: colors, stops: stops, radius: .5).createShader(Rect.fromCircle(center: Offset.zero, radius: rx));
    // Paint the whole box (in the scaled space) so the last colour extends.
    final r = Rect.fromLTRB(-c.dx, -c.dy * rx / ry, size.width - c.dx, (size.height - c.dy) * rx / ry);
    canvas.drawRect(r, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.colors != colors || o.stops != stops || o.at != at || o.far != far || o.sized != sized || o.circle != circle;
}
