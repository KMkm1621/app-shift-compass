import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating.js `dating-tune`: two voice notes, one from each side, as bars of sound
/// with a gap between them. Typing the number they grow louder and drift together; with the code
/// their bars find the shape of a heart. You're in: the heart fills, beats once and a "Matched"
/// tag pops. An error flattens both to silence; offline they go grey.
class DatingTuneHero extends AuVectorHero {
  const DatingTuneHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The svg's shake (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const int n = 27;
  static const double cy = 118, sc = 74;

  static final List<double> _x = [for (var i = 0; i < n; i++) 46.0 + i * 8];

  static final List<double> _amp = () {
    var seed = 11;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    return [
      for (var i = 0; i < n; i++)
        () {
          final env = math.sin(math.pi * ((i % 13.5) + .5) / 13.5);
          return (.3 + .7 * rnd()) * (.45 + .55 * env);
        }(),
    ];
  }();

  // the heart (x² + y² − 1)³ = x²y³, sampled under each bar
  static final List<List<double>?> _heart = [
    for (final x in _x)
      () {
        final u = (x - 150) / sc;
        double? lo, hi;
        for (var y = -1.4; y <= 1.4; y += .004) {
          final a = u * u + y * y - 1;
          if (a * a * a - u * u * y * y * y <= 0) {
            lo ??= y;
            hi = y;
          }
        }
        return lo == null
            ? null
            : [cy - (hi! - .125) * sc, cy - (lo - .125) * sc];
      }(),
  ];

  static final String _heartD = () {
    final pts = <String>[];
    for (var a = 0.0; a <= math.pi * 2 + .01; a += math.pi / 60) {
      final x = 16 * math.pow(math.sin(a), 3),
          y =
              13 * math.cos(a) -
              5 * math.cos(2 * a) -
              2 * math.cos(3 * a) -
              math.cos(4 * a);
      pts.add(
        '${(150 + x * 5.3).toStringAsFixed(1)} ${(cy - 6 - y * 5.3).toStringAsFixed(1)}',
      );
    }
    return 'M${pts.join('L')}Z';
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = c.primary;
    final done = sp(q, .93, 1), off = bad == 'offline';
    final loud = bad != null ? .08 : .55 + .45 * sp(q, .02, .45);
    var m = .88 * io(sp(q, .48, .86)) + .12 * done;
    if (bad != null) m = 0;
    final gap = bad != null ? 12.0 : 14 * (1 - sp(q, .12, .6));
    final live = still || bad != null ? 0.0 : 1 - m;
    final beat = 1 + .07 * math.sin(math.pi * done);
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final shake = jolting
        ? waapi(
            runOf(f.err, errorMs, 420),
            const [0, .25, .5, .75, 1],
            const [
              [0],
              [-8],
              [6],
              [-3],
              [0],
            ],
          )[0]
        : 0.0;
    final heart = svgPath(_heartD);

    canvas.save();
    canvas.translate(cssPx(canvas, shake), 0);
    filtered(canvas, sat: off ? 0 : null, opacity: off ? .7 : 1, () {
      // the glow and the fill behind the bars
      final glowO = bad != null ? 0.0 : .3 * done;
      if (glowO > 0) {
        canvas.drawPath(heart, fillP(op(p, glowO))..maskFilter = blurM(10));
      }
      final fillO = bad != null ? 0.0 : .9 * done;
      if (fillO > 0) {
        canvas.save();
        scaleAbout(canvas, 1.06 * beat, 1.06 * beat, 150, cy);
        canvas.drawPath(heart, fillP(op(cmix(p, .14, kWhite), fillO)));
        canvas.restore();
      }
      canvas.drawPath(
        dashPath(svgPath('M40 118H260'), const [2, 4]),
        strokeP(op(c.line, .5), 1),
      );
      // the bars
      canvas.save();
      scaleAbout(canvas, beat, beat, 150, cy);
      final grad = ui.Gradient.linear(
        const Offset(40, 0),
        const Offset(260, 0),
        [p, cmix(p, .8, kWhite), cmix(p, .75, c.ink), cmix(p, .55, c.ink)],
        const [0, .48, .52, 1],
      );
      dropShadow(canvas, color: op(p, .25), dy: 6, sigma: 6, () {
        for (var i = 0; i < n; i++) {
          final side = i < 13
                  ? -1
                  : i > 13
                  ? 1
                  : 0,
              x = _x[i] + side * gap;
          final sh = 1 + live * .22 * math.sin(t * (5 + (i % 5)) + i * 1.9);
          final half = math.max(2.6, 40 * _amp[i] * loud * sh);
          final h = _heart[i] ?? [cy - 1, cy + 1];
          var top = lerp(cy - half, h[0], m), bot = lerp(cy + half, h[1], m);
          if (_heart[i] == null) {
            final k = 1 - m;
            top = lerp(cy - 2.6, cy - half, k);
            bot = lerp(cy + 2.6, cy + half, k);
          }
          if (bot - top < 5.2) {
            final mid = (top + bot) / 2;
            top = mid - 2.6;
            bot = mid + 2.6;
          }
          final y = fx(top, 2), hh = fx(bot - top, 2);
          final o = _heart[i] != null ? 1.0 : 1 - .85 * m;
          canvas.drawRRect(
            rrect(fx(x - 2.6, 2), y, 5.2, hh, 2.6),
            shaderP(grad, o),
          );
        }
      });
      canvas.restore();
      // the two avatars
      for (var i = 0; i < 2; i++) {
        final d = (i == 1 ? -1 : 1) * 4 * sp(q, .1, .45);
        final col = i == 0 ? p : cmix(p, .55, c.ink);
        canvas.save();
        canvas.translate((i == 1 ? 288 : 12) + d, cy);
        canvas.scale(fx(1 - .25 * m, 3));
        layer(canvas, 1 - m, () {
          final r = Rect.fromCircle(center: Offset.zero, radius: 15);
          canvas.drawCircle(
            Offset.zero,
            15,
            Paint()
              ..shader = bbRadial(
                r,
                .38,
                .32,
                .8,
                [cmix(p, .25, kWhite), cmix(p, .55, kWhite)],
                const [0, 1],
              ),
          );
          canvas.drawCircle(Offset.zero, 15, strokeP(kWhite, 2.4));
          canvas.drawCircle(const Offset(0, -3.4), 5, fillP(col));
          canvas.drawPath(svgPath('M-8.4 9.6a8.4 7 0 0 1 16.8 0'), fillP(col));
        });
        canvas.restore();
      }
      // the tags (round 1: the tag's opacity is done itself)
      popPill(
        canvas,
        150,
        10,
        'Matched',
        c.ok,
        bad != null ? 0 : done,
        opacity: bad != null ? 0 : done,
      );
      if (bad != null) {
        errPill(
          canvas,
          150,
          10,
          bad,
          c,
          e: jolting ? runOf(f.err, errorMs, 260) : 1,
        );
      }
    });
    canvas.restore();
  }
}
