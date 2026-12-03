import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'paint.dart';
import 'timeline.dart';

/// SVG path data (`d`) → [Path]: M L H V C S Q T A Z, absolute and relative.
Path parseSvgPath(String d) {
  final path = Path();
  final toks = RegExp(r'[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0;
  String cmd = 'M';
  double x = 0, y = 0, sx = 0, sy = 0;
  double? cx, cy; // last control point (for S / T)
  String prev = '';
  bool isCmd(String s) => RegExp(r'^[A-Za-z]$').hasMatch(s);
  double n() => double.parse(toks[i++]);
  bool flag() {
    // Arc flags can be packed ("0 01" / "011"): read one digit.
    final t = toks[i];
    if (t.length > 1 && (t.startsWith('0') || t.startsWith('1')) && !t.startsWith('0.') && !t.startsWith('1.')) {
      toks[i] = t.substring(1);
      return t[0] == '1';
    }
    i++;
    return t == '1' || t == '1.0';
  }

  while (i < toks.length) {
    if (isCmd(toks[i])) {
      cmd = toks[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final rel = cmd == cmd.toLowerCase();
    switch (cmd.toUpperCase()) {
      case 'M':
        x = (rel ? x : 0) + n();
        y = (rel ? y : 0) + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cx = cy = null;
      case 'L':
        x = (rel ? x : 0) + n();
        y = (rel ? y : 0) + n();
        path.lineTo(x, y);
        cx = cy = null;
      case 'H':
        x = (rel ? x : 0) + n();
        path.lineTo(x, y);
        cx = cy = null;
      case 'V':
        y = (rel ? y : 0) + n();
        path.lineTo(x, y);
        cx = cy = null;
      case 'C':
        final x1 = (rel ? x : 0) + n(), y1 = (rel ? y : 0) + n();
        final x2 = (rel ? x : 0) + n(), y2 = (rel ? y : 0) + n();
        final ex = (rel ? x : 0) + n(), ey = (rel ? y : 0) + n();
        path.cubicTo(x1, y1, x2, y2, ex, ey);
        cx = x2;
        cy = y2;
        x = ex;
        y = ey;
      case 'S':
        final x1 = 'CcSs'.contains(prev) && cx != null ? 2 * x - cx : x;
        final y1 = 'CcSs'.contains(prev) && cy != null ? 2 * y - cy : y;
        final x2 = (rel ? x : 0) + n(), y2 = (rel ? y : 0) + n();
        final ex = (rel ? x : 0) + n(), ey = (rel ? y : 0) + n();
        path.cubicTo(x1, y1, x2, y2, ex, ey);
        cx = x2;
        cy = y2;
        x = ex;
        y = ey;
      case 'Q':
        final x1 = (rel ? x : 0) + n(), y1 = (rel ? y : 0) + n();
        final ex = (rel ? x : 0) + n(), ey = (rel ? y : 0) + n();
        path.quadraticBezierTo(x1, y1, ex, ey);
        cx = x1;
        cy = y1;
        x = ex;
        y = ey;
      case 'T':
        final x1 = 'QqTt'.contains(prev) && cx != null ? 2 * x - cx : x;
        final y1 = 'QqTt'.contains(prev) && cy != null ? 2 * y - cy : y;
        final ex = (rel ? x : 0) + n(), ey = (rel ? y : 0) + n();
        path.quadraticBezierTo(x1, y1, ex, ey);
        cx = x1;
        cy = y1;
        x = ex;
        y = ey;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag(), sweep = flag();
        final ex = (rel ? x : 0) + n(), ey = (rel ? y : 0) + n();
        path.arcToPoint(Offset(ex, ey), radius: Radius.elliptical(rx, ry), rotation: rot, largeArc: large, clockwise: sweep);
        x = ex;
        y = ey;
        cx = cy = null;
      case 'Z':
        path.close();
        x = sx;
        y = sy;
        cx = cy = null;
    }
    prev = cmd;
  }
  return path;
}

final Map<String, Path> _svgPathCache = {};

/// [parseSvgPath], cached by its `d` string: a big path (a 720-segment
/// rosette, a sampled curve) is parsed once, not on every paint. The
/// returned [Path] is shared — do not modify it (copy with `Path.from`).
Path svgPath(String d) {
  final hit = _svgPathCache[d];
  if (hit != null) return hit;
  if (_svgPathCache.length > 2000) _svgPathCache.clear();
  return _svgPathCache[d] = parseSvgPath(d);
}

/// SVG `linearGradient` in `objectBoundingBox` units (the default): the
/// line runs from ([x1], [y1]) to ([x2], [y2]) as fractions of the shape's
/// bounding box (default left → right, `x1=0 x2=1`; top → bottom is `x2: 0,
/// y2: 1`); [stops] as the stop offsets, a stop's `stop-opacity` folded
/// into its colour.
@immutable
class SvgGradient {
  const SvgGradient(this.colors, {this.stops, this.x1 = 0, this.y1 = 0, this.x2 = 1, this.y2 = 0, this.premul = false, this.userSpace = false})
      : radial = false,
        cx = .5,
        cy = .5,
        r = .5;

  /// SVG `<radialGradient cx cy r>` (objectBoundingBox by default: the
  /// circle is drawn in the unit box, then stretched onto the shape's box,
  /// so on a wide shape it is an ellipse, as SVG). The box is the shape's
  /// exact geometry ([svgExactBounds]: arcs and curves without their control
  /// points, as SVG's bounding box), not `Path.getBounds`. Focus = centre.
  /// `fill="url(#g)"` → `SvgShape.path(d, gradient: SvgGradient.radial(…))`.
  const SvgGradient.radial(this.colors, {this.stops, this.cx = .5, this.cy = .5, this.r = .5, this.premul = false, this.userSpace = false})
      : radial = true,
        x1 = 0,
        y1 = 0,
        x2 = 1,
        y2 = 0;
  final List<Color> colors;
  final List<double>? stops;
  final double x1, y1, x2, y2;

  /// A radial gradient ([SvgGradient.radial]): centre ([cx], [cy]), radius [r].
  final bool radial;
  final double cx, cy, r;

  /// Mix the stops premultiplied, as the browser does ([premulStops]).
  final bool premul;

  /// `gradientUnits="userSpaceOnUse"`: [x1] … [y2] are viewBox user units
  /// (the line stays where it is written, whatever the shape's box).
  final bool userSpace;

  /// The shader over a shape whose bounding box is [b].
  Shader shader(Rect b) {
    final (colors, stops) = premul ? premulStops(this.colors, this.stops) : (this.colors, this.stops);
    if (radial) {
      if (userSpace) return ui.Gradient.radial(Offset(cx, cy), r, colors, stops);
      final m = Matrix4.translationValues(b.left, b.top, 0)..scaleByDouble(b.width, b.height, 1, 1);
      return ui.Gradient.radial(Offset(cx, cy), r, colors, stops, TileMode.clamp, m.storage);
    }
    if (userSpace) return ui.Gradient.linear(Offset(x1, y1), Offset(x2, y2), colors, stops);
    final dx = x2 - x1, dy = y2 - y1;
    if (dx == 0 || dy == 0) {
      // Axis-aligned: the box's stretch does not tilt the stripes.
      return ui.Gradient.linear(Offset(b.left + x1 * b.width, b.top + y1 * b.height), Offset(b.left + x2 * b.width, b.top + y2 * b.height), colors, stops);
    }
    // Diagonal: drawn in the unit box, then stretched onto the bounding box
    // (as SVG does, so the stripes stay parallel to the box's diagonal).
    final m = Matrix4.translationValues(b.left, b.top, 0)..scaleByDouble(b.width, b.height, 1, 1);
    return ui.Gradient.linear(Offset(x1, y1), Offset(x2, y2), colors, stops, TileMode.clamp, m.storage);
  }
}

final Expando<Rect> _exactBounds = Expando<Rect>();

/// [path]'s exact bounding box, as SVG's `getBBox()` / objectBoundingBox:
/// sampled along the outline every .05 units, so arcs and curves count
/// without their control points (Flutter's `getBounds` includes them, too
/// big for a cloud of arcs). Cached per [Path] object (the parsed
/// [svgPath]s are shared, so each is sampled once).
Rect svgExactBounds(Path path) {
  final hit = _exactBounds[path];
  if (hit != null) return hit;
  var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
  for (final m in path.computeMetrics()) {
    for (var s = 0.0; s <= m.length; s += .05) {
      final p = m.getTangentForOffset(s)!.position;
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
  }
  final box = l.isFinite ? Rect.fromLTRB(l, t, r, b) : path.getBounds();
  _exactBounds[path] = box;
  return box;
}

/// An SVG `transform` attribute in user units, in SVG's order:
/// `translate(x y) rotate(rot cx cy) scale(sx sy)` (each part optional).
/// `<rect … transform="rotate(30 105 105)">` → `SvgXf.rotate(30, 105, 105)`;
/// `<g transform="translate(40 20) scale(1.5)">` → `SvgXf(x: 40, y: 20,
/// s: 1.5)`. Const, so shapes that carry one stay const.
@immutable
class SvgXf {
  const SvgXf({this.x = 0, this.y = 0, this.rot = 0, this.cx = 0, this.cy = 0, double? s, double? sx, double? sy})
      : sx = sx ?? s ?? 1,
        sy = sy ?? s ?? 1,
        _m = null;

  /// `rotate(deg cx cy)` alone.
  const SvgXf.rotate(double deg, [double cx = 0, double cy = 0]) : this(rot: deg, cx: cx, cy: cy);

  /// Any transform as a matrix (in user units) — e.g. nested `<g transform>`s
  /// or a `scale(-1 1) translate(-30 0)` flip that the fields' fixed order
  /// cannot write. Usually built with [nest].
  const SvgXf.matrix(Matrix4 m)
      : _m = m,
        x = 0,
        y = 0,
        rot = 0,
        cx = 0,
        cy = 0,
        sx = 1,
        sy = 1;
  final double x, y, rot, cx, cy, sx, sy;
  final Matrix4? _m;

  /// This transform round [inner]: a `<g transform="this">` holding a
  /// `<g transform="inner">` (or `transform="this inner"` on one element) —
  /// [inner] is applied to the shape first.
  /// `SvgXf(x: 40, sx: -1).nest(const SvgXf(x: -30))` =
  /// `translate(40 0) scale(-1 1) translate(-30 0)`.
  SvgXf nest(SvgXf inner) => SvgXf.matrix(matrix..multiply(inner.matrix));

  bool get isIdentity => _m != null ? _m.isIdentity() : x == 0 && y == 0 && rot == 0 && sx == 1 && sy == 1;

  Matrix4 get matrix {
    if (_m != null) return _m.clone();
    final m = Matrix4.translationValues(x, y, 0);
    if (rot != 0) {
      m
        ..translateByDouble(cx, cy, 0, 1)
        ..rotateZ(rot * math.pi / 180)
        ..translateByDouble(-cx, -cy, 0, 1);
    }
    if (sx != 1 || sy != 1) m.scaleByDouble(sx, sy, 1, 1);
    return m;
  }

  /// [path] transformed (a new path; [path] is left as it is).
  Path apply(Path path) => isIdentity ? path : path.transform(matrix.storage);

  @override
  bool operator ==(Object other) =>
      other is SvgXf && other.x == x && other.y == y && other.rot == rot && other.cx == cx && other.cy == cy && other.sx == sx && other.sy == sy && other._m == _m;
  @override
  int get hashCode => Object.hash(x, y, rot, cx, cy, sx, sy, _m == null ? null : Object.hashAll(_m.storage));
}

/// px on screen per SVG user unit for a [viewBox] meet-fitted into [box]
/// (`preserveAspectRatio` xMidYMid meet, what [SvgPaint] does). A CSS
/// `translate` on an element **inside** the SVG is in user units: multiply
/// it by this for the [Tf] on the part (`translateY(40px)` in a 120-unit
/// viewBox drawn 220 px → `Tf(y: 40 * svgScale(Size(220, 220), vb))`).
double svgScale(Size box, Rect viewBox) => math.min(box.width / viewBox.width, box.height / viewBox.height);

/// A `transform-origin: x y` written in an SVG's user units (or the centre
/// of an element's own box with `transform-box: fill-box`), as the
/// [Alignment] for `Part(origin:)` on the widget the SVG is painted in
/// ([viewBox] meet-fitted into [box], as [SvgPaint]).
Alignment svgOrigin(Size box, Rect viewBox, double x, double y) {
  final s = svgScale(box, viewBox);
  final ox = (box.width - viewBox.width * s) / 2, oy = (box.height - viewBox.height * s) / 2;
  return Alignment((ox + (x - viewBox.left) * s) / box.width * 2 - 1, (oy + (y - viewBox.top) * s) / box.height * 2 - 1);
}

/// [path] moved by a CSS transform [tf] about [origin] (in the path's own
/// units; [size] is the box `%` translations are of) — the geometry only,
/// so a stroke drawn on the result keeps its width: SVG
/// `vector-effect: non-scaling-stroke` under a CSS transform (a line that
/// bends or stretches, its stroke staying 3 px). Read [tf] with
/// `Part.valuesOf(ctx, name).t`.
Path tfPath(Path path, Tf tf, {Offset origin = Offset.zero, Size size = Size.zero}) {
  if (tf == Tf.none) return path;
  final m = Matrix4.translationValues(origin.dx, origin.dy, 0)
    ..multiply(tf.matrix(size))
    ..translateByDouble(-origin.dx, -origin.dy, 0, 1);
  return path.transform(m.storage);
}

/// One SVG shape to stroke or fill inside a viewBox.
///
/// Every shape also takes, for the strokes and fills the HTML writes out:
/// [cap] / [join] (`stroke-linecap` / `stroke-linejoin`; SVG's own default
/// is butt / miter, the kit's is round), [dash] + [dashOffset] +
/// [pathLength] (`stroke-dasharray`, `stroke-dashoffset`, `pathLength`: a
/// fixed dash pattern, e.g. a donut wedge; it replaces the draw-on) and
/// [gradient] (a `fill="url(#g)"` linear gradient instead of [fill]).
@immutable
class SvgShape {
  const SvgShape.path(this.d,
      {this.stroke, this.width = 0, this.fill, this.opacity = 1, this.cap = StrokeCap.round, this.join = StrokeJoin.round, this.dash, this.dashOffset = 0, this.pathLength, this.gradient, this.strokeGradient, this.xf, this.evenOdd = false, this.nonScaling = false})
      : circle = null,
        rect = null,
        ellipse = null,
        rx = 0,
        start = 0,
        fillFollowsDraw = false,
        asPath = false,
        _raw = null;

  /// `<circle cx cy r>`: it starts at 3 o'clock and runs clockwise; [start]
  /// turns where it starts, in degrees (−90 = 12 o'clock, for an SVG turned
  /// `rotate(-90deg)` or a ring that draws on from the top).
  const SvgShape.circle(double cx, double cy, double r,
      {this.stroke, this.width = 0, this.fill, this.opacity = 1, this.cap = StrokeCap.round, this.join = StrokeJoin.round, this.start = 0, this.dash, this.dashOffset = 0, this.pathLength, this.gradient, this.strokeGradient, this.xf, this.evenOdd = false, this.nonScaling = false})
      : d = null,
        circle = (cx, cy, r),
        rect = null,
        ellipse = null,
        rx = 0,
        fillFollowsDraw = false,
        asPath = false,
        _raw = null;

  /// `<ellipse cx cy rx ry>`, turned [rot] degrees about its centre
  /// (`transform="rotate(rot cx cy)"`). Like a circle it starts at the end
  /// of its own x axis and runs clockwise.
  const SvgShape.ellipse(double cx, double cy, double rx, double ry,
      {double rot = 0, this.stroke, this.width = 0, this.fill, this.opacity = 1, this.cap = StrokeCap.round, this.join = StrokeJoin.round, this.dash, this.dashOffset = 0, this.pathLength, this.gradient, this.strokeGradient, this.xf, this.evenOdd = false, this.nonScaling = false})
      : d = null,
        circle = null,
        rect = null,
        ellipse = (cx, cy, rx, ry, rot),
        rx = 0,
        start = 0,
        fillFollowsDraw = false,
        asPath = false,
        _raw = null;
  const SvgShape.rect(double x, double y, double w, double h,
      {this.rx = 0, this.stroke, this.width = 0, this.fill, this.opacity = 1, this.cap = StrokeCap.round, this.join = StrokeJoin.round, this.dash, this.dashOffset = 0, this.pathLength, this.gradient, this.strokeGradient, this.xf, this.evenOdd = false, this.nonScaling = false})
      : d = null,
        circle = null,
        ellipse = null,
        rect = (x, y, w, h),
        start = 0,
        fillFollowsDraw = false,
        asPath = false,
        _raw = null;

  /// A path built in code (e.g. sampled from a formula point by point, as
  /// the HTML builds its `d` string) — not parsed again. Do not modify
  /// [path] afterwards.
  const SvgShape.fromPath(Path path,
      {this.stroke,
      this.width = 0,
      this.fill,
      this.opacity = 1,
      this.cap = StrokeCap.round,
      this.join = StrokeJoin.round,
      this.dash,
      this.dashOffset = 0,
      this.pathLength,
      this.gradient,
      this.strokeGradient,
      this.fillFollowsDraw = false,
      this.asPath = false,
      this.xf,
      this.evenOdd = false,
      this.nonScaling = false})
      : d = null,
        circle = null,
        rect = null,
        ellipse = null,
        rx = 0,
        start = 0,
        _raw = path;

  const SvgShape._copy(this.d, this.circle, this.rect, this.ellipse, this.rx, this.stroke, this.width, this.fill, this.opacity, this.cap, this.join, this.start, this.dash,
      this.dashOffset, this.pathLength, this.gradient, this.strokeGradient, this.fillFollowsDraw, this.asPath, this.xf, this.evenOdd, this.nonScaling, this._raw);

  /// This shape with some of its paint changed (the geometry and everything
  /// else kept): `copyWith(width: 8)` for a mark whose every `stroke-width`
  /// the HTML rewrites (dsn-a.js `markW`).
  SvgShape copyWith({Color? stroke, double? width, Color? fill, double? opacity}) => SvgShape._copy(d, circle, rect, ellipse, rx, stroke ?? this.stroke, width ?? this.width,
      fill ?? this.fill, opacity ?? this.opacity, cap, join, start, dash, dashOffset, pathLength, gradient, strokeGradient, fillFollowsDraw, asPath, xf, evenOdd, nonScaling, _raw);
  final String? d;
  final (double, double, double)? circle;
  final (double, double, double, double)? rect;
  final (double, double, double, double, double)? ellipse;
  final double rx;
  final Color? stroke, fill;
  final double width, opacity;
  final StrokeCap cap;
  final StrokeJoin join;

  /// A circle's starting angle (degrees, clockwise from 3 o'clock).
  final double start;

  /// `stroke-dasharray` (null = solid), in [pathLength] units when that is
  /// given, else in viewBox units.
  final List<double>? dash;

  /// `stroke-dashoffset` (same units as [dash]).
  final double dashOffset;

  /// `pathLength`: the length the dash numbers are written against.
  final double? pathLength;

  /// A linear-gradient fill (instead of [fill]).
  final SvgGradient? gradient;

  /// A linear-gradient stroke (`stroke="url(#g)"`, instead of [stroke]'s
  /// colour; [stroke] must still be set, any colour). Its box is the
  /// shape's geometry (objectBoundingBox, without the stroke width) in the
  /// viewBox; for an SVG turned by CSS (`rotate(-90deg)`), give the line as
  /// it lands on screen.
  final SvgGradient? strokeGradient;

  /// The fill appears with the draw-on (its opacity follows the draw value),
  /// so a filled logo is not on screen before its outline is drawn.
  final bool fillFollowsDraw;

  /// Drawn on like a `<path>` (an app logo's pieces, given as ready paths).
  final bool asPath;

  /// The element's own SVG `transform` attribute (a `<rect>` with
  /// `transform="rotate(a cx cy)"`; for a whole `<g transform>` give it to every shape inside,
  /// or use [SvgPaint.transform]). The geometry is transformed, the stroke
  /// is drawn after — the same width at any rotation.
  final SvgXf? xf;

  /// `fill-rule="evenodd"` (a ring, a tag with a punched hole drawn as one
  /// path): overlapping sub-paths cut each other out.
  final bool evenOdd;

  /// `vector-effect="non-scaling-stroke"`: [width] is in screen px, not
  /// viewBox units — the line keeps its width however the viewBox scales
  /// it. (For a CSS transform on the path itself, transform the geometry
  /// with [tfPath] and stroke the result.)
  final bool nonScaling;

  /// Whether this is one of the shapes a splash draws on as a `<path>`
  /// (the HTML's `.x path` selector): written with [d], or [asPath].
  bool get isPath => d != null || asPath;
  final Path? _raw;

  Path get path {
    final p = _shapePath;
    final x = xf;
    return x == null || x.isIdentity ? p : p.transform(x.matrix.storage);
  }

  Path get _shapePath {
    if (_raw != null) return _raw;
    if (d != null) return svgPath(d!);
    if (circle != null) {
      // SVG circles start at 3 o'clock and run clockwise (draw-on order).
      final (x, y, r) = circle!;
      return Path()..addArc(Rect.fromCircle(center: Offset(x, y), radius: r), start * math.pi / 180, math.pi * 2 - 1e-6);
    }
    if (ellipse != null) {
      final (x, y, erx, ery, rot) = ellipse!;
      final p = Path()..addArc(Rect.fromCenter(center: Offset.zero, width: erx * 2, height: ery * 2), 0, math.pi * 2 - 1e-6);
      p.close();
      final m = Matrix4.translationValues(x, y, 0)..rotateZ(rot * math.pi / 180);
      return p.transform(m.storage);
    }
    final (x, y, w, h) = rect!;
    if (rx <= 0) return Path()..addRect(Rect.fromLTWH(x, y, w, h));
    // SVG rect outline starts at (x + rx, y), clockwise.
    final r = rx;
    return Path()
      ..moveTo(x + r, y)
      ..lineTo(x + w - r, y)
      ..arcToPoint(Offset(x + w, y + r), radius: Radius.circular(r))
      ..lineTo(x + w, y + h - r)
      ..arcToPoint(Offset(x + w - r, y + h), radius: Radius.circular(r))
      ..lineTo(x + r, y + h)
      ..arcToPoint(Offset(x, y + h - r), radius: Radius.circular(r))
      ..lineTo(x, y + r)
      ..arcToPoint(Offset(x + r, y), radius: Radius.circular(r))
      ..close();
  }
}

/// Paints [shapes] in a [viewBox] scaled to the widget's size; strokes are
/// drawn on to [draw] (0..1 of each path's length, `pathLength="1"` with a
/// dash offset). [drawEach] gives a per-shape draw value instead.
/// [transform] is a `<g transform>` round every shape (in user units).
class SvgPaint extends StatelessWidget {
  const SvgPaint({super.key, required this.shapes, this.viewBox = const Rect.fromLTWH(0, 0, 64, 64), this.draw = 1, this.drawEach, this.width, this.height, this.transform});
  final List<SvgShape> shapes;
  final Rect viewBox;
  final double draw;
  final List<double>? drawEach;
  final double? width, height;

  /// A `<g transform="…">` round all of [shapes] (`rotate(35)` about the
  /// user-space origin → `SvgXf.rotate(35)`).
  final SvgXf? transform;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _SvgPainter(shapes, viewBox, draw, drawEach, transform)),
      );
}

/// An SVG shape laid out in its own fill box — `transform-box: fill-box`
/// (a transform-origin of the shape's own bounds), or a CSS `clip-path` on
/// an SVG element (its reference box is the element's bounds, no stroke):
/// [shapes] painted in a box of exactly [box] (viewBox units, the shape's
/// bounds), placed there in its `Stack`. [part] (optional) is the part that
/// box is, with its [origin]; [scale] = px per viewBox unit (1 when the
/// SVG is drawn at its viewBox size). A `clip: ClipInset.pct(…)` on the
/// part is then on the fill box, as Chrome's; a stroke past the box is cut
/// there when clipped.
Positioned svgFillBox(Rect box, List<SvgShape> shapes, {String? part, Alignment origin = Alignment.center, double scale = 1}) {
  final paint = SvgPaint(viewBox: box, width: box.width * scale, height: box.height * scale, shapes: shapes);
  return Positioned(
    left: box.left * scale,
    top: box.top * scale,
    width: box.width * scale,
    height: box.height * scale,
    child: part == null ? paint : Part(part, origin: origin, child: paint),
  );
}

class _SvgPainter extends CustomPainter {
  _SvgPainter(this.shapes, this.viewBox, this.draw, this.drawEach, this.group);
  final List<SvgShape> shapes;
  final Rect viewBox;
  final double draw;
  final List<double>? drawEach;
  final SvgXf? group;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // preserveAspectRatio xMidYMid meet
    final s = math.min(size.width / viewBox.width, size.height / viewBox.height);
    canvas.translate((size.width - viewBox.width * s) / 2, (size.height - viewBox.height * s) / 2);
    canvas.scale(s);
    canvas.translate(-viewBox.left, -viewBox.top);
    final gx = group;
    if (gx != null && !gx.isIdentity) canvas.transform(gx.matrix.storage);
    for (var i = 0; i < shapes.length; i++) {
      final sh = shapes[i];
      final path = sh.path;
      final g = sh.gradient;
      final fd = sh.fillFollowsDraw ? (drawEach != null && i < drawEach!.length ? drawEach![i] : draw).clamp(0.0, 1.0) : 1.0;
      // fill-rule: a copy, as [path] may be the shared parsed one.
      final fillPath = sh.evenOdd ? (Path.from(path)..fillType = PathFillType.evenOdd) : path;
      if (fd <= 0) {
        // nothing of a draw-following fill yet
      } else if (g != null) {
        canvas.drawPath(
            fillPath,
            Paint()
              ..shader = g.shader(g.radial ? svgExactBounds(path) : path.getBounds())
              ..color = Color.fromRGBO(0, 0, 0, sh.opacity));
      } else if (sh.fill != null && sh.fill!.a > 0) {
        canvas.drawPath(fillPath, Paint()..color = sh.fill!.withValues(alpha: sh.fill!.a * sh.opacity * fd));
      }
      final st = sh.stroke;
      if (st == null || sh.width <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sh.nonScaling ? sh.width / s : sh.width
        ..strokeCap = sh.cap
        ..strokeJoin = sh.join
        ..color = st.withValues(alpha: st.a * sh.opacity);
      final sg = sh.strokeGradient;
      if (sg != null) {
        paint
          ..shader = sg.shader(sg.radial ? svgExactBounds(path) : path.getBounds())
          ..color = Color.fromRGBO(0, 0, 0, sh.opacity);
      }
      if (sh.dash != null) {
        canvas.drawPath(dashedPath(path, sh.dash!, offset: sh.dashOffset, pathLength: sh.pathLength), paint);
        // Zero-length dashes (`stroke-dasharray="0 8"`): Chrome paints their
        // caps — a dot (round) or a square (square) — which a dashed path
        // cannot hold.
        if (sh.cap != StrokeCap.butt) {
          final dots = dashDots(path, sh.dash!, offset: sh.dashOffset, pathLength: sh.pathLength);
          if (dots.isNotEmpty) {
            final dp = Paint()
              ..color = paint.color
              ..shader = paint.shader;
            final r = paint.strokeWidth / 2;
            for (final c in dots) {
              if (sh.cap == StrokeCap.round) {
                canvas.drawCircle(c.$1, r, dp);
              } else {
                canvas.save();
                canvas.translate(c.$1.dx, c.$1.dy);
                canvas.rotate(c.$2);
                canvas.drawRect(Rect.fromLTRB(-r, -r, r, r), dp);
                canvas.restore();
              }
            }
          }
        }
        continue;
      }
      final d = (drawEach != null && i < drawEach!.length ? drawEach![i] : draw).clamp(0.0, 1.0);
      if (d <= 0) continue;
      if (d >= 1) {
        canvas.drawPath(path, paint);
        continue;
      }
      canvas.drawPath(drawnPath(path, d), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SvgPainter o) => o.draw != draw || o.drawEach != drawEach || o.shapes != shapes || o.viewBox != viewBox || o.group != group;
}

/// Where the zero-length dashes of `stroke-dasharray: dash` fall on [path]
/// (each one's point and the path's angle there, radians): Chrome paints a
/// cap at each — with round caps a dot of the stroke's width
/// (`stroke-dasharray="0 8" stroke-linecap="round"`: a dotted line, one dot
/// every 8). [SvgShape] with such a `dash:` paints them itself; this is for
/// custom painters. Same units and offset rules as [dashedPath].
List<(Offset, double)> dashDots(Path path, List<double> dash, {double offset = 0, double? pathLength}) {
  final pat0 = dash.length.isOdd ? [...dash, ...dash] : dash;
  final hasZero = [for (var i = 0; i < pat0.length; i += 2) pat0[i]].any((v) => v <= 0);
  if (!hasZero) return const [];
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (a, m) => a + m.length);
  final k = pathLength != null && pathLength > 0 ? total / pathLength : 1.0;
  final pat = [for (final v in pat0) math.max(0.0, v) * k];
  final period = pat.fold<double>(0, (a, b) => a + b);
  if (period <= 0) return const [];
  final out = <(Offset, double)>[];
  for (final m in metrics) {
    // The pattern starts [phase] before the sub-path does.
    var pos = -((offset * k) % period);
    var i = 0;
    while (pos <= m.length + 1e-6) {
      if (i.isEven && pat[i] <= 0 && pos >= -1e-6) {
        final tg = m.getTangentForOffset(math.min(math.max(pos, 0), m.length));
        if (tg != null) out.add((tg.position, -tg.angle));
      }
      pos += pat[i];
      i = (i + 1) % pat.length;
    }
  }
  return out;
}

/// [path] with SVG `stroke-dasharray: dash` and `stroke-dashoffset: offset`,
/// as Chrome draws it: the pattern (repeated twice when its count is odd)
/// restarts on every sub-path, and dashes do not wrap round a closed path.
/// With [pathLength] the numbers are in those units (`pathLength="100"`:
/// `dash: [30, 70], offset: -20` shows 20 % … 50 % of the path).
Path dashedPath(Path path, List<double> dash, {double offset = 0, double? pathLength}) {
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (a, m) => a + m.length);
  final k = pathLength != null && pathLength > 0 ? total / pathLength : 1.0;
  final pat = [for (final v in (dash.length.isOdd ? [...dash, ...dash] : dash)) math.max(0.0, v) * k];
  final period = pat.fold<double>(0, (a, b) => a + b);
  if (pat.isEmpty || period <= 0) return path;
  final out = Path();
  for (final m in metrics) {
    var phase = (offset * k) % period; // Dart's % is never negative here
    var i = 0;
    while (phase >= pat[i]) {
      phase -= pat[i];
      i = (i + 1) % pat.length;
    }
    var s = 0.0;
    while (s < m.length) {
      final e = math.min(m.length, s + pat[i] - phase);
      if (i.isEven && e > s) out.addPath(m.extractPath(s, e), Offset.zero);
      s = e;
      phase = 0;
      i = (i + 1) % pat.length;
    }
  }
  return out;
}

/// The part of [path] a `pathLength="1"` dash shows at draw [d] (0..1), as
/// Chrome draws it: the dash length is [d] × the whole path's length, and it
/// restarts on every sub-path — so each sub-path shows min(its length, that),
/// all at once (not one after another).
Path drawnPath(Path path, double d) {
  if (d >= 1) return path;
  final out = Path();
  if (d <= 0) return out;
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (a, m) => a + m.length);
  for (final m in metrics) {
    out.addPath(m.extractPath(0, math.min(m.length, d * total)), Offset.zero);
  }
  return out;
}
