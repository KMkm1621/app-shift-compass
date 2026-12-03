import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/shopping-2.js `shopping-pendant`: a brass-rimmed dome pendant
/// in the brand colour over a stone plinth, a bud vase and a bare branch. The
/// filament catches (.15–.4), a halo forms (.4–.6), a cone of light finds the
/// vase (.6–.85); sending, the bulb swells; in, the light floods the plinth
/// and the branch blossoms ("Welcome in"). An error puts the lamp out and
/// swings it; offline, grey.
class PendantHero extends AuVectorHero {
  const PendantHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    final cord = mix(C.ink, .3, hx('#26221e'));
    sceneRig(
      canvas,
      f,
      ok: 'Welcome in',
      x: 236,
      y: 112,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final s = sp(q, .95, 1), hold = sp(q, .86, .9);
        final f1 = sp(q, .15, .4), f2 = sp(q, .4, .6), f3 = sp(q, .6, .85);
        final b = bad != null;
        final L = b ? 0.0 : math.min(1.0, .3 * f2 + .35 * f3 + .35 * s);
        // the pool and the cone
        final poolA = b ? 0.0 : .35 * f3 + .65 * s;
        if (poolA > 0) {
          final r = ell(150, 205, 112, 14);
          canvas.drawOval(
            r,
            shaderP(
              rad(r, .5, .5, .5, [
                (0, so(hx('#ffd98a'), .55)),
                (1, so(hx('#ffd98a'), 0)),
              ]),
              poolA,
            ),
          );
        }
        final coneA = b ? 0.0 : .5 * f3 + .5 * s;
        if (coneA > 0) {
          const d = 'M116 84L184 84L238 205L62 205Z';
          canvas.drawPath(
            svgPath(d),
            shaderP(
              lin(svgBox(d), 0, 0, 0, 1, [
                (0, so(hx('#ffe3a6'), .62)),
                (1, so(hx('#ffd27e'), .04)),
              ]),
              coneA,
            ),
          );
        }
        canvas.drawOval(ell(150, 207, 60, 5.5), fillP(_black, .3));
        // the plinth, the vase and the branch (brightness follows the light)
        final br = ((.42 + .58 * L) * 1000).round() / 1000;
        group(canvas, filter: CssFx.of([CssFx.brightness(br)]), () {
          canvas.drawPath(
            svgPath('M110 150L190 150L184 143L116 143Z'),
            fillP(hx('#ebe5db')),
          );
          const pl = Rect.fromLTWH(114, 150, 72, 57);
          canvas.drawRect(
            pl,
            shaderP(
              lin(pl, 0, 0, 0, 1, [(0, hx('#dcd5ca')), (1, hx('#a59d91'))]),
            ),
          );
          canvas.drawRect(
            const Rect.fromLTWH(172, 150, 14, 57),
            fillP(_black, .12),
          );
          canvas.drawPath(svgPath('M110 150H190'), strokeP(_white, 1, a: .5));
          canvas.drawOval(ell(150, 146.5, 15, 2.4), fillP(_black, .22));
          final bp = strokeP(hx('#5c4a38'), 1.7, cap: StrokeCap.round);
          for (final d in const [
            'M150 98Q147 80 136 62',
            'M148 84Q158 74 168 70',
            'M141 72Q134 68 128 70',
            'M158 77Q160 68 158 60',
          ]) {
            canvas.drawPath(svgPath(d), bp);
          }
          final bloom = mix(P, .35, hx('#ffe6ee'));
          for (final (i, (x, y)) in const [
            (136.0, 62.0),
            (168.0, 70.0),
            (128.0, 70.0),
            (158.0, 60.0),
            (146.0, 76.0),
          ].indexed) {
            final k = sp(s, i * .12, .52 + i * .12);
            final sc = ((back(k) * (b ? 0 : 1)) * 1000).round() / 1000;
            if (sc == 0) continue;
            canvas.save();
            canvas.translate(x, y);
            canvas.scale(sc);
            canvas.drawCircle(Offset.zero, 3.6, fillP(bloom));
            canvas.drawCircle(Offset.zero, 1.4, fillP(hx('#e7b04f')));
            canvas.restore();
          }
          const vase =
              'M139 146Q131 140 132 128Q133 114 146 108L146 100L144 97L156 97L154 100L154 108Q167 114 168 128Q169 140 161 146Z';
          canvas.drawPath(
            svgPath(vase),
            shaderP(
              lin(svgBox(vase), 0, 0, 1, 0, [
                (0, hx('#f6efe4')),
                (.55, hx('#e2d6c4')),
                (1, hx('#a99a85')),
              ]),
            ),
          );
          canvas.drawPath(
            svgPath('M138 134Q137 119 146 112'),
            strokeP(_white, 2.4, cap: StrokeCap.round, a: .7),
          );
          final gs =
              ((b ? 0 : math.sin(math.pi * sp(q, .965, 1)) * 1.1) * 1000)
                  .round() /
              1000;
          if (gs != 0) {
            canvas.save();
            canvas.translate(162, 116);
            canvas.scale(gs);
            canvas.drawPath(
              svgPath('M0-6L1.4-1.4L6 0L1.4 1.4L0 6L-1.4 1.4L-6 0L-1.4-1.4Z'),
              fillP(_white),
            );
            canvas.restore();
          }
        });
        // the lamp: sways on its cord; an error swings it (the WAAPI rotate replaces the attribute)
        canvas.save();
        var sway = b
            ? 3.5
            : t != 0
            ? math.sin(t * .9) * .8
            : 0.0;
        if (erring(f)) {
          sway = kf(sub(f, 440, 440), const [
            (0, 3.5),
            (.35, -5),
            (.7, 5.5),
            (1, 3.5),
          ]);
        } else {
          sway = (sway * 100).round() / 100;
        }
        rotateAbout(canvas, sway, 150, -30);
        canvas.drawPath(svgPath('M150 -30V42'), strokeP(cord, 1.6));
        canvas.drawRRect(
          rrect(145, 35, 10, 9, 2),
          fillP(mix(P, .4, hx('#b8893c'))),
        );
        final glowA = b
            ? 0.0
            : .35 * f1 +
                  .35 * f2 +
                  .15 * hold +
                  .15 * s +
                  (t != 0 ? math.sin(t * 3) * .03 * f1 : 0);
        if (glowA > 0) {
          final r = ell(150, 86, 46, 46);
          canvas.drawOval(
            r,
            shaderP(
              rad(r, .5, .5, .5, [
                (0, so(hx('#fff2cf'), .95)),
                (.35, so(hx('#ffd27e'), .5)),
                (1, so(hx('#ffc35a'), 0)),
              ]),
              glowA,
            ),
          );
        }
        const dome = 'M107 80Q107 46 150 42Q193 46 193 80Z';
        canvas.drawPath(
          svgPath(dome),
          shaderP(
            lin(svgBox(dome), 0, 0, 1, .3, [
              (0, mix(P, .7, _white)),
              (.45, P),
              (1, mix(P, .5, _black)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M117 70Q120 53 139 47'),
          strokeP(_white, 3, cap: StrokeCap.round, a: .38),
        );
        canvas.drawOval(
          ell(150, 80, 43, 6.5),
          fillP(mix(P, .4, hx('#b8893c'))),
        );
        canvas.drawOval(ell(150, 80.6, 39, 4.6), fillP(hx('#2b2119')));
        canvas.drawOval(
          ell(150, 80.6, 39, 4.6),
          fillP(hx('#ffe8b4'), b ? 0 : .2 * f1 + .5 * f2 + .3 * s),
        );
        canvas.drawCircle(const Offset(150, 83), 6, fillP(hx('#6f604f')));
        canvas.drawCircle(
          const Offset(150, 83),
          6,
          fillP(
            hx('#fff3d3'),
            b ? 0 : .3 * f1 + .5 * f2 + .2 * math.max(hold, s),
          ),
        );
        canvas.drawPath(
          svgPath('M146.5 83.5l1.2-2.2 1.2 2.2 1.2-2.2 1.2 2.2 1.2-2.2'),
          strokeP(hx('#ff9e3d'), 1.1, a: b ? 0 : f1),
        );
        canvas.restore();
      },
    );
  }
}
