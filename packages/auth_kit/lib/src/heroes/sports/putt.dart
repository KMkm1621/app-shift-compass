import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/sports.js `sports-putt`: a putting green at dusk, the flag in the brand colour.
/// The putter strikes as you start; the ball rolls along its breaking line as the form fills,
/// slows, and hangs on the lip of the cup while it sends. You're in: it drops, a ring ripples round
/// the hole, the flag lifts and a "Birdie" tag pops. A wrong answer lips it out; offline the green
/// goes grey.
class SportsPuttHero extends AuVectorHero {
  const SportsPuttHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The ball's knock (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const double hx = 204, hy = 126;
  static const List<(double, double)> _p = [
    (66, 202),
    (92, 150),
    (222, 172),
    (hx - 1, hy + .5),
  ];
  static const _dimples = [
    (-2.2, -2.4),
    (1.6, -2.8),
    (2.8, .4),
    (-.4, 1.8),
    (-3.0, .6),
    (.6, -.6),
  ];
  static final Rect _green = ell(150, 150, 138, 60);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        miss = bad != null && !off;
    // the putter: addresses the ball, draws back, strikes, then steps out of the picture
    final strike = sp(q, .14, .22), away = sp(q, .26, .4);
    final ang = strike < .6
        ? -14 * io(strike / .6)
        : -14 + 22 * outC((strike - .6) / .4);
    final lineO = off ? .15 : .45 * sp(q, .08, .2) * (1 - done);
    // the ball: rolls with the form, slows on the lip while sending, drops when you are in
    var k = .9 * io(sp(q, .2, .85));
    k = lerp(k, .975, outC(sp(q, .85, .92)));
    k = lerp(k, 1, done);
    if (miss) k = .975;
    var (x, y) = bez(_p, k);
    final wob = !still && bad == null && q > .86 && q < .93
        ? math.sin(t * 9) * .5
        : 0.0;
    if (miss) {
      x += 12;
      y += 5;
    }
    final drop = sp(done, .3, 1), r = lerp(9.6, 6.2, k) * (1 - .55 * drop);
    final ringO = bad != null
        ? 0.0
        : (done > .3 ? (1 - sp(done, .3, 1)) * .9 : 0.0);
    final w = still ? 0.0 : math.sin(t * 2.4),
        lift = bad != null ? 0.0 : -10 * back(done);
    // the knock: translate keyframes added to the ball's own transform
    final jo = joltOf(f, errorMs, 420);
    final kn = jo == null
        ? const [0.0, 0.0]
        : waapi(
            jo,
            const [0, .6, 1],
            const [
              [-12, -5],
              [3, 1],
              [0, 0],
            ],
          );

    filtered(canvas, sat: off ? .12 : null, bright: off ? .85 : 1, () {
      canvas.drawOval(
        ell(150, 160, 150, 68),
        fillP(op(kBlack, .3))..maskFilter = blurM(2.4),
      );
      canvas.drawOval(ell(150, 152, 148, 66), fillP(const Color(0xFF2C6A30)));
      canvas.drawOval(
        _green,
        Paint()
          ..shader = svgRadial(
            _green,
            const Offset(.38, .3),
            .8,
            const [Color(0xFF8FD06B), Color(0xFF5AA748), Color(0xFF2F7A35)],
            const [0, .55, 1],
          ),
      );
      canvas.save();
      canvas.clipPath(Path()..addOval(_green));
      for (var i = 0; i < 12; i++) {
        canvas.save();
        rotateAbout(canvas, -24, 150, 150);
        canvas.drawRect(
          Rect.fromLTWH(-40.0 + i * 34, 40, 17, 200),
          fillP(op(kWhite, .05)),
        );
        canvas.restore();
      }
      canvas.drawOval(ell(190, 196, 120, 40), fillP(op(kBlack, .1)));
      canvas.restore();
      // the line of the putt, in dots
      if (lineO > 0) {
        final line = Path()
          ..moveTo(_p[0].$1, _p[0].$2)
          ..cubicTo(_p[1].$1, _p[1].$2, _p[2].$1, _p[2].$2, _p[3].$1, _p[3].$2);
        canvas.drawPath(
          dashPath(line, const [.1, 5]),
          strokeP(op(kWhite, lineO), 1.6, cap: StrokeCap.round),
        );
      }
      // the cup
      canvas.drawOval(
        ell(hx, hy + 1, 11.5, 5),
        fillP(op(const Color(0xFFCFEAB8), .35)),
      );
      canvas.drawOval(ell(hx, hy, 10, 4.2), fillP(const Color(0xFF0C140C)));
      canvas.drawPath(
        svgPath('M${_n(hx - 9.6)} ${_n(hy - .6)}a10 4.2 0 0 1 19.2 0'),
        fillP(const Color(0xFF26381F)),
      );
      if (ringO > 0) {
        final g = sp(done, .3, 1);
        canvas.drawOval(
          ell(hx, hy, 12 + 26 * g, 5 + 11 * g),
          strokeP(op(kWhite, ringO), 1.6),
        );
      }
      // the flag: waves (idle) and lifts out of the cup when you are in
      canvas.save();
      canvas.translate(0, lift);
      clipped(
        canvas,
        filterRegion(const Rect.fromLTRB(hx + 3, hy - 6, hx + 48, hy), .5),
        () {
          canvas.drawLine(
            const Offset(hx + 3, hy),
            const Offset(hx + 48, hy - 6),
            strokeP(op(kBlack, .18), 2.4, cap: StrokeCap.round)
              ..maskFilter = blurM(1),
          );
        },
      );
      const stick = Rect.fromLTWH(hx - 1.3, 30, 2.6, hy - 30);
      canvas.drawRRect(
        rrect(stick.left, stick.top, stick.width, stick.height, 1.3),
        Paint()
          ..shader = svgLinear(
            stick,
            Offset.zero,
            const Offset(1, 0),
            const [Color(0xFFFFFFFF), Color(0xFFA9B0B8)],
            const [0, 1],
          ),
      );
      const y0 = 31.0;
      final fl = Path()
        ..moveTo(hx + 1, y0)
        ..cubicTo(
          hx + 14,
          y0 + 2 + w * 2,
          hx + 24,
          y0 - 3 - w * 2,
          hx + 40,
          y0 + 4 + w,
        )
        ..cubicTo(
          hx + 26,
          y0 + 9 - w,
          hx + 16,
          y0 + 13 + w * 2,
          hx + 1,
          y0 + 16,
        )
        ..close();
      canvas.drawPath(
        fl,
        Paint()
          ..shader = bbLinear(
            tightBounds(fl),
            0,
            0,
            1,
            1,
            [cmix(c.primary, .8, kWhite), cmix(c.primary, .7, kBlack)],
            const [0, 1],
          ),
      );
      canvas.drawCircle(
        const Offset(hx, 30),
        2.2,
        fillP(const Color(0xFFF4F4F2)),
      );
      canvas.restore();
      // the putter
      layer(canvas, 1 - away, () {
        canvas.save();
        rotateAbout(canvas, tf(ang, 2), 18, 70);
        canvas.drawLine(
          const Offset(18, 70),
          const Offset(58, 188),
          strokeP(const Color(0xFF2B2F36), 3, cap: StrokeCap.round),
        );
        canvas.drawLine(
          const Offset(18, 70),
          const Offset(58, 188),
          strokeP(op(kWhite, .3), 1, cap: StrokeCap.round),
        );
        canvas.drawLine(
          const Offset(16, 64),
          const Offset(20, 78),
          strokeP(const Color(0xFF1D2026), 6, cap: StrokeCap.round),
        );
        const head = Rect.fromLTWH(44, 186, 22, 8);
        canvas.drawRRect(
          rrect(44, 186, 22, 8, 3),
          Paint()
            ..shader = bbLinear(
              head,
              0,
              0,
              1,
              1,
              const [Color(0xFFF4F6F8), Color(0xFF8D96A1), Color(0xFFD9DEE3)],
              const [0, .5, 1],
            ),
        );
        canvas.restore();
      });
      // the ball's shadow (its style opacity overrides the .35 attribute, as the HTML does)
      final bsx = tf(x + 1.5, 2),
          bsy = tf(y + r * .7, 2),
          bsr = ell(bsx, bsy, r, r * .38);
      if (drop < 1) {
        clipped(canvas, filterRegion(bsr, .5), () {
          canvas.drawOval(
            bsr,
            fillP(op(const Color(0xFF0D2A10), 1 - drop))..maskFilter = blurM(1),
          );
        });
      }
      // the ball
      layer(canvas, 1 - drop, () {
        canvas.save();
        canvas.translate(kn[0], kn[1]);
        canvas.translate(tf(x + wob, 2), tf(y + 2.4 * drop, 2));
        canvas.scale(tf(r / 7, 3));
        const b = Rect.fromLTRB(-7, -7, 7, 7);
        canvas.drawCircle(
          Offset.zero,
          7,
          Paint()
            ..shader = svgRadial(
              b,
              const Offset(.35, .3),
              .75,
              const [Color(0xFFFFFFFF), Color(0xFFECEFF2), Color(0xFFB9C0C8)],
              const [0, .7, 1],
            ),
        );
        for (final (dx, dy) in _dimples) {
          canvas.drawCircle(Offset(dx, dy), .7, fillP(op(kBlack, .1)));
        }
        canvas.drawCircle(const Offset(-2.4, -2.6), 1.8, fillP(op(kWhite, .9)));
        canvas.restore();
      });
      // the tags (round 1: the tag's opacity is done itself)
      final d = bad != null ? 0.0 : done;
      popPill(canvas, 150, 10, 'Birdie', c.ok, d, opacity: d);
      if (bad != null) {
        errPill(
          canvas,
          150,
          10,
          bad,
          c,
          e: errIn(f, errorMs),
          words: const {'wrong': 'Lipped out'},
        );
      }
    });
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
