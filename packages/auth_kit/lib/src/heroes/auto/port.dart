import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto.js `auto-port`: a close-up of the car's flank in the brand colour. Typing
/// the number swings the port door open and the plug comes in and seats; the code fills the light
/// ring around the socket segment by segment. You're in: the ring turns green, the bolt lights
/// and a "Charging" tag pops. An error turns the ring red and the plug jolts back; offline the
/// ring goes dark and the car greys.
class AutoPortHero extends AuVectorHero {
  const AutoPortHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The plug's and the car's jolts (380 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 380;

  static const double px = 200, py = 128;
  static const int n = 12;

  static const _body =
      'M6 112C10 96 30 84 62 78L104 72C126 50 160 36 204 34C236 33 258 44 272 66L286 92C292 102 294 114 293 128L291 162C290 178 280 188 264 188H128A54 54 0 0 0 20 188H8C5 170 4 140 6 112Z';
  static const _glass =
      'M116 78C136 57 164 47 200 46C226 45 244 53 256 69L263 80Z';
  static const _sheen = 'M40 84C90 76 150 74 250 76';
  static const _cable = 'M234 174C270 198 290 208 340 278';
  static const _plugBody =
      'M204 136l30 34c4 5 2 11-4 13l-6 2c-5 1-9-1-12-5l-22-30z';

  static final List<String> _leds = [
    for (var i = 0; i < n; i++)
      () {
        const r = 27.0;
        final a0 = -90 + i * 30 + 3.0, a1 = a0 + 24;
        String p(double a) =>
            '${(px + r * math.cos(a * math.pi / 180)).toStringAsFixed(2)} ${(py + r * math.sin(a * math.pi / 180)).toStringAsFixed(2)}';
        return 'M${p(a0)}A27 27 0 0 1 ${p(a1)}';
      }(),
  ];

  static const _pins = [
    [-7.0, -8.0, 3.0],
    [0.0, -10.0, 3.0],
    [7.0, -8.0, 3.0],
    [-8.0, 0.0, 2.6],
    [8.0, 0.0, 2.6],
    [-5.0, 9.0, 4.4],
    [5.0, 9.0, 4.4],
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final done = sp(q, .93, 1), off = bad == 'offline';
    final p = c.primary;
    final bd = [cmix(p, .72, kWhite), p, cmix(p, .58, kBlack)];
    const bdStops = [0.0, .45, 1.0];
    final pl = [
      const Color(0xFF5A616C),
      const Color(0xFF2B2F36),
      const Color(0xFF16181C),
    ];
    const plStops = [0.0, .5, 1.0];
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final e = runOf(f.err, errorMs, 380);
    final carX = jolting
        ? waapi(
            e,
            const [0, .3, .65, 1],
            const [
              [0],
              [-3],
              [2],
              [0],
            ],
          )[0]
        : 0.0;
    final plugJ = jolting
        ? waapi(
            e,
            const [0, .35, 1],
            const [
              [0, 0],
              [12, 7],
              [0, 0],
            ],
          )
        : const [0.0, 0.0];

    filtered(canvas, sat: off ? .12 : null, bright: off ? .92 : 1, () {
      clipped(canvas, filterRegion(ell(150, 214, 132, 9), .4), () {
        canvas.drawOval(
          ell(150, 214, 132, 9),
          fillP(op(kBlack, .16))..maskFilter = blurM(3),
        );
      });
      // the car
      canvas.save();
      canvas.translate(carX, 0);
      final body = svgPath(_body);
      canvas.drawPath(
        body,
        Paint()..shader = bbLinear(dBounds(_body), 0, 0, .5, 1, bd, bdStops),
      );
      canvas.drawPath(
        svgPath(_glass),
        Paint()
          ..shader = bbLinear(
            dBounds(_glass),
            0,
            0,
            .3,
            1,
            const [Color(0xFF3B5266), Color(0xFF16212B), Color(0xFF0C1218)],
            const [0, .6, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M128 74C146 60 168 53 190 51'),
        strokeP(op(const Color(0xFFCFE3F3), .45), 3, cap: StrokeCap.round),
      );
      canvas.drawLine(
        const Offset(206, 46),
        const Offset(212, 80),
        strokeP(kBlack, 8)
          ..shader = bbLinear(
            const Rect.fromLTRB(206, 46, 212, 80),
            0,
            0,
            .5,
            1,
            bd,
            bdStops,
          ),
      );
      canvas.save();
      canvas.clipPath(body);
      canvas.drawPath(
        svgPath('M-10 98C60 86 180 82 300 88'),
        strokeP(op(kBlack, .16), 2),
      );
      canvas.drawPath(
        svgPath('M-10 101C60 89 180 85 300 91'),
        strokeP(op(kWhite, .3), 1.4),
      );
      canvas.drawPath(
        svgPath(_sheen),
        strokeP(kBlack, 5, cap: StrokeCap.round)
          ..shader = bbLinear(
            dBounds(_sheen),
            0,
            0,
            1,
            0,
            const [Color(0x00FFFFFF), Color(0x8CFFFFFF), Color(0x00FFFFFF)],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M-10 172C80 168 200 168 310 170V240H-10z'),
        fillP(op(kBlack, .16)),
      );
      canvas.drawPath(
        svgPath(
          'M282 86C290 96 294 108 294 122L287 124C284 110 280 99 273 90Z',
        ),
        fillP(const Color(0xFFB81C30)),
      );
      canvas.drawPath(
        svgPath('M281 92C286 100 288 108 289 116'),
        strokeP(const Color(0xFFFF8A8A), 1.6, cap: StrokeCap.round),
      );
      canvas.restore();
      canvas.drawPath(
        svgPath('M20 188a54 54 0 0 1 108 0'),
        strokeP(cmix(p, .45, kBlack), 4),
      );
      // the wheel
      canvas.save();
      canvas.translate(74, 196);
      canvas.drawCircle(
        Offset.zero,
        44,
        Paint()
          ..shader = bbRadial(
            Rect.fromCircle(center: Offset.zero, radius: 44),
            .5,
            .5,
            .5,
            const [Color(0xFF2A2D33), Color(0xFF14161A), Color(0xFF0C0D10)],
            const [.62, .9, 1],
          ),
      );
      canvas.drawCircle(
        Offset.zero,
        30,
        Paint()
          ..shader = bbRadial(
            Rect.fromCircle(center: Offset.zero, radius: 30),
            .38,
            .32,
            .75,
            const [Color(0xFFF4F6F8), Color(0xFFA6AEB8), Color(0xFF5C636D)],
            const [0, .55, 1],
          ),
      );
      for (var i = 0; i < 5; i++) {
        canvas.save();
        canvas.rotate(i * 72 * math.pi / 180);
        canvas.drawPath(
          svgPath('M0 0L-6 -26h12z'),
          fillP(const Color(0xFF7D8591)),
        );
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, 27, strokeP(op(kWhite, .35), 1.2));
      canvas.drawCircle(Offset.zero, 7, fillP(const Color(0xFF3B4048)));
      canvas.drawCircle(Offset.zero, 3, fillP(p));
      canvas.restore();
      // the port
      canvas.save();
      scaleAbout(canvas, .84, .84, px, py);
      final recess = rrect(px - 36, py - 36, 72, 72, 16);
      canvas.drawRRect(
        recess,
        Paint()
          ..shader = bbRadial(
            recess.outerRect,
            .4,
            .35,
            .8,
            const [Color(0xFF3A3F48), Color(0xFF121418)],
            const [0, 1],
          ),
      );
      canvas.drawRRect(recess, strokeP(op(kBlack, .3), 1.4));
      canvas.drawLine(
        const Offset(px - 30, py + 37),
        const Offset(px + 30, py + 37),
        strokeP(op(kWhite, .3), 1.2, cap: StrokeCap.round),
      );
      canvas.drawCircle(
        const Offset(px, py),
        31,
        fillP(const Color(0xFF0D0F12)),
      );
      // the light ring fills with the code; sending, it breathes; you're in, it turns green
      final nn = sp(q, .48, .86) * n;
      final breath = !still && q > .86 && q < .95
          ? .55 + .45 * math.sin(t * 6)
          : 1.0;
      const ledOff = Color(0xFF2C3138);
      for (var i = 0; i < n; i++) {
        final on = off
            ? 0.0
            : bad != null
            ? 1.0
            : math.max(math.min(1.0, nn - i), done);
        final col = bad != null
            ? c.error
            : done > .4
            ? c.ok
            : on > 0
            ? c.hl
            : ledOff;
        final stroke = on > .02 ? col : ledOff;
        final o = on > .02
            ? (.35 + .65 * on) * (bad != null ? 1 : breath)
            : 1.0;
        void draw() => canvas.drawPath(
          svgPath(_leds[i]),
          strokeP(stroke, 4.2, cap: StrokeCap.round),
        );
        layer(canvas, o, () {
          if (on > .5 && !off) {
            dropShadow(canvas, draw, color: col, r: 2.5);
          } else {
            draw();
          }
        });
      }
      canvas.drawCircle(
        const Offset(px, py),
        20,
        Paint()
          ..shader = bbRadial(
            Rect.fromCircle(center: const Offset(px, py), radius: 20),
            .4,
            .35,
            .7,
            const [Color(0xFF4A505A), Color(0xFF22262C)],
            const [0, 1],
          ),
      );
      for (final pin in _pins) {
        final x = pin[0], y = pin[1], r = pin[2];
        canvas.drawCircle(
          Offset(px + x, py + y),
          r,
          fillP(const Color(0xFF0B0C0F)),
        );
        canvas.drawCircle(
          Offset(px + x + .5, py + y + .7),
          r * .5,
          fillP(op(const Color(0xFF59606B), .6)),
        );
      }
      // the plug comes in with the number and seats with a small push at the end
      final k = sp(q, .12, .45),
          seat = sp(q, .4, .47),
          bk = bad != null && !off ? 1 : 0;
      final dx = (1 - io(k)) * 120 + 3 * math.sin(seat * math.pi) + bk * 7,
          dy = (1 - io(k)) * 70 + bk * 4;
      canvas.save();
      canvas.translate(
        jsRound(dx * 10) / 10 + plugJ[0],
        jsRound(dy * 10) / 10 + plugJ[1],
      );
      layer(canvas, sp(q, .1, .2), () {
        canvas.drawPath(
          svgPath(_cable),
          strokeP(const Color(0xFF1B1D22), 11, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M234 172C270 196 290 206 340 276'),
          strokeP(op(kWhite, .14), 2.4, cap: StrokeCap.round),
        );
        final pulseO = bad != null ? 0.0 : .9 * sp(q, .5, .6) * (1 - done * .4);
        if (pulseO > 0) {
          canvas.drawPath(
            dashUnit(svgPath(_cable), const [
              .08,
              .3,
            ], offset: still ? .2 : -(t * .6 % 1)),
            strokeP(op(p, pulseO), 3, cap: StrokeCap.round),
          );
        }
        canvas.drawPath(
          svgPath(_plugBody),
          Paint()
            ..shader = bbLinear(dBounds(_plugBody), 0, 0, 1, 1, pl, plStops),
        );
        canvas.save();
        rotateAbout(canvas, 48, px + 19, py + 27);
        canvas.drawRRect(rrect(px + 14, py + 24, 11, 6, 3), fillP(p));
        canvas.restore();
        canvas.drawCircle(
          const Offset(px, py),
          20,
          Paint()
            ..shader = bbLinear(
              Rect.fromCircle(center: const Offset(px, py), radius: 20),
              0,
              0,
              1,
              1,
              pl,
              plStops,
            ),
        );
        canvas.drawCircle(
          const Offset(px, py),
          20,
          strokeP(op(kWhite, .22), 1.2),
        );
        canvas.drawCircle(
          const Offset(px, py),
          13,
          fillP(const Color(0xFF202328)),
        );
        canvas.drawPath(
          svgPath('M201.5 120l-6 9.5h5l-1.5 6.5 6-9.5h-5z'),
          fillP(done > .4 && bad == null ? c.ok : const Color(0xFF5A616C)),
        );
        canvas.drawPath(
          svgPath('M187 119a16 16 0 0 1 14-7'),
          strokeP(op(kWhite, .45), 1.6, cap: StrokeCap.round),
        );
      });
      canvas.restore();
      // the door swings open on its left hinge as soon as you start
      final o = io(sp(q, .02, .16)), sx = fx(math.cos(o * math.pi * .82), 3);
      final outside = sx >= 0;
      canvas.save();
      canvas.translate(px - 36, 0);
      canvas.scale(sx, 1);
      canvas.translate(-(px - 36), 0);
      final door = rrect(px - 36, py - 36, 72, 72, 16);
      canvas.drawRRect(
        door,
        outside
            ? (Paint()
                ..shader = bbLinear(door.outerRect, 0, 0, .5, 1, bd, bdStops))
            : fillP(cmix(p, .5, kBlack)),
      );
      if (outside) {
        canvas.drawRRect(door, strokeP(cmix(p, .55, kBlack), 1.4));
        canvas.drawLine(
          const Offset(px - 26, py - 33),
          const Offset(px + 26, py - 33),
          strokeP(op(kWhite, .4), 1.6, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M202 116l-8 13h7l-2 11 8-14h-7z'),
          strokeP(cmix(p, .35, kWhite), 2, join: StrokeJoin.round),
        );
      }
      canvas.restore();
      canvas.restore(); // the port
      canvas.restore(); // the car
      final glowO = bad != null ? 0.0 : .35 * done;
      if (glowO > 0) {
        canvas.drawCircle(
          const Offset(px, py),
          38,
          fillP(op(c.ok, glowO))..maskFilter = blurM(6),
        );
      }
      if (bad == null && done > 0) {
        final b = back(done);
        pillAt(
          canvas,
          px - 20,
          14,
          'Charging',
          c.ok,
          check: true,
          o: done,
          dy: (1 - b) * 8,
          s: .8 + .2 * b,
        );
      }
      if (bad != null) {
        errPill(
          canvas,
          px - 20,
          14,
          bad,
          c,
          e: f.errKind == null ? 1 : runOf(f.err, errorMs, 260),
        );
      }
    });
  }
}
