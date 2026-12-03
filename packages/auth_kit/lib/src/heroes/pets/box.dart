import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/pets-2.js `pets-box`: an adoption app. A cardboard box with a heart sticker in
/// the brand colour, flaps shut. As the form fills it wriggles, an ear pokes out, the flaps lift
/// and a beagle puppy comes up and props its paws on the edge. While it sends its tail wags; when
/// you are in it beams, tongue out, a heart pops and "Hi, friend" shows. An error sends it back
/// down, only the ears and worried eyes showing.
class PetsBoxHero extends Rig2Hero {
  const PetsBoxHero();

  @override
  String get word => 'Hi, friend';
  @override
  Offset get tagAt => const Offset(150, 14);
  @override
  int get errorMs => 340;

  static const tan = Color(0xFFC98B52),
      tanD = Color(0xFFA96C38),
      brown = Color(0xFF6B3F1F),
      white = Color(0xFFFBF7F0),
      dark = Color(0xFF24180F);

  static void _rot(Canvas cv, double deg, double cx, double cy) {
    cv.translate(cx, cy);
    cv.rotate(rad(deg));
    cv.translate(-cx, -cy);
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final q = f.q, t = f.t, bad = f.state;
    final P = solid(f.colors).c;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final k1 = sp(q, .08, .26),
        k2 = sp(q, .26, .44),
        k3 = sp(q, .44, .66),
        k4 = sp(q, .66, .84);
    final jx = jolting(f)
        ? kf(const [0, -3, 3, 0], f.err, offs: const [0, .25, .5, 1])
        : 0.0;

    // glow, shadow, the box's inside
    final go = f2(fin);
    if (go > 0) {
      final g = ell(150, 110, 140, 100);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .4), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, go),
      );
    }
    cv.save();
    cv.clipRect(const Rect.fromLTWH(52 - 60, 191 - 10.8, 200 * 1.6, 18 * 2.2));
    cv.drawOval(
      ell(152, 200, 100, 9),
      fillP(a(black, .25))..maskFilter = blur(5),
    );
    cv.restore();
    cv.drawPath(
      svgPath('M78 112l-8-12h160l-8 12z'),
      fillP(const Color(0xFF7A5426)),
    );
    // the tail
    final to = f2(err ? 0 : k4);
    if (to > 0) {
      final fast = send > 0 || fin > 0;
      final wag = t > 0 ? math.sin(t * (fast ? 16 : 6)) * (fast ? 18 : 6) : 0.0;
      cv.save();
      _rot(cv, f2(wag), 216, 112);
      groupAlpha(cv, to);
      cv.drawPath(svgPath('M216 112q22-10 26-34'), roundP(tan, 7));
      // no fill attribute: SVG fills the tip's sliver black under its white stroke
      cv.drawPath(svgPath('M240 84q2-6 1-10'), fillP(black));
      cv.drawPath(svgPath('M240 84q2-6 1-10'), roundP(white, 7));
      cv.restore();
      cv.restore();
    }
    // the puppy, inside the box
    cv.save();
    cv.clipRect(const Rect.fromLTWH(40, -20, 220, 136));
    final rise = err ? 26.0 : 70 - 26 * eo(k1) - 30 * eo(k3) - 14 * eo(k4);
    cv.translate(0, f2(rise - 4 * math.sin(math.pi * sp(fin, 0, .5))));
    cv.save();
    _rot(cv, f2(k1 > 0 && k3 < 1 ? -10 : 0), 122, 66);
    cv.drawPath(
      svgPath('M122 66q-16 4-18 26 0 14 10 16 8-2 10-20z'),
      fillP(brown),
    );
    cv.restore();
    cv.drawPath(
      svgPath('M178 66q16 4 18 26 0 14-10 16-8-2-10-20z'),
      fillP(brown),
    );
    final hd = ell(150, 74, 30, 28);
    cv.drawOval(
      hd,
      Paint()
        ..shader = svgRadial(
          hd,
          const Offset(.4, .3),
          .8,
          const [Color(0xFFDDA06A), tan, tanD],
          const [0, .7, 1],
        ),
    );
    cv.drawPath(svgPath('M150 48q-6 14-4 30h8q2-16-4-30z'), fillP(white));
    cv.drawOval(ell(150, 90, 17, 13), fillP(white));
    if (!(fin > .3)) {
      cv.drawOval(ell(138, 72, 4.4, 4.8), fillP(dark));
      cv.drawOval(ell(162, 72, 4.4, 4.8), fillP(dark));
      cv.drawCircle(const Offset(139.6, 70.2), 1.5, fillP(wh));
      cv.drawCircle(const Offset(163.6, 70.2), 1.5, fillP(wh));
    }
    if (err) {
      cv.drawPath(svgPath('M132 64l9 3M168 64l-9 3'), roundP(brown, 2));
    }
    if (fin > .3) {
      cv.drawPath(
        svgPath('M133 73q5-6 10 0M157 73q5-6 10 0'),
        roundP(dark, 2.4),
      );
    }
    cv.drawOval(ell(150, 84, 5.6, 4), fillP(dark));
    cv.drawOval(ell(148.4, 82.8, 1.8, 1), fillP(a(wh, .55)));
    cv.drawPath(svgPath('M150 88v4M144 94q6 4 12 0'), roundP(dark, 1.6));
    final tg = f2(sp(fin, .3, .6));
    if (tg > 0) {
      cv.drawPath(
        svgPath('M146 95q4 12 8 0z'),
        fillP(a(const Color(0xFFF08A9A), tg)),
      );
    }
    final po = f2(err ? 0 : k4);
    if (po > 0) {
      groupAlpha(cv, po);
      cv.drawOval(ell(128, 110, 10, 7), fillP(white));
      cv.drawOval(ell(172, 110, 10, 7), fillP(white));
      cv.drawPath(
        svgPath('M124 112v3M128 112v3M132 112v3M168 112v3M172 112v3M176 112v3'),
        strokeP(const Color(0xFFC9BFB0), 1.2),
      );
      cv.restore();
    }
    cv.restore();
    // the flaps (open) and the lid (shut)
    final cs = [const Color(0xFFB98647), const Color(0xFF94672F)];
    final fo = f2(k2);
    for (final (side, d, cx) in const [
      (-1.0, 'M78 112l-34 10 6-18 28-4z', 78.0),
      (1.0, 'M222 112l34 10-6-18-28-4z', 222.0),
    ]) {
      if (fo <= 0) break;
      cv.save();
      cv.translate(jx, 0);
      _rot(cv, f2(side * 30 * (1 - eo(k2))), cx, 112);
      final p = svgPath(d);
      cv.drawPath(
        p,
        Paint()
          ..shader = svgLinear(
            p.getBounds(),
            Offset.zero,
            const Offset(1, 0),
            cs,
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, fo),
      );
      cv.restore();
    }
    final so = f2(1 - k2);
    if (so > 0) {
      final wig = t > 0 && k1 > 0 && k2 < 1 ? math.sin(t * 18) * 1.5 : 0.0;
      cv.save();
      cv.translate(jx, f2(wig));
      groupAlpha(cv, so);
      cv.drawPath(
        svgPath('M70 100h80l-2 12H78z'),
        fillP(const Color(0xFFD9AB70)),
      );
      cv.drawPath(
        svgPath('M230 100h-80l2 12h70z'),
        fillP(const Color(0xFFCF9F63)),
      );
      cv.drawPath(
        svgPath('M150 100v12'),
        strokeP(const Color(0xFF9A6D36), 1.2),
      );
      cv.restore();
      cv.restore();
    }
    // the box
    final front = svgPath('M78 112h144l-6 82H84z');
    cv.drawPath(
      front,
      Paint()
        ..shader = svgLinear(
          front.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [Color(0xFFD6A76C), Color(0xFFC89558), Color(0xFFA87840)],
          const [0, .6, 1],
        ),
    );
    cv.drawPath(svgPath('M78 112h144'), strokeP(const Color(0xFFE8C08A), 2));
    cv.drawRect(
      const Rect.fromLTWH(130, 112, 40, 18),
      fillP(a(const Color(0xFFE8D3AE), .7)),
    );
    cv.save();
    cv.translate(150, 156);
    cv.drawCircle(Offset.zero, 17, fillP(wh));
    cv.translate(0, -1);
    cv.drawPath(
      svgPath('M0 9C-11 1-12-6-7-10c3-2 6-1 7 2 1-3 4-4 7-2 5 4 4 11-7 19z'),
      fillP(P),
    );
    cv.restore();
    cv.drawPath(
      svgPath('M96 182h30M100 176h18'),
      roundP(a(const Color(0xFF8A5F2C), .5), 2),
    );
    final h = sp(fin, .4, 1), ho = f2(math.min(1, h * 3));
    if (ho > 0) {
      cv.save();
      cv.translate(222, f2(70 - 12 * eo(h)));
      cv.scale(f2(.6 + .6 * back(h)));
      cv.drawPath(
        svgPath('M0 6C-10-1-12-8-7-12c3-2 6-1 7 2 1-3 4-4 7-2 5 4 3 11-7 18z'),
        fillP(a(const Color(0xFFFF5A6E), ho)),
      );
      cv.restore();
    }
  }
}
