import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'hs_util.dart';

/// heroes/motifs/homeservices.js `homeservices-window`: a four-pane window seen from inside, the
/// glass filmed with grime (feTurbulence) and a garden behind it. Each field you fill pulls a
/// squeegee in the brand colour down one pane; while it sends suds rise from the spray bottle;
/// when you are in glints flash across the glass and a "Spotless" pill pops. An error smears a
/// streak back on and rattles the window.
class HomeservicesWindowHero extends AuVectorHero {
  const HomeservicesWindowHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _panes = [
    (82.0, 42.0, .3),
    (153.0, 42.0, .45),
    (82.0, 113.0, .6),
    (153.0, 113.0, .75),
  ];
  static const double _pw = 65, _ph = 65;
  static const _glints = [
    (106.0, 68.0, 1.3),
    (192.0, 138.0, 1.0),
    (176.0, 62.0, .8),
    (116.0, 152.0, .9),
  ];

  // the grime: feTurbulence fractalNoise .035 .06, 3 octaves, seed 4 → feColorMatrix (alpha
  // 1.6 a − .45, colour .55 .48 .36 in linearRGB) over the glass rect (80 40 140 140)
  static ui.Vertices? _grime;
  static ui.Vertices get grime => _grime ??= () {
    final tb = Turbulence(4);
    final rgb = Color.from(
      alpha: 1,
      red: linToSrgb(.55),
      green: linToSrgb(.48),
      blue: linToSrgb(.36),
    );
    return noiseMesh(
      const Rect.fromLTWH(80, 40, 140, 140),
      1,
      rgb,
      (x, y) => 1.6 * tb.fractal(3, x, y, .035, .06, 3) - .45,
    );
  }();

  static Paint _sun(Rect r) => Paint()
    ..shader = svgRadial(
      r,
      const Offset(.5, .5),
      .5,
      const [Color(0xFFFFF8D8), Color(0xCCFFF1B8), Color(0x00FFF1B8)],
      const [0, .4, 1],
    );

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final P = C.primary;
    final frame = mixc(P, 10, const Color(0xFFFBFAF6));
    final frameD = mixc(P, 22, const Color(0xFFD9D5CB));
    const white = Color(0xFFFFFFFF);
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .65);
    final done = sp(q, .94, 1);
    final err = bad != null && !off;

    // glow and shadow
    if (done > 0) {
      final g = ell(150, 110, 140, 100);
      cv.drawOval(g, _sun(g)..color = Color.fromRGBO(0, 0, 0, .9 * done));
    }
    cv.drawOval(
      ell(150, 214, 104, 8),
      fillP(a(const Color(0xFF000000), .16))..maskFilter = blur(5),
    );

    // the window (an error rattles it)
    cv.save();
    if (jolting(f)) {
      cv.translate(kf(const [0, -4, 4, -2, 0], f.err), 0);
    }
    rect(cv, 66, 26, 168, 168, 6, fillP(frameD));
    rect(cv, 70, 30, 160, 160, 4, fillP(frame));
    // the glass
    cv.save();
    final glass = Path();
    for (final (x, y, _) in _panes) {
      glass.addRect(Rect.fromLTWH(x, y, _pw, _ph));
    }
    cv.clipPath(glass);
    const sky = Rect.fromLTWH(80, 40, 140, 140);
    cv.drawRect(
      sky,
      Paint()
        ..shader = svgLinear(
          sky,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF7FBFE9), Color(0xFFCFE9F7), Color(0xFFE9F5FB)],
          const [0, .7, 1],
        ),
    );
    final sun = ell(196, 62, 34, 34);
    cv.drawOval(sun, _sun(sun));
    cv.drawCircle(const Offset(196, 62), 9, fillP(const Color(0xFFFFFBE6)));
    cv.drawPath(
      svgPath('M80 150c26-18 52-20 78-10s44 2 62-8v48H80z'),
      fillP(const Color(0xFF9FD08A)),
    );
    cv.drawPath(
      svgPath('M80 164c30-12 70-14 140-4v20H80z'),
      fillP(const Color(0xFF7CBD6B)),
    );
    cv.drawRect(
      const Rect.fromLTWH(114, 122, 5, 26),
      fillP(const Color(0xFF8A6446)),
    );
    cv.drawCircle(const Offset(116, 114), 15, fillP(const Color(0xFF5FA85A)));
    cv.drawCircle(const Offset(110, 110), 9, fillP(const Color(0xFF78BD6C)));
    cv.drawPath(
      svgPath('M98 70c6-4 12-4 16 0M108 64c4-3 9-3 12 0'),
      roundP(a(white, .85), 2),
    );
    // the grime, masked off where the squeegee has been (mask hwiM: black rects grow down each pane)
    cv.saveLayer(sky, Paint());
    cv.drawRect(sky, fillP(a(const Color(0xFFB7A98C), .38)));
    groupAlpha(cv, .95);
    cv.drawVertices(grime, BlendMode.dst, Paint());
    cv.restore();
    for (final (x, y, at) in _panes) {
      final e = eo(sp(q, at - .08, at));
      if (e > 0) {
        cv.drawRect(
          Rect.fromLTWH(x - 1, y - 1, _pw + 2, (_ph + 2) * e),
          Paint()..blendMode = BlendMode.clear,
        );
      }
    }
    cv.restore();
    // the smear (an error draws it on over 300 ms)
    if (err) {
      final sm = svgPath('M86 132c20 6 30-10 52-2s26 14 48 4 22-6 30 0');
      final p = jolting(f) ? kEase.transform(sub(f.err, 300, errorMs)) : 1.0;
      final path = p >= 1
          ? sm
          : dashPath(sm, [300 * p, 300 * (1 - p)], 0, unit: null);
      cv.drawPath(path, roundP(a(const Color(0xFF9C8B6C), .75), 9));
    }
    // the shine (you're in)
    final so = math.sin(math.pi * done);
    if (so > 0) {
      cv.save();
      skewX(cv, -20);
      final r = Rect.fromLTWH(-20 + 280 * eo(done), 30, 40, 170);
      cv.drawRect(
        r,
        Paint()
          ..shader = svgLinear(
            r,
            Offset.zero,
            const Offset(1, 0),
            const [Color(0x00FFFFFF), Color(0xBFFFFFFF), Color(0x00FFFFFF)],
            const [0, .5, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, so),
      );
      cv.restore();
    }
    cv.drawPath(
      svgPath('M82 42h136v22c-50 8-90 4-136-6z'),
      fillP(a(white, .12)),
    );
    cv.restore();
    // mullions and the frame line
    cv.drawRect(const Rect.fromLTWH(147, 40, 6, 140), fillP(frame));
    cv.drawRect(const Rect.fromLTWH(80, 107, 140, 6), fillP(frame));
    cv.drawRect(const Rect.fromLTWH(147, 40, 1.2, 140), fillP(frameD));
    cv.drawRect(const Rect.fromLTWH(80, 112, 140, 1.2), fillP(frameD));
    cv.drawRect(sky, strokeP(frameD, 2));
    // the glints
    final go = done * (still ? 1 : .75 + .25 * math.sin(t * 3));
    if (go > 0) {
      groupAlpha(cv, go);
      final star = svgPath(
        'M0-12C1-3 3-1 12 0 3 1 1 3 0 12-1 3-3 1-12 0-3-1-1-3 0-12z',
      );
      void each(void Function() draw) {
        for (final (i, (x, y, s)) in _glints.indexed) {
          final k = back(sp(done, i * .15, i * .15 + .5));
          cv.save();
          cv.translate(x, y);
          cv.scale(s * k);
          draw();
          cv.restore();
        }
      }

      // feDropShadow 0 0 2.2 in the brand colour (.9), under the white stars
      each(() {
        cv.drawPath(star, fillP(a(P, .9))..maskFilter = blur(2.2 / 1));
      });
      each(() => cv.drawPath(star, fillP(white)));
      cv.restore();
    }
    // the sill
    cv.drawPath(svgPath('M54 194h192l-6 12H60z'), fillP(frameD));
    rect(cv, 50, 188, 200, 8, 3, fillP(frame));
    // the plant
    cv.save();
    cv.translate(78, 160);
    cv.drawPath(svgPath('M-8 6h16l-2 22h-12z'), fillP(const Color(0xFFC9774E)));
    rect(cv, -10, 2, 20, 6, 2, fillP(const Color(0xFFB0613C)));
    cv.drawPath(
      svgPath(
        'M0 3c-2-12-12-16-16-14 2 8 8 12 16 14zM0 3c1-14 10-22 15-20-1 9-7 16-15 20zM0 3c0-10 0-18 2-24 4 6 3 16-2 24z',
      ),
      fillP(const Color(0xFF4F9A55)),
    );
    cv.restore();
    // the spray bottle and its suds
    cv.save();
    cv.translate(224, 150);
    final bot = svgPath('M-9 8h18l2 30h-22z');
    cv.drawPath(
      bot,
      Paint()
        ..shader = svgLinear(
          bot.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          [
            mixc(P, 75, const Color(0xFF000000)),
            P,
            mixc(P, 65, white),
            mixc(P, 85, const Color(0xFF000000)),
          ],
          const [0, .35, .6, 1],
        ),
    );
    rect(cv, -6, 0, 12, 9, 2, fillP(const Color(0xFFE9E7E1)));
    cv.drawPath(
      svgPath('M-4 0v-6h14l2 4h-8v2z'),
      fillP(const Color(0xFFD7D4CC)),
    );
    rect(cv, -6, 18, 12, 10, 2, fillP(a(white, .85)));
    final busy = q > .2 && q < .94 ? 1.0 : 0.0;
    if (!still && busy > 0) {
      for (var i = 0; i < 4; i++) {
        final fr = (t * .35 + i * .25) % 1;
        final o = math.sin(math.pi * fr) * .9;
        if (o <= 0) continue;
        final c = Offset(-6 + i * 4 + math.sin(t * 2 + i) * 3, -4 - fr * 34);
        final r = 2.5 + (i % 2) * 1.6;
        groupAlpha(cv, o);
        cv.drawCircle(c, r, fillP(white));
        cv.drawCircle(c, r, strokeP(a(P, .35), 1));
        cv.restore();
      }
    }
    cv.restore();
    cv.restore(); // the window

    // the squeegee rides the wet edge
    var sx = 122.0, sy = 181.0, ang = 180.0;
    for (final (x, y, at) in _panes) {
      final k = sp(q, at - .08, at), e = eo(k);
      if (k > 0) {
        sx = x + _pw / 2;
        sy = y + _ph * e + 2;
        ang = 0;
      }
    }
    if (q < .22) {
      sx = 122;
      sy = 181;
      ang = 180;
    }
    final lift = sp(q, .86, .9), bob = math.sin(t * 1.4) * 1.5;
    if (done < 1) {
      cv.save();
      cv.translate(sx + 40 * done, sy - 10 * lift + bob - 30 * eo(done));
      cv.rotate(rad(ang - 10 * lift));
      groupAlpha(cv, 1 - done);
      cv.save();
      cv.rotate(rad(32));
      const h = Rect.fromLTWH(-3.5, 0, 7, 44);
      cv.drawRRect(
        rr(-3.5, 0, 7, 44, 3.5),
        Paint()
          ..shader = bboxLinear(
            h,
            0,
            0,
            1,
            1,
            [mixc(P, 70, white), P, mixc(P, 70, const Color(0xFF000000))],
            const [0, .5, 1],
          ),
      );
      rect(cv, -4.5, 36, 9, 12, 3, fillP(mixc(P, 60, const Color(0xFF000000))));
      cv.restore();
      rect(cv, -33, -6, 66, 7, 2, fillP(const Color(0xFFD9DDE2)));
      rect(cv, -33, -1, 66, 4, 1.5, fillP(const Color(0xFF2E3136)));
      rect(cv, -33, -6, 66, 2, 1, fillP(a(white, .7)));
      cv.restore();
      cv.restore();
    }

    okPill(cv, C, 'Spotless', 150, 14, done);
    errPill(cv, f, 150, 14, errorMs);
    if (off) cv.restore();
  }
}
