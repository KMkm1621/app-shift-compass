import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating-2.js `dating-stack`: a pile of profile cards, sky, sea and city behind each
/// face. They fan out like a hand as you type your number; with the code the top card tilts right
/// and a heart stamp lands; when you are in your card slides in, the two overlap and a big heart
/// bursts: "Matched". An error sends the top card back to the pile; offline the cards grey.
class DatingStackHero extends AuVectorHero {
  const DatingStackHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The top card's jolt (380 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 380;

  static const _bg = [
    [Color(0xFF9FD2FF), Color(0xFFFFD6A5)],
    [Color(0xFF7FD1C7), Color(0xFF2D6F8C)],
    [Color(0xFFFFC4D0), Color(0xFF9B6BD1)],
    [Color(0xFFFFE3A3), Color(0xFFE07A5F)],
  ];
  static const _shirt = [
    Color(0xFFE85D75),
    Color(0xFF3A6EA5),
    Color(0xFF6B4F8F),
    Color(0xFF2F7D6B),
  ];
  static const _k = [4, 1, 3, 0];

  /// `card(i, k)`.
  void _card(Canvas canvas, int i, Color pp) {
    canvas.drawRRect(
      rrect(-44 + 2, -62 + 4, 88, 124, 12),
      fillP(op(kBlack, .18)),
    );
    canvas.drawRRect(rrect(-44, -62, 88, 124, 12), fillP(kWhite));
    final ph = rrect(-39, -57, 78, 92, 8);
    canvas.save();
    canvas.clipRRect(ph);
    canvas.drawRect(
      ph.outerRect,
      Paint()
        ..shader = bbLinear(ph.outerRect, 0, 0, 0, 1, _bg[i], const [0, 1]),
    );
    if (i == 1) {
      canvas.drawPath(
        svgPath('M-39 10Q-10 0 39 14V35H-39Z'),
        fillP(op(kWhite, .25)),
      );
    } else if (i == 2) {
      canvas.drawPath(
        svgPath('M-39 20V0H-28V-12H-18V4H-6V-20H4V6H18V-6H30V20Z'),
        fillP(op(kBlack, .15)),
      );
    } else {
      canvas.drawCircle(const Offset(24, -40), 9, fillP(op(kWhite, .6)));
    }
    canvas.save();
    canvas.translate(0, 6);
    drawPerson(canvas, _k[i], _shirt[i], .62);
    canvas.restore();
    canvas.restore();
    canvas.drawRRect(rrect(-36, 41, 40, 6, 3), fillP(const Color(0xFF2B2C33)));
    canvas.drawRRect(
      rrect(-36, 51, 26, 4, 2),
      fillP(op(const Color(0xFF2B2C33), .35)),
    );
    canvas.drawCircle(const Offset(30, 48), 7, fillP(cmix(pp, .15, kWhite)));
    canvas.save();
    canvas.translate(30, 48);
    canvas.drawPath(heartPath(.45), fillP(pp));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final pp = brandPaint(c);
    final done = sp(q, .93, 1),
        fail = bad != null && bad != 'offline',
        off = bad == 'offline';
    final fan = io(sp(q, .04, .45)) * (1 - io(done));
    final like = fail ? 0.0 : io(sp(q, .5, .85)), m = fail ? 0.0 : io(done);
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final topJ = jolting
        ? waapi(
            runOf(f.err, errorMs, 380),
            const [0, .4, 1],
            const [
              [0],
              [-14],
              [0],
            ],
          )[0]
        : 0.0;

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        final sh = ell(150, 206, 110, 10);
        canvas.drawOval(sh, softEll(sh, kBlack, .4));
        final glowO = fail ? 0.0 : done;
        if (glowO > 0) {
          final g = ell(150, 110, 90, 80);
          canvas.drawOval(g, softEll(g, c.hl, .7, glowO));
        }
        // drawn back to front: j 0 is the bottom card (yours), j 3 the top (theirs); when you are in
        // yours comes to the front
        final order = m > .3 ? const [1, 2, 3, 0] : const [0, 1, 2, 3];
        for (final j in order) {
          final i = 3 - j; // 0 = top
          var x = 150.0, y = 116.0, r = 0.0;
          if (i > 0) {
            r = (i - 2) * 9 * fan;
            x = 150 + (i - 2) * 26 * fan;
            y = 116 + (i - 2).abs() * 6 * fan;
          }
          if (i == 0) {
            r = 12 * like - (fail ? 4 : 0);
            x = 150 + 26 * like;
            y = 116 - 4 * like;
          }
          if (i == 0) {
            x = lerp(x, 182, m);
            r = lerp(r, 8, m);
          }
          if (i == 3) {
            x = lerp(x, 118, m);
            r = lerp(r, -8, m);
            y = lerp(y, 116, m);
          }
          if (i == 1 || i == 2) {
            x = lerp(x, 150, m);
            y = lerp(y, 124, m);
            r = lerp(r, 0, m);
          }
          final bob = still || i != 0 ? 0.0 : math.sin(t * 2) * 1.2 * (1 - m);
          canvas.save();
          if (i == 0) canvas.translate(topJ, 0);
          canvas.translate(fx(x, 1), fx(y + bob, 1));
          canvas.rotate(fx(r, 1) * math.pi / 180);
          layer(
            canvas,
            i == 1 || i == 2 ? 1 - .5 * m : 1,
            () => _card(canvas, i, pp),
          );
          canvas.restore();
        }
        // the heart stamp on the top card
        final st = sp(like, .5, 1) * (1 - m);
        if (st > 0) {
          canvas.save();
          canvas.translate(
            fx(150 + 26 * like + 18, 1),
            fx(116 - 4 * like - 34, 1),
          );
          canvas.scale(fx(.5 + .5 * back(st), 3));
          canvas.rotate(12 * math.pi / 180);
          layer(canvas, st, () {
            canvas.drawCircle(Offset.zero, 15, fillP(pp));
            canvas.drawCircle(Offset.zero, 15, strokeP(kWhite, 2.4));
            canvas.drawPath(heartPath(.75), fillP(kWhite));
          });
          canvas.restore();
        }
        // the big heart where the two cards meet
        final b = fail ? 0.0 : sp(done, .4, 1);
        if (b > 0) {
          final beat = still
              ? 1.0
              : 1 + .05 * math.max(0.0, math.sin(t * 5)) * b;
          canvas.save();
          canvas.translate(150, fx(100 - 6 * b, 1));
          canvas.scale(fx((.3 + .7 * back(b)) * beat, 3));
          layer(canvas, math.min(1.0, b * 2), () {
            final hp = heartPath(2.6);
            canvas.drawPath(hp, fillP(pp));
            canvas.drawPath(hp, strokeP(kWhite, 2.4));
            canvas.drawPath(
              Path()
                ..moveTo(-14, -10)
                ..quadraticBezierTo(-16, -2, -10, 2),
              strokeP(op(kWhite, .6), 2.4, cap: StrokeCap.round),
            );
          });
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 6, 'Matched', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        6,
        bad,
        c,
        e: jolting ? runOf(f.err, errorMs, 260) : 1,
      );
    }
  }
}
