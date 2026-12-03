import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity-2.js `productivity-flipcal`: a spiral desk calendar on its easel,
/// the month band in the brand colour. Each step of the form flips a day over the rings; sending,
/// the next page lifts and hangs on the rings; you're in when it falls to your day, a marker ring
/// is drawn round the date and the day's plan pops in ("You're set"). An error flips back a day.
class ProductivityFlipcalHero extends AuVectorHero {
  const ProductivityFlipcalHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  @override
  bool get idle => false;

  static const _days = [17, 18, 19, 20, 21];
  static const _wd = ['MON', 'TUE', 'WED', 'THU', 'FRI'];
  static const _at = [.14, .38, .62, .8];
  static const double _w = 96, _h = 124;
  static const _bk = [Color(0xFFE1E3E9), Color(0xFFC9CCD4)];

  void _page(Canvas canvas, int i, Color v, Color onV, Color d) {
    final pg = rr(-_w, 0, _w * 2, _h, 9);
    canvas.drawRRect(
      pg,
      Paint()
        ..shader = svgLinear(
          pg.outerRect,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFFFFFFF), Color(0xFFEEF0F4)],
          const [0, 1],
        ),
    );
    canvas.drawRRect(rr(-_w, 0, _w * 2, 24, 9), fillP(v));
    canvas.drawRect(const Rect.fromLTWH(-_w, 15, _w * 2, 9), fillP(v));
    svgText(
      canvas,
      'NOV',
      -_w + 14,
      17.5,
      size: 11,
      weight: 800,
      color: onV,
      letterSpacing: 2,
    );
    svgText(
      canvas,
      '${_days[i]}',
      -38,
      94,
      size: 56,
      weight: 800,
      color: const Color(0xFF24252C),
      middle: true,
      letterSpacing: -2,
    );
    svgText(
      canvas,
      _wd[i],
      -38,
      112,
      size: 11,
      weight: 800,
      color: d,
      middle: true,
      letterSpacing: 1.5,
    );
    canvas.drawPath(
      svgPath('M12 38V112'),
      strokeP(const Color(0xFFD9DCE3), 1.4),
    );
    for (final y in [44, 62, 80, 98]) {
      canvas.drawPath(
        svgPath('M24 ${y}H${_w - 12}'),
        strokeP(const Color(0xFFE3E5EA), 1.4),
      );
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final vh = vividHex(C),
        V = hexColor(vh),
        D = deepOf(C),
        onV = hexColor(onHex(vh));
    final stop = bad != null && bad != 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);

    if (bad == 'offline') {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .7),
      );
    }
    canvas.save();
    if (stop && f.err < 1) {
      // the whole svg jolts (transform-origin: the svg box's centre)
      final v = waapi(
        f.err,
        const [0, .3, .65, 1],
        const [
          [0, 0],
          [4, -1.5],
          [-1, .6],
          [0, 0],
        ],
      );
      canvas.translate(150, 115);
      canvas.translate(0, v[0]);
      canvas.rotate(v[1] * math.pi / 180);
      canvas.translate(-150, -115);
    }
    void blurB(Rect bb, double sigma, void Function(Paint Function(Color)) d) =>
        blurred(canvas, bb, sigma, d, fx: -.3, fy: -.3, fw: 1.6, fh: 1.6);

    blurB(
      ell(150, 206, 118, 9),
      5,
      (p) => canvas.drawOval(ell(150, 206, 118, 9), p(al(kBlack, .22))),
    );
    final ez = svgPath('M40 204L64 60H236L260 204Z');
    canvas.drawPath(
      ez,
      Paint()
        ..shader = svgLinear(
          ez.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [Color(0xFF3A3D46), Color(0xFF5D6170), Color(0xFF2E3038)],
          const [0, .5, 1],
        ),
    );
    canvas.drawPath(svgPath('M44 204L66 64'), strokeP(al(kWhite, .2), 2));
    canvas.drawRRect(rr(36, 198, 228, 8, 4), fillP(const Color(0xFF26282F)));

    canvas.save();
    canvas.translate(150, 62);
    canvas.save();
    canvas.translate(0, 4);
    blurB(
      const Rect.fromLTWH(-_w, 6, _w * 2, _h + 8),
      2.5,
      (p) =>
          canvas.drawRRect(rr(-_w, 6, _w * 2, _h + 8, 9), p(al(kBlack, .22))),
    );
    canvas.restore();
    final bk = rr(-_w + 2, 8, _w * 2 - 4, _h + 4, 9);
    canvas.drawRRect(
      bk,
      Paint()
        ..shader = svgLinear(
          bk.outerRect,
          Offset.zero,
          const Offset(0, 1),
          _bk,
          const [0, 1],
        ),
    );
    canvas.drawRRect(
      rr(-_w + 1, 4, _w * 2 - 2, _h + 2, 9),
      fillP(const Color(0xFFF4F5F8)),
    );

    // the day underneath: your day, its plan and the marker ring
    _page(canvas, 4, V, onV, D);
    final plan = [
      (38.0, cmix(V, .35, kWhite), 48.0),
      (52.0, const Color(0xFFFFD8A8), 32.0),
      (70.0, const Color(0xFFC9F0D8), 40.0),
      (88.0, cmix(V, .2, kWhite), 28.0),
    ];
    for (final (i, (y, c, w)) in plan.indexed) {
      final k = sp(done, .55 + i * .1, .75 + i * .1);
      if (k <= 0) continue;
      canvas.save();
      canvas.translate(0, 6 * (1 - back(k)));
      canvas.drawRRect(rr(24, y + 1, w, 12, 4), fillP(al(c, k)));
      canvas.restore();
    }
    final rp = out(sp(done, .35, .75));
    if (rp > 0) {
      canvas.save();
      canvas.translate(-38, 74);
      canvas.rotate(-8 * math.pi / 180);
      canvas.translate(38, -74);
      canvas.drawPath(
        svgTrim(Path()..addOval(ell(-38, 70, 38, 28)), math.min(1, 1.06 * rp)),
        strokeP(D, 3.6, cap: StrokeCap.round),
      );
      canvas.restore();
    }

    // the pages on top (3 is under 2 … 0 is on top): flipped up over the rings
    for (final i in [3, 2, 1, 0]) {
      var fl = io(sp(q, _at[i], _at[i] + .1));
      if (i == 3) {
        fl = q < .86
            ? io(sp(q, _at[3], .84)) * .3
            : q < .93
            ? .3 + .12 * sp(q, .86, .9)
            : lerp(.42, 1, out(sp(done, 0, .4)));
      }
      if (stop) {
        final lastShown = _at.where((a) => q >= a + .1).length - 1;
        fl = i < lastShown ? 1 : 0;
      }
      if (fl >= .999) continue;
      final sy = math.cos(math.pi * fl);
      canvas.save();
      canvas.scale(1, double.parse(sy.toStringAsFixed(4)));
      if (sy >= 0) {
        _page(canvas, i, V, onV, D);
      } else {
        final b = rr(-_w, 0, _w * 2, _h, 9);
        canvas.drawRRect(
          b,
          Paint()
            ..shader = svgLinear(
              b.outerRect,
              Offset.zero,
              const Offset(0, 1),
              _bk,
              const [0, 1],
            ),
        );
      }
      final so = .25 * math.sin(math.pi * fl);
      if (so > 0) {
        canvas.drawRRect(rr(-_w, 0, _w * 2, _h, 9), fillP(al(kBlack, so)));
      }
      canvas.restore();
    }
    // the rings
    for (var k = 0; k < 11; k++) {
      final x = -80.0 + k * 16;
      canvas.drawPath(
        svgPath('M$x 6V-4Q$x -9 ${x + 4} -9Q${x + 8} -9 ${x + 8} -4V6'),
        strokeP(const Color(0xFF8D929D), 2.2),
      );
      canvas.drawCircle(Offset(x + 4, 7), 2, fillP(const Color(0xFF2E3038)));
    }
    canvas.restore();

    tagOk(canvas, C, "You're set", 150, 22, sp(done, .4, 1));
    tagErr(canvas, C, bad, 150, 22, f.err, errorMs);
    canvas.restore();
    if (bad == 'offline') canvas.restore();
  }
}
