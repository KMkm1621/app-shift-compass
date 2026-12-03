// Shared bits of the dating scenes (heroes/motifs/dating.js, dating-2.js) on top of auto/kit.dart:
// round 2's `person()` and `heart()`, the CSS-pixel jolt of a root <svg>, and a few paint shortcuts.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// A shader paint at opacity [o] (the paint's alpha modulates the shader).
Paint shaderP(ui.Gradient g, [double o = 1]) => Paint()
  ..shader = g
  ..color = Color.fromRGBO(0, 0, 0, o.clamp(0.0, 1.0));

/// `radialGradient cx=.5 cy=.5 r=.5` from [c] at [o0] to transparent, over an ellipse.
Paint softEll(Rect r, Color c, double o0, [double o = 1]) =>
    shaderP(bbRadial(r, .5, .5, .5, [op(c, o0), op(c, 0)], const [0, 1]), o);

/// A CSS-pixel offset (WAAPI on the root `svg`) in viewBox units of the current canvas.
double cssPx(Canvas canvas, double px) {
  final s = canvasScale(canvas);
  return s == 0 ? px : px / s;
}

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

/// dating-2.js `person(k, shirt, s)`: a head-and-shoulders portrait, long hair on odd k.
void drawPerson(Canvas canvas, int k, Color shirt, [double s = 1]) {
  canvas.save();
  canvas.scale(s);
  final skin = kSkin[k % 6], hair = kHair[k % 6];
  if (k.isOdd) {
    canvas.drawPath(
      svgPath('M-30 30Q-34 -30 0 -38Q34 -30 30 30Z'),
      fillP(hair),
    );
  }
  canvas.drawPath(
    svgPath('M-46 80C-46 40 -26 30 0 30C26 30 46 40 46 80Z'),
    fillP(shirt),
  );
  canvas.drawRect(const Rect.fromLTWH(-8, 10, 16, 24), fillP(skin));
  canvas.drawOval(ell(0, -4, 20, 24), fillP(skin));
  canvas.drawPath(
    svgPath('M-21 -6C-24 -36 24 -36 21 -6C18 -20 -10 -24 -21 -6Z'),
    fillP(hair),
  );
  canvas.drawPath(
    svgPath('M-8 -2h3M5 -2h3'),
    strokeP(const Color(0xFF2B1D14), 2.4, cap: StrokeCap.round),
  );
  canvas.drawPath(
    svgPath('M-6 10Q0 15 6 10'),
    strokeP(const Color(0xFF9C4A3A), 2, cap: StrokeCap.round),
  );
  final blush = fillP(op(const Color(0xFFFF8A8A), .3));
  canvas.drawOval(ell(-12, 5, 4, 2.4), blush);
  canvas.drawOval(ell(12, 5, 4, 2.4), blush);
  canvas.restore();
}

/// dating-2.js `heart(s)`: `M0 8sC-14s -1s -10s -14s 0 -6sC10s -14s 14s -1s 0 8sZ`.
Path heartPath(double s) => Path()
  ..moveTo(0, 8 * s)
  ..cubicTo(-14 * s, -1 * s, -10 * s, -14 * s, 0, -6 * s)
  ..cubicTo(10 * s, -14 * s, 14 * s, -1 * s, 0, 8 * s)
  ..close();

/// A point at fraction [k] of [p]'s length (SVG getPointAtLength(k × getTotalLength())).
Offset pointAt(Path p, double k) {
  final ms = p.computeMetrics().toList();
  final total = ms.fold(0.0, (a, m) => a + m.length);
  var left = math.max(0.0, math.min(1.0, k)) * total;
  for (final m in ms) {
    if (left <= m.length) {
      return m.getTangentForOffset(left)?.position ?? Offset.zero;
    }
    left -= m.length;
  }
  final last = ms.last;
  return last.getTangentForOffset(last.length)?.position ?? Offset.zero;
}
