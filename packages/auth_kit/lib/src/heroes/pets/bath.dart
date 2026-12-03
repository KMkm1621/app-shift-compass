import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/pets-2.js `pets-bath`: a pet grooming app, signed in by phone. A fluffy white dog
/// in a claw-foot tub in the brand colour. The number works up the lather, bubble by bubble; the
/// code rinses it off under the shower. When you are in the dog is fluffed, a bow lands on its
/// head, sparkles pop and "So fresh" shows. An error flattens its ears and leaves the suds grey.
class PetsBathHero extends Rig2Hero {
  const PetsBathHero();

  @override
  String get word => 'So fresh';
  @override
  Offset get tagAt => const Offset(150, 20);
  @override
  int get errorMs => 380;

  static const _foam = [
    [96.0, 122.0, 11.0],
    [114.0, 116.0, 13.0],
    [134.0, 120.0, 10.0],
    [166.0, 120.0, 11.0],
    [186.0, 116.0, 13.0],
    [204.0, 122.0, 10.0],
    [80.0, 128.0, 8.0],
    [220.0, 128.0, 8.0],
    [150.0, 124.0, 9.0],
    [124.0, 128.0, 9.0],
    [176.0, 128.0, 9.0],
  ];
  static const _fu = [Color(0xFFFFFFFF), Color(0xFFF1EEE9), Color(0xFFD6D1C9)];
  static const _ch = [Color(0xFF8D939E), Color(0xFFF4F6F9), Color(0xFF7D838F)];
  static const _tub =
      'M44 128h212q6 0 5 6l-8 34q-6 22-30 22H77q-24 0-30-22l-8-34q-1-6 5-6z';

  /// `fluff(cx, cy, r, n)`: n puffs round a centre circle, each with its own fur gradient.
  static void _fluff(Canvas cv, double cx, double cy, double r, int n) {
    void puff(double x, double y, double rr) {
      final b = Rect.fromCircle(center: Offset(x, y), radius: rr);
      cv.drawCircle(
        Offset(x, y),
        rr,
        Paint()
          ..shader = svgRadial(b, const Offset(.4, .3), .8, _fu, const [
            0,
            .7,
            1,
          ]),
      );
    }

    for (var i = 0; i < n; i++) {
      final an = i / n * math.pi * 2;
      puff(
        f2(cx + math.cos(an) * r),
        f2(cy + math.sin(an) * r * .9),
        f2(r * .42),
      );
    }
    puff(cx, cy, r);
  }

  static Paint _chP(Rect b) => Paint()
    ..shader = svgLinear(b, Offset.zero, const Offset(1, 0), _ch, const [
      0,
      .4,
      1,
    ]);

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final err = bad != null && bad != 'offline';
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final lather = _foam.length * sp(q, .03, .45),
        rinse = err ? 0.0 : sp(q, .5, .85);

    // shadow (clipped to its filter region)
    cv.save();
    cv.clipRect(const Rect.fromLTWH(46 - 62.4, 196 - 9.6, 208 * 1.6, 16 * 2.2));
    cv.drawOval(
      ell(150, 204, 104, 8),
      fillP(a(black, .22))..maskFilter = blur(5),
    );
    cv.restore();
    // the shower
    final pipe = svgPath('M244 26h-22q-8 0-8 8v6');
    cv.drawPath(
      pipe,
      roundP(black, 5)..shader = _chP(tightBounds(pipe)).shader,
    );
    cv.save();
    cv.translate(214, 46);
    cv.rotate(rad(-24));
    final hd = svgPath('M-14-6h28l-4 12h-20z');
    cv.drawPath(hd, _chP(hd.getBounds()));
    cv.drawOval(ell(0, 6, 10, 2.4), fillP(const Color(0xFF9AA0AA)));
    cv.restore();
    // the water
    final wo = f2(rinse > 0 && rinse < 1 ? 1 : sp(q, .48, .5) * (1 - rinse));
    if (wo > 0) {
      groupAlpha(cv, wo);
      for (var i = 0; i < 5; i++) {
        final p = svgPath('M${200 + i * 5} 58l${-14 - i * 3} 44');
        cv.drawPath(
          dashPath(p, [6, f2(4.0 + i)], f2(t > 0 ? -t * 60 : 0), unit: null),
          roundP(const Color(0xFF9FD3F2), 2.2),
        );
      }
      cv.restore();
    }

    // the dog (an error drops it)
    cv.save();
    if (jolting(f)) {
      cv.translate(
        0,
        kf(const [0, 6, -1, 0], f.err, offs: const [0, .3, .7, 1]),
      );
    }
    final droop = err ? 1.0 : 0.0;
    for (final (side, x) in const [(-1.0, 120.0), (1.0, 180.0)]) {
      cv.save();
      cv.translate(f2(side * 6 * droop), f2(12 * droop));
      cv.translate(x, 84);
      cv.rotate(rad(f2(side * 14 * droop)));
      _fluff(cv, 0, 0, 13, 7);
      cv.restore();
    }
    // the head
    final shake = fin > 0 && fin < .5 && t > 0
        ? math.sin(t * 40) * 4 * (1 - fin * 2)
        : 0.0;
    cv.save();
    cv.translate(150, 110);
    cv.rotate(rad(f2(shake + (t > 0 && !err ? math.sin(t * 1.3) * 1.5 : 0))));
    cv.scale(f2(1 + .06 * eo(fin)));
    cv.translate(-150, -110);
    _fluff(cv, 150, 80, 28, 10);
    cv.drawOval(ell(150, 98, 15, 11), fillP(const Color(0xFFFBFAF7)));
    const eyeC = Color(0xFF24201C);
    cv.drawCircle(const Offset(139, 84), 3.6, fillP(eyeC));
    cv.drawCircle(const Offset(161, 84), 3.6, fillP(eyeC));
    cv.drawCircle(const Offset(140.2, 82.8), 1.2, fillP(wh));
    cv.drawCircle(const Offset(162.2, 82.8), 1.2, fillP(wh));
    if (err) {
      cv.drawPath(
        svgPath('M134 76l8 3M166 76l-8 3'),
        roundP(const Color(0xFF6B6157), 1.6),
      );
    }
    cv.drawOval(ell(150, 93, 4.6, 3.4), fillP(eyeC));
    cv.drawOval(ell(148.6, 92, 1.4, .9), fillP(a(wh, .6)));
    cv.drawPath(
      svgPath(err ? 'M145 102q5-3 10 0' : 'M145 100q5 4 10 0'),
      roundP(eyeC, 1.6),
    );
    final to = f2(sp(fin, .3, .6));
    if (to > 0) {
      cv.drawPath(
        svgPath('M147 101q3 8 6 0z'),
        fillP(a(const Color(0xFFF08A9A), to)),
      );
    }
    final b = sp(fin, .4, .8);
    final bo = f2(math.min(1, b * 3));
    if (bo > 0) {
      cv.save();
      cv.translate(150, f2(52 - 18 * (1 - eo(b))));
      cv.rotate(rad(f2(-12 + 6 * b)));
      cv.scale(f2(.6 + .4 * back(b)));
      groupAlpha(cv, bo);
      cv.drawPath(svgPath('M0 0l-14-8v16zM0 0l14-8v16z'), fillP(P));
      cv.drawCircle(Offset.zero, 4, fillP(mixc(P, 70, black)));
      cv.drawPath(svgPath('M-12-6l8 4'), strokeP(a(wh, .5), 1.4));
      cv.restore();
      cv.restore();
    }
    cv.restore(); // head
    _fluff(cv, 122, 124, 7, 6);
    _fluff(cv, 178, 124, 7, 6);
    cv.restore(); // dog

    // the foam
    for (final (i, fo) in _foam.indexed) {
      final (x, y, r) = (fo[0], fo[1], fo[2]);
      final k =
          sp(lather, i.toDouble(), i + 1.0) *
          (1 - sp(rinse, i / _foam.length * .8, i / _foam.length * .8 + .25));
      final o = f2(math.min(1, k * 2));
      if (o <= 0) continue;
      final bob = t > 0 ? math.sin(t * 2.4 + i) * 1.2 : 0.0;
      cv.save();
      cv.translate(x, f2(y + bob - 6 * k));
      cv.scale(f2(.3 + .7 * back(k)));
      if (err) {
        filterLayer(cv, chainM(grayscaleM(1), brightnessM(.85)), o);
      } else {
        groupAlpha(cv, o);
      }
      final bb = Rect.fromCircle(center: Offset.zero, radius: r);
      cv.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = svgRadial(
            bb,
            const Offset(.35, .3),
            .7,
            const [Color(0xFFFFFFFF), Color(0xFFEEF6FB), Color(0xFFC9DCEA)],
            const [0, .7, 1],
          ),
      );
      cv.drawCircle(Offset(-r * .35, -r * .35), r * .25, fillP(wh));
      cv.restore();
      cv.restore();
    }

    // the tub
    final tub = svgPath(_tub), tb = tightBounds(tub);
    cv.drawPath(
      tub,
      Paint()
        ..shader = svgLinear(
          tb,
          Offset.zero,
          const Offset(0, 1),
          [mixc(P, 70, wh), P, mixc(P, 62, black)],
          const [0, .5, 1],
        ),
    );
    cv.drawPath(
      tub,
      Paint()
        ..shader = svgLinear(
          tb,
          Offset.zero,
          const Offset(1, 0),
          const [Color(0x47FFFFFF), Color(0x00FFFFFF), Color(0x26000000)],
          const [0, .3, 1],
        ),
    );
    rect(cv, 38, 124, 224, 9, 4.5, fillP(const Color(0xFFFBFAF7)));
    rect(cv, 38, 124, 224, 3, 1.5, fillP(wh));
    for (final x in const [86.0, 214.0]) {
      final ft = svgPath('M${x - 6} 186q-2 10-8 12h16q-4-4-2-12z');
      cv.drawPath(ft, _chP(ft.getBounds()));
    }
    // sparkles
    for (final (i, s) in const [
      (96.0, 60.0, 1.0),
      (212.0, 92.0, .8),
      (74.0, 108.0, .7),
    ].indexed) {
      final (x, y, k) = s;
      final o = f2(
        sp(fin, .4 + i * .15, .7 + i * .1) *
            (t > 0 ? .6 + .4 * math.sin(t * 4 + i) : 1),
      );
      if (o <= 0) continue;
      final p = Path()
        ..moveTo(x, y - 8 * k)
        ..relativeLineTo(2 * k, 6 * k)
        ..relativeLineTo(6 * k, 2 * k)
        ..relativeLineTo(-6 * k, 2 * k)
        ..relativeLineTo(-2 * k, 6 * k)
        ..relativeLineTo(-2 * k, -6 * k)
        ..relativeLineTo(-6 * k, -2 * k)
        ..relativeLineTo(6 * k, -2 * k)
        ..close();
      cv.drawPath(p, fillP(a(mixc(P, 40, wh), o)));
    }
  }
}
