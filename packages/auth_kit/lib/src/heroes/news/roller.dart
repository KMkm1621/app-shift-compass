import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news.js `news-roller`: a front page under an ink roller. As the form fills the roller
/// rolls down the sheet and prints it in passes (masthead, headline, lead photo, columns), the ink
/// wet behind it; sending, it lifts; when you are in it rolls away and the page straightens. An error
/// jams the roller and smudges the wet ink red. Offline: everything greys.
class NewsRollerHero extends AuVectorHero {
  const NewsRollerHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _ink = Color(0xFF22211F);
  static const _stops = [
    (.2, .32, 50.0),
    (.36, .48, 79.0),
    (.52, .66, 137.0),
    (.7, .84, 184.0),
  ];

  static void _lines(
    Canvas canvas,
    double x,
    double y0,
    double w,
    int n,
    double gap, [
    double last = .6,
  ]) {
    for (var i = 0; i < n; i++) {
      canvas.drawRRect(
        rrect(x, y0 + i * gap, i == n - 1 ? w * last : w, 2.6, 1),
        fillP(al(_ink, .55)),
      );
    }
  }

  static Paint _metal(Rect b) => Paint()
    ..shader = boxLinear(b, Offset.zero, const Offset(0, 1), const [
      Color(0xFFEEF0F3),
      Color(0xFF8F96A1),
    ]);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    // the brand colour as printed on white paper: the first that reads on it, else ink
    final P = [C.primary, C.band, C.accent].firstWhere(
      (x) => AuHex.contrast(hexOf(x), '#fbf9f3') >= 3,
      orElse: () => _ink,
    );
    var y = 20.0;
    for (var i = 0; i < 4; i++) {
      final (a, b, to) = _stops[i];
      final from = i > 0 ? _stops[i - 1].$3 : 20.0;
      y += (to - from) * io(sp(q, a, b));
    }
    final lift = sp(q, .86, .9), away = io(sp(q, .94, 1)), done = sp(q, .96, 1);
    filtered(canvas, dimFilter(bad), () {
      final gs = ell(150, 208, 104, 9);
      blurIn(
        canvas,
        gs,
        5,
        (p) => canvas.drawOval(gs, p),
        al(kBlack, .18),
        region: .3,
      );
      // the sheet
      canvas.save();
      canvas.translate(150, 102);
      canvas.rotate(
        double.parse((-3 + 3 * done).toStringAsFixed(2)) * math.pi / 180,
      );
      canvas.translate(-150, -102);
      canvas.translate(0, double.parse((-4 * done).toStringAsFixed(2)));
      const sh = Rect.fromLTWH(83, 18, 140, 176);
      blurIn(
        canvas,
        sh,
        5,
        (p) => canvas.drawRRect(rrect(83, 18, 140, 176, 2), p),
        al(kBlack, .16),
        region: .3,
      );
      canvas.drawRRect(
        rrect(80, 14, 140, 176, 1.5),
        fillP(const Color(0xFFFBF9F3)),
      );
      canvas.drawPath(svgPath('M80 102h140'), strokeP(al(kBlack, .05), 2));
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(60, 0, 180, math.max(0, y - 2)));
      canvas.drawRRect(rrect(92, 26, 116, 15, 1), fillP(P));
      canvas.drawRRect(rrect(98, 31, 58, 5, 1), fillP(al(kWhite, .9)));
      canvas.drawCircle(
        const Offset(200, 33.5),
        3,
        fillP(al(kWhite, still ? 1 : .55 + .45 * math.sin(t * 2.4).abs())),
      );
      canvas.drawRect(const Rect.fromLTWH(92, 45, 116, 1.4), fillP(_ink));
      canvas.drawRect(const Rect.fromLTWH(92, 47.6, 116, .7), fillP(_ink));
      canvas.drawRRect(rrect(92, 55, 116, 8, 1), fillP(_ink));
      canvas.drawRRect(rrect(92, 67, 78, 8, 1), fillP(_ink));
      const ph = Rect.fromLTWH(92, 84, 66, 46);
      canvas.drawRect(
        ph,
        Paint()
          ..shader = boxLinear(ph, Offset.zero, const Offset(0, 1), [
            mx(P, 25, const Color(0xFFDFE9F2)),
            mx(P, 10, const Color(0xFFFFF4E2)),
          ]),
      );
      canvas.drawCircle(
        const Offset(140, 98),
        6,
        fillP(const Color(0xFFFFD27A)),
      );
      canvas.drawPath(
        svgPath('M92 130V114l14-10 12 8 16-14 24 18v14z'),
        fillP(mx(P, 55, const Color(0xFF2A3A3A))),
      );
      canvas.drawPath(
        svgPath('M92 130v-8l20-6 18 6 28-6v14z'),
        fillP(mx(P, 75, kBlack)),
      );
      canvas.drawRRect(rrect(92, 133, 44, 2.4, 1), fillP(al(_ink, .4)));
      _lines(canvas, 164, 86, 44, 7, 6.6);
      _lines(canvas, 92, 143, 34, 6, 6.6);
      _lines(canvas, 133, 143, 34, 6, 6.6);
      _lines(canvas, 174, 143, 34, 6, 6.6, .4);
      final fresh = bad != null ? 0.0 : 1 - done;
      final wo = .9 * fresh * sp(q, .18, .24);
      if (wo > 0) {
        final w = Rect.fromLTWH(80, y - 28, 140, 26);
        canvas.drawRect(
          w,
          Paint()
            ..shader = boxLinear(w, Offset.zero, const Offset(0, 1), [
              al(kWhite, 0),
              al(kWhite, .55 * wo),
            ]),
        );
      }
      if (bad != null && bad != 'offline') {
        canvas.drawRect(
          Rect.fromLTWH(80, y - 20, 140, 18),
          fillP(al(C.error, .28)),
        );
      }
      canvas.restore();
      canvas.restore();
      // the roller
      canvas.save();
      canvas.translate(
        double.parse((away * 150).toStringAsFixed(1)),
        double.parse((y - lift * 12 + away * 20).toStringAsFixed(1)),
      );
      group(canvas, 1 - away, () {
        final rs = ell(150, 12 + lift * 14, 88, 6);
        blurIn(
          canvas,
          rs,
          5,
          (p) => canvas.drawOval(rs, p),
          al(kBlack, .22 - .1 * lift),
          region: .3,
        );
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          const o = [0.0, .2, .45, .7, 1.0];
          canvas.translate(
            kf(p, const [0, -7, 6, -3, 0], o),
            kf(p, const [0, 2, -1, 0, 0], o),
          );
        }
        final arms = svgPath(
          'M66 0C58 0 54 10 60 18L146 34M234 0C242 0 246 10 240 18L154 34',
        );
        canvas.drawPath(
          arms,
          roundP(kWhite, 4.5)..shader = _metal(tightBounds([arms])).shader,
        );
        canvas.drawRRect(
          rrect(143, 30, 14, 10, 2),
          fillP(const Color(0xFF9AA1AB)),
        );
        const hd = Rect.fromLTWH(144, 38, 12, 28);
        canvas.drawRRect(
          rrect(144, 38, 12, 28, 6),
          Paint()
            ..shader = boxLinear(
              hd,
              Offset.zero,
              const Offset(1, 0),
              const [Color(0xFFC88A4C), Color(0xFFA86A35), Color(0xFF7C4A22)],
              const [0, .5, 1],
            ),
        );
        canvas.drawRRect(rrect(146, 41, 3, 20, 1.5), fillP(al(kWhite, .25)));
        const rl = Rect.fromLTWH(62, -11, 176, 22);
        canvas.drawRRect(
          rrect(62, -11, 176, 22, 11),
          Paint()
            ..shader = boxLinear(
              rl,
              Offset.zero,
              const Offset(0, 1),
              const [
                Color(0xFF5D5F68),
                Color(0xFF8B8E98),
                Color(0xFF3A3C44),
                Color(0xFF16171B),
              ],
              const [0, .28, .5, 1],
            ),
        );
        canvas.drawRRect(rrect(70, -7, 160, 3, 1.5), fillP(al(kWhite, .22)));
        canvas.drawRRect(rrect(62, 4, 176, 7, 3.5), fillP(al(P, .35)));
        for (final x in const [66.0, 234.0]) {
          final r = ell(x, 0, 4, 4);
          canvas.drawOval(r, _metal(r));
        }
        canvas.restore();
      });
      canvas.restore();
      okTag1(canvas, f, 'Just in', 150, 24, done);
      errTag1(canvas, f, 150, 24, pop: popOf(f, errorMs));
    });
  }
}
