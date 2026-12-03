import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social-2.js `social-cards`: two business cards and a coffee.
/// Your card, in the brand colour, fills in as the form fills (photo, name,
/// title, logo); sending, it slides across to the other card; when you are in
/// they meet, a link pops between them and a ring goes out ("Connected"). An
/// error slides it back, askew, and it dims once.
class SocialCardsHero extends AuVectorHero {
  const SocialCardsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame fr) {
    final C = fr.colors, P = C.primary;
    sceneRig(
      canvas,
      fr,
      ok: 'Connected',
      y: 30,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        canvas.translate(socialJolt(fr), 0);
        final f = 4 * math.min(q, .85) / .85,
            send = io(sp(q, .86, .93)),
            s = sp(q, .95, 1);

        // the coffee
        canvas.save();
        canvas.translate(258, 50);
        canvas.scale(.8);
        canvas.drawOval(ell(0, 48, 26, 5), fillP(_black, .18));
        canvas.drawPath(
          svgPath('M20 12Q34 14 32 26Q30 36 18 36'),
          strokeP(hx('#e2ddd4'), 5),
        );
        const mug = 'M-20 0V38Q-20 48 -10 48H10Q20 48 20 38V0Z';
        canvas.drawPath(
          svgPath(mug),
          shaderP(
            lin(svgBox(mug), 0, 0, 1, 0, [
              (0, hx('#f4f1ec')),
              (.6, hx('#e2ddd4')),
              (1, hx('#bdb6aa')),
            ]),
          ),
        );
        canvas.drawOval(ell(0, 0, 20, 5), fillP(hx('#f7f4ef')));
        canvas.drawOval(ell(0, 1, 17, 3.6), fillP(hx('#6b4329')));
        canvas.drawOval(ell(-3, 0, 7, 1.4), fillP(hx('#c49a6c'), .7));
        canvas.drawPath(
          svgPath('M-6 -8q-4 -8 0 -14t0 -14M6 -6q-4 -8 0 -14'),
          strokeP(C.muted, 2, cap: StrokeCap.round, a: .35),
        );
        canvas.restore();

        final meet = eo(s),
            bob = t != 0 ? math.sin(t * 1.4) * 1.2 * (1 - s) : 0.0;
        var x = 98 + 22 * send + 20 * meet,
            y = 136 - 6 * send + 2 * meet,
            r = -2 * send;
        if (bad != null) {
          x = 88;
          y = 140;
          r = -6;
        }

        // their card
        canvas.save();
        canvas.translate(fx(208 - 18 * meet, 2), fx(104 + 4 * meet, 2));
        canvas.rotate(6 * math.pi / 180);
        canvas.drawRRect(rrect(-55, -28, 116, 68, 6), fillP(_black, .14));
        canvas.drawRRect(rrect(-58, -34, 116, 68, 6), fillP(hx('#fbfaf7')));
        canvas.drawCircle(const Offset(-34, -8), 13, fillP(hx('#d9c3ac')));
        canvas.drawPath(
          svgPath('M-46 -12Q-44 -26 -32 -24Q-22 -24 -22 -12Q-28 -20 -40 -16Z'),
          fillP(hx('#4a3426')),
        );
        canvas.drawPath(
          svgPath('M-46 4Q-34 -4 -22 4L-22 5H-46Z'),
          fillP(hx('#6f87a8')),
        );
        canvas.drawRRect(rrect(-14, -16, 50, 7, 3.5), fillP(hx('#2a2d33')));
        canvas.drawRRect(rrect(-14, -3, 36, 5, 2.5), fillP(hx('#a9adb5')));
        canvas.drawRRect(rrect(-14, 14, 24, 4, 2), fillP(hx('#c9ccd2')));
        canvas.drawRRect(rrect(34, 12, 12, 12, 3), fillP(hx('#e46c4a')));
        canvas.restore();

        // your card (dims once on an error)
        var youA = 1.0;
        if (erring(fr)) {
          youA = kf(sub(fr, 400, 420), const [(0, 1), (.4, .6), (1, 1)]);
        }
        group(canvas, opacity: youA, () {
          canvas.save();
          canvas.translate(fx(x, 2), fx(y + bob, 2));
          canvas.rotate(fx(r, 2) * math.pi / 180);
          canvas.rotate(-8 * math.pi / 180);
          canvas.drawRRect(rrect(-55, -28, 116, 68, 6), fillP(_black, .16));
          const card = Rect.fromLTWH(-58, -34, 116, 68);
          canvas.drawRRect(
            rrect(-58, -34, 116, 68, 6),
            shaderP(
              lin(card, 0, 0, 1, 1, [
                (0, mix(P, .75, _white)),
                (1, mix(P, .85, _black)),
              ]),
            ),
          );
          canvas.drawPath(
            svgPath('M-56 -33H56'),
            strokeP(_white, 1, cap: StrokeCap.round, a: .4),
          );
          final pale = mix(P, .4, _white);
          for (var i = 0; i < 4; i++) {
            final k = eo(sp(f, i * .95, i * .95 + .95));
            if (k <= 0) continue;
            group(canvas, opacity: k, () {
              canvas.save();
              canvas.translate(fx(-6 * (1 - k), 2), 0);
              switch (i) {
                case 0:
                  canvas.drawCircle(
                    const Offset(-34, -8),
                    13,
                    fillP(_white, .95),
                  );
                  canvas.drawCircle(const Offset(-34, -11), 5, fillP(pale));
                  canvas.drawPath(svgPath('M-43 1Q-34 -6 -25 1'), fillP(pale));
                case 1:
                  canvas.drawRRect(rrect(-14, -16, 50, 7, 3.5), fillP(_white));
                case 2:
                  // its opacity attribute (.7) is replaced by the clock's k
                  canvas.drawRRect(rrect(-14, -3, 36, 5, 2.5), fillP(_white));
                default:
                  canvas.drawRRect(
                    rrect(-14, 14, 24, 4, 2),
                    fillP(_white, .55),
                  );
                  canvas.drawRRect(rrect(34, 12, 12, 12, 3), fillP(_white, .9));
              }
              canvas.restore();
            });
          }
          final g = 1 - sp(f, 0, 1.5);
          if (g > 0) {
            canvas.drawPath(
              dashed(svgRectPath(-48, -24, 96, 48, 3), 3, 3),
              strokeP(_white, 1, a: .35 * g),
            );
          }
          canvas.restore();
        });

        // the ring and the link
        final lk = bad != null ? 0.0 : sp(s, .4, 1);
        final loop = t != 0 ? (t * .5) % 1 : .4, rr = lk * (18 + 40 * loop);
        if (rr > 0) {
          canvas.drawCircle(
            const Offset(150, 118),
            fx(rr, 2),
            strokeP(P, 2, a: lk * (1 - loop) * .7),
          );
        }
        if (lk > 0) {
          group(canvas, opacity: math.min(1, lk * 3), () {
            canvas.save();
            canvas.translate(150, 118);
            canvas.scale(fx(back(lk), 3));
            canvas.drawCircle(Offset.zero, 15, fillP(P));
            canvas.drawCircle(Offset.zero, 15, strokeP(_white, 2));
            final w = strokeP(_white, 2.6, cap: StrokeCap.round);
            canvas.drawPath(
              svgPath('M-2 3L-5 6Q-8 9 -11 6Q-14 3 -11 0L-7 -4Q-4 -7 -1 -4'),
              w,
            );
            canvas.drawPath(
              svgPath('M2 -3L5 -6Q8 -9 11 -6Q14 -3 11 0L7 4Q4 7 1 4'),
              w,
            );
            canvas.drawPath(svgPath('M-3 3L3 -3'), w);
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
  }
}
