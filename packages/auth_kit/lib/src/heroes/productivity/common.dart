// The shared helpers of heroes/motifs/productivity.js and productivity-2.js (sp, io, out, back, lerp,
// lum, chroma, on, vivid, deepOf, the pills), plus the SVG features the scenes use: blurred shapes
// clipped to their filter region, objectBoundingBox gradients, <text>, the svg's CSS filters and
// WAAPI keyframe runs.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

double sp(double x, double a, double b) => heroSp(x, a, b);
double back(double t) => heroBack(t);
double lerp(double a, double b, double t) => a + (b - a) * t;
double io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
double out(double t) => 1 - math.pow(1 - t, 3).toDouble();

const kBlack = Color(0xFF000000), kWhite = Color(0xFFFFFFFF);

/// The words of the error tag (WORD).
const kProdWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

/// productivity.js `lum`: a plain weighted brightness (0..1) of a hex colour.
double plainLum(String h) {
  final v = AuHex.rgb(h);
  return (v[0] * .299 + v[1] * .587 + v[2] * .114) / 255;
}

/// productivity-2.js `on`: dark ink on light colours, white otherwise.
String onHex(String h) => AuHex.lum(h) > .36 ? '#14141a' : '#ffffff';

/// productivity-2.js `vivid`: the main colour when it has chroma, else the highlight, else the band.
String vividHex(AuColors c) {
  for (final k in ['primary', 'hl', 'band']) {
    final x = c.hex[k]!;
    if (AuHex.chroma(x) > .28) return x;
  }
  return c.hex['primary']!;
}

/// productivity-2.js `deepOf`: the darkest readable brand shade.
Color deepOf(AuColors c) {
  final v = vividHex(c);
  return AuHex.lum(v) < .2
      ? hexColor(v)
      : cmix(hexColor(v), .55, const Color(0xFF15141C));
}

Color al(Color c, double o) => c.withValues(alpha: c.a * o);
Paint fillP(Color c) => Paint()..color = c;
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

/// `<rect x y width height rx>`: rx and ry are each clamped to half the side, as SVG does.
RRect rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.elliptical(math.min(r, w / 2), math.min(r, h / 2)),
    );
Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

/// An SVG `<linearGradient>` in objectBoundingBox units, the box's own space (a diagonal
/// gradient on a wide box skews, as SVG draws it).
ui.Gradient bbLinear(
  Rect b,
  Offset p1,
  Offset p2,
  List<Color> colors,
  List<double> stops,
) {
  final m = Matrix4.identity()
    ..translateByDouble(b.left, b.top, 0, 1)
    ..scaleByDouble(b.width, b.height, 1, 1);
  return ui.Gradient.linear(p1, p2, colors, stops, TileMode.clamp, m.storage);
}

/// A shape under `filter: feGaussianBlur(sigma)`, clipped to the filter region (x, y, w, h as
/// fractions of the shape's bounding box [bb]; SVG's default is −10 % / 120 %).
void blurred(
  Canvas canvas,
  Rect bb,
  double sigma,
  void Function(Paint Function(Color) p) draw, {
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
  draw(
    (c) => Paint()
      ..color = c
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
  );
  canvas.restore();
}

/// `<text x y font-size font-weight text-anchor letter-spacing>` in Inter (`var(--au-text)`).
void svgText(
  Canvas canvas,
  String s,
  double x,
  double y, {
  required double size,
  double weight = 700,
  required Color color,
  bool middle = false,
  double letterSpacing = 0,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: AuFonts.text(
        size: size,
        weight: weight,
        color: color,
        ls: letterSpacing / size,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  tp.paint(canvas, Offset(middle ? x - tp.width / 2 : x, y - base));
  tp.dispose();
}

/// The CSS `filter` the scenes put on the whole svg: `grayscale(g) saturate(s) opacity(o)`.
ColorFilter cssFilter({double gray = 0, double sat = 1, double opacity = 1}) {
  const lr = .2126, lg = .7152, lb = .0722;
  final s = sat * (1 - gray);
  return ColorFilter.matrix([
    lr + (1 - lr) * s,
    lg - lg * s,
    lb - lb * s,
    0,
    0,
    lr - lr * s,
    lg + (1 - lg) * s,
    lb - lb * s,
    0,
    0,
    lr - lr * s,
    lg - lg * s,
    lb + (1 - lb) * s,
    0,
    0,
    0,
    0,
    0,
    opacity,
    0,
  ]);
}

/// A group drawn with `opacity` (overlapping shapes composite first).
void group(Canvas canvas, double o, void Function() draw) {
  if (o <= 0) return;
  if (o >= 1) {
    draw();
    return;
  }
  canvas.saveLayer(null, Paint()..color = kBlack.withValues(alpha: o));
  draw();
  canvas.restore();
}

const kEase = Cubic(.23, 1, .32, 1);

/// A WAAPI run at progress [e]: one easing over the whole run, then the keyframes at their
/// offsets ([offs] ascending from 0 to 1), each a list of numbers interpolated linearly.
List<double> waapi(
  double e,
  List<double> offs,
  List<List<double>> vals, {
  Curve ease = kEase,
}) {
  final x = ease.transform(clamp01(e));
  for (var i = 1; i < offs.length; i++) {
    if (x <= offs[i] || i == offs.length - 1) {
      final k = (x - offs[i - 1]) / (offs[i] - offs[i - 1]);
      return [
        for (var j = 0; j < vals[i].length; j++)
          lerp(vals[i - 1][j], vals[i][j], clamp01(k)),
      ];
    }
  }
  return vals.last;
}

/// The error tag's pop (productivity-2.js `popErr`, 260 ms of the run [ms]): (dy, scale, opacity)
/// relative to the tag's place.
(double, double, double) popErr(
  double err,
  int ms, {
  double dy = -10,
  double s0 = .7,
}) {
  final e = clamp01(err * ms / 260);
  final v = waapi(
    e,
    const [0, 1],
    [
      [dy, s0, 0],
      [0, 1, 1],
    ],
  );
  return (v[0], v[1], v[2]);
}

/// productivity-2.js `tags` + `tagOk`: the success pill (a check and a word) at (x, y), shown [k].
void tagOk(
  Canvas canvas,
  AuColors c,
  String word,
  double x,
  double y,
  double k,
) {
  if (k <= 0) return;
  final w = 54 + word.length * 8.4, f = hexColor(onHex(c.hex['ok']!));
  final b = back(k);
  canvas.save();
  canvas.translate(x, y + 8 - 8 * b);
  canvas.scale(.8 + .2 * b);
  group(canvas, k, () {
    canvas.drawRRect(rr(-w / 2, -16, w, 32, 16), fillP(c.ok));
    canvas.drawPath(
      svgPath('M${_n(-w / 2 + 14)} 0l5.5 5.5 10-10.5'),
      strokeP(f, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
    );
    svgText(canvas, word, 14, 5, size: 14, color: f, middle: true);
  });
  canvas.restore();
}

/// productivity-2.js `tagErr` (+ `popErr` while the error answer runs): the error pill at (x, y).
void tagErr(
  Canvas canvas,
  AuColors c,
  String? kind,
  double x,
  double y,
  double err,
  int ms,
) {
  if (kind == null) return;
  final w = kProdWord[kind] ?? 'Not quite';
  final wd = 30 + w.length * 7.9;
  final fh = kind == 'offline' ? c.hex['muted']! : c.hex['error']!;
  final (dy, s, o) = kind == 'offline' ? (0.0, 1.0, 1.0) : popErr(err, ms);
  canvas.save();
  canvas.translate(x, y + dy);
  canvas.scale(s);
  group(canvas, o, () {
    canvas.drawRRect(rr(-wd / 2, -16, wd, 32, 16), fillP(hexColor(fh)));
    svgText(
      canvas,
      w,
      0,
      5,
      size: 14,
      color: hexColor(onHex(fh)),
      middle: true,
    );
  });
  canvas.restore();
}

String _n(double v) => v.toString();
