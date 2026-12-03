import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news-2.js `news-ticker`: a brass stock ticker under a glass bell on a walnut plinth.
/// Each field prints more tape: it runs out through the slot and curls onto the desk, ticks and rising
/// marks in green; sending, the print wheel spins; when you are in the wheel stops, a big green rise is
/// stamped by the tape and a glint crosses the bell. An error stamps a red fall. Offline: grey.
class NewsTickerHero extends AuVectorHero {
  const NewsTickerHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _tape =
      'M178 140H224C246 140 256 154 250 168C244 182 222 184 214 172C206 160 222 150 240 156C262 164 268 184 254 196C246 202 228 202 206 200';
  static const _up = Color(0xFF2FBF71);
  static const _bell =
      'M66 166V104C66 64 94 40 122 40C150 40 178 64 178 104V166Z';

  static Paint _brass(Rect b) => Paint()
    ..shader = boxLinear(
      b,
      Offset.zero,
      const Offset(1, 0),
      const [Color(0xFFF6DD8C), Color(0xFFC99A3E), Color(0xFF7D5A1E)],
      const [0, .45, 1],
    );

  /// The tape's masked strokes: [draw] runs in a layer kept only under the first [len] % of the tape.
  static void _masked(Canvas canvas, double len, void Function() draw) {
    canvas.saveLayer(null, Paint());
    draw();
    final tape = svgPath(_tape);
    // a blend mode only reaches the shape's own pixels: the mask goes in a layer of its own,
    // composited dstIn over the whole content
    canvas.saveLayer(null, Paint()..blendMode = BlendMode.dstIn);
    canvas.drawPath(svgTrim(tape, len / 100), strokeP(kWhite, 14));
    canvas.restore();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    // how much tape is out (0..100 along the path): a run per field, a last burst while sending
    var len =
        6 + 70 * sp(q, .12, .85) + 18 * eo(sp(q, .86, .95)) + 6 * sp(q, .95, 1);
    if (bad != null) len = 6 + 70 * sp(math.min(q, .85), .12, .85);
    len = double.parse(len.toStringAsFixed(2));
    final s = bad != null ? 0.0 : sp(q, .96, 1);
    final glow = ell(150, 120, 140, 100);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(_up, .35 * s),
          al(_up, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .9)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          canvas.translate(122, 190);
          canvas.rotate(
            kf(p, const [0, -1.2, 1, -.4, 0], const [0, .25, .55, .8, 1]) *
                math.pi /
                180,
          );
          canvas.translate(-122, -190);
        }
        canvas.drawOval(ell(160, 202, 118, 10), fillP(al(kBlack, .28)));
        final plinth = svgPath(
          'M54 170Q54 160 64 160H180Q190 160 190 170V184Q190 194 180 194H64Q54 194 54 184Z',
        );
        canvas.drawPath(
          plinth,
          Paint()
            ..shader = boxLinear(
              tightBounds([plinth]),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFF8A5A36), Color(0xFF4D2F1B)],
            ),
        );
        canvas.drawPath(svgPath('M58 162H186'), strokeP(al(kWhite, .25), 1.4));
        canvas.drawPath(svgPath('M60 176H184'), strokeP(al(kBlack, .18), 1));
        canvas.drawOval(ell(122, 164, 60, 5), fillP(const Color(0xFF2A180C)));
        // the tape (each stroke masked by the run of tape that is out; the shadow's mask moves with it)
        final tape = svgPath(_tape);
        final k = tape.computeMetrics().fold(0.0, (a, m) => a + m.length) / 100;
        canvas.save();
        canvas.translate(0, 1.6);
        _masked(
          canvas,
          len,
          () => canvas.drawPath(tape, strokeP(const Color(0xFFD9CFB8), 13)),
        );
        canvas.restore();
        _masked(canvas, len, () {
          canvas.drawPath(tape, strokeP(const Color(0xFFF7F0DE), 12));
          canvas.drawPath(
            dashPath(tape, [
              for (final d in const [1.2, 1.6, .6, 1, 2, 3.2, .8, 1.4, 1.4, 4])
                d * k,
            ], -len * k),
            strokeP(_up, 5),
          );
          canvas.drawPath(
            dashPath(tape, [
              for (final d in const [.4, .9, .4, 2.2, .4, .6, .4, 6]) d * k,
            ], -len * 1.3 * k),
            strokeP(al(const Color(0xFF3A3A3A), .55), 2),
          );
        });
        canvas.drawPath(
          svgPath('M86 160V128H158V160Z'),
          fillP(const Color(0xFF2C2F36)),
        );
        canvas.drawPath(
          svgPath('M86 128H158V133H86Z'),
          fillP(const Color(0xFF454A54)),
        );
        canvas.drawRRect(
          rrect(80, 152, 84, 9, 2),
          _brass(const Rect.fromLTWH(80, 152, 84, 9)),
        );
        canvas.drawRRect(
          rrect(100, 70, 10, 60, 2),
          _brass(const Rect.fromLTWH(100, 70, 10, 60)),
        );
        final spin =
            len * 40 +
            (still || q < .86 || q > .97 || bad != null ? 0 : t * 900);
        // the spool
        canvas.save();
        canvas.translate(105, 72);
        canvas.drawCircle(
          Offset.zero,
          17,
          strokeP(kWhite, 3.4)..shader = _brass(ell(0, 0, 17, 17)).shader,
        );
        canvas.save();
        canvas.rotate(
          double.parse((-spin * .6).toStringAsFixed(1)) * math.pi / 180,
        );
        canvas.drawPath(
          svgPath(
            'M-15 0H15M0-15V15M-10.6-10.6L10.6 10.6M10.6-10.6L-10.6 10.6',
          ),
          strokeP(const Color(0xFFC99A3E), 1.6),
        );
        canvas.restore();
        canvas.drawCircle(Offset.zero, 11, fillP(const Color(0xFFF7F0DE)));
        canvas.drawCircle(
          Offset.zero,
          11,
          strokeP(const Color(0xFFD9CFB8), 2.4),
        );
        canvas.drawCircle(Offset.zero, 3, _brass(ell(0, 0, 3, 3)));
        canvas.restore();
        // the print wheel
        canvas.save();
        canvas.translate(142, 120);
        canvas.drawCircle(Offset.zero, 14, _brass(ell(0, 0, 14, 14)));
        canvas.save();
        canvas.rotate(double.parse(spin.toStringAsFixed(1)) * math.pi / 180);
        for (var i = 0; i < 12; i++) {
          canvas.save();
          canvas.rotate(i * 30 * math.pi / 180);
          canvas.drawRect(
            const Rect.fromLTWH(-1.3, -14, 2.6, 5),
            fillP(const Color(0xFF5A3F14)),
          );
          canvas.restore();
        }
        canvas.restore();
        canvas.drawCircle(Offset.zero, 5, fillP(const Color(0xFF3B2A10)));
        canvas.drawCircle(
          Offset.zero,
          5,
          strokeP(al(const Color(0xFFF6DD8C), .6), 1),
        );
        canvas.restore();
        canvas.drawPath(
          svgPath('M105 89C116 100 138 104 150 110L172 138'),
          strokeP(const Color(0xFFF7F0DE), 4),
        );
        canvas.drawPath(
          svgPath('M160 136H184V144H160Z'),
          fillP(const Color(0xFF454A54)),
        );
        canvas.drawPath(
          svgPath('M178 136H184V144H178Z'),
          fillP(const Color(0xFF1D2025)),
        );
        // the stamp (a rise) or the fall
        if (s > 0) {
          canvas.save();
          canvas.translate(206, 124);
          canvas.scale(double.parse((.3 + .7 * back(s)).toStringAsFixed(3)));
          group(canvas, math.min(1, s * 3), () {
            canvas.drawCircle(Offset.zero, 17, fillP(_up));
            canvas.drawCircle(Offset.zero, 17, strokeP(al(kWhite, .5), 1.4));
            canvas.drawPath(svgPath('M-8 5L0-7L8 5Z'), fillP(kWhite));
          });
          canvas.restore();
        }
        if (bad != null && bad != 'offline') {
          canvas.save();
          canvas.translate(200, 126);
          canvas.drawCircle(Offset.zero, 12, fillP(const Color(0xFFE5484D)));
          canvas.drawPath(svgPath('M-6-4L0 5L6-4Z'), fillP(kWhite));
          canvas.restore();
        }
        // the glass bell
        canvas.save();
        canvas.clipPath(svgPath(_bell));
        const gr = Rect.fromLTWH(40, 30, 160, 140);
        canvas.drawRect(
          gr,
          Paint()
            ..shader = boxRadial(
              gr,
              const Offset(.35, .3),
              .8,
              [
                al(kWhite, .3),
                al(const Color(0xFFCFE6FF), .08),
                al(const Color(0xFFCFE6FF), .18),
              ],
              const [0, .6, 1],
            ),
        );
        final gl = bad != null ? 0.0 : sp(q, .955, 1);
        final go = math.sin(math.pi * gl);
        if (go > 0) {
          canvas.save();
          canvas.skew(math.tan(-16 * math.pi / 180), 0);
          final r = Rect.fromLTWH(40 + 170 * gl, 20, 34, 160);
          canvas.drawRect(
            r,
            Paint()
              ..shader = boxLinear(
                r,
                Offset.zero,
                const Offset(1, 0),
                [al(kWhite, 0), al(kWhite, .7 * go), al(kWhite, 0)],
                const [0, .5, 1],
              ),
          );
          canvas.restore();
        }
        canvas.restore();
        canvas.drawPath(
          svgPath('M66 166V104C66 64 94 40 122 40C150 40 178 64 178 104V166'),
          strokeP(al(const Color(0xFFE8F2FF), .55), 2),
        );
        canvas.drawPath(
          svgPath('M76 116C76 80 92 58 112 50'),
          roundP(al(kWhite, .55), 3.4),
        );
        canvas.drawPath(svgPath('M168 120V108'), roundP(al(kWhite, .3), 2.4));
        canvas.drawOval(ell(122, 38, 9, 3.4), _brass(ell(122, 38, 9, 3.4)));
        canvas.drawCircle(const Offset(122, 33), 5, _brass(ell(122, 33, 5, 5)));
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Market open', s, 14);
    errTag2(
      canvas,
      f,
      kErr2,
      14,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
