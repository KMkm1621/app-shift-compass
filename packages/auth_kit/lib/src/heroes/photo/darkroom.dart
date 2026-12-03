import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/photo.js `photo-darkroom`: a developing tray in the brand colour under a red
/// safelight, and a line with two pegs above it. As the form fills the print develops in the tray (a
/// pale ghost, the shadows, the colour, full depth); sending, tongs lift it out, dripping; when you
/// are in it hangs on the line and the room light comes on. An error fogs the print grey.
class PhotoDarkroomHero extends AuVectorHero {
  const PhotoDarkroomHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _m0 = [1.0333, 0.0, -.1, .5, 88.0, 146.0];
  static const _m1 = [.95, 0.0, -.03, .78, 96.0, 80.0];
  static const _m2 = [.9167, 0.0, 0.0, .9125, 95.0, 33.0];

  void _image(Canvas canvas, Color P) {
    const r = Rect.fromLTWH(5, 5, 110, 70);
    canvas.drawRect(
      r,
      Paint()
        ..shader = boxLinear(
          r,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFF7A46B), Color(0xFFF9D29A), Color(0xFF9FC4E0)],
          const [0, .55, 1],
        ),
    );
    canvas.drawCircle(const Offset(82, 32), 9, fillP(const Color(0xFFFFF2C6)));
    canvas.drawPath(
      svgPath('M5 52L28 30L44 44L62 24L90 50L115 36V75H5Z'),
      fillP(const Color(0xFF8C7FAE)),
    );
    canvas.drawPath(
      svgPath('M5 60L30 44L52 56L78 40L115 58V75H5Z'),
      fillP(const Color(0xFF544D7C)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(5, 62, 110, 13),
      fillP(const Color(0xFF7EA7C9)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(5, 62, 110, 1.5),
      fillP(al(kWhite, .5)),
    );
    canvas.drawPath(svgPath('M30 66h14l-3 3h-9z'), fillP(P));
    canvas.drawPath(svgPath('M37 66V57l6 8z'), fillP(kWhite));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final k = .5 * sp(q, .86, .92) + .5 * sp(q, .95, 1), done = sp(q, .96, 1);
    final m = k <= .5
        ? [for (var i = 0; i < 6; i++) lerp(_m0[i], _m1[i], io(k * 2))]
        : [for (var i = 0; i < 6; i++) lerp(_m1[i], _m2[i], io((k - .5) * 2))];
    final mm = [for (final v in m) double.parse(v.toStringAsFixed(4))];
    final dark = 1 - done;
    filtered(canvas, dimFilter(bad), () {
      final red = ell(44, 40, 150, 150);
      canvas.drawOval(
        red,
        Paint()
          ..shader = boxRadial(red, const Offset(.5, .5), .5, [
            al(const Color(0xFFFF3B22), .38 * dark),
            al(const Color(0xFFFF3B22), 0),
          ]),
      );
      final room = ell(150, 70, 150, 110);
      canvas.drawOval(
        room,
        Paint()
          ..shader = boxRadial(room, const Offset(.5, .5), .5, [
            al(const Color(0xFFFFF4D6), .9 * done),
            al(const Color(0xFFFFF4D6), 0),
          ]),
      );
      // the safelight
      canvas.drawPath(svgPath('M20 14v8'), strokeP(const Color(0xFF555555), 2));
      canvas.drawPath(
        svgPath('M8 34a12 12 0 0 1 24 0z'),
        fillP(const Color(0xFF3A3A3F)),
      );
      canvas.drawPath(
        svgPath('M10 33a10 10 0 0 1 8-9'),
        strokeP(al(kWhite, .25), 1.5),
      );
      canvas.drawOval(
        ell(20, 35, 8, 3.4),
        fillP(dark > .5 ? const Color(0xFFFF4A30) : const Color(0xFF6A5A58)),
      );
      canvas.drawPath(
        svgPath('M46 24Q150 36 258 24'),
        strokeP(const Color(0xFF8D939C), 1.5),
      );
      for (final x in const [101.0, 193.0]) {
        final r = Rect.fromLTWH(x, 23, 6, 15);
        canvas.drawRRect(
          rrect(x, 23, 6, 15, 1.5),
          Paint()
            ..shader = boxLinear(r, Offset.zero, const Offset(1, 0), const [
              Color(0xFFD8B07A),
              Color(0xFFA87A45),
            ]),
        );
      }
      final sh = ell(150, 212, 120, 8);
      blurIn(
        canvas,
        sh,
        4,
        (p) => canvas.drawOval(sh, p),
        al(kBlack, .2),
        region: .3,
      );
      canvas.drawPath(
        svgPath('M34 198H266L262 209H38Z'),
        fillP(mx(P, 62, kBlack)),
      );
      final tray = svgPath('M52 138H248L266 198H34Z');
      canvas.drawPath(
        tray,
        Paint()
          ..shader = boxLinear(
            tray.getBounds(),
            Offset.zero,
            const Offset(1, 1),
            [mx(P, 72, kWhite), P, mx(P, 70, kBlack)],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(svgPath('M53 139H247'), strokeP(al(kWhite, .45), 1.5));
      final liq = svgPath('M62 146H238L252 192H48Z');
      canvas.drawPath(
        liq,
        Paint()
          ..shader = boxLinear(
            liq.getBounds(),
            Offset.zero,
            const Offset(0, 1),
            const [Color(0xFF8A7764), Color(0xFF5E4E42), Color(0xFF3E332C)],
            const [0, .5, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M62 146H238L240 152H61Z'),
        fillP(al(kBlack, .25)),
      );
      // the print
      canvas.save();
      svgMatrix(canvas, mm);
      if (k >= 1 && !still) {
        canvas.translate(60, 0);
        canvas.rotate(
          double.parse((math.sin(t * 1.6) * 1.2).toStringAsFixed(2)) *
              math.pi /
              180,
        );
        canvas.translate(-60, 0);
      }
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 120, 80),
        fillP(const Color(0xFFF8F6F0)),
      );
      // developing: white paper → a pale ghost → shadows → colour → full depth
      final ghost = sp(q, .16, .34),
          dens = sp(q, .36, .58),
          col = sp(q, .56, .76),
          full = sp(q, .74, .86);
      final hurt = bad != null && bad != 'offline';
      final fns = hurt
          ? const <CssFn>[
              ('grayscale', 1),
              ('brightness', 1.35),
              ('contrast', .55),
            ]
          : <CssFn>[
              ('grayscale', double.parse((1 - col).toStringAsFixed(3))),
              (
                'contrast',
                double.parse((.35 + .45 * dens + .2 * full).toStringAsFixed(3)),
              ),
              (
                'brightness',
                double.parse(
                  (1.8 - .55 * dens - .25 * full).toStringAsFixed(3),
                ),
              ),
            ];
      var io2 = ghost;
      if (hurt && f.err < 1) {
        io2 = kf(kEase.transform(f.err), const [1, .3, 1], const [0, .3, 1]);
      }
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(5, 5, 110, 70));
      filterChain(canvas, fns, () => _image(canvas, P), opacity: io2);
      canvas.restore();
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 120, 80),
        fillP(al(const Color(0xFFFF5A3A), .42 * dark))
          ..blendMode = BlendMode.multiply,
      );
      canvas.restore();
      // the tray's surface and its ripples
      final inTray = 1 - sp(k, 0, .15);
      canvas.save();
      canvas.clipPath(liq);
      canvas.drawRect(
        const Rect.fromLTWH(40, 140, 220, 60),
        fillP(al(kWhite, .08 * inTray)),
      );
      for (var i = 0; i < 2; i++) {
        final fr = still ? .3 + .4 * i : (t * .35 + i * .5) % 1,
            live = bad != null ? 0.0 : inTray;
        final o = double.parse((.35 * (1 - fr) * live).toStringAsFixed(3));
        if (o <= 0) continue;
        canvas.drawOval(
          ell(
            150,
            168,
            double.parse((12 + 60 * fr).toStringAsFixed(1)),
            double.parse((4 + 14 * fr).toStringAsFixed(1)),
          ),
          strokeP(al(kWhite, o), 1.2),
        );
      }
      canvas.restore();
      // the drips and the tongs (they hold the top-left corner while it is lifted)
      final tk = math.sin(math.pi * k),
          cx = m[4] + 6 * m[0],
          cy = m[5] + 4 * m[3];
      for (var i = 0; i < 2; i++) {
        final fr = still ? .4 + .3 * i : (t * 1.4 + i * .5) % 1;
        final bx = m[4] + (30 + 50 * i) * m[0] + 80 * m[2],
            by = m[5] + 80 * m[3];
        final o = double.parse((tk * (1 - fr)).toStringAsFixed(3));
        if (o <= 0) continue;
        canvas.drawCircle(
          Offset(
            double.parse(bx.toStringAsFixed(1)),
            double.parse((by + 4 + 26 * fr).toStringAsFixed(1)),
          ),
          i == 0 ? 1.8 : 1.4,
          fillP(al(const Color(0xFF9FB8C8), o)),
        );
      }
      group(canvas, math.min(1, tk * 1.5), () {
        canvas.drawPath(
          svgPath('M${cx - 46} ${cy - 30}L$cx $cy'),
          roundP(const Color(0xFFD9B77F), 5),
        );
        canvas.drawPath(
          svgPath('M${cx - 40} ${cy - 38}L${cx + 4} ${cy - 2}'),
          roundP(const Color(0xFFB98D53), 5),
        );
      });
      okTag1(canvas, f, 'Developed', 150, 172, done);
      errTag1(canvas, f, 150, 100, pop: popOf(f, errorMs));
    });
  }
}
