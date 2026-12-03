import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/medical-2.js `medical-bag`: a doctor booking app. A leather doctor's bag with a
/// badge in the brand colour opens as you fill the form and the kit comes up one thing per step
/// (stethoscope, thermometer, penlight); the clasp glints while it sends; an appointment card rises
/// with a check and a "Booked" tag when you are in. An error snaps the bag half shut, the kit sinks
/// and the badge turns red.
class MedicalBagHero extends Rig2Hero {
  const MedicalBagHero();

  @override
  String get word => 'Booked';

  @override
  Offset get tagAt => const Offset(150, 18);

  @override
  int get errorMs => 360;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const _body =
      'M60 110q0-8 10-8h160q10 0 10 8l-8 70q-2 12-14 12H82q-12 0-14-12z';
  static const _handle = 'M112 96c0-34 76-34 76 0';

  static Shader _mt(Rect r) => svgLinear(
    r,
    Offset.zero,
    const Offset(0, 1),
    const [Color(0xFFF3F4F6), Color(0xFFB9BEC6), Color(0xFF7E848E)],
    const [0, .5, 1],
  );

  static void _mtRect(
    Canvas cv,
    double x,
    double y,
    double w,
    double h,
    double r,
  ) {
    final b = Rect.fromLTWH(x, y, w, h);
    cv.drawRRect(
      RRect.fromRectAndRadius(
        b,
        Radius.circular(math.min(r, math.min(w, h) / 2)),
      ),
      Paint()..shader = _mt(b),
    );
  }

  static void _mtCircle(Canvas cv, double x, double y, double r) {
    cv.drawCircle(Offset(x, y), r, Paint()..shader = _mt(ell(x, y, r, r)));
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = solid(C), P = pj.c, dk = deepen(pj).c;
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final open = err ? .45 : eo(sp(q, .06, .24));

    if (fin > 0) {
      final g = ell(150, 120, 140, 96);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .3), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, f2(fin)),
      );
    }
    cv.drawOval(
      ell(152, 198, 100, 8),
      fillP(a(_black, .25))..maskFilter = blur(5),
    );
    cv.drawPath(svgPath(_handle), roundP(const Color(0xFF4A2A18), 9));
    cv.save();
    cv.translate(-1, -2);
    cv.drawPath(svgPath(_handle), roundP(const Color(0xFFA06A44), 3));
    cv.restore();

    // the back of the bag
    cv.save();
    cv.translate(0, f2(-12 * open));
    cv.drawPath(
      svgPath('M70 98h160l-4 14H74z'),
      fillP(const Color(0xFF2A170C)),
    );
    _mtRect(cv, 68, 92, 164, 7, 3.5);
    cv.restore();

    // the kit, one thing per step
    for (var i = 0; i < 3; i++) {
      final k = sp(q, .26 + i * .19, .42 + i * .19);
      if (k <= 0) continue;
      final bob = t != 0 && k >= 1 && fin == 0
          ? math.sin(t * 2 + i) * 1.2
          : 0.0;
      cv.save();
      cv.translate(0, f2(64 * (1 - back(k)) + (err ? 30 : 0) - bob));
      switch (i) {
        case 0:
          cv.translate(106, 0);
          cv.drawPath(
            svgPath('M0 110c0-26-14-36-14-52M0 110c0-26 14-36 14-52'),
            roundP(const Color(0xFF3A3F48), 4),
          );
          _mtCircle(cv, -14, 56, 3.5);
          _mtCircle(cv, 14, 56, 3.5);
          cv.drawPath(
            svgPath('M0 110v-8'),
            strokeP(const Color(0xFF3A3F48), 5),
          );
          _mtCircle(cv, 0, 66, 10);
          cv.drawCircle(
            const Offset(0, 66),
            6.5,
            fillP(const Color(0xFFDFE2E7)),
          );
          cv.drawCircle(const Offset(-3, 63), 2, fillP(_white));
        case 1:
          cv.translate(152, 0);
          cv.translate(0, 110);
          cv.rotate(rad(-6));
          cv.translate(0, -110);
          rect(cv, -6, 44, 12, 70, 6, fillP(const Color(0xFFF6F7F8)));
          rect(cv, -6, 44, 4, 70, 2, fillP(_white));
          rect(cv, -4, 58, 8, 12, 1.5, fillP(const Color(0xFF22323A)));
          cv.drawRect(
            const Rect.fromLTWH(-2.6, 61, 5.2, 2),
            fillP(const Color(0xFF7FE0C0)),
          );
          rect(cv, -6, 96, 12, 18, 6, fillP(P));
          cv.drawCircle(const Offset(0, 80), 3, fillP(P));
        default:
          cv.translate(192, 0);
          cv.translate(0, 110);
          cv.rotate(rad(9));
          cv.translate(0, -110);
          _mtRect(cv, -5, 52, 10, 62, 4);
          rect(cv, -5, 52, 10, 8, 3, fillP(const Color(0xFF2A2E35)));
          cv.drawPath(
            svgPath('M5 62h3v20h-3'),
            strokeP(const Color(0xFF9AA0AA), 2),
          );
          cv.drawCircle(
            const Offset(0, 54),
            2.6,
            fillP(const Color(0xFFFFF6C8)),
          );
      }
      cv.restore();
    }

    // the front (jolts up once on an error)
    cv.save();
    if (jolting(f)) {
      cv.translate(
        0,
        kf(const [0, -5, 1, 0], f.err, offs: const [0, .3, .7, 1]),
      );
    }
    final body = svgPath(_body), bb = tightBox(_body);
    cv.drawPath(
      body,
      Paint()
        ..shader = svgLinear(
          bb,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF8A5634), Color(0xFF6A3F25), Color(0xFF4A2A18)],
          const [0, .6, 1],
        ),
    );
    cv.drawPath(
      body,
      Paint()
        ..shader = svgLinear(
          bb,
          Offset.zero,
          const Offset(1, 0),
          const [Color(0x29FFFFFF), Color(0x00FFFFFF), Color(0x2E000000)],
          const [0, .3, 1],
        ),
    );
    cv.drawPath(
      dashPath(
        svgPath('M68 114l6 62q2 8 10 8h132q8 0 10-8l6-62'),
        const [3, 3],
        0,
        unit: null,
      ),
      strokeP(a(const Color(0xFFC48A5C), .7), 1.2),
    );
    cv.drawPath(
      svgPath('M60 150h180'),
      strokeP(a(const Color(0xFF3A2010), .4), 2),
    );
    for (final x in const [96.0, 190.0]) {
      rect(cv, x, 144, 14, 22, 2, fillP(const Color(0xFF3A2010)));
      final r = Rect.fromLTWH(x + 3, 150, 8, 8);
      cv.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1)),
        strokeP(_white, 2)..shader = _mt(r),
      );
    }
    cv.save();
    cv.translate(150, 140);
    cv.drawCircle(
      const Offset(1, 2),
      17,
      fillP(a(const Color(0xFF3A2010), .5)),
    );
    final br = ell(0, 0, 16, 16);
    cv.drawCircle(
      Offset.zero,
      16,
      err
          ? fillP(C.error)
          : (Paint()
              ..shader = svgRadial(
                br,
                const Offset(.35, .3),
                .8,
                [mixc(P, 70, _white), P, mixc(P, 60, _black)],
                const [0, .6, 1],
              )),
    );
    cv.drawCircle(Offset.zero, 16, strokeP(a(_white, .5), 1.4));
    cv.drawPath(
      svgPath('M-3.4-9h6.8v5.6H9v6.8H3.4V9h-6.8V3.4H-9v-6.8h5.6z'),
      fillP(_white),
    );
    cv.restore();
    cv.restore();

    // the rail and its clasp; the glint runs while it sends
    cv.save();
    cv.translate(0, f2(-14 * open));
    _mtRect(cv, 62, 100, 176, 8, 4);
    _mtRect(cv, 142, 97, 16, 13, 3);
    cv.drawRRect(rr(142, 97, 16, 13, 3), strokeP(const Color(0xFF7E848E), 1));
    if (send > 0) {
      final gx = f2(62 + 156 * (t != 0 ? (t * .8) % 1 : .5));
      rect(cv, gx, 100, 20, 3, 1.5, fillP(a(_white, .9)));
    }
    cv.restore();

    // the appointment card
    final s = sp(fin, .1, .7), co = f2(math.min(1, s * 3));
    if (co > 0) {
      cv.save();
      cv.translate(150, f2(170 - 30 * eo(s)));
      cv.rotate(rad(f2(-4 * (1 - s))));
      cv.scale(f2(.6 + .4 * back(s)));
      groupAlpha(cv, co);
      final card = rectPath(-46, -26, 92, 52, 9);
      dropShadow(cv, card, 0, 5, 5, _black, .25);
      cv.drawPath(card, fillP(const Color(0xFFFDFDFB)));
      rect(cv, -46, -26, 92, 14, 9, fillP(dk));
      cv.drawRect(const Rect.fromLTWH(-46, -18, 92, 6), fillP(dk));
      cv.drawCircle(const Offset(-26, 7), 9, strokeP(dk, 2.2));
      cv.drawPath(svgPath('M-26 2v5l3.4 2.4'), roundP(dk, 2.2));
      rect(cv, -12, 0, 30, 5, 2.5, fillP(const Color(0xFF3B3A40)));
      rect(cv, -12, 9, 20, 4, 2, fillP(const Color(0xFF9A99A0)));
      final ok = role(C, 'ok');
      cv.drawCircle(const Offset(32, 7), 8, fillP(ok.c));
      cv.drawPath(
        svgPath('M28.4 7l2.4 2.4 4.8-5'),
        roundP(on(ok).c, 2.2, joinRound: true),
      );
      cv.restore();
      cv.restore();
    }
  }
}
