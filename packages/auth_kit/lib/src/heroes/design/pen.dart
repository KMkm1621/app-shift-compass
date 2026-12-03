import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/design.js `design-pen`: an artboard with a dot grid. As the form fills the pen sets
/// anchors and pulls bezier curves between them, handles showing; sending, it hovers over the first
/// anchor ready to close the path; when you are in the path closes, fills with the brand colour and is
/// selected. An error: the open path turns red and the pen jerks back. Offline: grey.
class DesignPenHero extends AuVectorHero {
  const DesignPenHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _a = [
    Offset(84, 140),
    Offset(132, 58),
    Offset(222, 82),
    Offset(196, 166),
  ];
  static const _seg = [
    'M84 140C78 104 100 64 132 58',
    'M132 58C164 52 210 56 222 82',
    'M222 82C234 108 226 152 196 166',
    'M196 166C166 180 90 176 84 140',
  ];
  static const _hnd = [
    [Offset(90, 176), Offset(78, 104)],
    [Offset(100, 64), Offset(164, 52)],
    [Offset(210, 56), Offset(234, 108)],
    [Offset(226, 152), Offset(166, 180)],
  ];
  static const _full =
      'M84 140C78 104 100 64 132 58C164 52 210 56 222 82C234 108 226 152 196 166C166 180 90 176 84 140Z';
  static const _w = [.28, .44, .6];

  static Offset _at(String d, double k) {
    final m = svgPath(d).computeMetrics().first;
    return m.getTangentForOffset(k * m.length)!.position;
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline', col = hurt ? C.error : P;
    final a0 = sp(q, .16, .22);
    final d = [for (var i = 0; i < 3; i++) io(sp(q, _w[i], _w[i] + .12))];
    final last = io(sp(q, .92, .97)), done = sp(q, .95, 1);
    filtered(canvas, dimFilter(bad), () {
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(44 - 212 * .2, 26 - 184 * .2, 212 * 1.4, 184 * 1.6),
      );
      canvas.drawRRect(
        rrect(44, 26, 212, 184, 12),
        fillP(al(kBlack, .22))..maskFilter = blurF(7),
      );
      canvas.restore();
      canvas.drawRRect(rrect(40, 16, 220, 186, 12), fillP(kWhite));
      final dot = fillP(al(const Color(0xFF1D2230), .12));
      for (var x = 52.0; x <= 248; x += 14) {
        for (var y = 30.0; y <= 190; y += 14) {
          canvas.drawCircle(Offset(x, y), .9, dot);
        }
      }
      // the toolbar
      canvas.save();
      canvas.translate(50, 26);
      canvas.drawRRect(rrect(0, 0, 22, 78, 11), fillP(const Color(0xFFF1F2F5)));
      canvas.drawPath(
        svgPath('M8 9l7 6-3 .6 2 3.4-1.6.8-2-3.4-2.4 2z'),
        fillP(const Color(0xFF7A8090)),
      );
      canvas.drawRRect(rrect(3, 24, 16, 16, 8), fillP(P));
      canvas.drawPath(
        svgPath('M11 27l3.6 6-3.6 3.4-3.6-3.4z'),
        fillP(C.onPrimary),
      );
      canvas.drawRRect(
        rrect(6.5, 48, 9, 9, 1.5),
        strokeP(const Color(0xFF7A8090), 1.5),
      );
      canvas.drawCircle(
        const Offset(11, 68),
        4.6,
        strokeP(const Color(0xFF7A8090), 1.5),
      );
      canvas.restore();
      final full = svgPath(_full);
      canvas.drawPath(
        dashPath(full, const [3, 5]),
        strokeP(al(C.accent, .35 * (1 - done)), 1.4),
      );
      if (done > 0) {
        final b = tightBounds([full]);
        canvas.save();
        canvas.translate(0, 6);
        canvas.clipRect(
          Rect.fromLTWH(
            b.left - b.width * .2,
            b.top - b.height * .2,
            b.width * 1.4,
            b.height * 1.6,
          ),
        );
        canvas.drawPath(
          full,
          fillP(al(kBlack, .22 * done))..maskFilter = blurF(4),
        );
        canvas.restore();
        canvas.drawPath(
          full,
          Paint()
            ..shader = boxLinear(
              b,
              Offset.zero,
              const Offset(1, 1),
              [
                al(mx(P, 55, kWhite), done),
                al(P, done),
                al(mx(P, 70, kBlack), done),
              ],
              const [0, .55, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M96 112C98 90 112 74 130 70'),
          roundP(al(kWhite, .35 * done), 4),
        );
      }
      // the pen: rides the curve being drawn, then waits over the first anchor
      var pp = _a[0];
      final cur = d.indexWhere((x) => x < 1);
      if (cur == -1) {
        final b2 = io(sp(q, .78, .86));
        pp = Offset(lerp(_a[3].dx, _a[0].dx, b2), lerp(_a[3].dy, _a[0].dy, b2));
      } else if (d[cur] > 0) {
        pp = _at(_seg[cur], d[cur]);
      } else {
        pp = _a[cur];
      }
      if (cur == -1 && last > 0) pp = _at(_seg[3], last);
      final go = .7 * sp(q, .03, .08) * (1 - sp(q, .84, .9));
      if (go > 0) {
        canvas.save();
        canvas.translate(0, double.parse(pp.dy.toStringAsFixed(1)));
        canvas.drawPath(
          dashPath(svgPath('M44 0H256'), const [3, 3]),
          strokeP(al(C.accent, go), 1),
        );
        canvas.restore();
      }
      for (var i = 0; i < 4; i++) {
        final k = i < 3 ? d[i] : last;
        if (k <= 0) continue;
        canvas.drawPath(svgTrim(svgPath(_seg[i]), k), roundP(col, 2.4));
      }
      for (var i = 0; i < 4; i++) {
        final on = i == 0 ? a0 : sp(d[i - 1], .9, 1);
        final o = .85 * on * (1 - done);
        if (o <= 0) continue;
        group(canvas, o, () {
          for (final h in _hnd[i]) {
            canvas.drawLine(_a[i], h, strokeP(col, 1));
            canvas.drawCircle(h, 2.8, fillP(kWhite));
            canvas.drawCircle(h, 2.8, strokeP(col, 1));
          }
        });
      }
      final setN = [a0, ...d].where((x) => x >= 1).length - 1;
      for (var i = 0; i < 4; i++) {
        final on = i == 0 ? a0 : sp(d[i - 1], .9, 1);
        final o = on * (1 - done);
        if (o <= 0) continue;
        group(canvas, o, () {
          final r = Rect.fromLTWH(_a[i].dx - 4, _a[i].dy - 4, 8, 8);
          canvas.drawRect(r, fillP(on > 0 && i == setN ? col : kWhite));
          canvas.drawRect(r, strokeP(col, 1.6));
        });
      }
      // the selection box when you are in
      group(canvas, done, () {
        final s = strokeP(C.accent, 1.2);
        canvas.drawRect(const Rect.fromLTWH(76, 52, 156, 128), s);
        for (final (x, y) in const [
          (76.0, 52.0),
          (154.0, 52.0),
          (232.0, 52.0),
          (76.0, 116.0),
          (232.0, 116.0),
          (76.0, 180.0),
          (154.0, 180.0),
          (232.0, 180.0),
        ]) {
          final r = Rect.fromLTWH(x - 3.5, y - 3.5, 7, 7);
          canvas.drawRect(r, fillP(kWhite));
          canvas.drawRect(r, s);
        }
      });
      // the pen
      final po = sp(q, .03, .08) * (1 - done);
      if (po > 0) {
        final bob = still || bad != null ? 0.0 : math.sin(t * 2) * 1.2;
        canvas.save();
        canvas.translate(
          double.parse((pp.dx + 3).toStringAsFixed(1)),
          double.parse((pp.dy - 3 + bob).toStringAsFixed(1)),
        );
        if (hurt && f.err < 1) {
          final p = kEase.transform(f.err);
          const o = [0.0, .3, .65, 1.0];
          canvas.translate(
            kf(p, const [0, 10, -3, 0], o),
            kf(p, const [0, -8, 2, 0], o),
          );
          canvas.rotate(kf(p, const [0, 14, 0, 0], o) * math.pi / 180);
        }
        group(canvas, po, () {
          final body = svgPath('M0 0L5 -15L13 -19L19 -13L15 -5Z');
          canvas.drawPath(body, fillP(const Color(0xFF1F2230)));
          canvas.drawPath(body, strokeP(kWhite, 1.6, join: StrokeJoin.round));
          canvas.drawPath(svgPath('M0 0L8 -9'), strokeP(kWhite, 1.2));
          canvas.drawCircle(const Offset(8.6, -9.6), 1.6, fillP(kWhite));
          final co = sp(q, .84, .88) * (1 - last);
          if (co > 0) {
            canvas.drawCircle(
              const Offset(20, 2),
              4,
              strokeP(al(const Color(0xFF1F2230), co), 1.6),
            );
          }
        });
        canvas.restore();
      }
      okTag1(canvas, f, 'Saved', 150, 22, done);
      errTag1(canvas, f, 150, 22, pop: popOf(f, errorMs));
    });
  }
}
