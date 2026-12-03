import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/shopping-2.js `shopping-ringlight`: a phone in a ring light
/// on a tripod, the host's bottle on its screen. The ring lights arc by arc
/// and the stream sharpens as the form fills; sending, the ring burns full;
/// in, the LIVE chip lights, the viewer count ticks over and hearts float up
/// ("Front row"). An error kills two arcs in three and drops the screen to
/// static; offline, grey.
class RinglightHero extends AuVectorHero {
  const RinglightHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const _n = 24, _r = 66.0, _cx = 150.0, _cy = 98.0;

  static String _arc(int i) {
    String f2(double v) => v.toStringAsFixed(2);
    final a0 = (-90 + i * 15 + 1.6) * math.pi / 180,
        a1 = (-90 + i * 15 + 13.4) * math.pi / 180;
    return 'M${f2(_cx + _r * math.cos(a0))} ${f2(_cy + _r * math.sin(a0))}A$_r $_r 0 0 1 ${f2(_cx + _r * math.cos(a1))} ${f2(_cy + _r * math.sin(a1))}';
  }

  static final List<String> _arcs = [for (var i = 0; i < _n; i++) _arc(i)];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: 'Front row',
      y: 200,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final b = bad != null;
        final n = (_n * math.min(1, q / .85)).round(), s = sp(q, .95, 1);
        canvas.drawOval(ell(150, 207, 62, 5), fillP(_black, .3));
        canvas.drawPath(
          svgPath('M150 166L112 206M150 166L188 206M150 166L150 206'),
          strokeP(hx('#3b3742'), 3.6, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M150 166L112 206M150 166L150 206'),
          strokeP(_white, 1.2, cap: StrokeCap.round, a: .12),
        );
        canvas.drawRRect(rrect(146, 160, 8, 12, 2), fillP(hx('#2a2730')));
        canvas.drawCircle(
          const Offset(_cx, _cy),
          _r,
          strokeP(hx('#25222b'), 16),
        );
        canvas.drawCircle(
          const Offset(_cx, _cy),
          _r + 7.5,
          strokeP(_white, 1, a: .08),
        );
        final on = [
          for (var i = 0; i < _n; i++) b ? i % 3 == 0 && i < n : i < n,
        ];
        // the glow (blurred, σ 5; opacity .9, flickered by an error)
        final ga = erring(f)
            ? kf(sub(f, 420, 420), const [
                (0, .9),
                (.2, .1),
                (.4, .8),
                (.6, .15),
                (1, .9),
              ])
            : .9;
        if (on.any((x) => x)) {
          group(
            canvas,
            opacity: ga,
            image: ui.ImageFilter.blur(
              sigmaX: 5,
              sigmaY: 5,
              tileMode: TileMode.decal,
            ),
            () {
              final a = double.parse(
                (.55 + .45 * math.max(sp(q, .86, .9), s)).toStringAsFixed(2),
              );
              for (var i = 0; i < _n; i++) {
                if (on[i]) {
                  canvas.drawPath(
                    svgPath(_arcs[i]),
                    strokeP(hx('#ffe9c9'), 16, a: a),
                  );
                }
              }
            },
          );
        }
        for (var i = 0; i < _n; i++) {
          canvas.drawPath(
            svgPath(_arcs[i]),
            strokeP(on[i] ? hx('#fff4e2') : hx('#3a3641'), 10),
          );
        }
        canvas.drawPath(svgPath('M150 164V140'), strokeP(hx('#2a2730'), 4));
        canvas.drawRRect(rrect(123, 53, 54, 90, 9), fillP(hx('#141118')));
        canvas.drawRRect(rrect(123, 53, 54, 90, 9), strokeP(_white, 1, a: .14));
        // the screen (clip K)
        canvas.save();
        canvas.clipRRect(rrect(128, 58, 44, 80, 5));
        const scr = Rect.fromLTWH(128, 58, 44, 80);
        canvas.drawRect(
          scr,
          shaderP(
            lin(scr, 0, 0, 0, 1, [
              (0, mix(P, .3, hx('#2a1d34'))),
              (1, mix(P, .55, hx('#170f20'))),
            ]),
          ),
        );
        final sharp = b ? 0.0 : sp(q, .2, .85);
        final blur = double.parse(((1 - sharp) * 2.4).toStringAsFixed(2));
        group(
          canvas,
          opacity: .35 + .65 * sharp,
          image: blur > 0
              ? ui.ImageFilter.blur(
                  sigmaX: blur,
                  sigmaY: blur,
                  tileMode: TileMode.decal,
                )
              : null,
          () {
            canvas.drawOval(ell(150, 122, 16, 4), fillP(_black, .3));
            canvas.drawPath(
              svgPath('M134 120h32v8h-32z'),
              fillP(mix(P, .25, hx('#d9cfe0'))),
            );
            canvas.drawOval(
              ell(150, 120, 16, 4),
              fillP(mix(P, .15, hx('#f2ecf5'))),
            );
            final bt = rrect(141, 94, 18, 25, 4);
            canvas.drawRRect(
              bt,
              shaderP(
                lin(bt.outerRect, 0, 0, 1, 0, [
                  (0, mix(P, .6, _white)),
                  (.5, P),
                  (1, mix(P, .55, _black)),
                ]),
              ),
            );
            canvas.drawRRect(rrect(146, 86, 8, 9, 1.5), fillP(hx('#d8c08a')));
            canvas.drawRRect(rrect(143.5, 97, 3, 18, 1.5), fillP(_white, .45));
          },
        );
        if (b) canvas.drawRect(scr, fillP(hx('#6b6773'), .75));
        group(canvas, opacity: b ? 0 : s, () {
          canvas.drawRRect(rrect(131, 62, 19, 9, 2), fillP(hx('#ff2d55')));
          svgText(
            canvas,
            'LIVE',
            140.5,
            69,
            size: 6.5,
            weight: 800,
            anchor: 'middle',
          );
        });
        canvas.drawRRect(rrect(153, 62, 16, 9, 2), fillP(_black, .35));
        canvas.drawCircle(const Offset(157.5, 66.5), 1.8, fillP(_white));
        canvas.drawRRect(
          rrect(161, 65, 3 + 6 * (b ? 0 : sp(q, .3, 1)), 3, 1),
          fillP(_white),
        );
        canvas.restore();
        // the hearts
        const xs = [214.0, 228.0, 206.0, 236.0], ys = [120.0, 98.0, 84.0, 70.0];
        for (var i = 0; i < 4; i++) {
          final k = b ? 0.0 : sp(q, .95 + i * .01, 1);
          final drift = t != 0 ? math.sin(t * 1.8 + i * 1.7) * 3 : 0.0;
          final loop = t != 0 ? ((t * 16 + i * 17) % 40) * s : 0.0;
          final a = k > 0 ? math.min(1.0, k * 4) * (1 - loop / 40) : 0.0;
          if (a <= 0) continue;
          final y = ys[i] + 30 * (1 - eo(k)) - loop;
          final sc = (1.2 + .25 * (i % 2)) * back(math.min(1.0, k * 1.4));
          canvas.save();
          canvas.translate(xs[i] + drift, y);
          canvas.scale(sc);
          group(canvas, opacity: a, () {
            const h = 'M0 4C-6-1-4.5-6.5 0-3C4.5-6.5 6-1 0 4Z';
            canvas.drawPath(svgPath(h), fillP(i.isOdd ? hx('#ff6b8b') : P));
            canvas.drawPath(svgPath(h), strokeP(_white, .6, a: .5));
          });
          canvas.restore();
        }
      },
    );
  }
}
