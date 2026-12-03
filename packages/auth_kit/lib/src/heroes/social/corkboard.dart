import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social-2.js `social-corkboard`: a cork board in a wooden
/// frame. The week's flyers are pinned up one by one as the form fills (a gig,
/// a market, a film night); sending, your ticket in the brand colour hovers in
/// front; when you are in it is pinned in the middle and red thread runs to
/// each flyer ("Going"). An error lets the last flyer hang by one pin.
class SocialCorkboardHero extends AuVectorHero {
  const SocialCorkboardHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _fl = [
    (88.0, 80.0, -7.0, '#ffcd3c', 'sun'),
    (212.0, 78.0, 6.0, '#4fb3a9', 'tent'),
    (96.0, 156.0, 5.0, '#f07a5a', 'film'),
  ];
  static const _pins = ['#e5484d', '#3d7be0', '#2fa36b'];
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  void _pin(Canvas canvas, Color col) {
    canvas.drawOval(ell(1, 3, 4, 2), fillP(_black, .25));
    canvas.drawCircle(Offset.zero, 4.4, fillP(col));
    canvas.drawCircle(const Offset(-1.4, -1.4), 1.4, fillP(_white, .7));
  }

  void _art(Canvas canvas, String k) {
    final line = strokeP(_white, 3, cap: StrokeCap.round, a: .8);
    switch (k) {
      case 'sun':
        canvas.drawCircle(const Offset(0, -6), 9, fillP(_white, .85));
        canvas.drawPath(svgPath('M-16 14H16M-12 20H6'), line);
      case 'tent':
        canvas.drawPath(svgPath('M-14 6L0 -14L14 6Z'), fillP(_white, .85));
        canvas.drawPath(svgPath('M-16 14H16M-10 20H10'), line);
      default:
        canvas.drawRRect(rrect(-12, -14, 24, 18, 2), fillP(_white, .85));
        canvas.drawPath(svgPath('M-4 -9L5 -5L-4 -1Z'), fillP(hx('#f07a5a')));
        canvas.drawPath(svgPath('M-16 14H16'), line);
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame fr) {
    final C = fr.colors, P = C.primary;
    sceneRig(
      canvas,
      fr,
      ok: 'Going',
      y: 16,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        canvas.translate(socialJolt(fr), 0);
        final f = 3 * math.min(q, .85) / .85,
            hov = sp(q, .86, .92),
            s = sp(q, .95, 1);

        canvas.drawOval(ell(150, 210, 120, 6), fillP(_black, .15));
        canvas.drawRRect(rrect(28, 22, 244, 186, 8), fillP(hx('#9a6a3c')));
        canvas.drawRRect(rrect(28, 22, 244, 186, 8), strokeP(hx('#c99a66'), 2));
        // the cork: a 9 × 9 userSpaceOnUse pattern
        canvas.save();
        canvas.clipRRect(rrect(40, 34, 220, 162, 3));
        canvas.drawRect(
          const Rect.fromLTWH(40, 34, 220, 162),
          fillP(hx('#d6a46a')),
        );
        final a = fillP(hx('#b98447')),
            b = fillP(hx('#e7bd86')),
            c = fillP(hx('#a97a40'));
        for (var x = 36.0; x < 261; x += 9) {
          for (var y = 27.0; y < 198; y += 9) {
            canvas.drawCircle(Offset(x + 2, y + 3), .9, a);
            canvas.drawCircle(Offset(x + 6.5, y + 7), .7, b);
            canvas.drawCircle(Offset(x + 7, y + 2), .6, c);
          }
        }
        canvas.restore();
        canvas.drawRRect(
          rrect(40, 34, 220, 162, 3),
          strokeP(_black, 3, a: .18),
        );

        // the flyers
        for (var i = 0; i < 3; i++) {
          final (x, y, r, col, k0) = _fl[i];
          final k = sp(f, i.toDouble(), i + .95);
          if (k <= 0) continue;
          group(canvas, opacity: math.min(1, k * 3), () {
            canvas.save();
            if (bad != null && i == 2) {
              canvas.translate(x - 20, y - 26);
              canvas.rotate(38 * math.pi / 180);
              canvas.translate(20, 26);
            } else {
              canvas.translate(x, fx(y - 30 * (1 - back(k)), 2));
              canvas.rotate(fx(r + 14 * (1 - k), 2) * math.pi / 180);
            }
            canvas.scale(1.22);
            canvas.drawRRect(rrect(-25, -28, 54, 66, 2), fillP(_black, .18));
            canvas.drawRRect(rrect(-27, -32, 54, 66, 2), fillP(hx(col)));
            _art(canvas, k0);
            canvas.translate(0, -26);
            _pin(canvas, hx(_pins[i]));
            canvas.restore();
          });
        }

        // the red thread
        final th = strokeP(hx('#d2333f'), 1.6, cap: StrokeCap.round);
        for (var i = 0; i < 3; i++) {
          final (x, y, _, _, _) = _fl[i];
          final v = fx(
            bad != null ? 0 : eo(sp(s, .4 + i * .1, .8 + i * .07)),
            4,
          );
          if (v > 0) canvas.drawPath(lineTo01(168, 94, x, y - 32, v), th);
        }

        // your ticket: hovers in front while it sends, then is pinned in the middle
        final pinK = eo(s), lift = bad != null ? 0.0 : hov * (1 - pinK);
        final m = math.max(hov, s);
        final x = lerp(196, 162, m),
            y =
                lerp(150, 116, m) -
                6 * lift +
                (t != 0 ? math.sin(t * 2) * 1.6 * lift : 0);
        final sh = .2 * lift;
        if (sh > 0) {
          canvas.drawOval(
            ell(fx(x + 4, 2), fx(y + 30, 2), 40, 8),
            fillP(_black, sh),
          );
        }
        if (bad == null && m > 0) {
          canvas.save();
          canvas.translate(fx(x, 2), fx(y, 2));
          canvas.scale(fx(1 + .14 * lift, 3));
          canvas.save();
          canvas.rotate(-6 * math.pi / 180);
          const tix =
              'M-44 -22H44V-6A6 6 0 0 0 44 6V22H-44V6A6 6 0 0 0 -44 -6Z';
          canvas.drawPath(
            svgPath(tix),
            shaderP(
              lin(svgBox(tix), 0, 0, 1, 1, [
                (0, mix(P, .75, _white)),
                (1, mix(P, .85, _black)),
              ]),
            ),
          );
          canvas.drawPath(
            dashed(svgPath('M18 -20V20'), 3, 3),
            strokeP(_white, 1, a: .6),
          );
          canvas.drawRRect(rrect(-34, -12, 40, 6, 3), fillP(_white));
          canvas.drawRRect(rrect(-34, 0, 28, 4, 2), fillP(_white, .7));
          canvas.drawRRect(rrect(-34, 9, 20, 4, 2), fillP(_white, .7));
          canvas.drawPath(
            svgPath(
              'M30 -6L32 -1.5L37 -1L33 2.4L34.4 7.4L30 4.6L25.6 7.4L27 2.4L23 -1L28 -1.5Z',
            ),
            fillP(_white),
          );
          canvas.drawPath(svgPath('M-42 -21H42'), strokeP(_white, 1, a: .4));
          canvas.restore();
          final pk = sp(s, .3, .5);
          if (pk > 0) {
            group(canvas, opacity: pk, () {
              canvas.save();
              canvas.translate(6, -22);
              _pin(canvas, hx('#d2333f'));
              canvas.restore();
            });
          }
          canvas.restore();
        }
        canvas.restore();
      },
    );
  }
}
