import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/weather-2.js `weather-windsock`: a striped sock on a mast, a beacon on top and six
/// lamps on the mast's box. As you type your number the wind rises and the sock fills until it flies
/// straight; each digit of the code lights a lamp; when you are in the beacon comes on and one ring of
/// signal goes out. An error: the wind drops, the sock hangs and the lamps go red. Offline: grey.
class WeatherWindsockHero extends AuVectorHero {
  const WeatherWindsockHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _mx = 66, _top = 46;
  static const _ns = 5;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final red = bad != null && bad != 'offline';
    final or = mx(C.hl, 35, const Color(0xFFFF6B1A));
    var w = q <= .46 ? sp(q, .02, .45) : 1.0;
    if (red) w = .08;
    final flutter = still ? 0.0 : math.sin(t * 9) * .05 * w;
    final on = bad != null ? 0.0 : sp(q, .95, 1);
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .97)])
          : null,
      () {
        canvas.drawOval(ell(150, 206, 110, 8), fillP(al(kBlack, .14)));
        final so = .5 * .6 * w * (red ? 0 : 1);
        if (so > 0) {
          for (var i = 0; i < 6; i++) {
            final sx = 110 + ((still ? i * 37.0 : t * 160 + i * 53) % 190);
            canvas.save();
            canvas.translate(
              double.parse(sx.toStringAsFixed(1)),
              30.0 + i * 26,
            );
            canvas.drawLine(
              Offset.zero,
              Offset(18.0 + (i % 3) * 8, 0),
              roundP(al(C.muted, so), 1.6),
            );
            canvas.restore();
          }
        }
        if (on > 0 && on < 1) {
          canvas.drawCircle(
            const Offset(_mx, _top - 22),
            double.parse((12 + 60 * eo(on)).toStringAsFixed(1)),
            strokeP(al(or, 1 - on), 2.6),
          );
        }
        if (on > 0) {
          final g = ell(_mx, _top - 22, 40, 40);
          canvas.drawOval(
            g,
            Paint()
              ..shader = boxRadial(
                g,
                const Offset(.5, .5),
                .5,
                [al(const Color(0xFFFFF6D8), on), al(or, .7 * on), al(or, 0)],
                const [0, .5, 1],
              ),
          );
        }
        const pole = Rect.fromLTWH(_mx - 4, _top - 6, 8, 204 - _top + 6);
        canvas.drawRect(
          pole,
          Paint()
            ..shader = boxLinear(
              pole,
              Offset.zero,
              const Offset(1, 0),
              const [Color(0xFFD9DDE3), Color(0xFFAAB1BA), Color(0xFF7D858F)],
              const [0, .5, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M${_mx - 22} 206H${_mx + 22}L${_mx + 16} 196H${_mx - 16}Z'),
          fillP(const Color(0xFF5D6670)),
        );
        // the lamp box: a lamp per digit of the code
        final lit = red
            ? 6
            : q < .5
            ? 0
            : (6 * sp(q, .5, .85)).round();
        canvas.save();
        canvas.translate(_mx, 152);
        canvas.drawRRect(
          rrect(-21, -28, 42, 56, 6),
          fillP(const Color(0xFF3A4048)),
        );
        canvas.drawRRect(
          rrect(-21, -28, 42, 56, 6),
          strokeP(al(kWhite, .15), 1),
        );
        canvas.drawRRect(rrect(-21, -28, 42, 7, 3), fillP(al(kWhite, .08)));
        for (var i = 0; i < 6; i++) {
          final c = Offset(-9.0 + (i % 2) * 18, -14.0 + (i ~/ 2) * 15);
          canvas.drawCircle(c, 6, fillP(al(kBlack, .35)));
          canvas.drawCircle(
            c,
            4.8,
            fillP(
              red
                  ? C.error
                  : i < lit
                  ? or
                  : const Color(0xFF1F2328),
            ),
          );
        }
        canvas.restore();
        canvas.save();
        canvas.translate(_mx, _top - 18);
        canvas.scale(1.4);
        canvas.drawRRect(
          rrect(-9, 6, 18, 6, 2),
          fillP(const Color(0xFF5D6670)),
        );
        canvas.drawPath(
          svgPath('M-8 6V-4Q-8-12 0-12Q8-12 8-4V6Z'),
          fillP(on > .3 ? or : const Color(0xFF8A7A66)),
        );
        canvas.drawPath(
          svgPath('M-5 4V-4Q-5-8 -1-9'),
          roundP(al(kWhite, .6), 1.6),
        );
        canvas.restore();
        canvas.drawCircle(
          const Offset(_mx + 5, _top),
          6,
          strokeP(const Color(0xFF7D858F), 3.4),
        );
        // the sock: a tapering tube along a spine that rises from hanging to flying as the wind fills it
        const l = 184.0, x0 = _mx + 8, y0 = _top + 4, r0 = 28.0, r1 = 12.0;
        var x = x0, y = y0, ang = math.pi / 2 * (1 - eo(w)) * .95;
        final pts = [(x, y, ang)];
        for (var i = 1; i <= _ns; i++) {
          final sag = (1 - w) * .32 * i / _ns + (i / _ns) * flutter * 6;
          ang =
              math.min(math.pi / 2, ang + sag * .5) +
              math.sin(i + t * 7) * .04 * w * (still ? 0 : 1);
          x += math.cos(ang) * l / _ns;
          y += math.sin(ang) * l / _ns;
          pts.add((x, y, ang));
        }
        double rad(int i) => r0 + (r1 - r0) * i / _ns * (0.6 + .4 * w);
        canvas.save();
        if (red && f.err < 1) {
          canvas.translate(0, kf(kEase.transform(f.err), const [-6, 2, 0]));
        }
        canvas.save();
        canvas.translate(x0, y0);
        canvas.rotate(
          double.parse((pts[0].$3 * 180 / math.pi).toStringAsFixed(1)) *
              math.pi /
              180,
        );
        canvas.drawOval(
          ell(0, 0, 3 + 2 * (1 - w), r0 * (.55 + .45 * w)),
          fillP(const Color(0xFF2B2F36)),
        );
        canvas.restore();
        String g(double v) => v.toStringAsFixed(1);
        for (var i = 0; i < _ns; i++) {
          final (ax, ay, aa) = pts[i];
          final (bx, by, ba) = pts[i + 1];
          final ra = rad(i) * (.55 + .45 * w),
              rb = rad(i + 1) * (.55 + .45 * w);
          double nx(double a) => -math.sin(a);
          double ny(double a) => math.cos(a);
          final d =
              'M${g(ax + nx(aa) * ra)} ${g(ay + ny(aa) * ra)}L${g(bx + nx(ba) * rb)} ${g(by + ny(ba) * rb)}'
              'Q${g(bx + math.cos(ba) * rb * .35)} ${g(by + math.sin(ba) * rb * .35)} ${g(bx - nx(ba) * rb)} ${g(by - ny(ba) * rb)}'
              'L${g(ax - nx(aa) * ra)} ${g(ay - ny(aa) * ra)}Z';
          final p = svgPath(d);
          canvas.drawPath(p, fillP(i.isOdd ? const Color(0xFFF7F5F0) : or));
          canvas.drawPath(p, strokeP(al(kBlack, .08), 1));
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Alerts on', on, 16);
    errTag2(
      canvas,
      f,
      kErr2,
      16,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
