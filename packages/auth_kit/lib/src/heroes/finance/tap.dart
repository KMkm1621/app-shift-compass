import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';

/// heroes/motifs/finance-2.js `finance-tap`: a card reader on the counter, its
/// four contactless lights dark. As you type your number the phone comes in with
/// your card in the brand colour; each digit of the code lights the reader
/// further; sending, the waves pass; when you are in all four go green over a
/// check ("Paid"). An error turns the lights red and the phone pulls back.
class FinanceTapHero extends AuVectorHero {
  const FinanceTapHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    sceneRig(
      canvas,
      f,
      ok: 'Paid',
      y: 30,
      errorMs: errorMs,
      scene: (q, t, bad) {
        canvas.save();
        if (erring(f)) {
          canvas.translate(
            kf(f.err, const [
              (0, 0),
              (.2, -6),
              (.4, 5),
              (.6, -3),
              (.8, 1.5),
              (1, 0),
            ]),
            0,
          );
        }
        _scene(canvas, f, q, t, bad);
        canvas.restore();
      },
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, double q, double t, String? bad) {
    final C = f.colors, P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    const green = Color(0xFF36D07A);
    final num = eo(sp(q, 0, .45)), code = sp(q, .5, .85);
    final send = sp(q, .85, .92), s = sp(q, .95, 1);
    final lit = (4 * code + 1e-6).floor() + (s > .2 ? 4 : 0);

    canvas.drawOval(ell(136, 200, 56, 6), fillP(black, .25));
    canvas.drawPath(
      svgPath('M176 66L184 72V192L176 196Z'),
      fillP(hx('#101215')),
    );
    const body = Rect.fromLTWH(94, 58, 84, 138);
    canvas.drawRRect(
      RRect.fromRectAndRadius(body, const Radius.circular(14)),
      shaderP(
        lin(body, 0, 0, 1, 0, [
          (0, hx('#3a3f48')),
          (.5, hx('#25292f')),
          (1, hx('#15171b')),
        ]),
      ),
    );
    canvas.drawLine(
      const Offset(106, 59),
      const Offset(166, 59),
      strokeP(white, 1, cap: StrokeCap.round, a: .25),
    );
    canvas.drawRRect(rrect(94, 120, 4, 40, 2), fillP(P));
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        rrect(113 + i * 13.0, 68, 9, 4, 2),
        fillP(
          bad != null
              ? C.error
              : i < lit
              ? green
              : hx('#4a5058'),
        ),
      );
    }
    final ga = bad != null ? 0.0 : s;
    if (ga > 0) {
      final r = Rect.fromCircle(center: const Offset(136, 112), radius: 40);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(green, .7)), (1, so(green, 0))]),
          ga,
        ),
      );
    }
    canvas.drawRRect(rrect(104, 80, 64, 56, 7), fillP(hx('#0c0e11')));
    final io0 = bad != null ? 0.0 : 1 - s;
    if (io0 > 0) {
      group(canvas, opacity: io0, () {
        final p = strokeP(hx('#c9d1db'), 2, cap: StrokeCap.round);
        for (final d in const [
          'M128 100q4 8 0 16',
          'M134 96q6 12 0 24',
          'M140 92q8 16 0 32',
        ]) {
          canvas.drawPath(svgPath(d), p);
        }
      });
    }
    final oa = bad != null ? 0.0 : s;
    if (oa > 0) {
      canvas.save();
      scaleAbout(canvas, .6 + .4 * back(s), .6 + .4 * back(s), 136, 108);
      group(canvas, opacity: oa, () {
        canvas.drawCircle(const Offset(136, 108), 15, fillP(green));
        canvas.drawPath(
          svgPath('M129 108l5 5 9-10'),
          strokeP(white, 3, cap: StrokeCap.round, join: StrokeJoin.round),
        );
      });
      canvas.restore();
    }
    if (bad != null) {
      canvas.drawCircle(const Offset(136, 108), 15, fillP(C.error));
      canvas.drawPath(
        svgPath('M130 102l12 12M142 102l-12 12'),
        strokeP(white, 3, cap: StrokeCap.round),
      );
    }
    for (var i = 0; i < 9; i++) {
      canvas.drawRRect(
        rrect(110 + (i % 3) * 18.0, 146 + (i ~/ 3) * 14.0, 14, 9, 3),
        fillP(hx('#3b4048')),
      );
    }
    // the waves between the phone and the reader
    for (var i = 0; i < 3; i++) {
      final pulse = t != 0 ? (math.sin(t * 5 - i * 1.2) + 1) / 2 : 1.0;
      final wo = bad != null
          ? 0.0
          : (sp(code, i / 3, i / 3 + .3) * .55 + send * .45 * pulse) * (1 - s);
      if (wo <= 0) continue;
      canvas.drawPath(
        svgPath(
          'M${172 + i * 9} ${92 - i * 4}q${6 + i * 2} ${14 + i * 4} 0 ${28 + i * 8}',
        ),
        strokeP(P, 2.4, cap: StrokeCap.round, a: wo),
      );
    }
    // the phone
    var x = lerp(286, 222, num) - 10 * code - 6 * send + 14 * eo(s);
    final y =
        lerp(150, 108, num) -
        4 * code +
        (t != 0 ? math.sin(t * 1.5) * 1.5 * (1 - s) : 0);
    if (bad != null) x += 22;
    canvas.save();
    canvas.translate((x * 100).round() / 100, (y * 100).round() / 100);
    canvas.rotate(-16 * math.pi / 180);
    canvas.drawRRect(rrect(-26, -48, 52, 96, 9), fillP(hx('#111317')));
    canvas.drawRRect(rrect(-23, -45, 46, 90, 7), fillP(hx('#f4f5f7')));
    const cr = Rect.fromLTWH(-19, -30, 38, 25);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cr, const Radius.circular(4)),
      shaderP(
        lin(cr, 0, 0, 1, 1, [(0, mix(P, .7, white)), (1, mix(P, .8, black))]),
      ),
    );
    canvas.drawRRect(rrect(-15, -24, 8, 6, 1.5), fillP(hx('#e7c76f')));
    canvas.drawLine(
      const Offset(-14, -11),
      const Offset(8, -11),
      strokeP(white, 1.6, cap: StrokeCap.round, a: .7),
    );
    canvas.drawRRect(rrect(-19, 2, 38, 5, 2.5), fillP(hx('#dfe3e8')));
    canvas.drawRRect(rrect(-19, 11, 26, 5, 2.5), fillP(hx('#dfe3e8')));
    canvas.drawPath(
      svgPath('M-22 -40Q-10 -46 10 -44'),
      strokeP(white, 1.4, a: .6),
    );
    canvas.restore();
  }
}
