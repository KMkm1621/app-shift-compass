// The helpers every scene of heroes/motifs/{assistant,homeservices,realestate,medical,pets}{,-2}.js
// shares (their preambles are the same file for file): the steps, the luminance rules, the brand
// shades, the round-1 pills and the round-2 tags (`tags` / `fitTag` / `rig`), WAAPI keyframes, SVG
// blur and drop shadows, dashes and text. Shared by the five categories' heroes (assistant,
// homeservices, realestate, medical, pets).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

// ---- steps and easings -------------------------------------------------------
double sp(double x, double a, double b) => heroSp(x, a, b);
double back(double t) => heroBack(t);

/// `out` / `eo`: 1 − (1 − t)³.
double eo(double t) => 1 - math.pow(1 - t, 3).toDouble();

/// `io`: the cubic ease in-out.
double io(double t) =>
    t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3).toDouble() / 2;

/// `EASE = 'cubic-bezier(.23,1,.32,1)'`.
const Cubic kEase = Cubic(.23, 1, .32, 1);
const double kPi = math.pi;
double rad(double deg) => deg * math.pi / 180;

/// `f2(n)`: `(+n).toFixed(2)` back to a number.
double f2(double n) => double.parse(n.toStringAsFixed(2));

// ---- colours -------------------------------------------------------------------
/// A colour as the JS holds it: the paint, and its `#rrggbb` text when it is one
/// (`lum()` of anything else — a `color-mix(…)` — counts as mid-grey .5).
class JC {
  const JC(this.c, [this.hex]);
  JC.hex(String h) : c = hexColor(h), hex = h;
  final Color c;
  final String? hex;
  double get lum => jsLum(hex);
}

/// The scenes' `lum(h)`: relative luminance of `#rrggbb` (anything else .5).
double jsLum(String? h) {
  final m = RegExp(
    r'^#?([0-9a-f]{6})$',
    caseSensitive: false,
  ).firstMatch((h ?? '').trim());
  if (m == null) return .5;
  double ch(int i) {
    final v = int.parse(m.group(1)!.substring(i, i + 2), radix: 16) / 255;
    return v <= .03928
        ? v / 12.92
        : math.pow((v + .055) / 1.055, 2.4).toDouble();
  }

  return ch(0) * .2126 + ch(2) * .7152 + ch(4) * .0722;
}

/// `on(h)`: ink for a pill of colour h.
JC on(JC h) => JC.hex(h.lum > .36 ? '#14141a' : '#ffffff');

/// `mx(a, p, b)` / `color-mix(in srgb, a p%, b)`.
JC mx(JC a, double p, JC b) => JC(cmix(a.c, p / 100, b.c));
JC mxc(JC a, double p, String b) => mx(a, p, JC.hex(b));

/// `color-mix(in srgb, a p%, b)` on plain colours.
Color mixc(Color a, double p, Color b) => cmix(a, p / 100, b);

/// The colour roles as JC (hex text kept for `lum`).
JC role(AuColors C, String k) => JC.hex(C.hex[k]!);

// round 1
JC paperInk(AuColors C) {
  final ink = role(C, 'ink');
  return ink.lum < .3 ? ink : JC.hex('#24232b');
}

JC paperBrand(AuColors C) {
  final p = role(C, 'primary');
  return p.lum < .5 ? p : mxc(p, 45, '#1d1b26');
}

// round 2
JC deepen(JC h) => h.lum < .2 ? h : mxc(h, h.lum < .45 ? 70 : 48, '#15131c');
JC vivid(AuColors C) {
  final p = role(C, 'primary');
  return p.lum < .05 || p.lum > .78 ? role(C, 'hl') : p;
}

JC solid(AuColors C) {
  final p = vivid(C);
  return p.lum > .5 ? mxc(p, 62, '#221d2b') : p;
}

const Map<String, String> kWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};
String wordFor(String? kind) => kWord[kind] ?? 'Not quite';

Color a(Color c, double o) => c.withValues(alpha: c.a * o);

// ---- paints and shapes ---------------------------------------------------------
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
Paint roundP(Color c, double w, {bool joinRound = false}) => strokeP(
  c,
  w,
  cap: StrokeCap.round,
  join: joinRound ? StrokeJoin.round : StrokeJoin.miter,
);

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);
RRect rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// `<rect>` (rx clamped to half the side, as SVG does).
void rect(
  Canvas cv,
  double x,
  double y,
  double w,
  double h,
  double r,
  Paint p,
) {
  final rx = math.min(r, math.min(w, h) / 2);
  if (rx <= 0) {
    cv.drawRect(Rect.fromLTWH(x, y, w, h), p);
  } else {
    cv.drawRRect(rr(x, y, w, h, rx), p);
  }
}

Path rectPath(double x, double y, double w, double h, double r) {
  final rx = math.min(r, math.min(w, h) / 2);
  return Path()..addRRect(rr(x, y, w, h, rx));
}

/// feGaussianBlur stdDeviation [s] as a mask filter (sigma in viewBox units).
MaskFilter blur(double s) => MaskFilter.blur(BlurStyle.normal, s);

/// A `feDropShadow` under [path]: the shape's silhouette, offset and blurred, in [c] at [o].
void dropShadow(
  Canvas cv,
  Path path,
  double dx,
  double dy,
  double s,
  Color c,
  double o,
) {
  cv.drawPath(
    path.shift(Offset(dx, dy)),
    Paint()
      ..color = a(c, o)
      ..maskFilter = s > 0 ? blur(s) : null,
  );
}

/// CSS `grayscale(g)`.
List<double> grayscaleM(double g) {
  final s = 1 - g;
  return [
    .2126 + .7874 * s, .7152 - .7152 * s, .0722 - .0722 * s, 0, 0, //
    .2126 - .2126 * s, .7152 + .2848 * s, .0722 - .0722 * s, 0, 0,
    .2126 - .2126 * s, .7152 - .7152 * s, .0722 + .9278 * s, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

/// CSS `saturate(s)`.
List<double> saturateM(double s) => [
  .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0, //
  .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
  .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
  0, 0, 0, 1, 0,
];

/// CSS `brightness(b)`.
List<double> brightnessM(double b) => [
  b, 0, 0, 0, 0, //
  0, b, 0, 0, 0,
  0, 0, b, 0, 0,
  0, 0, 0, 1, 0,
];

/// Matrix product (apply [m1] first, then [m2]) of two 4×5 colour matrices.
List<double> chainM(List<double> m1, List<double> m2) {
  final o = List<double>.filled(20, 0);
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 5; c++) {
      var v = c == 4 ? m2[r * 5 + 4] : 0.0;
      for (var k = 0; k < 4; k++) {
        v += m2[r * 5 + k] * m1[k * 5 + c];
      }
      o[r * 5 + c] = v;
    }
  }
  return o;
}

/// Opens a layer filtered as a CSS `filter` (matrix and opacity); close it with `restore()`.
void filterLayer(Canvas cv, List<double> m, [double opacity = 1]) {
  cv.saveLayer(
    null,
    Paint()
      ..colorFilter = ColorFilter.matrix(m)
      ..color = Color.fromRGBO(0, 0, 0, opacity),
  );
}

/// Opens a group with `opacity` (overlapping shapes): `saveLayer` with that alpha.
void groupAlpha(Canvas cv, double o) =>
    cv.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, o));

// ---- dashes --------------------------------------------------------------------
/// `stroke-dasharray` / `stroke-dashoffset` with lengths in `pathLength` units ([unit] = the
/// declared pathLength, 1 by default; pass null for user units).
Path dashPath(Path p, List<double> arr, double offset, {double? unit = 1}) {
  final ms = p.computeMetrics().toList();
  final total = ms.fold(0.0, (s, m) => s + m.length);
  final k = unit == null ? 1.0 : total / unit;
  final pat = [for (final v in arr) v * k];
  if (pat.length.isOdd) pat.addAll(List.of(pat));
  final period = pat.fold(0.0, (s, v) => s + v);
  final out = Path();
  if (period <= 0) return p;
  for (final m in ms) {
    // SVG restarts the dash pattern on every subpath
    var pos = -((offset * k) % period);
    var i = 0;
    while (pos < m.length) {
      final len = pat[i % pat.length];
      if (i.isEven) {
        final s = math.max(0.0, pos), e = math.min(m.length, pos + len);
        if (e > s) out.addPath(m.extractPath(s, e), Offset.zero);
      }
      pos += len;
      i++;
    }
  }
  return out;
}

/// A point at fraction [f] of a path's length (`getPointAtLength(total × f)`).
Offset pointAt(Path p, double f) {
  final ms = p.computeMetrics().toList();
  final total = ms.fold(0.0, (s, m) => s + m.length);
  var left = total * f;
  for (final m in ms) {
    if (left <= m.length) {
      return m.getTangentForOffset(left)?.position ?? Offset.zero;
    }
    left -= m.length;
  }
  final m = ms.last;
  return m.getTangentForOffset(m.length)?.position ?? Offset.zero;
}

// ---- text ----------------------------------------------------------------------
TextPainter textP(
  String s,
  double size,
  double weight,
  Color color, {
  String face = 'text',
  double ls = 0,
}) => TextPainter(
  text: TextSpan(
    text: s,
    style: AuFonts.face(face, size: size, weight: weight, color: color, ls: ls),
  ),
  textDirection: TextDirection.ltr,
)..layout();

/// `<text x y text-anchor>`: the baseline at [y]; [anchor] `start` · `middle` · `end`.
double text(
  Canvas cv,
  String s,
  double x,
  double y,
  double size,
  double weight,
  Color color, {
  String anchor = 'start',
  String face = 'text',
  double ls = 0,
}) {
  final tp = textP(s, size, weight, color, face: face, ls: ls);
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  final dx = anchor == 'middle'
      ? -tp.width / 2
      : anchor == 'end'
      ? -tp.width
      : 0.0;
  tp.paint(cv, Offset(x + dx, y - base));
  final w = tp.width;
  tp.dispose();
  return w;
}

double textWidth(String s, double size, double weight, {String face = 'text'}) {
  final tp = textP(s, size, weight, const Color(0xFF000000), face: face);
  final w = tp.width;
  tp.dispose();
  return w;
}

// ---- WAAPI keyframes -------------------------------------------------------------
/// One property of a WAAPI keyframe list at progress [e] (0..1 of the run), the run's easing
/// applied once over the whole list, keyframes at [offs] (evenly spaced when null).
double kf(
  List<double> vals,
  double e, {
  List<double>? offs,
  Curve ease = kEase,
}) {
  final x = ease.transform(clamp01(e));
  final n = vals.length;
  final o = offs ?? [for (var i = 0; i < n; i++) i / (n - 1)];
  for (var i = 0; i < n - 1; i++) {
    if (x <= o[i + 1] || i == n - 2) {
      final span = o[i + 1] - o[i];
      final t = span <= 0 ? 1.0 : clamp01((x - o[i]) / span);
      return vals[i] + (vals[i + 1] - vals[i]) * t;
    }
  }
  return vals.last;
}

/// The progress of a sub-animation of [ms] inside the error run of [total] ms.
double sub(double err, int ms, int total) => clamp01(err * total / ms);

/// Whether a one-off error answer is running (a kept error that is not offline, not finished).
bool jolting(AuHeroFrame f) =>
    f.err < 1 && f.state != null && f.state != 'offline';

// ---- round 1: the pills (`pills`, `errPill`, `popPill`, `okPill`) --------------------
/// The success pill (a check and [word]) at (x, y) with clock [k] (`okPill`).
void okPill(Canvas cv, AuColors C, String word, double x, double y, double k) {
  if (k <= 0) return;
  final n = word.length, ok = role(C, 'ok'), ink = on(ok).c;
  cv.save();
  cv.translate(x, y + 8 - 8 * back(k));
  cv.scale(.8 + .2 * back(k));
  groupAlpha(cv, k);
  rect(cv, -(22 + n * 4.1), -16, 44 + n * 8.2, 32, 16, fillP(ok.c));
  cv.drawPath(
    svgPath('M${-(9 + n * 4.1)} 0l6 6 11-12'),
    roundP(ink, 3.4, joinRound: true),
  );
  text(cv, word, 11, 5, 14, 700, ink, anchor: 'middle');
  cv.restore();
  cv.restore();
}

/// The error pill (its word, red; offline muted) at (x, y); pops in over 260 ms of [f]'s run.
void errPill(Canvas cv, AuHeroFrame f, double x, double y, int errorMs) {
  final kind = f.state;
  if (kind == null) return;
  final w = wordFor(kind), wd = 30 + w.length * 7.9;
  final fill = kind == 'offline'
      ? role(f.colors, 'muted')
      : role(f.colors, 'error');
  var dy = 0.0, s = 1.0, o = 1.0;
  if (jolting(f)) {
    final e = kEase.transform(sub(f.err, 260, errorMs));
    dy = -10 * (1 - e);
    s = .7 + .3 * e;
    o = e;
  }
  cv.save();
  cv.translate(x, y + dy);
  cv.scale(s);
  if (o < 1) groupAlpha(cv, o);
  rect(cv, -wd / 2, -16, wd, 32, 16, fillP(fill.c));
  text(cv, w, 0, 5, 14, 700, on(fill).c, anchor: 'middle');
  if (o < 1) cv.restore();
  cv.restore();
}

// ---- round 2: the tags (`tags`, `fitTag`) and the rig ------------------------------
/// The success tag (`ok`) at (tx, ty): opacity min(1, 2k), drops 8 and grows .86 → 1 with back(k).
void okTag(Canvas cv, AuColors C, String word, double tx, double ty, double k) {
  if (k <= 0) return;
  final fill = role(C, 'ok'), ink = on(fill).c;
  final w = textWidth(word, 13.5, 700), total = w + 30 + 20, x0 = -total / 2;
  cv.save();
  cv.translate(tx, f2(ty + 8 * (1 - back(k))));
  cv.scale(f2(.86 + .14 * back(k)));
  groupAlpha(cv, f2(math.min(1, k * 2)));
  rect(cv, f2(x0), -15, f2(total), 30, 15, fillP(fill.c));
  cv.save();
  cv.translate(f2(x0 + 13), 0);
  cv.drawPath(svgPath('M0 0l4.6 4.6 9-9.4'), roundP(ink, 3.2, joinRound: true));
  cv.restore();
  text(cv, word, f2(x0 + 35), 5, 13.5, 700, ink);
  cv.restore();
  cv.restore();
}

/// The error tag at (tx, ty): its word on red (offline muted); drops 8 and grows .8 → 1 over 260 ms.
void errTag(Canvas cv, AuHeroFrame f, double tx, double ty, int errorMs) {
  final kind = f.state;
  if (kind == null) return;
  final word = wordFor(kind);
  final fill = kind == 'offline'
      ? role(f.colors, 'muted')
      : role(f.colors, 'error');
  final w = textWidth(word, 13.5, 700), total = w + 30;
  var dy = 0.0, s = 1.0, o = 1.0;
  if (jolting(f)) {
    final e = kEase.transform(sub(f.err, 260, errorMs));
    dy = -8 * (1 - e);
    s = .8 + .2 * e;
    o = e;
  }
  cv.save();
  cv.translate(tx, ty + dy);
  cv.scale(s);
  if (o < 1) groupAlpha(cv, o);
  rect(cv, f2(-total / 2), -15, f2(total), 30, 15, fillP(fill.c));
  text(cv, word, 0, 5, 13.5, 700, on(fill).c, anchor: 'middle');
  if (o < 1) cv.restore();
  cv.restore();
}

/// A round-2 scene (`rig`): the scene paints itself with [paintScene], then the tags at [tagAt];
/// offline greys the whole drawing (`grayscale(1) opacity(.62)`).
abstract class Rig2Hero extends AuVectorHero {
  const Rig2Hero();

  @override
  Size get viewBox => const Size(300, 230);

  /// `o.at` (default [150, 22]).
  Offset get tagAt => const Offset(150, 22);

  /// `o.word`: the success word.
  String get word;

  /// Draws the scene (`o.paint(q, t, bad)` plus its one-off `o.jolt`, read from `f.err`).
  void paintScene(Canvas cv, AuHeroFrame f);

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final off = f.state == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .62);
    paintScene(cv, f);
    okTag(
      cv,
      f.colors,
      word,
      tagAt.dx,
      tagAt.dy,
      f.state != null ? 0 : sp(f.q, .95, 1),
    );
    errTag(cv, f, tagAt.dx, tagAt.dy, errorMs);
    if (off) cv.restore();
  }
}
