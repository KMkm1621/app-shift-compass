import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/entertainment-2.js `entertainment-camera`: a studio camera on its pedestal. The
/// viewfinder warms up, the lens zooms out and the floor count runs 3, 2, 1 as the form fills;
/// sending, the tally lamp flickers; you're in: the tally goes red and LIVE blooms ("On air").
/// An error drops the viewfinder to bars and the count to a dash; offline, grey.
class EntertainmentCameraHero extends AuVectorHero {
  const EntertainmentCameraHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final V = AuHex.color(entVivid(C));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final moving = f.t > 0, t = f.t;
    final done = stop ? 0.0 : esp(q, .93, 1);
    final live = esp(done, .3, .6);
    const red = Color(0xFFFF4B3E), dark = Color(0xFF5A1F1C);
    if (off) greyLayer(canvas, .7);

    // the brand bloom behind
    final blo = off ? .1 : .3 + .25 * esp(q, .1, .85) + .45 * live;
    final bl = ell(160, 106, 130, 90);
    canvas.drawOval(
      bl,
      Paint()
        ..shader = svgRadial(
          bl,
          const Offset(.5, .5),
          .5,
          [op(V, .45 * blo), op(V, 0)],
          const [0, 1],
        ),
    );
    blurEllipse(canvas, 150, 210, 96, 9, op(kBlack, .3), 5);

    // the pedestal
    canvas.drawPath(
      svgPath('M108 210l22-26h40l22 26'),
      strokeP(hx(0x3a3e48), 7, cap: StrokeCap.round),
    );
    for (final x in const [104.0, 150.0, 196.0]) {
      canvas.drawCircle(Offset(x, 208), 6, fillP(hx(0x20232a)));
      canvas.drawCircle(Offset(x, 208), 2.4, fillP(hx(0x6b707c)));
    }
    const pd = Rect.fromLTWH(140, 128, 20, 62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(pd, const Radius.circular(4)),
      Paint()
        ..shader = svgLinear(
          pd,
          Offset.zero,
          const Offset(1, 0),
          [hx(0x5c616d), hx(0x9aa0ab), hx(0x4a4e58)],
          const [0, .4, 1],
        ),
    );
    canvas.drawRRect(rrect(128, 180, 44, 10, 5), fillP(hx(0x3a3e48)));
    canvas.drawRRect(rrect(132, 122, 36, 12, 4), fillP(hx(0x3a3e48)));
    final arm = strokeP(hx(0x2a2d35), 5, cap: StrokeCap.round);
    canvas.drawPath(svgPath('M118 124L72 152'), arm);
    canvas.drawPath(svgPath('M118 126L74 168'), arm);
    canvas.drawRRect(rrect(64, 146, 14, 10, 4), fillP(hx(0x15171c)));
    canvas.drawRRect(rrect(66, 162, 14, 10, 4), fillP(hx(0x15171c)));

    // the camera (an error jolts it about 150 120)
    canvas.save();
    if (erring) {
      final p = subP(e, 380, 380);
      const at = [0.0, .3, .65, 1.0];
      canvas.translate(150, 120);
      canvas.translate(0, keyframes(p, at, const [0, 3, -1, 0]));
      canvas.rotate(keyframes(p, at, const [0, 1.2, -.4, 0]) * math.pi / 180);
      canvas.translate(-150, -120);
    }
    // the lens
    canvas.save();
    canvas.translate(-10 + 12 * eout(esp(q, .1, .85)), 0);
    final ln = svgPath('M196 88H246Q252 88 252 94V118Q252 124 246 124H196Z');
    canvas.drawPath(
      ln,
      Paint()
        ..shader = svgLinear(
          ln.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          [hx(0x3b3f49), hx(0x5a5f6c), hx(0x262930), hx(0x15171c)],
          const [0, .3, .6, 1],
        ),
    );
    canvas.drawRRect(rrect(214, 86, 8, 40, 2), fillP(hx(0x15171c)));
    canvas.drawRRect(rrect(230, 86, 5, 40, 2), fillP(op(hx(0x15171c), .7)));
    canvas.drawOval(ell(252, 106, 5, 18), fillP(hx(0x0f1116)));
    canvas.drawOval(
      ell(252, 104, 2.4, 11),
      fillP(op(cmix(V, .55, hx(0x6a8cff)), .7)),
    );
    canvas.drawPath(svgPath('M198 92H246'), strokeP(op(kWhite, .2), 2));
    canvas.restore();
    // the body
    const bd = Rect.fromLTWH(88, 80, 114, 54);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bd, const Radius.circular(9)),
      Paint()
        ..shader = svgLinear(
          bd,
          Offset.zero,
          const Offset(0, 1),
          [hx(0x4a4f5c), hx(0x2e323c), hx(0x1c1f26)],
          const [0, .45, 1],
        ),
    );
    canvas.drawRect(const Rect.fromLTWH(88, 118, 114, 6), fillP(V));
    canvas.drawPath(
      svgPath('M94 84H196'),
      strokeP(op(kWhite, .22), 2, cap: StrokeCap.round),
    );
    canvas.drawRRect(rrect(150, 90, 28, 22, 4), fillP(hx(0x0c0d10)));
    final ct = stop
        ? '–'
        : done > .3
        ? '●'
        : q >= .6
        ? '1'
        : q >= .3
        ? '2'
        : '3';
    // '●': the bundled Inter has no U+25CF (Chrome falls back to a system face); drawn as
    // the glyph's ink measured in Chrome (800 16px, centred on 164: a 13.2 px disc at y 101.4).
    if (ct == '●') {
      canvas.drawCircle(const Offset(164.16, 101.36), 6.58, fillP(red));
    } else {
      svgText(
        canvas,
        ct,
        164,
        107,
        size: 16,
        weight: 800,
        color: done > .3
            ? red
            : stop
            ? C.error
            : V,
      );
    }
    canvas.drawRRect(rrect(96, 90, 44, 6, 3), fillP(hx(0x15171c)));
    canvas.drawCircle(const Offset(100, 106), 3, fillP(hx(0x15171c)));
    canvas.drawCircle(const Offset(110, 106), 3, fillP(hx(0x15171c)));
    // the viewfinder
    canvas.drawPath(svgPath('M78 80V68'), strokeP(hx(0x2a2d35), 6));
    canvas.drawRRect(rrect(62, 38, 62, 44, 6), fillP(hx(0x23262e)));
    canvas.drawRRect(rrect(62, 38, 62, 4, 2), fillP(op(kWhite, .15)));
    canvas.drawRRect(rrect(68, 44, 50, 32, 2), fillP(hx(0x07080b)));
    final vfo = stop ? 0.0 : .25 + .55 * esp(q, .05, .3) + .2 * done;
    final sc = rrect(68, 44, 50, 32, 2);
    if (vfo > 0) {
      canvas.save();
      canvas.clipRRect(sc);
      alphaLayer(canvas, vfo);
      const vr = Rect.fromLTWH(68, 44, 50, 32);
      canvas.drawRect(
        vr,
        Paint()
          ..shader = svgLinear(
            vr,
            Offset.zero,
            const Offset(0, 1),
            [cmix(V, .45, hx(0x1a2240)), hx(0x0d1222)],
            const [0, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M68 66h50v10H68z'),
        fillP(cmix(V, .4, hx(0x2b2f3f))),
      );
      canvas.drawRRect(rrect(80, 62, 26, 6, 1.5), fillP(hx(0xd9dde6)));
      canvas.drawCircle(const Offset(93, 56), 5, fillP(hx(0xe8c4a0)));
      canvas.drawPath(svgPath('M86 66q7-9 14 0'), fillP(V));
      final rec = live * (moving ? (math.sin(t * 4) > -.3 ? 1 : .2) : 1);
      if (rec > 0) {
        canvas.drawRRect(rrect(71, 47, 14, 5, 2.5), fillP(op(red, rec)));
      }
      canvas.restore();
      canvas.restore();
    }
    if (stop) {
      canvas.save();
      canvas.clipRRect(sc);
      const bars = [
        0xc9c9c9,
        0xc9c43a,
        0x3ac4c4,
        0x3ac43a,
        0xc43ac4,
        0xc43a3a,
        0x3a3ac4,
      ];
      for (final (i, b) in bars.indexed) {
        canvas.drawRect(Rect.fromLTWH(68 + i * 7.2, 44, 7.4, 32), fillP(hx(b)));
      }
      canvas.restore();
    }
    // the tally lamp
    final go = live * (moving ? .85 + .15 * math.sin(t * 3) : 1);
    if (go > 0) {
      canvas.drawCircle(
        const Offset(190, 74),
        22,
        Paint()
          ..shader = svgRadial(
            ell(190, 74, 22, 22),
            const Offset(.5, .5),
            .5,
            [op(red, .9 * go), op(red, 0)],
            const [0, 1],
          ),
      );
    }
    canvas.drawRRect(rrect(182, 70, 16, 10, 3), fillP(hx(0x15171c)));
    final flick = !stop && q > .86 && done < .3
        ? (moving ? (math.sin(t * 16) > 0 ? .6 : .2) : .5)
        : 0.0;
    final tally = off
        ? hx(0x3a3a3a)
        : live > 0
        ? cmix(red, jsRound(live * 100) / 100, dark)
        : flick > 0
        ? cmix(red, jsRound(flick * 100) / 100, dark)
        : dark;
    canvas.drawRRect(rrect(184, 72, 12, 6, 2), fillP(tally));
    for (var i = 0; i < 2; i++) {
      final k = esp(done, .3 + i * .15, .85 + i * .15);
      if (k > 0 && k < 1) {
        canvas.drawCircle(
          const Offset(190, 75),
          10 + 70 * eout(k),
          strokeP(op(red, (1 - k) * .9), 2.4),
        );
      }
    }
    canvas.restore();

    tagOk(canvas, C, 'On air', 150, 16, esp(done, .4, 1));
    tagErr(canvas, C, bad, 150, 16, e, 380);
    if (off) canvas.restore();
  }
}
