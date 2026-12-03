import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/medical.js `medical-tooth`: a dental app, signed in by phone. A glossy molar on a
/// gum line, dulled by six stains, and a toothbrush in the brand colour. The brush works as you
/// type: the number lifts three stains, the code the rest while the enamel's shine grows. When you
/// are in the brush leaves and glints flash, with a "Bright" pill. An error lets two stains back and
/// the tooth flinches.
class MedicalToothHero extends AuVectorHero {
  const MedicalToothHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _t =
      'M106 92c-6-30 14-44 30-40 8 2 10 6 14 6s6-4 14-6c16-4 36 10 30 40-3 15-10 22-12 36-3 22-4 50-14 52-9 2-10-26-18-34-8 8-9 36-18 34-10-2-11-30-14-52-2-14-9-21-12-36z';
  static const _gum =
      'M84 146c22-14 44-18 66-12 22-6 44-2 66 12v24c-22 14-110 14-132 0z';
  static const _stains = [
    (124.0, 76.0, 9.0, .1),
    (176.0, 70.0, 7.0, .22),
    (150.0, 104.0, 8.0, .36),
    (132.0, 116.0, 6.0, .58),
    (172.0, 112.0, 7.0, .7),
    (182.0, 92.0, 5.0, .82),
  ];
  static const _gl = [(118.0, 58.0, 1.2), (196.0, 86.0, .9), (150.0, 40.0, .8)];
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  static double _clean(double x) => .5 * sp(x, .02, .45) + .5 * sp(x, .5, .85);

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, P = C.primary;
    final done = sp(q, .93, 1), err = bad != null && bad != 'offline';
    final moving = t > 0, off = bad == 'offline';
    final cl = _clean(q);
    double sk(int i) => sp(cl, _stains[i].$4 - .08, _stains[i].$4 + .02);

    if (off) filterLayer(cv, grayscaleM(1), .65);
    if (done > 0) {
      final g = ell(150, 110, 150, 110);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .35), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    cv.drawOval(
      ell(150, 212, 92, 8),
      fillP(a(_black, .14))..maskFilter = blur(5),
    );

    cv.save();
    cv.translate(150, 120);
    cv.scale(1.2);
    cv.translate(-150, -118);

    // the tooth (fill-box origin: centre bottom of its box, (150, 210))
    cv.save();
    if (jolting(f)) {
      final r = kf(
        const [0, -3, 2.4, -1, 0],
        f.err,
        offs: const [0, .25, .55, .8, 1],
      );
      cv.translate(150, 210);
      cv.rotate(rad(r));
      cv.translate(-150, -210);
    }
    cv.translate(0, 4 * done - 4 * back(done));
    final tooth = svgPath(_t);
    cv.drawPath(
      tooth,
      Paint()
        ..shader = svgRadial(
          tightBox(_t),
          const Offset(.38, .3),
          .8,
          const [_white, Color(0xFFF1F4F6), Color(0xFFCFD8DE)],
          const [0, .55, 1],
        ),
    );
    cv.save();
    cv.clipPath(tooth);
    for (final (i, (x, y, r, _)) in _stains.indexed) {
      final back2 = err && i < 2 ? .7 : 0.0;
      final o = math.max(back2, 1 - sk(i));
      if (o <= 0) continue;
      final e = ell(x, y, r, r * .8);
      cv.drawOval(
        e,
        Paint()
          ..shader = svgRadial(
            e,
            const Offset(.5, .5),
            .5,
            const [Color(0xD9C9A15A), Color(0x8CD9B77A), Color(0x00D9B77A)],
            const [0, .7, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, o),
      );
    }
    cv.drawPath(
      svgPath('M100 130c30 10 70 10 100 0v80h-100z'),
      fillP(a(const Color(0xFFB9C4CC), .35)),
    );
    cv.drawPath(
      svgPath('M118 66c4-10 14-12 20-8-8 2-14 8-16 16z'),
      fillP(a(_white, .35 + .6 * cl)),
    );
    cv.drawPath(
      svgPath('M168 60c10-2 20 4 22 12-6-6-14-8-22-6z'),
      fillP(a(_white, .15 + .7 * cl)),
    );
    cv.restore();
    cv.drawPath(tooth, strokeP(a(const Color(0xFF9FB0BB), .55), 1.4));
    cv.drawPath(
      svgPath(_gum),
      Paint()
        ..shader = svgLinear(
          tightBox(_gum),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFF4A6B2), Color(0xFFD9707F)],
          const [0, 1],
        ),
    );
    cv.drawPath(
      svgPath('M84 146c22-14 44-18 66-12 22-6 44-2 66 12'),
      roundP(a(_white, .45), 2),
    );
    cv.drawPath(svgPath('M96 160c18 6 36 8 54 8'), roundP(a(_white, .3), 2));
    cv.restore();

    // the glints (white stars with a brand glow)
    final go = done * (moving ? .8 + .2 * math.sin(t * 3) : 1);
    if (go > 0) {
      groupAlpha(cv, go);
      final star = svgPath(
        'M0-12C1-3 3-1 12 0 3 1 1 3 0 12-1 3-3 1-12 0-3-1-1-3 0-12z',
      );
      for (final (i, (x, y, s)) in _gl.indexed) {
        final k = back(sp(done, i * .15, i * .15 + .5));
        if (k <= 0) continue;
        cv.save();
        cv.translate(x, y);
        cv.scale(s * k);
        // feDropShadow stdDeviation 2 in the group's units (outside the star's own scale)
        cv.drawPath(star, fillP(a(P, .9))..maskFilter = blur(2 / (s * k)));
        cv.drawPath(star, fillP(_white));
        cv.restore();
      }
      cv.restore();
    }

    // the brush scrubs over the stain it is on, then lifts away
    var ti = -1;
    for (var i = 0; i < 6; i++) {
      if (sk(i) < 1) {
        ti = i;
        break;
      }
    }
    final target = _stains[ti == -1 ? 5 : ti];
    final working = q > .02 && q < .86 && bad == null;
    // the foam (only while it moves)
    if (working && moving) {
      for (var i = 0; i < 5; i++) {
        final ph = (t * .8 + i * .2) % 1;
        final fo = math.sin(math.pi * ph) * .9;
        final c = Offset(
          target.$1 - 8 + i * 5 + math.sin(i * 2 + t) * 3,
          target.$2 - 6 - ph * 16,
        );
        final r = 2.0 + (i % 3);
        cv.drawCircle(c, r, fillP(a(_white, fo)));
        cv.drawCircle(c, r, strokeP(a(P, .3 * fo), 1));
      }
    }
    final scrub = moving && working ? math.sin(t * 16) * 6 : 0.0;
    final bx = working ? target.$1 + 30 : 214.0,
        by = working ? target.$2 - 22 : 46.0;
    final bo = 1 - done;
    if (bo > 0) {
      cv.save();
      cv.translate(bx + scrub + 60 * eo(done), by - 40 * eo(done));
      groupAlpha(cv, bo);
      cv.rotate(rad(-24));
      List<Color> h() => [
        mixc(P, 75, _black),
        P,
        mixc(P, 60, _white),
        mixc(P, 80, _black),
      ];
      const hs = [0.0, .4, .6, 1.0];
      const r1 = Rect.fromLTWH(0, -6, 118, 12),
          r2 = Rect.fromLTWH(-36, -5, 40, 10);
      cv.drawRRect(
        RRect.fromRectAndRadius(r1, const Radius.circular(6)),
        Paint()
          ..shader = svgLinear(r1, Offset.zero, const Offset(1, 0), h(), hs),
      );
      rect(cv, 40, -3.5, 60, 3, 1.5, fillP(a(_white, .35)));
      cv.drawRRect(
        RRect.fromRectAndRadius(r2, const Radius.circular(4)),
        Paint()
          ..shader = svgLinear(r2, Offset.zero, const Offset(1, 0), h(), hs),
      );
      for (var i = 0; i < 9; i++) {
        rect(
          cv,
          -34 + i * 4.2,
          5,
          3,
          13,
          1.4,
          fillP(i.isOdd ? _white : mixc(P, 35, _white)),
        );
      }
      cv.restore();
      cv.restore();
    }
    cv.restore();

    okPill(cv, C, 'Bright', 150, 18, done);
    errPill(cv, f, 150, 18, errorMs);
    if (off) cv.restore();
  }
}
