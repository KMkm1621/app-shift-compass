import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events-2.js `events-counter`: the host's chrome tally counter, its number wheels at
/// 0315, and a ticket stub beside it. The thumb button clicks down and the wheels roll on, one guest
/// per field; sending, a scan line runs over the ticket's code; you're in: the counter clicks to your
/// number, its window rings green and a "Checked in" tag lights. An error jams the wheels and marks
/// the ticket red; offline it greys.
class EventsCounterHero extends AuVectorHero {
  const EventsCounterHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The button's jolt (300 ms) is longer than the error pill's drop-in (260 ms).
  @override
  int get errorMs => 300;

  static const double cx = 168, cy = 122;
  static const _base = 315;
  static const _at = [.425, .62, .85, 1.0];
  static const _ticket =
      'M-36 -54H36V-10A6 6 0 0 0 36 2V54H-36V2A6 6 0 0 0 -36 -10Z';
  static const _hang = 'M-14 46Q-22 76 0 80Q22 76 14 46';

  /// The ticket's code: the JS's seeded 9 × 9 grid.
  static final Path _qr = () {
    final p = Path();
    var seed = 7;
    double r() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    for (var y = 0; y < 9; y++) {
      for (var x = 0; x < 9; x++) {
        final f = (x < 3 && y < 3) || (x > 5 && y < 3) || (x < 3 && y > 5);
        final fill = f
            ? (x % 2 == 0 || y % 2 == 0) &&
                  !(x == 1 && y == 1) &&
                  !(x == 7 && y == 1) &&
                  !(x == 1 && y == 7)
            : r() > .5;
        if (fill) p.addRect(Rect.fromLTWH(x * 3.4, y * 3.4, 3.4, 3.4));
      }
    }
    return p;
  }();

  static void _wheel(Canvas canvas, int i, double v) {
    canvas.save();
    canvas.translate(cx - 36 + i * 18, cy - 9);
    final win = rrect(0, 0, 16, 22, 2);
    canvas.drawRRect(win, fillP(const Color(0xFFFBFBFA)));
    canvas.save();
    canvas.clipRRect(win);
    canvas.translate(0, fx(-22 * v, 2));
    final lo = math.max(0, (v - 1).floor()), hi = math.min(10, (v + 2).ceil());
    for (var n = lo; n <= hi; n++) {
      svgText(
        canvas,
        '${n % 10}',
        8,
        17.0 + n * 22,
        size: 16,
        weight: 800,
        color: const Color(0xFF1D1E23),
        anchor: 'middle',
      );
    }
    canvas.restore();
    canvas.drawRRect(
      win,
      Paint()
        ..shader = bbLinear(
          const Rect.fromLTWH(0, 0, 16, 22),
          0,
          0,
          0,
          1,
          const [
            Color(0x59000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0x59000000),
          ],
          const [0, .3, .7, 1],
        ),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1),
        fail = bad != null && bad != 'offline',
        off = bad == 'offline';
    // the count: one click per field, the last when you are in
    var n = _base.toDouble(), press = 0.0;
    for (var i = 0; i < 4; i++) {
      final k = i == 3 ? (fail ? 0.0 : done) : sp(q, _at[i] - .12, _at[i]);
      n += outC(k);
      press = math.max(press, math.sin(math.pi * sp(k, 0, .5)));
    }
    final whole = (n + 1e-6).floor(), frac = n - whole;
    final s4 = '$whole'.padLeft(4, '0');
    final jolt = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 300),
            const [0, .3, 1],
            const [
              [0],
              [6],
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
        final sh = ell(150, 212, 124, 11);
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
        // the ticket stub
        canvas.save();
        canvas.translate(72, 132);
        canvas.rotate(-12 * math.pi / 180);
        final tp = svgPath(_ticket);
        canvas.drawPath(tp.shift(const Offset(3, 5)), fillP(op(kBlack, .18)));
        canvas.drawPath(
          tp,
          Paint()
            ..shader = bbLinear(
              const Rect.fromLTRB(-36, -54, 36, 54),
              0,
              0,
              1,
              1,
              [cmix(p, .8, kWhite), p],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          dashPath(
            Path()
              ..moveTo(-30, -4)
              ..lineTo(30, -4),
            const [3, 3],
          ),
          strokeP(op(kWhite, .6), 1),
        );
        canvas.drawRRect(rrect(-26, -46, 30, 5, 2.5), fillP(op(kWhite, .9)));
        canvas.drawRRect(rrect(-26, -36, 44, 3.4, 1.7), fillP(op(kWhite, .55)));
        canvas.drawRRect(rrect(-26, -29, 22, 3.4, 1.7), fillP(op(kWhite, .55)));
        canvas.drawRRect(rrect(-18, 8, 36, 36, 3), fillP(kWhite));
        canvas.drawPath(
          _qr.shift(const Offset(-15.3, 11)),
          fillP(const Color(0xFF1D1E23)),
        );
        final sc = fail ? 0.0 : sp(q, .85, .9) * (1 - done);
        if (sc > 0) {
          final y = fx(6 + 32 * ((still ? q * 10 : t * 1.4) % 1), 1);
          final r = Rect.fromLTWH(-22, y, 44, 6);
          canvas.drawRect(
            r,
            Paint()
              ..shader = bbLinear(
                r,
                0,
                0,
                0,
                1,
                [
                  op(const Color(0xFFFF3B3B), 0),
                  op(const Color(0xFFFF3B3B), .9 * sc),
                  op(const Color(0xFFFF3B3B), 0),
                ],
                const [0, .5, 1],
              ),
          );
        }
        if (fail) {
          canvas.drawRRect(rrect(-18, 8, 36, 36, 3), fillP(op(c.error, .85)));
          canvas.drawPath(
            svgPath('M-7 19l14 14M7 19l-14 14'),
            strokeP(kWhite, 3.4, cap: StrokeCap.round),
          );
        }
        canvas.restore();
        // the counter
        canvas.save();
        canvas.translate(cx, cy);
        const rim = [Color(0xFFF4F6F8), Color(0xFF7C838D), Color(0xFFDFE3E8)];
        canvas.drawPath(
          svgPath(_hang),
          strokeP(kBlack, 7, cap: StrokeCap.round)
            ..shader = bbLinear(dBounds(_hang), 0, 0, 1, 1, rim, const [
              0,
              .5,
              1,
            ]),
        );
        canvas.drawPath(
          svgPath(_hang),
          strokeP(op(kWhite, .5), 1.6, cap: StrokeCap.round),
        );
        canvas.save();
        canvas.translate(0, fx(8 * press, 2) + jolt);
        canvas.drawRRect(
          rrect(22, -66, 20, 16, 5),
          Paint()
            ..shader = bbLinear(
              const Rect.fromLTWH(22, -66, 20, 16),
              0,
              0,
              1,
              0,
              const [Color(0xFF8D949E), Color(0xFFFFFFFF), Color(0xFF7C838D)],
              const [0, .4, 1],
            ),
        );
        canvas.drawRect(
          const Rect.fromLTWH(26, -52, 12, 14),
          fillP(const Color(0xFF9AA1AB)),
        );
        canvas.restore();
        final r54 = Rect.fromCircle(center: Offset.zero, radius: 54);
        canvas.drawCircle(
          Offset.zero,
          54,
          Paint()..shader = bbLinear(r54, 0, 0, 1, 1, rim, const [0, .5, 1]),
        );
        canvas.drawCircle(
          Offset.zero,
          49,
          Paint()
            ..shader = bbRadial(
              Rect.fromCircle(center: Offset.zero, radius: 49),
              .38,
              .3,
              .8,
              const [
                Color(0xFFFFFFFF),
                Color(0xFFCFD4DB),
                Color(0xFF8D949E),
                Color(0xFFB5BBC4),
              ],
              const [0, .45, .8, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M-38 -24A44 44 0 0 1 4 -45'),
          strokeP(op(kWhite, .8), 4, cap: StrokeCap.round),
        );
        canvas.drawRRect(
          rrect(-42, -14, 84, 30, 6),
          fillP(const Color(0xFF26282E)),
        );
        final ringO = fail ? 1.0 : sp(done, .5, 1);
        if (ringO > 0) {
          canvas.drawRRect(
            rrect(-45, -17, 90, 36, 8),
            strokeP(op(fail ? c.error : c.ok, ringO), 3),
          );
        }
        canvas.translate(-cx, -cy);
        for (var i = 0; i < 4; i++) {
          final carries =
              i == 3 || s4.substring(i + 1).split('').every((d) => d == '9');
          _wheel(canvas, i, int.parse(s4[i]) + (carries ? frac : 0));
        }
        canvas.translate(cx, cy);
        canvas.drawCircle(
          const Offset(-30, 32),
          5,
          fillP(const Color(0xFF9AA1AB)),
        );
        canvas.drawCircle(
          const Offset(-30, 32),
          2,
          fillP(const Color(0xFF6B727C)),
        );
        canvas.drawRRect(rrect(-12, 26, 34, 6, 3), fillP(op(kBlack, .1)));
        canvas.restore();
      },
    );
    popPill(canvas, 150, 10, 'Checked in', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(canvas, 150, 10, bad, c, e: runOf(f.err, errorMs, 260));
    }
  }
}
