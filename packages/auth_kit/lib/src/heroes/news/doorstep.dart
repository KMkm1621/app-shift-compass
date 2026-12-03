import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news.js `news-doorstep`: a street at dawn, your house in the middle with a door in
/// the brand colour. As the form fills the sun climbs and the windows light one by one; sending, the
/// rolled paper is in the air; when you are in it lands on your step and the porch light comes on.
/// An error: your windows go dark and the chimney stops. Offline: the street greys.
class NewsDoorstepHero extends AuVectorHero {
  const NewsDoorstepHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _wins = [
    (47.0, 136.0, 16.0, 18.0),
    (215.0, 140.0, 16.0, 18.0),
    (81.0, 136.0, 16.0, 18.0),
    (239.0, 140.0, 16.0, 18.0),
    (122.0, 120.0, 18.0, 20.0),
    (160.0, 120.0, 18.0, 20.0),
  ];
  static const _at = [.3, .42, .54, .66, .76, .84];

  void _house(
    Canvas canvas,
    double x0,
    double x1,
    double top,
    double peak,
    Color wall,
    Color roofL,
    Color roofR,
  ) {
    final mid = (x0 + x1) / 2;
    final r = Rect.fromLTWH(x0, top, x1 - x0, 194 - top);
    canvas.drawRect(r, fillP(wall));
    canvas.drawRect(
      r,
      Paint()
        ..shader = boxLinear(
          r,
          Offset.zero,
          const Offset(1, 0),
          [al(kWhite, .18), al(kWhite, 0), al(kBlack, .1)],
          const [0, .6, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M${x0 - 7} ${top + 3}L$mid ${peak}V${top + 3}Z'),
      fillP(roofL),
    );
    canvas.drawPath(
      svgPath('M$mid ${peak}L${x1 + 7} ${top + 3}H${mid}Z'),
      fillP(roofR),
    );
    canvas.drawPath(
      svgPath('M${x0 - 7} ${top + 3}H${x1 + 7}'),
      strokeP(al(kBlack, .18), 2),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final rise = io(sp(q, .08, .86)),
        done = sp(q, .96, 1),
        hurt = bad != null && bad != 'offline';
    filtered(canvas, dimFilter(bad), () {
      final sy = double.parse((150 - 98 * rise).toStringAsFixed(1));
      final halo = ell(236, sy, 60, 60);
      final ho = .55 + .45 * done;
      canvas.drawOval(
        halo,
        Paint()
          ..shader = boxRadial(
            halo,
            const Offset(.5, .5),
            .5,
            [
              al(const Color(0xFFFFE9A8), ho),
              al(const Color(0xFFFFC864), .55 * ho),
              al(const Color(0xFFFF9F5A), 0),
            ],
            const [0, .35, 1],
          ),
      );
      canvas.drawCircle(Offset(236, sy), 17, fillP(const Color(0xFFFFD77A)));
      // the chimney's smoke
      final smoke = bad != null ? 0.0 : .55;
      for (var i = 0; i < 3; i++) {
        final fr = still ? (i + .5) / 3 : ((t * .25 + i / 3) % 1);
        final cy = double.parse((64 - 34 * fr).toStringAsFixed(1));
        final cx = double.parse(
          (170 + 8 * fr + math.sin(fr * 5 + i) * 2).toStringAsFixed(1),
        );
        final o = double.parse(
          (smoke * math.sin(math.pi * fr)).toStringAsFixed(3),
        );
        if (o <= 0) continue;
        final r = 5.0 + i;
        final b = ell(cx, cy, r, r);
        blurIn(
          canvas,
          b,
          4,
          (p) => canvas.drawOval(b, p),
          al(const Color(0xFFCFD3DA), o),
        );
      }
      final gs = ell(150, 203, 134, 8);
      blurIn(canvas, gs, 4, (p) => canvas.drawOval(gs, p), al(kBlack, .16));
      canvas.drawRRect(
        rrect(18, 192, 264, 9, 4.5),
        fillP(const Color(0xFFCFC6B8)),
      );
      canvas.drawRRect(
        rrect(18, 192, 264, 3, 1.5),
        fillP(const Color(0xFFE6DFD3)),
      );
      _house(
        canvas,
        38,
        104,
        122,
        88,
        const Color(0xFFEFE1CC),
        const Color(0xFF8A5F48),
        const Color(0xFF6C4634),
      );
      _house(
        canvas,
        196,
        262,
        126,
        94,
        const Color(0xFFE6DCCB),
        const Color(0xFF7A6252),
        const Color(0xFF5C4739),
      );
      canvas.drawRect(
        const Rect.fromLTWH(164, 66, 11, 26),
        fillP(const Color(0xFF9B6B54)),
      );
      canvas.drawRect(
        const Rect.fromLTWH(162, 63, 15, 5),
        fillP(const Color(0xFF7D533F)),
      );
      _house(
        canvas,
        112,
        188,
        108,
        64,
        mx(P, 14, const Color(0xFFF7F0E6)),
        mx(P, 70, const Color(0xFF3A2A22)),
        mx(P, 50, const Color(0xFF1E1612)),
      );
      // the windows: a glow behind each, then the frame, the dark pane, the light and the cross
      final on = [
        for (var i = 0; i < 6; i++)
          sp(q, _at[i] - .05, _at[i]) * (hurt && i >= 4 ? .15 : 1),
      ];
      for (var i = 0; i < 6; i++) {
        final (x, y, w, h) = _wins[i];
        final o = .5 * on[i];
        if (o <= 0) continue;
        final e = ell(x + w / 2, y + h / 2, w * 1.3, h * 1.2);
        blurIn(
          canvas,
          e,
          4,
          (p) => canvas.drawOval(e, p),
          al(const Color(0xFFFFC35C), o),
        );
      }
      for (var i = 0; i < 6; i++) {
        final (x, y, w, h) = _wins[i];
        canvas.drawRRect(
          rrect(x - 2, y - 2, w + 4, h + 4, 2),
          fillP(al(kWhite, .9)),
        );
        final pane = Rect.fromLTWH(x, y, w, h);
        canvas.drawRect(
          pane,
          Paint()
            ..shader = boxLinear(pane, Offset.zero, const Offset(1, 1), const [
              Color(0xFF55627A),
              Color(0xFF2C3446),
            ]),
        );
        var lo = on[i];
        if (hurt && i >= 4 && f.err < 1) {
          lo = kf(
            kEase.transform(f.err),
            const [1, .1, .7, .15],
            const [0, .2, .4, 1],
          );
        }
        if (lo > 0) {
          canvas.drawRect(
            pane,
            Paint()
              ..shader = boxLinear(pane, Offset.zero, const Offset(0, 1), [
                al(const Color(0xFFFFF1BF), lo),
                al(const Color(0xFFFFC25A), lo),
              ]),
          );
        }
        canvas.drawPath(
          svgPath('M${x + w / 2} ${y}v${h}M$x ${y + h / 2}h$w'),
          strokeP(al(kWhite, .85), 1.6),
        );
        canvas.drawRect(
          Rect.fromLTWH(x - 3, y + h + 1, w + 6, 2.6),
          fillP(al(kWhite, .85)),
        );
      }
      canvas.drawRRect(
        rrect(63, 162, 16, 30, 1.5),
        fillP(const Color(0xFF8B6A52)),
      );
      canvas.drawRRect(
        rrect(221, 164, 16, 28, 1.5),
        fillP(const Color(0xFF6F7F8F)),
      );
      final door = svgPath('M138 192V158a12 12 0 0 1 24 0v34z');
      canvas.drawPath(
        door,
        Paint()
          ..shader = boxLinear(
            tightBounds([door]),
            Offset.zero,
            const Offset(1, 1),
            [mx(P, 78, kWhite), P, mx(P, 65, kBlack)],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(
        svgPath(
          'M142.5 188v-12h6v12zM151.5 188v-12h6v12zM142.5 170v-9a7 7 0 0 1 6-6v15zM151.5 170v-15a7 7 0 0 1 6 6v9z',
        ),
        fillP(al(kBlack, .12)),
      );
      canvas.drawCircle(
        const Offset(157.5, 176),
        1.6,
        fillP(const Color(0xFFF3D48A)),
      );
      canvas.drawRRect(
        rrect(130, 191, 40, 6, 1.5),
        fillP(const Color(0xFFBDB3A5)),
      );
      canvas.drawRRect(
        rrect(130, 191, 40, 2, 1),
        fillP(const Color(0xFFDDD5C9)),
      );
      if (done > 0) {
        final pe = ell(172, 166, 34, 30);
        blurIn(
          canvas,
          pe,
          4,
          (p) => canvas.drawOval(pe, p),
          al(const Color(0xFFFFD27A), .7 * done),
        );
      }
      canvas.drawPath(
        svgPath('M170 150h5v4'),
        strokeP(const Color(0xFF3B3B3B), 1.6),
      );
      canvas.drawRRect(
        rrect(171, 153, 7, 10, 2),
        fillP(const Color(0xFF3B3B3B)),
      );
      canvas.drawRRect(
        rrect(172.4, 155, 4.2, 6, 1.5),
        fillP(done > .5 ? const Color(0xFFFFF3C4) : const Color(0xFF6D6A63)),
      );
      final g1 = fillP(const Color(0xFF5F9E55));
      canvas.drawOval(ell(32, 188, 14, 10), g1);
      canvas.drawOval(ell(270, 188, 14, 10), g1);
      canvas.drawOval(ell(118, 190, 8, 6), g1);
      final g2 = fillP(const Color(0xFF7DBB6E));
      canvas.drawOval(ell(28, 184, 7, 5), g2);
      canvas.drawOval(ell(266, 184, 7, 5), g2);
      // the paper: thrown from the left, it hangs in the air while sending, then lands on the step
      final k = .55 * sp(q, .86, .92) + .45 * sp(q, .95, 1);
      if (k > 0) {
        final x = lerp(-18, 148, k),
            y = lerp(118, 189, k) - 70 * math.sin(math.pi * k);
        canvas.save();
        canvas.translate(
          double.parse(x.toStringAsFixed(1)),
          double.parse(y.toStringAsFixed(1)),
        );
        canvas.drawOval(ell(0, 9, 13, 2.4), fillP(al(kBlack, .25 * done)));
        canvas.rotate(
          double.parse((k * 600 + (k >= 1 ? -600 + 6 : 0)).toStringAsFixed(1)) *
              math.pi /
              180,
        );
        const roll = Rect.fromLTWH(-15, -5.5, 30, 11);
        canvas.drawRRect(
          rrect(-15, -5.5, 30, 11, 5.5),
          Paint()
            ..shader = boxLinear(roll, Offset.zero, const Offset(0, 1), const [
              Color(0xFFFFFDF7),
              Color(0xFFD9D3C6),
            ]),
        );
        canvas.drawPath(
          svgPath('M-11 -2h18M-11 1.5h14'),
          strokeP(const Color(0xFF9A948A), .9),
        );
        canvas.drawRRect(rrect(-3, -6, 5, 12, 1.5), fillP(P));
        canvas.drawOval(ell(15, 0, 2.6, 5.5), fillP(const Color(0xFFE7E1D6)));
        canvas.drawPath(
          svgPath('M15 -2a2 2 0 0 1 0 4'),
          strokeP(const Color(0xFFA8A196), .8),
        );
        canvas.restore();
      }
      okTag1(canvas, f, "Today's paper", 150, 26, done);
      errTag1(canvas, f, 150, 26, pop: popOf(f, errorMs));
    });
  }
}
