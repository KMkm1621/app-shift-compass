import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/homeservices-2.js `homeservices-lawn`: a round lawn floating like an island of
/// turf and a push mower in the brand colour. Each step of the form mows one stripe, back and
/// forth; while it sends the mower idles at the end; when you are in a sprinkler pops up, the
/// border flowers open and a "Fresh cut" tag pops. An error stalls the mower in dark smoke.
class HomeservicesLawnHero extends Rig2Hero {
  const HomeservicesLawnHero();

  @override
  String get word => 'Fresh cut';

  @override
  Offset get tagAt => const Offset(150, 26);

  @override
  int get errorMs => 380;

  static const int _n = 5;
  static const double _top = 54,
      _bh = 24,
      _cx = 150,
      _cy = 112,
      _rx = 124,
      _ry = 60;
  static double _half(double y) =>
      _rx * math.sqrt(math.max(0, 1 - math.pow((y - _cy) / _ry, 2)));

  static final List<Path> _tufts = () {
    var seed = 7;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    return [
      for (var i = 0; i < _n; i++)
        () {
          final y0 = _top + i * _bh, p = StringBuffer();
          for (var k = 0; k < 26; k++) {
            final y = y0 + 4 + rnd() * (_bh - 6), hw = _half(y) - 6;
            final x = _cx - hw + rnd() * 2 * hw;
            p.write('M${f2(x - 2)} ${f2(y + 2)}l2-5 2 5');
          }
          return svgPath(p.toString());
        }(),
    ];
  }();
  static const _flowers = [
    (40.0, 128.0),
    (62.0, 150.0),
    (92.0, 164.0),
    (208.0, 164.0),
    (238.0, 150.0),
    (260.0, 128.0),
  ];
  static const _petal = [
    Color(0xFFFFFFFF),
    Color(0xFFFFD1E0),
    Color(0xFFFFE27A),
  ];

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final V = solid(C).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline';
    final send = sp(q, .86, .9), fin = bad != null ? 0.0 : sp(q, .92, 1);
    final b = _n * sp(q, .12, .84);
    final cur = math.min(_n - 1, b.floor()), fr = math.min(1.0, b - cur);
    final lawn = ell(_cx, _cy, _rx, _ry);

    cv.drawOval(
      ell(_cx, _cy + 66, 110, 14),
      fillP(a(black, .22))..maskFilter = blur(7),
    );
    final soil = svgPath(
      'M${_cx - _rx} ${_cy}A$_rx $_ry 0 0 0 ${_cx + _rx} ${_cy}v20A$_rx $_ry 0 0 1 ${_cx - _rx} ${_cy + 20}z',
    );
    cv.drawPath(
      soil,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTRB(_cx - _rx, _cy, _cx + _rx, _cy + 20 + _ry),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF6E4B2E), Color(0xFF3F2A1A)],
          const [0, 1],
        ),
    );
    cv.drawPath(
      svgPath(
        'M60 158q4 8 2 16M110 170q-3 6 0 12M196 170q3 7 0 12M246 156q-2 8 2 14',
      ),
      roundP(a(const Color(0xFF2C1D12), .6), 1.6),
    );
    cv.drawOval(
      lawn,
      Paint()
        ..shader = svgRadial(
          lawn,
          const Offset(.4, .3),
          .8,
          const [Color(0xFF5E9C3C), Color(0xFF3F7A2A)],
          const [0, 1],
        ),
    );
    cv.save();
    cv.clipPath(Path()..addOval(lawn));
    for (var i = 0; i < _n; i++) {
      final y = _top + i * _bh + _bh / 2, hw = _half(y);
      final k = sp(b, i.toDouble(), i + 1.0), w = f2((2 * hw + 20) * k);
      if (w > 0) {
        final x = f2(i.isOdd ? _cx + hw + 10 - w : _cx - hw - 10);
        cv.drawRect(
          Rect.fromLTWH(x, _top + i * _bh, w, _bh + .5),
          fillP(i.isOdd ? const Color(0xFF6AAE45) : const Color(0xFF85C45A)),
        );
      }
    }
    for (var i = 0; i < _n; i++) {
      final o = f2(1 - sp(b, i.toDouble(), i + 1.0));
      if (o <= 0) continue;
      groupAlpha(cv, o);
      cv.drawPath(_tufts[i], roundP(const Color(0xFF2F6420), 1.5));
      cv.restore();
    }
    cv.drawOval(
      lawn,
      Paint()
        ..shader = svgRadial(
          lawn,
          const Offset(.35, .25),
          .7,
          const [Color(0x38FFFFFF), Color(0x00FFFFFF)],
          const [0, 1],
        ),
    );
    cv.restore();
    cv.drawOval(lawn, strokeP(a(const Color(0xFFA9D77F), .6), 1.5));
    // the border flowers
    for (final (i, (x, y)) in _flowers.indexed) {
      final k = sp(fin, .45 + i * .06, .75 + i * .06);
      cv.save();
      cv.translate(x, y);
      cv.scale(f2(.15 + .85 * back(k)));
      groupAlpha(cv, f2(.35 + .65 * k));
      for (final d in const [0, 72, 144, 216, 288]) {
        cv.drawCircle(
          Offset(
            f2(3.4 * math.cos(d * math.pi / 180)),
            f2(3.4 * math.sin(d * math.pi / 180)),
          ),
          2.8,
          fillP(_petal[i % 3]),
        );
      }
      cv.drawCircle(Offset.zero, 2, fillP(const Color(0xFFF2A93B)));
      cv.restore();
      cv.restore();
    }
    // the sprinkler
    final s = sp(fin, .3, .7);
    final so = f2(math.min(1, s * 3));
    if (so > 0) {
      cv.save();
      cv.translate(0, f2(8 * (1 - back(s))));
      groupAlpha(cv, so);
      final jet = roundP(const Color(0xFFBFE6FF), 2.2);
      for (var i = 0; i < 3; i++) {
        for (final d in [
          'M150 100Q${118 - i * 14} ${66 - i * 6} ${96 - i * 20} ${108 + i * 6}',
          'M150 100Q${182 + i * 14} ${66 - i * 6} ${204 + i * 20} ${108 + i * 6}',
        ]) {
          cv.drawPath(
            dashPath(
              svgPath(d),
              const [1, 5],
              f2(t != 0 ? -t * 30 : 0),
              unit: null,
            ),
            jet,
          );
        }
      }
      rect(cv, 146, 98, 8, 12, 2, fillP(const Color(0xFF8A929C)));
      cv.drawCircle(const Offset(150, 98), 5, fillP(const Color(0xFFC9CED6)));
      cv.restore();
      cv.restore();
    }
    // the mower: along the stripe it is mowing, left to right then back
    final y = _top + cur * _bh + _bh / 2,
        hw = _half(y) - 24,
        d = cur.isOdd ? -1.0 : 1.0;
    final x = d > 0 ? _cx - hw + 2 * hw * fr : _cx + hw - 2 * hw * fr;
    final hum = t != 0 && !err && fin == 0
        ? math.sin(t * 50) * (send > 0 ? .8 : .4)
        : 0.0;
    final park = sp(fin, 0, .5);
    cv.save();
    if (jolting(f)) {
      const offs = <double>[0.0, .2, .45, .7, 1];
      cv.translate(
        kf(const [0, -4, 3, -2, 0], f.err, offs: offs),
        kf(const [0, 1, -1, 0, 0], f.err, offs: offs),
      );
    }
    cv.translate(f2(x + (d > 0 ? 1 : -1) * 18 * park), f2(y - 4 + hum));
    cv.scale(1.3);
    cv.save();
    cv.scale(d, 1);
    if (err) cv.rotate(rad(8));
    const ink = Color(0xFF2B302C);
    cv.drawOval(ell(0, 12, 20, 5), fillP(a(black, .25)));
    cv.drawPath(svgPath('M-14-2l-22-20'), roundP(ink, 3));
    cv.drawPath(svgPath('M-14 8l-22-20'), roundP(ink, 3));
    cv.drawPath(svgPath('M-36-22v10'), roundP(ink, 4));
    rect(cv, -17, -8, 34, 20, 7, fillP(ink));
    const body = Rect.fromLTWH(-15, -11, 30, 18);
    cv.drawRRect(
      rr(-15, -11, 30, 18, 7),
      Paint()
        ..shader = svgLinear(
          body,
          Offset.zero,
          const Offset(0, 1),
          [mixc(V, 70, white), V, mixc(V, 55, black)],
          const [0, .55, 1],
        ),
    );
    cv.drawRRect(rr(-15, -11, 30, 18, 7), strokeP(const Color(0xFF1F2420), 1));
    rect(cv, -11, -9, 14, 4, 2, fillP(a(white, .35)));
    cv.drawCircle(const Offset(2, -2), 5, fillP(ink));
    cv.drawCircle(const Offset(1, -3.4), 1.6, fillP(a(white, .35)));
    rect(cv, -16, 8, 7, 6, 2, fillP(const Color(0xFF1B1D1F)));
    rect(cv, 9, 8, 7, 6, 2, fillP(const Color(0xFF1B1D1F)));
    cv.restore();
    if (err) {
      groupAlpha(cv, .75);
      final sm = fillP(const Color(0xFF4A4D52));
      cv.drawCircle(const Offset(-6, -20), 6, sm);
      cv.drawCircle(const Offset(2, -28), 8, sm);
      cv.drawCircle(const Offset(10, -38), 6, sm);
      cv.restore();
    }
    cv.restore();
  }
}
