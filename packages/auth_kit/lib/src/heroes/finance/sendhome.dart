import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';

/// heroes/motifs/finance.js `finance-sendhome`: a banknote in the city, a small
/// house over the curve of the world, a dotted route between them. As you type
/// your number the note folds into a paper plane; it lifts while it sends; the
/// code flies it along the route; when you are in it lands at the door, the
/// window lights and a heart rises ("Arrived"). An error dips the plane.
class FinanceSendHomeHero extends AuVectorHero {
  const FinanceSendHomeHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _a = (96.0, 132.0), _k = (156.0, 18.0), _b = (228.0, 160.0);
  static const _route = 'M96 132Q156 18 228 160';

  static (double, double) _at(double u) => (
    (1 - u) * (1 - u) * _a.$1 + 2 * (1 - u) * u * _k.$1 + u * u * _b.$1,
    (1 - u) * (1 - u) * _a.$2 + 2 * (1 - u) * u * _k.$2 + u * u * _b.$2,
  );
  static double _tan(double u) =>
      math.atan2(
        2 * (1 - u) * (_k.$2 - _a.$2) + 2 * u * (_b.$2 - _k.$2),
        2 * (1 - u) * (_k.$1 - _a.$1) + 2 * u * (_b.$1 - _k.$1),
      ) *
      180 /
      math.pi;

  // the fold: three strips of the note become the plane's far wing, near wing and keel
  static const _note = [
    [(-26.0, -14.0), (26.0, -14.0), (26.0, -5.0), (-26.0, -5.0)],
    [(-26.0, -5.0), (26.0, -5.0), (26.0, 5.0), (-26.0, 5.0)],
    [(-26.0, 5.0), (26.0, 5.0), (26.0, 14.0), (-26.0, 14.0)],
  ];
  static const _plane = [
    [(-22.0, -11.0), (26.0, 0.0), (26.0, 0.0), (-15.0, -2.0)],
    [(-26.0, -5.0), (26.0, 0.0), (26.0, 0.0), (-11.0, 3.0)],
    [(-11.0, 3.0), (26.0, 0.0), (26.0, 0.0), (-17.0, 11.0)],
  ];
  static const _city = [
    (14.0, 118.0, 18.0),
    (34.0, 94.0, 22.0),
    (58.0, 126.0, 16.0),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);

    final fo = sp(q, .02, .45);
    final lift = eo(sp(q, .45, .5));
    final u = .78 * io(sp(q, .5, .85)) + .22 * io(sp(q, .9, 1));
    var (x, y) = _at(u);
    var ang = u > 0 ? _tan(u) : -12 * fo;
    y -=
        10 * lift * (1 - sp(u, 0, .15)) +
        (still ? 0 : math.sin(t * 2) * 1.5 * (1 - sp(q, .95, 1)));
    if (bad != null) {
      ang += 22;
      y += 6;
    }
    final sc = 1.55 - .75 * u, land = sp(q, .97, 1);
    final home = bad != null ? 0.0 : sp(q, .95, 1);
    final hp = sp(q, .96, 1);

    group(
      canvas,
      filter: bad == 'offline'
          ? CssFx.of([CssFx.saturate(.2), CssFx.brightness(.97)])
          : null,
      () {
        // the clouds
        for (final (i, (op0, parts)) in const [
          (.75, [(110.0, 60.0, 16.0, 6.0), (102.0, 56.0, 8.0, 6.0)]),
          (.6, [(206.0, 74.0, 13.0, 5.0), (212.0, 70.0, 7.0, 5.0)]),
        ].indexed) {
          canvas.save();
          canvas.translate(still ? 0 : math.sin(t * .25 + i * 2) * 8, 0);
          group(canvas, opacity: op0, () {
            for (final (cx, cy, rx, ry) in parts) {
              canvas.drawOval(ell(cx, cy, rx, ry), fillP(white));
            }
          });
          canvas.restore();
        }
        // the city
        final grey = mix(hx('#9aa5b5'), .75, C.bg);
        for (final (i, (bx, by, bw)) in _city.indexed) {
          canvas.drawRRect(
            rrect(bx, by, bw, 200 - by, 2),
            fillP(mix(P, (18 + i * 6) / 100, grey)),
          );
          for (var r = 0; r < ((190 - by) / 12).floor(); r++) {
            canvas.drawRRect(
              rrect(bx + 4, by + 6 + r * 12, bw - 8, 4, 1),
              fillP(white, .35),
            );
          }
        }
        // the curve of the world
        const gd = 'M-10 206Q150 160 310 206V232H-10Z';
        canvas.drawPath(
          svgPath(gd),
          shaderP(
            lin(svgBox(gd), 0, 0, 0, 1, [
              (0, mix(P, .22, C.bg)),
              (1, mix(P, .34, C.bg)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M-10 206Q150 160 310 206'),
          strokeP(white, 1.6, a: .6),
        );
        if (home > 0) {
          final r = ell(236, 160, 56, 34);
          canvas.drawOval(
            r,
            shaderP(
              rad(r, .5, .5, .5, [
                (0, so(hx('#ffd98a'), .8)),
                (1, so(hx('#ffd98a'), 0)),
              ]),
              home,
            ),
          );
        }
        // the tree
        canvas.save();
        canvas.translate(280, 168);
        canvas.scale(1.2);
        canvas.drawRect(
          const Rect.fromLTWH(-2, 0, 4, 16),
          fillP(hx('#8a6446')),
        );
        canvas.drawCircle(const Offset(0, -6), 11, fillP(hx('#4f8a4c')));
        canvas.drawCircle(const Offset(-4, -9), 4, fillP(white, .14));
        canvas.restore();
        // the house
        canvas.save();
        canvas.translate(236, 192);
        canvas.scale(1.3);
        canvas.drawRect(
          const Rect.fromLTWH(-24, -30, 48, 32),
          fillP(hx('#f7efe3')),
        );
        canvas.drawRect(
          const Rect.fromLTWH(12, -30, 12, 32),
          fillP(black, .06),
        );
        canvas.drawRect(
          const Rect.fromLTWH(10, -52, 7, 14),
          fillP(hx('#b07a5a')),
        );
        const roof = 'M-30 -28L0 -52L30 -28Z';
        canvas.drawPath(
          svgPath(roof),
          shaderP(
            lin(svgBox(roof), 0, 0, 1, 1, [
              (0, mix(P, .8, white)),
              (1, mix(P, .8, black)),
            ]),
          ),
        );
        canvas.drawPath(svgPath('M-30 -28L0 -52'), strokeP(white, 1.4, a: .4));
        canvas.drawRRect(
          rrect(-6, -16, 12, 18, 1),
          fillP(mix(P, .6, hx('#3a2a20'))),
        );
        final win = fillP(hx(home > .4 ? '#ffd27a' : '#55606e'));
        canvas.drawRRect(rrect(-19, -22, 10, 10, 1), win);
        canvas.drawRRect(rrect(11, -22, 9, 10, 1), win);
        canvas.drawPath(
          svgPath('M-14 -22v10M-19 -17h10'),
          strokeP(hx('#f7efe3'), 1.2),
        );
        canvas.restore();
        // the route and the trail
        canvas.drawPath(
          _dash(svgPath(_route), 2, 6),
          strokeP(C.muted, 2, cap: StrokeCap.round, a: .55),
        );
        final tp = strokeP(
          P,
          2.6,
          cap: StrokeCap.round,
          a: bad != null ? .35 : 1,
        );
        if (u > 0) {
          canvas.drawPath(svgTrim(svgPath(_route), u), tp);
        } else {
          // a zero-length dash with a round cap: a dot at the start
          canvas.drawCircle(
            Offset(_a.$1, _a.$2),
            1.3,
            fillP(P, bad != null ? .35 : 1),
          );
        }
        canvas.drawOval(
          ell(96, 182, 22, 3.5),
          fillP(black, .12 * (1 - sp(u, 0, .1))),
        );
        // the plane
        if (1 - land > 0) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(ang * math.pi / 180);
          canvas.scale(sc);
          if (erring(f)) {
            final dy = kf(f.err, const [(0, 0), (.35, 8), (.7, -2), (1, 0)]);
            final r = kf(f.err, const [(0, 0), (.35, 14), (.7, -4), (1, 0)]);
            canvas.translate(0, dy);
            canvas.rotate(r * math.pi / 180);
          }
          group(canvas, opacity: 1 - land, () {
            final fills = [
              mix(P, .22, hx('#cfe3c8')),
              mix(P, .10, hx('#eef7ea')),
              mix(P, .30, hx('#b3d1aa')),
            ];
            for (var i = 0; i < 3; i++) {
              final k = io(sp(fo, i * .2, .6 + i * .2));
              double r2(double v) => (v * 100).round() / 100;
              final p = Path();
              for (var j = 0; j < 4; j++) {
                final (nx, ny) = _note[i][j];
                final (px, py) = _plane[i][j];
                final ox = r2(nx + (px - nx) * k), oy = r2(ny + (py - ny) * k);
                if (j == 0) {
                  p.moveTo(ox, oy);
                } else {
                  p.lineTo(ox, oy);
                }
              }
              p.close();
              canvas.drawPath(p, fillP(fills[i]));
            }
            group(canvas, opacity: 1 - sp(fo, 0, .35), () {
              canvas.drawRRect(
                rrect(-23, -11, 46, 22, 1.5),
                strokeP(hx('#8fb582'), 1),
              );
              canvas.drawOval(ell(0, 0, 7, 8), fillP(hx('#b9d6ab')));
              canvas.drawPath(
                svgPath('M-19 -6h6M13 6h6'),
                strokeP(hx('#8fb582'), 2, cap: StrokeCap.round),
              );
            });
          });
          canvas.restore();
        }
        // the heart
        final ha = bad != null ? 0.0 : (hp * 3).clamp(0.0, 1.0);
        if (ha > 0) {
          canvas.save();
          canvas.translate(236, 106 - 14 * eo(hp));
          canvas.scale(.5 + .5 * back(hp));
          canvas.drawPath(
            svgPath('M0 6C-12-2-9-13 0-6C9-13 12-2 0 6Z'),
            fillP(C.error == P ? C.accent : hx('#ff5a6e'), ha),
          );
          canvas.restore();
        }
      },
    );

    // fs-ok, fs-err
    final ko = bad != null ? 0.0 : sp(q, .96, 1);
    if (ko > 0) {
      canvas.save();
      canvas.translate(150, 34 + 8 * (1 - back(sp(q, .96, 1))));
      scenePill(canvas, 'Arrived', fill: C.ok, check: true, alpha: ko);
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, ey = 34.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        ey = kf(e, const [(0, 26), (1, 34)]);
      }
      canvas.save();
      canvas.translate(150, ey);
      scenePill(
        canvas,
        sceneWord(bad),
        fill: bad == 'offline' ? C.muted : C.error,
        alpha: a,
      );
      canvas.restore();
    }
  }

  static Path _dash(Path p, double on, double off) {
    final out = Path();
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += on + off) {
        out.addPath(m.extractPath(d, math.min(m.length, d + on)), Offset.zero);
      }
    }
    return out;
  }
}
