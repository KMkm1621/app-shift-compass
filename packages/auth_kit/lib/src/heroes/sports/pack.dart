import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/sports-2.js `sports-pack`: a foil pack of player cards in the brand colours,
/// crimped at both ends, its holo shimmering. As you fill the form the tear strip runs along the
/// top and the pack opens; sending, light spills out of it. You're in: your captain's card rises out
/// of the pack, turns to face you with a gold rating, sparks fly and a "Captain" tag lights. An
/// error snaps the pack shut; offline the foil greys.
class SportsPackHero extends AuVectorHero {
  const SportsPackHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The pack's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static const _sparks = [
    (96.0, 64.0),
    (206.0, 58.0),
    (104.0, 34.0),
    (198.0, 30.0),
    (228.0, 96.0),
    (72.0, 100.0),
  ];
  static const _star =
      'M150 104l5.6 11.4 12.6 1.8-9.1 8.9 2.1 12.5L150 132.7l-11.2 5.9 2.1-12.5-9.1-8.9 12.6-1.8z';

  static void _crimp(Canvas canvas, double y, bool flip) {
    final p = strokeP(op(kWhite, .35), 1);
    for (var i = 0; i < 14; i++) {
      final x = 94.0 + i * 8;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..relativeLineTo(4, flip ? 6 : -6)
          ..relativeLineTo(4, flip ? -6 : 6),
        p,
      );
    }
  }

  static Paint _foil(Rect b, Color p) => Paint()
    ..shader = bbLinear(
      b,
      0,
      0,
      1,
      1,
      [cmix(p, .7, kWhite), p, cmix(p, .6, kBlack), cmix(p, .8, kWhite)],
      const [0, .35, .6, 1],
    );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        fail = bad != null && !off;
    // the tear strip runs along the top, then the lid lifts and tips away
    final tear = fail ? 0.0 : sp(q, .16, .425),
        open = fail ? 0.0 : io(sp(q, .5, .85));
    // the cards: peek out as it opens, glow while it sends, the captain rises and turns
    final peek = 40 * open + 6 * sp(q, .86, .9), rise = fail ? 0.0 : back(done);
    final glowO = fail ? 0.0 : .6 * sp(q, .8, .9) + .4 * done;
    final holoX = tf(40 + 130 * ((still ? q : (t * .25 + q)) % 1), 1);
    final jo = joltOf(f, errorMs, 360);
    // the jolt animates the pack group's CSS transform, which replaces its translate(0 24)
    final jr = jo == null
        ? null
        : waapi(
            jo,
            const [0, .3, .65, 1],
            const [
              [0],
              [-3],
              [2],
              [0],
            ],
          )[0];

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        final sh = ell(150, 210, 96, 10);
        canvas.drawOval(sh, Paint()..shader = fade(sh, kBlack, .5));
        if (glowO > 0) {
          final g = ell(150, 92, 80, 60);
          canvas.drawOval(
            g,
            Paint()..shader = fade(g, const Color(0xFFFFF3C4), .9 * glowO),
          );
        }
        // the cards
        canvas.save();
        canvas.translate(150, tf(174 - peek, 1));
        for (final (deg, col) in const [
          (-8.0, Color(0xFFE9ECF2)),
          (6.0, Color(0xFFF6F7FA)),
        ]) {
          canvas.save();
          canvas.rotate(deg * math.pi / 180);
          canvas.drawRRect(rrect(-40, -56, 80, 112, 7), fillP(col));
          canvas.restore();
        }
        canvas.restore();
        canvas.save();
        canvas.translate(150, tf(174 - peek - 28 * rise, 1));
        canvas.rotate(tf(-6 * math.sin(math.pi * done), 2) * math.pi / 180);
        canvas.scale(tf(1 + .06 * rise, 3));
        _card(canvas, c.primary, p);
        canvas.restore();
        // the pack
        canvas.save();
        if (jr != null) {
          canvas.rotate(jr * math.pi / 180);
        } else {
          canvas.translate(0, 24);
        }
        final body = svgPath('M88 68H212L208 196H92Z');
        canvas.drawPath(body, _foil(dBounds('M88 68H212L208 196H92Z'), p));
        canvas.save();
        canvas.clipRect(const Rect.fromLTRB(92, 66, 208, 200));
        skewX(canvas, -18);
        final holo = Rect.fromLTWH(holoX, 60, 60, 150);
        canvas.drawRect(
          holo,
          Paint()
            ..shader = svgLinear(
              holo,
              Offset.zero,
              const Offset(1, 0),
              const [
                Color(0x00FF8FD8),
                Color(0x8C8FE3FF),
                Color(0x99FFF6A8),
                Color(0x80B48FFF),
                Color(0x00FF8FD8),
              ],
              const [0, .3, .5, .7, 1],
            ),
        );
        canvas.restore();
        canvas.drawPath(
          svgPath('M92 196H208L210 206H90Z'),
          fillP(cmix(p, .65, kBlack)),
        );
        _crimp(canvas, 200, false);
        canvas.drawCircle(const Offset(150, 124), 26, fillP(op(kWhite, .14)));
        final star = svgPath(_star);
        canvas.drawPath(star, fillP(c.hl));
        canvas.drawPath(star, strokeP(kWhite, 1.6, join: StrokeJoin.round));
        canvas.drawRRect(rrect(114, 160, 72, 8, 4), fillP(op(kWhite, .8)));
        canvas.drawRRect(rrect(128, 174, 44, 5, 2.5), fillP(op(kWhite, .5)));
        canvas.drawLine(
          const Offset(98, 76),
          const Offset(98, 188),
          strokeP(op(kWhite, .35), 2, cap: StrokeCap.round),
        );
        final so = .75 * (1 - open);
        if (so > 0) {
          canvas.drawPath(
            dashPath(svgPath('M88 80H212'), [
              tf(4 * (1 - tear), 2),
              tf(3 + 120 * tear, 1),
            ]),
            strokeP(op(kWhite, so), 2.4),
          );
        }
        canvas.restore();
        // the lid
        layer(canvas, 1 - sp(open, .7, 1), () {
          canvas.save();
          canvas.translate(0, 24);
          canvas.translate(tf(60 * open, 1), tf(-30 * open, 1));
          rotateAbout(canvas, tf(28 * open, 1), 212, 80);
          canvas.drawPath(
            svgPath('M88 54H212V80H88Z'),
            _foil(const Rect.fromLTRB(88, 54, 212, 80), p),
          );
          canvas.drawPath(
            svgPath('M88 54H212V60H88Z'),
            fillP(cmix(p, .65, kBlack)),
          );
          _crimp(canvas, 58, true);
          canvas.restore();
        });
        // the sparks
        for (var i = 0; i < _sparks.length; i++) {
          final k = sp(done, .5 + i * .06, .8 + i * .03);
          final o = k > 0 && k < 1
              ? math.sin(math.pi * k)
              : (k >= 1 ? .7 : 0.0);
          if (o <= 0) continue;
          final (sx, sy) = _sparks[i];
          canvas.save();
          canvas.translate(sx, sy);
          canvas.drawPath(
            svgPath('M0 -7L1.4 -1.4L7 0L1.4 1.4L0 7L-1.4 1.4L-7 0L-1.4 -1.4Z'),
            fillP(op(const Color(0xFFFFF3C4), o)),
          );
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 10, 'Captain', c.ok, bad != null ? 0 : done);
    if (bad != null) errPill(canvas, 150, 10, bad, c, e: errIn(f, errorMs));
  }

  /// The captain's gold card, centred on the origin.
  static void _card(Canvas canvas, Color primary, Color p) {
    const r = Rect.fromLTWH(-40, -56, 80, 112);
    canvas.drawRRect(
      rrect(-40, -56, 80, 112, 7),
      Paint()
        ..shader = bbLinear(
          r,
          0,
          0,
          1,
          1,
          const [
            Color(0xFFFFF1B0),
            Color(0xFFF1C54A),
            Color(0xFFC8921E),
            Color(0xFFFFE08A),
          ],
          const [0, .4, .7, 1],
        ),
    );
    canvas.drawRRect(rrect(-35, -51, 70, 102, 5), strokeP(op(kWhite, .6), 1));
    canvas.drawPath(
      svgPath(
        'M-35 6C-20 -4 -10 -2 0 -6C12 -10 24 -4 35 0V46Q35 51 30 51H-30Q-35 51 -35 46Z',
      ),
      fillP(op(cmix(p, .75, kBlack), .9)),
    );
    canvas.drawCircle(const Offset(0, -16), 13, fillP(const Color(0xFF7B4A2C)));
    canvas.drawPath(
      svgPath('M-12 -20C-12 -34 12 -34 12 -20C8 -26 -6 -28 -12 -20Z'),
      fillP(const Color(0xFF2B1D14)),
    );
    canvas.drawPath(
      svgPath('M-24 8C-24 -4 -12 -6 0 -6C12 -6 24 -4 24 8Z'),
      fillP(p),
    );
    canvas.drawPath(svgPath('M-4 -6L0 0L4 -6'), fillP(op(kWhite, .85)));
    svgText(
      canvas,
      '91',
      -27,
      -34,
      size: 15,
      weight: 800,
      color: const Color(0xFF3D2A08),
    );
    canvas.drawRRect(
      rrect(-27, -30, 16, 3, 1.5),
      fillP(op(const Color(0xFF3D2A08), .6)),
    );
    canvas.drawRRect(rrect(-22, 20, 44, 5, 2.5), fillP(op(kWhite, .9)));
    for (final x in const [-26.0, -12.0, 2.0, 16.0]) {
      canvas.drawRRect(rrect(x, 31, 10, 9, 2), fillP(op(kWhite, .5)));
    }
    canvas.save();
    canvas.translate(28, -42);
    canvas.drawCircle(Offset.zero, 9, fillP(const Color(0xFF14141A)));
    svgText(
      canvas,
      'C',
      0,
      4,
      size: 11,
      weight: 800,
      color: const Color(0xFFFFD23F),
      anchor: 'middle',
    );
    canvas.restore();
  }
}
