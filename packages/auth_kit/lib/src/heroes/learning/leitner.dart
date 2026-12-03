import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'kit.dart';
import 'tags.dart';

/// heroes/motifs/learning-2.js `learning-leitner`: a wooden Leitner box with
/// three compartments (new, learning, known) and your card standing in the
/// first. Each step lifts it out, flips it from the question to the tick and
/// moves it one compartment on; sending, it hangs over the last; you're in when
/// it drops into "known", the compartment glows gold and sparks fly
/// ("Remembered"). An error flips it back to the question, a box back.
class LearningLeitnerHero extends AuVectorHero {
  const LearningLeitnerHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _comp = [96.0, 150.0, 204.0];
  static final _white = hx('#ffffff');

  void _stand(Canvas canvas, double x, int n, Color tint) {
    for (var i = 0; i < n; i++) {
      canvas.save();
      canvas.translate(x - 18 + i * 6, 118 - (i % 2) * 3);
      canvas.rotate((-6 + i * 4) * math.pi / 180);
      canvas.drawRRect(rrect(-14, -24, 30, 40, 3), fillP(hx('#fbf9f4')));
      canvas.drawRRect(rrect(-14, -24, 30, 40, 3), strokeP(hx('#d9d2c4'), 1));
      canvas.drawRRect(rrect(-14, -24, 30, 6, 3), fillP(tint));
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    final V = l2Vivid(C), D = l2Deep(C);
    final stop = bad != null && bad != 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);

    l2Offline(canvas, f, () {
      // the shadow
      l2Blur(canvas, ell(150, 206, 118, 9), () {
        canvas.drawOval(
          ell(150, 206, 118, 9),
          blurred(fillP(const Color(0xFF000000), .22), 5),
        );
      });
      const wi = 'M48 104L66 88H234L252 104Z';
      canvas.drawPath(
        svgPath(wi),
        shaderP(
          lin(svgBox(wi), 0, 0, 0, 1, [(0, hx('#6e4826')), (1, hx('#94643a'))]),
        ),
      );
      canvas.drawRect(
        const Rect.fromLTWH(48, 104, 204, 10),
        fillP(hx('#7a5130')),
      );
      final ga = sp(done, .45, .8) * (.85 + .15 * math.sin(t * 2));
      if (ga > 0) {
        final r = ell(204, 104, 40, 34);
        canvas.drawOval(
          r,
          shaderP(
            rad(r, .5, .6, .6, [
              (0, so(hx('#ffd76a'), .95)),
              (1, so(hx('#ffd76a'), 0)),
            ]),
            ga,
          ),
        );
      }
      final tint = mix(V, .55, _white);
      _stand(canvas, _comp[0], 4, tint);
      _stand(canvas, _comp[1], 3, tint);
      _stand(canvas, _comp[2], 2, hx('#f1c75b'));

      // the card's place on the clock
      double px, py, pf;
      if (stop) {
        px = _comp[q >= .42 ? 1 : 0];
        py = 96;
        pf = 0;
      } else if (q < .42) {
        final k = sp(q, .12, .42);
        final lift = math.sin(math.pi * math.min(1, k));
        px = lerp(_comp[0], _comp[1], io(k));
        py = 96 - 50 * lift;
        pf = sp(k, .15, .6);
      } else if (q < .93) {
        final k = sp(q, .5, .85);
        px = lerp(_comp[1], _comp[2], io(k));
        py = 96 - 50 * eo(math.min(1, k * 1.6));
        pf = sp(k, .1, .6);
      } else {
        px = _comp[2];
        py = lerp(46, 96, eo(sp(done, 0, .55)));
        pf = 1;
      }
      final fl = math.cos(math.pi * pf);
      final hover = !stop && q > .86 && q < .95 ? 2 * math.sin(t * 3) : 0.0;
      final near = _comp[((px - 96) / 54 + .5).floor().clamp(0, 2)];
      canvas.save();
      canvas.translate(px, py + hover);
      canvas.rotate((px - near) * .12 * math.pi / 180);
      canvas.scale(1.32);
      if (erring(f)) {
        canvas.translate(
          0,
          kf(f.err, const [(0, 0), (.35, 8), (.7, -2), (1, 0)]),
        );
        canvas.rotate(
          kf(f.err, const [(0, 0), (.35, -14), (.7, 4), (1, 0)]) *
              math.pi /
              180,
        );
      } else {
        canvas.scale(math.max(.04, fl.abs()), 1);
      }
      canvas.save();
      canvas.translate(2, 4);
      canvas.drawRRect(
        rrect(-20, -28, 40, 56, 4),
        blurred(fillP(const Color(0xFF000000), .18), 2.2),
      );
      canvas.restore();
      final card = rrect(-20, -28, 40, 56, 4);
      canvas.drawRRect(
        card,
        shaderP(
          lin(card.outerRect, 0, 0, 1, 1, [(0, _white), (1, hx('#efeae0'))]),
        ),
      );
      canvas.drawRRect(card, strokeP(V, 2));
      canvas.drawRRect(rrect(-20, -28, 40, 9, 4), fillP(V));
      if (fl >= 0) {
        canvas.drawPath(
          svgPath('M-6 -6q0-8 7-8 7 0 7 6.5 0 4-5 6-2 1-2 4.5'),
          strokeP(D, 3.4, cap: StrokeCap.round),
        );
        canvas.drawCircle(const Offset(1, 10), 2.2, fillP(D));
      } else {
        canvas.drawPath(
          svgPath('M-9 1l6 6 12-13'),
          strokeP(
            l2Lum(C.ok) < .3 ? C.ok : hx('#1f8a4c'),
            4,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.drawPath(
          svgPath('M-10 16h20'),
          strokeP(hx('#c9c2b4'), 2, cap: StrokeCap.round),
        );
      }
      canvas.restore();

      // the front panel
      const wf = 'M40 110H260L252 190Q252 196 246 196H54Q48 196 48 190Z';
      canvas.drawPath(
        svgPath(wf),
        shaderP(
          lin(svgBox(wf), 0, 0, 0, 1, [
            (0, hx('#d9a76d')),
            (.5, hx('#c58f55')),
            (1, hx('#a8733f')),
          ]),
        ),
      );
      canvas.drawPath(svgPath('M40 110H260'), strokeP(hx('#f0c992'), 3));
      canvas.drawRRect(
        rrect(40, 104, 220, 7, 2),
        shaderP(
          lin(const Rect.fromLTWH(40, 104, 220, 7), 0, 0, 1, 0, [
            (0, hx('#e8bd86')),
            (1, hx('#d7a167')),
          ]),
        ),
      );
      final grain = strokeP(hx('#8d5d32'), 1.2, a: .35);
      for (final d in const [
        'M58 132q60-6 120 2t70 -4',
        'M56 160q70 6 130-2t62 4',
        'M60 180q50-4 110 2',
      ]) {
        canvas.drawPath(svgPath(d), grain);
      }
      canvas.drawPath(
        svgPath('M123 104V112M177 104V112'),
        strokeP(hx('#6b4423'), 3),
      );
      for (var i = 0; i < 3; i++) {
        final gold = i == 2;
        canvas.save();
        canvas.translate(_comp[i], 150);
        canvas.drawRRect(
          rrect(-17, -10, 34, 20, 4),
          fillP(hx(gold ? '#d7ad4a' : '#cfd2d6')),
        );
        canvas.drawRRect(rrect(-17, -10, 34, 20, 4), strokeP(hx('#7d6a4a'), 1));
        canvas.drawRRect(
          rrect(-14, -7, 28, 14, 2.5),
          fillP(hx(gold ? '#f4d77d' : '#eef0f2')),
        );
        for (var k = 0; k <= i; k++) {
          canvas.drawCircle(
            Offset((k - i / 2) * 7, 0),
            2.4,
            fillP(hx(gold ? '#6b4f14' : '#4f5560')),
          );
        }
        canvas.drawCircle(const Offset(-14, -7), 1.2, fillP(hx('#7d6a4a')));
        canvas.drawCircle(const Offset(14, -7), 1.2, fillP(hx('#7d6a4a')));
        canvas.restore();
      }
      canvas.drawPath(svgPath('M48 196H252'), strokeP(hx('#6b4423'), 2, a: .5));

      // the sparks out of the known compartment
      final sk = sp(done, .5, 1);
      final so2 = sk > 0 && sk < 1
          ? 1.0
          : sk >= 1
          ? .9
          : 0.0;
      if (so2 > 0) {
        group(canvas, opacity: so2, () {
          for (var i = 0; i < 8; i++) {
            final a = -math.pi / 2 + (i - 3.5) * .32, r = 14 + 46 * eo(sk);
            canvas.save();
            canvas.translate(204 + math.cos(a) * r, 96 + math.sin(a) * r * .9);
            canvas.scale(.5 + .8 * math.sin(math.pi * math.min(1, sk * 1.1)));
            canvas.drawPath(
              svgPath('M0 -5L1.4 -1.4 5 0 1.4 1.4 0 5-1.4 1.4-5 0-1.4-1.4Z'),
              fillP(i.isOdd ? hx('#ffd76a') : V),
            );
            canvas.restore();
          }
        });
      }
      l2Tags(
        canvas,
        f,
        'Remembered',
        150,
        16,
        sp(done, .3, 1),
        errorMs: errorMs,
      );
    });
  }
}
