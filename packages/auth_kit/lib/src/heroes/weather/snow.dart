import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';
import 'radar.dart' show weatherShake;

/// heroes/motifs/weather.js `weather-snow`: a summit with a snow stake in the foreground, inside a round
/// winter sky. As the form fills it snows and the snow piles up the stake in steps; sending, the last
/// flakes settle; when you are in the sky clears blue, the summit glints and ski tracks draw themselves
/// down the slope. An error: the snow stops and the sky turns leaden. Offline: grey.
class WeatherSnowHero extends AuVectorHero {
  const WeatherSnowHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _x = 150, _y = 120, _r = 92;
  static const _tr =
      'M148 66C134 84 164 96 146 112C128 128 160 140 140 158C126 172 142 186 132 200';
  static const _at = [.32, .48, .64, .8];

  /// The flakes (`seed 11`, `seed × 16807 mod (2³¹ − 1) / (2³¹ − 1)`): x, phase, radius, speed.
  static final _flakes = () {
    var seed = 11;
    double r() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    return [
      for (var i = 0; i < 30; i++)
        (62 + r() * 176, r(), 1 + r() * 1.6, .6 + r() * .8),
    ];
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    // a stake's bands: the brand if it has a colour, else stake red
    final band = [C.primary, C.accent, C.band].firstWhere(
      (x) => AuHex.chroma(hexOf(x)) > .25,
      orElse: () => const Color(0xFFD9463B),
    );
    final h = 4 + _at.fold(0.0, (s, a) => s + 6 * io(sp(q, a - .08, a))),
        top = 206 - h;
    final done = sp(q, .95, 1);
    final snow = hurt
        ? 0.0
        : (.4 + .6 * sp(q, .15, .25)) * (1 - sp(q, .86, .93));
    canvas.save();
    canvas.translate(weatherShake(f), 0);
    filtered(canvas, dimFilter(bad), () {
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(20 - 78, 206 - 9.6, 260 * 1.6, 16 * 2.2),
      );
      canvas.drawOval(
        ell(150, 214, 130, 8),
        fillP(al(kBlack, .18))..maskFilter = blurF(5),
      );
      canvas.restore();
      final sky = ell(_x, _y, _r, _r);
      filterChain(canvas, hurt ? const [('brightness', .8)] : const [], () {
        canvas.drawOval(
          sky,
          Paint()
            ..shader = boxLinear(sky, Offset.zero, const Offset(0, 1), const [
              Color(0xFFAEBCCC),
              Color(0xFFE6ECF3),
            ]),
        );
      });
      if (done > 0) {
        canvas.drawOval(
          sky,
          Paint()
            ..shader = boxLinear(sky, Offset.zero, const Offset(0, 1), [
              al(const Color(0xFF2F86D6), done),
              al(const Color(0xFFC4E3FB), done),
            ]),
        );
        canvas.drawCircle(
          const Offset(206, 62),
          14,
          fillP(al(const Color(0xFFFFF6CF), done * .9)),
        );
      }
      canvas.save();
      canvas.clipPath(Path()..addOval(sky));
      canvas.drawPath(
        svgPath('M40 176L88 104L112 128L160 82L204 122L238 98L270 176Z'),
        fillP(const Color(0xFFA3B4C8)),
      );
      canvas.drawPath(
        svgPath(
          'M88 104L80 116L92 114L98 120L104 118L112 128ZM238 98L230 108L240 106L250 112Z',
        ),
        fillP(al(const Color(0xFFF3F7FB), .9)),
      );
      canvas.restore();
      final ridge = svgPath(
        'M28 206L104 116L122 98L150 58L178 96L196 110L272 206Z',
      );
      canvas.drawPath(
        ridge,
        Paint()
          ..shader = boxLinear(
            ridge.getBounds(),
            Offset.zero,
            const Offset(1, 0),
            const [
              Color(0xFF8496AB),
              Color(0xFF6A7B90),
              Color(0xFF4E5D71),
              Color(0xFF3F4C5E),
            ],
            const [0, .5, .5, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M150 58L122 98L130 94L138 104L148 92L158 102L168 92L178 96Z'),
        fillP(kWhite),
      );
      canvas.drawPath(
        svgPath('M150 58L178 96L168 92L158 102L152 93Z'),
        fillP(const Color(0xFFCBDAEA)),
      );
      canvas.drawPath(
        svgPath('M150 58L122 98L130 94L138 104Z'),
        fillP(al(kWhite, .6)),
      );
      canvas.drawPath(
        svgPath(
          'M118 120L106 150M136 112L128 140M172 118L184 146M190 130L206 160',
        ),
        roundP(al(const Color(0xFF2F3A48), .35), 1.6),
      );
      canvas.drawLine(
        const Offset(150, 58),
        const Offset(150, 40),
        strokeP(const Color(0xFF3B3B3B), 1.6),
      );
      String g(double v) => v.toStringAsFixed(2);
      canvas.drawPath(
        svgPath(
          'M150 40L${g(166 + (still ? 0 : math.sin(t * 3) * 1.5))} ${g(44.5 + (still ? 0 : math.sin(t * 3 + 1)))}L150 49Z',
        ),
        fillP(band),
      );
      // the ski tracks
      final tk = io(sp(q, .95, 1));
      if (tk > 0) {
        final tp = roundP(const Color(0xFF58739A), 1.8);
        canvas.drawPath(svgTrim(svgPath(_tr), tk), tp);
        canvas.save();
        canvas.translate(5, 1);
        canvas.drawPath(svgTrim(svgPath(_tr), tk), tp);
        canvas.restore();
      }
      // the stake
      canvas.drawRect(
        const Rect.fromLTWH(229, 128, 7, 82),
        fillP(const Color(0xFFF7F7F5)),
      );
      for (var y = 132.0; y < 208; y += 12) {
        canvas.drawRect(Rect.fromLTWH(229, y, 7, 6), fillP(band));
      }
      canvas.drawRect(
        const Rect.fromLTWH(229, 128, 2, 82),
        fillP(al(kWhite, .6)),
      );
      // the snow bank
      final bank = svgPath(
        'M18 214V${top + 5}C60 ${top - 3} 100 ${top + 4} 150 ${top}S240 ${top - 4} 282 ${top + 5}V214Z',
      );
      canvas.drawPath(
        bank,
        Paint()
          ..shader = boxLinear(
            tightBounds([bank]),
            Offset.zero,
            const Offset(0, 1),
            const [kWhite, Color(0xFFDBE6F2)],
          ),
      );
      canvas.drawPath(
        svgPath(
          'M24 ${top + 4}C60 ${top - 3} 100 ${top + 4} 150 ${top}S240 ${top - 4} 276 ${top + 4}',
        ),
        roundP(kWhite, 2),
      );
      if (done > 0) {
        canvas.save();
        canvas.translate(147.6, 67.6);
        canvas.rotate(
          double.parse((done * 45).toStringAsFixed(1)) * math.pi / 180,
        );
        canvas.translate(-147.6, -67.6);
        canvas.drawPath(
          svgPath('M146 66l1.6 -7 1.6 7 7 1.6 -7 1.6 -1.6 7 -1.6 -7 -7 -1.6z'),
          fillP(al(kWhite, done)),
        );
        canvas.restore();
      }
      // the flakes
      final fo = double.parse((snow * .9).toStringAsFixed(3));
      if (fo > 0) {
        canvas.save();
        canvas.clipPath(Path()..addOval(sky));
        for (var i = 0; i < 30; i++) {
          final (x, y0, r, v) = _flakes[i];
          final y = 30 + ((y0 * 180 + (still ? 0 : t * 22 * v)) % 180);
          canvas.drawCircle(
            Offset(
              double.parse(
                (x + (still ? 0 : math.sin(t + i) * 4)).toStringAsFixed(1),
              ),
              double.parse(y.toStringAsFixed(1)),
            ),
            double.parse(r.toStringAsFixed(2)),
            fillP(al(kWhite, fo)),
          );
        }
        canvas.restore();
      }
      okTag1(canvas, f, 'Fresh tracks', 150, 16, done);
      errTag1(canvas, f, 150, 16, pop: popOf(f, errorMs));
    });
    canvas.restore();
  }
}
