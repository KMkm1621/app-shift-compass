import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/finance-2.js `finance-candles`: a frosted glass chart card with
/// candlesticks under a dashed target. Each step of the form adds two candles;
/// sending, a hollow candle grows toward the line; when you are in a trend line
/// draws through the closes, breaks the target with a glowing point and a flag
/// plants ("New high"). An error drops the last candle red.
class FinanceCandlesHero extends AuVectorHero {
  const FinanceCandlesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static double _y(double v) => 176 - (166 - v) * 1.25;
  static final List<(double, double)> _cl = [
    for (final (o, c) in const [
      (160.0, 150.0), (150.0, 140.0), (140.0, 146.0), (146.0, 128.0), //
      (128.0, 120.0), (120.0, 126.0), (126.0, 108.0), (108.0, 96.0),
    ])
      (_y(o), _y(c)),
  ];
  static const _hi = <double>[-6.0, -4, -3, -7, -3, -4, -5, -4];
  static const _lo = <double>[4.0, 5, 7, 3, 5, 6, 3, 4];
  static double _x(int i) => 68.0 + i * 22;
  static const double _goal = 74;
  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  static final String _line =
      'M${[for (var i = 0; i < 8; i++) '${_fmt(_x(i))} ${_fmt(_cl[i].$2)}', '${_fmt(_x(8))} 58'].join('L')}';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    sceneRig(
      canvas,
      f,
      ok: 'New high',
      y: 24,
      errorMs: errorMs,
      scene: (q, t, bad) => _scene(canvas, f, q, t, bad),
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, double q, double t, String? bad) {
    final C = f.colors, P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    const red = Color(0xFFE5484D);
    final n = 2 + 6 * math.min(q, .85) / .85, s = sp(q, .95, 1);
    const card = Rect.fromLTWH(46, 44, 208, 142);
    final cardR = RRect.fromRectAndRadius(card, const Radius.circular(14));

    canvas.drawOval(ell(150, 206, 100, 7), fillP(black, .28));
    canvas.drawRRect(rrect(50, 50, 208, 142, 14), fillP(black, .22));
    canvas.drawRRect(cardR, fillP(mix(P, .1, hx('#1b2630'))));
    canvas.drawRRect(
      cardR,
      shaderP(
        lin(card, 0, 0, 0, 1, const [
          (0, Color(0x29FFFFFF)),
          (1, Color(0x0DFFFFFF)),
        ]),
      ),
    );
    canvas.save();
    canvas.clipRRect(cardR);
    for (final y in const [104.0, 132.0, 160.0]) {
      canvas.drawLine(Offset(58, y), Offset(242, y), strokeP(white, 1, a: .08));
    }
    canvas.drawPath(
      svgDash(
        Path()
          ..moveTo(58, _goal)
          ..lineTo(242, _goal),
        const [4, 4],
      ),
      strokeP(P, 1.4, a: .7),
    );
    final d = bad != null ? 0.0 : eo(s);
    if (d > 0) {
      final ad =
          '$_line'
          'L${_fmt(_x(8))} 186L${_fmt(_x(0))} 186Z';
      canvas.drawPath(
        svgPath(ad),
        shaderP(
          lin(svgBox(ad), 0, 0, 0, 1, [(0, so(P, .35)), (1, so(P, 0))]),
          d * .9,
        ),
      );
    }
    for (var i = 0; i < 8; i++) {
      final k = eo(sp(n, i - .999, i.toDouble()));
      if (k <= 0) continue;
      final (o, cl) = _cl[i];
      final up = cl < o, top = math.min(o, cl);
      final h = math.max(3.0, (o - cl).abs()), col = up ? P : red;
      final base = math.max(o, cl);
      canvas.save();
      scaleAbout(canvas, 1, k, 0, base);
      canvas.drawLine(
        Offset(_x(i), top + _hi[i]),
        Offset(_x(i), top + h + _lo[i]),
        strokeP(col, 1.6),
      );
      canvas.drawRRect(rrect(_x(i) - 7, top, 14, h, 2), fillP(col));
      canvas.drawRRect(
        rrect(_x(i) - 4.5, top + 1.5, 2.5, math.max(1, h - 3), 1),
        fillP(white, .35),
      );
      canvas.restore();
    }
    // the hollow candle growing toward the line while it sends
    final g = bad != null ? 0.0 : sp(q, .86, .92) * (1 - s);
    if (g > 0) {
      final top = (lerp(_cl[7].$2, _goal + 4, g) * 100).round() / 100;
      final hh = ((_cl[7].$2 - top + 2) * 100).round() / 100;
      final no = .6 + (t != 0 ? math.sin(t * 6) * .3 : 0);
      canvas.drawPath(
        svgDash(_rectPath(_x(8) - 6, top, 12, hh, 2), const [3, 2]),
        strokeP(P, 1.6, a: no),
      );
    }
    if (d > 0) {
      canvas.drawPath(
        svgDashStart(svgPath(_line), d),
        strokeP(white, 2.6, cap: StrokeCap.round, join: StrokeJoin.round),
      );
    }
    canvas.restore();
    canvas.drawRRect(cardR, strokeP(white, 1, a: .22));
    canvas.drawLine(
      const Offset(60, 45),
      const Offset(240, 45),
      strokeP(white, 1, cap: StrokeCap.round, a: .4),
    );
    final pk = sp(s, .8, 1);
    if (pk > 0) {
      final r = Rect.fromCircle(center: Offset(_x(8), 58), radius: 16);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(P, .9)), (1, so(P, 0))]),
          pk * (t != 0 ? .75 + math.sin(t * 3) * .25 : 1),
        ),
      );
      canvas.drawCircle(Offset(_x(8), 58), 4, fillP(white, pk));
    }
    final fa = sp(s, .7, .8);
    if (fa > 0) {
      canvas.save();
      canvas.translate(_x(8), _goal);
      canvas.scale(1, back(sp(s, .7, 1)));
      group(canvas, opacity: fa, () {
        canvas.drawLine(
          Offset.zero,
          const Offset(0, -34),
          strokeP(hx('#e9eef3'), 1.8),
        );
        canvas.drawPath(svgPath('M0 -34H18L14 -28L18 -22H0Z'), fillP(P));
      });
      canvas.restore();
    }
    if (bad != null) {
      canvas.save();
      if (erring(f)) {
        canvas.translate(0, kf(f.err, const [(0, -14), (.6, 4), (1, 0)]));
      }
      final c7 = _cl[7].$2;
      canvas.drawLine(
        Offset(_x(8), c7 - 4),
        Offset(_x(8), c7 + 40),
        strokeP(red, 1.6),
      );
      canvas.drawRRect(rrect(_x(8) - 7, c7, 14, 34, 2), fillP(red));
      canvas.restore();
    }
  }

  /// SVG's `<rect rx>` outline: starts at (x + rx, y), clockwise.
  static Path _rectPath(double x, double y, double w, double h, double r) {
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
