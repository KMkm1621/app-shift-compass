import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs-2.js `jobs-invoice`: a freelancer's invoice on the desk beside a pen and a
/// coffee, its header in the brand colour. Each line item writes itself in and the total counts
/// up; sending, a small clock turns in the corner. You're in: a round rubber stamp slams down with
/// a check and "Paid" lights. An error strikes the total through in red; offline the desk greys.
class JobsInvoiceHero extends AuVectorHero {
  const JobsInvoiceHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The total's jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  static const _lines = [(.82, 480), (.64, 360), (.74, 400)];
  static const _at = [(.16, .425), (.44, .64), (.64, .85)];
  static const _total = 1240;

  static Paint _sh(Rect b, double a) => Paint()
    ..shader = svgRadial(
      b,
      const Offset(.5, .5),
      .5,
      [op(kBlack, a), op(kBlack, 0)],
      const [0, 1],
    );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final pp = brandPaint(c), ink = paperInk(c);
    final okp = lumOf(c.ok) > .25 ? const Color(0xFF1B7F45) : c.ok;
    final errp = lumOf(c.error) > .25 ? const Color(0xFFB3261E) : c.error;
    final done = sp(q, .93, 1), fail = bad != null && bad != 'offline';
    final jolt = joltOf(f, errorMs, 340);
    final jx = jolt == null
        ? 0.0
        : waapi(
            jolt,
            const [0, .3, .6, 1],
            const [
              [0],
              [-4],
              [3],
              [0],
            ],
          )[0];

    wire2(canvas, f, errorMs, 12, 'Paid', () {
      canvas.drawOval(ell(150, 208, 128, 14), _sh(ell(150, 208, 128, 14), .45));
      // the coffee
      canvas.save();
      canvas.translate(244, 176);
      canvas.drawOval(ell(2, 18, 30, 7), _sh(ell(2, 18, 30, 7), .45));
      canvas.drawOval(ell(0, 14, 26, 8), fillP(const Color(0xFFE9EAEE)));
      canvas.drawOval(ell(0, 12, 26, 8), fillP(const Color(0xFFFBFBFC)));
      const cup = 'M-15 -14L-13 10Q0 16 13 10L15 -14Z';
      dp(
        canvas,
        cup,
        Paint()
          ..shader = svgRadial(
            dBounds(cup),
            const Offset(.4, .35),
            .7,
            const [Color(0xFFFFFFFF), Color(0xFFD9DBE0)],
            const [0, 1],
          ),
      );
      canvas.drawOval(ell(0, -14, 15, 5), fillP(const Color(0xFFF4F5F7)));
      canvas.drawOval(
        ell(0, -13.4, 12.6, 3.8),
        Paint()
          ..shader = svgRadial(
            ell(0, -13.4, 12.6, 3.8),
            const Offset(.45, .4),
            .6,
            const [Color(0xFF8A5A3A), Color(0xFF4A2C1A)],
            const [0, 1],
          ),
      );
      dp(
        canvas,
        'M15 -8Q24 -8 23 0Q22 6 14 5',
        strokeP(const Color(0xFFE4E6EA), 3),
      );
      final steamO = bad != null
          ? 0.0
          : .5 + (still ? 0 : .3 * math.sin(t * 2));
      if (steamO > 0) {
        canvas.save();
        canvas.translate(0, still ? 0 : fx(-((t * 6) % 6), 2));
        dp(
          canvas,
          'M-4 -22q-4 -8 0 -14t0 -14M4 -22q-4 -8 0 -14',
          strokeP(op(kWhite, .5 * steamO), 2, cap: StrokeCap.round),
        );
        canvas.restore();
      }
      canvas.restore();

      // the invoice
      final d = fail ? 0.0 : done, land = sp(d, 0, .55);
      canvas.save();
      rotateAbout(canvas, -4, 150, 118);
      canvas.translate(0, fx(1.6 * math.sin(math.pi * sp(d, .5, .9)), 2));
      canvas.drawRRect(rrect(78, 27, 152, 190, 4), fillP(op(kBlack, .16)));
      final pap = rrect(74, 22, 152, 190, 4);
      canvas.drawRRect(
        pap,
        Paint()
          ..shader = svgLinearD(
            pap.outerRect,
            const [Color(0xFFFFFFFF), Color(0xFFEEEBE4)],
            const [0, 1],
          ),
      );
      dp(
        canvas,
        'M74 26Q74 22 78 22H222Q226 22 226 26V50H74Z',
        Paint()
          ..shader = svgLinearH(
            const Rect.fromLTRB(74, 22, 226, 50),
            [pp, cmix(pp, .7, kBlack)],
            const [0, 1],
          ),
      );
      canvas.drawCircle(const Offset(92, 36), 7, fillP(op(kWhite, .9)));
      dp(canvas, 'M89 36l2 2 4-4', strokeP(pp, 1.6, cap: StrokeCap.round));
      canvas.drawRRect(rrect(104, 32, 44, 4, 2), fillP(op(kWhite, .85)));
      canvas.drawRRect(rrect(104, 39, 28, 3, 1.5), fillP(op(kWhite, .55)));
      canvas.drawRRect(rrect(176, 32, 38, 8, 4), fillP(op(kWhite, .22)));
      canvas.drawRRect(rrect(86, 60, 40, 3.4, 1.7), fillP(op(ink, .55)));
      canvas.drawRRect(rrect(86, 67, 58, 3, 1.5), fillP(op(ink, .25)));
      canvas.drawRRect(rrect(176, 60, 38, 3, 1.5), fillP(op(ink, .25)));
      canvas.drawRRect(rrect(186, 67, 28, 3, 1.5), fillP(op(ink, .25)));
      dp(canvas, 'M86 84H214', strokeP(op(ink, .18), 1));
      var sum = 0.0;
      for (var i = 0; i < _lines.length; i++) {
        final (w, a) = _lines[i];
        final k = io(sp(q, _at[i].$1, _at[i].$2));
        canvas.drawRRect(
          rrect(86, 94.0 + i * 20, 10, 10, 2.5),
          fillP(cmix(pp, .22, kWhite)),
        );
        drawRect(
          canvas,
          102,
          96.0 + i * 20,
          fx(56 * w * k, 1),
          3.4,
          1.7,
          fillP(op(ink, .7)),
        );
        drawRect(
          canvas,
          102,
          102.0 + i * 20,
          fx(34 * w * sp(k, .4, 1), 1),
          2.6,
          1.3,
          fillP(op(ink, .28)),
        );
        if (k > .7) {
          svgText(
            canvas,
            enUs(a),
            214,
            103.0 + i * 20,
            size: 9,
            weight: 600,
            color: ink,
            anchor: 'end',
          );
        }
        sum += a * k;
      }
      dp(canvas, 'M86 160H214', strokeP(op(ink, .18), 1));
      canvas.drawRRect(
        rrect(140, 166, 78, 26, 5),
        fillP(cmix(pp, .12, kWhite)),
      );
      canvas.drawRRect(rrect(148, 176, 22, 3.4, 1.7), fillP(op(ink, .5)));
      final tot = jsRound(sum >= _total - 1 ? _total : sum);
      svgText(
        canvas,
        enUs(tot),
        212 + jx,
        184,
        size: 13,
        weight: 800,
        color: fail ? errp : ink,
        anchor: 'end',
      );
      if (fail) dp(canvas, 'M176 179H214', strokeP(errp, 2.2));
      // the clock
      final wait = fail ? 0.0 : sp(q, .86, .9) * (1 - sp(q, .93, .96));
      if (wait > 0) {
        canvas.save();
        canvas.translate(98, 180);
        layer(canvas, wait, () {
          canvas.drawCircle(Offset.zero, 9, fillP(kWhite));
          canvas.drawCircle(Offset.zero, 9, strokeP(op(ink, .5), 1.6));
          canvas.save();
          canvas.rotate(
            ((q * 2400) + (still ? 0 : t * 220)) % 360 * math.pi / 180,
          );
          dp(canvas, 'M0 0V-6', strokeP(ink, 1.6, cap: StrokeCap.round));
          canvas.restore();
          dp(canvas, 'M0 0H4', strokeP(ink, 1.6, cap: StrokeCap.round));
        });
        canvas.restore();
      }
      canvas.restore();

      // the pen
      canvas.save();
      canvas.translate(48, 150);
      canvas.rotate(-62 * math.pi / 180);
      canvas.drawRRect(
        rrect(-4, -46, 8, 78, 4),
        Paint()
          ..shader = svgLinearV(
            const Rect.fromLTWH(-4, -46, 8, 78),
            [cmix(pp, .6, kWhite), pp, cmix(pp, .55, kBlack)],
            const [0, .5, 1],
          ),
      );
      dp(canvas, 'M-4 32L0 44L4 32Z', fillP(const Color(0xFFC9CCD2)));
      dp(canvas, 'M-1 40L0 44L1 40Z', fillP(const Color(0xFF2B2C30)));
      canvas.drawRect(
        const Rect.fromLTWH(-4.6, -36, 9.2, 5),
        fillP(const Color(0xFFD7DBE1)),
      );
      canvas.drawRRect(rrect(2, -30, 2, 30, 1), fillP(const Color(0xFFE1E4E8)));
      canvas.drawRRect(rrect(-2.8, -44, 1.6, 70, .8), fillP(op(kWhite, .4)));
      canvas.restore();

      // the stamp: falls from above, big and tilted, and lands on the invoice
      final so = math.min(1.0, d * 3);
      if (so > 0) {
        layer(canvas, so, () {
          canvas.save();
          canvas.translate(176, 112);
          canvas.rotate(fx(-14 - 10 * (1 - land), 1) * math.pi / 180);
          canvas.scale(
            fx(
              1.7 - .7 * outC(land) + .06 * math.sin(math.pi * sp(d, .55, 1)),
              3,
            ),
          );
          canvas.drawCircle(Offset.zero, 34, strokeP(okp, 4));
          canvas.drawPath(
            dashPath(circlePath(0, 0, 27), const [3, 3]),
            strokeP(okp, 1.6),
          );
          dp(
            canvas,
            'M-12 1l8 8 17-18',
            strokeP(okp, 6, cap: StrokeCap.round, join: StrokeJoin.round),
          );
          canvas.restore();
        });
      }
    });
  }
}
