import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health-2.js `health-laces`: a running shoe, side on. The lace
/// crosses up the eyelets pair by pair as the form fills; sending, the bow
/// pulls tight and the heel lifts; in, it springs off in a puff of dust with
/// speed lines ("Let's go"). An error lets the laces fall loose.
class LacesHero extends AuVectorHero {
  const LacesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const _lace = Color(0xFFF7F7F5);
  static const _ey = [
    (150.0, 104.0),
    (162.0, 110.0),
    (174.0, 116.0),
    (186.0, 122.0),
    (198.0, 128.0),
  ];
  static const _upper =
      'M62 164L58 128Q58 106 80 102L98 106Q106 116 118 110L132 90Q142 84 148 94L152 104Q192 122 230 144Q250 154 246 166Z';
  static const _mid =
      'M54 170Q48 186 62 192L234 192Q254 190 252 176Q250 166 234 164L62 162Z';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: "Let's go",
      y: 34,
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
        canvas.translate(150, 198);
        canvas.scale(1.18);
        canvas.translate(-152, -198);
        final n = 4 * math.min(q, .85) / .85,
            send = sp(q, .86, .92),
            s = sp(q, .95, 1);
        // shadow
        canvas.drawOval(
          ell(152, 198, fx(100 - 30 * eo(s), 1), 7),
          fillP(_k, .25 - .1 * s),
        );
        // speed lines
        final spA = bad != null ? 0.0 : s * .7;
        if (spA > 0) {
          canvas.save();
          canvas.translate(t != 0 ? -((t * 30) % 10) : 0, 0);
          final p = strokeP(C.muted, 3, cap: StrokeCap.round);
          group(canvas, opacity: spA, () {
            canvas.drawPath(svgPath('M18 120H44'), p);
            canvas.drawPath(svgPath('M8 140H40'), p);
            canvas.drawPath(svgPath('M22 160H46'), p);
          });
          canvas.restore();
        }
        // dust
        final dA = bad != null
            ? 0.0
            : math.sin(math.pi * sp(s, .1, 1)) * .9 + (s >= 1 ? .35 : 0);
        if (dA > 0) {
          canvas.save();
          canvas.translate(fx(-14 * s, 2), fx(-6 * s, 2));
          group(canvas, opacity: dA, () {
            for (final (x, y, r) in const [
              (52.0, 188.0, 8.0),
              (40.0, 180.0, 6.0),
              (64.0, 182.0, 6.0),
              (30.0, 190.0, 5.0),
            ]) {
              canvas.drawCircle(
                Offset(x, y),
                r,
                fillP(const Color(0xFFCDBFAE)),
              );
            }
          });
          canvas.restore();
        }
        // the shoe
        final land = s >= 1 ? 1 : 0;
        final tilt = bad != null
            ? 0.0
            : -6 * send * (1 - s) - 8 * s * (1 - land * .6);
        final dy = -26 * eo(s), dx = 10 * eo(s);
        final breathe = t != 0 && bad == null && s == 0
            ? math.sin(t * 2) * .6
            : 0.0;
        canvas.save();
        canvas.translate(fx(dx, 2), fx(dy + breathe, 2));
        rotateAbout(canvas, fx(tilt, 2), 246, 190);
        canvas.drawPath(
          svgPath(_mid),
          shaderP(
            lin(svgBox(_mid), 0, 0, 0, 1, const [
              (0, Color(0xFFFFFFFF)),
              (1, Color(0xFFD9DDE3)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M58 186L238 186Q250 186 252 178'),
          strokeP(const Color(0xFFB9C0C9), 1.4),
        );
        canvas.drawPath(
          svgPath(
            'M60 192H236Q248 191 250 184L252 186Q252 196 236 197H64Q54 197 54 190Z',
          ),
          fillP(const Color(0xFF30343B)),
        );
        for (final x in const [80, 100, 120, 140, 160, 180, 200, 220]) {
          canvas.drawLine(
            Offset(x.toDouble(), 192),
            Offset(x.toDouble(), 196),
            strokeP(const Color(0xFF1A1C20), 3),
          );
        }
        canvas.drawPath(
          svgPath('M60 112Q52 96 64 94Q70 96 70 104'),
          strokeP(mix(P, .7, _k), 4, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath(_upper),
          shaderP(
            lin(svgBox(_upper), 0, 0, 0, 1, [
              (0, mix(P, .75, _w)),
              (.55, P),
              (1, mix(P, .7, _k)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath(
            'M196 132Q222 142 240 156Q248 162 246 166L206 166Q200 150 196 132Z',
          ),
          fillP(_w, .22),
        );
        canvas.drawPath(
          svgPath('M70 150Q120 126 170 150Q200 162 232 160'),
          strokeP(_w, 5, cap: StrokeCap.round, a: .7),
        );
        canvas.drawPath(
          svgPath('M62 164L58 128Q58 110 72 104'),
          strokeP(_k, 6, a: .16),
        );
        canvas.drawPath(
          svgPath('M66 104Q72 100 80 102L98 106'),
          strokeP(_w, 2, a: .55),
        );
        canvas.drawPath(
          svgPath('M132 90Q142 84 148 94L152 104'),
          strokeP(_w, 2, a: .5),
        );
        canvas.drawPath(
          svgPath('M60 134Q64 118 78 116'),
          strokeP(_w, 3, cap: StrokeCap.round, a: .3),
        );
        for (final (x, y) in _ey) {
          canvas.drawCircle(Offset(x, y), 2.6, fillP(const Color(0xFF1D1F24)));
          canvas.drawCircle(Offset(x, y), 2.6, strokeP(_w, .8, a: .6));
        }
        // the lace crossings
        for (var i = 0; i < 4; i++) {
          final o = bad != null
              ? (i < 1 ? 1.0 : 0.0)
              : sp(n, i.toDouble(), i + .999);
          if (o <= 0) continue;
          final (x, y) = _ey[i];
          final (x2, y2) = _ey[i + 1];
          group(canvas, opacity: o, () {
            final sh = strokeP(_k, 3.8, cap: StrokeCap.round, a: .25);
            final lp = strokeP(_lace, 3.8, cap: StrokeCap.round);
            canvas.drawLine(Offset(x, y + 1.6), Offset(x2, y2 - 10 + 1.6), sh);
            canvas.drawLine(Offset(x, y - 10 + 1.6), Offset(x2, y2 + 1.6), sh);
            canvas.drawLine(Offset(x, y), Offset(x2, y2 - 10), lp);
            canvas.drawLine(Offset(x, y - 10), Offset(x2, y2), lp);
          });
        }
        // the bow
        if (bad == null && (send > 0 || s > 0)) {
          final sc = fx(.5 + .5 * eo(math.max(send, s)), 3);
          canvas.save();
          scaleAbout(canvas, sc, sc, 150, 100);
          final p = strokeP(_lace, 3.2, cap: StrokeCap.round);
          canvas.drawPath(
            svgPath(
              'M150 100Q134 84 142 80Q150 78 150 100Q166 84 160 78Q152 76 150 100',
            ),
            p,
          );
          canvas.drawPath(
            svgPath('M150 100Q144 112 136 120M150 100Q156 114 152 124'),
            p,
          );
          canvas.restore();
        }
        if (bad != null) {
          final p = strokeP(_lace, 3.2, cap: StrokeCap.round);
          canvas.drawPath(
            svgPath('M150 102Q132 120 140 150Q144 164 130 176'),
            p,
          );
          canvas.drawPath(svgPath('M162 108Q156 136 172 156'), p);
        }
        canvas.restore();
        canvas.restore();
      },
    );
  }
}
