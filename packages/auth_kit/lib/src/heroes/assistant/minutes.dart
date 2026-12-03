import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant-2.js `assistant-minutes`: a meeting notes app. Three colleagues behind
/// a meeting table, a laptop and a mug, and an empty notepad propped in front. As the form fills
/// they speak in turn: a bubble pops over the speaker, a thread runs down to the pad and one line
/// of notes writes itself beside its tick box. While it sends a light runs down the page; when you
/// are in every box ticks, the pad straightens and lifts, and a "Summed up" tag pops. An error
/// strikes the last line in red and nudges the pad.
class AssistantMinutesHero extends Rig2Hero {
  const AssistantMinutesHero();

  @override
  String get word => 'Summed up';
  @override
  Offset get tagAt => const Offset(150, 18);
  @override
  int get errorMs => 380;

  // x, top, skin, hair, k
  static const _people = [
    (84.0, Color(0xFF6B7C93), Color(0xFFE8C4A0), Color(0xFF3B2A22), 0),
    (150.0, Color(0xFFC98B6B), Color(0xFF8D5A3B), Color(0xFF1D1714), 1),
    (216.0, Color(0xFF7A9A7E), Color(0xFFF1D3B8), Color(0xFFB5793C), 2),
  ];
  static const _w = [52.0, 40.0, 46.0];
  static const _body = 'M-30 126v-14c0-14 12-24 30-24s30 10 30 24v14z';

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = role(C, 'primary'),
        vj = vivid(C),
        V = vj.c,
        dkj = deepen(pj),
        dk = dkj.c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .93, 1);
    final said = 3 * sp(q, .14, .84), now = math.min(2, said.floor());

    // the glow
    final go = f2(fin);
    if (go > 0) {
      final g = ell(150, 160, 130, 80);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(V, .45), a(V, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, go),
      );
    }

    // the people
    final talkings = <bool>[];
    for (final (i, (x, top, skin, hair, k)) in _people.indexed) {
      final kk = sp(said, i.toDouble(), i + .4);
      final talking = said > i && said < i + 1.15 && fin == 0;
      talkings.add(talking);
      cv.save();
      cv.translate(x, 0);
      final body = svgPath(_body);
      cv.drawPath(body, fillP(top));
      cv.drawPath(
        body,
        Paint()
          ..shader = svgLinear(
            body.getBounds(),
            Offset.zero,
            const Offset(1, 0),
            [a(white, .2), a(white, 0), a(black, .2)],
            const [0, .45, 1],
          ),
      );
      cv.drawPath(
        svgPath('M-7 89l7 8 7-8'),
        strokeP(a(white, .5), 2, join: StrokeJoin.round),
      );
      rect(cv, -5, 78, 10, 12, 4, fillP(mixc(skin, 82, black)));
      cv.drawOval(ell(0, 66, 15, 17), fillP(skin));
      if (k == 0) {
        cv.drawPath(
          svgPath(
            'M-16 66c-2-14 6-22 16-22s18 7 16 22c-2-7-6-11-12-12-6 4-14 4-20 12z',
          ),
          fillP(hair),
        );
      } else if (k == 1) {
        cv.drawPath(
          svgPath(
            'M-15 62c0-12 7-18 15-18s15 6 15 18c-4-6-10-8-15-8s-11 2-15 8z',
          ),
          fillP(hair),
        );
        cv.drawCircle(const Offset(0, 44), 7, fillP(hair));
      } else {
        cv.drawPath(
          svgPath(
            'M-16 70c-3-16 5-26 16-26s19 10 16 26l-3-10c-4-1-12-5-14-9-2 5-9 8-13 9z',
          ),
          fillP(hair),
        );
        cv.drawPath(
          svgPath('M-16 64c-3 12-1 22 3 26M16 64c3 12 1 22-3 26'),
          strokeP(hair, 5, cap: StrokeCap.round),
        );
      }
      final eye = fillP(const Color(0xFF2A211C));
      cv.drawCircle(const Offset(-5.5, 67), 1.8, eye);
      cv.drawCircle(const Offset(5.5, 67), 1.8, eye);
      final talk = talking && t > 0 ? math.sin(t * 9 + i).abs() : 0.0;
      final mouth = fin > 0
          ? svgPath('M-5 73q5 5 10 0')
          : err
          ? svgPath('M-4 75q4-2 8 0')
          : (Path()
              ..moveTo(-4, 74)
              ..quadraticBezierTo(0, 74 + f2(3 + 3 * talk), 4, 74));
      cv.drawPath(
        mouth,
        strokeP(const Color(0xFF7A3F33), 1.8, cap: StrokeCap.round),
      );
      cv.drawOval(ell(-6, 58, 5, 3), fillP(a(white, .22)));
      // the bubble over the speaker
      final bo = f2(
        err
            ? 0
            : talking
            ? math.min(1, kk * 2)
            : 0,
      );
      if (bo > 0) {
        cv.save();
        cv.translate(k == 2 ? 22 : -22, 36);
        cv.scale(f2(.6 + .4 * back(kk)));
        groupAlpha(cv, bo);
        cv.drawPath(
          svgPath(
            'M-15-10h30a7 7 0 0 1 7 7v6a7 7 0 0 1-7 7h${k == 2 ? '-21l-6 7v-7h-3' : '-3v7l-6-7h-21'}a7 7 0 0 1-7-7v-6a7 7 0 0 1 7-7z',
          ),
          fillP(err ? C.muted : V),
        );
        final dot = fillP(on(vj).c);
        for (final dx in const [-7.0, 0.0, 7.0]) {
          cv.drawCircle(Offset(dx, 0), 2.2, dot);
        }
        cv.restore();
        cv.restore();
      }
      cv.restore();
    }

    // the table, the laptop and the mug
    cv.drawOval(
      ell(150, 204, 130, 9),
      fillP(a(black, .2))..maskFilter = blur(6),
    );
    final top = svgPath('M36 122h228l22 34H14z');
    cv.drawPath(
      top,
      Paint()
        ..shader = svgLinear(
          top.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFD7AD84), Color(0xFFB98A5E)],
          const [0, 1],
        ),
    );
    cv.drawLine(
      const Offset(36, 122),
      const Offset(264, 122),
      strokeP(a(white, .35), 1.5),
    );
    const edge = Rect.fromLTWH(14, 156, 272, 9);
    cv.drawRect(
      edge,
      Paint()
        ..shader = svgLinear(
          edge,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF93653F), Color(0xFF6E4A2D)],
          const [0, 1],
        ),
    );
    cv.drawPath(svgPath('M58 128h60l-4 6H54z'), fillP(a(white, .12)));
    cv.save();
    cv.translate(66, 128);
    final base = svgPath('M-14 0h28l-3 10h-22z');
    cv.drawPath(
      base,
      Paint()
        ..shader = svgLinear(
          base.getBounds(),
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFD9DDE3), Color(0xFF9AA1AC)],
          const [0, 1],
        ),
    );
    cv.drawRect(
      const Rect.fromLTRB(-12, -18, 12, 0),
      fillP(const Color(0xFF2C3038)),
    );
    cv.drawRect(
      const Rect.fromLTRB(-10.5, -16.5, 10.5, -1.5),
      fillP(mixc(V, 30, const Color(0xFF1D2129))),
    );
    cv.drawPath(svgPath('M-10-16h8l-6 14h-2z'), fillP(a(white, .12)));
    cv.restore();
    cv.save();
    cv.translate(234, 136);
    cv.drawOval(ell(0, 6, 9, 2.6), fillP(a(black, .2)));
    cv.drawPath(
      svgPath('M-8-10h16v14a4 4 0 0 1-4 4h-8a4 4 0 0 1-4-4z'),
      fillP(const Color(0xFFF4F1EC)),
    );
    cv.drawPath(
      svgPath('M8-6c6 0 6 8 0 8'),
      strokeP(const Color(0xFFE2DDD4), 2.4),
    );
    cv.drawOval(ell(0, -10, 8, 2.2), fillP(const Color(0xFF6B4A32)));
    cv.drawLine(
      const Offset(-5, -8),
      const Offset(-5, 2),
      strokeP(a(white, .7), 2, cap: StrokeCap.round),
    );
    cv.restore();

    // the threads from the speaker to the pad
    for (final (i, (x, _, _, _, _)) in _people.indexed) {
      final kk = sp(said, i.toDouble(), i + .4);
      final o = f2(talkings[i] && !err ? .9 * kk : 0);
      if (o <= 0) continue;
      final p = svgPath(
        'M${x + (i == 2 ? 22 : -22)} 50Q$x ${i == 1 ? 110 : 120} ${130 + i * 6} ${150 + i * 13}',
      );
      cv.drawPath(
        dashPath(p, const [2, 4], 0, unit: null),
        strokeP(a(V, o), 2, cap: StrokeCap.round),
      );
    }

    // the pad
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, -5, 4, -2, 0], f.err, offs: const [0, .25, .55, .8, 1]),
        0,
      );
    }
    cv.translate(150, f2(166 - 8 * eo(fin)));
    cv.rotate(rad(f2(-3 + 3 * eo(fin))));
    cv.scale(f2(1 + .08 * back(fin)));
    final pad = rectPath(-46, -36, 92, 72, 6);
    dropShadow(cv, pad, 0, 6, 5, const Color(0xFF2A1A0C), .3);
    cv.drawPath(
      pad,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(-46, -36, 92, 72),
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFFFFFFF), Color(0xFFEFECE4)],
          const [0, 1],
        ),
    );
    rect(cv, -46, -36, 92, 13, 6, fillP(dk));
    cv.drawRect(const Rect.fromLTWH(-46, -28, 92, 5), fillP(dk));
    final ro = f2(
      fin > 0 || err
          ? 0
          : t > 0
          ? (math.sin(t * 4) > 0 ? 1 : .35)
          : 1,
    );
    if (ro > 0) {
      cv.drawCircle(
        const Offset(36, -29.5),
        3,
        fillP(a(const Color(0xFFFF5A4E), ro)),
      );
    }
    rect(cv, -38, -31, 26, 3.5, 1.75, fillP(a(on(dkj).c, .7)));
    for (var i = 0; i < 3; i++) {
      cv.save();
      cv.translate(0, -11.0 + i * 15);
      rect(cv, -36, -5, 10, 10, 2.4, strokeP(const Color(0xFFB9B4AA), 1.5));
      final tk = f2(sp(fin, i * .15, i * .15 + .3));
      if (tk > 0) {
        cv.drawPath(
          svgPath('M-34 0l2.6 2.6 5-5.2'),
          roundP(a(dk, tk), 2.2, joinRound: true),
        );
      }
      final w = sp(said, i + .3, i + 1.0);
      if (w > 0) {
        rect(
          cv,
          -20,
          -3,
          f2(math.max(.01, _w[i] * eo(w))),
          6,
          3,
          fillP(const Color(0xFF3B3A40)),
        );
      }
      cv.restore();
    }
    if (err) {
      cv.save();
      cv.translate(0, -11.0 + now * 15);
      cv.drawLine(
        const Offset(-22, 0),
        const Offset(34, 0),
        strokeP(C.error, 2.6, cap: StrokeCap.round),
      );
      cv.restore();
    }
    if (send > 0 && fin == 0 && !err) {
      cv.save();
      cv.clipRRect(rr(-46, -36, 92, 72, 6));
      final y = f2(-60 + ((t > 0 ? t * .9 : .5) % 1) * 100);
      final r = Rect.fromLTWH(-46, y, 92, 26);
      cv.drawRect(
        r,
        Paint()
          ..shader = svgLinear(
            r,
            Offset.zero,
            const Offset(0, 1),
            [a(V, 0), a(V, .3), a(V, 0)],
            const [0, .5, 1],
          ),
      );
      cv.restore();
    }
    cv.restore();
  }
}
