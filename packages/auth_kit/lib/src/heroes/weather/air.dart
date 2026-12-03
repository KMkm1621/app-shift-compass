import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/weather-2.js `weather-air`: a skyline under a brown haze, a park tree and an air
/// quality gauge. Each field lifts a layer of haze, thins the particles and swings the needle a zone
/// towards green; sending, a breeze runs through the tree; when you are in the sky is clear blue, the
/// sun comes out and two birds cross it. An error rolls the haze back, the needle to orange.
class WeatherAirHero extends AuVectorHero {
  const WeatherAirHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _gx = 222, _gy = 120, _gr = 30;
  static final _dots = () {
    final r = rnd(5);
    return [
      for (var i = 0; i < 34; i++)
        (r() * 300, 20 + r() * 150, .8 + r() * 1.6, r()),
    ];
  }();

  static void _zone(Canvas canvas, double a0, double a1, Color col) {
    Offset p(double a) => Offset(
      double.parse((_gx + _gr * math.cos(a)).toStringAsFixed(1)),
      double.parse((_gy + _gr * math.sin(a)).toStringAsFixed(1)),
    );
    final s = p(a0), e = p(a1);
    canvas.drawPath(
      Path()
        ..moveTo(s.dx, s.dy)
        ..arcToPoint(e, radius: const Radius.circular(_gr)),
      strokeP(col, 8),
    );
  }

  static void _haze(Canvas canvas, Rect r) => canvas.drawRect(
    r,
    Paint()
      ..shader = boxLinear(
        r,
        Offset.zero,
        const Offset(0, 1),
        const [Color(0x00C8B48E), Color(0xBFC8B48E), Color(0xE6C8B48E)],
        const [0, .5, 1],
      ),
  );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final red = bad != null && bad != 'offline';
    var e = steps(q);
    if (red) e = math.min(e, .6);
    final done = bad != null ? 0.0 : sp(q, .955, 1);
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .97)])
          : null,
      () {
        canvas.save();
        if (red && f.err < 1) {
          final k = kEase.transform(clamp01(f.err * errorMs / 380));
          canvas.translate(
            kf(k, const [0, -5, 4, 0], const [0, .25, .55, 1]),
            0,
          );
        }
        canvas.drawOval(ell(150, 206, 120, 8), fillP(al(kBlack, .14)));
        canvas.save();
        canvas.clipRRect(rrect(20, 14, 260, 186, 22));
        const sky = Rect.fromLTWH(20, 14, 260, 186);
        canvas.drawRect(
          sky,
          Paint()
            ..shader = boxLinear(sky, Offset.zero, const Offset(0, 1), const [
              Color(0xFFB8A98C),
              Color(0xFFE2D2B0),
            ]),
        );
        final bo = .15 * e / 4 + .45 * sp(e, 3, 4) + .4 * done;
        if (bo > 0) {
          canvas.drawRect(
            sky,
            Paint()
              ..shader = boxLinear(sky, Offset.zero, const Offset(0, 1), [
                al(const Color(0xFF5AA9E6), bo),
                al(const Color(0xFFCFE9FB), bo),
              ]),
          );
        }
        final sr = double.parse((24 + 10 * done).toStringAsFixed(1));
        final sun = ell(92, 56, sr, sr);
        final so = .35 + .4 * e / 4 + .25 * done;
        canvas.drawOval(
          sun,
          Paint()
            ..shader = boxRadial(
              sun,
              const Offset(.5, .5),
              .5,
              [
                al(const Color(0xFFFFFBE6), so),
                al(const Color(0xFFFFE9A0), so),
                al(const Color(0xFFFFD36B), 0),
              ],
              const [0, .55, 1],
            ),
        );
        if (done > 0) {
          canvas.save();
          canvas.translate(
            double.parse((120 + 70 * done).toStringAsFixed(1)),
            double.parse((64 - 10 * done).toStringAsFixed(1)),
          );
          final bp = roundP(al(const Color(0xFF2B3440), done), 1.8);
          canvas.drawPath(svgPath('M-6 0q3-4 6 0q3-4 6 0'), bp);
          canvas.drawPath(svgPath('M8 8q2.4-3 4.8 0q2.4-3 4.8 0'), bp);
          canvas.restore();
        }
        void hz(int k, void Function() draw) {
          final fr = sp(e, k.toDouble(), k + 1.0);
          final o = 1 - io(fr);
          if (o <= 0) return;
          canvas.save();
          canvas.translate(0, double.parse((-30 * eo(fr)).toStringAsFixed(2)));
          group(canvas, o, draw);
          canvas.restore();
        }

        canvas.drawPath(
          svgPath(
            'M20 146V118H34V104H46V124H58V90H74V112H86V132H98V98L110 86L122 98V136H136V116H150V146Z',
          ),
          fillP(mx(P, 12, const Color(0xFF8FA0B0))),
        );
        hz(3, () => _haze(canvas, const Rect.fromLTWH(20, 70, 260, 90)));
        canvas.drawPath(
          svgPath('M120 160V102H132V80H146V60H154V80H166V110H180V94H196V160Z'),
          fillP(mx(P, 15, const Color(0xFF6B7C8C))),
        );
        for (final (x, y) in const [
          (148.0, 66.0),
          (150.0, 74.0),
          (150.0, 84.0),
          (138.0, 90.0),
          (138.0, 100.0),
          (170.0, 114.0),
          (186.0, 102.0),
          (186.0, 112.0),
          (126.0, 110.0),
          (126.0, 120.0),
        ]) {
          canvas.drawRect(
            Rect.fromLTWH(x - 2, y, 4, 4),
            fillP(al(const Color(0xFFE9EEF2), .55)),
          );
        }
        hz(2, () => _haze(canvas, const Rect.fromLTWH(20, 90, 260, 80)));
        canvas.drawPath(
          svgPath('M20 172Q90 156 160 166T280 160V200H20Z'),
          fillP(const Color(0xFF7FBF6E)),
        );
        canvas.drawPath(
          svgPath('M20 182Q120 170 280 178V200H20Z'),
          fillP(const Color(0xFF5FA257)),
        );
        hz(1, () => _haze(canvas, const Rect.fromLTWH(20, 120, 260, 80)));
        final thin = 1 - e / 4.2 - done;
        for (var i = 0; i < _dots.length; i++) {
          final (x, y, rr, th) = _dots[i];
          if (th >= thin) continue;
          final drift = still ? 0.0 : (t * (4 + th * 5)) % 40;
          canvas.drawCircle(
            Offset(
              double.parse(x.toStringAsFixed(1)) +
                  double.parse(drift.toStringAsFixed(1)),
              double.parse(y.toStringAsFixed(1)) +
                  (still
                      ? 0
                      : double.parse((math.sin(t + i) * 2).toStringAsFixed(1))),
            ),
            double.parse(rr.toStringAsFixed(2)),
            fillP(al(const Color(0xFF7A6A4E), .55)),
          );
        }
        hz(
          0,
          () => canvas.drawRect(sky, fillP(al(const Color(0xFFC8B48E), .35))),
        );
        // the tree; a breeze while sending
        final breeze = bad != null
            ? 0.0
            : eo(sp(q, .86, .9)) * (1 - sp(q, .95, 1));
        canvas.save();
        canvas.translate(66, 186);
        canvas.drawPath(
          svgPath('M-3 0V-46Q-3-52 -10-58M2 0V-40Q4-50 12-56'),
          roundP(const Color(0xFF6B4A32), 5),
        );
        canvas.translate(0, -46);
        canvas.rotate(
          double.parse(
                ((still ? 0 : math.sin(t * 3) * 2) * (.3 + breeze) + 4 * breeze)
                    .toStringAsFixed(2),
              ) *
              math.pi /
              180,
        );
        canvas.translate(0, 46);
        canvas.drawCircle(
          const Offset(-14, -62),
          18,
          fillP(const Color(0xFF3F8F4E)),
        );
        canvas.drawCircle(
          const Offset(10, -66),
          20,
          fillP(const Color(0xFF4FA35D)),
        );
        canvas.drawCircle(
          const Offset(-2, -80),
          18,
          fillP(const Color(0xFF5CB56A)),
        );
        canvas.drawCircle(const Offset(-8, -84), 8, fillP(al(kWhite, .14)));
        canvas.restore();
        // the gauge
        canvas.drawRect(
          const Rect.fromLTWH(_gx - 2.5, _gy + _gr - 6, 5, 80),
          fillP(const Color(0xFF5D6670)),
        );
        final gm = ell(_gx, _gy, _gr + 9, _gr + 9);
        canvas.drawOval(
          gm,
          Paint()
            ..shader = boxLinear(gm, Offset.zero, const Offset(1, 1), const [
              Color(0xFFF4F6F8),
              Color(0xFF9AA3AD),
            ]),
        );
        canvas.drawCircle(
          const Offset(_gx, _gy),
          _gr + 6,
          fillP(const Color(0xFFFBFBF9)),
        );
        _zone(canvas, math.pi, math.pi * 1.25, const Color(0xFFE5484D));
        _zone(canvas, math.pi * 1.25, math.pi * 1.5, const Color(0xFFF5A524));
        _zone(canvas, math.pi * 1.5, math.pi * 1.75, const Color(0xFFF2D03B));
        _zone(canvas, math.pi * 1.75, math.pi * 2, const Color(0xFF2FB36B));
        final val = red ? .3 : math.min(1.0, e / 4 * .9 + .1 * done);
        var no = 1.0;
        if (red && f.err < 1) {
          no = kf(f.err, const [1, .4, 1, 1], const [0, .3, .6, 1]);
        }
        canvas.save();
        canvas.translate(_gx, _gy);
        canvas.rotate(
          double.parse((-80 + 165 * val).toStringAsFixed(2)) * math.pi / 180,
        );
        group(canvas, no, () {
          canvas.drawPath(
            svgPath('M-2.4 0L0-${_gr - 6}L2.4 0Z'),
            fillP(const Color(0xFF20262E)),
          );
          canvas.drawCircle(Offset.zero, 4.4, fillP(const Color(0xFF20262E)));
          canvas.drawCircle(Offset.zero, 1.6, fillP(kWhite));
        });
        canvas.restore();
        canvas.drawRRect(
          rrect(_gx - 14, _gy + 8, 28, 10, 5),
          fillP(
            red
                ? C.error
                : val > .74
                ? C.ok
                : P,
          ),
        );
        canvas.restore();
        canvas.drawRRect(
          rrect(20, 14, 260, 186, 22),
          strokeP(al(kBlack, .08), 1),
        );
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Breathe easy', done, 32);
    errTag2(
      canvas,
      f,
      kErr2,
      32,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
