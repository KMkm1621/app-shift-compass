// The helpers every scene file of auto, jobs, events, sports and dating defines at its top
// (heroes/motifs/<cat>.js and <cat>-2.js: sp, io, out, back, lerp, EASE, WORD, lum, onOf, paint,
// pill, fitPill, popPill, wire's offline look and its error pill), ported once and shared by
// those five categories' painters. Only the scenes import this file; it is not exported.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/animation.dart' show Cubic, Curve;
import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

/// `sp(x, a, b)`.
double sp(double x, double a, double b) => heroSp(x, a, b);

/// `io(t)`: ease in-out cubic.
double io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// `out(t)`: ease-out cubic.
double outC(double t) => 1 - math.pow(1 - t, 3).toDouble();

/// `back(t)`.
double back(double t) => heroBack(t);

/// `lerp(a, b, t)`.
double lerp(double a, double b, double t) => a + (b - a) * t;

/// `EASE` = `cubic-bezier(.23,1,.32,1)` (the WAAPI jolts' and error pills' easing).
const Cubic kEase = Cubic(.23, 1, .32, 1);

/// `WORD`: the error pill's word per kind.
const Map<String, String> kWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

const Color kWhite = Color(0xFFFFFFFF);
const Color kBlack = Color(0xFF000000);

/// `lum(c)` (WCAG relative luminance) of a colour.
double lumOf(Color c) {
  double ch(double v) {
    // the JS reads the hex channel (0..255) back: round as the hex string does
    final x = (v * 255).round() / 255;
    return x <= .03928
        ? x / 12.92
        : math.pow((x + .055) / 1.055, 2.4).toDouble();
  }

  return .2126 * ch(c.r) + .7152 * ch(c.g) + .0722 * ch(c.b);
}

/// `onOf(c)`: white or near-black (#141416), whichever reads on a pill of colour [c].
Color onOf(Color c) {
  final l = lumOf(c);
  return 1.05 / (l + .05) >= (l + .05) / .0611
      ? const Color(0xFFFFFFFF)
      : const Color(0xFF141416);
}

/// Round 2's `paint(C)`: the brand as a paint, never paler than a mid tone, never black.
Color brandPaint(AuColors c) {
  final p = c.primary, l = AuHex.lum(c.hex['primary']!);
  if (l > .45) return cmix(p, .72, const Color(0xFF20232B));
  if (l < .03) return cmix(p, .74, const Color(0xFF8EA0B8));
  return p;
}

// ---- Paints and shapes ------------------------------------------------------------------------

Paint fillP(Color c) => Paint()..color = c;

/// An SVG stroke: default cap butt, join miter (pass round for `stroke-linecap="round"`).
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
  ..strokeMiterLimit = 4
  ..color = c;

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

RRect rrect(double x, double y, double w, double h, double rx, [double? ry]) =>
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.elliptical(math.min(rx, w / 2), math.min(ry ?? rx, h / 2)),
    );

/// A colour at an opacity multiplied into its own alpha.
Color op(Color c, double o) => c.withValues(alpha: c.a * clamp01(o));

/// A group's `opacity` (shapes that overlap need a layer): draws [draw] at opacity [o].
void layer(Canvas canvas, double o, void Function() draw) {
  if (o <= 0) return;
  if (o >= 1) {
    draw();
    return;
  }
  canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, o));
  draw();
  canvas.restore();
}

/// SVG `rotate(a cx cy)` (degrees).
void rotateAbout(Canvas canvas, double deg, double cx, double cy) {
  canvas.translate(cx, cy);
  canvas.rotate(deg * math.pi / 180);
  canvas.translate(-cx, -cy);
}

/// SVG `scale(sx sy)` about a point.
void scaleAbout(Canvas canvas, double sx, double sy, double cx, double cy) {
  canvas.translate(cx, cy);
  canvas.scale(sx, sy);
  canvas.translate(-cx, -cy);
}

// ---- Filters ----------------------------------------------------------------------------------

/// The CSS / SVG `saturate(s)` + `brightness(b)` filter functions as one colour matrix (sRGB,
/// the Filter Effects spec's constants).
ColorFilter satBright(double s, [double b = 1]) {
  List<double> row(double r, double g, double bl) => [
    r * b,
    g * b,
    bl * b,
    0,
    0,
  ];
  return ColorFilter.matrix([
    ...row(.213 + .787 * s, .715 - .715 * s, .072 - .072 * s),
    ...row(.213 - .213 * s, .715 + .285 * s, .072 - .072 * s),
    ...row(.213 - .213 * s, .715 - .715 * s, .072 + .928 * s),
    0,
    0,
    0,
    1,
    0,
  ]);
}

/// A CSS `filter: saturate(s) brightness(b)` (and an `opacity`) on a group.
void filtered(
  Canvas canvas,
  void Function() draw, {
  double? sat,
  double bright = 1,
  double opacity = 1,
}) {
  if (sat == null && bright == 1 && opacity >= 1) {
    draw();
    return;
  }
  final p = Paint()..color = Color.fromRGBO(0, 0, 0, clamp01(opacity));
  if (sat != null || bright != 1) p.colorFilter = satBright(sat ?? 1, bright);
  canvas.saveLayer(null, p);
  draw();
  canvas.restore();
}

/// The current canvas scale.
double canvasScale(Canvas canvas) {
  final m = canvas.getTransform();
  return math.sqrt(m[0] * m[0] + m[1] * m[1]);
}

/// `filter="url(#blur)"` (feGaussianBlur stdDeviation [sigma] in user units) on a group: a blurred
/// layer (layer image filters are mapped through the canvas transform, so sigma stays in user units).
void blurred(
  Canvas canvas,
  double sigma,
  void Function() draw, {
  double opacity = 1,
}) {
  final s = sigma;
  canvas.saveLayer(
    null,
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, clamp01(opacity))
      ..imageFilter = ui.ImageFilter.blur(
        sigmaX: s,
        sigmaY: s,
        tileMode: TileMode.decal,
      ),
  );
  draw();
  canvas.restore();
}

/// A shape's blur (feGaussianBlur on one shape): a mask filter, sigma in user units.
MaskFilter blurM(double sigma) => MaskFilter.blur(BlurStyle.normal, sigma);

/// CSS `filter: drop-shadow(dx dy r color)` on a group: the group's silhouette in [color] blurred by
/// σ = r / 2 under it, then the group. (feDropShadow: pass σ = stdDeviation via [sigma].)
void dropShadow(
  Canvas canvas,
  void Function() draw, {
  required Color color,
  double dx = 0,
  double dy = 0,
  double? r,
  double? sigma,
}) {
  final sg = sigma ?? (r ?? 0) / 2;
  const sc = 1.0;
  canvas.saveLayer(null, Paint());
  // the shadow: the silhouette tinted, offset, blurred
  canvas.saveLayer(
    null,
    Paint()
      ..colorFilter = ColorFilter.mode(
        color.withValues(alpha: 1),
        BlendMode.srcIn,
      )
      ..color = Color.fromRGBO(0, 0, 0, color.a)
      ..imageFilter = ui.ImageFilter.compose(
        outer: ui.ImageFilter.blur(
          sigmaX: sg,
          sigmaY: sg,
          tileMode: TileMode.decal,
        ),
        inner: ui.ImageFilter.matrix(
          (Matrix4Ish.translation(dx * sc, dy * sc)),
        ),
      ),
  );
  draw();
  canvas.restore();
  draw();
  canvas.restore();
}

/// A tiny 4×4 translation matrix (column major) for [ui.ImageFilter.matrix].
abstract final class Matrix4Ish {
  static Float64List translation(double x, double y) => Float64List.fromList([
    1, 0, 0, 0, //
    0, 1, 0, 0, //
    0, 0, 1, 0, //
    x, y, 0, 1, //
  ]);
}

// ---- WAAPI ------------------------------------------------------------------------------------

/// A WAAPI keyframe list read at progress [e] (0..1 of the run): the run's easing ([ease],
/// `EASE` by default) maps e once, then the values are linear between keyframes at their
/// [offsets] (as `animate(frames, { easing })` does). Each value is a list of numbers.
List<double> waapi(
  double e,
  List<double> offsets,
  List<List<double>> values, {
  Curve? ease = kEase,
}) {
  final x = ease == null ? clamp01(e) : ease.transform(clamp01(e));
  for (var i = 1; i < offsets.length; i++) {
    if (x <= offsets[i] || i == offsets.length - 1) {
      final a = offsets[i - 1], b = offsets[i];
      final k = b == a ? 1.0 : clamp01((x - a) / (b - a));
      return [
        for (var j = 0; j < values[i].length; j++)
          values[i - 1][j] + (values[i][j] - values[i - 1][j]) * k,
      ];
    }
  }
  return values.last;
}

/// One jolt's progress: the hero's error progress [err] (over the hero's [errorMs]) mapped onto
/// a [ms] long animation that starts with it (1 once it is over).
double runOf(double err, int errorMs, int ms) => clamp01(err * errorMs / ms);

// ---- Text -------------------------------------------------------------------------------------

/// An SVG `<text>`: Inter (var(--au-text)) at [size] / [weight], baseline at [y], anchored at
/// [x] (`start`, `middle`, `end`), letter-spacing [ls] in user units.
void svgText(
  Canvas canvas,
  String text,
  double x,
  double y, {
  required double size,
  double weight = 400,
  required Color color,
  String anchor = 'start',
  double ls = 0,
  TextStyle? style,
}) {
  final st =
      style ??
      AuFonts.text(
        size: size,
        weight: weight,
        color: color,
        ls: ls == 0 ? 0 : ls / size,
      );
  final tp = TextPainter(
    text: TextSpan(text: text, style: st),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  // letter-spacing adds after every glyph: an anchored run is measured without the last one
  final w = tp.width - (ls == 0 ? 0 : ls);
  final dx = anchor == 'middle'
      ? w / 2
      : anchor == 'end'
      ? w
      : 0;
  tp.paint(canvas, Offset(x - dx, y - base));
  tp.dispose();
}

// ---- The pills --------------------------------------------------------------------------------

/// `pill` + `fitPill`: the success pill (a check + word) or the error pill (a word), centred on the
/// origin (the caller has translated to the pill's `translate(150 y)`), sized to the word.
void drawPill(Canvas canvas, String word, Color fill, {required bool check}) {
  final w = jsRound(word.length * 7.8 + (check ? 52 : 32)).toDouble();
  final on = onOf(fill);
  canvas.drawRRect(rrect(-w / 2, -16, w, 32, 16), fillP(fill));
  if (check) {
    canvas.save();
    canvas.translate(-w / 2 + 15, 0);
    canvas.drawPath(
      svgPath('M0 0l6 6 11-12'),
      strokeP(on, 3.6, cap: StrokeCap.round, join: StrokeJoin.round),
    );
    canvas.restore();
  }
  svgText(
    canvas,
    word,
    check ? 11 : 0,
    5,
    size: 14,
    weight: 700,
    color: on,
    anchor: 'middle',
  );
}

/// A pill group at `translate(x y)` with opacity [o], its inner group moved [dy] and scaled [s].
void pillAt(
  Canvas canvas,
  double x,
  double y,
  String word,
  Color fill, {
  required bool check,
  double o = 1,
  double dy = 0,
  double s = 1,
}) {
  if (o <= 0) return;
  canvas.save();
  canvas.translate(x, y);
  layer(canvas, o, () {
    canvas.translate(0, dy);
    canvas.scale(s);
    drawPill(canvas, word, fill, check: check);
  });
  canvas.restore();
}

/// The tag pill popping in at done [d] (round 2's `popPill`: opacity min(1, 1.6 d), inner
/// `translate(0 (1 − back d) × 8) scale(.8 + .2 back d)`).
void popPill(
  Canvas canvas,
  double x,
  double y,
  String word,
  Color fill,
  double d, {
  bool check = true,
  double? opacity,
}) {
  final b = back(d);
  pillAt(
    canvas,
    x,
    y,
    word,
    fill,
    check: check,
    o: opacity ?? math.min(1, d * 1.6),
    dy: (1 - b) * 8,
    s: .8 + .2 * b,
  );
}

/// The kept error pill (`err` group, opacity 1 while [bad]) with its one-off drop-in:
/// `translateY(-8px) scale(.8)`, opacity 0 → none over 260 ms `EASE`, on an error that is not offline.
/// [e] is that animation's progress (1 when over, or for stills).
void errPill(
  Canvas canvas,
  double x,
  double y,
  String bad,
  AuColors c, {
  double e = 1,
  Map<String, String>? words,
}) {
  final word = (words ?? const {})[bad] ?? kWord[bad] ?? 'Not quite';
  final fill = bad == 'offline' ? c.muted : c.error;
  final k = bad == 'offline' ? 1.0 : kEase.transform(clamp01(e));
  pillAt(
    canvas,
    x,
    y,
    word,
    fill,
    check: false,
    o: k,
    dy: -8 * (1 - k),
    s: .8 + .2 * k,
  );
}
