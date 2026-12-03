import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health-2.js `health-bottle`: a clear water bottle with the
/// day's times down its side. Each step fills it to the next mark; sending it
/// fizzes; in, the cap twists on ("Streak kept"). An error sloshes the water
/// down and leaves the cap off.
class BottleHero extends AuVectorHero {
  const BottleHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const _body =
      'M120 80Q120 70 130 68L170 68Q180 70 180 80L182 188Q182 200 170 200L130 200Q118 200 118 188Z';
  static const _marks = [
    (180.0, '8'),
    (150.0, '11'),
    (120.0, '2'),
    (92.0, '5'),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    final edge = mix(C.ink, .35, const Color(0xFF9FB4C4));
    sceneRig(
      canvas,
      f,
      ok: 'Streak kept',
      y: 220,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        if (erring(f)) {
          canvas.translate(
            kf(f.err, const [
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
        final fr = math.min(q, .85) / .85,
            s = sp(q, .95, 1),
            fizz = sp(q, .86, .92);
        var lvl = lerp(194, 80, .1 + .9 * fr) - 4 * s;
        if (bad != null) lvl = math.max(lvl, 150);
        final tilt = bad != null
            ? 4.0
            : t != 0
            ? math.sin(t * 1.3) * 1.4
            : 0.0;

        canvas.drawOval(ell(150, 204, 44, 5), fillP(_k, .18));
        final body = svgPath(_body);
        canvas.drawPath(body, fillP(_w, .35));
        canvas.save();
        canvas.clipPath(body);
        final water = Path()
          ..moveTo(100, lvl + tilt)
          ..lineTo(200, lvl - tilt)
          ..lineTo(200, 210)
          ..lineTo(100, 210)
          ..close();
        canvas.drawPath(
          water,
          shaderP(
            lin(water.getBounds(), 0, 0, 1, 0, const [
              (0, Color(0xFF8FDCFF)),
              (.6, Color(0xFF46B3EC)),
              (1, Color(0xFF2789C8)),
            ]),
          ),
        );
        final surf = Path()
          ..moveTo(100, lvl + tilt)
          ..lineTo(200, lvl - tilt)
          ..lineTo(200, lvl - tilt + 3)
          ..lineTo(100, lvl + tilt + 3)
          ..close();
        canvas.drawPath(surf, fillP(const Color(0xFFBFEAFF), .9));
        if (bad == null) {
          final span = 200 - lvl;
          for (final (x, i) in const [
            (134.0, 0),
            (160.0, 1),
            (146.0, 2),
            (170.0, 3),
            (128.0, 4),
          ]) {
            final ph = t != 0
                ? ((t * (.25 + .08 * i) + i * .21) % 1)
                : (i * .2 + .1);
            final y = 198 - ph * span * (.6 + .4 * math.max(fizz, s));
            final o = (.4 + .6 * math.max(fizz, s)) * (span > 12 ? 1 : 0);
            if (o <= 0) continue;
            canvas.drawCircle(
              Offset(x, fx(y, 2)),
              2.0 + (i % 3),
              fillP(_w, .7 * o),
            );
          }
        }
        canvas.restore();
        canvas.drawPath(body, strokeP(edge, 2, a: .8));
        canvas.drawLine(
          const Offset(126, 84),
          const Offset(126, 188),
          strokeP(_w, 4, cap: StrokeCap.round, a: .75),
        );
        canvas.drawLine(
          const Offset(174, 90),
          const Offset(174, 140),
          strokeP(_w, 2.4, cap: StrokeCap.round, a: .35),
        );
        for (final (y, l) in _marks) {
          canvas.drawLine(
            Offset(118, y),
            Offset(108, y),
            strokeP(C.muted, 1.8, cap: StrokeCap.round),
          );
          svgText(
            canvas,
            l,
            104,
            y + 4,
            size: 11,
            color: C.muted,
            anchor: 'end',
          );
        }
        final neck = rrect(128, 58, 44, 12, 3);
        canvas.drawRRect(neck, fillP(_w, .5));
        canvas.drawRRect(neck, strokeP(edge, 1.6, a: .8));
        // the cap
        final on = bad != null ? 0.0 : eo(sp(q, .9, 1));
        final cx = lerp(62, 0, on),
            cy = lerp(118, 0, on) - 10 * sp(q, .86, .9) * (1 - on),
            rot = lerp(-24, 0, on);
        canvas.save();
        canvas.translate(fx(cx, 2), fx(cy, 2));
        rotateAbout(canvas, fx(rot, 2), 150, 45);
        List<(double, Color)> k() => [
          (0, mix(P, .7, _w)),
          (.5, P),
          (1, mix(P, .65, _k)),
        ];
        const capR = Rect.fromLTWH(124, 30, 52, 30);
        canvas.drawRRect(
          RRect.fromRectAndRadius(capR, const Radius.circular(7)),
          shaderP(lin(capR, 0, 0, 1, 0, k())),
        );
        final rib = fx((s * 16) % 8, 2);
        for (final x in const [134.0, 142.0, 150.0, 158.0, 166.0]) {
          canvas.drawLine(
            Offset(x + rib, 34),
            Offset(x + rib, 56),
            strokeP(_k, 2, a: .15),
          );
        }
        canvas.drawLine(
          const Offset(128, 33),
          const Offset(172, 33),
          strokeP(_w, 1.4, cap: StrokeCap.round, a: .5),
        );
        const loopR = Rect.fromLTWH(140, 20, 20, 12);
        canvas.drawRRect(
          RRect.fromRectAndRadius(loopR, const Radius.circular(6)),
          strokeP(_w, 4)..shader = lin(loopR, 0, 0, 1, 0, k()),
        );
        canvas.restore();
        // sparkles
        final sk = sp(s, .4, 1);
        if (bad == null && sk > 0) {
          final sc = fx(.6 + .4 * back(sk), 3);
          canvas.save();
          scaleAbout(canvas, sc, sc, 150, 110);
          group(canvas, opacity: sk, () {
            for (final (x, y) in const [
              (96.0, 60.0),
              (204.0, 72.0),
              (212.0, 150.0),
              (90.0, 140.0),
            ]) {
              final p = Path()
                ..moveTo(x, y - 6)
                ..lineTo(x + 1.5, y - 1.5)
                ..lineTo(x + 6, y)
                ..lineTo(x + 1.5, y + 1.5)
                ..lineTo(x, y + 6)
                ..lineTo(x - 1.5, y + 1.5)
                ..lineTo(x - 6, y)
                ..lineTo(x - 1.5, y - 1.5)
                ..close();
              canvas.drawPath(p, fillP(P));
            }
          });
          canvas.restore();
        }
        canvas.restore();
      },
    );
  }
}
