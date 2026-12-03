import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/weather-2.js `weather-swell`: a surf forecast at sunset. Each field builds the swell
/// (the wave rises, the sets roll in); sending, the lip holds and sprays; when you are in it throws
/// forward into a barrel and a board in the brand colour drops in. An error closes it out in whitewater.
class WeatherSwellHero extends AuVectorHero {
  const WeatherSwellHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const double _b = 176;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final red = bad != null && bad != 'offline';
    final e = steps(q);
    final hold = bad != null ? 0.0 : eo(sp(q, .86, .9)),
        curl = bad != null ? 0.0 : io(sp(q, .93, .985));
    final bob = still ? 0.0 : math.sin(t * 1.6) * 2;
    var h = 18 + 12 * e + 10 * hold + bob * (1 - curl);
    if (red) h = 14;
    const xc = 132.0;
    final top = _b - h, c2 = curl;
    final lx = xc + 22 + 46 * c2,
        ly = top + h * .04 + h * .78 * c2,
        fy = top + h * (.28 + .22 * c2);
    String g(double v) => v.toStringAsFixed(1);
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .9)])
          : null,
      () {
        canvas.save();
        if (red && f.err < 1) {
          canvas.translate(
            0,
            kf(
              kEase.transform(f.err),
              const [0, 3, -2, 0],
              const [0, .25, .55, 1],
            ),
          );
        }
        canvas.save();
        canvas.clipRRect(rrect(18, 10, 264, 196, 24));
        const sky = Rect.fromLTWH(18, 10, 264, 196);
        canvas.drawRect(
          sky,
          Paint()
            ..shader = boxLinear(
              sky,
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFF0E4A66), Color(0xFF3A8FB0), Color(0xFFFFD7A0)],
              const [0, .65, 1],
            ),
        );
        final sun = ell(226, 98, 34, 34);
        canvas.drawOval(
          sun,
          Paint()
            ..shader = boxRadial(
              sun,
              const Offset(.5, .5),
              .5,
              const [Color(0xFFFFF8E1), Color(0xFFFFE2A0), Color(0x00FFC76B)],
              const [0, .6, 1],
            ),
        );
        canvas.drawCircle(
          const Offset(226, 98),
          13,
          fillP(const Color(0xFFFFF8E1)),
        );
        canvas.drawRect(
          const Rect.fromLTWH(18, 118, 264, 90),
          fillP(const Color(0xFF0C5A78)),
        );
        for (var i = 0; i < 4; i++) {
          final o = .5 * sp(e, i.toDouble(), i + 1.0) * (red ? .3 : 1);
          if (o <= 0) continue;
          canvas.drawPath(
            svgPath(
              'M18 ${124 + i * 9}Q90 ${120 + i * 9} 150 ${124 + i * 9}T282 ${124 + i * 9}',
            ),
            roundP(al(const Color(0xFF8EE3EA), o), 1 + i * .4),
          );
        }
        // the wave travels right: a long gentle back, a hollow face, a lip that throws into a barrel
        final wave = svgPath(
          'M8 ${_b}C70 $_b ${xc - 64} ${g(top + h * .22)} $xc ${g(top)}'
          'Q${g(xc + 18 + 26 * c2)} ${g(top - 5 - 8 * c2)} ${g(lx)} ${g(ly)}'
          'Q${g(lx - 6 - 10 * c2)} ${g((ly + fy) / 2 - 4 * c2)} ${g(xc + 14)} ${g(fy)}'
          'Q${g(xc + 16)} ${g(_b - 6)} ${g(xc + 74 + 24 * c2)} ${_b}H292V212H8Z',
        );
        canvas.drawPath(
          wave,
          Paint()
            ..shader = boxLinear(
              tightBounds([wave]),
              Offset.zero,
              const Offset(1, 1),
              const [Color(0xFF2FB3C6), Color(0xFF127A99), Color(0xFF08516E)],
              const [0, .55, 1],
            ),
        );
        final face = svgPath(
          'M${xc - 40} ${_b}C${xc - 26} ${g(top + h * .5)} ${xc - 12} ${g(top + 4)} $xc ${g(top + 2)}L${xc + 8} ${_b}Z',
        );
        canvas.drawPath(
          face,
          Paint()
            ..shader = boxLinear(
              tightBounds([face]),
              Offset.zero,
              const Offset(0, 1),
              [
                al(const Color(0xFF8EF0E8), .9 * .35),
                al(const Color(0xFF2FB3C6), 0),
              ],
            ),
        );
        canvas.drawPath(
          svgPath(
            'M${xc - 26} ${g(top + 7)}Q${xc - 4} ${g(top - 2)} ${g(xc + 14 + 16 * c2)} ${g(top + 2 * c2 - 2)}',
          ),
          roundP(
            al(const Color(0xFFE9FFFB), .4 + .6 * math.max(hold, curl)),
            2.4,
          ),
        );
        final spo = math.max(hold, curl * .6) * .8;
        if (spo > 0) {
          for (var i = 0; i < 10; i++) {
            final a = -.5 - i * .2;
            final d =
                (6 + i * 3) * (hold * (1 - curl) + curl * .7) +
                (still ? 0 : (t * 14 + i * 5) % 8);
            canvas.drawCircle(
              Offset(
                double.parse(g(xc + 10 + math.cos(a) * d)),
                double.parse(g(top - 2 + math.sin(a) * d * .7)),
              ),
              1.2 + (i % 3) * .7,
              fillP(al(kWhite, spo)),
            );
          }
        }
        // whitewater: at the foot of the barrel, or everywhere when it closes out
        final fw = red ? 1.0 : curl;
        if (fw > .01) {
          canvas.drawPath(
            svgPath(
              red
                  ? 'M30 ${_b + 2}Q70 ${_b - 16} 120 ${_b - 8}Q180 ${_b - 18} 270 ${_b + 2}Z'
                  : 'M${g(lx - 30)} ${_b + 2}Q${g(lx - 16)} ${g(_b - 14 * fw)} ${g(lx + 6)} ${g(_b - 9 * fw)}Q${g(lx + 30)} ${g(_b - 16 * fw)} ${g(lx + 64)} ${_b + 2}Z',
            ),
            fillP(const Color(0xFFF2FFFD)),
          );
        }
        // the board drops in when you are in
        final bd = bad != null ? 0.0 : sp(q, .955, 1);
        if (bd > 0) {
          canvas.save();
          canvas.translate(
            double.parse(g(xc - 22 + 20 * bd)),
            double.parse(g(top + h * (.3 + .32 * bd))),
          );
          canvas.rotate(double.parse(g(-24 + 8 * bd)) * math.pi / 180);
          group(canvas, math.min(1, bd * 3), () {
            canvas.drawPath(svgPath('M-22 0Q0-7 22 0Q0 5 -22 0Z'), fillP(P));
            canvas.drawPath(
              svgPath('M-20 -.4Q0-6 20-.4'),
              strokeP(al(kWhite, .7), 1.2),
            );
            canvas.drawPath(
              svgPath('M14 1l3 5'),
              strokeP(mx(P, 70, kBlack), 2),
            );
          });
          canvas.restore();
        }
        canvas.drawPath(
          svgPath('M18 ${_b + 18}Q150 ${_b + 8} 282 ${_b + 18}V210H18Z'),
          fillP(const Color(0xFFE8D2A2)),
        );
        canvas.drawPath(
          svgPath('M18 ${_b + 18}Q150 ${_b + 8} 282 ${_b + 18}'),
          strokeP(al(kWhite, .7), 2),
        );
        canvas.restore();
        canvas.drawRRect(
          rrect(18, 10, 264, 196, 24),
          strokeP(al(kWhite, .12), 1),
        );
        canvas.restore();
      },
    );
    okTag2(canvas, f, "Surf's up", bad != null ? 0 : sp(q, .955, 1), 30);
    errTag2(
      canvas,
      f,
      kErr2,
      30,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
