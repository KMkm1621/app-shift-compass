import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// The round-1 weather scenes' error answer: the whole drawing shakes (svg.animate translateX
/// 0 −6 5 −3 1 0 over 420 ms).
double weatherShake(AuHeroFrame f) {
  if (f.state == null || f.state == 'offline' || f.err >= 1) return 0;
  return kf(kEase.transform(f.err), const [0, -6, 5, -3, 1, 0]);
}

/// heroes/motifs/weather.js `weather-radar`: a radar scope over a coastline, the sweep turning in the
/// brand's light. As the form fills, rain cells bloom one by one; sending, the sweep slows and holds;
/// when you are in your location pin drops at the centre and pings. An error: the sweep stops, the cells
/// go grey and the pin turns red. Offline: grey.
class WeatherRadarHero extends AuVectorHero {
  const WeatherRadarHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _x = 150, _y = 120, _r = 86;
  static const _cells = [
    (112.0, 92.0, 1.0),
    (188.0, 100.0, .85),
    (124.0, 160.0, .9),
    (196.0, 156.0, .7),
    (160.0, 68.0, .75),
  ];
  static const _at = [.28, .42, .56, .7, .82];

  static String _wedge(double a0, double a1) {
    double r(double a) => a * math.pi / 180;
    String g(double v) => v.toStringAsFixed(2);
    return 'M$_x ${_y}L${g(_x + _r * math.cos(r(a0)))} ${g(_y + _r * math.sin(r(a0)))}A$_r $_r 0 0 1 ${g(_x + _r * math.cos(r(a1)))} ${g(_y + _r * math.sin(r(a1)))}Z';
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    // the sweep turns (120°/s from 300°); it slows and holds while sending, and stops dead on an error
    final speed = bad != null
        ? 0.0
        : 1 - .85 * sp(q, .86, .9) * (1 - sp(q, .95, 1));
    final ang = (300 + t * 120 * speed) % 360;
    canvas.save();
    canvas.translate(weatherShake(f), 0);
    filtered(canvas, dimFilter(bad), () {
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(_x - 80 - 48, 206 - 4.8, 160 * 1.6, 16 * 1.6),
      );
      canvas.drawOval(
        ell(_x, 214, 80, 8),
        fillP(al(kBlack, .22))..maskFilter = blurF(6),
      );
      canvas.restore();
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(
          _x - 96 - 57.6,
          _y + 4 - 96 - 57.6,
          192 * 1.6,
          192 * 1.6,
        ),
      );
      canvas.drawCircle(
        const Offset(_x, _y + 4),
        96,
        fillP(al(kBlack, .25))..maskFilter = blurF(6),
      );
      canvas.restore();
      final rim = ell(_x, _y, 95, 95);
      canvas.drawOval(
        rim,
        Paint()
          ..shader = boxLinear(
            rim,
            Offset.zero,
            const Offset(1, 1),
            const [Color(0xFFF1F4F7), Color(0xFFB7BFC9), Color(0xFF6C7480)],
            const [0, .5, 1],
          ),
      );
      canvas.drawCircle(
        const Offset(_x, _y),
        90,
        fillP(const Color(0xFF1A2128)),
      );
      final scope = ell(_x, _y, _r, _r);
      canvas.drawOval(
        scope,
        Paint()
          ..shader = boxRadial(scope, const Offset(.45, .4), .65, const [
            Color(0xFF14425C),
            Color(0xFF05121C),
          ]),
      );
      canvas.save();
      canvas.clipPath(Path()..addOval(scope));
      final coast = svgPath(
        'M58 52C86 64 96 92 118 102C138 112 140 140 128 160C118 178 130 196 150 214H40V40Z',
      );
      canvas.drawPath(coast, fillP(const Color(0xFF0E4A5E)));
      canvas.drawPath(coast, strokeP(al(const Color(0xFF67D8EA), .4), 1));
      canvas.drawPath(
        svgPath('M60 120C76 118 88 130 100 128S118 112 120 104'),
        strokeP(al(const Color(0xFF67D8EA), .35), 1.2),
      );
      canvas.drawPath(
        svgPath('M206 64C214 72 226 70 236 78'),
        strokeP(al(const Color(0xFF67D8EA), .25), 1),
      );
      // the rain cells (one blurred group; an error drains their colour)
      final cb = const Rect.fromLTRB(92, 55, 216, 173);
      canvas.saveLayer(
        Rect.fromLTWH(
          cb.left - cb.width * .5,
          cb.top - cb.height * .5,
          cb.width * 2,
          cb.height * 2,
        ),
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: 2.2,
            sigmaY: 2.2,
            tileMode: TileMode.decal,
          )
          ..colorFilter = hurt ? cssFilter(const [('saturate', 0)]) : null,
      );
      for (var i = 0; i < 5; i++) {
        final (x, y, s0) = _cells[i];
        final e = sp(q, _at[i] - .07, _at[i]), s = s0 * back(e);
        final dx = still || hurt ? 0.0 : math.sin(t * .3 + i) * 3;
        final o = math.min(1.0, e * 2);
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(double.parse((x + dx).toStringAsFixed(1)), y);
        canvas.scale(double.parse(math.max(.001, s).toStringAsFixed(3)));
        group(canvas, o, () {
          canvas.drawOval(
            ell(0, 0, 20, 13),
            fillP(al(const Color(0xFF22C55E), .55)),
          );
          canvas.drawOval(
            ell(2, -1, 11, 7.5),
            fillP(al(const Color(0xFFFACC15), .85)),
          );
          canvas.drawOval(ell(3, -1, 4.5, 3.2), fillP(const Color(0xFFF97316)));
        });
        canvas.restore();
      }
      canvas.restore();
      final rg = strokeP(al(const Color(0xFF7FE3D4), .2), 1);
      canvas.drawCircle(const Offset(_x, _y), 29, rg);
      canvas.drawCircle(const Offset(_x, _y), 58, rg);
      canvas.drawPath(
        svgPath('M${_x - _r} ${_y}H${_x + _r}M$_x ${_y - _r}V${_y + _r}'),
        rg,
      );
      // the sweep
      canvas.save();
      canvas.translate(_x, _y);
      canvas.rotate(double.parse(ang.toStringAsFixed(1)) * math.pi / 180);
      canvas.translate(-_x, -_y);
      group(canvas, hurt ? .35 : 1, () {
        for (var i = 0; i < 5; i++) {
          canvas.drawPath(
            svgPath(_wedge(-12.0 * (i + 1), -12.0 * i)),
            fillP(al(C.hl, double.parse((.3 - i * .06).toStringAsFixed(2)))),
          );
        }
        canvas.drawLine(
          const Offset(_x, _y),
          const Offset(_x + _r, _y),
          roundP(C.hl, 2),
        );
      });
      canvas.restore();
      canvas.save();
      canvas.translate(118, 70);
      canvas.rotate(-24 * math.pi / 180);
      canvas.drawOval(ell(0, 0, 70, 34), fillP(al(kWhite, .07)));
      canvas.restore();
      canvas.restore();
      canvas.drawCircle(const Offset(_x, _y), _r, strokeP(al(kBlack, .5), 2));
      // the pin, its halo and its ping when you are in
      final done = sp(q, .95, 1), drop = back(done);
      final pf = still ? .5 : (t * .7) % 1;
      final po = double.parse((done * .8 * (1 - pf)).toStringAsFixed(3));
      if (po > 0) {
        canvas.drawCircle(
          const Offset(_x, _y),
          double.parse((8 + 50 * pf).toStringAsFixed(1)),
          strokeP(al(C.hl, po), 2),
        );
      }
      if (done > 0) {
        final h = ell(_x, _y, 26, 26);
        canvas.drawOval(
          h,
          Paint()
            ..shader = boxRadial(h, const Offset(.5, .5), .5, [
              al(C.hl, .9 * done * .8),
              al(C.hl, 0),
            ]),
        );
        canvas.save();
        canvas.translate(
          0,
          double.parse((-18 * (1 - drop)).toStringAsFixed(2)),
        );
        group(canvas, math.min(1, done * 2), () {
          final pin = svgPath(
            'M$_x ${_y}c-7-9-11-14-11-19a11 11 0 0 1 22 0c0 5-4 10-11 19z',
          );
          canvas.drawPath(pin, fillP(hurt ? C.error : C.hl));
          canvas.drawPath(pin, strokeP(const Color(0xFF05121C), 1.6));
          canvas.drawCircle(
            const Offset(_x, _y - 19),
            4,
            fillP(const Color(0xFF05121C)),
          );
        });
        canvas.restore();
      }
      canvas.drawCircle(
        const Offset(_x, _y),
        2.6,
        fillP(al(const Color(0xFF7FE3D4), .8)),
      );
      okTag1(canvas, f, 'Live now', 150, 12, done);
      errTag1(canvas, f, 150, 12, pop: popOf(f, errorMs));
    });
    canvas.restore();
  }
}
