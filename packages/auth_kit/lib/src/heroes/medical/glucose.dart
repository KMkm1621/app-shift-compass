import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

/// heroes/motifs/medical-2.js `medical-glucose`: a chronic care app. A glucose sensor beside
/// today's reading card, the target range a soft green band. The day's trace draws itself inside
/// the band as the form fills; the newest reading pulses while it sends; when you are in the band
/// glows and a steady arrow lands with an "In range" tag. An error spikes the last reading out of
/// the band in red.
class MedicalGlucoseHero extends Rig2Hero {
  const MedicalGlucoseHero();

  @override
  String get word => 'In range';

  @override
  Offset get tagAt => const Offset(150, 24);

  @override
  int get errorMs => 360;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);
  static const _ink = Color(0xFF1D2430);
  static const _pts = [
    (58.0, 118.0),
    (86.0, 112.0),
    (112.0, 124.0),
    (138.0, 106.0),
    (164.0, 116.0),
    (190.0, 110.0),
    (216.0, 118.0),
    (242.0, 114.0),
  ];
  static final String _d = () {
    final b = StringBuffer('M');
    for (var i = 0; i < _pts.length; i++) {
      final p = _pts[i];
      if (i == 0) {
        b.write('${_n(p.$1)} ${_n(p.$2)}');
      } else {
        final o = _pts[i - 1];
        b.write(
          'C${_n(o.$1 + 13)} ${_n(o.$2)} ${_n(p.$1 - 13)} ${_n(p.$2)} ${_n(p.$1)} ${_n(p.$2)}',
        );
      }
    }
    return b.toString();
  }();
  static String _n(double v) => v.toStringAsFixed(0);

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final vj = vivid(C), V = vj.c, dV = deepen(vj).c;
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final d = math.max(
      .02,
      math.min(1.0, .08 + .84 * sp(q, .1, .84) + .08 * sp(fin, 0, .5)),
    );
    final dd = f2(d);
    final ok = role(C, 'ok');

    if (fin > 0) {
      final g = ell(150, 112, 150, 100);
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
    final card = rectPath(40, 46, 220, 132, 20);
    dropShadow(cv, card, 0, 10, 10, _black, .25);
    cv.drawPath(
      card,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(40, 46, 220, 132),
          Offset.zero,
          const Offset(0, 1),
          const [_white, Color(0xFFEEF1F5)],
          const [0, 1],
        ),
    );

    final trace = svgPath(_d);
    final p = pointAt(trace, dd);
    cv.save();
    cv.clipRRect(rr(40, 46, 220, 132, 20));
    cv.drawRect(
      const Rect.fromLTWH(40, 96, 220, 40),
      fillP(a(const Color(0xFF2FA36B), f2(.14 + .22 * fin))),
    );
    cv.drawPath(
      dashPath(svgPath('M40 96h220M40 136h220'), const [3, 4], 0, unit: null),
      strokeP(a(const Color(0xFF2FA36B), .5), 1),
    );
    for (final x in const [70, 110, 150, 190, 230]) {
      cv.drawPath(svgPath('M$x 60v108'), strokeP(a(_black, .04), 1));
    }
    cv.drawPath(
      svgTrim(trace, dd),
      roundP(_white, 4)
        ..shader = svgLinear(
          trace.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          [mixc(V, 55, _white), dV],
          const [0, 1],
        ),
    );
    if (err) {
      final px = f2(p.dx), py = f2(p.dy);
      cv.drawPath(
        Path()
          ..moveTo(px, py)
          ..cubicTo(f2(px + 8), py, f2(px + 8), 70, f2(px + 16), 70),
        roundP(C.error, 4),
      );
    }
    cv.restore();
    rect(cv, 56, 58, 44, 6, 3, fillP(a(_ink, .8)));
    rect(cv, 56, 68, 28, 4, 2, fillP(a(_ink, .3)));

    // the newest reading (scales about the viewBox origin on an error, as the HTML does)
    cv.save();
    if (jolting(f)) {
      cv.scale(kf(const [1, 1.5, 1], f.err, offs: const [0, .3, 1]));
    }
    cv.translate(f2(err ? p.dx + 16 : p.dx), f2(err ? 70 : p.dy));
    final pf = t != 0 ? (t * 1.4) % 1 : .5;
    final po = f2(err || fin > 0 ? 0 : (send > 0 ? .45 : .25) * (1 - pf));
    if (po > 0) {
      cv.drawCircle(
        Offset.zero,
        f2(8 + (send > 0 ? 10 : 6) * pf),
        fillP(a(V, po)),
      );
    }
    cv.drawCircle(Offset.zero, 6, fillP(_white));
    cv.drawCircle(
      Offset.zero,
      4.2,
      fillP(
        err
            ? C.error
            : fin > .4
            ? ok.c
            : dV,
      ),
    );
    cv.restore();

    // the steady arrow
    final ak = sp(fin, .3, 1), ao = f2(math.min(1, ak * 3));
    if (ao > 0) {
      cv.save();
      cv.translate(232, 66);
      cv.scale(f2(.5 + .5 * back(ak)));
      groupAlpha(cv, ao);
      rect(cv, -18, -11, 36, 22, 11, fillP(ok.c));
      cv.drawPath(
        svgPath('M-8 0h14M2-5l5 5-5 5'),
        roundP(on(ok).c, 2.6, joinRound: true),
      );
      cv.restore();
      cv.restore();
    }

    // the sensor
    cv.save();
    cv.translate(56, 182);
    cv.drawOval(ell(2, 6, 30, 8), fillP(a(_black, .22)));
    cv.drawCircle(Offset.zero, 28, fillP(const Color(0xFFF3EFE8)));
    cv.drawCircle(Offset.zero, 28, strokeP(const Color(0xFFDDD6CA), 1));
    cv.drawCircle(
      Offset.zero,
      20,
      Paint()
        ..shader = svgRadial(
          ell(0, 0, 20, 20),
          const Offset(.38, .32),
          .75,
          const [_white, Color(0xFFE4E7EC), Color(0xFFB9BEC6)],
          const [0, .7, 1],
        ),
    );
    cv.drawCircle(Offset.zero, 20, strokeP(V, 3));
    final lo = err
        ? 1.0
        : t != 0
        ? .5 + .5 * (math.sin(t * 3) > 0 ? 1 : 0)
        : 1.0;
    cv.drawCircle(Offset.zero, 3.4, fillP(a(err ? C.error : V, lo)));
    cv.drawPath(svgPath('M-12-10a16 16 0 0 1 10-6'), roundP(_white, 2.4));
    cv.restore();
  }
}
