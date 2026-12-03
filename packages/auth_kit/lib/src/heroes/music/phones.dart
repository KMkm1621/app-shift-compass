import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/music-2.js `music-phones`: over-ear headphones on a walnut stand, the cups in
/// the brand colour with a light ring round each. The rings fill like an episode's progress as
/// the form fills (left, then right); they breathe while it sends; when you are in the next
/// episode's cover rises between the cups and rings of sound go out ("Up next"). An error
/// empties the rings and turns them red; offline, grey.
class MusicPhonesHero extends AuVectorHero {
  const MusicPhonesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, e = f.err;
    final moving = t > 0;
    final V = hx(vividHex(C));
    final cupD = cmix(V, .6, hx('#121018'));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final done = stop ? 0.0 : sp(q, .93, 1);
    final p = sp(q, .05, .86);
    final fills = [sp(p, 0, .5), sp(p, .5, 1)];
    final breathe = !stop && q > .86 && done < .3 && moving
        ? .3 + .3 * math.sin(t * 6)
        : 0.0;

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, opacity: .7));

    final sh = ell(150, 208, 110, 8);
    blurred(
      canvas,
      sh,
      5,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .2))..maskFilter = m),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );

    // rings of sound out of both cups
    final on = sp(done, .4, .8);
    if (on > 0) {
      for (var i = 0; i < 3; i++) {
        final k = moving ? (t * .6 + i / 3) % 1 : const [.2, .5, .8][i];
        for (final dir in const [-1.0, 1.0]) {
          final cx = dir < 0 ? 58.0 : 242.0;
          canvas.save();
          canvas.translate(dir * 26 * k, 0);
          canvas.translate(cx, 128);
          canvas.scale(1 + .5 * k);
          canvas.translate(-cx, -128);
          canvas.drawPath(
            svgPath(dir < 0 ? 'M58 100q-14 28 0 56' : 'M242 100q14 28 0 56'),
            stroke(a(V, on * (1 - k) * .9), 2.4, cap: StrokeCap.round),
          );
          canvas.restore();
        }
      }
    }

    // the walnut stand
    Paint wd(Rect r) => shade(
      lin(
        r,
        0,
        0,
        1,
        0,
        [hx('#5a3a22'), hx('#9a6a42'), hx('#4a2e1a')],
        const [0, .45, 1],
      ),
    );
    canvas.drawRRect(
      rr(118, 196, 64, 12, 5),
      wd(const Rect.fromLTWH(118, 196, 64, 12)),
    );
    canvas.drawRRect(
      rr(146, 56, 8, 142, 3),
      wd(const Rect.fromLTWH(146, 56, 8, 142)),
    );
    final arc = svgPath('M128 60Q150 38 172 60');
    canvas.drawPath(
      arc,
      stroke(kWhite, 10, cap: StrokeCap.round)
        ..shader = wd(arc.getBounds()).shader,
    );

    // the next episode's cover
    final ar = sp(done, .2, .7);
    if (ar > 0) {
      canvas.save();
      canvas.translate(0, -44 * back(ar));
      group(canvas, ar, () {
        canvas.save();
        canvas.translate(150, 150);
        canvas.save();
        canvas.translate(0, 4);
        const sr = Rect.fromLTWH(-24, -24, 48, 48);
        blurred(
          canvas,
          sr,
          3,
          (m) => canvas.drawRRect(
            rr(-24, -24, 48, 48, 8),
            fill(a(kBlack, .25))..maskFilter = m,
          ),
          fx: -.3,
          fy: -.3,
          fw: 1.6,
          fh: 1.6,
        );
        canvas.restore();
        canvas.drawRRect(
          rr(-24, -24, 48, 48, 8),
          shade(
            lin(
              sr,
              0,
              0,
              1,
              1,
              [cmix(V, .6, hx('#ffcf8a')), cupD],
              const [0, 1],
            ),
          ),
        );
        const hs = [6.0, 12.0, 8.0, 14.0, 9.0, 5.0];
        for (final (i, x) in const [
          -14.0,
          -8.0,
          -2.0,
          4.0,
          10.0,
          16.0,
        ].indexed) {
          canvas.drawRRect(
            rr(x - 1.6, -hs[i], 3.2, hs[i] * 2, 1.6),
            fill(a(kWhite, .9)),
          );
        }
        canvas.drawRRect(rr(-18, 14, 22, 3, 1.5), fill(a(kWhite, .6)));
        canvas.restore();
      });
      canvas.restore();
    }

    // the headphones (lift a little when you are in; an error shakes them)
    canvas.save();
    var hx0 = 0.0, hy0 = -4 * math.sin(math.pi * sp(done, 0, .5));
    if (erring) {
      final r = run(e, errorMs, 380);
      if (r != null) {
        hx0 = keys(r, const [0, .25, .55, 1], const [0, -6, 5, 0]);
        hy0 = 0;
      }
    }
    canvas.translate(hx0, hy0);
    final band = svgPath('M82 120V96Q82 30 150 30Q218 30 218 96V120');
    canvas.drawPath(
      band,
      stroke(kWhite, 12, cap: StrokeCap.round)
        ..shader = lin(
          band.getBounds(),
          0,
          0,
          0,
          1,
          [hx('#4a4752'), hx('#201e26')],
          const [0, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M94 92Q96 44 150 44Q204 44 206 92'),
      stroke(hx('#2a2830'), 7, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M100 70Q116 42 150 40'),
      stroke(a(kWhite, .3), 2.4, cap: StrokeCap.round),
    );
    canvas.drawRRect(rr(78, 94, 8, 26, 3), fill(hx('#8d8a96')));
    canvas.drawRRect(rr(214, 94, 8, 26, 3), fill(hx('#8d8a96')));
    for (final (i, (x, side)) in const [(70.0, -1.0), (230.0, 1.0)].indexed) {
      final ring = stop ? .999 : math.min(.999, fills[i] + done);
      final ro = stop ? 1.0 : (.75 + .25 * done + breathe).clamp(0.0, 1.0);
      _cup(canvas, x, side, V, cupD, ring, stop ? C.error : kWhite, ro);
    }
    canvas.restore();

    tagOk(canvas, C, 'Up next', 150, 14, sp(done, .45, 1));
    tagErr(canvas, C, bad, 150, 14, e, errorMs);
    if (off) canvas.restore();
  }

  void _cup(
    Canvas canvas,
    double x,
    double side,
    Color V,
    Color cupD,
    double ring,
    Color ringC,
    double ro,
  ) {
    canvas.save();
    canvas.translate(x, 128);
    canvas.scale(1.15);
    canvas.drawRRect(
      rr(side < 0 ? 18 : -26, -16, 8, 32, 4),
      fill(hx('#2a2830')),
    );
    final sh = ell(side * -6, 2, 34, 40);
    blurred(
      canvas,
      sh,
      3,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .2))..maskFilter = m),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );
    final cup = ell(0, 0, 32, 38);
    canvas.drawOval(
      cup,
      shade(
        svgRadial(
          cup,
          const Offset(.35, .3),
          .8,
          [cmix(V, .7, kWhite), V, cupD],
          const [0, .55, 1],
        ),
      ),
    );
    final cx = side * -4;
    canvas.drawOval(ell(cx, 0, 25, 31), fill(cupD));
    canvas.save();
    final grill = ell(cx, 0, 18, 23);
    canvas.clipPath(Path()..addOval(grill));
    dots(canvas, grill, 4, .9, fill(a(kBlack, .35)));
    canvas.restore();
    canvas.drawPath(
      svgPath('M-18 -26q14 -12 30 -4'),
      stroke(a(kWhite, .45), 3, cap: StrokeCap.round),
    );
    canvas.drawOval(ell(cx, 0, 25, 31), stroke(a(kBlack, .35), 5));
    // the progress ring: an ellipse from its top, clockwise, with a glow (blur 2 merged under it)
    canvas.save();
    canvas.translate(cx, 0);
    canvas.rotate(-math.pi / 2);
    final path = svgTrim(ellPath(0, 0, 31, 25), ring);
    group(canvas, ro, () {
      canvas.drawPath(
        path,
        stroke(ringC, 5, cap: StrokeCap.round)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
      canvas.drawPath(path, stroke(ringC, 5, cap: StrokeCap.round));
    });
    canvas.restore();
    canvas.restore();
  }
}
