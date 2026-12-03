import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// A dashed copy of [p] (SVG `stroke-dasharray`), dashes cut along its length.
Path dashed(Path p, List<double> dash) {
  final out = Path();
  for (final m in p.computeMetrics()) {
    var d = 0.0, i = 0;
    while (d < m.length) {
      final len = dash[i % dash.length];
      if (i.isEven) {
        out.addPath(m.extractPath(d, math.min(d + len, m.length)), Offset.zero);
      }
      d += len;
      i++;
    }
  }
  return out;
}

/// heroes/motifs/shopping.js `shopping-storefront`: a boutique at dusk under
/// an awning in the brand colour. The window lights come on one by one as the
/// form fills (.24–.4, .5–.64, .7–.84), the door sign turns while it sends and
/// flips to Open when you are in, warm light spills onto the pavement. An
/// error puts the lights out and hangs a red price tag in the window.
class StorefrontHero extends AuVectorHero {
  const StorefrontHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    final trim = mix(P, .38, hx('#22201f')),
        trimHi = mix(P, .30, hx('#4a4642'));
    final night = mix(P, .16, hx('#1b1f2b'));
    final off = bad != null ? 1 : 0, done = sp(q, .93, 1);
    final L = [
      sp(q, .24, .4),
      sp(q, .5, .64),
      sp(q, .7, .84),
    ].map((x) => off == 1 ? .08 : math.max(x, done)).toList();
    final run = erring(f);

    void all() {
      if (run) {
        canvas.translate(
          kf(sub(f, 360, 440), const [(0, 0), (.3, -4), (.6, 3), (1, 0)]),
          0,
        );
      }
      canvas.drawOval(ell(150, 214, 132, 8), fillP(_black, .13));
      final spillA = bad != null ? 0.0 : done;
      if (spillA > 0) {
        const d = 'M70 212L46 230H260L240 212Z';
        canvas.drawPath(
          svgPath(d),
          shaderP(
            rad(svgBox(d), .5, .5, .5, [
              (0, so(hx('#ffe6a8'), .75)),
              (1, so(hx('#ffe6a8'), 0)),
            ]),
            spillA,
          ),
        );
      }
      for (final px in const [26.0, 274.0]) {
        canvas.save();
        canvas.translate(px, 0);
        canvas.drawPath(
          svgPath('M-10 190h20l-3 22h-14z'),
          fillP(hx('#b8633f')),
        );
        canvas.drawPath(svgPath('M-10 190h20v4h-20z'), fillP(hx('#cf7c55')));
        final tr = ell(0, 176, 15, 15);
        canvas.drawOval(
          tr,
          shaderP(
            rad(tr, .4, .35, .7, [(0, hx('#6fa865')), (1, hx('#2f5e33'))]),
          ),
        );
        canvas.drawCircle(const Offset(-5, 171), 4, fillP(_white, .12));
        canvas.restore();
      }
      const fac = Rect.fromLTWH(50, 58, 200, 154);
      canvas.drawRect(
        fac,
        shaderP(
          lin(fac, 0, 0, 1, 1, [
            (0, mix(P, .14, hx('#efe4d5'))),
            (1, mix(P, .22, hx('#ddcfbd'))),
          ]),
        ),
      );
      canvas.drawRect(const Rect.fromLTWH(50, 58, 6, 154), fillP(_white, .35));
      canvas.drawRect(const Rect.fromLTWH(244, 58, 6, 154), fillP(_black, .06));
      canvas.drawRRect(rrect(40, 46, 220, 7, 3), fillP(trimHi));
      canvas.drawRRect(rrect(44, 52, 212, 10, 2), fillP(trim));
      canvas.drawRRect(rrect(104, 66, 92, 15, 3), fillP(trim));
      canvas.drawPath(
        dashed(svgPath('M118 73.5h64'), const [10, 5]),
        strokeP(mix(P, .45, _white), 2, cap: StrokeCap.round),
      );
      // the awning
      canvas.save();
      canvas.translate(0, -2.5 * math.sin(math.pi * sp(q, .93, 1)));
      for (var i = 0; i < 8; i++) {
        final t0 = 50 + i * 25.0,
            t1 = t0 + 25,
            b0 = 44 + i * 26.5,
            b1 = b0 + 26.5;
        final d = 'M$t0 86H${t1}L$b1 106A13.25 7 0 0 1 $b0 106Z';
        final p = svgPath(d);
        if (i.isOdd) {
          canvas.drawPath(p, fillP(hx('#fffdf8')));
          canvas.drawPath(
            svgPath('M$t0 86L$b0 106'),
            strokeP(_black, 1, a: .08),
          );
        } else {
          canvas.drawPath(
            p,
            shaderP(
              lin(svgBox(d), 0, 0, 0, 1, [(0, mix(P, .82, _white)), (1, P)]),
            ),
          );
        }
      }
      const kd = 'M50 86H250L256 106H44Z';
      canvas.drawPath(
        svgPath(kd),
        shaderP(
          lin(svgBox(kd), 0, 0, 0, 1, [
            (0, so(_white, .18)),
            (.5, so(_black, 0)),
            (1, so(_black, .16)),
          ]),
        ),
      );
      canvas.drawRRect(rrect(47, 83, 206, 4, 2), fillP(trim));
      canvas.restore();
      const sh = Rect.fromLTWH(50, 108, 200, 12);
      canvas.drawRect(
        sh,
        shaderP(
          lin(sh, 0, 0, 0, 1, [(0, so(_black, .22)), (1, so(_black, 0))]),
        ),
      );
      canvas.drawRRect(rrect(62, 118, 120, 84, 3), fillP(trim));
      // the window (clip sfC)
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(66, 122, 112, 76));
      const win = Rect.fromLTWH(66, 122, 112, 76);
      final warm = [(0.0, hx('#fff3dc')), (1.0, hx('#f1d6ab'))];
      canvas.drawRect(win, shaderP(lin(win, 0, 0, 0, 1, warm)));
      canvas.drawRect(
        const Rect.fromLTWH(66, 188, 112, 10),
        fillP(mix(P, .14, hx('#d9bf98'))),
      );
      canvas.drawRect(
        const Rect.fromLTWH(66, 176, 112, 4),
        fillP(hx('#b98a5c')),
      );
      canvas.drawRect(const Rect.fromLTWH(66, 180, 112, 2), fillP(_black, .12));
      // the bag
      const bag = 'M73 176L77 151H95L99 176Z';
      canvas.drawPath(
        svgPath(bag),
        shaderP(
          lin(svgBox(bag), 0, 0, 1, 0, [
            (0, mix(P, .85, _white)),
            (1, mix(P, .75, _black)),
          ]),
        ),
      );
      canvas.drawPath(
        svgPath('M76 151H96L94 161H78Z'),
        fillP(mix(P, .7, _black), .55),
      );
      canvas.drawPath(
        svgPath('M80 151C80 138 92 138 92 151'),
        strokeP(mix(P, .6, _black), 2.6),
      );
      canvas.drawCircle(const Offset(86, 161), 1.8, fillP(hx('#d9b45a')));
      // the vase
      const vase =
          'M116 176C112 168 112 159 117 154C119.5 151 119.5 146 118.5 142H126.5C125.5 146 125.5 151 128 154C133 159 133 168 129 176Z';
      canvas.drawPath(
        svgPath(vase),
        shaderP(
          lin(svgBox(vase), 0, 0, 1, 0, [
            (0, hx('#fbf6ee')),
            (.6, hx('#eadfcd')),
            (1, hx('#c9b9a2')),
          ]),
        ),
      );
      canvas.drawPath(
        svgPath(
          'M122 142C121 134 118 128 113 124M122.5 142C124 133 128 128 133 126',
        ),
        strokeP(hx('#5f8f5a'), 1.4),
      );
      void leaf(
        double cx,
        double cy,
        double rx,
        double ry,
        double rot,
        String c,
      ) {
        canvas.save();
        rotateAbout(canvas, rot, cx, cy);
        canvas.drawOval(ell(cx, cy, rx, ry), fillP(hx(c)));
        canvas.restore();
      }

      leaf(114, 125, 4, 2, 35, '#6fa865');
      leaf(132, 126, 4, 2, -25, '#5f9a5a');
      leaf(121, 131, 3.4, 1.7, 70, '#7bb371');
      // the boxes
      canvas.drawRRect(rrect(145, 161, 30, 15, 1), fillP(hx('#c99c6b')));
      canvas.drawRRect(rrect(144, 159, 32, 5, 1), fillP(hx('#b5885a')));
      canvas.drawRRect(rrect(150, 147, 22, 12, 1), fillP(mix(P, .45, _white)));
      canvas.drawRRect(rrect(149, 145.5, 24, 4, 1), fillP(mix(P, .62, _white)));
      canvas.drawRRect(rrect(156, 166, 8, 5, 1), fillP(_white, .7));
      // the dark zones and the lamps
      for (var i = 0; i < 3; i++) {
        canvas.drawRect(
          Rect.fromLTWH(66 + i * 37.4, 122, 37.6, 76),
          fillP(night, .9 * (1 - L[i])),
        );
      }
      for (final (i, x) in const [85.0, 122.0, 159.0].indexed) {
        final ca = .55 * L[i] * (still ? 1 : .94 + .06 * math.sin(t * 3 + i));
        final cd = 'M${x - 5} 135L${x - 17} 190H${x + 17}L${x + 5} 135Z';
        canvas.drawPath(
          svgPath(cd),
          shaderP(
            lin(svgBox(cd), 0, 0, 0, 1, [
              (0, so(hx('#fff2c4'), .95)),
              (1, so(hx('#fff2c4'), 0)),
            ]),
            ca,
          ),
        );
        canvas.drawLine(Offset(x, 122), Offset(x, 130), strokeP(trim, 1));
        canvas.drawPath(
          svgPath('M${x - 6} 135L${x - 3} 129H${x + 3}L${x + 6} 135Z'),
          fillP(trim),
        );
        canvas.drawCircle(
          Offset(x, 136),
          2.4,
          fillP(L[i] > .5 ? hx('#fff1c2') : hx('#6b6660')),
        );
      }
      canvas.drawPath(svgPath('M66 122h32L66 160z'), fillP(_white, .1));
      canvas.drawPath(svgPath('M128 122h10l-50 76h-10z'), fillP(_white, .07));
      // the error tag
      if (bad != null) {
        final a = run ? kf(sub(f, 200, 440), const [(0, 0), (1, 1)]) : 1.0;
        canvas.save();
        canvas.translate(122, 150);
        canvas.rotate(-7 * math.pi / 180);
        group(canvas, opacity: a, () {
          canvas.drawPath(
            svgPath('M-46 -13H34L46 0L34 13H-46Z'),
            fillP(bad == 'offline' ? C.muted : C.error),
          );
          canvas.drawCircle(const Offset(-38, 0), 3, fillP(night));
          svgText(canvas, sceneWord(bad), -4, 5, size: 12.5, anchor: 'middle');
        });
        canvas.restore();
      }
      canvas.restore();
      // the door
      canvas.drawRect(const Rect.fromLTWH(192, 114, 52, 98), fillP(trim));
      canvas.drawRect(
        const Rect.fromLTWH(196, 118, 44, 94),
        fillP(mix(P, .5, hx('#3a2b22'))),
      );
      canvas.drawRect(const Rect.fromLTWH(196, 118, 3, 94), fillP(_white, .12));
      canvas.drawRRect(rrect(202, 124, 32, 40, 2), fillP(night));
      canvas.save();
      canvas.clipRRect(rrect(202, 124, 32, 40, 2));
      final mean = (L[0] + L[1] + L[2]) / 3;
      const dl = Rect.fromLTWH(202, 124, 32, 40);
      canvas.drawRect(dl, shaderP(lin(dl, 0, 0, 0, 1, warm), mean * .9));
      canvas.drawPath(svgPath('M202 124h12l-12 18z'), fillP(_white, .1));
      canvas.restore();
      canvas.drawRRect(
        rrect(202, 172, 32, 32, 2),
        strokeP(_white, 1.4, a: .14),
      );
      canvas.drawCircle(const Offset(235.5, 168), 2.4, fillP(hx('#d9b45a')));
      canvas.drawCircle(const Offset(235, 167.4), .9, fillP(_white, .7));
      // the sign: sways on its nail; an error swings it (the WAAPI rotate replaces the sway)
      canvas.save();
      final sway = still ? 0.0 : math.sin(t * 1.4) * 1.6;
      final rot = run
          ? kf(sub(f, 440, 440), const [(0, 0), (.3, 16), (.65, -7), (1, 0)])
          : sway;
      rotateAbout(canvas, rot, 218, 127);
      canvas.drawPath(
        svgPath('M210 140L218 127L226 140'),
        strokeP(hx('#c9b48a'), 1),
      );
      canvas.drawCircle(const Offset(218, 127), 1.3, fillP(hx('#d9b45a')));
      final flip = bad != null
          ? 0.0
          : .22 * sp(q, .86, .92) + .78 * eo(sp(q, .93, 1));
      final sx = math.cos(math.pi * flip);
      final sxa = (math.max(.02, sx.abs()) * 1000).round() / 1000;
      canvas.translate(218, 149);
      canvas.scale(sxa, 1);
      if (sx < 0) {
        canvas.drawRRect(rrect(-23, -10, 46, 20, 3.5), fillP(C.ok));
        svgText(canvas, 'Open', 0, 4.5, size: 12.5, anchor: 'middle');
      } else {
        canvas.drawRRect(rrect(-21, -9, 42, 18, 3), fillP(hx('#3b3f4a')));
        canvas.drawPath(
          svgPath('M-3 -4a5 5 0 1 0 5 7a4 4 0 1 1 -5 -7z'),
          fillP(hx('#cfd3db')),
        );
      }
      canvas.restore();
    }

    group(
      canvas,
      () {
        canvas.save();
        all();
        canvas.restore();
      },
      filter: bad == 'offline'
          ? CssFx.of([CssFx.saturate(.25), CssFx.brightness(.95)])
          : null,
    );
  }
}
