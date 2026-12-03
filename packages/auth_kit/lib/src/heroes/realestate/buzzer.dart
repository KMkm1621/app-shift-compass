import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/realestate-2.js `realestate-buzzer`: a flatmates app, by phone (scenePhone clock).
/// The intercom by a front door, brushed steel on brick: three flats named, the fourth slot empty.
/// Your number slides a fresh label into the slot and writes the name; each digit of the code fills
/// part of the ring round its button; when you are in the button glows, the speaker buzzes and
/// "Moved in" pops. An error turns the ring red and knocks the label crooked.
class RealestateBuzzerHero extends Rig2Hero {
  const RealestateBuzzerHero();

  @override
  String get word => 'Moved in';
  @override
  Offset get tagAt => const Offset(150, 4);
  @override
  int get errorMs => 340;

  static const _rows = [92.0, 120.0, 148.0, 176.0];
  static const _me = 2;
  static const _bricks = [
    Color(0xFFB9654A),
    Color(0xFFA9573D),
    Color(0xFFC06F52),
    Color(0xFFB0603F),
  ];

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final dk = deepen(solid(C)).c, V = vivid(C).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .46, .5);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final sl = sp(q, .02, .3), wr = sp(q, .2, .45), code = sp(q, .5, .85);
    final w = sp(fin, .3, 1);
    Paint glowP(Rect r, double o) => Paint()
      ..shader = svgRadial(
        r,
        const Offset(.5, .5),
        .5,
        [a(V, .8), a(V, 0)],
        const [0, 1],
      )
      ..color = Color.fromRGBO(0, 0, 0, o);

    // the brick wall (clipped to a rounded window)
    cv.save();
    cv.clipRRect(rr(58, 8, 184, 210, 22));
    cv.drawRect(
      const Rect.fromLTWH(58, 8, 184, 210),
      fillP(const Color(0xFFA8583E)),
    );
    var i = 0;
    for (var r = 0; r < 11; r++) {
      for (var k = -1; k < 6; k++) {
        rect(
          cv,
          64.0 + k * 36 + (r.isOdd ? 18 : 0),
          12.0 + r * 18,
          34,
          16,
          1.5,
          fillP(_bricks[i % 4]),
        );
        i++;
      }
    }
    final washO = f2(.35 * w);
    if (washO > 0) {
      cv.drawRect(
        const Rect.fromLTWH(58, 8, 184, 210),
        glowP(const Rect.fromLTWH(58, 8, 184, 210), washO),
      );
    }
    cv.drawRect(const Rect.fromLTWH(58, 8, 184, 210), fillP(a(black, .08)));
    cv.restore();

    // the panel: brushed steel with a drop shadow
    final panel = rectPath(98, 22, 104, 186, 12);
    dropShadow(cv, panel, 2, 6, 5, const Color(0xFF2A160C), .35);
    cv.drawPath(
      panel,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(98, 22, 104, 186),
          Offset.zero,
          const Offset(1, 1),
          const [
            Color(0xFFF1F3F6),
            Color(0xFFC7CCD3),
            Color(0xFFD7DBE1),
            Color(0xFF9EA5AF),
          ],
          const [0, .45, .55, 1],
        ),
    );
    cv.save();
    cv.clipPath(panel);
    final brush = Path();
    for (var y = 22.0; y < 208; y += 2) {
      brush.addRect(Rect.fromLTWH(98, y, 104, 1));
    }
    cv.drawPath(brush, fillP(a(white, .12)));
    cv.restore();
    rect(cv, 98.5, 22.5, 103, 185, 11.5, strokeP(a(white, .6), 1));
    for (final (x, y) in const [
      (106.0, 30.0),
      (194.0, 30.0),
      (106.0, 200.0),
      (194.0, 200.0),
    ]) {
      cv.drawCircle(Offset(x, y), 2.4, fillP(const Color(0xFF8D949E)));
      cv.drawPath(
        svgPath('M${x - 1.4} ${y - 1.4}l2.8 2.8'),
        strokeP(const Color(0xFF5D636E), .8),
      );
    }
    for (var j = 0; j < 5; j++) {
      rect(cv, 122, 36.0 + j * 6, 56, 3, 1.5, fillP(const Color(0xFF3D424A)));
    }
    cv.drawCircle(const Offset(150, 72), 6, fillP(const Color(0xFF2A2E35)));
    cv.drawCircle(const Offset(150, 72), 3.4, fillP(const Color(0xFF3C5A7A)));
    cv.drawCircle(const Offset(148.6, 70.6), 1.1, fillP(a(white, .7)));

    for (final (ri, y) in _rows.indexed) {
      final me = ri == _me;
      cv.save();
      cv.translate(0, y);
      rect(cv, 108, -10, 62, 20, 3, fillP(const Color(0xFF2F333A)));
      rect(cv, 110, -8, 58, 16, 2, fillP(const Color(0xFFEFE9DC)));
      if (me) {
        final lo = f2(math.min(1, sl * 3));
        if (lo > 0) {
          cv.save();
          cv.clipRRect(rr(110, -8, 58, 16, 2));
          if (jolting(f)) {
            cv.translate(
              kf(const [0, -5, 4, 0], f.err, offs: const [0, .25, .55, 1]),
              0,
            );
          }
          cv.translate(f2(-70 * (1 - eo(sl))), 0);
          cv.translate(139, 0);
          cv.rotate(rad(err ? -7 : 0));
          cv.translate(-139, 0);
          groupAlpha(cv, lo);
          rect(cv, 110, -8, 58, 16, 2, fillP(const Color(0xFFFFFDF6)));
          rect(cv, 116, -3, f2(math.max(.01, 40 * eo(wr))), 6, 3, fillP(dk));
          cv.restore();
          cv.restore();
        }
      } else {
        final nw = const [30.0, 40.0, 0.0, 26.0][ri];
        if (nw > 0) {
          rect(cv, 116, -3, nw, 6, 3, fillP(a(const Color(0xFF4A4F58), .75)));
        }
      }
      rect(cv, 108, -10, 62, 5, 2, fillP(a(black, .12)));
      if (me) {
        final go = f2(sp(fin, .2, .6));
        if (go > 0) {
          final g = Rect.fromCircle(center: const Offset(186, 0), radius: 18);
          cv.drawOval(g, glowP(g, go));
        }
      }
      cv.drawCircle(const Offset(186, 0), 9, fillP(const Color(0xFF5D636E)));
      final btn = Rect.fromCircle(center: const Offset(186, 0), radius: 7);
      cv.drawOval(
        btn,
        me && fin > .3
            ? fillP(V)
            : (Paint()
                ..shader = svgRadial(
                  btn,
                  const Offset(.35, .3),
                  .7,
                  const [Color(0xFFFAFBFC), Color(0xFFA4ABB5)],
                  const [0, 1],
                )),
      );
      if (me) {
        // the ring: pathLength 1, dasharray "x 1", from the top
        var dash = f2(err ? 1 : math.max(code, fin));
        double ro;
        if (code > 0 || err || fin > 0) {
          ro = 1;
        } else {
          ro = send > 0 && t != 0 ? f2(.4 + .6 * math.sin(t * 5).abs()) : 0;
          if (send > 0) dash = 1;
        }
        if (ro > 0) {
          final ring = Rect.fromCircle(
            center: const Offset(186, 0),
            radius: 9.6,
          );
          final p = Path();
          if (dash >= 1) {
            p.addOval(ring);
          } else {
            p.addArc(ring, -math.pi / 2, 2 * math.pi * dash);
          }
          cv.drawPath(
            p,
            strokeP(a(err ? C.error : V, ro), 2.4, cap: StrokeCap.round),
          );
        }
      }
      cv.restore();
    }

    final wo = f2(
      math.min(1, w * 2) * (t != 0 ? .7 + .3 * math.sin(t * 6) : 1),
    );
    if (wo > 0) {
      final wp = Path();
      for (var j = 0; j < 3; j++) {
        wp.addPath(
          svgPath(
            'M${118 - j * 8} ${30 - j * 4}q-8 14 0 28M${182 + j * 8} ${30 - j * 4}q8 14 0 28',
          ),
          Offset.zero,
        );
      }
      groupAlpha(cv, wo);
      cv.drawPath(wp, strokeP(V, 2.6, cap: StrokeCap.round));
      cv.restore();
    }
  }
}
