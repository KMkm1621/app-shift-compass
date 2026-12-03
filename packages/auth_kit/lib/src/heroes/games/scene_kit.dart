// The shared helpers of the category scene files (heroes/motifs/<cat>.js and <cat>-2.js), ported once
// for the games, news, photo, design and weather scenes: the clock helpers (sp, io, eo, back, lerp,
// along), color-mix, the two tag kits (round 1 `tags` + `kit`, round 2 `pill` + `fit` + `tags`), the
// offline dim, CSS filter matrices, SVG text and WAAPI keyframes.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

// ---- the clock ------------------------------------------------------------------------------

/// `sp(x, a, b)`.
double sp(double x, double a, double b) => heroSp(x, a, b);

/// `io(t)`: ease in-out cubic.
double io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// `eo(t)`: ease-out cubic.
double eo(double t) => 1 - math.pow(1 - t, 3).toDouble();

/// `back(t)`.
double back(double t) => heroBack(t);

double lerp(double a, double b, double t) => a + (b - a) * t;

/// Round 2's four steps between the form clock's rests (`STEP`, `steps(q)`).
const kSteps = [
  [.13, .27],
  [.29, .415],
  [.435, .555],
  [.575, .84],
];
double steps(double q) => kSteps.fold(0.0, (n, s) => n + sp(q, s[0], s[1]));

/// `along(e, cum)`.
double along(double e, List<double> cum) {
  final k = math.min(cum.length - 2, e.floor());
  return cum[k] + (cum[k + 1] - cum[k]) * (e - k);
}

/// `EASE = 'cubic-bezier(.23,1,.32,1)'`.
const kEase = Cubic(.23, 1, .32, 1);

/// CSS `ease-out` / `ease-in-out` / `ease`, for WAAPI runs that name them.
const kEaseOut = Cubic(0, 0, .58, 1);
const kEaseInOut = Cubic(.42, 0, .58, 1);
const kEaseCss = Cubic(.25, .1, .25, 1);

/// A WAAPI run of [dur] ms that started at 0, seen [ms] ms in: its progress 0..1, eased over the whole run
/// (the `easing` option applies to the iteration, keyframes are linear between their offsets).
double waapi(double ms, double dur, [Curve ease = Curves.linear]) {
  final x = clamp01(ms / dur);
  return ease.transform(x);
}

/// The value of a keyframe list at progress [p] (already eased); [offsets] default to even spacing,
/// as WAAPI spaces keyframes without an offset.
double kf(double p, List<double> values, [List<double>? offsets]) {
  final n = values.length;
  final o = offsets ?? [for (var i = 0; i < n; i++) i / (n - 1)];
  if (p <= o.first) return values.first;
  for (var i = 1; i < n; i++) {
    if (p <= o[i]) {
      final s = o[i] - o[i - 1];
      return lerp(values[i - 1], values[i], s <= 0 ? 1 : (p - o[i - 1]) / s);
    }
  }
  return values.last;
}

// ---- colour ---------------------------------------------------------------------------------

/// `#rrggbb` of an opaque colour (for the hex maths: contrast, luminance).
String hexOf(Color c) => AuHex.toHex([c.r * 255, c.g * 255, c.b * 255]);

/// `color-mix(in srgb, a p%, b)` (`mx(a, p, b)` in the JS, p in percent).
Color mx(Color a, double p, Color b) => cmix(a, p / 100, b);

const kWhite = Color(0xFFFFFFFF);
const kBlack = Color(0xFF000000);

/// Round 1 `on(bg)`: white unless near-black #111114 reads better.
Color onBg(Color bg) {
  final h = hexOf(bg);
  return AuHex.contrast('#ffffff', h) < AuHex.contrast('#111114', h)
      ? const Color(0xFF111114)
      : kWhite;
}

/// Round 2 `onTag(h)`: #10131a on a light fill (luminance > .19), else white.
Color onTag(Color fill) =>
    AuHex.lum(hexOf(fill)) > .19 ? const Color(0xFF10131A) : kWhite;

/// A colour at [o] times its alpha (SVG `opacity` / `fill-opacity` on one shape).
Color al(Color c, double o) => c.withValues(alpha: c.a * clamp01(o));

// ---- paints and shapes ----------------------------------------------------------------------

Paint fillP(Color c) => Paint()..color = c;

/// An SVG stroke: SVG's defaults are a butt cap and a miter join.
Paint strokeP(
  Color c,
  double w, {
  StrokeCap cap = StrokeCap.butt,
  StrokeJoin join = StrokeJoin.miter,
}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = cap
  ..strokeJoin = join
  ..color = c;

/// A round-capped stroke (`stroke-linecap="round"`), optionally round-joined.
Paint roundP(Color c, double w, {bool roundJoin = false}) => strokeP(
  c,
  w,
  cap: StrokeCap.round,
  join: roundJoin ? StrokeJoin.round : StrokeJoin.miter,
);

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

/// `<rect x y width height rx ry>` (ry defaults to rx, both clamped to half the side, as SVG does).
RRect rrect(double x, double y, double w, double h, double rx, [double? ry]) {
  final a = math.min(rx, w / 2), b = math.min(ry ?? rx, h / 2);
  return RRect.fromRectAndRadius(
    Rect.fromLTWH(x, y, w, h),
    Radius.elliptical(a, b),
  );
}

/// An objectBoundingBox `<linearGradient x1 y1 x2 y2>` mapped exactly as SVG does (the unit square
/// stretched over [b], so a diagonal's bands skew with a non-square box).
ui.Gradient boxLinear(
  Rect b,
  Offset from,
  Offset to,
  List<Color> colors, [
  List<double>? stops,
]) {
  final m = Matrix4.identity()
    ..translateByDouble(b.left, b.top, 0, 1)
    ..scaleByDouble(b.width, b.height, 1, 1);
  return ui.Gradient.linear(
    from,
    to,
    colors,
    stops ?? [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
    TileMode.clamp,
    m.storage,
  );
}

/// An objectBoundingBox `<radialGradient cx cy r [fx fy]>`.
ui.Gradient boxRadial(
  Rect b,
  Offset c,
  double r,
  List<Color> colors, [
  List<double>? stops,
]) => svgRadial(
  b,
  c,
  r,
  colors,
  stops ?? [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
);

/// `feGaussianBlur stdDeviation` on a shape: a normal mask blur (σ in viewBox units).
MaskFilter blurF(double sd) => MaskFilter.blur(BlurStyle.normal, sd);

/// Draws [draw] into a layer at group opacity [o] (`opacity` on a `<g>` whose shapes overlap).
void group(Canvas canvas, double o, void Function() draw) {
  if (o <= 0) return;
  if (o >= 1) {
    draw();
    return;
  }
  canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, o));
  draw();
  canvas.restore();
}

/// Draws [draw] through a CSS filter (a colour matrix, see [cssFilter]).
void filtered(Canvas canvas, ColorFilter? f, void Function() draw) {
  if (f == null) {
    draw();
    return;
  }
  canvas.saveLayer(null, Paint()..colorFilter = f);
  draw();
  canvas.restore();
}

// ---- CSS filters (shorthand functions run in sRGB) -----------------------------------------

typedef _M = List<double>; // 4 × 5, offsets in 0..255

_M _id() => [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0];

_M _mul(_M a, _M b) {
  // a ∘ b: apply b, then a
  final r = List<double>.filled(20, 0);
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 5; j++) {
      var s = j == 4 ? a[i * 5 + 4] : 0.0;
      for (var k = 0; k < 4; k++) {
        s += a[i * 5 + k] * b[k * 5 + j];
      }
      r[i * 5 + j] = s;
    }
  }
  return r;
}

_M _sat(double s) => [
  .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0, //
  .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
  .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
  0, 0, 0, 1, 0,
];

_M _gray(double g) {
  final a = 1 - g;
  return [
    .2126 + .7874 * a, .7152 - .7152 * a, .0722 - .0722 * a, 0, 0, //
    .2126 - .2126 * a, .7152 + .2848 * a, .0722 - .0722 * a, 0, 0,
    .2126 - .2126 * a, .7152 - .7152 * a, .0722 + .9278 * a, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

_M _sepia(double v) {
  final a = 1 - v;
  return [
    .393 + .607 * a, .769 - .769 * a, .189 - .189 * a, 0, 0, //
    .349 - .349 * a, .686 + .314 * a, .168 - .168 * a, 0, 0,
    .272 - .272 * a, .534 - .534 * a, .131 + .869 * a, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

_M _hue(double deg) {
  final r = deg * math.pi / 180, c = math.cos(r), s = math.sin(r);
  return [
    .213 + c * .787 - s * .213,
    .715 - c * .715 - s * .715,
    .072 - c * .072 + s * .928,
    0,
    0, //
    .213 - c * .213 + s * .143,
    .715 + c * .285 + s * .140,
    .072 - c * .072 - s * .283,
    0,
    0,
    .213 - c * .213 - s * .787,
    .715 - c * .715 + s * .715,
    .072 + c * .928 + s * .072,
    0,
    0,
    0, 0, 0, 1, 0,
  ];
}

/// One CSS filter function: `('saturate', .12)`, `('brightness', .9)`, `('contrast', 1.1)`,
/// `('grayscale', 1)`, `('sepia', .3)`, `('hue-rotate', 20)`, `('opacity', .62)`, `('invert', 1)`.
typedef CssFn = (String, double);

/// A CSS `filter:` list of colour functions as one matrix (applied left to right, as CSS does).
ColorFilter cssFilter(List<CssFn> fns) {
  var m = _id();
  for (final (name, v) in fns) {
    final f = switch (name) {
      'saturate' => _sat(v),
      'grayscale' => _gray(clamp01(v)),
      'sepia' => _sepia(clamp01(v)),
      'hue-rotate' => _hue(v),
      'brightness' => <double>[
        v,
        0,
        0,
        0,
        0,
        0,
        v,
        0,
        0,
        0,
        0,
        0,
        v,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      'contrast' => <double>[
        v, 0, 0, 0, 127.5 * (1 - v), //
        0, v, 0, 0, 127.5 * (1 - v),
        0, 0, v, 0, 127.5 * (1 - v),
        0, 0, 0, 1, 0,
      ],
      'opacity' => <double>[
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        clamp01(v),
        0,
      ],
      'invert' => <double>[
        1 - 2 * v, 0, 0, 0, 255 * v, //
        0, 1 - 2 * v, 0, 0, 255 * v,
        0, 0, 1 - 2 * v, 0, 255 * v,
        0, 0, 0, 1, 0,
      ],
      _ => _id(),
    };
    m = _mul(f, m);
  }
  return ColorFilter.matrix(m);
}

/// Round 1 `dim(svg, kind)`: offline the whole drawing goes grey (`saturate(.12) opacity(.62)`).
ColorFilter? dimFilter(String? kind) => kind == 'offline'
    ? cssFilter(const [('saturate', .12), ('opacity', .62)])
    : null;

// ---- text -----------------------------------------------------------------------------------

/// SVG `<text>` in the kit's text face (Inter), baseline at [y]; [anchor] `start` · `middle` · `end`.
/// Returns the advance width (`getComputedTextLength`).
double svgText(
  Canvas canvas,
  String s, {
  double x = 0,
  double y = 0,
  double size = 14,
  double weight = 400,
  required Color color,
  String anchor = 'start',
  double letterSpacing = 0,
  TextStyle? style,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: (style ?? AuFonts.text(size: size, weight: weight, color: color))
          .copyWith(letterSpacing: letterSpacing == 0 ? null : letterSpacing),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  final w = tp.width;
  final dx = anchor == 'middle'
      ? -w / 2
      : anchor == 'end'
      ? -w
      : 0.0;
  tp.paint(canvas, Offset(x + dx, y - base));
  tp.dispose();
  return w;
}

/// The advance width of [s] in Inter at [size] / [weight] (`getComputedTextLength`).
double textWidth(String s, {double size = 14, double weight = 700}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: AuFonts.text(size: size, weight: weight),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

// ---- round 1 tags (`tags(p, C, ok, x, y, r)` + `kit`) ---------------------------------------

/// The words of the round 1 error tag (`WORD`).
const kWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

/// Round 1 `okTag(d)`: the success tag at (x, y) — a check and [ok] in C.ok, `opacity min(1, 1.6 d)`,
/// dropped 8 and scaled .8 → 1 on [back].
void okTag1(
  Canvas canvas,
  AuHeroFrame f,
  String ok,
  double x,
  double y,
  double d, {
  double r = 16,
}) {
  final o = math.min(1.0, d * 1.6);
  if (o <= 0) return;
  final C = f.colors;
  final w = (ok.length * 8.2 + 50).roundToDouble();
  final t = onBg(C.ok);
  canvas.save();
  canvas.translate(x, y);
  group(canvas, o, () {
    canvas.translate(0, 8 * (1 - back(d)));
    final s = .8 + .2 * back(d);
    canvas.scale(s);
    canvas.drawRRect(rrect(-w / 2, -16, w, 32, r), fillP(C.ok));
    canvas.drawPath(
      svgPath('M${-w / 2 + 14} 0l6 6 11-11'),
      roundP(t, 3.6, roundJoin: true),
    );
    svgText(
      canvas,
      ok,
      x: 12,
      y: 5,
      size: 14.5,
      weight: 700,
      color: t,
      anchor: 'middle',
    );
  });
  canvas.restore();
}

/// Round 1 `setErr(kind)` + `popErr()`: the error tag at (x, y) in C.error (offline: C.muted) with
/// [kWord]; [pop] is the 260 ms pop's raw progress (1 = at rest).
void errTag1(
  Canvas canvas,
  AuHeroFrame f,
  double x,
  double y, {
  double r = 16,
  double pop = 1,
  Map<String, String> words = kWord,
}) {
  final kind = f.state;
  if (kind == null) return;
  final C = f.colors;
  final w = words[kind] ?? 'Not quite';
  final W = (w.length * 7.9 + 30).roundToDouble();
  final bg = kind == 'offline' ? C.muted : C.error;
  final e = kEase.transform(clamp01(pop));
  canvas.save();
  canvas.translate(x, y);
  group(canvas, e, () {
    canvas.translate(0, -8 * (1 - e));
    canvas.scale(.7 + .3 * e);
    canvas.drawRRect(rrect(-W / 2, -16, W, 32, r), fillP(bg));
    svgText(
      canvas,
      w,
      y: 5,
      size: 14,
      weight: 700,
      color: onBg(bg),
      anchor: 'middle',
    );
  });
  canvas.restore();
}

/// The pop's raw progress for a scene whose one-off error answer runs [errorMs]: 260 ms of it.
double popOf(AuHeroFrame f, int errorMs) {
  if (f.state == null || f.state == 'offline') return 1;
  return clamp01(f.err * errorMs / 260);
}

// ---- round 2 tags (`pill` + `fit` + `tags`) -------------------------------------------------

/// Round 2 `pill` fitted by `fit`: an 88 × 30 pill grown to the words (`w + 32 (+ 22 with a check)`),
/// the check at x0 + 15 and the words from x0 + 38; without a check the words are centred. Drawn at
/// the origin.
void pill2(Canvas canvas, Color fill, String words, {bool check = false}) {
  final t = onTag(fill);
  final w = textWidth(words, size: 14, weight: 700);
  final total = w + 32 + (check ? 22 : 0), x0 = -total / 2;
  canvas.drawRRect(
    rrect(
      double.parse(x0.toStringAsFixed(1)),
      -15,
      double.parse(total.toStringAsFixed(1)),
      30,
      15,
    ),
    fillP(fill),
  );
  if (check) {
    canvas.save();
    canvas.translate(double.parse((x0 + 15).toStringAsFixed(1)), 0);
    canvas.drawPath(svgPath('M0 0l5 5 10-10'), roundP(t, 3.4, roundJoin: true));
    canvas.restore();
    svgText(
      canvas,
      words,
      x: double.parse((x0 + 38).toStringAsFixed(1)),
      y: 5,
      size: 14,
      weight: 700,
      color: t,
    );
  } else {
    svgText(
      canvas,
      words,
      y: 5,
      size: 14,
      weight: 700,
      color: t,
      anchor: 'middle',
    );
  }
}

/// Round 2 `tags(…).ok(v, y)`: the success pill (C.ok, a check) at (150, y + 8 (1 − back v)), opacity v.
void okTag2(Canvas canvas, AuHeroFrame f, String words, double v, double y) {
  if (v <= 0) return;
  canvas.save();
  canvas.translate(150, y + 8 * (1 - back(v)));
  group(canvas, v, () => pill2(canvas, f.colors.ok, words, check: true));
  canvas.restore();
}

/// Round 2 `tags(…).err(kind)` + `jolt(y)`: the error pill at (150, y) with the scene's own words
/// (C.error; offline C.muted); [jolt] is the 260 ms drop's raw progress (1 = at rest).
void errTag2(
  Canvas canvas,
  AuHeroFrame f,
  Map<String, String> words,
  double y, {
  double jolt = 1,
}) {
  final kind = f.state;
  if (kind == null) return;
  final C = f.colors;
  final e = kEase.transform(clamp01(jolt));
  canvas.save();
  canvas.translate(150, y - 8 * (1 - e));
  group(
    canvas,
    e,
    () => pill2(
      canvas,
      kind == 'offline' ? C.muted : C.error,
      words[kind] ?? words['wrong']!,
    ),
  );
  canvas.restore();
}

/// A seeded generator (`rnd(s)`, Park–Miller), as the JS draws its scatter.
double Function() rnd(int seed) {
  var s = seed;
  return () {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };
}

// ---- geometry -------------------------------------------------------------------------------

/// The tight geometry box of [paths] (SVG's `getBBox()`, what `transform-box: fill-box` uses):
/// Flutter's `getBounds()` counts curve control points, so the outline is sampled.
Rect tightBounds(Iterable<Path> paths) {
  var l = double.infinity, t = double.infinity;
  var r = -double.infinity, b = -double.infinity;
  for (final p in paths) {
    for (final m in p.computeMetrics()) {
      final n = math.max(8, (m.length / .25).ceil());
      for (var i = 0; i <= n; i++) {
        final o = m.getTangentForOffset(m.length * i / n)!.position;
        l = math.min(l, o.dx);
        t = math.min(t, o.dy);
        r = math.max(r, o.dx);
        b = math.max(b, o.dy);
      }
    }
  }
  return Rect.fromLTRB(l, t, r, b);
}

/// SVG `stroke-dasharray` + `stroke-dashoffset` on [path]: the dashes as one path (each contour
/// restarts the pattern, as SVG does per subpath).
Path dashPath(Path path, List<double> dashes, [double offset = 0]) {
  final out = Path();
  final period = dashes.fold(0.0, (a, b) => a + b);
  if (period <= 0) return path;
  for (final m in path.computeMetrics()) {
    // where the pattern stands at distance 0: offset into it (a positive offset shifts it back)
    var d = -(offset % period);
    var i = 0;
    while (d < m.length) {
      final len = dashes[i % dashes.length];
      if (i % 2 == 0) {
        final a = math.max(0.0, d), b = math.min(m.length, d + len);
        if (b > a) out.addPath(m.extractPath(a, b), Offset.zero);
      }
      d += len;
      i++;
    }
  }
  return out;
}

/// A blurred shape inside its SVG filter region (`x/y −50%`, `200%`): the region clips the blur.
void blurIn(
  Canvas canvas,
  Rect bbox,
  double sd,
  void Function(Paint p) draw,
  Color c, {
  double region = .5,
}) {
  canvas.save();
  canvas.clipRect(
    Rect.fromLTWH(
      bbox.left - bbox.width * region,
      bbox.top - bbox.height * region,
      bbox.width * (1 + 2 * region),
      bbox.height * (1 + 2 * region),
    ),
  );
  draw(fillP(c)..maskFilter = blurF(sd));
  canvas.restore();
}

/// Round 2's error words (`ERR`), shared by the news, photo, design and weather round-2 scenes.
const kErr2 = {
  'wrong': 'Not quite',
  'invalid': 'Check that',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

/// A CSS `filter:` chain as Chrome runs it on an SVG element: each function in turn, the result
/// clamped between them (a nested layer per function, the first innermost); [opacity] is the
/// element's own opacity, applied last.
void filterChain(
  Canvas canvas,
  List<CssFn> fns,
  void Function() draw, {
  double opacity = 1,
}) {
  if (opacity <= 0) return;
  canvas.saveLayer(
    null,
    Paint()..color = Color.fromRGBO(0, 0, 0, clamp01(opacity)),
  );
  for (final fn in fns.reversed) {
    canvas.saveLayer(null, Paint()..colorFilter = cssFilter([fn]));
  }
  draw();
  for (var i = 0; i < fns.length; i++) {
    canvas.restore();
  }
  canvas.restore();
}

/// SVG `matrix(a b c d e f)`.
void svgMatrix(Canvas canvas, List<double> m) {
  canvas.transform(
    Float64List.fromList([
      m[0],
      m[1],
      0,
      0,
      m[2],
      m[3],
      0,
      0,
      0,
      0,
      1,
      0,
      m[4],
      m[5],
      0,
      1,
    ]),
  );
}

/// A `<rect>`'s outline as SVG walks it (from (x + rx, y), clockwise), for dashes that start where
/// Chrome starts them.
Path svgRectPath(double x, double y, double w, double h, [double rx = 0]) {
  final r = math.min(rx, math.min(w, h) / 2);
  final p = Path()..moveTo(x + r, y);
  p.lineTo(x + w - r, y);
  if (r > 0) p.arcToPoint(Offset(x + w, y + r), radius: Radius.circular(r));
  p.lineTo(x + w, y + h - r);
  if (r > 0) p.arcToPoint(Offset(x + w - r, y + h), radius: Radius.circular(r));
  p.lineTo(x + r, y + h);
  if (r > 0) p.arcToPoint(Offset(x, y + h - r), radius: Radius.circular(r));
  p.lineTo(x, y + r);
  if (r > 0) p.arcToPoint(Offset(x + r, y), radius: Radius.circular(r));
  p.close();
  return p;
}

/// `pathLength="1" stroke-dasharray="k 1"` on a path of several subpaths: Chrome restarts the dash at
/// each subpath, so every subpath shows its first k × (the whole length).
Path dashTrim(Path path, double k) {
  final total = path.computeMetrics().fold(0.0, (a, m) => a + m.length);
  if (k <= 0) return Path();
  return dashPath(path, [k * total, total]);
}
