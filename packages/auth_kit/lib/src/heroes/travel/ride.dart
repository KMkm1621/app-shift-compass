import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel.js `travel-ride`: a night (or day) street map in the app's colours. Your
/// number finds the route, street by street, from a car to your pin; the code drives it round the
/// corners and it stops at your pin ("Here"). An error turns the route to dashes and sets the
/// hazards blinking; offline the map goes grey and the route drops.
class TravelRideHero extends AuVectorHero {
  const TravelRideHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _route =
      'M44 30 H100 Q108 30 108 38 V82 Q108 90 116 90 H204 Q212 90 212 98 V146';
  static const _xs = [8.0, 64.0, 120.0, 176.0, 232.0],
      _ys = [6.0, 58.0, 110.0, 162.0];

  static void _mapT(Canvas canvas) {
    canvas.translate(150, 115);
    canvas.scale(1.3);
    canvas.translate(-150, -115);
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final off = bad == 'offline', stop = bad != null && !off;
    final dark = lumaHex(C.hex['bg']!) < .4;
    final block = cmix(C.ink, dark ? .09 : .06, C.bg);
    final street = dark ? cmix(C.ink, .16, C.bg) : const Color(0xFFFFFFFF);
    final park = cmix(hx('#4fae62'), dark ? .34 : .38, C.bg),
        water = cmix(hx('#4f9be8'), .34, C.bg);

    // the map, faded at its edges (mask: a radial gradient over the viewBox)
    const full = Rect.fromLTWH(0, 0, 300, 230);
    canvas.saveLayer(full.inflate(1), Paint());
    canvas.clipRect(full);
    group(canvas, filter: off ? CssFx.of([CssFx.grayscale(1)]) : null, () {
      canvas.save();
      _mapT(canvas);
      canvas.drawRect(const Rect.fromLTWH(-60, -60, 420, 350), fillP(street));
      canvas.translate(8, 8);
      for (var i = 0; i < _xs.length; i++) {
        for (var j = 0; j < _ys.length; j++) {
          if (i == 1 && j == 2) continue;
          final x = _xs[i], y = _ys[j];
          canvas.drawRRect(rrect(x, y, 44, 40, 6), fillP(block));
          if ((i + j).isOdd) {
            canvas.drawRRect(rrect(x + 6, y + 6, 14, 12, 2), fillP(C.ink, .05));
          }
        }
      }
      canvas.drawRRect(rrect(64, 110, 44, 40, 8), fillP(park));
      final tree = fillP(cmix(hx('#3d8f4e'), .7, C.bg));
      for (final (x, y, r) in const [
        (76.0, 122.0, 5.0),
        (92.0, 128.0, 6.0),
        (80.0, 140.0, 4.5),
        (98.0, 141.0, 3.5),
      ]) {
        canvas.drawCircle(Offset(x, y), r, tree);
      }
      canvas.drawPath(
        svgPath('M-20 196 C40 178 70 214 130 200 S230 176 320 194 V240 H-20 Z'),
        fillP(water),
      );
      canvas.drawPath(
        svgPath('M-20 196 C40 178 70 214 130 200 S230 176 320 194'),
        strokeP(const Color(0xFFFFFFFF), 1.5, a: dark ? .12 : .6),
      );
      canvas.drawPath(svgPath('M-10 150 L300 20'), strokeP(street, 9));
      canvas.restore();
    });
    canvas.drawRect(
      full.inflate(2),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = rad(full, .5, .5, .55, const [
          (.6, Color(0xFFFFFFFF)),
          (1, Color(0x00FFFFFF)),
        ]),
    );
    canvas.restore();

    // the route, the car and the pin (same map transform, + translate(8 8))
    canvas.save();
    _mapT(canvas);
    canvas.translate(8, 8);
    final path = svgPath(_route), m = path.computeMetrics().first, L = m.length;
    final found = io(sp(q, .02, .45)),
        drive = .88 * io(sp(q, .46, .86)) + .12 * io(sp(q, .9, .99)),
        done = sp(q, .97, 1);
    final passed = L * drive, shown = L * found;
    final dash = [0.0, passed, math.max(0.0, shown - passed), L * 2];
    if (!off) {
      final cas = strokeP(
        dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        10,
        cap: StrokeCap.round,
        join: StrokeJoin.round,
        a: dark ? .35 : .95,
      );
      dashStroke(canvas, path, stop ? [0, passed, L] : dash, cas);
      final rp = strokeP(
        bad != null ? C.muted : C.primary,
        5,
        cap: StrokeCap.round,
        join: StrokeJoin.round,
      );
      dashStroke(canvas, path, stop ? const [6, 7] : dash, rp);
    }
    final fromA = 1 - sp(drive, 0, .12);
    group(canvas, opacity: fromA, () {
      canvas.drawCircle(const Offset(44, 30), 5, fillP(C.bg));
      canvas.drawCircle(const Offset(44, 30), 5, strokeP(C.ink, 2.5));
    });

    // the pin
    canvas.save();
    canvas.translate(212, 146);
    final br = bad != null ? .6 : .85 + .15 * math.sin(t * 2.4);
    canvas.save();
    canvas.scale(br + .5 * done);
    final hb = ell(0, 0, 26, 26);
    canvas.drawOval(
      hb,
      shaderP(
        rad(hb, .5, .5, .5, [(0, so(C.primary, .45)), (1, so(C.primary, 0))]),
        off ? .2 : 1,
      ),
    );
    canvas.restore();
    final ringA = done * (1 - done) * 4 * .9 + (q >= 1 ? .5 : 0);
    canvas.drawCircle(
      Offset.zero,
      12 + 12 * done,
      strokeP(C.primary, 2, a: ringA),
    );
    canvas.drawOval(
      ell(0, 3, 9, 4),
      blurred(fillP(const Color(0xFF000000), .22), 2.2),
    );
    canvas.drawCircle(Offset.zero, 9, fillP(const Color(0xFFFFFFFF)));
    canvas.drawCircle(Offset.zero, 6, fillP(C.primary));
    canvas.drawCircle(
      const Offset(-1.8, -1.8),
      1.8,
      fillP(const Color(0xFFFFFFFF), .55),
    );
    canvas.restore();

    // the car
    final (p, a) = pointAt(m, passed);
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(a * math.pi / 180);
    var haz = stop ? 1.0 : 0.0;
    if (erring(f)) {
      // the brakes: a nose-dip (380 ms) and the hazards flash twice (440 ms, linear)
      final e = sub(f, 380, 440);
      canvas.translate(kf(e, const [(0, 0), (.3, 3), (.7, -1), (1, 0)]), 0);
      canvas.scale(kf(e, const [(0, 1), (.3, .94), (.7, 1), (1, 1)]), 1);
      haz = kf(sub(f, 440, 440), const [
        (0, 1),
        (.25, 0),
        (.5, 1),
        (.75, 0),
        (1, 1),
      ], ease: Curves.linear);
    }
    canvas.drawRRect(
      rrect(-12, -5, 26, 14, 5),
      blurred(fillP(const Color(0xFF000000), .25), 2.2),
    );
    final body = rrect(-12, -7, 24, 14, 5);
    canvas.drawRRect(
      body,
      shaderP(
        lin(body.outerRect, 0, 0, 0, 1, const [
          (0, Color(0xFFFFFFFF)),
          (1, Color(0xFFD4D8DE)),
        ]),
      ),
    );
    canvas.drawRRect(body, strokeP(hx('#9aa1ab'), .8));
    canvas.drawPath(
      svgPath('M2 -5.5 Q8 -5 8.5 0 Q8 5 2 5.5 Z'),
      fillP(hx('#26303c')),
    );
    canvas.drawPath(
      svgPath('M-6 -5 Q-9 -4.5 -9.5 0 Q-9 4.5 -6 5 Z'),
      fillP(hx('#26303c'), .85),
    );
    canvas.drawRRect(rrect(-4, -2.2, 4, 4.4, 1.4), fillP(C.primary));
    if (haz > 0) {
      for (final (x, y) in const [
        (11.0, -5.5),
        (11.0, 5.5),
        (-11.0, -5.5),
        (-11.0, 5.5),
      ]) {
        canvas.drawCircle(Offset(x, y), 1.8, fillP(hx('#ffb020'), haz));
      }
    }
    canvas.restore();
    canvas.restore();

    // Here / the error tag
    final k = bad != null ? 0.0 : done;
    if (k > 0) {
      canvas.save();
      canvas.translate(150, 22 + 8 - 8 * back(k));
      canvas.scale(.8 + .2 * back(k));
      group(canvas, opacity: k, () {
        canvas.drawRRect(rrect(-48, -16, 96, 32, 16), fillP(C.ok));
        canvas.drawPath(
          svgPath('M-30 0l5.5 5.5 10-10'),
          strokeP(
            const Color(0xFFFFFFFF),
            3.4,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        svgText(canvas, 'Here', 8, 5.5, size: 14, anchor: 'middle');
      });
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, dy = 0.0, s = 1.0;
      if (erring(f)) {
        final e = sub(f, 260, 440);
        a = kf(e, const [(0, 0), (1, 1)]);
        dy = kf(e, const [(0, -8), (1, 0)]);
        s = kf(e, const [(0, .8), (1, 1)]);
      }
      canvas.save();
      canvas.translate(150, 22 + dy);
      canvas.scale(s);
      group(canvas, opacity: a, () {
        canvas.drawRRect(
          rrect(-59, -16, 118, 32, 16),
          fillP(off ? C.muted : C.error),
        );
        svgText(canvas, sceneWord(bad), 0, 5.5, size: 13.5, anchor: 'middle');
      });
      canvas.restore();
    }
  }
}
