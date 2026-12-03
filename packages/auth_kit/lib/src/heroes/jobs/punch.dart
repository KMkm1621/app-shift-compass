import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs-2.js `jobs-punch`: a punch clock on the wall by the staff door, its time
/// card standing in the slot. The card slides down with the number; the code runs the hands up
/// to nine. You're in: the card jumps back up with today's time printed, the lamp turns green and
/// "Clocked in" pops. An error lights the lamp red and the card sticks; offline the clock greys.
class JobsPunchHero extends AuVectorHero {
  const JobsPunchHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The card's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static const double fxc = 150, fyc = 152;
  static const _hand = Color(0xFF24252A);
  static const _rule = Color(0xFFB9A782);

  // the 12 ticks: (x1, y1, x2, y2, width), as the JS prints them (toFixed(1))
  static final List<(double, double, double, double, double)> _ticks = [
    for (var i = 0; i < 12; i++)
      () {
        final a = i * 30 * math.pi / 180, r1 = i % 3 != 0 ? 30.0 : 27.0;
        return (
          fx(fxc + r1 * math.sin(a), 1),
          fx(fyc - r1 * math.cos(a), 1),
          fx(fxc + 32.5 * math.sin(a), 1),
          fx(fyc - 32.5 * math.cos(a), 1),
          i % 3 != 0 ? 1.2 : 2.4,
        );
      }(),
  ];

  static Paint _sh(Rect b) => Paint()
    ..shader = svgRadial(
      b,
      const Offset(.5, .5),
      .5,
      [op(kBlack, .4), op(kBlack, 0)],
      const [0, 1],
    );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final pp = brandPaint(c);
    final done = sp(q, .93, 1), fail = bad != null && bad != 'offline';
    final down = io(sp(q, .04, .45)), pop = fail ? 0.0 : done;
    final jolt = joltOf(f, errorMs, 360);
    final jy = jolt == null
        ? 0.0
        : waapi(
            jolt,
            const [0, .3, .7, 1],
            const [
              [0],
              [-8],
              [2],
              [0],
            ],
          )[0];
    final y =
        fx(
          6 +
              74 * down -
              40 * outC(sp(pop, 0, .5)) +
              6 * sp(pop, .5, 1) +
              (fail && q > .45 ? -6 : 0),
          1,
        ) +
        jy;
    final min = 30 + 29 * io(sp(q, .5, .86)) + sp(q, .9, .97);
    final mins = 8 * 60 + min;
    final lamp = fail
        ? c.error
        : done > .3
        ? c.ok
        : q > .86
        ? const Color(0xFFF2B33D)
        : const Color(0xFF4A4C52);

    void hand(String d, double deg, Color col, double w) {
      canvas.save();
      canvas.translate(fxc, fyc);
      canvas.rotate(deg * math.pi / 180);
      dp(canvas, d, strokeP(col, w, cap: StrokeCap.round));
      canvas.restore();
    }

    wire2(canvas, f, errorMs, 14, 'Clocked in', () {
      canvas.drawOval(ell(150, 214, 96, 10), _sh(ell(150, 214, 96, 10)));
      // the time card in the slot
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(0, -40, 300, 140));
      canvas.translate(0, y);
      canvas.drawRRect(
        rrect(124, 0, 52, 96, 3),
        Paint()
          ..shader = svgLinearH(
            const Rect.fromLTWH(124, 0, 52, 96),
            const [Color(0xFFF3E9D2), Color(0xFFE7D9BA)],
            const [0, 1],
          ),
      );
      canvas.drawRRect(
        rrect(124, 0, 52, 12, 3),
        fillP(cmix(pp, .45, const Color(0xFFE7D9BA))),
      );
      for (var i = 0; i < 6; i++) {
        canvas.drawLine(
          Offset(128, 24.0 + i * 11),
          Offset(172, 24.0 + i * 11),
          strokeP(_rule, .8),
        );
        canvas.drawLine(
          Offset(146, 17.0 + i * 11),
          Offset(146, 27.0 + i * 11),
          strokeP(_rule, .8),
        );
      }
      canvas.drawRRect(
        rrect(129, 17, 14, 3, 1.5),
        fillP(op(const Color(0xFF8A7A5C), .7)),
      );
      canvas.drawRRect(
        rrect(129, 28, 12, 3, 1.5),
        fillP(op(const Color(0xFF8A7A5C), .7)),
      );
      const blue = Color(0xFF3B3A8F);
      final pr = sp(pop, .2, .4);
      if (pr > 0) {
        svgText(
          canvas,
          '09:00',
          160,
          22.6,
          size: 8.4,
          weight: 800,
          color: op(blue, pr),
          anchor: 'middle',
          ls: .3,
        );
      }
      svgText(
        canvas,
        '17:02',
        160,
        33.6,
        size: 8.4,
        weight: 700,
        color: op(blue, .55),
        anchor: 'middle',
        ls: .3,
      );
      canvas.restore();
      // the clock
      canvas.drawRRect(rrect(91, 102, 124, 112, 16), fillP(op(kBlack, .2)));
      canvas.drawRRect(
        rrect(88, 98, 124, 112, 16),
        Paint()
          ..shader = svgLinearD(
            const Rect.fromLTWH(88, 98, 124, 112),
            [cmix(pp, .7, kWhite), pp, cmix(pp, .62, kBlack)],
            const [0, .55, 1],
          ),
      );
      dp(
        canvas,
        'M96 104H170',
        strokeP(op(kWhite, .45), 2, cap: StrokeCap.round),
      );
      canvas.drawRRect(
        rrect(118, 96, 64, 8, 4),
        fillP(const Color(0xFF1D1E22)),
      );
      canvas.drawRRect(rrect(120, 98, 60, 2, 1), fillP(op(kBlack, .6)));
      canvas.drawCircle(
        const Offset(fxc, fyc),
        40,
        Paint()
          ..shader = svgLinearD(
            ell(fxc, fyc, 40, 40),
            const [Color(0xFFF6F7F9), Color(0xFFA7ADB6), Color(0xFFE3E6EA)],
            const [0, .5, 1],
          ),
      );
      canvas.drawCircle(
        const Offset(fxc, fyc),
        35,
        Paint()
          ..shader = svgRadial(
            ell(fxc, fyc, 35, 35),
            const Offset(.42, .38),
            .7,
            const [Color(0xFFFFFFFF), Color(0xFFE6E2DA)],
            const [0, 1],
          ),
      );
      for (final (x1, y1, x2, y2, w) in _ticks) {
        canvas.drawLine(
          Offset(x1, y1),
          Offset(x2, y2),
          strokeP(const Color(0xFF2B2C31), w, cap: StrokeCap.round),
        );
      }
      hand('M0 4V-18', fx((mins / 60) * 30, 1), _hand, 3.6);
      hand('M0 6V-27', fx(min * 6, 1), _hand, 2.4);
      hand(
        'M0 8V-29',
        fx((still || bad != null ? q * 2000 : t * 360 / 60 * 6) % 360, 1),
        const Color(0xFFE0452B),
        1.1,
      );
      canvas.drawCircle(const Offset(fxc, fyc), 3, fillP(_hand));
      dp(
        canvas,
        'M124 130A34 34 0 0 1 154 118',
        strokeP(op(kWhite, .7), 3, cap: StrokeCap.round),
      );
      canvas.drawCircle(
        const Offset(200, 116),
        6.4,
        fillP(const Color(0xFF1D1E22)),
      );
      canvas.drawCircle(const Offset(200, 116), 4.4, fillP(lamp));
      canvas.drawCircle(const Offset(198.6, 114.6), 1.3, fillP(op(kWhite, .6)));
      final gl = fail ? 0.0 : done;
      if (gl > 0) {
        canvas.drawCircle(
          const Offset(200, 116),
          12,
          fillP(op(c.ok, .35 * gl)),
        );
      }
    });
  }
}
