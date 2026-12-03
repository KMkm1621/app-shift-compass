import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events-2.js `events-mainstage`: a festival stage on the hill at dusk, its round
/// backdrop in the brand colour, four lamps on the truss and the crowd's heads in front. The lamps
/// come on one by one as the form fills, their beams cross and more hands go up; sending, the rig
/// drops to one spot and the crowd waits; you're in: every beam fans out, confetti falls and a
/// "Gates open" tag lights. An error cuts the power; offline the field greys.
class EventsMainstageHero extends AuVectorHero {
  const EventsMainstageHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The beams' power cut (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const _lamps = [78.0, 120.0, 180.0, 222.0];
  static const _at = [.2, .425, .62, .85];

  static double _truss(double x) =>
      70 - 26 * math.sin(math.pi * (x - 50) / 200);

  static String _row(double y, double r, int step, int off) {
    final b = StringBuffer();
    for (var x = off; x <= 306; x += step) {
      final yy = y + ((x * 7) % 5);
      b.write(
        'M${x - r * 1.5} 240V${yy + r * 1.6}Q${x - r * 1.5} ${yy + r * .9} $x ${yy + r * .9}'
        'Q${x + r * 1.5} ${yy + r * .9} ${x + r * 1.5} ${yy + r * 1.6}V240Z',
      );
      b.write('M$x ${yy - r}a$r $r 0 1 0 .1 0Z');
    }
    return b.toString();
  }

  static final String _crowdBack = _row(184, 5.6, 13, 4),
      _crowdFront = _row(198, 7.4, 17, 0);
  static const _hill = 'M-10 230V196Q60 168 150 166Q240 168 310 196V230Z';
  static const _roof = 'M50 66Q150 30 250 66L250 74Q150 40 50 74Z';
  static const _deck = 'M56 180H244L250 192H50Z';
  static const _beam = 'M-3 0L-30 150L30 150L3 0Z';
  static const _beamBox = Rect.fromLTRB(-30, 0, 30, 150);

  static Rect _sq(double x, double y, double r) =>
      Rect.fromCircle(center: Offset(x, y), radius: r);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final col = [
      c.hl,
      const Color(0xFF7FD3FF),
      const Color(0xFFFFE27A),
      cmix(p, .6, kWhite),
    ];
    final done = sp(q, .93, 1),
        fail = bad != null,
        hush = sp(q, .86, .9) * (1 - done);
    final off = bad == 'offline';
    final beamsO = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 420),
            const [0, .2, .4, 1],
            const [
              [1],
              [.2],
              [.8],
              [0],
            ],
          )[0]
        : 1.0;

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        // the glow of the show
        final glowO = fail ? 0.0 : .3 * sp(q, .2, .85) + .7 * done;
        if (glowO > 0) {
          final g = ell(150, 110, 140, 90);
          canvas.drawOval(
            g,
            Paint()
              ..shader = bbRadial(
                g,
                .5,
                .5,
                .5,
                [op(c.hl, .5 * glowO), op(c.hl, 0)],
                const [0, 1],
              ),
          );
        }
        // the hill
        canvas.drawPath(
          svgPath(_hill),
          Paint()
            ..shader = bbLinear(
              dBounds(_hill),
              0,
              0,
              0,
              1,
              const [Color(0xFF6FAE5A), Color(0xFF3C7A39)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M-10 196Q60 168 150 166Q240 168 310 196'),
          strokeP(op(kWhite, .3), 1.4),
        );
        // the stage: towers, back wall, the sun backdrop
        canvas.drawRect(
          const Rect.fromLTWH(58, 62, 6, 118),
          fillP(const Color(0xFF2C2733)),
        );
        canvas.drawRect(
          const Rect.fromLTWH(236, 62, 6, 118),
          fillP(const Color(0xFF2C2733)),
        );
        canvas.drawPath(
          svgPath('M66 180V92H234V180Z'),
          fillP(const Color(0xFF1B1820)),
        );
        canvas.drawCircle(
          const Offset(150, 128),
          40,
          Paint()
            ..shader = bbRadial(
              _sq(150, 128, 40),
              .45,
              .4,
              .6,
              [cmix(p, .5, AuHex.color('#fff3c4')), p, cmix(p, .7, kBlack)],
              const [0, .65, 1],
            ),
        );
        final ringO = fail ? 0.0 : done;
        if (ringO > 0) {
          canvas.drawCircle(
            const Offset(150, 128),
            42 + 10 * outC(done),
            strokeP(op(p, .5 * ringO), 2),
          );
        }
        canvas.drawPath(
          svgPath('M112 136Q150 110 188 136'),
          strokeP(op(kWhite, .3), 2),
        );
        // the roof and its truss
        canvas.drawPath(
          svgPath(_roof),
          Paint()
            ..shader = bbLinear(
              dBounds(_roof),
              0,
              0,
              0,
              1,
              const [Color(0xFF3A3442), Color(0xFF1F1B26)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M50 74Q150 40 250 74'),
          strokeP(const Color(0xFF5A5266), 2),
        );
        for (var i = 0; i < 10; i++) {
          final x = 60.0 + i * 20, y = _truss(x);
          canvas.drawLine(
            Offset(x, fx(y, 1)),
            Offset(x + 10, fx(y - 3, 1)),
            strokeP(const Color(0xFF5A5266), 1.2),
          );
        }
        final on = <double>[];
        for (var i = 0; i < 4; i++) {
          on.add(
            fail ? 0 : sp(q, _at[i] - .1, _at[i]) * (1 - .8 * hush) + done * .2,
          );
          canvas.save();
          canvas.translate(_lamps[i], fx(_truss(_lamps[i]) + 4, 1));
          canvas.drawRRect(
            rrect(-6, -2, 12, 9, 2.4),
            fillP(const Color(0xFF2C2733)),
          );
          canvas.drawCircle(
            const Offset(0, 6),
            3.6,
            fillP(on[i] > .4 ? col[i] : const Color(0xFF4A4452)),
          );
          canvas.restore();
        }
        canvas.drawPath(
          svgPath(_deck),
          Paint()
            ..shader = bbLinear(
              dBounds(_deck),
              0,
              0,
              0,
              1,
              const [Color(0xFF2A2530), Color(0xFF121016)],
              const [0, 1],
            ),
        );
        // the beams
        layer(canvas, beamsO, () {
          for (var i = 0; i < 4; i++) {
            final o = math.min(1.0, on[i]);
            if (o <= 0) continue;
            final x = _lamps[i];
            final sw =
                (still ? 0 : math.sin(t * .9 + i * 1.7) * 10) * (1 - hush);
            final ang =
                const [16, 6, -6, -16][i] * (1 - done) +
                const [40, 14, -14, -40][i] * done +
                sw;
            canvas.save();
            canvas.translate(x, fx(_truss(x) + 10, 1));
            canvas.rotate(fx(ang, 1) * math.pi / 180);
            canvas.scale(1, fx(.85 + .2 * done, 3));
            canvas.drawPath(
              svgPath(_beam),
              Paint()
                ..shader = bbLinear(
                  _beamBox,
                  0,
                  0,
                  0,
                  1,
                  [op(col[i], .85 * o), op(col[i], .05 * o)],
                  const [0, 1],
                ),
            );
            canvas.restore();
          }
        });
        // the speakers
        for (final (x, d) in const [(40.0, -1.0), (260.0, 1.0)]) {
          canvas.save();
          canvas.translate(x, 150);
          canvas.drawRRect(
            rrect(d < 0 ? -14 : -12, 0, 26, 42, 3),
            fillP(const Color(0xFF25212B)),
          );
          canvas.drawCircle(Offset(d, 12), 7, fillP(const Color(0xFF15131A)));
          canvas.drawCircle(Offset(d, 12), 3, fillP(const Color(0xFF3A3442)));
          canvas.drawCircle(Offset(d, 30), 5, fillP(const Color(0xFF15131A)));
          canvas.restore();
        }
        // the flags
        final flags = [
          (30.0, 40.0, const Color(0xFFFFD45E)),
          (270.0, 44.0, c.hl),
        ];
        for (var i = 0; i < 2; i++) {
          final (x, y, fc) = flags[i];
          canvas.save();
          canvas.translate(x, y);
          canvas.drawLine(
            Offset.zero,
            const Offset(0, 146),
            strokeP(const Color(0xFF3B3540), 2),
          );
          final a = fx(3 + (still ? 0 : math.sin(t * 3 + i) * 2), 1),
              b = fx(9 + (still ? 0 : math.sin(t * 3 + i + 1) * 2), 1);
          canvas.drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(11, a, 22, 6)
              ..quadraticBezierTo(11, b, 0, 13)
              ..close(),
            fillP(fc),
          );
          canvas.restore();
        }
        // the crowd and its hands
        canvas.drawPath(svgPath(_crowdBack), fillP(const Color(0xFF2A2232)));
        canvas.drawPath(svgPath(_crowdFront), fillP(const Color(0xFF16111C)));
        final n = fail
            ? 0
            : jsRound(12 * (sp(q, .14, .85) * (1 - .6 * hush) + done));
        for (var i = 0; i < 12; i++) {
          if ((i * 5) % 12 >= n) continue;
          final x = 8 + i * 25.5 + (i % 3) * 2, l = i.isOdd ? -1 : 1;
          final w = still ? 0.0 : fx(math.sin(t * 3 + i) * 2, 1);
          canvas.drawLine(
            Offset(x + 7 * l, 204 + w),
            Offset(x + 11 * l, 178 + w),
            strokeP(const Color(0xFF16111C), 3.6, cap: StrokeCap.round),
          );
          canvas.drawCircle(
            Offset(x + 11 * l, 176 + w),
            2.8,
            fillP(const Color(0xFF16111C)),
          );
        }
        // the confetti
        final confO = fail ? 0.0 : math.min(1.0, done * 3);
        if (confO > 0) {
          final cc = [
            c.hl,
            const Color(0xFFFFD45E),
            const Color(0xFF7FD3FF),
            const Color(0xFFFF8FB1),
            kWhite,
            p,
          ];
          layer(canvas, confO, () {
            for (var i = 0; i < 26; i++) {
              final x = 20.0 + ((i * 47) % 260),
                  r = ((i * 53) % 180).toDouble();
              final fall =
                  done * 150 + (still ? 0 : (t * 30 + i * 13) % 40) * done;
              final y = fx(-10 + ((i * 29) % 60) + fall, 1);
              canvas.save();
              rotateAbout(canvas, r, x, 0);
              canvas.drawRRect(
                rrect(x, y, 3.0 + (i % 3), 5.0 + (i % 2) * 2, 1),
                fillP(cc[i % 6]),
              );
              canvas.restore();
            }
          });
        }
      },
    );
    // the tags (round 2's popPill)
    popPill(canvas, 150, 12, 'Gates open', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(canvas, 150, 12, bad, c, e: runOf(f.err, errorMs, 260));
    }
  }
}
