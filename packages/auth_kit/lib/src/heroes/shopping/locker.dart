import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/shopping-2.js `shopping-locker` (scenePhone): a wall of parcel
/// lockers in the brand colour. The number shows on the little screen digit by
/// digit (q 0 → .45), each digit of the code lights a segment of the ring on
/// your door (.5 → .85); sending, the lock whirs; in, the door swings open on
/// your parcel ("Ready"). A wrong code turns the ring red and the wall rattles.
class LockerHero extends AuVectorHero {
  const LockerHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  static final List<(double, double)> _cells = [
    for (var r = 0; r < 3; r++)
      for (var k = 0; k < 3; k++)
        if (!(r == 1 && k == 1)) (74 + k * 52.0, 66 + r * 46.0),
  ];

  static final List<String> _ring = [for (var i = 0; i < 6; i++) _seg(i)];

  static String _seg(int i) {
    String f2(double v) => v.toStringAsFixed(2);
    final a0 = (-90 + i * 60 + 6) * math.pi / 180,
        a1 = (-90 + i * 60 + 54) * math.pi / 180;
    const r = 7.5;
    return 'M${f2(162 + r * math.cos(a0))} ${f2(126 + r * math.sin(a0))}A$r $r 0 0 1 ${f2(162 + r * math.cos(a1))} ${f2(126 + r * math.sin(a1))}';
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    final door = mix(P, .14, hx('#eef0f3')), doorD = mix(P, .24, hx('#cdd2da'));
    final lit = mix(P, .55, hx('#7ff0c0'));
    sceneRig(
      canvas,
      f,
      ok: 'Ready',
      y: 22,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final b = bad != null;
        canvas.save();
        if (erring(f)) {
          canvas.translate(
            kf(sub(f, 420, 420), const [
              (0, 0),
              (.2, -4),
              (.4, 3.5),
              (.6, -2),
              (.8, 1),
              (1, 0),
            ]),
            0,
          );
        }
        final n = q * 10 / .45;
        canvas.drawOval(ell(156, 207, 104, 7), fillP(_black, .16));
        canvas.drawPath(
          svgPath('M230 44L244 52V206L230 204Z'),
          fillP(mix(P, .7, _black)),
        );
        final body = rrect(68, 38, 162, 168, 6);
        canvas.drawRRect(
          body,
          shaderP(
            lin(body.outerRect, 0, 0, 1, 1, [
              (0, mix(P, .82, _white)),
              (1, mix(P, .8, _black)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M74 39H224'),
          strokeP(_white, 1.4, cap: StrokeCap.round, a: .35),
        );
        canvas.drawRRect(rrect(80, 44, 92, 16, 3), fillP(hx('#14171c')));
        for (var i = 0; i < 10; i++) {
          final c = b && q > .45 && q < .5
              ? C.error
              : n >= i + .999 || q >= .45
              ? hx(q >= .5 ? '#8ef0b0' : '#e9f6ff')
              : hx('#3a404a');
          canvas.drawRRect(rrect(85 + i * 8.4, 49, 5.6, 6, 1.2), fillP(c));
        }
        canvas.drawCircle(const Offset(206, 52), 8, fillP(_white, .9));
        canvas.drawPath(
          svgPath('M201 52h10M206 47v10'),
          strokeP(P, 2.2, cap: StrokeCap.round),
        );
        for (final (x, y) in _cells) {
          canvas.drawRRect(rrect(x, y, 48, 42, 3), fillP(door));
          canvas.drawRRect(rrect(x, y + 38, 48, 4, 2), fillP(doorD));
          canvas.drawRRect(rrect(x + 38, y + 17, 3, 10, 1.5), fillP(doorD));
          canvas.drawCircle(Offset(x + 40, y + 7), 1.8, fillP(hx('#9aa3ad')));
        }
        const inside = Rect.fromLTWH(126, 112, 48, 42);
        canvas.drawRect(
          inside,
          shaderP(
            lin(inside, 0, 0, 0, 1, [(0, hx('#3a3f48')), (1, hx('#16181d'))]),
          ),
        );
        // the door: closed, a whirr while sending, then it swings open on its left hinge
        final k = b ? 0.0 : io(sp(q, .93, 1)),
            th = k * 112 * math.pi / 180,
            cs = math.cos(th),
            bul = 7 * math.sin(th);
        if (k > 0) {
          canvas.drawRect(
            inside,
            shaderP(
              rad(inside, .5, 0, .9, [
                (0, so(hx('#fff3cf'), .9)),
                (1, so(hx('#fff3cf'), 0)),
              ]),
              k,
            ),
          );
        }
        // the parcel
        canvas.drawOval(ell(150, 153, 17, 2), fillP(_black, .35));
        canvas.drawPath(
          svgPath('M134 130L166 130L166 152L134 152Z'),
          fillP(hx('#c99c64')),
        );
        canvas.drawPath(
          svgPath('M134 130L140 125L172 125L166 130Z'),
          fillP(hx('#e0b97f')),
        );
        canvas.drawPath(
          svgPath('M166 130L172 125V147L166 152Z'),
          fillP(hx('#a97f4c')),
        );
        canvas.drawPath(svgPath('M147 130V152M150 125L144 130'), strokeP(P, 4));
        canvas.drawPath(svgPath('M134 130H166'), strokeP(_white, 1, a: .3));
        final whirr = !b && q > .85 && q < .93 ? math.sin(q * 900) * .6 : 0.0;
        final fx = 126 + 48 * cs + whirr;
        String f2(double v) => v.toStringAsFixed(2);
        final dd =
            'M${126 + whirr} 112L${f2(fx)} ${f2(112 - bul)}L${f2(fx)} ${f2(154 + bul)}L${126 + whirr} 154Z';
        canvas.drawPath(
          svgPath(dd),
          fillP(
            cs >= 0
                ? mix(door, (100 - 30 * (1 - cs)).round() / 100, hx('#8790a0'))
                : hx('#b7bec9'),
          ),
        );
        if (cs > .15) {
          canvas.save();
          canvas.translate(126 + whirr, 0);
          canvas.scale(double.parse(math.max(.001, cs).toStringAsFixed(3)), 1);
          canvas.translate(-126, 0);
          canvas.drawRRect(rrect(164, 129, 3, 10, 1.5), fillP(doorD));
          canvas.drawCircle(
            const Offset(162, 126),
            7.5,
            strokeP(hx('#9aa3ad'), 3, a: .45),
          );
          final m = (q - .5) * 6 / .35;
          for (var i = 0; i < 6; i++) {
            final on = b || q >= .85 || m >= i + .999;
            if (!on) continue;
            canvas.drawPath(
              svgPath(_ring[i]),
              strokeP(b ? C.error : lit, 3, cap: StrokeCap.round),
            );
          }
          final blink = !b && q >= .45 && q < .5
              ? (t != 0 ? (math.sin(t * 8) > 0 ? 1.0 : .3) : 1.0)
              : 0.0;
          final dot = b
              ? C.error
              : q >= .5
              ? lit
              : blink != 0
              ? mix(lit, (blink * 100).round() / 100, hx('#9aa3ad'))
              : hx('#9aa3ad');
          canvas.drawCircle(const Offset(162, 126), 2.4, fillP(dot));
          canvas.restore();
        }
        if (k > .05) {
          canvas.drawPath(
            svgPath('M${f2(fx)} ${f2(112 - bul)}V${f2(154 + bul)}'),
            strokeP(_white, 1.2, a: .45),
          );
        }
        canvas.restore();
      },
    );
  }
}
