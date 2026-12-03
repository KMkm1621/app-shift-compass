import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel.js `travel-window`: a cabin window in a moulded wall. The blind is down on
/// the welcome and rises in steps as the form fills; dawn turns to day and the sun climbs over a
/// sea of cloud. Sending, the seat-belt sign comes on and the horizon banks; you're in, the plane
/// climbs through the cloud into full sun ("Wheels up"). An error lights the sign red, drops the
/// blind and stills the clouds; turbulence is the jolt. Offline: airplane mode, grey.
class TravelWindowHero extends AuVectorHero {
  const TravelWindowHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 430;

  static const _cloudC = [
    (40.0, 166.0, 17.0),
    (64.0, 156.0, 22.0),
    (90.0, 164.0, 16.0),
    (114.0, 158.0, 20.0),
    (140.0, 166.0, 15.0),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final open = stop ? .3 : .07 + .68 * sp(q, .1, .85) + .25 * sp(q, .93, 1);
    final day = sp(q, .05, .85);
    final done = io(sp(q, .92, 1));
    final bank = math.sin(math.pi * sp(q, .86, .99)) * (stop ? 0 : 1);
    final on = stop ? 1.0 : sp(q, .86, .9) * (1 - sp(q, .96, 1));

    group(canvas, filter: off ? CssFx.of([CssFx.grayscale(.7)]) : null, () {
      // the shadow under the wall
      canvas.drawOval(
        ell(150, 222, 80, 6),
        blurred(fillP(const Color(0xFF000000), .12), 5),
      );
      canvas.save();
      if (erring(f)) {
        // turbulence: one hard drop, a bump, settle (rotate about the viewBox origin)
        final e = sub(f, 430, 430);
        canvas.translate(0, kf(e, const [(0, 0), (.25, 6), (.6, -3), (1, 0)]));
        canvas.rotate(
          kf(e, const [(0, 0), (.25, -.8), (.6, .5), (1, 0)]) * math.pi / 180,
        );
      }
      _all(canvas, f, C, q, t, stop, off, open, day, done, bank, on);
      canvas.restore();

      // the Wheels up tag
      final k = bad != null ? 0.0 : done;
      if (k > 0) {
        canvas.save();
        canvas.translate(150, 18 + 8 - 8 * back(k));
        canvas.scale(.8 + .2 * back(k));
        group(canvas, opacity: k, () {
          canvas.drawRRect(rrect(-66, -16, 132, 32, 16), fillP(C.ok));
          canvas.drawPath(
            svgPath('M-50 0l5.5 5.5 10-10'),
            strokeP(
              const Color(0xFFFFFFFF),
              3.4,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
          svgText(canvas, 'Wheels up', 9, 5.5, size: 14, anchor: 'middle');
        });
        canvas.restore();
      }
      // the error tag
      if (bad != null) {
        var a = 1.0, dy = 0.0, s = 1.0;
        if (erring(f)) {
          final e = sub(f, 260, 430);
          a = kf(e, const [(0, 0), (1, 1)]);
          dy = kf(e, const [(0, -8), (1, 0)]);
          s = kf(e, const [(0, .8), (1, 1)]);
        }
        canvas.save();
        canvas.translate(150, 18 + dy);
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
    });
  }

  void _all(
    Canvas canvas,
    AuHeroFrame f,
    AuColors C,
    double q,
    double t,
    bool stop,
    bool off,
    double open,
    double day,
    double done,
    double bank,
    double on,
  ) {
    // the wall, faded at its edges by the radial mask
    final wallR = const Rect.fromLTWH(14, -6, 272, 238);
    canvas.saveLayer(wallR.inflate(2), Paint());
    // the mask is the rect: nothing of the wall (not even its edge's anti-aliasing) shows outside it
    canvas.clipRect(wallR);
    canvas.drawRRect(
      RRect.fromRectAndRadius(wallR, const Radius.circular(80)),
      shaderP(
        lin(wallR, 0, 0, .6, 1, [
          (0, hx('#fbf9f5')),
          (.55, hx('#ebe6dd')),
          (1, hx('#d6cfc2')),
        ]),
      ),
    );
    canvas.drawRect(
      wallR,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = rad(wallR, .5, .48, .5, const [
          (.55, Color(0xFFFFFFFF)),
          (.8, Color(0x8CFFFFFF)),
          (1, Color(0x00FFFFFF)),
        ]),
    );
    canvas.restore();
    final bez = const Rect.fromLTWH(74, 12, 152, 206);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bez, const Radius.circular(74)),
      shaderP(
        lin(bez, 0, 0, .5, 1, [
          (0, hx('#c9c1b3')),
          (.5, hx('#e2ddd3')),
          (1, hx('#f6f3ee')),
        ]),
      ),
    );
    final inner = rrect(83, 21, 134, 188, 65);
    canvas.drawRRect(inner, fillP(hx('#f3efe8')));
    canvas.drawRRect(inner, strokeP(hx('#bdb4a4'), 1, a: .6));

    canvas.save();
    canvas.clipRRect(rrect(92, 30, 116, 170, 56));
    // outside: the sky, banked while it sends; dimmed on an error
    final ColorFilter? outFx = off
        ? CssFx.of([CssFx.grayscale(1), CssFx.brightness(.92)])
        : f.state != null
        ? CssFx.of([CssFx.saturate(.5), CssFx.brightness(.9)])
        : null;
    group(canvas, filter: outFx, () {
      canvas.save();
      rotateAbout(canvas, -7 * bank, 150, 120);
      final skyR = const Rect.fromLTWH(40, -20, 220, 260);
      canvas.drawRect(
        skyR,
        shaderP(
          lin(skyR, 0, 0, 0, 1, [
            (0, hx('#2f6fcf')),
            (.55, hx('#8fc0ef')),
            (.8, hx('#e9f2fb')),
            (1, hx('#fff4e2')),
          ]),
        ),
      );
      canvas.drawRect(
        skyR,
        shaderP(
          lin(skyR, 0, 0, 0, 1, [
            (0, hx('#26305e')),
            (.5, hx('#8a5a8f')),
            (.85, hx('#f29a6b')),
            (1, hx('#ffd2a1')),
          ]),
          .85 * (1 - day),
        ),
      );
      final cy = 150 - 54 * day - 22 * done, r = 30 + 6 * day + 16 * done;
      final sunR = ell(168, cy, r, r);
      canvas.drawOval(
        sunR,
        shaderP(
          rad(sunR, .5, .5, .5, [
            (0, hx('#fffbe9')),
            (.25, so(hx('#fff2c4'), .95)),
            (1, so(hx('#ffd98a'), 0)),
          ]),
        ),
      );
      // far clouds
      canvas.save();
      canvas.translate(0, done * 30);
      for (final (x, y, rx, ry) in const [
        (112.0, 100.0, 18.0, 3.0),
        (182.0, 86.0, 13.0, 2.4),
        (236.0, 100.0, 16.0, 3.0),
        (54.0, 86.0, 12.0, 2.4),
      ]) {
        canvas.drawOval(ell(x, y, rx, ry), fillP(const Color(0xFFFFFFFF), .7));
      }
      canvas.restore();
      // the sea of cloud
      canvas.save();
      canvas.translate(0, done * 46);
      canvas.save();
      canvas.translate(-((stop ? 0.0 : t * 9 + q * 40) % 120), 0);
      final cl = [(0.0, hx('#ffffff')), (1.0, hx('#dfe8f3'))];
      for (final o in const [0.0, 130.0, 260.0]) {
        for (final (x, y, r) in _cloudC) {
          final b = ell(x + o, y, r, r);
          canvas.drawOval(b, shaderP(lin(b, 0, 0, 0, 1, cl)));
        }
        final b = Rect.fromLTWH(24 + o, 166, 132, 60);
        canvas.drawRect(b, shaderP(lin(b, 0, 0, 0, 1, cl)));
      }
      canvas.restore();
      canvas.drawRect(
        const Rect.fromLTWH(40, 184, 220, 50),
        fillP(hx('#e9eff7')),
      );
      canvas.restore();
      canvas.restore();
    });
    // the wing
    const wing = 'M70 186 L182 146 Q190 143 194 147 L198 152 L106 222 Z';
    canvas.drawPath(
      svgPath(wing),
      shaderP(
        lin(svgBox(wing), 0, 0, 1, 1, [(0, hx('#f4f6f9')), (1, hx('#b9c2cf'))]),
      ),
    );
    canvas.drawPath(
      svgPath('M90 204 L192 152'),
      strokeP(hx('#9aa5b4'), 1, a: .5),
    );
    canvas.drawPath(
      svgPath('M70 186 L182 146 Q190 143 194 147'),
      strokeP(const Color(0xFFFFFFFF), 2, a: .9),
    );
    const fin = 'M182 146 L190 114 Q192 109 196 111 L198 152 Z';
    canvas.drawPath(svgPath(fin), fillP(C.primary));
    canvas.drawPath(
      svgPath(fin),
      shaderP(
        lin(svgBox(fin), 0, 0, 1, 0, const [
          (0, Color(0x40FFFFFF)),
          (1, Color(0x40000000)),
        ]),
      ),
    );
    canvas.drawPath(
      svgPath('M190 114 Q192 109 196 111 L197 134'),
      strokeP(const Color(0xFFFFFFFF), 1.4, a: .5),
    );
    final strobe = stop || off ? 0.0 : .4 + .6 * (math.sin(t * 5) > .7 ? 1 : 0);
    canvas.drawCircle(
      const Offset(192, 116),
      2.2,
      fillP(const Color(0xFFFFFFFF), strobe),
    );
    // the glass
    final gl = const Rect.fromLTWH(92, 30, 116, 170);
    canvas.drawRect(
      gl,
      shaderP(
        lin(gl, 0, 0, 1, 1, const [
          (0, Color(0x00FFFFFF)),
          (.45, Color(0x47FFFFFF)),
          (.55, Color(0x00FFFFFF)),
        ]),
      ),
    );
    // the blind
    canvas.save();
    canvas.translate(0, open * -172);
    final sh = const Rect.fromLTWH(88, 20, 124, 172);
    canvas.drawRect(
      sh,
      shaderP(
        lin(sh, 0, 0, 1, 0, [
          (0, hx('#e4dfd6')),
          (.35, hx('#f5f2ec')),
          (1, hx('#ddd7cc')),
        ]),
      ),
    );
    final lp = strokeP(hx('#cfc8bb'), 1);
    for (var i = 0; i < 8; i++) {
      canvas.drawLine(
        Offset(88, 42.0 + i * 19),
        Offset(212, 42.0 + i * 19),
        lp,
      );
    }
    canvas.drawRect(const Rect.fromLTWH(88, 186, 124, 8), fillP(hx('#d8d1c4')));
    canvas.drawRect(
      const Rect.fromLTWH(88, 186, 124, 1.5),
      fillP(const Color(0xFFFFFFFF), .7),
    );
    canvas.drawRRect(rrect(137, 189, 26, 10, 5), fillP(C.primary));
    canvas.drawRRect(
      rrect(139, 190, 22, 3, 1.5),
      fillP(const Color(0xFFFFFFFF), .35),
    );
    canvas.restore();
    canvas.restore();

    canvas.drawRRect(
      rrect(92, 30, 116, 170, 56),
      strokeP(hx('#8f8676'), 2, a: .35),
    );
    canvas.drawPath(
      svgPath('M100 70 Q104 44 128 36'),
      strokeP(const Color(0xFFFFFFFF), 3, cap: StrokeCap.round, a: .5),
    );

    // the seat-belt sign
    canvas.save();
    canvas.translate(236, 30);
    canvas.drawCircle(Offset.zero, 13, fillP(hx('#e2ddd3')));
    canvas.drawCircle(Offset.zero, 13, strokeP(hx('#c4bcae'), 1));
    final lamp = off
        ? C.muted
        : stop
        ? C.error
        : cmix(hx('#ffb547'), (on * 100).round() / 100, hx('#cfc8bb'));
    canvas.drawCircle(Offset.zero, 10, fillP(lamp));
    if (!off) {
      final bc = on > .5 ? const Color(0xFFFFFFFF) : hx('#9c9384');
      canvas.drawPath(
        svgPath('M-6 -3 L-2 4 M6 -3 L2 4'),
        strokeP(bc, 2, cap: StrokeCap.round),
      );
      canvas.drawRRect(rrect(-3.5, 2, 7, 5, 1.5), fillP(bc));
    } else {
      canvas.drawPath(
        svgPath(
          'M0 -7 L1.5 -2 L7 1 L7 3 L1.5 1.5 L1 5 L3 6.5 L3 7.5 L0 6.6 L-3 7.5 L-3 6.5 L-1 5 L-1.5 1.5 L-7 3 L-7 1 L-1.5 -2 Z',
        ),
        fillP(const Color(0xFFFFFFFF)),
      );
    }
    canvas.restore();
  }
}
