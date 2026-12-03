import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/medical-2.js `medical-wristband`: a hospital patient app. A patient wristband in
/// the brand colour, open at the clasp, its label blank. As you fill the form it prints your name,
/// a second line and the barcode, then the clasp snaps; a scanner's red line runs while it sends
/// and turns green when you are in, with a check and a "Checked in" tag. An error leaves the line
/// red and smudges the barcode.
class MedicalWristbandHero extends Rig2Hero {
  const MedicalWristbandHero();

  @override
  String get word => 'Checked in';

  @override
  Offset get tagAt => const Offset(120, 30);

  @override
  int get errorMs => 360;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const _ink = Color(0xFF1F2630), _red = Color(0xFFFF3B30);
  static const _bars = [
    2,
    1,
    3,
    1,
    1,
    2,
    1,
    3,
    2,
    1,
    1,
    2,
    3,
    1,
    2,
    1,
    1,
    3,
    1,
    2,
    2,
    1,
    3,
    1,
  ];
  static const _backBand = 'M44 124a106 46 0 0 1 212 0v22a106 46 0 0 0-212 0z';
  static const _frontBand = 'M44 124a106 46 0 0 0 212 0v22a106 46 0 0 1-212 0z';
  static const _tail = 'M248 120l26-10v22l-26 8z';

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c;
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final k1 = sp(q, .1, .3),
        k2 = sp(q, .3, .5),
        k3 = sp(q, .5, .7),
        k4 = sp(q, .7, .84);
    final ok = role(C, 'ok');
    final bf = [mixc(P, 70, _white), P, mixc(P, 65, _black)];

    if (fin > 0) {
      final g = ell(150, 130, 140, 90);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(ok.c, .35), a(ok.c, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, f2(fin)),
      );
    }
    cv.drawOval(
      ell(150, 196, 104, 10),
      fillP(a(_black, .25))..maskFilter = blur(6),
    );
    cv.drawPath(
      svgPath(_backBand),
      Paint()
        ..shader = svgLinear(
          tightBox(_backBand),
          Offset.zero,
          const Offset(0, 1),
          [mixc(P, 50, _black), mixc(P, 75, _black)],
          const [0, 1],
        ),
    );
    cv.drawPath(
      svgPath(_tail),
      Paint()
        ..shader = svgLinear(
          tightBox(_tail),
          Offset.zero,
          const Offset(0, 1),
          bf,
          const [0, .5, 1],
        ),
    );
    for (var i = 0; i < 3; i++) {
      cv.drawCircle(
        Offset(256.0 + i * 6, 121.0 - i * 2),
        1.6,
        fillP(a(_black, .3)),
      );
    }
    cv.drawPath(
      svgPath(_frontBand),
      Paint()
        ..shader = svgLinear(
          tightBox(_frontBand),
          Offset.zero,
          const Offset(0, 1),
          bf,
          const [0, .5, 1],
        ),
    );
    cv.drawPath(
      svgPath('M46 128a104 44 0 0 0 208 0'),
      strokeP(a(_white, .35), 1.5),
    );

    final scanning = send > 0 || err || fin > 0;
    final col = err
        ? _red
        : fin > .3
        ? ok.c
        : _red;

    // the label
    cv.save();
    cv.translate(104, 152);
    cv.rotate(rad(3));
    const lb = Rect.fromLTWH(0, 0, 92, 34);
    cv.drawRRect(
      RRect.fromRectAndRadius(lb, const Radius.circular(4)),
      Paint()
        ..shader = svgLinear(
          lb,
          Offset.zero,
          const Offset(0, 1),
          const [_white, Color(0xFFECEAE4)],
          const [0, 1],
        ),
    );
    cv.drawRRect(
      RRect.fromRectAndRadius(lb, const Radius.circular(4)),
      strokeP(a(_black, .08), 1),
    );
    rect(cv, 6, 6, f2(math.max(.01, 44 * k1)), 5, 2.5, fillP(_ink));
    rect(cv, 6, 15, f2(math.max(.01, 30 * k2)), 4, 2, fillP(a(_ink, .55)));
    final bo = f2(k3);
    if (bo > 0) {
      cv.save();
      cv.translate(54, 6);
      var bx = 0.0;
      for (final b in _bars) {
        bx += b * .9 + 1.1;
      }
      final bw = bx - 1.1; // the barcode's box (inset clip from the right)
      cv.clipRect(Rect.fromLTWH(0, 0, bw * (1 - f2(100 - 100 * k3) / 100), 16));
      bx = 0;
      for (final b in _bars) {
        cv.drawRect(Rect.fromLTWH(f2(bx), 0, b * .9, 16), fillP(a(_ink, bo)));
        bx += b * .9 + 1.1;
      }
      cv.restore();
    }
    if (err) rect(cv, 52, 4, 36, 20, 4, fillP(a(const Color(0xFF9AA0AA), .55)));
    rect(cv, 6, 25, 22, 3, 1.5, fillP(a(_ink, .25)));
    if (scanning && fin < .9) {
      final x = f2(
        52 +
            34 *
                (fin > 0
                    ? .5
                    : t != 0
                    ? (math.sin(t * 5) + 1) / 2
                    : .5),
      );
      rect(cv, x, 0, 2.4, 34, 1.2, fillP(col));
    }
    cv.restore();

    // the clasp
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, 6, 0], f.err, offs: const [0, .35, 1]),
        kf(const [0, -3, 0], f.err, offs: const [0, .35, 1]),
      );
    }
    cv.translate(f2(18 * (1 - eo(k4))), f2(-8 * (1 - eo(k4))));
    cv.drawRRect(rr(236, 126, 18, 22, 5), fillP(const Color(0xFFF4F5F7)));
    cv.drawRRect(rr(236, 126, 18, 22, 5), strokeP(const Color(0xFFB9BEC6), 1));
    cv.drawCircle(const Offset(245, 137), 4.6, fillP(const Color(0xFFD9DDE3)));
    cv.drawCircle(
      const Offset(245, 137),
      4.6,
      strokeP(const Color(0xFF9AA0AA), 1),
    );
    cv.restore();

    // the check on the band
    final s = sp(fin, .3, .9), oo = f2(math.min(1, s * 3));
    if (oo > 0) {
      cv.save();
      cv.translate(66, 148);
      cv.scale(f2(.4 + .6 * back(s)));
      groupAlpha(cv, oo);
      cv.drawCircle(Offset.zero, 13, fillP(ok.c));
      cv.drawPath(
        svgPath('M-5.4 0l3.6 3.6 7.2-7.6'),
        roundP(on(ok).c, 2.8, joinRound: true),
      );
      cv.restore();
      cv.restore();
    }

    // the scanner
    final so = f2(scanning ? 1 : .35 + .65 * k4);
    groupAlpha(cv, so);
    cv.save();
    cv.translate(212, 52);
    cv.rotate(rad(28));
    Paint sc(Rect r) => Paint()
      ..shader = svgLinear(
        r,
        Offset.zero,
        const Offset(1, 0),
        const [Color(0xFF3A3F48), Color(0xFF5D636E), Color(0xFF2A2E35)],
        const [0, .4, 1],
      );
    const h1 = Rect.fromLTWH(-14, -10, 46, 24),
        h2 = Rect.fromLTWH(-6, 12, 14, 30);
    cv.drawRRect(RRect.fromRectAndRadius(h1, const Radius.circular(8)), sc(h1));
    cv.drawRRect(RRect.fromRectAndRadius(h2, const Radius.circular(5)), sc(h2));
    rect(cv, -14, -10, 46, 5, 2.5, fillP(a(_white, .18)));
    rect(cv, -16, -6, 5, 16, 2, fillP(col));
    cv.restore();
    if (scanning && fin < .9) {
      cv.drawPath(svgPath('M196 52L152 166'), roundP(a(col, .16), 10));
    }
    cv.restore();
  }
}
