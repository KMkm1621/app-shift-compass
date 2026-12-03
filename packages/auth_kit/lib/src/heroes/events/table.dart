import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events-2.js `events-table`: a long party table under a cloth in the brand colour,
/// seen from the end. It is laid as the form fills (plates and cutlery, glasses, then flowers and
/// candles); sending, the candles are lit; you're in: a string of lights above it comes on bulb by
/// bulb and an "All set" tag pops. An error blows the candles out; offline the table greys.
class EventsTableHero extends AuVectorHero {
  const EventsTableHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The centrepiece's jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  static const _seats = [
    (96.0, 128.0, .78),
    (150.0, 128.0, .78),
    (204.0, 128.0, .78),
    (84.0, 160.0, 1.0),
    (150.0, 160.0, 1.0),
    (216.0, 160.0, 1.0),
  ];
  static final List<(double, double)> _bulbs = [
    for (var i = 0; i < 9; i++)
      (40 + i * 27.5, fx(44 + 28 * math.sin(math.pi * i / 8), 1)),
  ];
  static final Path _string = () {
    final p = Path()..moveTo(34, 40);
    for (final (x, y) in _bulbs) {
      p.lineTo(x, y);
    }
    return p..lineTo(266, 40);
  }();
  static const _cloth = 'M58 112H242L282 176H18Z';
  static const _skirt =
      'M18 176H282L284 206Q270 200 256 206Q242 200 228 206Q214 200 200 206Q186 200 172 206Q158 200 144 206Q130 200 116 206Q102 200 88 206Q74 200 60 206Q46 200 32 206Q18 200 16 206Z';

  static const _silver = Color(0xFFB9BEC6);

  static void _plate(Canvas canvas) {
    canvas.drawOval(ell(0, 1.6, 17, 6.4), fillP(op(kBlack, .12)));
    canvas.drawOval(ell(0, 0, 17, 6.4), fillP(const Color(0xFFFBFBFA)));
    canvas.drawOval(ell(0, 0, 11, 4), strokeP(const Color(0xFFE1DDD6), 1));
    canvas.drawOval(ell(-4, -2, 6, 1.4), fillP(kWhite));
    canvas.drawPath(
      svgPath('M-22 -4L-21 6M-24 -4V-1M-20 -4V-1'),
      strokeP(_silver, 1.3, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M21 -4Q23 0 21 6'),
      strokeP(_silver, 1.6, cap: StrokeCap.round),
    );
  }

  static void _glass(Canvas canvas, Color p) {
    canvas.drawPath(
      svgPath('M-4 -14Q-5 -5 0 -3Q5 -5 4 -14Z'),
      fillP(op(const Color(0xFFE9F4FB), .85)),
    );
    canvas.drawPath(
      svgPath('M-3.6 -9Q-4 -5 0 -3.6Q4 -5 3.6 -9Z'),
      fillP(op(cmix(p, .55, AuHex.color('#7a1030')), .85)),
    );
    canvas.drawPath(
      svgPath('M0 -3V4M-3.4 4.4H3.4'),
      strokeP(const Color(0xFFDFE8EE), 1.2, cap: StrokeCap.round),
    );
    canvas.drawPath(svgPath('M-2.6 -13Q-3.2 -8 -1.6 -6'), strokeP(kWhite, .9));
  }

  static void _candle(Canvas canvas, double lit, double fl) {
    canvas.drawRRect(
      rrect(-2.6, -20, 5.2, 20, 1.2),
      fillP(const Color(0xFFF7F1E3)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-2.6, -20, 1.6, 20),
      fillP(op(kWhite, .7)),
    );
    canvas.drawLine(
      const Offset(0, -20),
      const Offset(0, -23),
      strokeP(const Color(0xFF2B2622), .8),
    );
    if (lit > 0) {
      canvas.save();
      canvas.translate(0, -23);
      canvas.scale(fx(lit * fl, 3), fx(lit * (2 - fl), 3));
      canvas.translate(0, 23);
      layer(canvas, lit, () {
        canvas.drawOval(
          ell(0, -27, 5, 7),
          fillP(op(const Color(0xFFFFD57A), .35)),
        );
        canvas.drawPath(
          svgPath('M0 -32Q3 -27 0 -23Q-3 -27 0 -32Z'),
          fillP(const Color(0xFFFFB53A)),
        );
        canvas.drawPath(
          svgPath('M0 -29Q1.3 -26.5 0 -24.4Q-1.3 -26.5 0 -29Z'),
          fillP(const Color(0xFFFFF3C8)),
        );
      });
      canvas.restore();
    }
    canvas.drawOval(ell(0, 1, 5, 1.6), fillP(const Color(0xFFC9A86A)));
  }

  static void _flowers(Canvas canvas, Color p) {
    canvas.drawOval(ell(0, 2, 12, 4), fillP(op(kBlack, .12)));
    canvas.drawPath(
      svgPath('M-6 0Q-7 -8 -4 -10H4Q7 -8 6 0Z'),
      fillP(const Color(0xFFDFE9EE)),
    );
    canvas.drawPath(
      svgPath('M-3 -10Q-10 -18 -14 -16M0 -10Q0 -20 -2 -24M3 -10Q10 -18 14 -15'),
      strokeP(const Color(0xFF4F8A4C), 1.4),
    );
    final heads = [
      (-14.0, -18.0, const Color(0xFFFF8FB1)),
      (-2.0, -26.0, p),
      (14.0, -17.0, const Color(0xFFFFD45E)),
      (-7.0, -21.0, kWhite),
      (7.0, -23.0, const Color(0xFFFF8FB1)),
    ];
    for (final (x, y, fc) in heads) {
      canvas.save();
      canvas.translate(x, y);
      for (final a in const [0, 72, 144, 216, 288]) {
        canvas.save();
        canvas.rotate(a * math.pi / 180);
        canvas.drawOval(ell(0, -3, 2.4, 3.4), fillP(fc));
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, 1.8, fillP(const Color(0xFFFFCF4A)));
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1), fail = bad != null, off = bad == 'offline';
    final lit = fail ? 0.0 : sp(q, .86, .9);
    final jolt = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 340),
            const [0, .3, .7, 1],
            const [
              [0],
              [-4],
              [1],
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
        // the warm light
        final warmO = fail ? 0.0 : .5 * lit + .5 * done;
        if (warmO > 0) {
          final w = ell(150, 140, 150, 80);
          canvas.drawOval(
            w,
            Paint()
              ..shader = bbRadial(
                w,
                .5,
                .5,
                .5,
                [
                  op(const Color(0xFFFFCF7A), .4 * warmO),
                  op(const Color(0xFFFFCF7A), 0),
                ],
                const [0, 1],
              ),
          );
        }
        // the string of lights
        canvas.drawPath(_string, strokeP(const Color(0xFF3B3540), 1.2));
        for (var i = 0; i < 9; i++) {
          final (x, y) = _bulbs[i];
          final on = fail ? 0.0 : sp(done, i / 12, i / 12 + .25);
          canvas.save();
          canvas.translate(x, y);
          final bgO = on * (still ? 1 : .85 + .15 * math.sin(t * 2 + i));
          if (bgO > 0) {
            final r = Rect.fromCircle(center: const Offset(0, 6), radius: 10);
            canvas.drawCircle(
              const Offset(0, 6),
              10,
              Paint()
                ..shader = bbRadial(
                  r,
                  .5,
                  .5,
                  .5,
                  [
                    op(const Color(0xFFFFE7A1), .9 * bgO),
                    op(const Color(0xFFFFE7A1), 0),
                  ],
                  const [0, 1],
                ),
            );
          }
          canvas.drawRect(
            const Rect.fromLTWH(-1.6, -1, 3.2, 3),
            fillP(const Color(0xFF3B3540)),
          );
          canvas.drawOval(
            ell(0, 5, 3, 4),
            fillP(on > .5 ? const Color(0xFFFFE7A1) : const Color(0xFFD9D4CB)),
          );
          canvas.restore();
        }
        canvas.drawPath(
          svgPath('M34 40V22M266 40V22'),
          strokeP(const Color(0xFF3B3540), 2.4, cap: StrokeCap.round),
        );
        // the table
        final sh = ell(150, 212, 140, 12);
        canvas.drawOval(
          sh,
          Paint()
            ..shader = bbRadial(
              sh,
              .5,
              .5,
              .5,
              const [Color(0x73000000), Color(0x00000000)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath(_cloth),
          Paint()
            ..shader = bbLinear(
              dBounds(_cloth),
              0,
              0,
              0,
              1,
              [cmix(p, .6, kWhite), cmix(p, .85, kWhite)],
              const [0, 1],
            ),
        );
        canvas.drawLine(
          const Offset(58, 112),
          const Offset(242, 112),
          strokeP(op(kWhite, .6), 1.2),
        );
        canvas.drawPath(
          svgPath(_skirt),
          Paint()
            ..shader = bbLinear(
              dBounds(_skirt),
              0,
              0,
              1,
              0,
              [
                cmix(p, .8, kBlack),
                p,
                cmix(p, .85, kWhite),
                p,
                cmix(p, .75, kBlack),
              ],
              const [0, .15, .5, .85, 1],
            ),
        );
        for (final x in const [46.0, 88.0, 130.0, 172.0, 214.0, 256.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x, 178)
              ..quadraticBezierTo(x + 2, 192, x, 204),
            strokeP(op(kBlack, .12), 2),
          );
        }
        canvas.drawLine(
          const Offset(18, 176),
          const Offset(282, 176),
          strokeP(op(kWhite, .45), 1.2),
        );
        canvas.drawRRect(
          rrect(70, 136, 160, 10, 2),
          fillP(op(const Color(0xFFF4EAD9), .75)),
        );
        // the plates and cutlery
        for (var i = 0; i < 6; i++) {
          final (x, y, s) = _seats[i];
          final k = sp(q, .14 + i * .04, .3 + i * .04);
          final o = math.min(1.0, k * 2);
          if (o <= 0) continue;
          canvas.save();
          canvas.translate(x, y);
          canvas.scale(s);
          layer(canvas, o, () {
            canvas.translate(0, fx(-14 * (1 - outC(k)), 1));
            _plate(canvas);
          });
          canvas.restore();
        }
        // the glasses
        for (var i = 0; i < 6; i++) {
          final (x, y, s) = _seats[i];
          final k = sp(q, .44 + i * .03, .56 + i * .03);
          final o = math.min(1.0, k * 2);
          if (o <= 0) continue;
          canvas.save();
          canvas.translate(x + 14 * s, y - 8 * s);
          canvas.scale(s);
          layer(canvas, o, () {
            canvas.translate(0, fx(-10 * (1 - outC(k)), 1));
            canvas.scale(fx(.6 + .4 * back(k), 3));
            _glass(canvas, p);
          });
          canvas.restore();
        }
        // the centrepiece: candles and flowers
        final m = sp(q, .66, .85);
        final midO = math.min(1.0, m * 2);
        if (midO > 0) {
          canvas.save();
          canvas.translate(0, jolt);
          layer(canvas, midO, () {
            void candle(double x, int i) {
              canvas.save();
              canvas.translate(x, 146);
              canvas.scale(1.3);
              _candle(
                canvas,
                lit,
                still ? 1 : 1 + math.sin(t * 13 + i * 2) * .08,
              );
              canvas.restore();
            }

            candle(116, 0);
            canvas.save();
            canvas.translate(150, 148);
            canvas.scale(1.45);
            canvas.scale(fx(.4 + .6 * back(m), 3));
            _flowers(canvas, p);
            canvas.restore();
            candle(184, 1);
          });
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 12, 'All set', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(canvas, 150, 12, bad, c, e: runOf(f.err, errorMs, 260));
    }
  }
}
