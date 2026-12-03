import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/entertainment-2.js `entertainment-tv`: a round little TV in the brand colour.
/// Each step paints another band of a rainbow on its rainy screen; sending, the aerials quiver;
/// you're in: the sun pops out and the TV hops ("Hooray"). An error turns the screen to fuzz and
/// droops the aerials; offline, grey.
class EntertainmentTvHero extends AuVectorHero {
  const EntertainmentTvHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _bands = [
    0xff5b5b,
    0xff9f43,
    0xffd93d,
    0x5cd67a,
    0x4db5ff,
    0x8f6bff,
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final vh = [
      C.hex['band'],
      C.hex['primary'],
      C.hex['hl'],
    ].firstWhere((x) => entChroma(x) > .28, orElse: () => entVivid(C))!;
    final V = AuHex.color(vh), shell = cmix(V, .78, kBlack);
    final stop = bad != null && bad != 'offline';
    final erring = stop && e < 1;
    final moving = f.t > 0, t = f.t;
    final done = stop ? 0.0 : esp(q, .92, 1);
    if (bad == 'offline') greyLayer(canvas, .7);

    // the error's jolt moves the whole svg (CSS px ≈ viewBox units; origin its centre)
    canvas.save();
    if (erring) {
      final p = subP(e, 400, 400);
      const at = [0.0, .25, .55, 1.0];
      canvas.translate(150, 115);
      canvas.translate(keyframes(p, at, const [0, -6, 5, 0]), 0);
      canvas.rotate(keyframes(p, at, const [0, -2, 1.5, 0]) * math.pi / 180);
      canvas.translate(-150, -115);
    }

    final hop = math.sin(math.pi * esp(done, .3, .7));
    blurEllipse(
      canvas,
      150,
      208,
      70 - 16 * hop,
      7,
      op(kBlack, .22 - .1 * hop),
      5,
    );

    canvas.save();
    canvas.translate(0, -10 * hop);
    canvas.translate(150, 200);
    canvas.scale(1 + .04 * hop, 1 - .03 * hop);
    canvas.translate(-150, -200);

    // the aerials
    final quiv = !stop && q > .86 && done < .2 && moving
        ? 4 * math.sin(t * 30)
        : 0.0;
    final bs = esp(done, .3, 1);
    final bounce = 16 * math.sin(math.pi * 3 * bs) * (1 - bs);
    void aerial(
      double deg,
      double px,
      String d,
      double bx,
      double by,
      int col,
    ) {
      canvas.save();
      canvas.translate(px, 52);
      canvas.rotate(deg * math.pi / 180);
      canvas.translate(-px, -52);
      canvas.drawPath(
        svgPath(d),
        strokeP(hx(0x3a3d46), 3.4, cap: StrokeCap.round),
      );
      canvas.drawCircle(Offset(bx, by), 7, fillP(hx(col)));
      canvas.drawCircle(Offset(bx - 2.5, by - 2.5), 2.4, fillP(op(kWhite, .6)));
      canvas.restore();
    }

    aerial(
      (stop ? -34 : 0) + quiv - bounce,
      128,
      'M128 52L90 34',
      90,
      34,
      0xff5b8a,
    );
    aerial(
      (stop ? 34 : 0) - quiv + bounce,
      172,
      'M172 52L212 36',
      212,
      36,
      0x4db5ff,
    );
    canvas.drawOval(ell(150, 54, 22, 8), fillP(hx(0x3a3d46)));
    canvas.drawPath(
      svgPath('M118 182l-6 18h18l2-18zM182 182l6 18h-18l-2-18z'),
      fillP(shell),
    );
    canvas.drawRRect(rrect(104, 196, 30, 8, 4), fillP(hx(0x3a3d46)));
    canvas.drawRRect(rrect(166, 196, 30, 8, 4), fillP(hx(0x3a3d46)));
    const body = Rect.fromLTWH(78, 52, 144, 134);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(40)),
      Paint()
        ..shader = svgRadial(
          body,
          const Offset(.35, .25),
          .9,
          [cmix(V, .65, kWhite), V, shell],
          const [0, .55, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M100 60Q150 50 200 60'),
      strokeP(op(kWhite, .55), 4, cap: StrokeCap.round),
    );
    canvas.drawRRect(rrect(90, 64, 120, 92, 25), fillP(op(shell, .55)));

    // the screen
    const sr = Rect.fromLTWH(96, 70, 108, 80);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(sr, const Radius.circular(20)));
    canvas.drawRect(
      sr,
      Paint()
        ..shader = svgLinear(
          sr,
          Offset.zero,
          const Offset(0, 1),
          [hx(0x8fa3b8), hx(0xc7d3df)],
          const [0, 1],
        ),
    );
    final clear = esp(q, .2, .85);
    if (clear > 0) {
      canvas.drawRect(
        sr,
        Paint()
          ..shader = svgLinear(
            sr,
            Offset.zero,
            const Offset(0, 1),
            [op(hx(0x7cc8ff), clear), op(hx(0xd9f0ff), clear)],
            const [0, 1],
          ),
      );
    }
    for (final (i, b) in _bands.indexed) {
      final k = eout(esp(q, .1 + i * .12, .18 + i * .12));
      if (k <= 0) continue;
      final r = 42.0 - i * 7;
      canvas.drawPath(
        svgTrim(
          svgPath('M${108 + i * 7} 150A$r $r 0 0 1 ${192 - i * 7} 150'),
          k,
        ),
        strokeP(hx(b), 7.4),
      );
    }
    final sk = esp(done, .2, .6);
    if (sk > 0) {
      canvas.save();
      canvas.translate(178, 90);
      canvas.scale(.4 + .6 * eback(sk));
      canvas.rotate(40 * sk * math.pi / 180);
      canvas.translate(-178, -90);
      final sun = hx(0xffd93d);
      canvas.drawCircle(const Offset(178, 90), 10, fillP(op(sun, sk)));
      for (var i = 0; i < 8; i++) {
        canvas.save();
        canvas.translate(178, 90);
        canvas.rotate(i * 45 * math.pi / 180);
        canvas.translate(-178, -90);
        canvas.drawPath(
          svgPath('M178 75v-5'),
          strokeP(op(sun, sk), 3, cap: StrokeCap.round),
        );
        canvas.restore();
      }
      canvas.restore();
    }
    // the clouds
    canvas.save();
    canvas.translate(-30 * done, 0);
    alphaLayer(canvas, 1 - .6 * done);
    final cw = fillP(hx(0xeef2f6));
    canvas.drawOval(ell(122, 84, 16, 9), cw);
    canvas.drawOval(ell(134, 80, 12, 9), cw);
    canvas.drawOval(ell(170, 96, 13, 7), cw);
    canvas.restore();
    canvas.restore();
    // the rain
    final ro = stop ? 0.0 : 1 - esp(q, .1, .5);
    if (ro > 0) {
      canvas.save();
      canvas.translate(0, moving ? (t * 30) % 14 : 0);
      final rp = strokeP(op(hx(0x6f8aa6), ro), 2, cap: StrokeCap.round);
      for (var i = 0; i < 9; i++) {
        canvas.drawPath(
          svgPath('M${104 + i * 11} ${94 + (i % 3) * 14}l-3 7'),
          rp,
        );
      }
      canvas.restore();
    }
    // the fuzz (feTurbulence over the filter region, -10 % / 120 % of the rect)
    if (stop) {
      alphaLayer(canvas, .9);
      canvas.drawPicture(
        fuzzPicture(const Rect.fromLTWH(85.2, 62, 129.6, 96), 1.4),
      );
      canvas.restore();
    }
    canvas.drawPath(
      svgPath('M100 74q20-6 40 0'),
      strokeP(op(kWhite, .5), 5, cap: StrokeCap.round),
    );
    canvas.restore();

    // the knobs and the grille
    for (final x in const [114.0, 134.0]) {
      canvas.drawCircle(Offset(x, 168), 6, fillP(shell));
      canvas.drawCircle(Offset(x, 168), 3, fillP(op(kWhite, .5)));
    }
    for (final x in const [168.0, 176.0, 184.0, 192.0]) {
      canvas.drawRRect(rrect(x, 164, 4, 10, 2), fillP(shell));
    }
    canvas.restore();

    tagOk(canvas, C, 'Hooray', 150, 18, esp(done, .4, 1));
    tagErr(canvas, C, bad, 150, 18, e, 400);
    canvas.restore();
    if (bad == 'offline') canvas.restore();
  }
}
