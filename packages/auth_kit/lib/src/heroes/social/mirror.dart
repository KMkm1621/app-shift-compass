import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social-2.js `social-mirror`: a dressing-room mirror ringed
/// with 13 bulbs, its frame in the brand colour, a brush cup and a mic on the
/// counter. Each step of the form lights more bulbs (an even spread round the
/// frame); sending, they hum brighter; when you are in every bulb is on, the
/// glass catches the light and a gold star lands ("You're on"). An error
/// blows all but two bulbs (one flickers).
class SocialMirrorHero extends AuVectorHero {
  const SocialMirrorHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static final List<Offset> _b = [
    for (var i = 0; i < 5; i++) Offset(96.0 + i * 27, 34),
    for (var i = 0; i < 4; i++) Offset(216, 58.0 + i * 26),
    for (var i = 0; i < 4; i++) Offset(84, 58.0 + i * 26),
  ];
  // [0..12].sort((a, b) => a % 5 - b % 5 || a - b)
  static const _order = [0, 5, 10, 1, 6, 11, 2, 7, 12, 3, 8, 4, 9];
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame fr) {
    final C = fr.colors, P = C.primary;
    sceneRig(
      canvas,
      fr,
      ok: "You're on",
      y: 96,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        canvas.translate(socialJolt(fr), 0);
        final f = math.min(q, .85) / .85,
            send = sp(q, .86, .92),
            s = sp(q, .95, 1),
            n = (13 * f).round();
        final bOp = List<double>.filled(13, 0),
            hOp = List<double>.filled(13, 0);
        for (final (k, bi) in _order.indexed) {
          double on = k < n ? 1 : 0;
          if (bad != null) {
            on = bi == 2
                ? (t != 0 ? (math.sin(t * 17) > .3 ? 1 : .2) : .6)
                : bi == 7
                ? 1
                : 0;
          }
          final hum = t != 0 ? .9 + math.sin(t * 6 + k) * .1 * send : 1.0;
          bOp[bi] = on * (on < 1 ? 1 : hum);
          hOp[bi] = on * (.55 + .45 * math.max(send, s));
        }

        canvas.drawOval(ell(150, 204, 120, 7), fillP(_black, .28));
        const frame = Rect.fromLTWH(74, 24, 152, 140);
        canvas.drawRRect(
          rrect(74, 24, 152, 140, 12),
          shaderP(
            lin(frame, 0, 0, 1, 1, [
              (0, mix(P, .7, _white)),
              (.5, P),
              (1, mix(P, .55, _black)),
            ]),
          ),
        );
        const glass = Rect.fromLTWH(92, 46, 116, 114);
        canvas.drawRRect(
          rrect(92, 46, 116, 114, 4),
          shaderP(
            lin(glass, 0, 0, 1, 1, [
              (0, hx('#9fb0c4')),
              (.6, hx('#5d6c80')),
              (1, hx('#3a4556')),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M100 150L150 50H172L122 150Z'),
          fillP(_white, .12),
        );
        canvas.drawPath(
          svgPath('M134 150L178 62H186L142 150Z'),
          fillP(_white, .08),
        );
        final lit = bad != null ? 0.0 : .06 * f + .16 * s;
        if (lit > 0) {
          canvas.drawRRect(
            rrect(92, 46, 116, 114, 4),
            fillP(hx('#ffe9b0'), lit),
          );
        }
        canvas.save();
        canvas.translate(110, 132);
        canvas.rotate(-8 * math.pi / 180);
        canvas.drawRRect(rrect(-12, -14, 24, 28, 1), fillP(hx('#fbfaf6')));
        canvas.drawRect(
          const Rect.fromLTWH(-9, -11, 18, 16),
          fillP(mix(P, .4, hx('#6a7d95'))),
        );
        canvas.restore();
        canvas.drawPath(
          svgPath('M76 26H224'),
          strokeP(_white, 1.4, cap: StrokeCap.round, a: .4),
        );

        // the bulbs (halo, socket, bulb, glint — in that order, bulb by bulb)
        for (var i = 0; i < 13; i++) {
          final c = _b[i];
          if (hOp[i] > 0) {
            final r = Rect.fromCircle(center: c, radius: 16);
            canvas.drawCircle(
              c,
              16,
              shaderP(
                rad(r, .5, .5, .5, [
                  (0, so(hx('#ffe9b0'), .9)),
                  (1, so(hx('#ffe9b0'), 0)),
                ]),
                hOp[i],
              ),
            );
          }
          canvas.drawCircle(c, 6.2, fillP(hx('#6d645c')));
          if (bOp[i] > 0) {
            canvas.drawCircle(c, 6.2, fillP(hx('#fff4cf'), bOp[i]));
          }
          canvas.drawCircle(c.translate(-2, -2), 1.8, fillP(_white, .6));
        }

        // the counter
        canvas.drawPath(
          svgPath('M40 166H260L270 176H30Z'),
          fillP(hx('#c59b6f')),
        );
        const wood = 'M30 176H270V206H30Z';
        canvas.drawPath(
          svgPath(wood),
          shaderP(
            lin(svgBox(wood), 0, 0, 0, 1, [
              (0, hx('#b98a5e')),
              (1, hx('#7d5536')),
            ]),
          ),
        );
        canvas.drawPath(svgPath('M40 166H260'), strokeP(_white, 1, a: .4));
        // the brush cup
        canvas.save();
        canvas.translate(70, 166);
        canvas.drawPath(
          svgPath('M-10 0L-12 -22H12L10 0Z'),
          fillP(hx('#e9e2d8')),
        );
        canvas.drawPath(
          svgPath('M-4 -22L-8 -46M2 -22L4 -50M6 -22L14 -42'),
          strokeP(hx('#3a2c25'), 2.4, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M-8 -46L-10 -54M4 -50L4 -58M14 -42L18 -48'),
          strokeP(mix(P, .6, hx('#e3b9a0')), 4, cap: StrokeCap.round),
        );
        canvas.restore();
        // the mic
        canvas.save();
        canvas.translate(222, 162);
        canvas.rotate(-18 * math.pi / 180);
        canvas.drawRRect(rrect(-4, -4, 34, 8, 4), fillP(hx('#2a2a2f')));
        canvas.drawCircle(const Offset(-7, 0), 9, fillP(hx('#8b8f98')));
        canvas.drawPath(
          dashed(svgEllipsePath(-7, 0, 9, 9), 2, 2),
          strokeP(hx('#5c6068'), 2),
        );
        canvas.drawPath(
          svgPath('M-12 -4Q-8 -8 -3 -6'),
          strokeP(_white, 1.4, a: .6),
        );
        canvas.restore();

        // the star
        final k = bad != null ? 0.0 : sp(s, .3, 1);
        if (k > 0) {
          group(canvas, opacity: math.min(1, k * 3), () {
            canvas.save();
            canvas.translate(184, 74);
            canvas.rotate(fx(-40 * (1 - k), 1) * math.pi / 180);
            canvas.scale(fx(back(k) * 1.15, 3));
            final star = svgPath(
              'M0 -16L4.7 -6.5L15.2 -4.9L7.6 2.5L9.4 13L0 8L-9.4 13L-7.6 2.5L-15.2 -4.9L-4.7 -6.5Z',
            );
            canvas.drawPath(star, fillP(hx('#f6c444')));
            canvas.drawPath(star, strokeP(_white, 2, join: StrokeJoin.round));
            canvas.drawPath(
              svgPath('M-3 -6L0 -11'),
              strokeP(_white, 1.6, cap: StrokeCap.round, a: .7),
            );
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
  }
}
