import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/pets-2.js `pets-bowl`: a pet supplies app. A steel bowl on a mat and a bag of
/// kibble in the brand colour tipped over it. As the form fills the bag pours and the kibble piles
/// up; while it sends the bag rights itself; when you are in a bone-shaped treat lands, a cat's paw
/// reaches in and "Treat time" pops. An error spills kibble on the mat and the bag stops pouring.
class PetsBowlHero extends Rig2Hero {
  const PetsBowlHero();

  @override
  String get word => 'Treat time';
  @override
  Offset get tagAt => const Offset(150, 20);
  @override
  int get errorMs => 360;

  static const _cols = [
    Color(0xFFA8642D),
    Color(0xFF8A4F22),
    Color(0xFFC07A3C),
  ];
  static const _spill = [
    Offset(92, 186),
    Offset(104, 192),
    Offset(208, 190),
    Offset(196, 196),
    Offset(86, 196),
  ];
  static const _st = [
    Color(0xFF7F8691),
    Color(0xFFEEF1F4),
    Color(0xFFB9BFC8),
    Color(0xFF6D737D),
  ];

  /// The 34 kibble pieces (x, y, r), from the scene's seeded generator (seed 11).
  static final List<(double, double, double)> _kib = () {
    var seed = 11;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    return List.generate(34, (i) {
      final layer = i ~/ 9;
      final x = 150 + (rnd() - .5) * (92 - layer * 22);
      final y = 146 - layer * 7 - rnd() * 5;
      return (f2(x), f2(y), rnd());
    });
  }();

  static const _paw =
      '<ellipse cx="262" cy="152" rx="30" ry="5" fill="#000" opacity=".12"/><path d="M310 128h-52a13 13 0 0 0 0 26h52z" fill="#a3a8b1"/><circle cx="246" cy="131" r="6" fill="#a3a8b1"/><circle cx="242" cy="141" r="6" fill="#a3a8b1"/><circle cx="246" cy="151" r="5.4" fill="#a3a8b1"/><path d="M272 129q-4 12 0 24M288 129q-4 12 0 24M300 129q-4 12 0 24" stroke="#7d838d" stroke-width="3" fill="none" stroke-linecap="round"/><path d="M256 131h40" stroke="#fff" stroke-opacity=".35" stroke-width="3" stroke-linecap="round"/><path d="M240 136l-3 1M238 146l-3 .5" stroke="#5d636e" stroke-width="1.2" stroke-linecap="round"/>';

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final pour = sp(q, .1, .84), up = math.max(send, fin > 0 ? 1.0 : 0.0);
    final tilt = err ? 0.0 : sp(q, .04, .14) * (1 - up);

    // the mat
    final mat = ell(150, 184, 122, 26);
    cv.drawOval(
      mat,
      Paint()
        ..shader = svgRadial(
          mat,
          const Offset(.5, .5),
          .5,
          [mixc(P, 22, wh), mixc(P, 34, const Color(0xFFEEEEEE))],
          const [0, 1],
        ),
    );
    cv.drawPath(
      dashPath(Path()..addOval(mat), const [1, 5], 0, unit: null),
      roundP(mixc(P, 40, wh), 2),
    );
    if (err) {
      for (final s in _spill) {
        cv.drawOval(ell(s.dx, s.dy, 4.4, 3.4), fillP(_cols[0]));
      }
    }
    cv.save();
    cv.clipRect(const Rect.fromLTWH(82 - 42, 174 - 12, 140 * 1.6, 20 * 2.2));
    cv.drawOval(
      ell(152, 184, 70, 10),
      fillP(a(black, .2))..maskFilter = blur(4),
    );
    cv.restore();
    // the bowl
    final bodyP = svgPath('M86 140l10 36q2 6 10 6h88q8 0 10-6l10-36z');
    Paint st(Rect b) => Paint()
      ..shader = svgLinear(b, Offset.zero, const Offset(1, 0), _st, const [
        0,
        .25,
        .55,
        1,
      ]);
    cv.drawPath(bodyP, st(bodyP.getBounds()));
    final rim = ell(150, 140, 64, 18);
    cv.drawOval(rim, st(rim));
    final inn = ell(150, 141, 54, 13);
    cv.drawOval(
      inn,
      Paint()
        ..shader = svgLinear(
          inn,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF9AA1AB), Color(0xFFDFE3E8)],
          const [0, 1],
        ),
    );
    // the pile
    cv.save();
    cv.clipPath(svgPath('M86 140a64 18 0 0 0 128 0V80H86z'));
    cv.save();
    cv.translate(150, 146);
    cv.scale(1, f2(math.max(.01, pour)));
    cv.translate(-150, -146);
    cv.drawPath(svgPath('M98 146q52-30 104 0z'), fillP(_cols[1]));
    cv.restore();
    final n = _kib.length * pour;
    for (final (i, (x, y, r)) in _kib.indexed) {
      if (i >= n) break;
      cv.save();
      cv.translate(x, y);
      cv.rotate(rad(f2(r * 180)));
      cv.drawOval(ell(0, 0, 4.4, 3.4), fillP(_cols[(r * 3).floor()]));
      cv.restore();
    }
    cv.restore();
    cv.drawPath(svgPath('M86 140a64 18 0 0 0 128 0'), strokeP(a(wh, .7), 2));
    // the treat
    final tr = sp(fin, .1, .5), tro = f2(math.min(1, tr * 3));
    if (tro > 0) {
      cv.save();
      cv.translate(0, f2(-30 * (1 - back(tr))));
      groupAlpha(cv, tro);
      cv.translate(150, 118);
      cv.rotate(rad(-12));
      cv.translate(0, -3);
      final bone = svgPath(
        'M-14-3h28a4.5 4.5 0 1 1 3 6 4.5 4.5 0 1 1-3 6h-28a4.5 4.5 0 1 1-3-6 4.5 4.5 0 1 1 3-6z',
      );
      cv.drawPath(bone, fillP(const Color(0xFFF2D6A9)));
      cv.drawPath(bone, strokeP(const Color(0xFFC99A5D), 1.2));
      cv.restore();
      cv.restore();
    }
    // the stream, only while it pours
    final flowing = !err && tilt > .8 && pour > 0 && pour < 1;
    if (flowing) {
      for (var i = 0; i < 7; i++) {
        final ph = ((t > 0 ? t * 2.2 : 0) + i / 7) % 1;
        cv.drawOval(
          ell(f2(116 + 10 * ph + (i % 2) * 3), f2(84 + 52 * ph), 3.6, 2.8),
          fillP(_cols[0]),
        );
      }
    }
    // the bag
    cv.save();
    if (jolting(f)) {
      final j = kf(const [0, -4, 0], f.err, offs: const [0, .3, 1]);
      cv.translate(j, j);
    }
    cv.translate(f2(92 - 18 * up), f2(66 - 10 * up));
    cv.rotate(rad(f2(-12 + 140 * eo(tilt))));
    final bag = svgPath('M-30-42h60l4 84h-68z');
    cv.drawPath(
      bag,
      Paint()
        ..shader = svgLinear(
          bag.getBounds(),
          Offset.zero,
          const Offset(1, 1),
          [mixc(P, 70, wh), P, mixc(P, 62, black)],
          const [0, .55, 1],
        ),
    );
    svgLite(
      cv,
      '<path d="M-30-42h60l-2 8h-56z" fill="#fff" opacity=".25"/><ellipse cx="0" cy="-42" rx="29" ry="5" fill="#3a2414"/><path d="M-29-42q29 8 58 0" fill="none" stroke="#fff" stroke-opacity=".5" stroke-width="1.5"/>'
      '<path d="M-26 42h52" stroke="#000" stroke-opacity=".2" stroke-width="3"/>'
      '<circle cx="0" cy="2" r="16" fill="#fff" opacity=".92"/>',
    );
    cv.save();
    cv.translate(0, 4);
    final pp = fillP(P);
    cv.drawOval(ell(0, 3, 5.4, 4.4), pp);
    for (final (x, y) in const [
      (-5.4, -3.4),
      (-1.8, -6.4),
      (2.2, -6.4),
      (5.8, -3.4),
    ]) {
      cv.drawCircle(Offset(x, y), 2.2, pp);
    }
    cv.restore();
    rect(cv, -26, 24, 40, 5, 2.5, fillP(a(wh, .7)));
    rect(cv, -24, -40, 6, 80, 3, fillP(a(wh, .18)));
    cv.restore();
    // the paw
    final pw = sp(fin, .4, .8), pwo = f2(math.min(1, pw * 3));
    if (pwo > 0) {
      cv.save();
      cv.translate(f2(70 * (1 - eo(pw))), 0);
      groupAlpha(cv, pwo);
      svgLite(cv, _paw);
      cv.restore();
      cv.restore();
    }
    // the heart
    final h = sp(fin, .6, 1), ho = f2(math.min(1, h * 3));
    if (ho > 0) {
      cv.save();
      cv.translate(222, f2(108 - 12 * eo(h)));
      cv.scale(f2(.6 + .5 * back(h)));
      cv.drawPath(
        svgPath('M0 6C-10-1-12-8-7-12c3-2 6-1 7 2 1-3 4-4 7-2 5 4 3 11-7 18z'),
        fillP(a(const Color(0xFFFF5A6E), ho)),
      );
      cv.restore();
    }
  }
}
