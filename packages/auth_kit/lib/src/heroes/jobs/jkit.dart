// The jobs scenes' own helpers on top of auto/kit.dart: round 2's `face()` portrait and its
// SKIN / HAIR tables, `paperInk`, `wire()`'s offline look + tags, round 1's pills (tag opacity =
// done, the error pill's own drop-in), SVG rect / circle outlines (for dashes), chained
// feDropShadows, and `toLocaleString('en-US')` for whole numbers.
import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

const kSkin = [
  Color(0xFFF1C7A5),
  Color(0xFFC98B62),
  Color(0xFF8D5A3B),
  Color(0xFFE5B38F),
  Color(0xFF5E3B26),
  Color(0xFFF6D7BD),
];
const kHair = [
  Color(0xFF2B1D14),
  Color(0xFF5A3A22),
  Color(0xFF141414),
  Color(0xFFA86B3C),
  Color(0xFF1D1410),
  Color(0xFFD9B27A),
];

/// `paperInk(C)`: the ink if it is dark, else #23242b.
Color paperInk(AuColors c) =>
    lumOf(c.ink) < .3 ? c.ink : const Color(0xFF23242B);

/// Whether the frame is a still (t = 0: stills and Reduce Motion).
bool isStill(AuHeroFrame f) => f.t == 0;

/// `n.toLocaleString('en-US')` for a whole number.
String enUs(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

/// An SVG `<rect>` outline as SVG draws it (starts at (x + rx, y), clockwise), for dashes.
Path rectOutline(double x, double y, double w, double h, double rx) {
  final r = math.min(rx, math.min(w, h) / 2);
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

/// A rect with rx that SVG draws (nothing when the width or height is 0).
void drawRect(
  Canvas canvas,
  double x,
  double y,
  double w,
  double h,
  double rx,
  Paint p,
) {
  if (w <= 0 || h <= 0) return;
  canvas.drawRRect(rrect(x, y, w, h, rx), p);
}

/// Chained `<feDropShadow>`s on a group ([shadows]: (dy, sigma, colour) in filter order, each
/// applied to the previous result as SVG chains them).
void dropShadows(
  Canvas canvas,
  List<(double, double, Color)> shadows,
  void Function() draw,
) {
  void Function() g = draw;
  for (final (dy, s, col) in shadows) {
    final inner = g;
    g = () => dropShadow(canvas, inner, color: col, dy: dy, sigma: s);
  }
  g();
}

/// Round 1's tag pill: opacity = done (not round 2's 1.6×), the same pop.
void tagPill1(Canvas canvas, double y, String word, Color fill, double d) =>
    popPill(canvas, 150, y, word, fill, d, opacity: d);

/// The kept error pill with its 260 ms drop-in from `translate(dx dy) scale(.8)`.
void errPill1(
  Canvas canvas,
  double y,
  String bad,
  AuColors c, {
  double e = 1,
  double dx = 0,
  double dy = -8,
}) {
  final word = kWord[bad] ?? 'Not quite';
  final fill = bad == 'offline' ? c.muted : c.error;
  final k = bad == 'offline' ? 1.0 : kEase.transform(clamp01(e));
  canvas.save();
  canvas.translate(dx * (1 - k), 0);
  pillAt(
    canvas,
    150,
    y,
    word,
    fill,
    check: false,
    o: k,
    dy: dy * (1 - k),
    s: .8 + .2 * k,
  );
  canvas.restore();
}

/// Round 2's `wire()`: the scene (`.P-all`, greyed offline: saturate(.12) brightness(.92),
/// opacity .82), the tag (popPill at sp(q, .93, 1), 0 on an error) and the error pill.
void wire2(
  Canvas canvas,
  AuHeroFrame f,
  int errorMs,
  double tagY,
  String ok,
  void Function() scene,
) {
  final bad = f.state, off = bad == 'offline';
  filtered(
    canvas,
    scene,
    sat: off ? .12 : null,
    bright: off ? .92 : 1,
    opacity: off ? .82 : 1,
  );
  popPill(
    canvas,
    150,
    tagY,
    ok,
    f.colors.ok,
    bad != null ? 0 : sp(f.q, .93, 1),
  );
  if (bad != null) {
    final e = f.errKind != null && f.errKind != 'offline'
        ? runOf(f.err, errorMs, 260)
        : 1.0;
    errPill(canvas, 150, tagY, bad, f.colors, e: e);
  }
}

/// The progress of a jolt of [ms] that the error answer started, or null when none runs.
double? joltOf(AuHeroFrame f, int errorMs, int ms) {
  if (f.errKind == null || f.errKind == 'offline' || f.err >= 1) return null;
  final e = runOf(f.err, errorMs, ms);
  return e >= 1 ? null : e;
}

/// Round 2's `face(u, k, r, shirt, bg)`: a head-and-shoulders portrait in a circle, at the origin.
void face(Canvas canvas, int k, double r, Color shirt, Color bg) {
  canvas.drawCircle(Offset.zero, r, fillP(bg));
  canvas.save();
  canvas.clipPath(
    Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r)),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-r * .95, r)
      ..cubicTo(-r * .9, r * .3, -r * .5, r * .2, 0, r * .2)
      ..cubicTo(r * .5, r * .2, r * .9, r * .3, r * .95, r)
      ..close(),
    fillP(shirt),
  );
  canvas.drawPath(
    Path()
      ..moveTo(-r * .18, r * .2)
      ..lineTo(0, r * .42)
      ..lineTo(r * .18, r * .2),
    fillP(op(kWhite, .85)),
  );
  final skin = kSkin[k % 6];
  canvas.drawRect(
    Rect.fromLTWH(-r * .14, -r * .05, r * .28, r * .3),
    fillP(skin),
  );
  canvas.drawOval(ell(0, -r * .28, r * .36, r * .42), fillP(skin));
  canvas.drawPath(
    Path()
      ..moveTo(-r * .38, -r * .26)
      ..cubicTo(-r * .44, -r * .8, r * .44, -r * .82, r * .38, -r * .28)
      ..cubicTo(r * .3, -r * .52, -r * .2, -r * .56, -r * .38, -r * .26)
      ..close(),
    fillP(kHair[k % 6]),
  );
  canvas.drawOval(
    ell(-r * .12, -r * .5, r * .14, r * .06),
    fillP(op(kWhite, .25)),
  );
  canvas.restore();
  canvas.drawCircle(Offset.zero, r, strokeP(kWhite, math.max(1.4, r * .1)));
}

/// A static SVG path drawn with a paint.
void dp(Canvas canvas, String d, Paint p) => canvas.drawPath(svgPath(d), p);

/// `<linearGradient x1="0" y1="0" x2="1" y2="0">` over [b].
Shader svgLinearH(Rect b, List<Color> colors, List<double> stops) =>
    svgLinear(b, Offset.zero, const Offset(1, 0), colors, stops);

/// `<linearGradient x1="0" y1="0" x2="0" y2="1">` over [b].
Shader svgLinearV(Rect b, List<Color> colors, List<double> stops) =>
    svgLinear(b, Offset.zero, const Offset(0, 1), colors, stops);

/// `<linearGradient x1="0" y1="0" x2="1" y2="1">` over [b] (skewed on a non-square box, as SVG).
Shader svgLinearD(Rect b, List<Color> colors, List<double> stops) =>
    bbLinear(b, 0, 0, 1, 1, colors, stops);
