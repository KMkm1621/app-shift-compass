import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/realestate-2.js `realestate-board`: an estate agents app. A front garden, the house
/// behind it and an agent's sign going up: the post goes in, the arm swings out, the board in the
/// brand colour drops onto its chains, the price plate hangs below. While it sends the board sways;
/// when you are in a "Sold" strip slaps across it, the windows light and "Deal done" pops. An error
/// drops one chain so the board hangs crooked.
class RealestateBoardHero extends Rig2Hero {
  const RealestateBoardHero();

  @override
  String get word => 'Deal done';
  @override
  Offset get tagAt => const Offset(150, 26);
  @override
  int get errorMs => 360;

  /// `var(--au-display)` of the design using it (au-realestate-board: serif).
  static const _display = 'serif';

  static Paint _lin(Rect r, Offset to, List<Color> c, List<double> s) =>
      Paint()..shader = svgLinear(r, Offset.zero, to, c, s);

  static const _bush =
      '<ellipse cx="0" cy="2" rx="12" ry="4" fill="#000000" opacity=".15"/><circle cx="-6" cy="-3" r="7" fill="#4f8a3c"/><circle cx="5" cy="-5" r="8" fill="#5f9c47"/><circle cx="2" cy="-8" r="3" fill="#ffffff" opacity=".15"/>';

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c, dk = deepen(solid(C)).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final k1 = sp(q, .04, .26),
        k2 = sp(q, .26, .46),
        k3 = sp(q, .46, .68),
        k4 = sp(q, .68, .84);

    rect(
      cv,
      20,
      20,
      260,
      190,
      26,
      _lin(
        const Rect.fromLTWH(20, 20, 260, 190),
        const Offset(0, 1),
        const [Color(0xFFDFE9EF), Color(0xFFF6F1E7)],
        const [0, 1],
      ),
    );
    // the house
    final litO = f2(sp(fin, .3, .8));
    if (litO > 0) {
      final g = ell(222, 140, 70, 44);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            const [Color(0xB3FFD98A), Color(0x00FFD98A)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, litO),
      );
    }
    cv.drawRect(
      const Rect.fromLTWH(174, 104, 96, 78),
      fillP(const Color(0xFFEFE8DC)),
    );
    cv.drawRect(const Rect.fromLTWH(246, 104, 24, 78), fillP(a(black, .06)));
    final roof = svgPath('M164 108l58-44 58 44z');
    cv.drawPath(
      roof,
      _lin(
        roof.getBounds(),
        const Offset(1, 1),
        const [Color(0xFF6F7884), Color(0xFF454C57)],
        const [0, 1],
      ),
    );
    cv.drawPath(svgPath('M164 108l58-44'), strokeP(a(white, .3), 1.6));
    cv.drawRect(
      const Rect.fromLTWH(244, 70, 10, 20),
      fillP(const Color(0xFF9A6B55)),
    );
    rect(cv, 212, 146, 20, 36, 2, fillP(mixc(P, 40, const Color(0xFF5A4636))));
    cv.drawCircle(const Offset(228, 165), 1.6, fillP(const Color(0xFFE9C77A)));
    for (final (i, (x, y)) in const [
      (184.0, 118.0),
      (242.0, 118.0),
      (184.0, 150.0),
    ].indexed) {
      final on = sp(fin, .3 + i * .12, .4 + i * .12) > .5;
      rect(
        cv,
        x,
        y,
        18,
        18,
        2,
        fillP(on ? const Color(0xFFFFD27A) : const Color(0xFF5D6876)),
      );
    }
    cv.drawPath(
      svgPath(
        'M193 118v18M184 127h18M251 118v18M242 127h18M193 150v18M184 159h18',
      ),
      strokeP(const Color(0xFFEFE8DC), 1.4),
    );
    // the garden
    final grass = svgPath(
      'M20 176q130-12 260 0v8a26 26 0 0 1-26 26H46a26 26 0 0 1-26-26z',
    );
    cv.drawPath(
      grass,
      _lin(
        grass.getBounds(),
        const Offset(0, 1),
        const [Color(0xFF86BF63), Color(0xFF5A9443)],
        const [0, 1],
      ),
    );
    cv.drawPath(
      svgPath('M200 182q12 12 22 28h-18q-6-16-12-28z'),
      fillP(const Color(0xFFE3D8C4)),
    );
    for (final (x, y) in const [
      (40.0, 176.0),
      (140.0, 182.0),
      (268.0, 178.0),
    ]) {
      cv.save();
      cv.translate(x, y);
      svgLite(cv, _bush);
      cv.restore();
    }
    cv.drawOval(
      ell(96, 190, 34, 5),
      fillP(a(black, .22))..maskFilter = blur(4),
    );

    Paint po(Rect r) => _lin(
      r,
      const Offset(1, 0),
      const [Color(0xFFD9D6CF), Color(0xFFFFFFFF), Color(0xFFC9C5BC)],
      const [0, .4, 1],
    );
    // the post rises out of the ground (clipped at y 186)
    cv.save();
    cv.clipRect(const Rect.fromLTWH(0, 0, 300, 186));
    cv.translate(0, f2(140 * (1 - eo(k1))));
    cv.drawRect(
      const Rect.fromLTWH(66, 52, 9, 140),
      po(const Rect.fromLTWH(66, 52, 9, 140)),
    );
    rect(cv, 64, 48, 13, 6, 1.5, fillP(white));
    cv.restore();
    // the arm swings out
    if (k2 > 0) {
      cv.save();
      cv.translate(70, 0);
      cv.scale(f2(math.max(.01, eo(k2))), 1);
      cv.translate(-70, 0);
      rect(cv, 70, 56, 100, 7, 1.5, po(const Rect.fromLTWH(70, 56, 100, 7)));
      rect(cv, 166, 54, 7, 11, 1.5, fillP(white));
      cv.drawPath(svgPath('M75 76l18-14'), strokeP(const Color(0xFFD2CEC6), 3));
      cv.restore();
    }
    // the sign drops onto its chains and sways
    final so = f2(math.min(1, k3 * 3));
    if (so > 0) {
      final sway = err
          ? 12.0
          : (t != 0
                ? math.sin(t * 1.6) * (1.2 + 3 * send) * (1 - fin)
                : 3 * send * (1 - fin));
      final rot = f2(
        sway + 10 * (1 - k3) - 3 * math.sin(math.pi * sp(fin, 0, .4)),
      );
      final cx = err ? 156.0 : 127.0;
      cv.save();
      cv.translate(0, f2(-50 * (1 - back(k3))));
      cv.translate(cx, 60);
      cv.rotate(rad(rot));
      cv.translate(-cx, -60);
      groupAlpha(cv, so);
      final ch = strokeP(const Color(0xFF8A8F99), 1.8);
      if (!err) {
        cv.drawPath(
          dashPath(svgPath('M98 63v16'), const [2.4, 1.2], 0, unit: null),
          ch,
        );
      }
      cv.drawPath(
        dashPath(svgPath('M156 63v16'), const [2.4, 1.2], 0, unit: null),
        ch,
      );
      // the board (a jolt drops it a little)
      cv.save();
      if (jolting(f)) {
        cv.translate(
          0,
          kf(const [0, 4, -1, 0], f.err, offs: const [0, .3, .7, 1]),
        );
      }
      rect(cv, 90, 81, 78, 56, 5, fillP(a(black, .2)));
      rect(
        cv,
        88,
        78,
        78,
        56,
        5,
        _lin(
          const Rect.fromLTWH(88, 78, 78, 56),
          const Offset(1, 1),
          [mixc(P, 72, white), P, mixc(P, 62, black)],
          const [0, .55, 1],
        ),
      );
      rect(cv, 91, 81, 72, 50, 3.5, strokeP(a(white, .75), 1.4));
      cv.drawPath(svgPath('M100 112v-12l11-9 11 9v12z'), fillP(white));
      cv.drawRect(const Rect.fromLTWH(108, 104, 6, 8), fillP(P));
      rect(cv, 128, 94, 28, 5, 2.5, fillP(white));
      rect(cv, 128, 103, 22, 4, 2, fillP(a(white, .7)));
      rect(cv, 128, 111, 26, 4, 2, fillP(a(white, .7)));
      final po4 = f2(math.min(1, k4 * 3));
      if (po4 > 0) {
        cv.save();
        cv.translate(0, f2(-14 * (1 - back(k4))));
        groupAlpha(cv, po4);
        cv.drawPath(
          svgPath('M110 134v6M144 134v6'),
          strokeP(const Color(0xFF8A8F99), 1.4),
        );
        rect(cv, 104, 140, 46, 16, 3, fillP(const Color(0xFFFDFBF6)));
        rect(cv, 110, 146, 22, 4, 2, fillP(dk));
        cv.drawCircle(const Offset(141, 148), 3, fillP(dk));
        cv.restore();
        cv.restore();
      }
      final s = sp(fin, .1, .5), soldO = f2(math.min(1, s * 3));
      if (soldO > 0) {
        cv.save();
        cv.translate(127, 106);
        cv.scale(f2(1.6 - .6 * eo(s)));
        cv.rotate(rad(-14));
        groupAlpha(cv, soldO);
        rect(cv, -44, -11, 88, 22, 2, fillP(white));
        rect(cv, -44, -11, 88, 22, 2, strokeP(dk, 1.5));
        text(
          cv,
          'SOLD',
          0,
          6,
          15,
          800,
          dk,
          anchor: 'middle',
          face: _display,
          ls: 2.5 / 15,
        );
        cv.restore();
        cv.restore();
      }
      cv.restore();
      cv.restore();
      cv.restore();
    }
  }
}
