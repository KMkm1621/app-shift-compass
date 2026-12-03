import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel-2.js `travel-stamps`: an open passport and a rubber stamp in the brand
/// colour. Each step of the form brings it down on a new country (a round entry stamp .2, a dated
/// box .4, a mountain hexagon .6, a sun .8); sending, it rises high, freshly inked; you're in when
/// it slams the brand's signal mark and the pages jump ("Connected"). An error lifts it away and
/// leaves a smudge; offline, grey.
class TravelStampsHero extends AuVectorHero {
  const TravelStampsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const _inks = ['#2f5fb3', '#b2453a', '#2f7d58', '#7a4bb7'];
  static const _pos = [
    (96.0, 92.0, -12.0),
    (108.0, 152.0, 8.0),
    (182.0, 78.0, 10.0),
    (238.0, 164.0, -6.0),
  ];
  static const _fin = (206.0, 124.0);
  static const _at = [.2, .4, .6, .8];
  static const _pageL = 'M36 50Q92 40 150 48V190Q92 182 36 192Z',
      _pageR = 'M264 50Q208 40 150 48V190Q208 182 264 192Z';

  /// A point on the page (the book is turned −4° about 150 120).
  static (double, double) _onPage(double x, double y) {
    const a = -4 * math.pi / 180;
    final dx = x - 150, dy = y - 120;
    return (
      150 + dx * math.cos(a) - dy * math.sin(a),
      120 + dx * math.sin(a) + dy * math.cos(a),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, bad = f.state;
    final off = bad == 'offline', stop = bad != null && !off;
    final done = stop ? 0.0 : sp(f.q, .94, 1);
    group(
      canvas,
      opacity: off ? .7 : 1,
      filter: off ? CssFx.of([CssFx.grayscale(1)]) : null,
      () {
        _scene(canvas, f, C, stop, done);
        tagOk2(canvas, C, 'Connected', 150, 16, sp(done, .35, 1));
        tagErr2(canvas, f, 150, 16, errorMs);
      },
    );
  }

  void _scene(
    Canvas canvas,
    AuHeroFrame f,
    AuColors C,
    bool stop,
    double done,
  ) {
    final q = f.q, t = f.t, still = f.t == 0;
    final V = hx(vividHex(C)), deep = deepOf(C);
    final coverHex = [
      C.hex['band']!,
      C.hex['primary']!,
    ].where((x) => lumHex(x) < .35 && chromaHex(x) > .2).firstOrNull;
    final cover = coverHex != null ? hx(coverHex) : cmix(V, .45, hx('#161427'));

    canvas.drawOval(ell(150, 208, 122, 9), blurred(fillP(_k, .22), 5));
    // the passport (jolt: a slam that misses)
    canvas.save();
    if (erring(f)) {
      final e = sub(f, 400, 400);
      canvas.translate(
        kf(e, const [(0, 0), (.3, -3), (.65, 1), (1, 0)]),
        kf(e, const [(0, 0), (.3, 5), (.65, -1), (1, 0)]),
      );
    }
    final jump = done > .3 ? math.sin(math.pi * sp(done, .3, .55)) : 0.0;
    rotateAbout(canvas, -4, 150, 120);
    canvas.translate(0, 2.5 * jump);
    canvas.save();
    canvas.translate(0, 6);
    canvas.drawPath(
      svgPath(
        'M30 52Q90 40 150 50Q210 40 270 52V196Q210 186 150 196Q90 186 30 196Z',
      ),
      fillP(cover),
    );
    canvas.restore();
    final pg = [(0.0, hx('#fbf8f0')), (1.0, hx('#ece6d7'))];
    for (final d in const [_pageL, _pageR]) {
      canvas.drawPath(svgPath(d), shaderP(lin(svgBox(d), 0, 0, 1, 1, pg)));
    }
    // the guilloche (a 24 × 10 pattern of waves, user space)
    final gp = strokeP(V, .8, a: .16);
    for (final d in const [_pageL, _pageR]) {
      canvas.save();
      canvas.clipPath(svgPath(d));
      final b = svgBox(d);
      for (var j = (b.top / 10).floor(); j <= (b.bottom / 10).ceil(); j++) {
        for (var i = (b.left / 24).floor(); i <= (b.right / 24).ceil(); i++) {
          canvas.save();
          canvas.translate(i * 24.0, j * 10.0);
          canvas.drawPath(svgPath('M0 5q6-5 12 0t12 0'), gp);
          canvas.restore();
        }
      }
      canvas.restore();
    }
    final fold = const Rect.fromLTWH(132, 44, 36, 150);
    canvas.drawRect(
      fold,
      shaderP(
        lin(fold, 0, 0, 1, 0, const [
          (0, Color(0x00000000)),
          (.5, Color(0x29000000)),
          (1, Color(0x00000000)),
        ]),
      ),
    );
    canvas.drawPath(svgPath('M150 48V190'), strokeP(_k, 1, a: .12));

    // the marks (the HTML roughens them with feTurbulence; here a flat .88 stands in for its mean)
    group(canvas, opacity: .88, () {
      for (var i = 0; i < 4; i++) {
        final k = sp(q, _at[i] - .015, _at[i]);
        if (k <= 0) continue;
        final (x, y, r) = _pos[i];
        canvas.save();
        scaleAbout(canvas, 1.12 - .12 * k, 1.12 - .12 * k, x, y);
        group(canvas, opacity: k, () {
          canvas.translate(x, y);
          canvas.rotate(r * math.pi / 180);
          _stamp(canvas, i, hx(_inks[i]));
        });
        canvas.restore();
      }
      final fk = sp(done, .3, .4);
      if (fk > 0) {
        final (x, y) = _fin;
        canvas.save();
        scaleAbout(canvas, 1.15 - .15 * fk, 1.15 - .15 * fk, x, y);
        group(canvas, opacity: fk, () {
          canvas.translate(x, y);
          canvas.rotate(-8 * math.pi / 180);
          canvas.drawCircle(Offset.zero, 27, strokeP(deep, 3));
          canvas.drawCircle(Offset.zero, 22, strokeP(deep, 1.2));
          for (final r in const [7.0, 13.0, 19.0]) {
            final d = r * .707;
            canvas.drawPath(
              svgPath('M${-d} ${10 - d}A$r $r 0 0 1 $d ${10 - d}'),
              strokeP(deep, 3.2, cap: StrokeCap.round),
            );
          }
          canvas.drawCircle(const Offset(0, 11), 3.4, fillP(deep));
        });
        canvas.restore();
      }
      if (stop) {
        final (x, y) = _fin;
        canvas.save();
        rotateAbout(canvas, -20, x, y);
        canvas.drawOval(ell(x, y, 20, 9), fillP(C.error, .35));
        canvas.restore();
      }
    });
    canvas.drawPath(svgPath('M36 50Q92 40 150 48'), strokeP(_w, 1.5, a: .8));
    canvas.restore();

    // the stamp
    var n = _at.indexWhere((a) => q < a);
    if (n < 0) n = 4;
    final target = n < 4 ? (_pos[n].$1, _pos[n].$2) : _fin;
    final prev = n > 0
        ? (_pos[n - 1].$1, _pos[n - 1].$2)
        : (_pos[0].$1, _pos[0].$2);
    final k = n < 4 ? sp(q, n > 0 ? _at[n - 1] : 0, _at[n]) : sp(q, .8, .94);
    final glide = eo(sp(k, 0, .55));
    final (tx, ty) = _onPage(
      lerp(prev.$1, target.$1, glide),
      lerp(prev.$2, target.$2, glide),
    );
    final press = n < 4 ? math.max(0.0, sp(k, .78, 1)) : 0.0;
    var hover = n < 4
        ? 22 * (1 - press) + 10 * (1 - glide) * math.sin(math.pi * glide)
        : 30 * sp(q, .8, .9);
    var x = tx, y = ty;
    if (n == 4) hover = hover * (1 - sp(done, 0, .35));
    if (stop) {
      x = 262;
      y = 150;
      hover = 34;
    }
    final bob = stop || still ? 0.0 : 2 * math.sin(t * 2.2);
    var sx = x,
        sy = y,
        liftY = -hover - (n == 4 && done < .35 ? bob : 0),
        liftR = stop ? 18.0 : 0.0;
    var shA = .28 - hover / 200;
    final shRx = 16 + hover / 6;
    if (done > .4) {
      final a = eo(sp(done, .4, 1));
      sx = x + 52 * a;
      sy = y + 30 * a;
      liftY = -30 * a;
      liftR = 14 * a;
      shA = .28 - 30 * a / 200;
    }
    canvas.save();
    canvas.translate(sx, sy);
    canvas.drawOval(ell(0, 0, shRx, 7), blurred(fillP(_k, shA), 5));
    canvas.translate(0, liftY);
    canvas.rotate(liftR * math.pi / 180);
    canvas.drawRRect(rrect(-19, -14, 38, 12, 3), fillP(hx('#2a2b31')));
    canvas.drawRRect(rrect(-19, -14, 38, 4, 2), fillP(_w, .18));
    final hr = const Rect.fromLTWH(-16, -24, 32, 11);
    canvas.drawRRect(
      RRect.fromRectAndRadius(hr, const Radius.circular(3)),
      shaderP(
        lin(hr, 0, 0, 1, 0, [
          (0, cmix(V, .7, _k)),
          (.4, cmix(V, .8, _w)),
          (1, cmix(V, .75, _k)),
        ]),
      ),
    );
    final wood = [
      (0.0, hx('#8a5a34')),
      (.45, hx('#c88f5c')),
      (1.0, hx('#7a4d2b')),
    ];
    const handle = 'M-5 -24q-3-14 0-26h10q3 12 0 26z';
    canvas.drawPath(
      svgPath(handle),
      shaderP(lin(svgBox(handle), 0, 0, 1, 0, wood)),
    );
    final knob = ell(0, -54, 13, 11);
    canvas.drawOval(knob, shaderP(lin(knob, 0, 0, 1, 0, wood)));
    canvas.drawOval(ell(-4, -58, 5, 3), fillP(_w, .3));
    canvas.restore();
  }

  void _stamp(Canvas canvas, int i, Color k) {
    switch (i) {
      case 0:
        canvas.drawCircle(Offset.zero, 19, strokeP(k, 2.4));
        canvas.drawCircle(Offset.zero, 15, strokeP(k, 1));
        canvas.drawPath(
          svgPath('M-9 2l18-7-4 4 2 5-3 1-2-4-5 3-1 3-2 0 1-4-3 1z'),
          fillP(k),
        );
        dashStroke(canvas, svgPath('M-12 8h24'), const [2, 2], strokeP(k, 1.2));
      case 1:
        canvas.drawRRect(rrect(-24, -14, 48, 28, 3), strokeP(k, 2.4));
        canvas.drawRRect(rrect(-20, -10, 40, 20, 1.5), strokeP(k, 1));
        svgText(
          canvas,
          '12·03',
          0,
          4,
          size: 10,
          weight: 800,
          color: k,
          anchor: 'middle',
        );
      case 2:
        canvas.drawPath(
          svgPath('M0 -20L17 -10V10L0 20L-17 10V-10Z'),
          strokeP(k, 2.4),
        );
        canvas.drawPath(svgPath('M-10 8l6-10 4 5 3-4 7 9z'), fillP(k));
        canvas.drawCircle(const Offset(6, -7), 2.4, fillP(k));
      case 3:
        dashStroke(
          canvas,
          svgPath('M17 0A17 17 0 0 1 -17 0A17 17 0 0 1 17 0'),
          const [3, 2.2],
          strokeP(k, 2.6),
        );
        canvas.drawCircle(Offset.zero, 7, fillP(k));
        for (var j = 0; j < 8; j++) {
          canvas.save();
          canvas.rotate(j * 45 * math.pi / 180);
          canvas.drawPath(
            svgPath('M0 -10v-4'),
            strokeP(k, 2, cap: StrokeCap.round),
          );
          canvas.restore();
        }
    }
  }
}
