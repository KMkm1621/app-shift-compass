import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/pets-2.js `pets-tracker`: a pet tracker app. A round GPS tag in the brand colour
/// on a leather collar, a little satellite above. As the form fills the tag's ring of lights fills
/// segment by segment and its signal reaches up; while it sends the satellite's beam comes down;
/// when you are in the ring is whole, a home pin pops over the tag and "Tracking" shows. An error
/// drops the signal: the ring goes red and the satellite flickers.
class PetsTrackerHero extends Rig2Hero {
  const PetsTrackerHero();

  @override
  String get word => 'Tracking';
  @override
  Offset get tagAt => const Offset(150, 18);
  @override
  int get errorMs => 420;

  static const _n = 12;
  static const _off = Color(0xFF3A434F);
  static const _mt = [Color(0xFFF3F4F6), Color(0xFF8D939E)];

  static String _seg(int i) {
    const r = 38.0;
    final a0 = (i / _n) * math.pi * 2 - math.pi / 2 + .05;
    final a1 = ((i + 1) / _n) * math.pi * 2 - math.pi / 2 - .05;
    String n(double v) => f2(v).toString();
    return 'M${n(150 + r * math.cos(a0))} ${n(132 + r * math.sin(a0))}A38 38 0 0 1 ${n(150 + r * math.cos(a1))} ${n(132 + r * math.sin(a1))}';
  }

  static Paint _mtP(Rect b) => Paint()
    ..shader = svgLinear(b, Offset.zero, const Offset(1, 1), _mt, const [0, 1]);

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c, V = vivid(C).c;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final double n =
        _n *
        math.min(
          1.0,
          sp(q, .05, .84) * .92 + sp(fin, 0, .3) * .08 + (q >= .84 ? .08 : 0.0),
        );

    // the beam
    final bo = f2(
      err
          ? 0
          : math.max(send, sp(fin, 0, .2) * (1 - sp(fin, .5, 1))) *
                (t > 0 ? .7 + .3 * math.sin(t * 8) : 1),
    );
    if (bo > 0) {
      final beam = svgPath('M236 44L176 96h-52z');
      cv.drawPath(
        beam,
        Paint()
          ..shader = svgLinear(
            beam.getBounds(),
            Offset.zero,
            const Offset(0, 1),
            [a(V, 0), a(V, .45)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, bo),
      );
    }
    // the satellite (an error makes it flicker)
    cv.save();
    cv.translate(f2(240 + (t > 0 ? math.sin(t * .6) * 3 : 0)), 38);
    cv.rotate(rad(f2(-30 + (err ? 20 : 0))));
    final so = jolting(f)
        ? kf(const [1, .2, 1, .3, 1], f.err, offs: const [0, .2, .4, .6, 1])
        : 1.0;
    if (so < 1) groupAlpha(cv, so);
    svgLite(
      cv,
      '<rect x="-24" y="-6" width="18" height="12" rx="1.5" fill="#3d6fa8"/><rect x="6" y="-6" width="18" height="12" rx="1.5" fill="#3d6fa8"/><path d="M-24 0h18M6 0h18M-15-6v12M15-6v12" stroke="#a9c8ea" stroke-width=".8"/>',
    );
    rect(cv, -6, -7, 12, 14, 3, _mtP(const Rect.fromLTWH(-6, -7, 12, 14)));
    cv.drawCircle(const Offset(0, 10), 3, fillP(const Color(0xFFC9CED6)));
    if (so < 1) cv.restore();
    cv.restore();
    // the glow
    final go = f2(err ? 0.0 : .3 * sp(n, 0, _n.toDouble()) + .6 * fin);
    if (go > 0) {
      final g = ell(150, 132, 120, 90);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(V, .5), a(V, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, go),
      );
    }
    // shadow, collar
    cv.save();
    cv.clipRect(const Rect.fromLTWH(30 - 72, 191 - 10.8, 240 * 1.6, 18 * 2.2));
    cv.drawOval(
      ell(150, 200, 120, 9),
      fillP(a(black, .25))..maskFilter = blur(6),
    );
    cv.restore();
    cv.drawPath(
      svgPath('M10 150q140-40 280 0v30q-140-40-280 0z'),
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTRB(10, 130, 290, 180),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF9A6438), Color(0xFF7A4A26), Color(0xFF55321A)],
          const [0, .5, 1],
        ),
    );
    cv.drawPath(
      dashPath(
        svgPath('M10 154q140-40 280 0M10 176q140-40 280 0'),
        const [4, 3],
        0,
        unit: null,
      ),
      strokeP(a(const Color(0xFFE2B98E), .7), 1.3),
    );
    cv.drawPath(svgPath('M10 150q140-40 280 0'), strokeP(a(wh, .2), 2));
    rect(cv, 124, 160, 52, 16, 5, _mtP(const Rect.fromLTWH(124, 160, 52, 16)));
    // the tag
    cv.drawCircle(
      const Offset(152, 136),
      52,
      fillP(a(black, .3))..maskFilter = blur(6),
    );
    final puck = Rect.fromCircle(center: const Offset(150, 132), radius: 50);
    cv.drawCircle(
      const Offset(150, 132),
      50,
      Paint()
        ..shader = svgRadial(
          puck,
          const Offset(.38, .3),
          .8,
          [mixc(P, 60, wh), P, mixc(P, 55, black)],
          const [0, .6, 1],
        ),
    );
    cv.drawCircle(const Offset(150, 132), 50, strokeP(a(wh, .35), 1.5));
    final face = Rect.fromCircle(center: const Offset(150, 132), radius: 32);
    cv.drawCircle(
      const Offset(150, 132),
      32,
      Paint()
        ..shader = svgRadial(
          face,
          const Offset(.4, .35),
          .8,
          const [Color(0xFF2C3440), Color(0xFF151A21)],
          const [0, 1],
        ),
    );
    for (var i = 0; i < _n; i++) {
      final k = sp(n, i.toDouble(), i + .6);
      final col = err
          ? (i < n ? C.error : _off)
          : k > .5
          ? (fin > .3 ? C.ok : V)
          : _off;
      cv.drawPath(svgPath(_seg(i)), roundP(col, 5));
    }
    final pawC = fin > .3
        ? C.ok
        : err
        ? C.error
        : (n > 0 ? V : _off);
    cv.save();
    cv.translate(150, 134);
    final pp = fillP(pawC);
    cv.drawOval(ell(0, 4, 7, 5.6), pp);
    for (final (x, y) in const [
      (-7.0, -4.0),
      (-2.4, -8.0),
      (2.4, -8.0),
      (7.0, -4.0),
    ]) {
      cv.drawCircle(Offset(x, y), 2.8, pp);
    }
    cv.restore();
    cv.drawPath(svgPath('M118 104a46 46 0 0 1 36-18'), roundP(a(wh, .45), 4));
    // the signal
    for (var i = 0; i < 3; i++) {
      final lit = sp(q, .2 + i * .22, .3 + i * .22);
      final wave = t > 0 ? .55 + .45 * math.sin(t * 4 - i) : 1.0;
      final o = f2(err ? (i == 0 ? .4 : 0) : lit * wave * (1 - fin));
      if (o <= 0) continue;
      final r = 26 + i * 14;
      cv.drawPath(
        svgPath('M${132 - i * 10} ${70 - i * 8}a$r $r 0 0 1 ${36 + i * 20} 0'),
        roundP(a(err ? C.error : V, o), 3),
      );
    }
    // the home pin
    final p = sp(fin, .3, .8), po = f2(math.min(1.0, p * 3));
    if (po > 0) {
      cv.save();
      cv.translate(0, f2(-20 * (1 - back(p))));
      groupAlpha(cv, po);
      cv.translate(150, 60);
      cv.drawPath(
        svgPath('M0 20c-4-8-16-14-16-27a16 16 0 0 1 32 0c0 13-12 19-16 27z'),
        fillP(C.ok),
      );
      cv.drawPath(svgPath('M-7-8l7-6 7 6v8h-14z'), fillP(wh));
      cv.drawRect(const Rect.fromLTWH(-2, -4, 4, 4), fillP(C.ok));
      cv.restore();
      cv.restore();
    }
  }
}
