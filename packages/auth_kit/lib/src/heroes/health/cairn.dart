import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health.js `health-cairn`: stones balanced on a rock in still
/// water at dawn. A stone is set with each step (.36, .6, .82), arriving
/// tilted and settling; sending, the top one wavers; in, a ring spreads across
/// the water and the sun brightens. An error lets the top stone slip.
class CairnHero extends AuVectorHero {
  const CairnHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);

  // rx, ry, centre y, tone, jitter, arrives at
  static const _stones = [
    (42.0, 15.0, 150.0, Color(0xFF8E8A83), [1, -1, 0, 1, -1, 1, 0, -1], 0.0),
    (33.0, 13.0, 123.0, Color(0xFFA8A296), [-1, 1, 1, 0, 1, -1, 1, 0], .36),
    (24.0, 11.0, 101.0, Color(0xFF7F7B75), [0, 1, -1, 1, 0, 1, -1, 1], .6),
    (15.0, 9.0, 83.0, Color(0xFFB6AFA3), [1, 0, 1, -1, 1, 0, -1, 0], .82),
  ];

  static final Map<int, String> _blobs = {};

  /// The JS `blob(rx, ry, j)`: a closed Catmull-Rom loop through 8 jittered points (toFixed(1)).
  static String _blob(int i) => _blobs.putIfAbsent(i, () {
    final s = _stones[i];
    final rx = s.$1, ry = s.$2, j = s.$5;
    const n = 8;
    final pts = List.generate(n, (k) {
      final a = (k / n) * math.pi * 2, f = 1 + j[k] * .07;
      return [
        math.cos(a) * rx * f,
        math.sin(a) * ry * f * (math.sin(a) > 0 ? .92 : 1),
      ];
    });
    String t(double v) => v.toStringAsFixed(1);
    final b = StringBuffer('M${t(pts[0][0])} ${t(pts[0][1])}');
    for (var k = 0; k < n; k++) {
      final p0 = pts[(k - 1 + n) % n],
          p1 = pts[k],
          p2 = pts[(k + 1) % n],
          p3 = pts[(k + 2) % n];
      b.write(
        'C${t(p1[0] + (p2[0] - p0[0]) / 6)} ${t(p1[1] + (p2[1] - p0[1]) / 6)} '
        '${t(p2[0] - (p3[0] - p1[0]) / 6)} ${t(p2[1] - (p3[1] - p1[1]) / 6)} '
        '${t(p2[0])} ${t(p2[1])}',
      );
    }
    b.write('Z');
    return b.toString();
  });

  void _stone(Canvas canvas, int i, Color P) {
    final s = _stones[i], d = _blob(i), p = svgPath(d);
    canvas.drawPath(p, fillP(mix(P, .12, s.$4)));
    canvas.drawPath(
      p,
      shaderP(lin(svgBox(d), 0, 0, 0, 1, [(.35, so(_k, 0)), (1, so(_k, .3))])),
    );
    canvas.drawOval(
      ell(-s.$1 * .3, -s.$2 * .45, s.$1 * .45, s.$2 * .28),
      fillP(_w, .22),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    final done = sp(q, .93, 1);
    final present = [
      for (final s in _stones) s.$6 != 0 ? sp(q, s.$6 - .12, s.$6) : 1.0,
    ];
    var top = 0;
    for (var i = 0; i < present.length; i++) {
      if (present[i] > .5) top = i;
    }
    final placed = <(double, double, double, double)>[]; // x, y, r, opacity
    for (var i = 0; i < _stones.length; i++) {
      final s = _stones[i], k = present[i];
      double x = 150.0 + (i.isOdd ? 2 : -1.5) * (i != 0 ? 1 : 0);
      double y = s.$3 - 70 * (1 - eo(k));
      double r = (i.isOdd ? 9 : -9) * (1 - back(k));
      if (i == 3 && bad == null) {
        r +=
            4 *
            sp(q, .86, .9) *
            (1 - done) *
            (still ? 1 : math.sin(t * 2.4) * .5 + .5) *
            1.2;
      }
      if (bad != null && i == top && i > 0) {
        x += 12;
        y += 5;
        r += 16;
      }
      placed.add((fx(x, 2), fx(y, 2), fx(r, 2), math.min(1.0, k * 2.5)));
    }
    void stack() {
      for (var i = 0; i < _stones.length; i++) {
        final (x, y, r, o) = placed[i];
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(r * math.pi / 180);
        group(canvas, opacity: o, () => _stone(canvas, i, P));
        canvas.restore();
      }
    }

    // the sun
    final breathe = still ? 1.0 : 1 + .03 * math.sin(t * 1.05);
    final sc = fx(breathe * (1 + .18 * done), 3);
    canvas.save();
    scaleAbout(canvas, sc, sc, 150, 104);
    final sr = ell(150, 104, 78, 78);
    canvas.drawOval(
      sr,
      shaderP(
        rad(sr, .5, .5, .5, [
          (0, so(C.hl, .95)),
          (.55, so(C.hl, .55)),
          (1, so(C.hl, 0)),
        ]),
        bad != null ? .35 : .7 + .3 * done,
      ),
    );
    canvas.restore();
    canvas.drawCircle(const Offset(150, 104), 34, fillP(C.hl, .55));

    final off = bad == 'offline';
    group(
      canvas,
      filter: off
          ? CssFx.of([CssFx.saturate(.1), CssFx.brightness(.96)])
          : null,
      () {
        const water = 'M-10 170H310V232H-10Z';
        canvas.drawPath(
          svgPath(water),
          shaderP(
            lin(svgBox(water), 0, 0, 0, 1, [
              (0, mix(P, .3, C.bg)),
              (1, mix(P, .14, C.bg)),
            ]),
          ),
        );
        canvas.drawPath(svgPath('M-10 170H310'), strokeP(_w, 1.2, a: .5));
        canvas.save();
        canvas.clipRect(const Rect.fromLTWH(0, 170, 300, 60));
        // the reflection
        group(canvas, opacity: .22, () {
          canvas.save();
          canvas.translate(0, 340);
          canvas.scale(1, -1);
          stack();
          canvas.restore();
        });
        // shimmer
        canvas.save();
        canvas.translate(still ? 0 : fx(math.sin(t * .5) * 6, 2), 0);
        canvas.drawPath(
          svgPath('M40 186h26M210 194h34M96 204h22M180 214h30M20 220h18'),
          strokeP(_w, 1.4, cap: StrokeCap.round, a: .45),
        );
        canvas.restore();
        // rings
        for (var i = 0; i < 2; i++) {
          final p = sp(done, i * .25, 1);
          final a = bad != null ? 0.0 : .8 * math.sin(math.pi * p);
          if (a <= 0) continue;
          canvas.drawOval(
            ell(150, 176, fx(60 + 80 * eo(p), 1), fx(7 + 9 * eo(p), 1)),
            strokeP(_w, i == 0 ? 1.6 : 1.2, a: a),
          );
        }
        canvas.restore();
        // the rock
        canvas.drawPath(
          svgPath(
            'M84 172C84 160 110 156 150 156C192 156 218 160 218 172C218 178 190 180 150 180C110 180 84 178 84 172Z',
          ),
          fillP(mix(P, .1, const Color(0xFF6F6B66))),
        );
        canvas.drawPath(
          svgPath('M92 166C104 160 140 158 168 159'),
          strokeP(_w, 2, cap: StrokeCap.round, a: .25),
        );
        // the stack (its error answer rocks it about 150 170)
        canvas.save();
        if (erring(f)) {
          rotateAbout(
            canvas,
            kf(f.err, const [(0, 0), (.3, -2.4), (.65, 1.4), (1, 0)]),
            150,
            170,
          );
        }
        stack();
        canvas.restore();
      },
    );

    // the tags
    final ok = bad != null ? 0.0 : sp(q, .96, 1);
    if (ok > 0) {
      canvas.save();
      canvas.translate(150, fx(30 + 8 * (1 - back(ok)), 2));
      scenePill(canvas, 'Balanced', fill: C.ok, check: true, alpha: ok);
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, y = 30.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        y = kf(e, const [(0, 22), (1, 30)]);
      }
      canvas.save();
      canvas.translate(150, y);
      scenePill(
        canvas,
        sceneWord(bad),
        fill: off ? C.muted : C.error,
        alpha: a,
      );
      canvas.restore();
    }
  }
}
