import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health-2.js `health-mat`: a yoga mat rolled on a wooden floor
/// by an arched window. It unrolls in three pushes as the form fills; sending,
/// the window light warms across it; in, it lies flat, a cork block settles and
/// a ring of breath spreads ("Breathe"). An error rolls it halfway back.
class MatHero extends AuVectorHero {
  const MatHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const double _fx = 34, _fy = 184, _dx = 34, _dy = -32, _len = 206;

  void _masked(Canvas canvas) {
    canvas.saveLayer(null, Paint());
    const floor = 'M0 136H300V214H0Z';
    canvas.drawPath(
      svgPath(floor),
      shaderP(
        lin(svgBox(floor), 0, 0, 0, 1, const [
          (0, Color(0xFFE8D3B4)),
          (1, Color(0xFFD1B48B)),
        ]),
      ),
    );
    const grain = Color(0xFFB9976A);
    for (final y in const [150.0, 166.0, 184.0, 204.0]) {
      canvas.drawLine(Offset(0, y), Offset(300, y), strokeP(grain, 1, a: .35));
    }
    for (final (x, a, b) in const [
      (60.0, 150.0, 166.0),
      (190.0, 166.0, 184.0),
      (120.0, 184.0, 204.0),
      (250.0, 150.0, 166.0),
    ]) {
      canvas.drawLine(Offset(x, a), Offset(x, b), strokeP(grain, 1, a: .3));
    }
    canvas.drawLine(
      const Offset(0, 136),
      const Offset(300, 136),
      strokeP(const Color(0xFFA88457), 2, a: .5),
    );
    canvas.save();
    canvas.translate(92, 34);
    const win = 'M0 100V30Q0 0 36 0Q72 0 72 30V100Z';
    canvas.drawPath(svgPath(win), fillP(_w, .5));
    canvas.drawPath(svgPath(win), strokeP(const Color(0xFFC9B08C), 4));
    canvas.drawPath(
      svgPath('M36 2V100M2 50H70'),
      strokeP(const Color(0xFFC9B08C), 3),
    );
    canvas.restore();
    // mask: a white radial (cx .5 cy .45 r .55) over the whole drawing
    const box = Rect.fromLTWH(0, 0, 300, 230);
    canvas.drawRect(
      box,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = rad(box, .5, .45, .55, [(0, _w), (.7, _w), (1, so(_w, 0))]),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: 'Breathe',
      y: 24,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final st = 3 * math.min(q, .85) / .85, s = sp(q, .95, 1);
        var uu =
            .1 +
            .25 * eo(sp(st, 0, 1)) +
            .25 * eo(sp(st, 1, 2)) +
            .25 * eo(sp(st, 2, 3)) +
            .15 * eo(s);
        if (bad != null) uu = math.min(uu, .45);
        final xe = _fx + _len * uu;
        final r =
            5 +
            21 * (1 - uu) +
            (t != 0 && bad == null ? math.sin(t * 1.4) * .3 : 0);

        _masked(canvas);
        const sun = 'M96 136L164 136L244 206L126 206Z';
        canvas.drawPath(
          svgPath(sun),
          shaderP(
            lin(svgBox(sun), 0, 0, 1, 0, [
              (0, so(const Color(0xFFFFF6D8), 0)),
              (.5, so(const Color(0xFFFFF6D8), .75)),
              (1, so(const Color(0xFFFFF6D8), 0)),
            ]),
            bad != null ? .1 : .25 + .45 * sp(q, .86, .9) + .3 * s,
          ),
        );
        // the plant
        canvas.save();
        canvas.translate(256, 140);
        canvas.scale(1.2);
        canvas.drawPath(
          svgPath('M-12 0L12 0L9 22H-9Z'),
          fillP(const Color(0xFFC7704A)),
        );
        canvas.drawPath(
          svgPath('M-13 -2H13V3H-13Z'),
          fillP(const Color(0xFFB25F3D)),
        );
        for (final (x, y, rot, sz) in const [
          (-2.0, -24.0, -30.0, 14.0),
          (4.0, -30.0, 10.0, 16.0),
          (10.0, -18.0, 50.0, 12.0),
          (-10.0, -16.0, -60.0, 12.0),
        ]) {
          canvas.save();
          rotateAbout(canvas, rot, x, y);
          canvas.drawOval(
            ell(x, y, sz * .55, sz),
            fillP(const Color(0xFF4F8F4A)),
          );
          canvas.restore();
        }
        canvas.drawLine(
          Offset.zero,
          const Offset(0, -20),
          strokeP(const Color(0xFF3F7A3B), 2),
        );
        canvas.restore();
        canvas.drawOval(ell(150, 186, 118, 8), fillP(_k, .08));
        // the flat part
        final flat = Path()
          ..moveTo(_fx, _fy)
          ..lineTo(xe, _fy)
          ..lineTo(xe + _dx, _fy + _dy)
          ..lineTo(_fx + _dx, _fy + _dy)
          ..close();
        canvas.drawPath(
          flat,
          shaderP(
            lin(flat.getBounds(), 0, 0, 1, 1, [
              (0, mix(P, .65, _w)),
              (1, mix(P, .9, _k)),
            ]),
          ),
        );
        final line = Path()
          ..moveTo(_fx + 8, _fy - 3)
          ..lineTo(xe - 2, _fy - 3)
          ..moveTo(_fx + _dx - 4, _fy + _dy + 3)
          ..lineTo(xe + _dx - 6, _fy + _dy + 3);
        canvas.drawPath(dashed(line, const [3, 4]), strokeP(_w, 1.2, a: .35));
        // the roll
        if (uu < .995) {
          canvas.save();
          if (erring(f)) {
            canvas.translate(kf(f.err, const [(0, 0), (.4, -10), (1, 0)]), 0);
          }
          final body = Path()
            ..moveTo(xe, _fy - 2 * r)
            ..lineTo(xe + _dx, _fy + _dy - 2 * r)
            ..arcToPoint(
              Offset(xe + _dx, _fy + _dy),
              radius: Radius.elliptical(r * .55, r),
              clockwise: true,
            )
            ..lineTo(xe, _fy)
            ..close();
          canvas.drawPath(
            body,
            shaderP(
              lin(tightBounds(body), 0, 0, 0, 1, [
                (0, mix(P, .8, _w)),
                (.5, P),
                (1, mix(P, .6, _k)),
              ]),
            ),
          );
          final cx = fx(xe, 2), cy = fx(_fy - r, 2);
          canvas.drawOval(
            ell(cx, cy, fx(r * .55, 2), fx(r, 2)),
            fillP(mix(P, .8, _k)),
          );
          canvas.drawOval(
            ell(cx, cy, fx(r * .36, 2), fx(r * .66, 2)),
            strokeP(_w, 1.4, a: .35),
          );
          canvas.drawOval(
            ell(cx, cy, fx(r * .18, 2), fx(r * .33, 2)),
            strokeP(_w, 1.2, a: .25),
          );
          canvas.restore();
        }
        // the block
        final kb = bad != null ? 0.0 : sp(s, .3, 1);
        final ba = math.min(1.0, kb * 3);
        if (ba > 0) {
          canvas.save();
          canvas.translate(
            _fx + _len - 24,
            fx(_fy - 8 - 30 * (1 - back(kb)), 2),
          );
          group(canvas, opacity: ba, () {
            canvas.drawPath(
              svgPath('M0 0L30 0L40 -10L10 -10Z'),
              fillP(const Color(0xFFE7C891)),
            );
            canvas.drawPath(
              svgPath('M0 0H30V12H0Z'),
              fillP(const Color(0xFFCFA865)),
            );
            canvas.drawPath(
              svgPath('M30 0L40 -10V2L30 12Z'),
              fillP(const Color(0xFFB68E4F)),
            );
            canvas.drawCircle(
              const Offset(8, 5),
              .8,
              fillP(const Color(0xFF9C7A44)),
            );
            canvas.drawCircle(
              const Offset(20, 7),
              .8,
              fillP(const Color(0xFF9C7A44)),
            );
          });
          canvas.restore();
        }
        // the breath ring
        final rk = bad != null ? 0.0 : sp(s, .5, 1);
        final loop = t != 0 ? ((t * .35) % 1) * s : 0.0;
        final rr = fx(rk * (24 + 50 * loop), 2);
        final ra = rk * (1 - loop) * .8;
        if (rr > 0 && ra > 0) {
          canvas.drawOval(
            ell(150, 166, rr, fx(rr * .26, 2)),
            strokeP(_w, 2, a: ra),
          );
        }
      },
    );
  }
}
