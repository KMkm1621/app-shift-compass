import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'kit.dart';
import 'tags.dart';

/// heroes/motifs/learning-2.js `learning-keys`: falling notes. A piano keyboard
/// under a dark lane of light, notes in the brand colour falling towards their
/// keys. Each step brings the next notes down; every key they reach sinks and
/// stays lit. Sending, the final chord hangs above the keys; you're in when it
/// lands, three keys glow and light runs back up the lanes ("Nailed it"). An
/// error turns the next note red and the keys go dark.
class LearningKeysHero extends AuVectorHero {
  const LearningKeysHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 360;

  static const int n = 14;
  static const double x0 = 31,
      kw = 17,
      top = 150,
      bot = 198,
      speed = 520,
      len = 30;
  static double kx(int i) => x0 + i * kw;
  static const _mel = <(int, double)>[
    (4, .14),
    (6, .26),
    (7, .4),
    (9, .52),
    (7, .64),
    (11, .76),
    (9, .85),
  ];
  static const _chord = [2, 4, 6];
  static const _blk = [0, 1, 3, 4, 5, 7, 8, 10, 11, 12];

  static double persp(double x, double y) {
    final k = (y - 20) / (top - 20);
    return 150 + (x - 150) * (.45 + .55 * k);
  }

  /// A note bar whose bottom is at [yb] (lane space), in perspective, with its glow filter.
  void _bar(Canvas canvas, int k, double yb, Color col, Color stroke) {
    final y1 = math.max(22.0, yb - len), y2 = math.min(top, yb);
    if (y2 <= 22 || y1 >= top) return;
    final a = kx(k) + 2, b = kx(k + 1) - 2;
    final p = svgPath(
      'M${persp(a, y1)} ${y1}H${persp(b, y1)}L${persp(b, y2)} ${y2}H${persp(a, y2)}Z',
    );
    final o = math.min(1.0, (y2 - 22) / 30);
    void draw() {
      canvas.drawPath(p, fillP(col));
      canvas.drawPath(p, strokeP(stroke, 1.2, join: StrokeJoin.round));
    }

    group(canvas, opacity: o, () {
      // feGaussianBlur 2.5 merged under the source
      canvas.saveLayer(
        null,
        Paint()..imageFilter = ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
      );
      draw();
      canvas.restore();
      draw();
    });
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    final still = f.t == 0;
    final V = l2Vivid(C);
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);
    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    final noteStroke = mix(V, .55, white);

    final lit = List<double>.filled(n, 0), press = List<double>.filled(n, 0);
    final nextI = _mel.indexWhere((m) => q < m.$2);
    for (final (_, (k, h)) in _mel.indexed) {
      if (q >= h) {
        lit[k] = math.max(lit[k], stop ? .25 : .5);
        press[k] = math.max(press[k], 1 - sp(q, h, h + .06));
      }
    }
    final land = sp(done, .25, .5);
    for (final k in _chord) {
      lit[k] = math.max(lit[k], land);
      press[k] = math.max(press[k], land * (1 - sp(done, .6, 1)) + .4 * land);
    }

    l2Offline(canvas, f, () {
      l2Blur(canvas, ell(150, 214, 132, 8), () {
        canvas.drawOval(ell(150, 214, 132, 8), blurred(fillP(black, .25), 5));
      });
      final lane = svgPath(
        'M${persp(x0 - 6, 20)} 20H${persp(x0 + n * kw + 6, 20)}L${x0 + n * kw + 6} ${top}H${x0 - 6}Z',
      );
      canvas.drawPath(
        lane,
        shaderP(
          lin(lane.getBounds(), 0, 0, 0, 1, [
            (0, so(hx('#0c0a16'), 0)),
            (.35, so(hx('#14111f'), .85)),
            (1, hx('#1b1730')),
          ]),
        ),
      );
      final lp = strokeP(white, 1, a: .07);
      for (var i = 0; i <= n; i++) {
        canvas.drawPath(svgPath('M${persp(kx(i), 30)} 30L${kx(i)} $top'), lp);
      }
      final ra = sp(done, .35, .7) * (.8 + (still ? .2 : .2 * math.sin(t * 3)));
      if (ra > 0) {
        group(canvas, opacity: ra, () {
          for (final k in _chord) {
            final p = svgPath(
              'M${persp(kx(k), 24)} 24H${persp(kx(k + 1), 24)}L${kx(k + 1)} ${top}H${kx(k)}Z',
            );
            canvas.drawPath(
              p,
              shaderP(
                lin(p.getBounds(), 0, 1, 0, 0, [
                  (0, so(V, .75)),
                  (1, so(V, 0)),
                ]),
              ),
            );
          }
        });
      }
      // the notes
      for (final (i, (k, h)) in _mel.indexed) {
        _bar(
          canvas,
          k,
          top - (h - q) * speed,
          stop && i == nextI ? C.error : V,
          noteStroke,
        );
      }
      final cy = q < .93
          ? top - (1 - q) * speed * .5 - 8
          : lerp(top - 8, top + 6, sp(done, 0, .3));
      for (final k in _chord) {
        _bar(canvas, k, cy, V, noteStroke);
      }
      // the body
      final bd = rrect(x0 - 10, top - 8, n * kw + 20, 66, 8);
      canvas.drawRRect(
        bd,
        shaderP(
          lin(bd.outerRect, 0, 0, 0, 1, [
            (0, hx('#2c2838')),
            (1, hx('#121018')),
          ]),
        ),
      );
      canvas.drawRRect(
        rrect(x0 - 10, top - 8, n * kw + 20, 4, 2),
        fillP(V, .85),
      );
      // the white keys (an error jars them)
      canvas.save();
      if (erring(f)) {
        canvas.translate(
          0,
          kf(f.err, const [(0, 0), (.25, 3), (.6, -1), (1, 0)]),
        );
      }
      for (var i = 0; i < n; i++) {
        canvas.save();
        canvas.translate(0, press[i] * 2.5);
        final r = rrect(kx(i) + .6, top, kw - 1.2, bot - top, 2.5);
        canvas.drawRRect(
          r,
          shaderP(
            lin(r.outerRect, 0, 0, 0, 1, [
              (0, hx('#f4f2ee')),
              (.8, hx('#ffffff')),
              (1, hx('#dcd8d0')),
            ]),
          ),
        );
        final la = off ? 0.0 : lit[i] * .85;
        if (la > 0) canvas.drawRRect(r, fillP(V, la));
        canvas.restore();
      }
      canvas.restore();
      for (final i in _blk) {
        final r = rrect(kx(i + 1) - 5.5, top, 11, 29, 2);
        canvas.drawRRect(
          r,
          shaderP(
            lin(r.outerRect, 0, 0, 0, 1, [
              (0, hx('#3a3744')),
              (.7, hx('#17151d')),
              (1, hx('#0c0b10')),
            ]),
          ),
        );
        canvas.drawRRect(
          rrect(kx(i + 1) - 3.5, top, 2, 25, 1),
          fillP(white, .18),
        );
      }
      canvas.drawRect(
        const Rect.fromLTWH(x0, top, n * kw, 3),
        fillP(black, .35),
      );
      // the glows under the keys (blur 3, clipped to the filter region)
      for (var i = 0; i < n; i++) {
        final g = off
            ? 0.0
            : math.max(press[i], land > 0 && _chord.contains(i) ? .9 : 0.0) *
                  (stop ? .3 : 1);
        if (g <= 0) continue;
        final r = ell(kx(i) + kw / 2, top, 10, 5);
        l2Blur(canvas, r, fx: -.5, fy: -.5, fw: 2, fh: 2, () {
          canvas.drawOval(r, blurred(fillP(V, g), 3));
        });
      }
      l2Tags(
        canvas,
        f,
        'Nailed it',
        150,
        16,
        sp(done, .3, 1),
        errorMs: errorMs,
      );
    });
  }
}
