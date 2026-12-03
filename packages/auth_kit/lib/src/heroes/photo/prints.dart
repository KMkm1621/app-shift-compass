import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';
import 'shots.dart';

/// heroes/motifs/photo-2.js `photo-prints`: a little photo printer and an open kraft box. Each field
/// prints one photo: it rolls out of the slot and drops into the box; sending, the lid hovers over it;
/// when you are in the lid closes, twine ties round and a stamp in the brand colour lands. An error
/// jams the printer: its light turns red and the print sticks half out. Offline: grey.
class PhotoPrintsHero extends AuVectorHero {
  const PhotoPrintsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _pw = 46, _ph = 34;
  static const _kinds = [0, 4, 1, 5];
  static const _kraft = Color(0xFFC99A66),
      _kd = Color(0xFFA8794A),
      _kl = Color(0xFFDDB789);
  static const _slot = Offset(90, 126);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    var n = steps(q);
    var jam = -1;
    if (hurt) {
      final m = n.floor();
      jam = math.min(3, m);
      n = m.toDouble();
    }
    final sg = bad != null ? 0.0 : sp(q, .975, 1);
    final glow = ell(214, 140, 90, 70);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .25 * sg),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .97)])
          : null,
      () {
        canvas.save();
        if (hurt && f.err < 1) {
          const o = [0.0, .15, .3, .45, .6, 1.0];
          canvas.translate(
            kf(f.err, const [0, -3, 3, -2, 2, 0], o),
            kf(f.err, const [0, 1, -1, 1, 0, 0], o),
          );
        }
        canvas.drawOval(ell(150, 200, 128, 9), fillP(al(kBlack, .16)));
        // the printer
        final body = svgPath(
          'M32 112Q32 100 44 100H132Q144 100 144 112V180Q144 190 134 190H42Q32 190 32 180Z',
        );
        canvas.drawPath(
          body,
          Paint()
            ..shader = boxLinear(
              tightBounds([body]),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFFFBFAF7), Color(0xFFDCD8D0)],
            ),
        );
        canvas.drawPath(svgPath('M36 102H140'), strokeP(al(kWhite, .9), 1.6));
        canvas.drawRect(const Rect.fromLTWH(32, 146, 112, 6), fillP(al(P, .9)));
        canvas.drawPath(
          svgPath('M44 100Q44 84 58 84H118Q132 84 132 100Z'),
          fillP(const Color(0xFFE9E6DF)),
        );
        canvas.drawPath(svgPath('M50 92H126'), strokeP(al(kWhite, .8), 1.4));
        canvas.drawRRect(
          rrect(62, 122, 56, 7, 3.5),
          fillP(const Color(0xFF2A2824)),
        );
        canvas.drawRRect(rrect(64, 123.5, 52, 2, 1), fillP(al(kBlack, .5)));
        canvas.drawCircle(
          const Offset(128, 168),
          4,
          fillP(hurt ? const Color(0xFFFF4D4D) : const Color(0xFF3BD16F)),
        );
        canvas.drawCircle(
          const Offset(128, 168),
          4,
          strokeP(al(kWhite, .5), 1),
        );
        canvas.drawRRect(
          rrect(44, 164, 24, 8, 4),
          fillP(const Color(0xFFCFCAC0)),
        );
        canvas.drawPath(svgPath('M184 116H260L266 148H178Z'), fillP(_kd));
        // the prints: out of the slot (rolling up from inside), then over and down into the box
        for (var i = 0; i < 4; i++) {
          final fr = clamp01(n - i);
          final out = sp(fr, 0, .45), fly = io(sp(fr, .45, 1));
          var x =
              _slot.dx - _pw / 2 + (200 - (_slot.dx - _pw / 2)) * fly + i * 2;
          var y =
              _slot.dy -
              _ph * out +
              (116 - i * 3 - (_slot.dy - _ph)) * fly -
              34 * math.sin(math.pi * fly);
          var r =
              -6 * fly +
              (i.isOdd ? 3 : -2) * fly +
              10 * math.sin(math.pi * fly);
          var op = fr <= 0 ? 0 : 1;
          if (i == jam) {
            x = _slot.dx - _pw / 2;
            y = _slot.dy - _ph * .55;
            r = -4;
            op = 1;
          }
          if (op == 0) continue;
          final sy = double.parse(
            (fr < .45 && i != jam ? 1 : .8 + .2 * (1 - fly)).toStringAsFixed(3),
          );
          canvas.save();
          canvas.translate(
            double.parse(x.toStringAsFixed(2)),
            double.parse(y.toStringAsFixed(2)),
          );
          canvas.translate(_pw / 2, _ph / 2);
          canvas.rotate(double.parse(r.toStringAsFixed(2)) * math.pi / 180);
          canvas.translate(-_pw / 2, -_ph / 2);
          canvas.scale(1, sy);
          canvas.drawRRect(
            rrect(0, 0, _pw, _ph, 1.5),
            fillP(const Color(0xFFFFFDF8)),
          );
          canvas.drawRRect(
            rrect(0, 0, _pw, _ph, 1.5),
            strokeP(al(kBlack, .1), 1),
          );
          canvas.save();
          canvas.clipRect(const Rect.fromLTWH(3, 3, _pw - 6, _ph - 10));
          canvas.translate(3, 3);
          shot(canvas, _kinds[i], _pw - 6, _ph - 10, P);
          canvas.restore();
          canvas.restore();
        }
        // the box
        canvas.drawPath(
          svgPath('M178 148H266V186Q266 190 262 190H182Q178 190 178 186Z'),
          fillP(_kraft),
        );
        canvas.drawPath(svgPath('M266 148L278 136V176L266 190Z'), fillP(_kd));
        canvas.drawPath(
          svgPath('M178 148L168 132H252L266 148Z'),
          fillP(al(_kl, .95)),
        );
        canvas.drawPath(svgPath('M178 148H266'), strokeP(al(kWhite, .4), 1.2));
        canvas.drawRRect(rrect(188, 160, 34, 18, 2), fillP(al(kWhite, .85)));
        canvas.drawPath(
          svgPath('M192 166H214M192 171H208'),
          roundP(const Color(0xFFA8794A), 1.4),
        );
        // the lid hovers while sending, closes when you are in
        final hov = bad != null ? 0.0 : eo(sp(q, .86, .9)),
            close = bad != null ? 0.0 : io(sp(q, .93, .975));
        final ly = -70 + 40 * hov + 30 * close,
            lo = math.min(1.0, hov * 2 + close);
        final tw = bad != null ? 0.0 : sp(q, .965, .99);
        if (lo > 0) {
          canvas.save();
          canvas.translate(
            0,
            double.parse(
              (ly + (still ? 0 : math.sin(t * 2.2) * 1.4 * hov * (1 - close)))
                  .toStringAsFixed(2),
            ),
          );
          group(canvas, lo, () {
            canvas.drawPath(
              svgPath('M172 140H268L280 128V138L268 150H172Z'),
              fillP(_kd),
            );
            canvas.drawPath(
              svgPath('M172 140L182 124H280L268 140Z'),
              fillP(_kl),
            );
            canvas.drawPath(svgPath('M172 140H268V150H172Z'), fillP(_kraft));
            group(canvas, tw, () {
              canvas.drawPath(
                svgPath('M222 124L218 150M176 132L276 132'),
                roundP(const Color(0xFFF3E5CC), 2.2),
              );
              canvas.drawPath(
                svgPath(
                  'M220 132C212 122 206 130 220 132C232 122 236 130 220 132',
                ),
                roundP(const Color(0xFFF3E5CC), 2),
              );
            });
            if (sg > 0) {
              canvas.save();
              canvas.translate(252, 132);
              canvas.rotate(
                double.parse((8 - 14 * (1 - sg)).toStringAsFixed(1)) *
                    math.pi /
                    180,
              );
              canvas.scale(
                double.parse((1.7 - .7 * back(sg)).toStringAsFixed(3)),
              );
              group(canvas, math.min(1, sg * 3), () {
                canvas.drawRect(
                  const Rect.fromLTWH(-11, -8, 22, 16),
                  fillP(kWhite),
                );
                canvas.drawRect(const Rect.fromLTWH(-9, -6, 18, 12), fillP(P));
                canvas.drawCircle(
                  const Offset(3, -1),
                  3,
                  fillP(al(kWhite, .75)),
                );
                canvas.drawPath(
                  svgPath('M-9 6L-2 0L3 4L9 0V6Z'),
                  fillP(al(kWhite, .45)),
                );
              });
              canvas.restore();
            }
          });
          canvas.restore();
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Ships Friday', sg, 26);
    errTag2(
      canvas,
      f,
      kErr2,
      26,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
