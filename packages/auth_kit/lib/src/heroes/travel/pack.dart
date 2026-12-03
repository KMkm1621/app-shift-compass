import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel-2.js `travel-pack`: an open hard-shell suitcase seen from above, its lid
/// lined in a tint of the brand. The trip is packed into it as the form fills (rolled shirts .14,
/// the camera .36, sunglasses .56, the passport .76); sending, the lid swings over on its hinge;
/// you're in when it closes, the zip runs round and a luggage tag swings ("Packed"). An error throws
/// the lid back open and knocks the last thing askew; offline it greys.
class TravelPackHero extends AuVectorHero {
  const TravelPackHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _at = [.14, .36, .56, .76];
  static const _cx = [194.0, 240.0, 236.0, 196.0],
      _cy = [88.0, 82.0, 128.0, 158.0];
  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);

  /// The zip pull on the closed case's perimeter (152..274 × 46..198).
  static Offset _perim(double k) {
    const L = [122.0, 152.0, 122.0, 152.0], tot = 548.0;
    var d = (k % 1) * tot;
    const pts = [
      (152.0, 46.0, 1.0, 0.0),
      (274.0, 46.0, 0.0, 1.0),
      (274.0, 198.0, -1.0, 0.0),
      (152.0, 198.0, 0.0, -1.0),
    ];
    for (var i = 0; i < 4; i++) {
      if (d <= L[i]) {
        final p = pts[i];
        return Offset(p.$1 + p.$3 * d, p.$2 + p.$4 * d);
      }
      d -= L[i];
    }
    return const Offset(152, 46);
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final off = bad == 'offline', stop = bad != null && !off;
    group(
      canvas,
      opacity: off ? .7 : 1,
      filter: off ? CssFx.of([CssFx.grayscale(1)]) : null,
      () {
        _scene(canvas, f, C, q, t, stop);
        tagOk2(canvas, C, 'Packed', 150, 12, stop ? 0 : sp(q, .95, 1));
        tagErr2(canvas, f, 150, 12, errorMs);
      },
    );
  }

  void _scene(
    Canvas canvas,
    AuHeroFrame f,
    AuColors C,
    double q,
    double t,
    bool stop,
  ) {
    final vh = vividHex(C), V = hx(vh);
    final shell = cmix(V, .82, hx('#0d1014')),
        rim = cmix(V, .55, hx('#101216'));
    final ln = [
      (0.0, cmix(V, .14, hx('#fbfaf6'))),
      (1.0, cmix(V, .24, hx('#e9e5dc'))),
    ];
    final shStops = [(0.0, cmix(V, .7, _w)), (.45, V), (1.0, shell)];
    final done = stop ? 0.0 : sp(q, .95, 1);
    final fl = stop ? 0.0 : io(sp(q, .86, .97));
    final sx = double.parse(math.cos(math.pi * fl).toStringAsFixed(4));

    canvas.drawOval(ell(150, 204, 128, 9), blurred(fillP(_k, .2), 5));
    canvas.save();
    canvas.translate(-62 * fl, 0);
    if (erring(f)) {
      canvas.translate(
        0,
        kf(sub(f, 380, 380), const [(0, 0), (.5, 4), (1, 0)]),
      );
    }

    // the base
    final base = const Rect.fromLTWH(152, 46, 122, 152);
    canvas.drawRRect(
      RRect.fromRectAndRadius(base, const Radius.circular(20)),
      shaderP(lin(base, 1, 0, 0, 1, shStops)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(base, const Radius.circular(20)),
      strokeP(rim, 1.5),
    );
    final lr = const Rect.fromLTWH(159, 53, 108, 138);
    canvas.drawRRect(
      RRect.fromRectAndRadius(lr, const Radius.circular(14)),
      shaderP(lin(lr, 0, 0, 0, 1, ln)),
    );
    canvas.drawPath(
      svgPath('M163 57h100'),
      strokeP(_w, 1.4, cap: StrokeCap.round, a: .7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(lr, const Radius.circular(14)),
      strokeP(_k, 3, a: .08),
    );
    // the things, dropped in one by one
    var landed = 0;
    for (var j = 0; j < 4; j++) {
      if (q >= _at[j] + .07) landed++;
    }
    for (var i = 0; i < 4; i++) {
      final k = sp(q, _at[i], _at[i] + .07), skew = stop && i == landed - 1;
      final a = math.min(1.0, k * 2);
      if (a <= 0) continue;
      final y = -34 * (1 - eo(k)), s = 1.12 - .12 * back(k);
      canvas.save();
      canvas.translate(_cx[i], _cy[i] + y);
      canvas.scale(s);
      canvas.rotate((skew ? 16 : 0) * math.pi / 180);
      canvas.translate(-_cx[i] + (skew ? 6 : 0), -_cy[i]);
      group(canvas, opacity: a, () => _item(canvas, i, C, V));
      canvas.restore();
    }
    final dim =
        .35 * math.sin(math.pi * math.min(1, fl * 1.3)) * (fl < 1 ? 1 : 0);
    if (dim > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(base, const Radius.circular(20)),
        fillP(_k, dim),
      );
    }

    // the lid
    canvas.save();
    if (erring(f)) {
      final e = sub(f, 380, 380);
      canvas.translate(150, 0);
      canvas.scale(kf(e, const [(0, .55), (.55, 1.04), (1, 1)]), 1);
      canvas.translate(-150, 0);
    } else {
      canvas.translate(150, 0);
      canvas.scale(sx, 1);
      canvas.translate(-150, 0);
      canvas.translate(0, -6 * math.sin(math.pi * fl));
    }
    final lid = const Rect.fromLTWH(26, 46, 122, 152);
    final lidR = RRect.fromRectAndRadius(lid, const Radius.circular(20));
    if (sx >= 0) {
      canvas.drawRRect(lidR, shaderP(lin(lid, 0, 0, 1, 1, shStops)));
      canvas.drawRRect(lidR, strokeP(rim, 1.5));
      final li = const Rect.fromLTWH(33, 53, 108, 138);
      canvas.drawRRect(
        RRect.fromRectAndRadius(li, const Radius.circular(14)),
        shaderP(lin(li, 0, 0, 0, 1, ln)),
      );
      canvas.drawPath(
        svgPath('M37 57h100'),
        strokeP(_w, 1.4, cap: StrokeCap.round, a: .7),
      );
      // the mesh pocket: a 5-unit grid turned 45° (each tile shows half of its .8 line)
      final mr = rrect(38, 104, 98, 82, 10);
      canvas.save();
      canvas.clipRRect(mr);
      canvas.rotate(math.pi / 4);
      final mp = fillP(rim, .28);
      for (var k = -60; k <= 60; k++) {
        canvas.drawRect(Rect.fromLTWH(-400, k * 5.0, 800, .4), mp);
        canvas.drawRect(Rect.fromLTWH(k * 5.0, -400, .4, 800), mp);
      }
      canvas.restore();
      canvas.drawRRect(mr, strokeP(rim, 1.2, a: .35));
      dashStroke(canvas, svgPath('M40 104h94'), const [
        1.6,
        1.6,
      ], strokeP(rim, 2.4));
      canvas.drawRRect(rrect(112, 100, 7, 10, 2), fillP(rim));
      canvas.drawPath(svgPath('M48 70h78M48 82h60'), strokeP(rim, 1.2, a: .35));
    } else {
      canvas.drawRRect(lidR, shaderP(lin(lid, 1, 0, 0, 1, shStops)));
      for (final x in const [50.0, 72.0, 102.0, 124.0]) {
        canvas.drawRRect(rrect(x, 58, 6, 128, 3), fillP(_w, .16));
        canvas.drawRRect(rrect(x + 5, 58, 2.5, 128, 1.2), fillP(_k, .16));
      }
      canvas.save();
      canvas.clipRRect(lidR);
      for (final (x, y) in const [
        (26.0, 46.0),
        (148.0, 46.0),
        (148.0, 198.0),
        (26.0, 198.0),
      ]) {
        canvas.drawCircle(Offset(x, y), 17, fillP(rim));
      }
      canvas.restore();
      canvas.drawRRect(lidR, strokeP(rim, 2));
      dashStroke(canvas, rectPath(29.5, 49.5, 115, 145, 17), const [
        1.6,
        1.6,
      ], strokeP(_k, 1.2, a: .3));
      canvas.drawPath(
        svgPath('M70 46v-9q0-5 5-5h24q5 0 5 5v9'),
        strokeP(hx('#24262c'), 7, cap: StrokeCap.round),
      );
      canvas.drawPath(
        svgPath('M74 38q0-3 3-3h20q3 0 3 3'),
        strokeP(_w, 2, a: .25),
      );
    }
    canvas.restore();

    // you're in: the zip runs round, the tag swings from the handle
    if (fl >= 1) {
      final z = sp(done, 0, .7), zp = _perim(.02 + .96 * eo(z));
      canvas.save();
      canvas.translate(zp.dx, zp.dy);
      final zr = rrect(-4, -7, 8, 14, 2.5);
      canvas.drawRRect(zr, fillP(hx('#d9dbe0')));
      canvas.drawRRect(zr, strokeP(hx('#6b6f78'), 1));
      canvas.drawRRect(rrect(-1.4, -3, 2.8, 6, 1.2), fillP(hx('#6b6f78')));
      canvas.restore();
    }
    final tg = sp(done, .25, 1);
    final sway =
        26 * (1 - tg) * math.cos(tg * 11) +
        (stop ? 0 : 3 * math.sin(t * 1.6) * tg);
    final ta = math.min(1.0, tg * 3);
    if (ta > 0) {
      canvas.save();
      canvas.translate(212, 34);
      canvas.rotate(sway * math.pi / 180);
      group(canvas, opacity: ta, () {
        canvas.drawPath(
          svgPath('M0 0q-3 10 0 20'),
          strokeP(hx('#3a3c42'), 1.6),
        );
        canvas.translate(0, 20);
        const tagD = 'M-12 0h24v32q0 4-4 4h-16q-4 0-4-4z';
        canvas.drawPath(svgPath(tagD), fillP(cmix(V, .22, hx('#fffaf0'))));
        canvas.drawPath(svgPath(tagD), strokeP(rim, 1.2));
        canvas.drawCircle(const Offset(0, 5), 2.4, strokeP(hx('#3a3c42'), 1.4));
        canvas.drawPath(
          svgPath('M-7 14h14M-7 20h10M-7 26h12'),
          strokeP(deepOf(C), 2, cap: StrokeCap.round, a: .55),
        );
      });
      canvas.restore();
    }
    canvas.restore();
  }

  static void _roll(Canvas canvas, double y, String a, String? b, String d) {
    canvas.save();
    canvas.translate(0, y);
    canvas.drawRRect(rrect(164, -8, 62, 17, 8.5), fillP(hx(a)));
    canvas.drawRRect(rrect(164, -8, 62, 6, 3), fillP(_w, .22));
    if (b != null) {
      final p = strokeP(hx(b), 2.4, a: .8);
      for (final x in const [176.0, 186.0, 196.0, 206.0, 216.0]) {
        canvas.drawLine(Offset(x, -7.5), Offset(x, 8.5), p);
      }
    }
    canvas.drawOval(ell(166, .5, 5.5, 8.5), fillP(hx(d)));
    canvas.drawPath(
      svgPath('M166 -4a4 4 0 1 1-3 6.5'),
      strokeP(_k, 1.2, a: .25),
    );
    canvas.restore();
  }

  void _item(Canvas canvas, int i, AuColors C, Color V) {
    switch (i) {
      case 0:
        _roll(canvas, 70, '#33496e', null, '#26385a');
        _roll(canvas, 88, '#efe6d6', '#d9886a', '#e2d6c2');
        _roll(canvas, 106, '#e58a6b', null, '#c96f52');
      case 1:
        canvas.save();
        canvas.translate(240, 82);
        canvas.drawOval(ell(1, 4, 20, 13), blurred(fillP(_k, .2), 1.6));
        canvas.drawRRect(rrect(-19, -12, 38, 25, 5), fillP(hx('#2b2d33')));
        canvas.drawRRect(rrect(-19, -12, 38, 8, 4), fillP(hx('#3d4048')));
        canvas.drawRRect(rrect(-15, -16, 10, 5, 1.5), fillP(hx('#3d4048')));
        canvas.drawCircle(const Offset(2, 1.5), 10, fillP(hx('#17181c')));
        canvas.drawCircle(const Offset(2, 1.5), 7, fillP(hx('#232a3a')));
        canvas.drawCircle(const Offset(2, 1.5), 4, fillP(V, .55));
        canvas.drawCircle(const Offset(-.5, -1), 1.8, fillP(_w, .7));
        canvas.drawCircle(const Offset(14, -7), 1.6, fillP(V));
        canvas.restore();
      case 2:
        canvas.save();
        canvas.translate(236, 128);
        final ink = hx('#1b1d22');
        canvas.drawPath(
          svgPath(
            'M-21 -6q2-6 9-6h6q4 0 4 6v3q0 7-9 7-10 0-10-10zM21 -6q-2-6-9-6h-6q-4 0-4 6v3q0 7 9 7 10 0 10-10z',
          ),
          fillP(ink),
        );
        canvas.drawPath(
          svgPath('M-17 -7q2-3 6-3h4q2 0 2 3'),
          strokeP(_w, 1.6, cap: StrokeCap.round, a: .45),
        );
        canvas.drawPath(
          svgPath('M9 -7q2-3 6-3h3'),
          strokeP(_w, 1.6, cap: StrokeCap.round, a: .35),
        );
        canvas.drawPath(svgPath('M-2 -5q2-2 4 0'), strokeP(ink, 2.4));
        canvas.drawPath(
          svgPath('M-20 -8l-3 14M20 -8l3 14'),
          strokeP(ink, 2.2, cap: StrokeCap.round),
        );
        canvas.restore();
      case 3:
        canvas.save();
        canvas.translate(196, 158);
        canvas.rotate(-8 * math.pi / 180);
        canvas.save();
        canvas.rotate(14 * math.pi / 180);
        canvas.drawRRect(rrect(-4, -34, 38, 20, 3), fillP(cmix(V, .3, _w)));
        canvas.drawPath(
          svgPath('M2 -30h22M2 -25h14'),
          strokeP(deepOf(C), 2, cap: StrokeCap.round, a: .5),
        );
        canvas.restore();
        canvas.drawOval(ell(2, 4, 22, 26), blurred(fillP(_k, .18), 1.6));
        final pp = const Rect.fromLTWH(-19, -25, 38, 50);
        canvas.drawRRect(
          RRect.fromRectAndRadius(pp, const Radius.circular(4)),
          shaderP(
            lin(pp, 0, 0, 1, 1, [(0, hx('#2d3e63')), (1, hx('#1a2440'))]),
          ),
        );
        canvas.drawRRect(rrect(-19, -25, 5, 50, 2), fillP(_k, .2));
        final gold = hx('#d7b46a');
        canvas.drawCircle(const Offset(2, -3), 9, strokeP(gold, 1.6));
        canvas.drawPath(
          svgPath('M-7 -3h18M2 -12q-5 9 0 18q5-9 0-18'),
          strokeP(gold, 1.2),
        );
        canvas.drawRRect(rrect(-8, 13, 20, 2.4, 1.2), fillP(gold, .8));
        canvas.restore();
    }
  }
}
