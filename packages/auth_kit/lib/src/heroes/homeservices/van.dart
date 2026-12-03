import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'hs_util.dart';

/// heroes/motifs/homeservices-2.js `homeservices-van`: a moving van from the side, its cargo
/// shutter up. The boxes go in one after another as the form fills; while it sends the shutter
/// starts down; when you are in it shuts, the van bounces and rolls off with a puff, and a "Packed"
/// tag pops. An error tips the top box and blinks the hazard light.
class HomeservicesVanHero extends Rig2Hero {
  const HomeservicesVanHero();

  @override
  String get word => 'Packed';

  @override
  Offset get tagAt => const Offset(150, 22);

  @override
  int get errorMs => 360;

  static const _bx = [
    (52.0, 116.0, 40.0, 34.0),
    (94.0, 122.0, 36.0, 28.0),
    (132.0, 112.0, 46.0, 38.0),
    (56.0, 86.0, 38.0, 30.0),
    (98.0, 94.0, 40.0, 28.0),
    (140.0, 82.0, 36.0, 30.0),
  ];
  static const _boxC = [
    Color(0xFFC89B62),
    Color(0xFFD6AB70),
    Color(0xFFC08F57),
  ];

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C), dk = deepen(P).c, pc = P.c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline';
    final send = sp(q, .86, .9), fin = bad != null ? 0.0 : sp(q, .91, 1);
    final n = _bx.length * sp(q, .12, .84);
    final cb = [mixc(pc, 70, white), pc, mixc(pc, 62, black)];
    const cbs = <double>[0.0, .5, 1];

    // the road
    cv.drawPath(
      dashPath(svgPath('M0 186h300'), const [14, 10], 0, unit: null),
      strokeP(a(C.muted, .25), 2),
    );
    // the puff
    for (var i = 0; i < 3; i++) {
      final k = sp(fin, .45 + i * .1, .85 + i * .05);
      final o = f2(.7 * math.sin(math.pi * k));
      if (o <= 0) continue;
      cv.drawCircle(
        Offset(f2(30 - 18 * k - i * 8), f2(158 - 8 * k - i * 4)),
        6.0 + i * 3,
        fillP(a(const Color(0xFFB9B6B0), o)),
      );
    }

    final go = eo(sp(fin, .45, 1));
    final bounce = math.sin(math.pi * sp(fin, .38, .6)) * 3;
    cv.save();
    cv.translate(f2(16 * go), 0);
    cv.drawOval(
      ell(150, 186, 128, 6),
      fillP(a(black, .25))..maskFilter = blur(4),
    );
    // the body
    cv.save();
    var jy = 0.0;
    if (jolting(f)) {
      jy = kf(const [0, 3, -2, 0], f.err, offs: const [0, .25, .55, 1]);
    }
    cv.translate(
      0,
      jy + f2(bounce + (t != 0 && !err ? math.sin(t * 2.2) * .4 : 0)),
    );
    const bd = Rect.fromLTWH(26, 52, 174, 114);
    cv.drawRRect(
      rr(26, 52, 174, 114, 9),
      Paint()
        ..shader = svgLinear(
          bd,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFFFFFFF), Color(0xFFDCD8D1)],
          const [0, 1],
        ),
    );
    rect(cv, 26, 52, 174, 4, 2, fillP(white));
    cv.drawRect(const Rect.fromLTWH(26, 152, 174, 10), fillP(dk));
    const inr = Rect.fromLTWH(40, 64, 146, 88);
    cv.drawRRect(
      rr(40, 64, 146, 88, 3),
      Paint()
        ..shader = svgLinear(
          inr,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF2E2924), Color(0xFF4A4038)],
          const [0, 1],
        ),
    );
    cv.drawPath(svgPath('M40 140h146v12H40z'), fillP(const Color(0xFF6B5A49)));
    cv.drawPath(svgPath('M40 140h146'), strokeP(const Color(0xFF8A7560), 1));
    cv.save();
    cv.clipRect(inr);
    final topI = math.max(0, math.min(_bx.length - 1, n.ceil() - 1));
    for (final (i, (x, y, w, h)) in _bx.indexed) {
      final k = sp(n, i.toDouble(), i + .8);
      if (k <= 0) continue;
      final top = err && i == topI;
      cv.save();
      cv.translate(
        f2(x + w / 2 + (top ? 6 : 0)),
        f2(y + h - 70 * (1 - back(k)) - (top ? 2 : 0)),
      );
      if (top) cv.rotate(rad(16));
      rect(cv, -w / 2, -h, w, h, 2, fillP(_boxC[i % 3]));
      cv.drawRect(Rect.fromLTWH(-w / 2, -h, w, 4), fillP(a(white, .2)));
      cv.drawRect(Rect.fromLTWH(w / 2 - 6, -h, 6, h), fillP(a(black, .1)));
      cv.drawRect(
        Rect.fromLTWH(-4, -h, 8, h * .45),
        fillP(a(const Color(0xFFE9D6B3), .9)),
      );
      if (i.isOdd) {
        rect(
          cv,
          -w / 2 + 5,
          -h * .45,
          w * .34,
          h * .26,
          1,
          fillP(a(white, .85)),
        );
      } else {
        cv.drawPath(
          svgPath('M${-w / 2 + 6} ${-h * .35}l3-4 3 4m-3-4v8'),
          strokeP(const Color(0xFF7A5532), 1.3),
        );
      }
      cv.restore();
    }
    // the shutter: up, half down while it sends, then shut
    final down = .5 * send + .5 * eo(sp(fin, 0, .4));
    cv.save();
    cv.translate(0, f2(64 - 88 + 88 * (err ? 0 : down)));
    cv.save();
    cv.clipRect(const Rect.fromLTWH(40, 0, 146, 88));
    for (var y = 0.0; y < 88; y += 7) {
      final r = Rect.fromLTWH(40, y, 146, 7);
      cv.drawRect(
        r,
        Paint()
          ..shader = svgLinear(r, Offset.zero, const Offset(0, 1), cb, cbs),
      );
      cv.drawRect(Rect.fromLTWH(40, y + 5, 146, 2), fillP(a(black, .18)));
      cv.drawRect(Rect.fromLTWH(40, y, 146, 1), fillP(a(white, .25)));
    }
    cv.restore();
    cv.drawRect(
      const Rect.fromLTWH(40, 82, 146, 6),
      fillP(mixc(pc, 50, black)),
    );
    rect(cv, 104, 80, 18, 5, 2, fillP(const Color(0xFF2A2A2E)));
    cv.restore();
    cv.restore();
    cv.drawRect(
      const Rect.fromLTWH(40, 62, 146, 5),
      fillP(mixc(pc, 55, black)),
    );
    // the cab
    final cab = svgPath(
      'M200 86h40c14 0 22 8 28 20l8 18v32a8 8 0 0 1-8 8h-68z',
    );
    cv.drawPath(
      cab,
      Paint()
        ..shader = svgLinear(
          cab.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          cb,
          cbs,
        ),
    );
    final win = svgPath('M206 92h32c9 0 15 5 19 13l6 13h-57z');
    cv.drawPath(
      win,
      Paint()
        ..shader = bboxLinear(
          win.getBounds(),
          0,
          0,
          1,
          1,
          const [Color(0xFFD8ECF8), Color(0xFF8FB3CC)],
          const [0, 1],
        ),
    );
    cv.drawPath(svgPath('M214 92l-8 26h8l8-26z'), fillP(a(white, .35)));
    cv.drawPath(svgPath('M206 126h24M200 150h76'), strokeP(a(black, .15), 1.5));
    rect(cv, 268, 132, 9, 8, 2, fillP(const Color(0xFFFFE08A)));
    rect(cv, 221, 130, 9, 3, 1.5, fillP(a(black, .25)));
    final haz = err
        ? (t != 0
              ? (math.sin(t * 8) > 0 ? 0xFFFF8A3D : 0xFF7A2A22)
              : 0xFFFF8A3D)
        : 0xFF7A2A22;
    rect(cv, 22, 134, 6, 12, 2, fillP(Color(haz)));
    cv.restore();
    // the wheels
    for (final x in const [72.0, 232.0]) {
      cv.save();
      cv.translate(x, 168);
      cv.drawCircle(Offset.zero, 20, fillP(const Color(0xFFE9E5DE)));
      cv.rotate(rad(f2(go * 160)));
      cv.drawCircle(Offset.zero, 17, fillP(const Color(0xFF26262B)));
      cv.drawCircle(Offset.zero, 9, fillP(const Color(0xFFC9CCD2)));
      cv.drawCircle(Offset.zero, 9, strokeP(a(white, .5), 1));
      for (final d in const [0, 72, 144, 216, 288]) {
        cv.drawCircle(
          Offset(
            f2(5 * math.cos(d * math.pi / 180)),
            f2(5 * math.sin(d * math.pi / 180)),
          ),
          1.3,
          fillP(const Color(0xFF6B6F78)),
        );
      }
      cv.restore();
    }
    cv.restore();
    // the speed lines
    final lo = f2(.6 * math.sin(math.pi * sp(fin, .45, 1)));
    if (lo > 0) {
      cv.drawPath(
        svgPath('M6 96h22M2 120h18M10 144h16'),
        roundP(a(C.muted, lo), 2.2),
      );
    }
  }
}
