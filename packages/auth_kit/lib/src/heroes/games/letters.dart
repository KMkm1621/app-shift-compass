import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/games-2.js `games-letters`: a cloth bag of wooden letter tiles and an empty rack.
/// Each field hops a tile out of the bag into the rack (H, E, L, L); sending, the O spins in the air
/// over the last slot; when you are in it drops home and the five tiles flip gold one after another.
/// An error knocks the last tile onto the table and the rack's lip goes red. Offline: grey.
class GamesLettersHero extends AuVectorHero {
  const GamesLettersHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _gl = [
    'M-6-8V8M6-8V8M-6 0H6',
    'M5.5-8H-5.5V8H5.5M-5.5 0H3',
    'M-5-8V8H5.5',
    'M-5-8V8H5.5',
    'M0-8a6 8 0 1 0 .01 0Z',
  ];
  static const _words = {
    'wrong': 'Not a word',
    'invalid': 'Check that',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };
  static double _sx(int i) => 92 + i * 42.0;
  static const double _sy = 160, _bx = 52, _by = 96;

  void _tile(Canvas canvas, int i, double g, Color P) {
    canvas.drawRRect(
      rrect(-16, -17, 32, 36, 5),
      fillP(const Color(0xFFB89567)),
    );
    const face = Rect.fromLTWH(-16, -19, 32, 35);
    canvas.drawRRect(
      rrect(-16, -19, 32, 35, 5),
      Paint()
        ..shader = boxLinear(face, Offset.zero, const Offset(0, 1), const [
          Color(0xFFFBF3E2),
          Color(0xFFEAD8B5),
        ]),
    );
    canvas.drawRRect(
      rrect(-15.3, -18.3, 30.6, 33.6, 4.4),
      strokeP(al(kWhite, .7), 1),
    );
    canvas.save();
    canvas.translate(0, -1.5);
    canvas.drawPath(
      svgPath(_gl[i]),
      roundP(const Color(0xFF2B241C), 3.2, roundJoin: true),
    );
    canvas.restore();
    if (g > .5) {
      canvas.drawRRect(
        rrect(-16, -19, 32, 35, 5),
        Paint()
          ..shader = boxLinear(
            face,
            Offset.zero,
            const Offset(1, 1),
            const [Color(0xFFFFE38A), Color(0xFFF3BF3C), Color(0xFFD99A1C)],
            const [0, .55, 1],
          ),
      );
      canvas.save();
      canvas.translate(0, -1.5);
      canvas.drawPath(
        svgPath(_gl[i]),
        roundP(mx(P, 45, const Color(0xFF3A2306)), 3.2, roundJoin: true),
      );
      canvas.restore();
    }
  }

  void _bag(Canvas canvas, AuHeroFrame f) {
    final P = f.colors.primary;
    canvas.save();
    canvas.translate(_bx, _by);
    canvas.scale(1.1);
    final body = svgPath(
      'M-34 32Q-40 4 -22-12L-14-20H14L22-12Q40 4 34 32Q20 40 0 40Q-20 40 -34 32Z',
    );
    canvas.drawPath(
      body,
      Paint()
        ..shader = boxRadial(tightBounds([body]), const Offset(.35, .3), .5, [
          mx(P, 70, kWhite),
          mx(P, 85, kBlack),
        ]),
    );
    canvas.drawPath(svgPath('M-26 6Q-30 22 -24 32'), roundP(al(kWhite, .3), 3));
    canvas.drawPath(
      svgPath('M-36 14Q0 24 36 14'),
      strokeP(al(f.colors.accent, .75), 4),
    );
    canvas.drawPath(
      dashPath(svgPath('M-36 20Q0 30 36 20'), const [3, 3]),
      strokeP(al(const Color(0xFFF5E9D0), .8), 1.4),
    );
    canvas.drawPath(
      svgPath('M-16-20Q0-14 16-20L13-27Q0-23 -13-27Z'),
      fillP(mx(P, 70, kBlack)),
    );
    canvas.drawPath(
      svgPath('M-14-21Q0-16 14-21'),
      strokeP(const Color(0xFFF5E9D0), 2),
    );
    canvas.drawPath(
      svgPath('M10-19Q22-12 18 2'),
      roundP(const Color(0xFFF5E9D0), 2),
    );
    canvas.drawCircle(const Offset(18, 3), 2.6, fillP(const Color(0xFFF5E9D0)));
    canvas.save();
    canvas.translate(-6, -26);
    canvas.rotate(-12 * math.pi / 180);
    canvas.drawRRect(rrect(-9, -9, 18, 18, 3), fillP(const Color(0xFFEAD8B5)));
    canvas.drawRRect(rrect(-9, -10, 18, 17, 3), fillP(const Color(0xFFFBF3E2)));
    canvas.restore();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    var n = steps(q);
    var knocked = -1;
    if (bad != null) {
      final m = math.min(4.0, n).floor();
      knocked = m - 1;
      n = math.max(0, m - 1).toDouble();
    }
    final s = bad != null ? 0.0 : sp(q, .985, 1);
    final glow = ell(172, 156, 140, 70);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(const Color(0xFFFFD76A), .45 * s),
          al(const Color(0xFFFFD76A), 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline' ? cssFilter(const [('saturate', .15)]) : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          canvas.translate(
            kf(p, const [0, -6, 5, -2, 0], const [0, .25, .55, .8, 1]),
            0,
          );
        }
        canvas.drawOval(ell(172, 202, 124, 8), fillP(al(kBlack, .16)));
        canvas.drawOval(ell(52, 138, 40, 6.5), fillP(al(kBlack, .16)));
        _bag(canvas, f);
        canvas.save();
        canvas.translate(30, 156);
        canvas.rotate(-16 * math.pi / 180);
        canvas.drawRRect(
          rrect(-10, -9, 20, 21, 3),
          fillP(const Color(0xFFCDB48A)),
        );
        canvas.drawRRect(
          rrect(-10, -11, 20, 20, 3),
          fillP(const Color(0xFFF6EAD2)),
        );
        canvas.restore();
        final rack = svgPath(
          'M62 168H282L288 190Q289 196 282 196H62Q55 196 56 190Z',
        );
        canvas.drawPath(
          rack,
          Paint()
            ..shader = boxLinear(
              tightBounds([rack]),
              Offset.zero,
              const Offset(0, 1),
              [
                mx(P, 35, const Color(0xFFA8754A)),
                mx(P, 35, const Color(0xFF6A4426)),
              ],
            ),
        );
        canvas.drawPath(svgPath('M62 168H282'), strokeP(al(kWhite, .35), 1.4));
        if (bad != null && bad != 'offline') {
          canvas.drawPath(svgPath('M58 191H286'), roundP(C.error, 3));
        }
        canvas.drawPath(
          svgPath('M68 160H276L282 168H62Z'),
          fillP(mx(P, 30, const Color(0xFF54351D))),
        );

        for (var i = 0; i < 5; i++) {
          double fr, x, y, rot = 0, op = 1;
          final from = const Offset(_bx - 4, _by - 26),
              to = Offset(_sx(i), _sy);
          if (i < 4) {
            fr = io(clamp01(n - i));
          } else {
            fr = bad != null
                ? 0
                : .55 * eo(sp(q, .86, .9)) + .45 * io(sp(q, .93, .975));
          }
          if (i == 4 && bad == null && fr > 0 && q < .975) {
            // the O: up out of the bag, spinning, held over its slot while sending, then down
            final k = math.min(1.0, fr / .55), d = sp(fr, .55, 1);
            x = from.dx + (to.dx - from.dx) * io(k);
            y =
                from.dy +
                (to.dy - 52 - from.dy) * io(k) -
                30 * math.sin(math.pi * k) +
                52 * d +
                (still ? 0 : math.sin(t * 3) * 1.5 * (1 - d));
            rot = (still ? 0 : math.sin(t * 2.4) * 8) * (1 - d) - 14 * (1 - d);
          } else {
            x = from.dx + (to.dx - from.dx) * fr;
            y = from.dy + (to.dy - from.dy) * fr - 46 * math.sin(math.pi * fr);
            rot = -30 * (1 - fr);
          }
          if (fr <= 0.001) op = 0;
          var sc = .6 + .55 * math.min(1, fr * 1.6);
          if (i == knocked) {
            x = 168;
            y = 214;
            rot = 22;
            sc = 1.15;
            op = 1;
          }
          if (op == 0) continue;
          final g = bad != null ? 0.0 : sp(q, .975 + i * .004, .99 + i * .002);
          final flip = double.parse(
            math.max(.06, math.cos(math.pi * g).abs()).toStringAsFixed(3),
          );
          canvas.save();
          canvas.translate(
            double.parse(x.toStringAsFixed(2)),
            double.parse(y.toStringAsFixed(2)),
          );
          canvas.rotate(double.parse(rot.toStringAsFixed(2)) * math.pi / 180);
          canvas.scale(double.parse(sc.toStringAsFixed(3)));
          canvas.scale(1, flip);
          _tile(canvas, i, g, P);
          canvas.restore();
        }
        // the sparks (their opacity: sin(π·min(1, 1.4 s)), which is ~0 — not .9 — once s ≥ 1 / 1.4)
        final v = math.sin(math.pi * math.min(1, s * 1.4));
        final so = v != 0 ? v : (s >= 1 ? .9 : 0.0);
        if (so > 0) {
          group(canvas, so, () {
            for (var i = 0; i < 6; i++) {
              final a = -math.pi / 2 + (i - 2.5) * .5, r = 50 + 40 * eo(s);
              canvas.save();
              canvas.translate(
                double.parse((176 + math.cos(a) * r * 1.6).toStringAsFixed(1)),
                double.parse((166 + math.sin(a) * r * .9).toStringAsFixed(1)),
              );
              canvas.scale(double.parse((.6 + .5 * s).toStringAsFixed(2)));
              canvas.drawPath(
                svgPath('M0-5L1.4-1.4L5 0L1.4 1.4L0 5L-1.4 1.4L-5 0L-1.4-1.4Z'),
                fillP(const Color(0xFFFFD25E)),
              );
              canvas.restore();
            }
          });
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Spelled it', bad != null ? 0 : sp(q, .97, 1), 40);
    errTag2(
      canvas,
      f,
      _words,
      40,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
