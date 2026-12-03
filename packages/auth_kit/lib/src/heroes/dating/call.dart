import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating-2.js `dating-call`: two phones on a video call, leaning towards each other.
/// Your side is clear, theirs a soft blur with dots; filling the form their signal climbs and the
/// picture sharpens; sending, a ring pulses between them. You're in: the phones touch, a heart
/// sparks and a "Connected" tag lights. An error drops the signal and blurs them again; offline
/// both screens go dark.
class DatingCallHero extends AuVectorHero {
  const DatingCallHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// Their phone's jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  void _phone(
    Canvas canvas, {
    required List<Color> bg,
    required int k,
    required Color shirt,
    required bool blur,
    required double bl,
    required double dotsO,
    required List<double> dotsY,
    required List<double> barsO,
  }) {
    final body = rrect(-46, -86, 92, 172, 16);
    canvas.drawRRect(body, fillP(const Color(0xFF15161B)));
    canvas.drawRRect(body, strokeP(const Color(0xFF5B5E68), 1.6));
    final scr = rrect(-41, -81, 82, 162, 12);
    canvas.save();
    canvas.clipRRect(scr);
    canvas.drawRect(
      scr.outerRect,
      Paint()..shader = bbLinear(scr.outerRect, 0, 0, 1, 1, bg, const [0, 1]),
    );
    canvas.drawCircle(const Offset(-22, -56), 12, fillP(op(kWhite, .18)));
    canvas.drawCircle(const Offset(26, -40), 8, fillP(op(kWhite, .14)));
    canvas.drawCircle(
      const Offset(20, -70),
      5,
      fillP(op(const Color(0xFFFFE3A3), .35)),
    );
    canvas.save();
    canvas.translate(0, 22);
    if (blur && bl > 0) {
      blurred(canvas, bl, () => drawPerson(canvas, k, shirt, .9));
    } else {
      drawPerson(canvas, k, shirt, .9);
    }
    canvas.restore();
    const fade = Rect.fromLTWH(-41, 52, 82, 29);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = svgLinearY(fade, const [
          Color(0x00000000),
          Color(0x73000000),
        ]),
    );
    canvas.save();
    canvas.translate(0, 66);
    canvas.drawCircle(const Offset(-16, 0), 8, fillP(const Color(0xFFFF4D5E)));
    canvas.save();
    rotateAbout(canvas, -30, -16, 0);
    canvas.drawLine(
      const Offset(-20, 0),
      const Offset(-12, 0),
      strokeP(kWhite, 2, cap: StrokeCap.round),
    );
    canvas.restore();
    canvas.drawCircle(const Offset(16, 0), 8, fillP(op(kWhite, .25)));
    canvas.drawCircle(const Offset(16, 0), 3, fillP(kWhite));
    canvas.restore();
    if (blur) {
      if (dotsO > 0) {
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(
            Offset(-10.0 + i * 10, -4 + dotsY[i]),
            3,
            fillP(op(kWhite, dotsO)),
          );
        }
      }
      canvas.save();
      canvas.translate(24, -70);
      for (var i = 0; i < 4; i++) {
        canvas.drawRRect(
          rrect(i * 4.0, -3 - i * 2.4, 2.6, 3 + i * 2.4, 1),
          fillP(op(kWhite, barsO[i])),
        );
      }
      canvas.restore();
    } else {
      canvas.drawRRect(rrect(-36, -76, 20, 28, 4), fillP(op(kBlack, .25)));
    }
    canvas.restore();
    canvas.drawRRect(
      rrect(-12, -80, 24, 5, 2.5),
      fillP(const Color(0xFF15161B)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-40, -60)
        ..quadraticBezierTo(-40, -78, -24, -80),
      strokeP(op(kWhite, .25), 2, cap: StrokeCap.round),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final pp = brandPaint(c);
    final done = sp(q, .93, 1),
        fail = bad != null && bad != 'offline',
        off = bad == 'offline';
    final clear = fail || off
        ? 0.0
        : sp(q, .12, .86) * .75 + .25 * sp(q, .86, 1);
    final bl = fx(7 * (1 - clear), 1);
    final dotsO = 1 - sp(clear, .5, .9);
    final dotsY = [
      for (var i = 0; i < 3; i++)
        fx(still ? 0 : -3 * math.max(0.0, math.sin(t * 6 - i)), 1),
    ];
    final nb = jsRound(4 * sp(q, .1, .85));
    final barsO = [
      for (var i = 0; i < 4; i++)
        fail || off
            ? .25
            : i < nb
            ? 1.0
            : .3,
    ];
    final lean = 2 + 6 * sp(q, .2, .85), touch = fail ? 0.0 : io(done);
    final ring = fail ? 0.0 : sp(q, .85, .9) * (1 - done);
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final bJ = jolting
        ? waapi(
            runOf(f.err, errorMs, 340),
            const [0, .3, .65, 1],
            const [
              [0],
              [5],
              [-3],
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
        final sh = ell(150, 208, 130, 11);
        canvas.drawOval(sh, softEll(sh, kBlack, .5));
        final glowO = fail ? 0.0 : done;
        if (glowO > 0) {
          final g = ell(150, 110, 60, 60);
          canvas.drawOval(g, softEll(g, c.hl, .7, glowO));
        }
        if (ring > 0) {
          for (var i = 0; i < 2; i++) {
            final ph = still ? .5 : ((t * .9 + i * .5) % 1);
            canvas.drawCircle(
              const Offset(150, 104),
              8 + 26 * ph,
              strokeP(op(c.hl, ring * (1 - ph)), 2),
            );
          }
        }
        for (var i = 0; i < 2; i++) {
          canvas.save();
          if (i == 1) canvas.translate(bJ, 0);
          canvas.translate(
            fx(i == 0 ? 84 + 12 * touch : 216 - 12 * touch, 1),
            112,
          );
          rotateAbout(
            canvas,
            fx(i == 0 ? lean + 4 * touch : -lean - 4 * touch, 1),
            0,
            86,
          );
          filtered(canvas, bright: off ? .5 : 1, () {
            if (i == 0) {
              _phone(
                canvas,
                bg: const [Color(0xFFF6C79A), Color(0xFFC77B5A)],
                k: 0,
                shirt: const Color(0xFF3A6EA5),
                blur: false,
                bl: 0,
                dotsO: 0,
                dotsY: const [0, 0, 0],
                barsO: const [0, 0, 0, 0],
              );
            } else {
              _phone(
                canvas,
                bg: [
                  cmix(pp, .45, const Color(0xFFB8D4FF)),
                  cmix(pp, .6, const Color(0xFF2B2050)),
                ],
                k: 3,
                shirt: cmix(pp, .7, kBlack),
                blur: true,
                bl: bl,
                dotsO: dotsO,
                dotsY: dotsY,
                barsO: barsO,
              );
            }
          });
          canvas.restore();
        }
        // the heart sparks where the phones touch
        final hO = fail ? 0.0 : math.min(1.0, done * 2);
        if (hO > 0) {
          final beat = still
              ? 1.0
              : 1 + .06 * math.max(0.0, math.sin(t * 5)) * done;
          canvas.save();
          canvas.translate(150, fx(100 - 14 * outC(done), 1));
          canvas.scale(fx((.4 + .6 * back(done)) * beat, 3));
          layer(canvas, hO, () {
            final hp = heartPath(1.5);
            canvas.drawPath(hp, fillP(const Color(0xFFFF4D6D)));
            canvas.drawPath(hp, strokeP(kWhite, 1.4));
          });
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 6, 'Connected', c.ok, bad != null ? 0 : done);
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

/// A vertical objectBoundingBox `<linearGradient x2="0" y2="1">` over [r].
Shader svgLinearY(Rect r, List<Color> colors) =>
    bbLinear(r, 0, 0, 0, 1, colors, const [0, 1]);
