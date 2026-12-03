import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// heroes/aurora.js: a living mesh of soft light from the app's colour — five blobs on seeded
/// paths (seed 11), drawn on a 130 × 282 canvas that fills the screen, screen-blended on a near
/// black of the brand hue (deep) or multiplied on a near white (light).
/// Clock q (0..1) quickens the flow; bloom (q > .9) makes it larger and brighter; an error flushes
/// it red for an instant (`warm`, decays) and keeps a red cast until you type (`hold`); offline
/// greys and slows it (`grey`).
class AuroraField {
  AuroraField(String hex, {required this.deep}) {
    h = _hue(hex);
    final tints = deep
        ? [
            (h, .95, .55),
            (h + 40, .95, .55),
            (h - 40, .9, .5),
            (h + 70, .8, .45),
            (h + 10, .9, .62),
          ]
        : [
            (h, .9, .78),
            (h + 38, .85, .82),
            (h - 34, .8, .84),
            (h + 150, .55, .9),
            (h + 10, .7, .88),
          ];
    var seed = 11;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    blobs = [
      for (final t in tints)
        (
          t: t,
          cx: .2 + rnd() * .6,
          cy: .12 + rnd() * .7,
          ax: .18 + rnd() * .2,
          ay: .1 + rnd() * .16,
          sp: .6 + rnd() * .8,
          ph: rnd() * 6.28,
          r: .42 + rnd() * .22,
        ),
    ];
  }

  final bool deep;
  late final double h;
  late final List<
    ({
      (double, double, double) t,
      double cx,
      double cy,
      double ax,
      double ay,
      double sp,
      double ph,
      double r,
    })
  >
  blobs;

  static const double w = 130, hh = 282;

  static double _hue(String hex) {
    final n = int.parse(hex.replaceFirst('#', ''), radix: 16);
    final r = (n >> 16 & 255) / 255,
        g = (n >> 8 & 255) / 255,
        b = (n & 255) / 255;
    final mx = math.max(r, math.max(g, b)), mn = math.min(r, math.min(g, b));
    if (mx == mn) return 0;
    final d = mx - mn;
    final hh = mx == r
        ? (g - b) / d + (g < b ? 6 : 0)
        : mx == g
        ? (b - r) / d + 2
        : (r - g) / d + 4;
    return hh * 60;
  }

  static Color _hsl(double h, double s, double l, [double a = 1]) =>
      HSLColor.fromAHSL(
        a,
        ((h % 360) + 360) % 360,
        s.clamp(0, 1),
        l.clamp(0, 1),
      ).toColor();

  /// Paints the field over [size] (the canvas is stretched to it, as the HTML's is).
  void paint(
    Canvas canvas,
    Size size, {
    required double q,
    required double t,
    double warm = 0,
    double hold = 0,
    double grey = 0,
  }) {
    canvas.save();
    canvas.scale(size.width / w, size.height / hh);
    const rect = Rect.fromLTWH(0, 0, w, hh);
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(
      rect,
      Paint()..color = deep ? _hsl(h, .55, .07) : _hsl(h, .6, .97),
    );
    final bloom = math.max(0.0, (q - .9) * 10);
    for (final b in blobs) {
      final x = (b.cx + math.cos(t * b.sp + b.ph) * b.ax) * w,
          y = (b.cy + math.sin(t * b.sp * .8 + b.ph) * b.ay) * hh;
      final r = b.r * w * (1.25 + bloom * .6) * (1 - .3 * hold - .25 * warm);
      if (r <= 0) continue;
      final (h0, s0, l) = b.t;
      final wv = math.max(warm, hold);
      final hh0 = h0 + wv * (360 * (h0 / 360).round() + 2 - h0) * .75;
      final s = s0 * (1 - .8 * grey);
      final c0 = _hsl(
        hh0,
        s,
        l - bloom * .06 - grey * (deep ? .2 : 0) - hold * (deep ? .12 : 0),
      );
      final c1 = _hsl(hh0, s, deep ? .1 : .98, 0);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..blendMode = deep ? BlendMode.screen : BlendMode.multiply
          ..shader = ui.Gradient.radial(Offset(x, y), r, [c0, c1]),
      );
    }
    canvas.restore();
    canvas.restore();
  }
}
