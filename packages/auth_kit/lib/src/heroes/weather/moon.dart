import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/weather-2.js `weather-moon`: a hill with a telescope on its tripod, a starfield and
/// the moon. Each field waxes the moon a phase; sending, it is a sliver short of full; when you are in it
/// is full, rises with a halo and the stars come out. An error: a cloud slides over the moon and stays.
class WeatherMoonHero extends AuVectorHero {
  const WeatherMoonHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _mx = 150, _r = 46;
  static final _stars = () {
    final r = rnd(3);
    return [
      for (var i = 0; i < 26; i++)
        (20 + r() * 260, 10 + r() * 120, .6 + r() * 1.3, r()),
    ];
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final e = steps(q);
    final done = bad != null ? 0.0 : sp(q, .955, 1);
    final p = math.min(
      1.0,
      .14 +
          .7 * e / 4 +
          .1 * (bad != null ? 0 : eo(sp(q, .86, .9))) +
          .06 * done,
    );
    final rise = (still ? 0 : math.sin(t * .5) * 1.2) - 18 * eo(done);
    final my = double.parse((96 + rise).toStringAsFixed(2));
    final red = bad != null && bad != 'offline';
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .92)])
          : null,
      () {
        for (var i = 0; i < _stars.length; i++) {
          final (x, y, s, th) = _stars[i];
          final tw = still ? 1.0 : .6 + .4 * math.sin(t * (1 + th * 2) + i);
          canvas.drawCircle(
            Offset(
              double.parse(x.toStringAsFixed(1)),
              double.parse(y.toStringAsFixed(1)),
            ),
            double.parse(s.toStringAsFixed(2)),
            fillP(
              al(kWhite, (th < .45 + .35 * e / 4 + .2 * done ? 1 : .15) * tw),
            ),
          );
        }
        // the moon
        canvas.save();
        canvas.translate(_mx, my);
        final ho = .25 * p * p + .75 * done;
        final halo = ell(0, 0, _r * 2.4, _r * 2.4);
        canvas.drawOval(
          halo,
          Paint()
            ..shader = boxRadial(
              halo,
              const Offset(.5, .5),
              .5,
              [
                al(const Color(0xFFFFF3C4), .55 * ho),
                al(mx(P, 50, const Color(0xFFFFF3C4)), .18 * ho),
                al(const Color(0xFFFFF3C4), 0),
              ],
              const [0, .5, 1],
            ),
        );
        final disc = ell(0, 0, _r, _r);
        canvas.drawOval(
          disc,
          Paint()
            ..shader = boxRadial(disc, const Offset(.5, .5), .5, const [
              Color(0xFF2A2F5A),
              Color(0xFF1A1D3E),
            ]),
        );
        canvas.save();
        canvas.clipPath(Path()..addOval(disc));
        canvas.drawRect(
          disc,
          Paint()
            ..shader = boxRadial(
              disc,
              const Offset(.42, .38),
              .7,
              const [Color(0xFFFFFBEA), Color(0xFFF3E6C2), Color(0xFFDCCB9E)],
              const [0, .7, 1],
            ),
        );
        group(canvas, .45, () {
          final cr = fillP(const Color(0xFFC9B78A));
          canvas.drawCircle(const Offset(-14, -12), 9, cr);
          canvas.drawCircle(const Offset(16, 8), 12, cr);
          canvas.drawCircle(const Offset(-6, 22), 6, cr);
          canvas.drawCircle(const Offset(22, -20), 5, cr);
        });
        // the terminator: the dark side is on the left
        if (p < .999) {
          final k = math.cos(math.pi * p) * _r;
          canvas.drawPath(
            svgPath(
              'M0 ${-_r}A$_r $_r 0 0 0 0 ${_r}A${k.abs().toStringAsFixed(2)} $_r 0 0 ${k > 0 ? 0 : 1} 0 ${-_r}Z',
            ),
            fillP(al(const Color(0xFF1A1D3E), .9)),
          );
        }
        canvas.restore();
        canvas.drawCircle(Offset.zero, _r, strokeP(al(kWhite, .12), 1));
        canvas.restore();
        // the cloud on an error (it slides in from the right)
        if (red) {
          var cx = _mx + 4, cy = 96 + rise + 12, co = 1.0;
          if (f.err < 1) {
            final k = kEase.transform(f.err);
            cx = lerp(_mx + 60, _mx + 4, k);
            cy = 108;
            co = k;
          }
          canvas.save();
          canvas.translate(cx, cy);
          group(canvas, co, () {
            const d =
                'M-40 10Q-44-6 -26-8Q-22-22 -4-18Q6-30 22-20Q40-22 40-4Q52 0 46 12Z';
            canvas.drawPath(svgPath(d), fillP(const Color(0xFF3A4170)));
            canvas.drawPath(
              svgPath('M-40 10Q-44-6 -26-8Q-22-22 -4-18Q6-30 22-20'),
              strokeP(al(kWhite, .25), 2),
            );
          });
          canvas.restore();
        }
        final hill = svgPath(
          'M-10 214Q60 160 140 176Q220 190 310 160V240H-10Z',
        );
        canvas.drawPath(
          hill,
          Paint()
            ..shader = boxLinear(
              tightBounds([hill]),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFF1D2350), Color(0xFF0D1030)],
            ),
        );
        canvas.drawPath(
          svgPath('M-10 214Q60 160 140 176Q220 190 310 160'),
          strokeP(al(kWhite, .12), 1.4),
        );
        canvas.save();
        canvas.translate(232, 172);
        canvas.drawPath(
          svgPath('M0 0L-12 30M0 0L10 30M0 0L0 31'),
          roundP(const Color(0xFFB9BFD8), 2),
        );
        canvas.save();
        canvas.rotate(-36 * math.pi / 180);
        const tb = Rect.fromLTWH(-26, -6, 40, 12);
        canvas.drawRRect(
          rrect(-26, -6, 40, 12, 4),
          Paint()
            ..shader = boxLinear(tb, Offset.zero, const Offset(1, 0), [
              mx(P, 80, kWhite),
              mx(P, 75, kBlack),
            ]),
        );
        canvas.drawRRect(rrect(12, -8, 8, 16, 2), fillP(mx(P, 70, kBlack)));
        canvas.drawRRect(
          rrect(-32, -3.5, 7, 7, 1.5),
          fillP(const Color(0xFFD8DCEE)),
        );
        canvas.restore();
        canvas.drawCircle(Offset.zero, 3, fillP(const Color(0xFFD8DCEE)));
        canvas.restore();
        canvas.drawPath(
          svgPath('M200 205q4-10 8 0M190 207q3-7 6 0'),
          fillP(const Color(0xFF0B0E28)),
        );
      },
    );
    okTag2(canvas, f, 'Full moon', done, 18);
    errTag2(
      canvas,
      f,
      kErr2,
      18,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
