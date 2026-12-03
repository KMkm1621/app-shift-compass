import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/shopping-2.js `shopping-flatpack`: an opened kraft box and an
/// Allen key in the brand colour. The chair builds itself as the form fills
/// (legs .18–.28, seat .34–.42, back .72–.85), the key turning at each joint;
/// sending, a last twist; in, the key drops, a rug rolls out and a cushion
/// lands ("Built"). An error lets the back fall askew; offline, grey.
class FlatpackHero extends AuVectorHero {
  const FlatpackHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const _joint = [
    (60.0, 172.0),
    (192.0, 152.0),
    (198.0, 142.0),
    (207.0, 100.0),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    final w1 = hx('#e2c497'), w2 = hx('#c9a26c'), w3 = hx('#a67c46');
    sceneRig(
      canvas,
      f,
      ok: 'Built',
      errorMs: errorMs,
      scene: (q, t, bad) {
        final b = bad != null;
        final kL = sp(q, .18, .28),
            kS = sp(q, .34, .42),
            kB = sp(q, .72, .85),
            s = sp(q, .95, 1);
        canvas.save();
        if (erring(f)) {
          canvas.translate(
            kf(sub(f, 420, 420), const [
              (0, 0),
              (.2, -6),
              (.4, 5),
              (.6, -3),
              (.8, 1.5),
              (1, 0),
            ]),
            0,
          );
        }
        canvas.translate(150, 206);
        canvas.scale(1.16);
        canvas.translate(-129, -206);
        void drop(
          double k,
          double h,
          void Function() draw, {
          void Function()? place,
        }) {
          final a = math.min(1.0, k * 3);
          if (a <= 0) return;
          canvas.save();
          if (place != null) {
            place();
          } else {
            canvas.translate(0, (1 - back(k)) * -h);
          }
          group(canvas, opacity: a, draw);
          canvas.restore();
        }

        canvas.drawOval(ell(129, 206, 118, 6), fillP(_black, .1));
        group(canvas, opacity: 1 - sp(kL, 0, .3), () {
          canvas.drawPath(
            svgPath('M44 176L36 140L41 139L50 176Z'),
            fillP(hx('#c9a26c')),
          );
          canvas.drawPath(
            svgPath('M56 176L60 134L65 135L62 176Z'),
            fillP(hx('#b48a55')),
          );
          canvas.drawPath(
            svgPath('M68 176L84 150L94 152L82 176Z'),
            fillP(hx('#e2c497')),
          );
        });
        // the box
        canvas.drawOval(ell(66, 203, 46, 4), fillP(_black, .18));
        canvas.drawPath(
          svgPath('M26 182L98 182L108 172L36 172Z'),
          fillP(hx('#e3c08d')),
        );
        const bf = 'M26 182H98V202H26Z';
        canvas.drawPath(
          svgPath(bf),
          shaderP(
            lin(svgBox(bf), 0, 0, 0, 1, [
              (0, hx('#d7b07c')),
              (1, hx('#b98d58')),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M98 182L108 172V192L98 202Z'),
          fillP(hx('#a98050')),
        );
        canvas.drawPath(
          svgPath('M26 182L14 166L38 166L36 172Z'),
          fillP(hx('#cfa772')),
        );
        canvas.drawPath(
          svgPath('M98 182L104 164L118 164L108 172Z'),
          fillP(hx('#c69d68')),
        );
        canvas.drawRRect(rrect(34, 174, 60, 4, 2), fillP(hx('#a77e4d'), .5));
        canvas.drawCircle(const Offset(62, 192), 5, strokeP(P, 2));
        canvas.drawPath(svgPath('M58 192h8'), strokeP(P, 2));
        // the rug
        final kr = b ? 0.0 : eo(sp(q, .95, 1));
        if (kr > 0) {
          canvas.save();
          scaleAbout(canvas, kr, .4 + .6 * kr, 171, 201);
          group(canvas, opacity: math.min(1.0, kr * 3), () {
            canvas.drawOval(
              ell(171, 201, 60, 9),
              fillP(mix(P, .55, hx('#f3ead9'))),
            );
            final r = ell(171, 201, 52, 7);
            // an SVG ellipse starts at (cx + rx, cy), clockwise
            final dp = Path()
              ..addArc(r, 0, math.pi)
              ..arcTo(r, math.pi, math.pi, false);
            canvas.drawPath(_dash(dp, 3), strokeP(_white, 1.2, a: .55));
          });
          canvas.restore();
        }
        canvas.drawOval(ell(171, 202, 44, 5), fillP(_black, .2 * kL));
        drop(kL, 46, () {
          canvas.drawPath(
            svgPath('M147 134L151 134L152 188L148 188Z'),
            fillP(w3),
          );
          canvas.drawPath(
            svgPath('M203 134L207 134L206 188L202 188Z'),
            fillP(w3),
          );
          canvas.drawPath(
            svgPath('M131 146L137 146L136 202L132 202Z'),
            fillP(w2),
          );
          canvas.drawPath(
            svgPath('M190 146L196 146L193 202L189 202Z'),
            fillP(w2),
          );
          canvas.drawPath(
            svgPath('M131 146L133 146L133 202L132 202Z'),
            fillP(_white, .35),
          );
        });
        drop(
          kS,
          40,
          () {
            canvas.drawPath(
              svgPath('M128 140L196 140L210 128L142 128Z'),
              fillP(w1),
            );
            canvas.drawPath(svgPath('M128 140H196V147H128Z'), fillP(w2));
            canvas.drawPath(
              svgPath('M196 140L210 128V135L196 147Z'),
              fillP(w3),
            );
            canvas.drawPath(
              svgPath('M130 139.5H195'),
              strokeP(_white, 1, a: .55),
            );
          },
          place: b && kS > 0
              ? () {
                  canvas.translate(0, 4);
                  rotateAbout(canvas, 5, 196, 140);
                }
              : null,
        );
        void backrest() {
          canvas.drawPath(
            svgPath('M143 128L148 128L150 74L145 74Z'),
            fillP(w2),
          );
          canvas.drawPath(
            svgPath('M204 128L209 128L210 74L205 74Z'),
            fillP(w3),
          );
          canvas.drawPath(
            svgPath('M143 78Q177 70 211 78L211 96Q177 88 143 96Z'),
            fillP(w1),
          );
          canvas.drawPath(
            svgPath('M143 78Q177 70 211 78'),
            strokeP(_white, 1.2, a: .6),
          );
          canvas.drawPath(svgPath('M143 96Q177 88 211 96'), strokeP(w3, 1.2));
        }

        if (b && kB > 0) {
          canvas.save();
          canvas.translate(-6, 26);
          rotateAbout(canvas, -16, 145, 128);
          backrest();
          canvas.restore();
        } else {
          drop(kB, 44, backrest);
        }
        drop(b ? 0 : s, 34, () {
          const cu =
              'M134 136Q133 125 148 124L196 124Q208 124 206 132Q204 139 192 139L140 140Q134 140 134 136Z';
          canvas.drawPath(
            svgPath(cu),
            shaderP(
              lin(svgBox(cu), 0, 0, 0, 1, [
                (0, mix(P, .75, _white)),
                (1, mix(P, .85, _black)),
              ]),
            ),
          );
          canvas.drawPath(
            svgPath('M142 128Q170 125 198 127'),
            strokeP(_white, 2, cap: StrokeCap.round, a: .45),
          );
          canvas.drawCircle(const Offset(170, 131), 1.6, fillP(_black, .25));
        });
        // the key
        final stage = kB > .5
            ? 3
            : kS > .5
            ? 2
            : kL > .5
            ? 1
            : 0;
        final (jx, jy) = _joint[stage];
        final twist = sp(q, .86, .92), fall = b ? 1.0 : s;
        final x = lerp(jx, 116, eo(fall)), y = lerp(jy, 203, eo(fall));
        final ang = stage == 0
            ? -20.0
            : -30 +
                  stage * 40 +
                  70 * twist +
                  (t != 0 && !b && q < .95 ? math.sin(t * 2.2) * 3 : 0);
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(lerp(ang, 90, eo(fall)) * math.pi / 180);
        final kp = svgPath('M0 0H16V-30');
        canvas.drawPath(
          kp,
          strokeP(
            mix(P, .8, _black),
            5.6,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.drawPath(
          kp,
          strokeP(P, 3.8, cap: StrokeCap.round, join: StrokeJoin.round),
        );
        canvas.drawPath(svgPath('M2-1H14'), strokeP(_white, 1, a: .5));
        canvas.restore();
        canvas.restore();
      },
    );
  }

  static Path _dash(Path p, double d) {
    final out = Path();
    for (final m in p.computeMetrics()) {
      for (var x = 0.0; x < m.length; x += 2 * d) {
        out.addPath(m.extractPath(x, math.min(x + d, m.length)), Offset.zero);
      }
    }
    return out;
  }
}
