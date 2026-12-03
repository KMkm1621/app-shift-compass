import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events-2.js `events-rope`: the venue's front doors under a marquee of bulbs, a
/// velvet rope in the brand colour between two brass posts. The marquee lights up bulb by bulb as
/// the number goes in; sending, light shows between the doors; the code warms it. You're in: the
/// rope is unhooked and swings aside, the doors open on warm light and an "Admit one" tag lights.
/// An error kills the marquee and the rope stays shut; offline the door goes grey.
class EventsRopeHero extends AuVectorHero {
  const EventsRopeHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The rope's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static final List<(double, double)> _b = [
    for (var i = 0; i < 13; i++) (fx(70 + i * 13.33, 1), 26),
    for (var i = 1; i < 3; i++) (233.3, 26.0 + i * 13),
    for (var i = 12; i >= 0; i--) (fx(70 + i * 13.33, 1), 65),
    for (var i = 2; i > 0; i--) (70, 26.0 + i * 13),
  ];

  static const _brass = [
    Color(0xFF8A6420),
    Color(0xFFF6D98A),
    Color(0xFF7A5418),
  ];
  static const _brassV = [
    Color(0xFF8A6420),
    Color(0xFFFFE9A8),
    Color(0xFF7A5418),
  ];

  static Paint _brassVP(Rect r) =>
      Paint()..shader = bbLinear(r, 0, 0, 1, 0, _brassV, const [0, .45, 1]);

  static void _post(Canvas canvas, double x) {
    canvas.save();
    canvas.translate(x, 0);
    canvas.drawOval(ell(0, 206, 15, 4.6), fillP(op(kBlack, .25)));
    final base = ell(0, 203, 13, 4.4);
    canvas.drawOval(
      base,
      Paint()..shader = bbLinear(base, 0, 0, 1, 0, _brass, const [0, .4, 1]),
    );
    const pole = Rect.fromLTWH(-2.6, 142, 5.2, 61);
    canvas.drawRect(pole, _brassVP(pole));
    final ball = Rect.fromCircle(center: const Offset(0, 138), radius: 6.6);
    canvas.drawCircle(
      const Offset(0, 138),
      6.6,
      Paint()
        ..shader = bbRadial(
          ball,
          .35,
          .3,
          .8,
          const [Color(0xFFFFF6D6), Color(0xFFE0B752), Color(0xFF7A5418)],
          const [0, .5, 1],
        ),
    );
    const cap = Rect.fromLTWH(-4, 143, 8, 4);
    canvas.drawRRect(rrect(-4, 143, 8, 4, 1.5), _brassVP(cap));
    canvas.restore();
  }

  static void _door(Canvas canvas, double x, double knob, Paint door) {
    canvas.drawRect(Rect.fromLTWH(x, 72, 60, 132), door);
    final line = strokeP(op(kWhite, .12), 2);
    canvas.drawRRect(rrect(x + 10, 84, 40, 50, 3), line);
    canvas.drawRRect(rrect(x + 10, 144, 40, 50, 3), line);
    final k = Rect.fromLTWH(knob, 128, 4, 22);
    canvas.drawRRect(rrect(knob, 128, 4, 22, 2), _brassVP(k));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        fail = bad != null && !off;
    final n = _b.length;
    final jolt = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 360),
            const [0, .3, .7, 1],
            const [
              [0],
              [-6],
              [2],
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
        final sh = ell(150, 210, 140, 10);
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
        const frame = Rect.fromLTWH(80, 64, 140, 140);
        canvas.drawRRect(
          rrect(80, 64, 140, 140, 2),
          Paint()
            ..shader = bbLinear(
              frame,
              0,
              0,
              1,
              0,
              const [Color(0xFF2B2530), Color(0xFF4A4152), Color(0xFF231E27)],
              const [0, .5, 1],
            ),
        );
        const inside = Rect.fromLTWH(90, 72, 120, 132);
        canvas.drawRect(
          inside,
          Paint()
            ..shader = bbLinear(
              inside,
              0,
              0,
              0,
              1,
              const [Color(0xFFFFE3A3), Color(0xFFFFB35C)],
              const [0, 1],
            ),
        );
        // the doors: a line of light while it sends, warmer with the code, open when you are in
        final open = fail ? 0.0 : io(done);
        if (open > 0) {
          const spill = Rect.fromLTRB(38, 204, 262, 230);
          canvas.drawPath(
            svgPath('M90 204H210L262 230H38Z'),
            Paint()
              ..shader = bbLinear(
                spill,
                0,
                0,
                0,
                1,
                [
                  op(const Color(0xFFFFD27A), .7 * open),
                  op(const Color(0xFFFFD27A), 0),
                ],
                const [0, 1],
              ),
          );
        }
        for (final (x, at, knob, from) in const [
          (90.0, 90.0, 141.0, 90.0),
          (150.0, 210.0, 155.0, 150.0),
        ]) {
          final r = Rect.fromLTWH(from, 72, 60, 132);
          final door = Paint()
            ..shader = bbLinear(
              r,
              0,
              0,
              1,
              0,
              [
                cmix(p, .3, AuHex.color('#1d1620')),
                cmix(p, .45, AuHex.color('#2a2030')),
                cmix(p, .25, AuHex.color('#140f17')),
              ],
              const [0, .5, 1],
            );
          canvas.save();
          scaleAbout(canvas, fx(1 - .8 * open, 3), 1, at, 0);
          _door(canvas, x, knob, door);
          canvas.restore();
        }
        final glow = fail || off
            ? 0.0
            : sp(q, .45, .5) * .5 + .5 * sp(q, .5, .85);
        final crackO = glow * (1 - done);
        if (crackO > 0) {
          canvas.drawRect(
            Rect.fromLTWH(149 - glow, 72, 2 + 2 * glow, 132),
            fillP(op(const Color(0xFFFFE3A3), crackO)),
          );
        }
        // the marquee
        const mq = Rect.fromLTWH(62, 18, 176, 54);
        canvas.drawRRect(
          rrect(62, 18, 176, 54, 6),
          Paint()
            ..shader = bbLinear(
              mq,
              0,
              0,
              0,
              1,
              [cmix(p, .7, kBlack), cmix(p, .45, kBlack)],
              const [0, 1],
            ),
        );
        canvas.drawRRect(
          rrect(62, 18, 176, 54, 6),
          strokeP(op(kWhite, .18), 1),
        );
        canvas.drawRRect(
          rrect(80, 34, 140, 22, 3),
          fillP(const Color(0xFF120D15)),
        );
        canvas.save();
        canvas.translate(150, 45);
        canvas.drawPath(
          svgPath(
            'M0 -8l2.4 4.9 5.4.8-3.9 3.8.9 5.4L0 4.4l-4.8 2.5.9-5.4-3.9-3.8 5.4-.8z',
          ),
          fillP(const Color(0xFFFFD45E)),
        );
        canvas.restore();
        // the bulbs: lit one by one as the number goes in, then a chase once it is full
        final lit = fail || off ? 0.0 : sp(q, .02, .45) * n;
        final chase = still ? -1 : (t * 10).floor() % n;
        for (var i = 0; i < n; i++) {
          final (x, y) = _b[i];
          final on = i < lit;
          final blink = on && q > .45 && !still && ((i - chase + n) % n) < 3
              ? .5
              : 1.0;
          canvas.save();
          canvas.translate(x, y);
          final bgO = on ? .75 * blink + .25 * done : 0.0;
          if (bgO > 0) {
            canvas.drawCircle(
              Offset.zero,
              7,
              Paint()
                ..shader = bbRadial(
                  Rect.fromCircle(center: Offset.zero, radius: 7),
                  .5,
                  .5,
                  .5,
                  [
                    op(const Color(0xFFFFF1B8), .9 * bgO),
                    op(const Color(0xFFFFF1B8), 0),
                  ],
                  const [0, 1],
                ),
            );
          }
          canvas.drawCircle(
            Offset.zero,
            2.8,
            fillP(
              on
                  ? (blink < 1
                        ? const Color(0xFFFFFBE6)
                        : const Color(0xFFFFE08A))
                  : const Color(0xFF5B4F5F),
            ),
          );
          canvas.restore();
        }
        _post(canvas, 54);
        _post(canvas, 246);
        // the rope: hooked across the door, unhooked and hanging from the left post when you are in
        final k = fail ? 0.0 : io(sp(done, 0, .7));
        final sway = still
            ? 0.0
            : math.sin(t * 2.2) * 3 * k * (1 - sp(done, .7, 1) * .6);
        final ex = fx(246 + (64 - 246) * k + sway, 1),
            ey = fx(140 + (198 - 140) * k, 1);
        final qx = fx(150 + (58 - 150) * k, 1),
            qy = fx(186 + (176 - 186) * k, 1);
        final rope = Path()
          ..moveTo(54, 140)
          ..quadraticBezierTo(qx, qy, ex, ey);
        final rb = tightBounds(rope);
        canvas.save();
        canvas.translate(0, jolt);
        canvas.drawPath(
          rope,
          strokeP(kBlack, 6, cap: StrokeCap.round)
            ..shader = bbLinear(
              rb,
              0,
              0,
              0,
              1,
              [cmix(p, .7, kWhite), p, cmix(p, .55, kBlack)],
              const [0, .5, 1],
            ),
        );
        canvas.restore();
        canvas.drawPath(
          rope.shift(const Offset(0, -1.6)),
          strokeP(op(kWhite, .35), 1.4, cap: StrokeCap.round),
        );
        canvas.save();
        canvas.translate(ex, fx(ey + 3, 1));
        final hook = Rect.fromCircle(center: Offset.zero, radius: 4);
        canvas.drawCircle(
          Offset.zero,
          4,
          strokeP(kBlack, 2.4)
            ..shader = bbLinear(hook, 0, 0, 1, 0, _brassV, const [0, .45, 1]),
        );
        canvas.restore();
      },
    );
    popPill(canvas, 150, 8, 'Admit one', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(canvas, 150, 8, bad, c, e: runOf(f.err, errorMs, 260));
    }
  }
}
