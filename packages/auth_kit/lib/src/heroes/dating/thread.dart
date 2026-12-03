import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating-2.js `dating-thread`: two wooden spools on linen, a thread in the brand
/// colour running from each towards the middle. The threads reach a stitch further with each
/// field; sending, their ends meet and cross. You're in: they tie into one heart-shaped knot and
/// an "It's mutual" tag pops. An error lets the threads go slack and part; offline they grey.
class DatingThreadHero extends AuVectorHero {
  const DatingThreadHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The ends' drop (380 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 380;

  static const _lp = 'M70 150C96 150 108 168 128 166C138 165 142 150 150 146';
  static const _rp = 'M230 150C204 150 192 168 172 166C162 165 158 150 150 146';
  static const _heart =
      'M150 146C138 132 112 120 114 98C116 80 138 76 150 94C162 76 184 80 186 98C188 120 162 132 150 146';
  static const _woodB = 'M-26 184V176H26V184Q26 190 0 190Q-26 190 -26 184Z';
  static const _woodT = 'M-26 112V104H26V112Q26 118 0 118Q-26 118 -26 112Z';
  static const _linen = 'M14 140L286 140L298 204H2Z';

  static const _wood = [
    Color(0xFFA87B4F),
    Color(0xFFE2BF8F),
    Color(0xFF8D6239),
  ];
  static const _woodS = [0.0, .4, 1.0];
  static const _woodTop = [Color(0xFFF1D6AD), Color(0xFFC99A66)];

  void _spool(Canvas canvas, double x, bool flip, Color pp) {
    canvas.save();
    canvas.translate(x, 0);
    final sh = ell(0, 190, 30, 9);
    canvas.drawOval(sh, softEll(sh, kBlack, .4));
    void wood(String d) => canvas.drawPath(
      svgPath(d),
      Paint()
        ..shader = svgLinear(
          dBounds(d),
          Offset.zero,
          const Offset(1, 0),
          _wood,
          _woodS,
        ),
    );
    void woodTop(double cy) {
      final r = ell(0, cy, 26, 8);
      canvas.drawOval(
        r,
        Paint()..shader = bbRadial(r, .4, .4, .7, _woodTop, const [0, 1]),
      );
    }

    wood(_woodB);
    woodTop(176);
    const th = Rect.fromLTWH(-19, 112, 38, 64);
    canvas.drawRect(
      th,
      Paint()
        ..shader = svgLinear(
          th,
          Offset.zero,
          const Offset(1, 0),
          [cmix(pp, .7, kBlack), cmix(pp, .8, kWhite), cmix(pp, .65, kBlack)],
          const [0, .45, 1],
        ),
    );
    final wind = strokeP(op(kBlack, .14), 1);
    for (var i = 0; i < 13; i++) {
      final y = 116 + i * 4.8, y2 = 119 + i * 4.8;
      canvas.drawPath(
        Path()
          ..moveTo(-19, y)
          ..quadraticBezierTo(0, y2, 19, y),
        wind,
      );
    }
    canvas.drawLine(
      Offset(flip ? 12 : -12, 114),
      Offset(flip ? 12 : -12, 174),
      strokeP(op(kWhite, .3), 3),
    );
    wood(_woodT);
    woodTop(104);
    canvas.drawOval(ell(0, 104, 6, 2), fillP(const Color(0xFF6B4A2E)));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final pp = brandPaint(c);
    final done = sp(q, .93, 1),
        fail = bad != null && bad != 'offline',
        off = bad == 'offline';
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final endsY = jolting
        ? waapi(
            runOf(f.err, errorMs, 380),
            const [0, .35, .7, 1],
            const [
              [0],
              [6],
              [-2],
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
        final sh = ell(150, 200, 146, 14);
        canvas.drawOval(sh, softEll(sh, kBlack, .4));
        canvas.drawPath(
          svgPath(_linen),
          Paint()
            ..shader = svgLinear(
              dBounds(_linen),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFFF6EFE4), Color(0xFFE9DFCF)],
              const [0, 1],
            ),
        );
        canvas.drawLine(
          const Offset(14, 140),
          const Offset(286, 140),
          strokeP(kWhite, 1.4),
        );
        final weave = strokeP(op(const Color(0xFFC9B99F), .35), .8);
        for (var i = 0; i < 14; i++) {
          canvas.drawLine(
            Offset(10.0 + i * 21, 204),
            Offset(20 + i * 19.4, 140),
            weave,
          );
        }
        canvas.drawLine(
          const Offset(6, 172),
          const Offset(294, 172),
          strokeP(op(const Color(0xFFC9B99F), .3), .8),
        );
        final glowO = fail
            ? 0.0
            : done * (still ? 1 : .85 + .15 * math.sin(t * 2));
        if (glowO > 0) {
          final g = ell(150, 112, 70, 60);
          canvas.drawOval(g, softEll(g, c.hl, .55, glowO));
        }
        _spool(canvas, 48, false, pp);
        _spool(canvas, 252, true, pp);
        // the threads: each reaches further with each field; sending, the ends meet in the middle
        final rnd = strokeP(
          pp,
          3,
          cap: StrokeCap.round,
          join: StrokeJoin.round,
        );
        canvas.drawPath(svgPath('M48 136Q60 150 70 150'), rnd);
        canvas.drawPath(svgPath('M252 136Q240 150 230 150'), rnd);
        var k = .15 + .7 * io(sp(q, .12, .86)) + .15 * sp(q, .86, .9);
        if (fail) k = math.min(k, .62);
        final wig = still || fail ? 0.0 : math.sin(t * 3) * .01 * (1 - done);
        for (var i = 0; i < 2; i++) {
          final d = i == 0 ? _lp : _rp;
          canvas.save();
          if (fail) canvas.translate(0, 4);
          canvas.drawPath(
            svgTrim(
              svgPath(d),
              fx(math.max(0.0, k + (i == 1 ? -wig : wig)), 4),
            ),
            strokeP(pp, 3.6, cap: StrokeCap.round, join: StrokeJoin.round),
          );
          canvas.restore();
        }
        // you're in: the heart is tied from the meeting point, both ways round
        final h = fail ? 0.0 : io(done);
        if (h > 0) {
          final hp = svgTrim(svgPath(_heart), fx(h, 4));
          canvas.drawPath(
            hp,
            strokeP(pp, 4, cap: StrokeCap.round, join: StrokeJoin.round),
          );
          canvas.save();
          canvas.translate(-.6, -.8);
          canvas.drawPath(
            hp,
            strokeP(
              op(kWhite, .45),
              1,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
          canvas.restore();
        }
        // the thread ends
        final l = pointAt(svgPath(_lp), k), r = pointAt(svgPath(_rp), k);
        final endO = done > 0 && !fail ? 1 - done : 1.0;
        canvas.save();
        canvas.translate(0, endsY);
        for (final e in [l, r]) {
          canvas.drawCircle(
            Offset(fx(e.dx, 1), fx(e.dy + (fail ? 6 : 0), 1)),
            3.4,
            fillP(op(pp, endO)),
          );
        }
        canvas.restore();
        // the knot
        final kn = sp(done, .7, 1);
        if (kn > 0) {
          canvas.save();
          canvas.translate(150, 146);
          canvas.scale(fx(.5 + .5 * back(kn), 3));
          layer(canvas, kn, () {
            canvas.drawCircle(Offset.zero, 5.4, fillP(pp));
            canvas.drawPath(
              svgPath('M-3 -2Q0 2 3 -2'),
              strokeP(op(kWhite, .5), 1),
            );
          });
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 14, "It's mutual", c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        14,
        bad,
        c,
        e: jolting ? runOf(f.err, errorMs, 260) : 1,
      );
    }
  }
}
