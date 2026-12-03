// Shared helpers for the travel scenes (heroes/motifs/travel.js and travel-2.js): a copy of the
// shopping scene kit (sp, back, eo, io, lerp, EASE, WORD, CSS filters, text, tight boxes, WAAPI
// keyframes) plus what the travel scenes add (dashes, points along a path, the -2 files' tags).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

export '../../engine/css.dart' show cmix, clamp01;
export '../../engine/hero.dart' show heroSp, heroBack;
export '../../engine/svg.dart' show svgPath, svgTrim, svgLinear, svgRadial;

// ---- the clock helpers every motif file defines -------------------------------

/// `sp(x, a, b)`.
double sp(double x, double a, double b) => heroSp(x, a, b);

/// `back(t)`.
double back(double t) => heroBack(t);

/// `eo(t) = 1 − (1 − t)³`.
double eo(double t) => 1 - math.pow(1 - t, 3).toDouble();

/// `io(t)`: cubic in-out.
double io(double t) =>
    t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3).toDouble() / 2;

double lerp(double a, double b, double t) => a + (b - a) * t;

/// `EASE = 'cubic-bezier(.23,1,.32,1)'` (the WAAPI answers' easing).
const Cubic kSceneEase = Cubic(.23, 1, .32, 1);

/// Words of the error tags (`WORD`).
const Map<String, String> kSceneWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

String sceneWord(String? kind) => kSceneWord[kind] ?? 'Not quite';

/// A still (or Reduce Motion): the engine passes t = 0 then, and the HTML's
/// `still` branches are taken. (AuHeroFrame has no `still` flag; t is 0 only
/// in stills and Reduce Motion.)
bool sceneStill(AuHeroFrame f) => f.t == 0;

// ---- colours -----------------------------------------------------------------

/// `#rrggbb` → Color.
Color hx(String h) => AuHex.color(h);

/// `color-mix(in srgb, a p%, b)` with p given as a fraction.
Color mix(Color a, double p, Color b) => cmix(a, p, b);

/// [c] with its alpha multiplied by [a] (`opacity` / `fill-opacity` on a lone shape).
Color op(Color c, double a) => c.withValues(alpha: c.a * clamp01(a));

/// The relative luminance of a colour (the motif files' `lum`, .03928 knee).
double lumOf(Color c) {
  double f(double v) =>
      v <= .03928 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
  // through 0..255 integers, as the JS reads the hex
  double ch(double x) => (x * 255).round() / 255;
  return .2126 * f(ch(c.r)) + .7152 * f(ch(c.g)) + .0722 * f(ch(c.b));
}

/// `onC(h)`: ink that reads on [c].
Color onC(Color c) =>
    lumOf(c) > .4 ? const Color(0xFF15171C) : const Color(0xFFFFFFFF);

// ---- paints and shapes ---------------------------------------------------------

Paint fillP(Color c, [double a = 1]) => Paint()..color = op(c, a);

/// A stroke paint (SVG defaults: butt cap, miter join, miter limit 4).
Paint strokeP(
  Color c,
  double w, {
  StrokeCap cap = StrokeCap.butt,
  StrokeJoin join = StrokeJoin.miter,
  double a = 1,
}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = cap
  ..strokeJoin = join
  ..strokeMiterLimit = 4
  ..color = op(c, a);

Paint shaderP(ui.Shader s, [double a = 1]) => Paint()
  ..shader = s
  ..color = Color.fromRGBO(0, 0, 0, clamp01(a));

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

RRect rrect(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// SVG `<rect rx ry>` (an elliptical corner, rx/ry clamped to half the side).
RRect rrectXY(double x, double y, double w, double h, double rx, double ry) =>
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.elliptical(math.min(rx, w / 2), math.min(ry, h / 2)),
    );

/// The tight bounding box of SVG path data (what objectBoundingBox gradients
/// use; Path.getBounds may include control points). Cached by the string.
Rect svgBox(String d) => _boxes.putIfAbsent(d, () => tightBounds(svgPath(d)));
final Map<String, Rect> _boxes = {};

/// The tight bounds of [p], sampled along its contours.
Rect tightBounds(Path p) {
  double l = double.infinity, t = double.infinity;
  double r = -double.infinity, b = -double.infinity;
  for (final m in p.computeMetrics()) {
    final n = math.max(8, (m.length / .25).ceil());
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

/// A linear gradient in objectBoundingBox units over [box] (x1 y1 x2 y2), stops as (offset, colour).
ui.Shader lin(
  Rect box,
  double x1,
  double y1,
  double x2,
  double y2,
  List<(double, Color)> stops,
) => svgLinear(
  box,
  Offset(x1, y1),
  Offset(x2, y2),
  [for (final s in stops) s.$2],
  [for (final s in stops) s.$1],
);

/// A radial gradient in objectBoundingBox units over [box] (cx cy r), stops as (offset, colour).
ui.Shader rad(
  Rect box,
  double cx,
  double cy,
  double r,
  List<(double, Color)> stops,
) => svgRadial(
  box,
  Offset(cx, cy),
  r,
  [for (final s in stops) s.$2],
  [for (final s in stops) s.$1],
);

/// An SVG radial gradient with a focal point (fx fy), objectBoundingBox units.
ui.Shader radF(
  Rect box,
  double cx,
  double cy,
  double r,
  double fx,
  double fy,
  List<(double, Color)> stops,
) {
  final m = Matrix4.identity()
    ..translateByDouble(box.left, box.top, 0, 1)
    ..scaleByDouble(box.width, box.height, 1, 1);
  return ui.Gradient.radial(
    Offset(cx, cy),
    r,
    [for (final s in stops) s.$2],
    [for (final s in stops) s.$1],
    TileMode.clamp,
    m.storage,
    Offset(fx, fy),
    0,
  );
}

/// A gradient stop colour with `stop-opacity`.
Color so(Color c, double a) => c.withValues(alpha: c.a * a);

// ---- groups: opacity and CSS filters --------------------------------------------

/// Runs [draw] inside a group with `opacity` [opacity] and an optional CSS
/// `filter` colour matrix [filter] (saveLayer only when needed).
void group(
  Canvas canvas,
  void Function() draw, {
  double opacity = 1,
  ColorFilter? filter,
  ui.ImageFilter? image,
}) {
  final o = clamp01(opacity);
  if (o <= 0) return;
  if (o >= 1 && filter == null && image == null) {
    draw();
    return;
  }
  final p = Paint()..color = Color.fromRGBO(0, 0, 0, o);
  if (filter != null) p.colorFilter = filter;
  if (image != null) p.imageFilter = image;
  canvas.saveLayer(null, p);
  draw();
  canvas.restore();
}

/// Runs [draw] translated / rotated / scaled, restoring after.
void at(Canvas canvas, void Function() draw, {Matrix4? m}) {
  canvas.save();
  if (m != null) canvas.transform(m.storage);
  draw();
  canvas.restore();
}

/// SVG `rotate(a cx cy)` on the canvas (degrees).
void rotateAbout(Canvas canvas, double deg, double cx, double cy) {
  canvas.translate(cx, cy);
  canvas.rotate(deg * math.pi / 180);
  canvas.translate(-cx, -cy);
}

/// SVG `scale(sx sy)` about (cx, cy).
void scaleAbout(Canvas canvas, double sx, double sy, double cx, double cy) {
  canvas.translate(cx, cy);
  canvas.scale(sx, sy);
  canvas.translate(-cx, -cy);
}

/// CSS filter functions as 5 × 4 colour matrices (Filter Effects 1, sRGB),
/// composed left to right as the `filter` list applies them.
class CssFx {
  CssFx._();
  static List<double> saturate(double s) => [
    .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0, //
    .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
    .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
    0, 0, 0, 1, 0,
  ];
  static List<double> grayscale(double g) {
    final a = 1 - clamp01(g);
    return [
      .2126 + .7874 * a, .7152 - .7152 * a, .0722 - .0722 * a, 0, 0, //
      .2126 - .2126 * a, .7152 + .2848 * a, .0722 - .0722 * a, 0, 0,
      .2126 - .2126 * a, .7152 - .7152 * a, .0722 + .9278 * a, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> sepia(double v) {
    final a = 1 - clamp01(v);
    return [
      .393 + .607 * a, .769 - .769 * a, .189 - .189 * a, 0, 0, //
      .349 - .349 * a, .686 + .314 * a, .168 - .168 * a, 0, 0,
      .272 - .272 * a, .534 - .534 * a, .131 + .869 * a, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> brightness(double b) => [
    b, 0, 0, 0, 0, //
    0, b, 0, 0, 0,
    0, 0, b, 0, 0,
    0, 0, 0, 1, 0,
  ];

  /// contrast(c): (x − .5) c + .5, offsets in 0..255 (Flutter's matrix offsets are 0..255).
  static List<double> contrast(double c) {
    final o = (.5 - .5 * c) * 255;
    return [
      c, 0, 0, 0, o, //
      0, c, 0, 0, o,
      0, 0, c, 0, o,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> hueRotate(double deg) {
    final a = deg * math.pi / 180, c = math.cos(a), s = math.sin(a);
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

  /// `filter: a b c` → one matrix (a applied first).
  static ColorFilter of(List<List<double>> fs) {
    var m = fs.first;
    for (final n in fs.skip(1)) {
      m = _mul(n, m);
    }
    return ColorFilter.matrix(m);
  }

  // (a ∘ b): a applied after b, on 5 × 4 matrices with 0..255 offsets
  static List<double> _mul(List<double> a, List<double> b) {
    final out = List<double>.filled(20, 0);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 5; c++) {
        var v = 0.0;
        for (var k = 0; k < 4; k++) {
          v += a[r * 5 + k] * b[k * 5 + c];
        }
        if (c == 4) v += a[r * 5 + 4];
        out[r * 5 + c] = v;
      }
    }
    return out;
  }
}

/// A CSS `drop-shadow(dx dy blur colour)` (blur is 2σ) or SVG `feDropShadow`
/// (pass σ as [sigma]) under what [draw] paints: the shape's alpha, blurred,
/// offset and tinted, then the shape itself.
void dropShadow(
  Canvas canvas,
  void Function() draw, {
  required double dx,
  required double dy,
  required double sigma,
  required Color color,
}) {
  final p = Paint()
    ..imageFilter = ui.ImageFilter.compose(
      outer: ui.ImageFilter.matrix(
        (Matrix4.identity()..translateByDouble(dx, dy, 0, 1)).storage,
      ),
      inner: sigma > 0
          ? ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
          : ui.ImageFilter.matrix(Matrix4.identity().storage),
    )
    ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn);
  canvas.saveLayer(null, p);
  draw();
  canvas.restore();
  draw();
}

/// A blurred paint (SVG feGaussianBlur stdDeviation [sigma] on a lone shape).
Paint blurred(Paint p, double sigma) =>
    p..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

// ---- WAAPI ----------------------------------------------------------------------

/// A keyframe track at effect progress [e] (0..1): the whole run eased by
/// [ease] (WAAPI's effect easing), linear between keyframes at their offsets.
/// [frames] are (offset, value); offsets increase from 0 to 1.
double kf(double e, List<(double, double)> frames, {Curve ease = kSceneEase}) {
  final x = ease.transform(clamp01(e));
  for (var i = 1; i < frames.length; i++) {
    final (o1, v1) = frames[i];
    final (o0, v0) = frames[i - 1];
    if (x <= o1 || i == frames.length - 1) {
      final k = o1 == o0 ? 1.0 : clamp01((x - o0) / (o1 - o0));
      return v0 + (v1 - v0) * k;
    }
  }
  return frames.last.$2;
}

/// The progress of a one-off animation of [ms] that runs inside the error
/// answer of [totalMs] (f.err runs 0 → 1 over the hero's errorMs).
double sub(AuHeroFrame f, int ms, int totalMs, {int delay = 0}) =>
    f.err >= 1 ? 1 : clamp01((f.err * totalMs - delay) / ms);

/// Whether a one-off error answer is running (error(kind), not offline).
bool erring(AuHeroFrame f) =>
    f.err < 1 && f.errKind != null && f.errKind != 'offline';

// ---- text -------------------------------------------------------------------------

TextPainter _tp(
  String s,
  double size,
  double weight,
  Color color,
  double ls,
  String? family,
) {
  final style = family == null
      ? AuFonts.text(size: size, weight: weight, color: color, ls: ls)
      : AuFonts.display(
          family,
          size: size,
          weight: weight,
          color: color,
          ls: ls,
        );
  return TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
}

/// The advance width of [s] (SVG getComputedTextLength).
double textW(
  String s, {
  double size = 14,
  double weight = 700,
  double ls = 0,
  String? family,
}) {
  final tp = _tp(s, size, weight, const Color(0xFF000000), ls, family);
  final w = tp.width;
  tp.dispose();
  return w;
}

/// SVG `<text x y font-size font-weight text-anchor>`: the baseline at [y].
/// [anchor] is 'start', 'middle' or 'end'. [ls] in em. [family] a type axis
/// ('serif', 'grotesk' …) for AuFonts.display; null is Inter (`--au-text`).
void svgText(
  Canvas canvas,
  String s,
  double x,
  double y, {
  double size = 14,
  double weight = 700,
  Color color = const Color(0xFFFFFFFF),
  String anchor = 'start',
  double ls = 0,
  String? family,
}) {
  final tp = _tp(s, size, weight, color, ls, family);
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  final dx = anchor == 'middle'
      ? tp.width / 2
      : anchor == 'end'
      ? tp.width
      : 0.0;
  tp.paint(canvas, Offset(x - dx, y - base));
  tp.dispose();
}

// ---- the tags -------------------------------------------------------------------

/// `pill` + `fit` (the -1 files) / `TAGS` + `fit` (the -2 files): a 30-high pill
/// (rx 15) centred on the origin, sized to its words (w + 32, + 22 with the
/// check), the check at x0 + 15 and the words at x0 + 38 (else centred), baseline 5.
/// Draws at the current origin; [alpha] is the group's opacity.
void scenePill(
  Canvas canvas,
  String words, {
  required Color fill,
  Color ink = const Color(0xFFFFFFFF),
  bool check = false,
  double alpha = 1,
  double size = 14,
}) {
  if (alpha <= 0) return;
  var w = textW(words, size: size);
  if (w == 0) w = words.length * 7.6;
  final total = w + 32 + (check ? 22 : 0), x0 = -total / 2;
  // the JS writes x and width with toFixed(1)
  double r1(double v) => (v * 10).round() / 10;
  group(canvas, opacity: alpha, () {
    canvas.drawRRect(rrect(r1(x0), -15, r1(total), 30, 15), fillP(fill));
    if (check) {
      canvas.save();
      canvas.translate(r1(x0 + 15), 0);
      canvas.drawPath(
        svgPath('M0 0l5 5 10-10'),
        strokeP(ink, 3.4, cap: StrokeCap.round, join: StrokeJoin.round),
      );
      canvas.restore();
      svgText(canvas, words, r1(x0 + 38), 5, size: size, color: ink);
    } else {
      svgText(canvas, words, 0, 5, size: size, color: ink, anchor: 'middle');
    }
  });
}

/// The -2 files' `rig`: the scene (`.sc-all`) under the shared answers — offline
/// greys it (`grayscale(.9) brightness(.92)`, opacity .72), the success tag
/// rises in at q .95 → 1 at (x, y), the error tag (its word; muted when offline)
/// drops in over 260 ms on error(kind). [scene] paints `.sc-all` with
/// (q, t, bad); [extra] paints anything drawn after the tags.
void sceneRig(
  Canvas canvas,
  AuHeroFrame f, {
  required String ok,
  double x = 150,
  double y = 30,
  required int errorMs,
  required void Function(double q, double t, String? bad) scene,
}) {
  final C = f.colors, q = f.q, bad = f.state, t = f.t;
  final off = bad == 'offline';
  group(
    canvas,
    () => scene(q, t, bad),
    opacity: off ? .72 : 1,
    filter: off ? CssFx.of([CssFx.grayscale(.9), CssFx.brightness(.92)]) : null,
  );
  // TAGS: the success tag
  final s = bad != null ? 0.0 : sp(q, .95, 1);
  if (s > 0) {
    canvas.save();
    canvas.translate(x, y + 8 * (1 - back(s)));
    scenePill(canvas, ok, fill: C.ok, ink: onC(C.ok), check: true, alpha: s);
    canvas.restore();
  }
  // the error tag
  if (bad != null) {
    final fill = off ? C.muted : C.error;
    var a = 1.0, dy = 0.0;
    if (erring(f)) {
      final e = sub(f, 260, errorMs);
      a = kf(e, const [(0, 0), (1, 1)]);
      dy = kf(e, const [(0, -8), (1, 0)]);
    }
    canvas.save();
    canvas.translate(x, y + dy);
    scenePill(canvas, sceneWord(bad), fill: fill, ink: onC(fill), alpha: a);
    canvas.restore();
  }
}

// ---- travel additions --------------------------------------------------------------

/// The `#rrggbb` channels 0..1 (null when not a 6-digit hex), as the motif files' `hex`.
List<double>? hexCh(String h) {
  final m = RegExp(
    r'^#?([0-9a-f]{6})$',
    caseSensitive: false,
  ).firstMatch(h.trim());
  if (m == null) return null;
  final s = m.group(1)!;
  return [
    for (final i in [0, 2, 4])
      int.parse(s.substring(i, i + 2), radix: 16) / 255,
  ];
}

/// travel-2.js `lum`: relative luminance (.03928 knee), .5 when not a hex.
double lumHex(String h) {
  final v = hexCh(h);
  if (v == null) return .5;
  double f(double x) =>
      x <= .03928 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4).toDouble();
  return f(v[0]) * .2126 + f(v[1]) * .7152 + f(v[2]) * .0722;
}

/// travel.js `lum`: luma (.299 .587 .114), 1 when not a hex.
double lumaHex(String h) {
  final v = hexCh(h);
  if (v == null) return 1;
  return v[0] * .299 + v[1] * .587 + v[2] * .114;
}

/// `chroma(h)`: max − min channel (0 when not a hex).
double chromaHex(String h) {
  final v = hexCh(h);
  return v == null ? 0 : v.reduce(math.max) - v.reduce(math.min);
}

/// travel-2.js `on(h)`: dark ink on light colours.
Color onHex(String h) =>
    lumHex(h) > .36 ? const Color(0xFF14141A) : const Color(0xFFFFFFFF);

/// travel-2.js `vivid(C)`: the first of primary, hl, band with chroma > .28, else primary (hex).
String vividHex(AuColors C) => [
  C.hex['primary']!,
  C.hex['hl']!,
  C.hex['band']!,
].firstWhere((x) => chromaHex(x) > .28, orElse: () => C.hex['primary']!);

/// travel-2.js `deepOf(C)`: the darkest readable brand shade.
Color deepOf(AuColors C) {
  final v = vividHex(C);
  return lumHex(v) < .2 ? hx(v) : cmix(hx(v), .55, const Color(0xFF15141C));
}

/// A point and its direction (degrees) [d] along [m], as the ride's `at(d)`: the angle from d − 1 to d + 1.
(Offset, double) pointAt(ui.PathMetric m, double d) {
  final L = m.length;
  Offset p(double x) => m.getTangentForOffset(clamp01(x, 0, L))!.position;
  final a = p(d), b = p(d + 1), c = p(d - 1);
  return (a, math.atan2(b.dy - c.dy, b.dx - c.dx) * 180 / math.pi);
}

/// Strokes [path] with an SVG `stroke-dasharray` [dash] (an odd list is doubled, the pattern
/// repeats). Zero-length dashes with a round cap draw a dot, as Chrome does.
void dashStroke(Canvas canvas, Path path, List<double> dash, Paint p) {
  final pat = dash.length.isOdd ? [...dash, ...dash] : dash;
  final sum = pat.fold(0.0, (a, b) => a + b);
  for (final m in path.computeMetrics()) {
    var pos = 0.0, i = 0;
    if (sum <= 0) {
      canvas.drawPath(m.extractPath(0, m.length), p);
      continue;
    }
    while (pos <= m.length) {
      final len = pat[i % pat.length];
      if (i.isEven) {
        final end = math.min(m.length, pos + len);
        if (len <= 0 || end - pos <= 1e-6) {
          if (p.strokeCap == StrokeCap.round) {
            final c = m.getTangentForOffset(pos)!.position;
            canvas.drawCircle(
              c,
              p.strokeWidth / 2,
              Paint()
                ..color = p.color
                ..shader = p.shader
                ..colorFilter = p.colorFilter,
            );
          }
        } else {
          canvas.drawPath(m.extractPath(pos, end), p);
        }
      }
      pos += len;
      i++;
      if (len <= 0 && i > pat.length * 4 && pos == 0) break;
    }
  }
}

/// The -2 files' `tags`: the success pill (w = 54 + 8.4 per letter, a check, the word at x 14)
/// at the origin, popped by [k] as `tagOk` does (translate y 8 − 8 back(k), scale .8 + .2 back(k)).
void tagOk2(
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
  group(canvas, opacity: k, () {
    canvas.drawRRect(rrect(-w / 2, -16, w, 32, 16), fillP(C.ok));
    canvas.drawPath(
      svgPath('M${-w / 2 + 14} 0l5.5 5.5 10-10.5'),
      strokeP(f, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
    );
    svgText(canvas, word, 14, 5, size: 14, color: f, anchor: 'middle');
  });
  canvas.restore();
}

/// The -2 files' error pill (`tagErr` + `popErr`): width 30 + 7.9 per letter, red (offline muted),
/// at (x, y); while the one-off answer runs it drops in from y − 10 at scale .7 over 260 ms.
void tagErr2(Canvas canvas, AuHeroFrame f, double x, double y, int errorMs) {
  final kind = f.state;
  if (kind == null) return;
  final w = sceneWord(kind), wd = 30 + w.length * 7.9;
  final fillHex = kind == 'offline'
      ? f.colors.hex['muted']!
      : f.colors.hex['error']!;
  var a = 1.0, dy = 0.0, s = 1.0;
  if (erring(f)) {
    final e = sub(f, 260, errorMs);
    a = kf(e, const [(0, 0), (1, 1)]);
    dy = kf(e, const [(0, -10), (1, 0)]);
    s = kf(e, const [(0, .7), (1, 1)]);
  }
  canvas.save();
  canvas.translate(x, y + dy);
  canvas.scale(s);
  group(canvas, opacity: a, () {
    canvas.drawRRect(rrect(-wd / 2, -16, wd, 32, 16), fillP(hx(fillHex)));
    svgText(canvas, w, 0, 5, size: 14, color: onHex(fillHex), anchor: 'middle');
  });
  canvas.restore();
}

/// An SVG `<rect x y width height rx>` as a path drawn the way SVG walks it (from (x + rx, y),
/// clockwise), so dashes and `pathLength` trims start where Chrome starts them.
Path rectPath(double x, double y, double w, double h, double r) {
  r = math.min(r, math.min(w, h) / 2);
  return svgPath(
    'M${x + r} $y H${x + w - r} A$r $r 0 0 1 ${x + w} ${y + r} V${y + h - r} '
    'A$r $r 0 0 1 ${x + w - r} ${y + h} H${x + r} A$r $r 0 0 1 $x ${y + h - r} V${y + r} '
    'A$r $r 0 0 1 ${x + r} $y Z',
  );
}
