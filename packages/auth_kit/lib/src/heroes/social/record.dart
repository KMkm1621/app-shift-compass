import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social-2.js `social-record`: a big record button on a round
/// base with a ring of 16 lights; each step of the form adds a clip behind it
/// and lights more of the ring; sending, the button is held down and its dot
/// turns to a square; when you are in it pops back up, the ring flashes and
/// hearts and a note float up ("Posted"). An error lights every other segment
/// red and the clips drop back.
class SocialRecordHero extends AuVectorHero {
  const SocialRecordHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const kN = 16, kRx = 66.0, kRy = 19.0, kCy = 150.0;
  static String _n(double v) => v.toStringAsFixed(2);
  static final List<String> _segs = List.generate(kN, (i) {
    final a0 = (i / kN) * math.pi * 2 + .06,
        a1 = ((i + 1) / kN) * math.pi * 2 - .06;
    return 'M${_n(150 + kRx * math.cos(a0))} ${_n(kCy + kRy * math.sin(a0))}A66 19 0 0 1 ${_n(150 + kRx * math.cos(a1))} ${_n(kCy + kRy * math.sin(a1))}';
  });
  static const _clips = [
    (-62.0, 6.0, -14.0, '#ff9a62', '#7b4bd1'),
    (0.0, -6.0, 0.0, '#5ad1ff', '#2a5bd7'),
    (62.0, 6.0, 14.0, '#ffd36b', '#e0517a'),
  ];
  static const _gx = [-6.0, 6.0, -2.0], _gr = [8.0, 6.0, 9.0];
  static const _fx = [-44.0, 40.0, -4.0, 66.0, -70.0];
  static const _white = Color(0xFFFFFFFF),
      _black = Color(0xFF000000),
      _off = Color(0xFF45434D);

  @override
  void paint(Canvas canvas, AuHeroFrame fr) {
    final C = fr.colors, P = C.primary;
    sceneRig(
      canvas,
      fr,
      ok: 'Posted',
      y: 214,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        canvas.translate(socialJolt(fr), 0);
        final f = math.min(q, .85) / .85,
            send = sp(q, .86, .92),
            s = sp(q, .95, 1);
        final n = (kN * f).round();
        final flash = s > 0 && s < 1
            ? (math.sin(s * math.pi * 4) > 0 ? 1.0 : .5)
            : 1.0;

        // the clips fanning out behind
        for (var i = 0; i < 3; i++) {
          final (x, y, r, c0, c1) = _clips[i];
          final k = bad != null ? .3 : eo(sp(3 * f, i.toDouble(), i + 1.0));
          final bob = t != 0 ? math.sin(t * 1.2 + i * 1.7) * 1.6 : 0.0;
          group(canvas, opacity: bad != null ? .4 : math.min(1, k * 2.5), () {
            canvas.save();
            canvas.translate(fx(150 + x * k, 2), fx(118 - 52 * k + y + bob, 2));
            canvas.rotate(fx(r * k, 2) * math.pi / 180);
            canvas.scale(fx(.7 + .3 * k, 3));
            canvas.drawRRect(rrect(-22, -40, 44, 78, 7), fillP(_white));
            const sc = Rect.fromLTWH(-19, -37, 38, 66);
            canvas.drawRRect(
              rrect(-19, -37, 38, 66, 5),
              shaderP(lin(sc, 0, 0, 0, 1, [(0, hx(c0)), (1, hx(c1))])),
            );
            canvas.drawCircle(Offset(_gx[i], -12), _gr[i], fillP(_white, .45));
            canvas.drawPath(
              svgPath('M-19 18Q0 4 19 14V29H-19Z'),
              fillP(_black, .18),
            );
            canvas.drawPath(svgPath('M-4 -2L6 4L-4 10Z'), fillP(_white));
            canvas.restore();
          });
        }

        // the base
        canvas.drawOval(ell(150, 190, 92, 12), fillP(_black, .3));
        const base = 'M70 150V172Q70 194 150 194Q230 194 230 172V150Z';
        canvas.drawPath(
          svgPath(base),
          shaderP(
            lin(svgBox(base), 0, 0, 0, 1, [
              (0, hx('#3b3a42')),
              (1, hx('#141318')),
            ]),
          ),
        );
        canvas.drawOval(ell(150, 150, 80, 23), fillP(hx('#2c2b32')));
        canvas.drawOval(ell(150, 149, 78, 22), strokeP(_white, 1, a: .12));

        // the ring: a blurred glow under each lit segment, then the segments
        bool lit(int i) => bad != null ? i % 2 == 0 : i < n || s >= 1;
        for (var i = 0; i < kN; i++) {
          if (bad == null && lit(i)) {
            canvas.drawPath(
              svgPath(_segs[i]),
              blurred(strokeP(P, 7, a: .8 * flash), 3),
            );
          }
        }
        for (var i = 0; i < kN; i++) {
          final on = lit(i);
          final col = bad != null
              ? (on ? C.error : _off)
              : on
              ? mix(P, .7, _white)
              : _off;
          canvas.drawPath(
            svgPath(_segs[i]),
            strokeP(col, 4, cap: StrokeCap.round),
          );
        }

        // the button: held down while it sends, then pops back up
        final press = bad != null
            ? 0.0
            : send * (1 - back(s) * (s > 0 ? 1 : 0));
        canvas.save();
        canvas.translate(
          0,
          fx(9 * math.max(0, press) - 3 * math.sin(math.pi * s), 2),
        );
        const capD = 'M106 128V146Q106 160 150 160Q194 160 194 146V128Z';
        canvas.drawPath(
          svgPath(capD),
          shaderP(
            lin(svgBox(capD), 0, 0, 1, 0, [
              (0, mix(P, .65, _white)),
              (.5, P),
              (1, mix(P, .6, _black)),
            ]),
          ),
        );
        final top = ell(150, 128, 44, 13);
        canvas.drawOval(
          top,
          shaderP(rad(top, .4, .3, .8, [(0, mix(P, .5, _white)), (1, P)])),
        );
        canvas.drawPath(
          svgPath('M118 124Q134 116 156 116'),
          strokeP(_white, 3, cap: StrokeCap.round, a: .55),
        );
        final sq = bad != null ? 0.0 : send * (1 - s),
            w = fx(30 - 6 * sq, 2),
            rx = fx(lerp(15, 4, sq), 2);
        canvas.save();
        canvas.translate(150, 128);
        canvas.scale(1, .3);
        canvas.drawRRect(
          rrect(fx(-w / 2, 2), fx(-w / 2, 2), w, w, math.min(rx, w / 2)),
          fillP(_white, .92),
        );
        canvas.restore();
        canvas.restore();

        // hearts and a note float up
        for (var i = 0; i < 5; i++) {
          final k = bad != null ? 0.0 : sp(s, i * .08, .6 + i * .08);
          if (k <= 0) continue;
          final loop = t != 0 ? ((t * 18 + i * 13) % 30) * s : 0.0;
          final x = 150 + _fx[i] + (t != 0 ? math.sin(t * 2 + i) * 3 : 0),
              y = 104 - 84 * eo(k) - loop;
          group(canvas, opacity: 1 - loop / 30, () {
            canvas.save();
            canvas.translate(fx(x, 2), fx(y, 2));
            canvas.scale(fx(1.9 * math.min(1, k * 2), 3));
            if (i == 2) {
              canvas.drawPath(
                svgPath('M-3 4V-10L7-12V2'),
                strokeP(_white, 2.4, cap: StrokeCap.round),
              );
              canvas.drawCircle(const Offset(-5, 4), 3, fillP(_white));
              canvas.drawCircle(const Offset(5, 2), 3, fillP(_white));
            } else {
              final h = svgPath('M0 5C-8-1-6-8 0-4C6-8 8-1 0 5Z');
              canvas.drawPath(h, fillP(i % 2 == 1 ? hx('#ff5c8a') : P));
              canvas.drawPath(h, strokeP(_white, .8, a: .6));
            }
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
  }
}
