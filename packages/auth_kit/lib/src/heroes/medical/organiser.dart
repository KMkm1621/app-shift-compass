import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/medical-2.js `medical-organiser`: a medication reminder app, signed in by phone.
/// A week's pill box, seven lids in the brand colour, all open and empty. The number fills the days
/// with pills, the code clicks the lids shut day by day; when you are in today's lid flips open
/// under a ringing bell with an "On time" tag. An error flags today's box in red.
class MedicalOrganiserHero extends Rig2Hero {
  const MedicalOrganiserHero();

  @override
  String get word => 'On time';

  @override
  Offset get tagAt => const Offset(150, 26);

  @override
  int get errorMs => 420;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const double _x0 = 38, _w = 32;
  static const int _today = 2;
  static const _days = 'MTWTFSS';

  /// A lid: shut it lies on the box top; open it stands up behind the box.
  static Path _lid(int i, double open) {
    final a0 = _x0 + i * _w + 1, b = a0 + _w - 2;
    double lerp(double p, double q) => f2(p + (q - p) * open);
    return Path()
      ..moveTo(a0, lerp(140, 128))
      ..lineTo(b, lerp(140, 128))
      ..lineTo(lerp(b - 1, b), lerp(130, 92))
      ..lineTo(lerp(a0 + 1, a0), lerp(130, 92))
      ..close();
  }

  void _pills(Canvas cv, int i, Color P) {
    final x = _x0 + i * _w + _w / 2;
    final edge = strokeP(a(_black, .12), 1);
    for (final (dx, dy, k) in const [
      (-7.0, 4.0, 0),
      (5.0, 2.0, 1),
      (-1.0, -4.0, 2),
    ]) {
      if (k == 1) {
        cv.save();
        cv.translate(x + dx, 150 + dy);
        cv.rotate(rad(((i * 37) % 60 - 30).toDouble()));
        rect(cv, -6, -3, 12, 6, 3, fillP(_white));
        cv.drawPath(svgPath('M0-3h3a3 3 0 0 1 0 6h-3z'), fillP(P));
        cv.restore();
      } else {
        final c = Offset(x + dx, 150 + dy), r = k != 0 ? 3.4 : 4.0;
        cv.drawCircle(
          c,
          r,
          fillP(k != 0 ? const Color(0xFFFFE08A) : const Color(0xFFFBFBF8)),
        );
        cv.drawCircle(c, r, edge);
      }
    }
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = solid(C), P = pj.c, dk = deepen(pj).c;
    final err = bad != null && bad != 'offline';
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final fill = 7 * sp(q, .03, .45), shut = 7 * sp(q, .5, .85);

    // the bottle
    cv.save();
    cv.translate(232, 36);
    cv.drawOval(ell(0, 96, 26, 5), fillP(a(_black, .15)));
    rect(cv, -22, 14, 44, 82, 8, fillP(const Color(0xFFC7762A)));
    const am = Rect.fromLTWH(-22, 14, 44, 82);
    cv.drawRRect(
      RRect.fromRectAndRadius(am, const Radius.circular(8)),
      Paint()
        ..shader = svgLinear(
          am,
          Offset.zero,
          const Offset(1, 0),
          const [Color(0x2EFFFFFF), Color(0x00FFFFFF), Color(0x595A2A08)],
          const [0, .4, 1],
        ),
    );
    rect(cv, -25, 0, 50, 18, 4, fillP(const Color(0xFFF6F4EF)));
    cv.drawPath(
      svgPath('M-25 6h50M-25 12h50'),
      strokeP(const Color(0xFFD9D4CA), 1),
    );
    rect(cv, -18, 38, 36, 34, 3, fillP(const Color(0xFFFBFAF6)));
    rect(cv, -18, 38, 36, 9, 3, fillP(P));
    rect(cv, -13, 52, 24, 4, 2, fillP(const Color(0xFF3B3A40)));
    rect(cv, -13, 60, 16, 3, 1.5, fillP(const Color(0xFF9A99A0)));
    rect(cv, -16, 18, 6, 74, 3, fillP(a(_white, .25)));
    cv.restore();

    // the glass of water
    cv.save();
    cv.translate(62, 70);
    cv.drawOval(ell(0, 62, 20, 4), fillP(a(_black, .12)));
    cv.drawPath(
      svgPath('M-17 0h34l-4 60h-26z'),
      fillP(a(const Color(0xFFE9F3FB), .75)),
    );
    cv.drawPath(
      svgPath('M-15 22h30l-3 38h-24z'),
      fillP(a(const Color(0xFFBFE0F5), .8)),
    );
    cv.drawPath(svgPath('M-17 0h34'), strokeP(_white, 2));
    cv.drawPath(svgPath('M-12 4l2 50'), roundP(a(_white, .7), 3));
    cv.restore();

    // the box
    cv.save();
    cv.translate(150, 128);
    cv.scale(1.2);
    cv.translate(-150, -138);
    cv.drawOval(
      ell(150, 192, 122, 8),
      fillP(a(_black, .22))..maskFilter = blur(5),
    );
    final fr = svgPath('M32 132h236l-6 52H38z');
    cv.drawPath(
      fr,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTRB(32, 132, 268, 184),
          Offset.zero,
          const Offset(0, 1),
          [mixc(P, 30, _white), mixc(P, 48, const Color(0xFFD9DDE3))],
          const [0, 1],
        ),
    );
    cv.drawRect(
      const Rect.fromLTWH(32, 132, 236, 8),
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(32, 132, 236, 8),
          Offset.zero,
          const Offset(0, 1),
          [mixc(P, 18, _white), mixc(P, 30, const Color(0xFFE7E9EE))],
          const [0, 1],
        ),
    );
    for (var i = 0; i < 7; i++) {
      final x = _x0 + i * _w + 3;
      rect(cv, x, 138, _w - 6, 26, 5, fillP(a(_white, .9)));
      rect(cv, x, 138, _w - 6, 5, 2.5, fillP(a(_black, .06)));
      final k = sp(fill, i.toDouble(), i + .7);
      final po = f2(math.min(1, k * 2));
      if (po > 0) {
        cv.save();
        cv.translate(0, f2(-30 * (1 - back(k))));
        groupAlpha(cv, po);
        _pills(cv, i, P);
        cv.restore();
        cv.restore();
      }
    }
    final go = f2(sp(fin, .2, .6));
    if (go > 0) {
      final g = ell(_x0 + _today * _w + _w / 2, 148, 30, 30);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            const [Color(0xD9FFE7A3), Color(0x00FFE7A3)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, go),
      );
    }
    for (var i = 0; i < 7; i++) {
      text(
        cv,
        _days[i],
        _x0 + i * _w + _w / 2,
        179,
        11,
        700,
        a(dk, .8),
        anchor: 'middle',
      );
    }
    var flagO = err ? 1.0 : 0.0;
    if (err && jolting(f)) {
      flagO = kf(const [0, 1, .3, 1], f.err, offs: const [0, .3, .6, 1]);
    }
    if (flagO > 0) {
      cv.drawRRect(
        rr(_x0 + _today * _w + 2, 136, _w - 4, 30, 6),
        strokeP(a(C.error, flagO), 2.4),
      );
    }
    final lc = [mixc(P, 72, _white), P];
    for (var i = 0; i < 7; i++) {
      final s = eo(sp(shut, i.toDouble(), i + .8));
      final reopen = i == _today ? eo(sp(fin, .1, .5)) : 0.0;
      final lid = _lid(i, math.max(.001, 1 - s + reopen));
      cv.drawPath(
        lid,
        Paint()
          ..shader = svgLinear(
            lid.getBounds(),
            Offset.zero,
            const Offset(0, 1),
            lc,
            const [0, 1],
          ),
      );
      cv.drawPath(lid, strokeP(a(_white, .5), 1));
    }
    cv.restore();

    // the bell rings over today's box
    final b = sp(fin, .35, .8), bo = f2(math.min(1, b * 3));
    if (bo > 0) {
      cv.save();
      cv.translate(
        f2(150 + 1.2 * (_x0 + _today * _w + _w / 2 - 150)),
        f2(62 - 10 * eo(b)),
      );
      cv.rotate(rad(f2(t != 0 ? math.sin(t * 14) * 10 * b : 0)));
      groupAlpha(cv, bo);
      cv.drawPath(
        svgPath('M-10 8c2-2 2-6 2-10a8 8 0 0 1 16 0c0 4 0 8 2 10z'),
        fillP(const Color(0xFFF2B632)),
      );
      cv.drawPath(svgPath('M-6-2a6 6 0 0 1 4-5'), roundP(a(_white, .7), 1.6));
      cv.drawCircle(const Offset(0, 11), 2.6, fillP(const Color(0xFFC98A1A)));
      cv.drawPath(
        svgPath('M-17-6q-3 6 0 12M17-6q3 6 0 12M-22-9q-4 9 0 18M22-9q4 9 0 18'),
        roundP(const Color(0xFFF2B632), 2),
      );
      cv.restore();
      cv.restore();
    }
  }
}
