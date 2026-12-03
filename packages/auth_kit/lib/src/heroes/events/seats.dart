import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events.js `events-seats`: the plan of a little theatre seen from above, a fan of
/// seats facing a stage edged in the brand's velvet. The rows light up front to back as the form
/// fills; sending, the house dims and only your seat glows gold; you're in: a beam finds it, it
/// rises, a pin drops on it and a "Seat D7" tag pops. An error turns your seat red; offline the
/// house goes grey.
class EventsSeatsHero extends AuVectorHero {
  const EventsSeatsHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The seats' shake (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const double cx = 150, cy = -6;
  static const int meRow = 3;
  static const gold = Color(0xFFE8B54C);
  static const off0 = Color(0xFFCBC2BD), off1 = Color(0xFFB2A8A3);

  // the seats: (i, k, n, a, x, y) — x, y and the angle as the JS prints them
  static final List<(int, int, int, double, double, double)> _seats = [
    for (var i = 0; i < 5; i++)
      for (var k = 0; k < 6 + 2 * i; k++)
        () {
          final r = 82.0 + i * 26,
              n = 6 + 2 * i,
              step = 19 / r,
              aisle = 6.5 / r;
          final j = k - (n - 1) / 2, a = j * step + j.sign * aisle;
          return (
            i,
            k,
            n,
            a,
            fx(cx + r * math.sin(a), 2),
            fx(cy + r * math.cos(a), 2),
          );
        }(),
  ];
  static final _me = _seats.firstWhere(
    (s) => s.$1 == meRow && s.$2 == (6 + 2 * meRow) ~/ 2,
  );

  static String _sector(double r0, double r1, double h) {
    String p(double r, double a) =>
        '${(cx + r * math.sin(a)).toStringAsFixed(1)} ${(cy + r * math.cos(a)).toStringAsFixed(1)}';
    return 'M${p(r0, -h)}A$r0 $r0 0 0 0 ${p(r0, h)}L${p(r1, h)}A$r1 $r1 0 0 1 ${p(r1, -h)}Z';
  }

  static final String _shadow = _sector(64, 200, .84),
      _floor = _sector(60, 198, .84),
      _velvet = _sector(22, 32, .98),
      _wood = _sector(32, 54, .92),
      _lip = _sector(52.5, 54, .92);
  static final String _beam = () {
    final (_, _, _, _, x, y) = _me;
    return 'M${cx - 10} 44L${cx + 10} 44L${(x + 13).toStringAsFixed(1)} ${(y + 4).toStringAsFixed(1)}'
        'L${(x - 13).toStringAsFixed(1)} ${(y + 4).toStringAsFixed(1)}Z';
  }();

  static void _seat(Canvas canvas, Color c1, Color c2, double hi) {
    canvas.drawRRect(rrect(-7.5, -6, 15, 11, 3.2), fillP(c1));
    canvas.drawRRect(rrect(-8, 3.4, 16, 5, 2.4), fillP(c2));
    if (hi > 0) {
      canvas.drawLine(
        const Offset(-4.6, -4),
        const Offset(4.6, -4),
        strokeP(op(kWhite, hi), 1.2, cap: StrokeCap.round),
      );
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        hush = sp(q, .86, .92) * (1 - done);
    final (_, _, _, meA, meX, meY) = _me;
    // the seats' shake: translateX 0 → −6 → 5 → −2 → 0 over 420 ms
    final shake = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 420),
            const [0, .25, .5, .75, 1],
            const [
              [0],
              [-6],
              [5],
              [-2],
              [0],
            ],
          )[0]
        : 0.0;

    filtered(canvas, sat: off ? .1 : null, bright: off ? .95 : 1, () {
      // the house's shadow, floor and outline
      canvas.save();
      canvas.translate(0, 6);
      canvas.drawPath(
        svgPath(_shadow),
        fillP(op(kBlack, .14))..maskFilter = blurM(4),
      );
      canvas.restore();
      canvas.drawPath(
        svgPath(_floor),
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(cx, cy),
            200,
            const [Color(0xFFECE5E1), Color(0xFFD3C8C2)],
            const [.25, 1],
          ),
      );
      canvas.drawPath(
        svgPath(_floor),
        strokeP(op(const Color(0xFF5A4A44), .22), 1.2),
      );
      canvas.drawLine(
        const Offset(cx, 58),
        const Offset(cx, cy + 198),
        strokeP(const Color(0xFFD2C8C2), 9),
      );
      // the aisle lights
      for (var i = 0; i < 5; i++) {
        final on = !off && bad == null && q >= .2 + i * .11;
        final o = Offset(cx, fx(cy + 82 + i * 26 + 13, 1));
        layer(canvas, 1 - .5 * hush, () {
          void dot() => canvas.drawCircle(
            o,
            1.9,
            fillP(on ? const Color(0xFFF0B13C) : const Color(0xFFB9AEA8)),
          );
          if (on) {
            dropShadow(canvas, dot, color: const Color(0xFFF0B13C), r: 2.5);
          } else {
            dot();
          }
        });
      }
      // the stage: velvet edge, boards, lip, its glow
      final vp = svgPath(_velvet), wp = svgPath(_wood);
      final pd = cmix(c.primary, .55, kBlack);
      canvas.drawPath(
        vp,
        Paint()
          ..shader = bbLinear(
            dBounds(_velvet),
            0,
            0,
            1,
            0,
            [pd, c.primary, pd],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(
        wp,
        Paint()
          ..shader = bbLinear(
            dBounds(_wood),
            0,
            0,
            0,
            1,
            const [Color(0xFFB88250), Color(0xFF7C5230)],
            const [0, 1],
          ),
      );
      canvas.drawPath(svgPath(_lip), fillP(op(const Color(0xFFFFE2B8), .6)));
      final sgO = off ? .1 : .35 + .4 * sp(q, .2, .85) + .25 * done;
      final sgR = ell(cx, 38, 34, 10);
      canvas.drawOval(
        sgR,
        Paint()
          ..shader = bbRadial(
            sgR,
            .5,
            .5,
            .5,
            [
              op(const Color(0xFFFFE7B0), .8 * sgO),
              op(const Color(0xFFFFE7B0), 0),
            ],
            const [0, 1],
          ),
      );
      // the beam that finds your seat
      final beamO = bad != null ? 0.0 : done;
      if (beamO > 0) {
        layer(canvas, beamO, () {
          canvas.drawPath(
            svgPath(_beam),
            Paint()
              ..shader = ui.Gradient.linear(
                const Offset(cx, 40),
                Offset(meX, meY),
                const [Color(0xBFFFCF6E), Color(0x33FFCF6E)],
              ),
          );
        });
      }
      // the seats
      canvas.save();
      canvas.translate(shake, 0);
      for (final (i, k, n, a, x, y) in _seats) {
        if (i == meRow && k == n ~/ 2) continue;
        final at = .2 + i * .11 + (k / n) * .05;
        final on = off ? 0.0 : sp(q, at, at + .04);
        final lit = on > .5 && bad == null;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(-fx(a * 180 / math.pi, 2) * math.pi / 180);
        layer(canvas, lit ? 1 - .5 * hush : 1, () {
          if (lit) {
            _seat(canvas, c.primary, cmix(c.primary, .58, kBlack), .35);
          } else {
            _seat(canvas, off0, off1, 0);
          }
        });
        canvas.restore();
      }
      // your seat: lit with its row, then gold while it sends; it rises when you are in
      final myOn = !off && q >= .2 + meRow * .11 + .05;
      final glowing = bad == null && (hush > 0 || done > 0);
      final pulse = still ? 1.0 : .75 + .25 * math.sin(t * 6);
      final (Color, Color, double) look = bad != null && !off
          ? (c.error, cmix(c.error, .6, kBlack), .4)
          : glowing
          ? (gold, const Color(0xFFA27420), .6)
          : myOn
          ? (c.primary, cmix(c.primary, .58, kBlack), .35)
          : (off0, off1, 0);
      canvas.save();
      canvas.translate(meX, meY);
      canvas.rotate(-fx(meA * 180 / math.pi, 2) * math.pi / 180);
      final rise = fx(1 + .45 * back(done), 3);
      canvas.scale(rise);
      void mine() => _seat(canvas, look.$1, look.$2, look.$3);
      if (glowing) {
        dropShadow(
          canvas,
          mine,
          color: gold,
          r: fx(4 * (done > 0 ? 1 : pulse), 1),
        );
      } else if (bad != null && !off) {
        dropShadow(canvas, mine, color: c.error, r: 3);
      } else {
        mine();
      }
      canvas.restore();
      canvas.restore();
      // the pin
      final pinO = bad != null ? 0.0 : sp(done, .35, .7);
      if (pinO > 0) {
        canvas.save();
        canvas.translate(meX, fx(meY - 2, 2));
        layer(canvas, pinO, () {
          canvas.drawOval(ell(0, 1, 5, 2), fillP(op(kBlack, .35)));
          canvas.translate(0, fx(-26 * (1 - back(sp(done, .35, 1))), 2));
          final pp = svgPath(
            'M0 0c-2-6-9-10-9-17a9 9 0 0 1 18 0c0 7-7 11-9 17z',
          );
          canvas.drawPath(pp, fillP(c.primary));
          canvas.drawPath(pp, strokeP(kWhite, 2));
          canvas.drawCircle(const Offset(0, -17), 3.4, fillP(kWhite));
        });
        canvas.restore();
      }
      // the tags (round 1: the tag's opacity is done itself)
      final d = bad != null ? 0.0 : done;
      popPill(
        canvas,
        cx,
        8,
        'Seat ${'ABCDE'[meRow]}${(6 + 2 * meRow) ~/ 2 + 1}',
        c.ok,
        d,
        opacity: d,
      );
      if (bad != null) {
        errPill(canvas, cx, 8, bad, c, e: runOf(f.err, errorMs, 260));
      }
    });
  }
}
