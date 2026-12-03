import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health-2.js `health-mugs`: a table at night under a lamp, one
/// mug waiting. A second mug slides in as the number is typed (q 0 → .45); the
/// code lifts their steam toward each other (.5 → .85) and warms the lamp; in,
/// the threads meet and curl into a heart ("We're here"). An error stops the
/// steam and the other mug draws back.
class MugsHero extends AuVectorHero {
  const MugsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const _mugBody = 'M-19 0V26Q-19 34 -10 34H10Q19 34 19 26V0Z';
  static const _heart =
      'M153 94C138 84 130 66 142 58C150 53 153 60 153 64C153 60 156 53 164 58C176 66 168 84 153 94Z';

  void _mug(Canvas canvas, Color body, Color rim) {
    canvas.drawOval(ell(0, 34, 22, 4), fillP(_k, .3));
    canvas.drawPath(svgPath('M18 6Q34 6 32 18Q30 28 16 28'), strokeP(body, 5));
    final b = svgPath(_mugBody);
    canvas.drawPath(b, fillP(body));
    canvas.drawPath(
      b,
      shaderP(
        lin(svgBox(_mugBody), 0, 0, 1, 0, [
          (0, so(_w, .18)),
          (.5, so(_w, 0)),
          (1, so(_k, .3)),
        ]),
      ),
    );
    canvas.drawOval(ell(0, 0, 19, 5), fillP(rim));
    canvas.drawOval(ell(0, 1, 16, 3.6), fillP(const Color(0xFF5A3A26)));
    canvas.drawLine(
      const Offset(-14, 6),
      const Offset(-14, 24),
      strokeP(_w, 3, cap: StrokeCap.round, a: .45),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: "We're here",
      y: 22,
      x: 226,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final num = eo(sp(q, 0, .45)),
            code = sp(q, .5, .85),
            send = sp(q, .85, .92),
            s = sp(q, .95, 1);
        final L = bad != null ? .1 : .3 + .4 * code + .3 * s;
        canvas.save();
        scaleAbout(canvas, 1.12, 1.12, 150, 200);
        // the lamp's glow
        final gr = ell(70, 96, 120, 120);
        canvas.drawOval(
          gr,
          shaderP(
            rad(gr, .5, .5, .5, [
              (0, so(const Color(0xFFFFD590), .55)),
              (1, so(const Color(0xFFFFD590), 0)),
            ]),
            fx(L, 3),
          ),
        );
        // the lamp
        canvas.save();
        canvas.translate(70, 0);
        canvas.drawLine(
          const Offset(0, 72),
          const Offset(0, 170),
          strokeP(const Color(0xFF3A3330), 3),
        );
        const shade = 'M-26 72L-18 40H18L26 72Z';
        canvas.drawPath(
          svgPath(shade),
          shaderP(
            lin(svgBox(shade), 0, 0, 1, 1, [
              (0, mix(P, .65, _w)),
              (1, mix(P, .8, _k)),
            ]),
          ),
        );
        canvas.drawLine(
          const Offset(-20, 70),
          const Offset(-14, 44),
          strokeP(_w, 2, cap: StrokeCap.round, a: .35),
        );
        canvas.drawOval(
          ell(0, 74, 20, 3.4),
          fillP(const Color(0xFFFFE2A8), .3 + .7 * L),
        );
        canvas.restore();
        // the table
        canvas.drawOval(ell(150, 200, 110, 8), fillP(_k, .25));
        canvas.drawPath(
          svgPath('M144 176V200H156V176Z'),
          fillP(const Color(0xFF5E3E28)),
        );
        canvas.drawOval(ell(150, 172, 116, 16), fillP(const Color(0xFF6A4630)));
        final top = ell(150, 168, 116, 16);
        canvas.drawOval(
          top,
          shaderP(
            lin(top, 0, 0, 0, 1, const [
              (0, Color(0xFFA8754C)),
              (1, Color(0xFF7A5134)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M50 162Q150 150 250 162'),
          strokeP(_w, 2, a: .18),
        );
        // the steam
        final bx = bad != null ? 226.0 : lerp(300, 188, num);
        final w = t != 0 ? math.sin(t * 1.6) * 3 : 0.0,
            h = 30 + 46 * code + 6 * send,
            lean = 14 * code;
        const ax = 118.0, ay = 130.0;
        final m = bad != null ? 0.0 : eo(s);
        final aex = lerp(ax + lean * 1.2 + w * .5, 153, m),
            bex = lerp(bx - lean * 1.2 - w * .5, 153, m),
            ey = lerp(ay - h, 100, m);
        final steam = bad != null ? 0.0 : .7;
        if (steam > 0) {
          final sa = Path()
            ..moveTo(ax, ay)
            ..cubicTo(
              ax - 8 + w,
              ay - h * .35,
              ax + 10 + lean - w,
              ay - h * .65,
              aex,
              ey,
            );
          canvas.drawPath(sa, strokeP(_w, 3.2, cap: StrokeCap.round, a: steam));
          final sb = Path()
            ..moveTo(bx, ay)
            ..cubicTo(
              bx + 8 - w,
              ay - h * .35,
              bx - 10 - lean + w,
              ay - h * .65,
              bex,
              ey,
            );
          canvas.drawPath(
            sb,
            strokeP(
              _w,
              3.2,
              cap: StrokeCap.round,
              a: steam * math.min(1, num * 2),
            ),
          );
        }
        // the heart (pathLength 1, dash eo(s))
        if (bad == null && s > 0) {
          canvas.save();
          scaleAbout(canvas, 1.45, 1.45, 153, 76);
          group(canvas, opacity: .9, () {
            final hp = svgPath(_heart);
            canvas.drawPath(hp, fillP(_w, .22 * sp(s, .6, 1)));
            canvas.drawPath(
              svgTrim(hp, fx(eo(s), 4)),
              strokeP(_w, 3.2, cap: StrokeCap.round),
            );
          });
          canvas.restore();
        }
        // the mugs
        canvas.save();
        canvas.translate(118, 134);
        _mug(canvas, mix(P, .85, const Color(0xFF222222)), mix(P, .7, _w));
        canvas.restore();
        var bo = math.min(1.0, num * 3);
        if (erring(f)) bo = kf(f.err, const [(0, 1), (.4, .5), (1, 1)]);
        if (bo > 0) {
          canvas.save();
          canvas.translate(fx(bx, 2), 134);
          group(
            canvas,
            opacity: bo,
            () =>
                _mug(canvas, const Color(0xFFEFE6DA), const Color(0xFFFFFAF2)),
          );
          canvas.restore();
        }
        canvas.restore();
      },
    );
  }
}
