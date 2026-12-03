import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs.js `jobs-pipeline`: three lanes on a white board (applied, interview,
/// offer). Your card drops into the first lane and hops lane to lane as the form fills, lighting
/// each lane's icon and the line between them. Sending, it lifts. You're in: the offer lane turns
/// green, a check lands, confetti bursts and "Offer in" pops. An error shakes the card back and
/// edges it red; offline the drawing greys (saturate .1, opacity .75).
class JobsPipelineHero extends AuVectorHero {
  const JobsPipelineHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The card's shake (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const xs = [72.0, 150.0, 228.0];
  static const double y0 = 112;
  static const _ink0 = Color(0xFF0B1020);

  // the confetti: (angle, distance) as the JS prints them (toFixed)
  static final List<(double, double)> _cf = [
    for (var i = 0; i < 12; i++)
      (fx((i / 12) * math.pi * 2 + .3, 3), (30 + (i * 37) % 22).toDouble()),
  ];

  static void _ghost(Canvas canvas, double x, double y, double o) {
    layer(canvas, o, () {
      final r = rrect(x - 28, y - 13, 56, 26, 7);
      canvas.drawRRect(r, fillP(kWhite));
      canvas.drawRRect(r, strokeP(op(kBlack, .06), 1));
      canvas.drawCircle(Offset(x - 17, y), 5, fillP(const Color(0xFFD9DDE3)));
      canvas.drawRRect(
        rrect(x - 8, y - 5, 26, 4, 2),
        fillP(const Color(0xFFCDD2D9)),
      );
      canvas.drawRRect(
        rrect(x - 8, y + 2, 16, 3.5, 1.75),
        fillP(const Color(0xFFE1E4E9)),
      );
    });
  }

  static void _icon(Canvas canvas, int i, Color gc) {
    switch (i) {
      case 0:
        canvas.drawRRect(rrect(-4.5, -6, 9, 12, 1.6), strokeP(gc, 1.8));
        dp(
          canvas,
          'M-2 -2h4M-2 1h4M-2 3.6h2.6',
          strokeP(gc, 1.4, cap: StrokeCap.round),
        );
      case 1:
        dp(
          canvas,
          'M-6 -4.6a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v5.6a2 2 0 0 1-2 2h-4l-3.4 2.6v-2.6h-.6a2 2 0 0 1-2-2z',
          strokeP(gc, 1.8, join: StrokeJoin.round),
        );
      default:
        const d =
            'M0 -6.6l1.9 4 4.4.5-3.3 3 .9 4.3L0 3l-3.9 2.2.9-4.3-3.3-3 4.4-.5z';
        dp(canvas, d, fillP(gc));
        dp(canvas, d, strokeP(gc, 1.2, join: StrokeJoin.round));
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        hit = bad != null && !off;
    final k1 = io(sp(q, .32, .44)), k2 = io(sp(q, .64, .8));
    var x = xs[0] + (xs[1] - xs[0]) * k1 + (xs[2] - xs[1]) * k2;
    final hop =
        math.sin(math.pi * sp(q, .32, .44)) +
        math.sin(math.pi * sp(q, .64, .8));
    final enter = sp(q, .14, .24), lift = sp(q, .86, .92) * (1 - done);
    if (hit) x -= 10;
    final y =
        y0 -
        26 * hop -
        30 * (1 - back(enter)) -
        6 * lift +
        (still ? 0 : math.sin(t * 2) * 1.2 * lift);
    final rot = -6 * hop + (hit ? -3 : 0);
    final stage = [enter > .5, k1 > .5, k2 > .5];
    final jolt = joltOf(f, errorMs, 420);
    final jx = jolt == null
        ? 0.0
        : waapi(
            jolt,
            const [0, .25, .5, .75, 1],
            const [
              [0],
              [-8],
              [6],
              [-3],
              [0],
            ],
          )[0];
    final laneC = cmix(c.ink, .05, kWhite);

    filtered(canvas, sat: off ? .1 : null, opacity: off ? .75 : 1, () {
      canvas.drawOval(ell(150, 218, 122, 8), fillP(op(_ink0, .08)));
      final panel = rrect(22, 36, 256, 178, 20);
      dropShadows(
        canvas,
        [(2, 1.5, op(_ink0, .1)), (12, 12, op(_ink0, .09))],
        () {
          canvas.drawRRect(
            panel,
            Paint()
              ..shader = svgLinearV(
                panel.outerRect,
                const [Color(0xFFFFFFFF), Color(0xFFF6F7F9)],
                const [0, 1],
              ),
          );
        },
      );
      for (var i = 0; i < 3; i++) {
        final fill = i == 2 && done > 0 && bad == null
            ? cmix(c.ok, jsRound(14 * done) / 100, kWhite)
            : laneC;
        canvas.drawRRect(rrect(xs[i] - 36, 50, 72, 150, 13), fillP(fill));
      }
      canvas.drawPath(
        dashPath(svgPath('M86 70H136M164 70H214'), const [1, 5]),
        strokeP(const Color(0xFFD5D9DF), 2.4, cap: StrokeCap.round),
      );
      final trC = off ? c.muted : c.primary;
      canvas.drawPath(
        svgTrim(svgPath('M86 70H136'), k1),
        strokeP(trC, 2.6, cap: StrokeCap.round),
      );
      canvas.drawPath(
        svgTrim(svgPath('M164 70H214'), k2),
        strokeP(trC, 2.6, cap: StrokeCap.round),
      );
      for (var i = 0; i < 3; i++) {
        final on = stage[i] && !off, win = i == 2 && done > .4 && bad == null;
        final fill = win
            ? c.ok
            : on
            ? c.primary
            : const Color(0xFFE3E6EA);
        final gc = win
            ? onOf(c.ok)
            : on
            ? c.onPrimary
            : const Color(0xFF8A919C);
        canvas.save();
        canvas.translate(xs[i], 70);
        canvas.drawCircle(Offset.zero, 12.5, fillP(fill));
        _icon(canvas, i, gc);
        canvas.restore();
      }
      _ghost(canvas, xs[0], 150, .95);
      _ghost(canvas, xs[0], 180, .7);
      _ghost(canvas, xs[1], 165, .85);
      _ghost(canvas, xs[2], 180, .6);
      // the confetti
      final cfO = bad != null
          ? 0.0
          : done > 0 && done < 1
          ? 1.0
          : done >= 1
          ? .85
          : 0.0;
      if (cfO > 0) {
        final cols = [
          c.primary,
          c.ok,
          const Color(0xFFF5A524),
          cmix(c.primary, .45, kWhite),
        ];
        for (var i = 0; i < _cf.length; i++) {
          final (a, d0) = _cf[i];
          final d = d0 * io(done);
          canvas.save();
          canvas.translate(
            fx(xs[2] + math.cos(a) * d, 1),
            fx(y0 + math.sin(a) * d * .8 + 10 * done * done, 1),
          );
          canvas.rotate(jsRound(a * 57 + 220 * done) * math.pi / 180);
          canvas.drawRRect(
            rrect(-2.5, -4, 5, 8, 1.2),
            fillP(op(cols[i % 4], cfO)),
          );
          canvas.restore();
        }
      }
      // your card
      if (enter > 0) {
        canvas.save();
        canvas.translate(fx(x, 2), fx(y, 2));
        canvas.rotate(fx(rot, 2) * math.pi / 180);
        canvas.scale(1.2);
        layer(canvas, enter, () {
          dropShadows(canvas, [
            (2, 1.5, op(_ink0, .14)),
            (10, 7, op(_ink0, .2)),
          ], () => _card(canvas, f, done, hit, jx));
        });
        canvas.restore();
      }
      tagPill1(canvas, 18, 'Offer in', c.ok, bad != null ? 0 : done);
      if (bad != null) {
        final e = f.errKind != null && f.errKind != 'offline'
            ? runOf(f.err, errorMs, 260)
            : 1.0;
        errPill1(canvas, 18, bad, c, e: e);
      }
    });
  }

  void _card(Canvas canvas, AuHeroFrame f, double done, bool hit, double jx) {
    final c = f.colors, p = c.primary, bad = f.state;
    canvas.save();
    canvas.translate(jx, 0);
    final cb = rrect(-32, -22, 64, 44, 9);
    canvas.drawRRect(cb, fillP(kWhite));
    canvas.drawRRect(cb, strokeP(hit ? c.error : op(kBlack, .06), 2));
    dp(canvas, 'M-32 -13a9 9 0 0 1 9-9h1v44h-1a9 9 0 0 1-9-9z', fillP(p));
    canvas.drawCircle(const Offset(-10, -6), 7, fillP(cmix(p, .22, kWhite)));
    canvas.drawCircle(const Offset(-10, -8), 2.8, fillP(p));
    dp(canvas, 'M-15 -1.5a5 4 0 0 1 10 0', fillP(p));
    canvas.drawRRect(
      rrect(1, -10, 24, 4.5, 2.25),
      fillP(const Color(0xFF1D2027)),
    );
    canvas.drawRRect(
      rrect(1, -2, 16, 3.6, 1.8),
      fillP(const Color(0xFF9AA1AB)),
    );
    canvas.drawRRect(rrect(-17, 8, 30, 7, 3.5), fillP(cmix(p, .16, kWhite)));
    canvas.drawRRect(rrect(-13, 10.5, 14, 2, 1), fillP(p));
    canvas.restore();
    // the check
    final ckO = bad != null ? 0.0 : done;
    if (ckO > 0) {
      canvas.save();
      canvas.translate(30, -20);
      canvas.scale(fx(.4 + .6 * back(done), 3));
      layer(canvas, ckO, () {
        canvas.drawCircle(Offset.zero, 9, fillP(c.ok));
        canvas.drawCircle(Offset.zero, 9, strokeP(kWhite, 2));
        dp(
          canvas,
          'M-4 0l2.8 2.8 5.4-5.4',
          strokeP(
            onOf(c.ok),
            2.2,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
      });
      canvas.restore();
    }
  }
}
