import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';
import 'util.dart';

/// heroes/motifs/pets.js `pets-walk`: a dog-walking app, signed in by phone, on a neighbourhood
/// map. Paw prints step out from home along the route with every digit of the number, round the
/// park pond with the code, the dog's marker following the newest print. When you are in it is
/// back at the front door, the home pin bounces and "Home safe" pops. An error turns the rest of
/// the route red.
class PetsWalkHero extends AuVectorHero {
  const PetsWalkHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _r =
      'M86 162L100 150V80H190C196 62 230 54 240 74C248 92 226 106 204 100L190 96V150H100L86 162';
  static const _n = 10;
  static const _blocks = [
    [44, 36, 46, 34],
    [44, 90, 46, 50],
    [110, 36, 70, 34],
    [110, 90, 70, 50],
    [200, 112, 58, 28],
    [110, 160, 70, 34],
    [200, 160, 56, 34],
    [44, 176, 30, 20],
  ];
  static const _trees = [
    [204.0, 52.0, 6.0],
    [246.0, 62.0, 7.0],
    [240.0, 96.0, 5.5],
    [200.0, 96.0, 5.0],
    [232.0, 46.0, 4.5],
  ];

  static String _num(double v) {
    final s = v.toString();
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  static final String _map = () {
    final b = StringBuffer();
    for (final r in _blocks) {
      b.write(
        '<rect x="${r[0]}" y="${r[1]}" width="${r[2]}" height="${r[3]}" rx="5" fill="#e3e6d8"/>',
      );
    }
    b.write(
      '<path d="M196 40c20-8 52-4 60 14 8 20-2 46-26 52-18 4-36-4-40-20-4-18-8-38 6-46z" fill="#bfe0a3"/>'
      '<ellipse cx="220" cy="78" rx="15" ry="10" fill="#a8d5ee"/><ellipse cx="216" cy="75" rx="6" ry="2.4" fill="#fff" opacity=".5"/>',
    );
    for (final t in _trees) {
      final (x, y, r) = (t[0], t[1], t[2]);
      b.write(
        '<circle cx="${_num(x)}" cy="${_num(y + 2)}" r="${_num(r)}" fill="#000" opacity=".08"/>'
        '<circle cx="${_num(x)}" cy="${_num(y)}" r="${_num(r)}" fill="#86c46c"/>'
        '<circle cx="${x - r / 3}" cy="${y - r / 3}" r="${r / 2.4}" fill="#a6d98b"/>',
      );
    }
    const st = 'M30 80H270M30 150H270M100 20V210M190 20V210';
    b.write(
      '<g fill="none" stroke-linecap="round"><path d="$st" stroke="#d6d9cc" stroke-width="13"/><path d="$st" stroke="#ffffff" stroke-width="10"/>'
      '<path d="$st" stroke="#d6d9cc" stroke-width="1" stroke-dasharray="5 6"/></g>',
    );
    return b.toString();
  }();

  /// The print spots along the route (f, x, y, deg), as the JS lays them once.
  static final List<(double, double, double, double)> _spots = () {
    final p = svgPath(_r);
    return List.generate(_n, (i) {
      final f = .05 + .9 * (i / (_n - 1));
      final a0 = pointAt(p, f), b0 = pointAt(p, math.min(1, f + .01));
      final ang = math.atan2(b0.dy - a0.dy, b0.dx - a0.dx);
      final side = i.isOdd ? 5 : -5;
      return (
        f,
        a0.dx - math.sin(ang) * side,
        a0.dy + math.cos(ang) * side,
        ang * 180 / math.pi + 90,
      );
    });
  }();

  static double _fx(double v, int d) => double.parse(v.toStringAsFixed(d));

  void _paw(Canvas cv, Paint p) {
    cv.drawOval(ell(0, 2.4, 3.6, 3), p);
    for (final (x, y) in const [
      (-3.6, -2.6),
      (-1.2, -4.4),
      (1.6, -4.4),
      (3.9, -2.6),
    ]) {
      cv.drawCircle(Offset(x, y), 1.5, p);
    }
  }

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final colors = f.colors, t = f.t, bad = f.state, q = f.q;
    final P = paperBrand(colors).c, brand = colors.primary;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final done = sp(q, .93, 1), err = bad != null && bad != 'offline';
    final moving = t > 0, off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .6);

    if (done > 0) {
      final g = ell(150, 115, 150, 110);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(brand, .4), a(brand, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    final route = svgPath(_r);
    final walk = .5 * sp(q, .02, .45) + .45 * sp(q, .5, .85) + .05 * done;
    final n = math.min(_n, (walk * _n + .0001).floor());

    cv.save();
    if (jolting(f)) {
      cv.translate(
        0,
        kf(const [0, 3, 0], sub(f.err, 340, errorMs), offs: const [0, .4, 1]),
      );
    }
    cv.translate(150, 115);
    cv.rotate(rad(-3));
    cv.translate(-150, -115);
    // the map card and its shadows (clipped to the filter region)
    final card = rectPath(36, 28, 228, 174, 18);
    cv.save();
    cv.clipRect(
      const Rect.fromLTWH(36 - 45.6, 28 - 34.8, 228 * 1.4, 174 * 1.5),
    );
    dropShadow(cv, card, 0, 3, 2, black, .18);
    dropShadow(cv, card, 0, 16, 14, black, .3);
    cv.restore();
    cv.drawPath(card, fillP(const Color(0xFFEEF0E5)));
    cv.save();
    cv.clipPath(card);
    svgLite(cv, _map);
    cv.drawPath(
      dashPath(route, const [2, 5], 0, unit: null),
      roundP(a(P, .3), 3),
    );
    if (err) {
      cv.drawPath(
        dashPath(route, const [.02, .015], 0),
        roundP(colors.error, 3),
      );
    }
    final pp = fillP(a(P, .85));
    for (var i = 0; i < n; i++) {
      final (_, x, y, deg) = _spots[i];
      cv.save();
      cv.translate(_fx(x, 1), _fx(y, 1));
      cv.rotate(rad(deg.roundToDouble()));
      cv.scale(1.45);
      _paw(cv, pp);
      cv.restore();
    }
    cv.restore();
    // the distance chip
    cv.save();
    cv.translate(52, 44);
    rect(cv, 0, 0, 56, 22, 11, fillP(wh));
    rect(cv, 0, 0, 56, 22, 11, strokeP(a(black, .08), 1));
    cv.drawCircle(const Offset(12, 11), 4, fillP(P));
    text(
      cv,
      '${(1.8 * walk).toStringAsFixed(1)} km',
      21,
      15,
      10.5,
      700,
      const Color(0xFF22242B),
    );
    cv.restore();
    // the home pin
    cv.save();
    cv.translate(86, 162);
    final hb = math.sin(math.pi * sp(done, .4, 1));
    cv.translate(0, -10 * hb);
    cv.scale(1 + .2 * hb);
    cv.drawOval(ell(0, 1, 8, 3), fillP(a(black, .2)));
    final pin = svgPath(
      'M0 0c-3-7-14-13-14-25a14 14 0 0 1 28 0c0 12-11 18-14 25z',
    );
    cv.drawPath(
      pin,
      Paint()
        ..shader = svgLinear(
          tightBounds(pin),
          Offset.zero,
          const Offset(1, 1),
          [mixc(P, 70, wh), P, mixc(P, 70, black)],
          const [0, .6, 1],
        ),
    );
    cv.drawPath(svgPath('M-7-26l7-6 7 6v8h-14z'), fillP(wh));
    cv.drawRect(const Rect.fromLTWH(-2, -23, 4, 5), fillP(P));
    cv.restore();
    // the dog
    final Offset pos;
    if (done > 0) {
      pos = pointAt(route, 1 - (1 - eo(done)) * (1 - _spots[_n - 1].$1));
    } else if (n > 0) {
      pos = Offset(_spots[n - 1].$2, _spots[n - 1].$3);
    } else {
      final a0 = pointAt(route, 0);
      pos = Offset(a0.dx + 20, a0.dy - 2);
    }
    final bob = moving ? math.sin(t * 5) * 1.2 : 0.0;
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, -4, 4, -2, 0], f.err, offs: const [0, .25, .5, .75, 1]),
        0,
      );
    }
    cv.translate(_fx(pos.dx, 1), _fx(pos.dy - 6 + bob, 1));
    final pf = moving ? (t * .8) % 1 : 0.0;
    if (moving && bad == null && done == 0) {
      cv.drawCircle(Offset.zero, 14 + 12 * pf, fillP(a(P, .35 * (1 - pf))));
    }
    cv.drawCircle(Offset.zero, 14, fillP(wh));
    cv.drawCircle(Offset.zero, 14, strokeP(P, 2.6));
    svgLite(
      cv,
      '<path d="M-8-4c-3 1-5 6-4 10 3 0 5-3 6-6z" fill="#8a5a2e"/><path d="M8-4c3 1 5 6 4 10-3 0-5-3-6-6z" fill="#8a5a2e"/>'
      '<ellipse cx="0" cy="1" rx="8" ry="8.5" fill="#d29a5c"/><ellipse cx="0" cy="5" rx="4.6" ry="3.6" fill="#f1d6b3"/><circle cx="-3.2" cy="-1" r="1.3" fill="#24201c"/><circle cx="3.2" cy="-1" r="1.3" fill="#24201c"/><ellipse cx="0" cy="3.2" rx="1.8" ry="1.3" fill="#24201c"/>',
    );
    cv.restore();
    cv.restore(); // map

    okPill(cv, colors, 'Home safe', 150, 14, done);
    errPill(cv, f, 150, 14, errorMs);
    if (off) cv.restore();
  }
}
