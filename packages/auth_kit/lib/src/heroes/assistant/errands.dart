import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant-2.js `assistant-errands`: an AI agent app. A small conveyor with three
/// errands on the belt (a calendar invite, a parcel, a receipt) under a stamping head in the brand
/// colour. Each step of the form carries the next errand under the head, which comes down and
/// stamps it done. While it sends the lamp blinks; when you are in the lamp turns green, the cards
/// hop in a wave and "All done" pops. An error stops the belt, turns the lamp red and stamps the
/// card under the head with a cross (the head knocks once).
class AssistantErrandsHero extends Rig2Hero {
  const AssistantErrandsHero();

  @override
  String get word => 'All done';
  @override
  Offset get tagAt => const Offset(150, 16);
  @override
  int get errorMs => 400;

  static const _ink = Color(0xFF2A2F38);
  static const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
  static const _mt = [Color(0xFF5D636E), Color(0xFFC3C8D0), Color(0xFF3F444D)];
  static const _mtS = <double>[0, .35, 1];

  static Paint _mtFill(Rect b) =>
      Paint()
        ..shader = svgLinear(b, Offset.zero, const Offset(1, 0), _mt, _mtS);

  /// The `Hd` gradient (brand, light to dark, left to right) over [b].
  static Paint _hd(Rect b, Color p) => Paint()
    ..shader = svgLinear(
      b,
      Offset.zero,
      const Offset(1, 0),
      [mixc(p, 70, _white), p, mixc(p, 60, _black)],
      const [0, .45, 1],
    );

  static void _icon(Canvas cv, int i) {
    switch (i) {
      case 0: // calendar invite
        rect(cv, -10, -8, 20, 17, 2.5, strokeP(_ink, 1.8));
        cv.drawPath(
          svgPath('M-10-3h20M-5-11v5M5-11v5'),
          strokeP(_ink, 1.8, cap: StrokeCap.round),
        );
        rect(cv, -6, 0, 4, 3.5, 1, fillP(_ink));
        rect(cv, 1, 0, 4, 3.5, 1, fillP(a(_ink, .35)));
      case 1: // parcel
        const tan = Color(0xFFD7B98F);
        final edge = mixc(tan, 55, _black);
        final box = svgPath('M-10-4l10-6 10 6v11l-10 5-10-5z');
        cv.drawPath(box, fillP(tan));
        cv.drawPath(box, strokeP(edge, 1.4, join: StrokeJoin.round));
        cv.drawPath(svgPath('M-10-4l10 5 10-5M0 1v11'), strokeP(edge, 1.4));
        cv.drawPath(svgPath('M-5-7l10 5'), strokeP(a(_white, .6), 2.4));
      default: // receipt
        final r = svgPath('M-8-11h16v22l-2.7-2-2.6 2-2.7-2-2.7 2-2.6-2-2.7 2z');
        cv.drawPath(r, fillP(_white));
        cv.drawPath(r, strokeP(_ink, 1.5, join: StrokeJoin.round));
        cv.drawPath(
          svgPath('M-4-6h8M-4-2h8M-4 2h5'),
          strokeP(_ink, 1.5, cap: StrokeCap.round),
        );
    }
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = C.primary, V = vivid(C).c, dk = deepen(role(C, 'primary')).c;
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    // the work: three errands, each one a move of the belt then a stamp
    final w = 3 * sp(q, .1, .84);
    final n = math.min(w, 2.999).floor(), fr = w - n;
    final belt = 46 * (n + io(sp(fr, 0, .55)));
    final press = math.sin(math.pi * sp(fr, .6, .95)) * (w >= 3 ? 0 : 1);

    cv.drawOval(
      ell(150, 206, 128, 8),
      fillP(a(_black, .24))..maskFilter = blur(5),
    );
    final legs = svgPath('M46 184v20M254 184v20');
    cv.drawPath(
      legs,
      _mtFill(const Rect.fromLTWH(46, 184, 208, 20))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    const beltR = Rect.fromLTWH(22, 170, 256, 18);
    cv.drawRRect(
      rr(22, 170, 256, 18, 9),
      Paint()
        ..shader = svgLinear(
          beltR,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF4A505B), Color(0xFF2D3139), Color(0xFF1C1F25)],
          const [0, .3, 1],
        ),
    );
    // the tread slides with the belt
    cv.save();
    cv.translate(f2(belt % 11), 0);
    final tp = strokeP(a(_white, .08), 2);
    for (var i = 0; i < 24; i++) {
      cv.drawLine(Offset(30.0 + i * 11, 172), Offset(30.0 + i * 11, 185), tp);
    }
    cv.restore();
    final roll = belt * 2.2;
    for (final x in const [31.0, 150.0, 269.0]) {
      cv.save();
      cv.translate(x, 179);
      cv.drawCircle(Offset.zero, 8, _mtFill(ell(0, 0, 8, 8)));
      cv.save();
      cv.rotate(rad(f2(roll)));
      cv.drawPath(
        svgPath('M-5 0h10M0-5v10'),
        strokeP(const Color(0xFF2D3139), 1.6),
      );
      cv.restore();
      cv.drawCircle(Offset.zero, 2, fillP(const Color(0xFF2D3139)));
      cv.restore();
    }
    rect(cv, 22, 168, 256, 3, 1.5, fillP(a(_white, .18)));
    rect(
      cv,
      106,
      56,
      10,
      114,
      3,
      _mtFill(const Rect.fromLTWH(106, 56, 10, 114)),
    );

    // the cards (clipped to the machine)
    cv.save();
    cv.clipRect(const Rect.fromLTWH(24, 40, 252, 132));
    for (var i = 0; i < 3; i++) {
      final x = 104 - i * 46 + belt, stamped = w >= i + .78;
      final hop = fin > 0
          ? -12 * math.sin(math.pi * sp(fin, i * .18, i * .18 + .5))
          : 0.0;
      final under = err && i == math.min(2, (w + .22).floor());
      cv.save();
      cv.translate(f2(x), f2(169 + hop));
      rect(cv, -25 + 2, -44 + 3, 50, 44, 6, fillP(a(_black, .2)));
      rect(cv, -25, -44, 50, 44, 6, fillP(const Color(0xFFFBFAF7)));
      rect(cv, -25, -44, 50, 3, 1.5, fillP(_white));
      cv.drawPath(
        svgPath('M-25-6h50v0a6 6 0 0 1-6 6h-38a6 6 0 0 1-6-6z'),
        fillP(a(_black, .06)),
      );
      cv.save();
      cv.translate(-4, -22);
      cv.scale(1.05);
      _icon(cv, i);
      cv.restore();
      if (stamped && !under) {
        cv.save();
        cv.translate(13, -12);
        cv.rotate(rad(-14));
        cv.drawCircle(Offset.zero, 10, fillP(mixc(dk, 12, _white)));
        cv.drawCircle(Offset.zero, 10, strokeP(dk, 2));
        cv.drawPath(
          svgPath('M-4.4 0l3 3 6-6.2'),
          roundP(dk, 2.6, joinRound: true),
        );
        cv.restore();
      }
      if (under) {
        cv.save();
        cv.translate(13, -12);
        cv.rotate(rad(-14));
        cv.drawCircle(Offset.zero, 10, fillP(_white));
        cv.drawCircle(Offset.zero, 10, strokeP(C.error, 2));
        cv.drawPath(
          svgPath('M-4-4l8 8M4-4l-8 8'),
          strokeP(C.error, 2.6, cap: StrokeCap.round),
        );
        cv.restore();
      }
      cv.restore();
    }
    cv.restore();

    // the stamping head (the press, plus the knock of an error)
    var knock = 0.0;
    if (jolting(f)) {
      knock = kf(const [0, 10, -3, 0], f.err, offs: const [0, .3, .65, 1]);
    }
    cv.save();
    cv.translate(0, knock + f2(21 * press));
    cv.drawRect(
      const Rect.fromLTWH(145, 40, 10, 44),
      _mtFill(const Rect.fromLTWH(145, 40, 10, 44)),
    );
    rect(cv, 122, 76, 56, 24, 6, _hd(const Rect.fromLTWH(122, 76, 56, 24), P));
    rect(cv, 122, 76, 56, 4, 2, fillP(a(_white, .35)));
    rect(cv, 126, 99, 48, 5, 2, fillP(const Color(0xFF2A2E36)));
    cv.restore();
    rect(
      cv,
      184,
      56,
      10,
      114,
      3,
      _mtFill(const Rect.fromLTWH(184, 56, 10, 114)),
    );
    rect(cv, 98, 36, 104, 26, 8, _hd(const Rect.fromLTWH(98, 36, 104, 26), P));
    rect(cv, 98, 36, 104, 5, 2.5, fillP(a(_white, .3)));
    rect(cv, 108, 46, 52, 6, 3, fillP(a(_black, .18)));

    // the lamp
    final blink = t > 0 ? (math.sin(t * 9) > 0 ? 1.0 : .35) : 1.0;
    final lampC = err
        ? C.error
        : fin > .2
        ? C.ok
        : send > 0
        ? V
        : w > 0 && w < 3
        ? V
        : const Color(0xFF55606E);
    final lgo = err
        ? 0.0
        : fin > .2
        ? 1.0
        : send > 0
        ? blink
        : w > 0
        ? .6
        : 0.0;
    cv.drawCircle(const Offset(184, 49), 6.5, fillP(const Color(0xFF1D2027)));
    cv.drawCircle(const Offset(184, 49), 4.6, fillP(lampC));
    if (lgo > 0) {
      final g = ell(184, 49, 15, 15);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(_white, .9), a(_white, .3), a(_white, 0)],
            const [0, .4, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, f2(lgo)),
      );
    }
  }
}
