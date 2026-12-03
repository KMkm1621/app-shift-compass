import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart' show Cubic;
import 'package:flutter/widgets.dart' show Matrix4;
import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

// The shared helpers of heroes/motifs/music.js and music-2.js (sp, io, out, back, lerp, the
// pills and tags, vivid / on), plus the SVG → canvas pieces the music scenes need (blurred
// shapes clipped to their filter region, dot patterns, the whole-drawing CSS filters).

double sp(double x, double a, double b) => heroSp(x, a, b);
double back(double t) => heroBack(t);

/// `io`: ease in-out cubic.
double io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// `out`: ease-out cubic.
double outC(double t) => 1 - math.pow(1 - t, 3).toDouble();

double lerp(double a, double b, double t) => a + (b - a) * t;

/// `cubic-bezier(.23,1,.32,1)`: the error answers' easing (WAAPI `easing` over the whole run).
const Cubic kMusicEase = Cubic(.23, 1, .32, 1);

/// A WAAPI keyframe track: [values] at [offsets] (linear between them), at eased progress x.
double keys(double x, List<double> offsets, List<double> values) {
  if (x <= offsets.first) return values.first;
  for (var i = 0; i < offsets.length - 1; i++) {
    if (x <= offsets[i + 1]) {
      final f = (x - offsets[i]) / (offsets[i + 1] - offsets[i]);
      return lerp(values[i], values[i + 1], f);
    }
  }
  return values.last;
}

/// Progress of a WAAPI run of [ms] after [delay] inside an error answer of [total] ms at e (0..1),
/// eased; null when the run is not active (before its delay or finished).
double? run(double e, int total, int ms, {int delay = 0}) {
  if (e >= 1) return null;
  final now = e * total - delay;
  if (now < 0 || now >= ms) return null;
  return kMusicEase.transform(now / ms);
}

const kWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

const kBlack = Color(0xFF000000), kWhite = Color(0xFFFFFFFF);

Color hx(String h) => AuHex.color(h);
Color a(Color c, double o) => c.withValues(alpha: c.a * o.clamp(0.0, 1.0));

Paint fill(Color c) => Paint()..color = c;
Paint stroke(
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

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

RRect rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// A paint with a fill shader.
Paint shade(ui.Shader s) => Paint()..shader = s;

/// An SVG `<linearGradient x1 y1 x2 y2>` in objectBoundingBox units over [b]: drawn in the unit
/// square and mapped onto the box, so a diagonal on a non-square box skews as SVG's does.
ui.Gradient lin(
  Rect b,
  double x1,
  double y1,
  double x2,
  double y2,
  List<Color> c,
  List<double> s,
) {
  final m = Matrix4.identity()
    ..translateByDouble(b.left, b.top, 0, 1)
    ..scaleByDouble(b.width, b.height, 1, 1);
  return ui.Gradient.linear(
    Offset(x1, y1),
    Offset(x2, y2),
    c,
    s,
    TileMode.clamp,
    m.storage,
  );
}

/// A shape under `filter: feGaussianBlur(sigma)`, clipped to the filter region (x, y, w, h as
/// fractions of the shape's bounding box [bb], SVG's default −10 % / 120 %).
void blurred(
  Canvas canvas,
  Rect bb,
  double sigma,
  void Function(MaskFilter m) draw, {
  double fx = -.1,
  double fy = -.1,
  double fw = 1.2,
  double fh = 1.2,
}) {
  canvas.save();
  canvas.clipRect(
    Rect.fromLTWH(
      bb.left + fx * bb.width,
      bb.top + fy * bb.height,
      fw * bb.width,
      fh * bb.height,
    ),
  );
  draw(MaskFilter.blur(BlurStyle.normal, sigma));
  canvas.restore();
}

/// A `<pattern patternUnits="userSpaceOnUse" width=w height=w>` of one dot (r at w/2) painted
/// inside [area] (the canvas must already be clipped to the shape that uses it).
void dots(Canvas canvas, Rect area, double w, double r, Paint p) {
  final i0 = (area.left / w).floor(), i1 = (area.right / w).ceil();
  final j0 = (area.top / w).floor(), j1 = (area.bottom / w).ceil();
  for (var i = i0; i <= i1; i++) {
    for (var j = j0; j <= j1; j++) {
      canvas.drawCircle(Offset(i * w + w / 2, j * w + w / 2), r, p);
    }
  }
}

/// CSS `filter: grayscale(g) brightness(b) opacity(o)` on the whole drawing, as a layer paint.
Paint cssFilter({
  double grayscale = 0,
  double brightness = 1,
  double opacity = 1,
}) {
  final g = grayscale;
  // grayscale(g): CSS filter effects' matrix
  final m = [
    .2126 + .7874 * (1 - g),
    .7152 - .7152 * (1 - g),
    .0722 - .0722 * (1 - g),
    .2126 - .2126 * (1 - g),
    .7152 + .2848 * (1 - g),
    .0722 - .0722 * (1 - g),
    .2126 - .2126 * (1 - g),
    .7152 - .7152 * (1 - g),
    .0722 + .9278 * (1 - g),
  ];
  return Paint()
    ..colorFilter = ColorFilter.matrix([
      m[0] * brightness,
      m[1] * brightness,
      m[2] * brightness,
      0,
      0,
      m[3] * brightness,
      m[4] * brightness,
      m[5] * brightness,
      0,
      0,
      m[6] * brightness,
      m[7] * brightness,
      m[8] * brightness,
      0,
      0,
      0,
      0,
      0,
      opacity,
      0,
    ]);
}

/// `<text x y text-anchor font-size font-weight=700>` in Inter (`var(--au-text)`).
void svgText(
  Canvas canvas,
  String s,
  double x,
  double y,
  double size,
  Color color, {
  bool middle = true,
  double weight = 700,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: AuFonts.text(size: size, weight: weight, color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  tp.paint(canvas, Offset(middle ? x - tp.width / 2 : x, y - base));
  tp.dispose();
}

/// A group with `opacity` whose shapes overlap: drawn in a layer.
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

/// music-2.js `vivid(C)`: the brand's vivid colour (primary, highlight or band with chroma).
String vividHex(AuColors c) => [
  c.hex['primary']!,
  c.hex['hl']!,
  c.hex['band']!,
].firstWhere((x) => AuHex.chroma(x) > .28, orElse: () => c.hex['primary']!);

/// music-2.js `on(h)`: ink for words on h.
Color onHex(String h) => AuHex.lum(h) > .36 ? const Color(0xFF14141A) : kWhite;

/// music.js `pill(cls, w, fill, inner)`: a w × 32 pill (rx 16) centred on the origin.
void pill(Canvas canvas, double w, Color fill0) =>
    canvas.drawRRect(rr(-w / 2, -16, w, 32, 16), fill(fill0));

/// music.js `tick(x)`: the check mark.
void tick(Canvas canvas, double x, Color c) => canvas.drawPath(
  svgPath('M$x 0l5.5 5.5 10-10'),
  stroke(c, 3.4, cap: StrokeCap.round, join: StrokeJoin.round),
);

/// music-2.js `tags` + `tagOk`: the success pill (a check and [word]) at (x, y), popped by k.
void tagOk(
  Canvas canvas,
  AuColors C,
  String word,
  double x,
  double y,
  double k,
) {
  if (k <= 0) return;
  final w = 54 + word.length * 8.4, f = onHex(C.hex['ok']!);
  canvas.save();
  canvas.translate(x, y + 8 - 8 * back(k));
  canvas.scale(.8 + .2 * back(k));
  group(canvas, k, () {
    canvas.drawRRect(rr(-w / 2, -16, w, 32, 16), fill(C.ok));
    canvas.drawPath(
      svgPath('M${-w / 2 + 14} 0l5.5 5.5 10-10.5'),
      stroke(f, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
    );
    svgText(canvas, word, 14, 5, 14, f);
  });
  canvas.restore();
}

/// music-2.js `tagErr` + `popErr`: the error pill at (x, y) for [kind]; it pops in (260 ms) at e
/// of an error answer [total] ms long.
void tagErr(
  Canvas canvas,
  AuColors C,
  String? kind,
  double x,
  double y,
  double e,
  int total,
) {
  if (kind == null) return;
  final w = kWord[kind] ?? 'Not quite';
  final wd = 30 + w.length * 7.9;
  final fh = kind == 'offline' ? C.hex['muted']! : C.hex['error']!;
  final p = kind == 'offline' ? null : run(e, total, 260);
  canvas.save();
  var o = 1.0;
  if (p != null) {
    canvas.translate(x, lerp(y - 10, y, p));
    canvas.scale(lerp(.7, 1, p));
    o = p;
  } else {
    canvas.translate(x, y);
  }
  group(canvas, o, () {
    canvas.drawRRect(rr(-wd / 2, -16, wd, 32, 16), fill(hx(fh)));
    svgText(canvas, w, 0, 5, 14, onHex(fh));
  });
  canvas.restore();
}

/// A closed ellipse path starting at its right point, clockwise (SVG `<ellipse>`'s path).
Path ellPath(double cx, double cy, double rx, double ry) => Path()
  ..addArc(ell(cx, cy, rx, ry), 0, math.pi)
  ..arcTo(ell(cx, cy, rx, ry), math.pi, math.pi, false);

/// `stroke-dasharray` on a path (dash, gap, …) from its start, as SVG lays the dashes.
Path dashed(Path src, List<double> pattern) {
  final out = Path();
  for (final m in src.computeMetrics()) {
    var d = 0.0, i = 0;
    while (d < m.length) {
      final len = pattern[i % pattern.length];
      if (i.isEven) {
        out.addPath(m.extractPath(d, math.min(d + len, m.length)), Offset.zero);
      }
      d += len;
      i++;
    }
  }
  return out;
}
