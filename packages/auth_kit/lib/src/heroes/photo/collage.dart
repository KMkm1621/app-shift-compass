import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';
import 'shots.dart';

/// heroes/motifs/photo-2.js `photo-collage`: four snapshots scattered over the table and an empty
/// white layout. Each field flies one snapshot into its cell, straightening as it lands; sending, the
/// layout lifts; when you are in it lands tilted and a heart sticker slaps onto the corner. An error
/// knocks the last snapshot back out, crooked. Offline: grey.
class PhotoCollageHero extends AuVectorHero {
  const PhotoCollageHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _f = [72.0, 26.0, 156.0, 156.0];
  static const _cell = [
    (78.0, 32.0, 70.0, 144.0),
    (152.0, 32.0, 70.0, 70.0),
    (152.0, 106.0, 33.0, 70.0),
    (189.0, 106.0, 33.0, 70.0),
  ];
  static const _sc = [
    (22.0, 66.0, -14.0),
    (244.0, 44.0, 12.0),
    (40.0, 176.0, 10.0),
    (262.0, 168.0, -10.0),
  ];
  static const _kinds = [4, 1, 5, 3];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    var n = steps(q);
    var knocked = -1;
    if (bad != null) {
      final m = n.floor();
      knocked = m - 1;
      n = math.max(0, m - 1).toDouble();
    }
    final up = bad != null
        ? 0.0
        : eo(sp(q, .86, .9)) * (1 - io(sp(q, .94, .99)));
    final tilt = bad != null ? 0.0 : -4 * back(sp(q, .94, 1));
    final st = bad != null ? 0.0 : sp(q, .965, 1);
    final glow = ell(150, 104, 130, 100);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .3 * st),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline' ? cssFilter(const [('saturate', .1)]) : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          canvas.translate(150, 190);
          canvas.rotate(
            kf(
                  kEase.transform(f.err),
                  const [0, -1.4, 1, 0],
                  const [0, .3, .65, 1],
                ) *
                math.pi /
                180,
          );
          canvas.translate(-150, -190);
        }
        canvas.drawOval(
          ell(150, 196, double.parse((86 - 10 * up).toStringAsFixed(1)), 8),
          fillP(al(kBlack, .16 - .06 * up)),
        );
        // the layout: lifts while sending, lands tilted when you are in
        canvas.save();
        canvas.translate(0, double.parse((-10 * up).toStringAsFixed(2)));
        canvas.translate(150, 104);
        canvas.rotate(double.parse(tilt.toStringAsFixed(2)) * math.pi / 180);
        canvas.translate(-150, -104);
        canvas.drawRRect(
          rrect(_f[0] + 2, _f[1] + 5, _f[2], _f[3], 6),
          fillP(al(kBlack, .12)),
        );
        canvas.drawRRect(rrect(_f[0], _f[1], _f[2], _f[3], 6), fillP(kWhite));
        canvas.drawRRect(
          rrect(_f[0] + .5, _f[1] + .5, _f[2] - 1, _f[3] - 1, 5.5),
          strokeP(al(kBlack, .08), 1),
        );
        for (final (x, y, w, h) in _cell) {
          canvas.drawRRect(
            rrect(x, y, w, h, 2),
            fillP(mx(P, 8, const Color(0xFFF3EEF0))),
          );
          canvas.drawPath(
            dashPath(svgRectPath(x + .5, y + .5, w - 1, h - 1, 2), const [
              3,
              3,
            ]),
            strokeP(mx(P, 30, const Color(0xFFD8CFD3)), 1),
          );
        }
        for (var i = 0; i < 4; i++) {
          final (x1, y1, w, h) = _cell[i];
          final (sx, sy, sr) = _sc[i];
          final fr = clamp01(n - i), e = io(fr);
          final bob = still
              ? 0.0
              : math.sin(t * 1.2 + i * 1.7) * 1.2 * (1 - fr);
          var x = sx - w / 2 + (x1 - (sx - w / 2)) * e;
          var y =
              sy -
              h / 2 +
              (y1 - (sy - h / 2)) * e -
              18 * math.sin(math.pi * fr) +
              bob;
          var r = sr * (1 - e), s = .62 + .38 * e;
          if (i == knocked) {
            x = x1 + 30;
            y = y1 + 12;
            r = 16;
            s = .9;
          }
          canvas.save();
          canvas.translate(
            double.parse(x.toStringAsFixed(2)),
            double.parse(y.toStringAsFixed(2)),
          );
          canvas.translate(w / 2, h / 2);
          canvas.rotate(double.parse(r.toStringAsFixed(2)) * math.pi / 180);
          canvas.translate(-w / 2, -h / 2);
          canvas.scale(double.parse(s.toStringAsFixed(3)));
          canvas.drawRRect(rrect(-3, -3, w + 6, h + 6, 2), fillP(kWhite));
          canvas.drawRRect(
            rrect(-3, -3, w + 6, h + 6, 2),
            strokeP(al(kBlack, .08), 1),
          );
          canvas.save();
          canvas.clipRRect(rrect(0, 0, w, h, 2));
          shot(canvas, _kinds[i], w, h, P);
          canvas.restore();
          canvas.restore();
        }
        // the heart sticker
        if (st > 0) {
          canvas.save();
          canvas.translate(216, 36);
          canvas.rotate(
            double.parse((-18 + 30 * (1 - st)).toStringAsFixed(1)) *
                math.pi /
                180,
          );
          canvas.scale(double.parse((2.2 - .8 * back(st)).toStringAsFixed(3)));
          group(canvas, math.min(1, st * 4), () {
            final heart = svgPath('M0 9C-15-1-12-15 0-7C12-15 15-1 0 9Z');
            canvas.drawPath(
              heart,
              Paint()
                ..shader = boxLinear(
                  tightBounds([heart]),
                  Offset.zero,
                  const Offset(1, 1),
                  [mx(P, 70, kWhite), P],
                ),
            );
            canvas.drawPath(
              heart,
              strokeP(kWhite, 2.6, join: StrokeJoin.round),
            );
            canvas.drawPath(
              svgPath('M-6-6Q-8-2 -5 1'),
              roundP(al(kWhite, .7), 1.6),
            );
          });
          canvas.restore();
        }
        canvas.restore();
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Made it', st, 10);
    errTag2(
      canvas,
      f,
      kErr2,
      10,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
