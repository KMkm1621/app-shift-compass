import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/medical.js `medical-vials`: a lab-tests app. Four empty sample tubes with
/// colour-coded caps stand in a rack; each field you fill draws one sample (a meniscus and a rising
/// bubble). A scan line sweeps the rack while it sends; a results card with four checks rises when
/// you are in, with a "Results ready" pill. An error flags the last tube red and rocks the drawing.
class MedicalVialsHero extends AuVectorHero {
  const MedicalVialsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _xs = [102.0, 134.0, 166.0, 198.0];
  static const _at = [.3, .45, .6, .75];
  static const double _top = 66, _bot = 168;
  static const _liq = [
    (Color(0xFFC4303C), Color(0xFF8E1A26)),
    (Color(0xFFB52A36), Color(0xFF7C1520)),
    (Color(0xFFF2C860), Color(0xFFD99A2A)),
    (Color(0xFFF3DC8C), Color(0xFFE0B85A)),
  ];
  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final c0 = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = paperBrand(c0).c, ink = paperInk(c0).c;
    final caps = [
      P,
      mixc(P, 35, const Color(0xFFD94A5A)),
      mixc(P, 25, const Color(0xFFE8B23A)),
      mixc(P, 30, const Color(0xFF3AA676)),
    ];
    final rack = mixc(P, 12, _white),
        rackD = mixc(P, 30, const Color(0xFFC9CCD6));
    final done = sp(q, .93, 1), err = bad != null && bad != 'offline';
    final moving = t > 0;
    final off = bad == 'offline';

    if (off) filterLayer(cv, grayscaleM(1), .65);
    cv.save();
    if (jolting(f)) {
      final r = kf(
        const [0, -1.2, 1, -.4, 0],
        f.err,
        offs: const [0, .25, .55, .8, 1],
      );
      cv.translate(150, 115);
      cv.rotate(rad(r));
      cv.translate(-150, -115);
    }

    if (done > 0) {
      final g = ell(150, 110, 150, 110);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(c0.primary, .32), a(c0.primary, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    cv.drawOval(
      ell(150, 212, 104, 8),
      fillP(a(_black, .16))..maskFilter = blur(5),
    );

    // the rack
    final base = svgPath('M58 168h184l10 22H48z');
    cv.drawPath(
      base,
      Paint()
        ..shader = svgLinear(
          base.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          [_white, rack],
          const [0, 1],
        ),
    );
    cv.drawPath(
      svgPath('M48 190h204v8a4 4 0 0 1-4 4H52a4 4 0 0 1-4-4z'),
      fillP(rackD),
    );
    rect(cv, 62, 194, 10, 4, 2, fillP(a(_black, .1)));
    rect(cv, 228, 194, 10, 4, 2, fillP(a(_black, .1)));
    rect(cv, 70, 72, 8, 98, 3, fillP(rackD));
    rect(cv, 222, 72, 8, 98, 3, fillP(rackD));

    // the tubes
    var last = 0;
    final ks = <double>[];
    for (var i = 0; i < 4; i++) {
      final k = eo(sp(q, _at[i] - .07, _at[i]));
      ks.add(k);
      if (k > .5) last = i;
    }
    for (var i = 0; i < 4; i++) {
      final x = _xs[i], k = ks[i];
      final s = sp(done, i * .1, i * .1 + .5);
      cv.save();
      cv.translate(0, -6 * back(s) + 6 * s);
      rect(cv, x - 10, _top, 20, _bot - _top, 10, fillP(a(_white, .55)));
      cv.save();
      cv.clipRRect(rr(x - 10, _top, 20, _bot - _top, 10));
      cv.save();
      cv.translate(0, 80 * (1 - k));
      final lr = Rect.fromLTWH(x - 11, _bot - 80, 22, 90);
      cv.drawRect(
        lr,
        Paint()
          ..shader = svgLinear(
            lr,
            Offset.zero,
            const Offset(1, 0),
            [_liq[i].$2, _liq[i].$1, _liq[i].$2],
            const [0, .4, 1],
          ),
      );
      cv.drawOval(ell(x, _bot - 80, 10, 2.6), fillP(_liq[i].$1));
      cv.drawOval(ell(x - 2, _bot - 80.5, 5, 1), fillP(a(_white, .45)));
      cv.restore();
      final fr = moving ? (t * .5 + i * .27) % 1 : .4;
      final bo = k > .9 ? .6 * math.sin(math.pi * fr) : 0.0;
      if (bo > 0) {
        cv.drawCircle(
          Offset(x + 3, _bot - 20 - fr * 60 * k),
          1.8,
          fillP(a(_white, bo)),
        );
      }
      cv.restore();
      cv.drawRRect(
        rr(x - 10, _top, 20, _bot - _top, 10),
        strokeP(a(ink, .22), 1.2),
      );
      rect(cv, x - 6, _top + 8, 3, _bot - _top - 22, 1.5, fillP(a(_white, .8)));
      cv.drawRect(Rect.fromLTWH(x - 10, _top + 68, 20, 26), fillP(_white));
      cv.drawRect(
        Rect.fromLTWH(x - 10, _top + 68, 20, 5),
        fillP(a(caps[i], .85)),
      );
      for (var b = 0; b < 7; b++) {
        cv.drawRect(
          Rect.fromLTWH(x - 7 + b * 2.1, _top + 77, b % 3 != 0 ? .9 : 1.5, 10),
          fillP(a(ink, .7)),
        );
      }
      rect(cv, x - 12, _top - 14, 24, 18, 4, fillP(caps[i]));
      rect(cv, x - 12, _top - 14, 24, 5, 2.5, fillP(a(_white, .28)));
      for (var b = 0; b < 4; b++) {
        rect(cv, x - 9 + b * 5.4, _top - 8, 1.6, 10, .8, fillP(a(_black, .16)));
      }
      if (err && i == last) {
        cv.drawCircle(Offset(x, _top - 24), 7, fillP(c0.error));
      }
      cv.restore();
    }

    // the bar across the tubes
    cv.drawRRect(rr(66, 112, 168, 16, 5), fillP(rack));
    cv.drawRRect(rr(66, 112, 168, 16, 5), strokeP(rackD, 1));
    for (final x in _xs) {
      cv.drawOval(ell(x, 114, 11, 2.6), fillP(a(_black, .1)));
    }
    rect(cv, 66, 112, 168, 4, 2, fillP(a(_white, .8)));

    // the results card rises from behind the rack
    final co = math.min(1.0, done * 2.5);
    if (co > 0) {
      final rk = back(done);
      cv.save();
      cv.translate(0, 24 - 24 * rk);
      groupAlpha(cv, co);
      cv.translate(150, 116);
      cv.rotate(rad(-4));
      cv.translate(-150, -116);
      final body = rectPath(90, 74, 120, 86, 10);
      dropShadow(cv, body, 0, 8, 8, _black, .14);
      cv.drawPath(body, fillP(_white));
      rect(cv, 102, 85, 44, 7, 3.5, fillP(a(ink, .7)));
      rect(cv, 186, 83, 12, 12, 6, fillP(a(P, .9)));
      for (var i = 0; i < 4; i++) {
        final ro = sp(done, .3 + i * .12, .5 + i * .12);
        if (ro <= 0) continue;
        groupAlpha(cv, ro);
        final y = 102.0 + i * 13;
        rect(cv, 102, y, 54.0 + (i % 2) * 18, 5, 2.5, fillP(a(ink, .22)));
        cv.drawCircle(Offset(192, 104.5 + i * 13), 5, fillP(c0.ok));
        cv.drawPath(
          svgPath('M189.6 ${104.5 + i * 13}l1.8 1.8 3.2-3.4'),
          roundP(_white, 1.6, joinRound: true),
        );
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }

    // the scan line sweeps the rack while it sends
    final sk = sp(q, .86, .93);
    final sx = 80 + 130 * (moving && q > .86 && q < .93 ? (t * .9) % 1 : sk);
    final so = bad != null
        ? 0.0
        : math.sin(math.pi * math.min(1, sk * 1.05)) * (1 - done) +
              (sk >= 1 && done < 1 ? .4 : 0);
    if (so > 0) {
      final sr = Rect.fromLTWH(sx, 48, 18, 128);
      cv.drawRect(
        sr,
        Paint()
          ..shader = svgLinear(
            sr,
            Offset.zero,
            const Offset(1, 0),
            [a(P, 0), a(P, .55), a(P, 0)],
            const [0, .5, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, so.clamp(0.0, 1.0)),
      );
    }

    okPill(cv, c0, 'Results ready', 150, 12, done);
    errPill(cv, f, 150, 12, errorMs);
    cv.restore();
    if (off) cv.restore();
  }
}
