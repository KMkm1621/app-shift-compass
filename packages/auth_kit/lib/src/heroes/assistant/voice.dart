import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant-2.js `assistant-voice`: a voice assistant. A studio microphone on a
/// short stand, its band in the brand colour, beside an empty caption card. Its light wakes on the
/// welcome; as you fill the form sound rings spread from the grille and your words land in the card
/// one by one. While it sends the rings draw in and the light breathes; when you are in the card
/// lifts with a check and a "Got it" tag. An error flattens the rings to grey dashes, turns the
/// light red, strikes the last word and rocks the mic.
class AssistantVoiceHero extends Rig2Hero {
  const AssistantVoiceHero();

  @override
  String get word => 'Got it';
  @override
  Offset get tagAt => const Offset(150, 20);
  @override
  int get errorMs => 420;

  static const _words = [
    (200.0, 80.0, 24.0),
    (228.0, 80.0, 36.0),
    (268.0, 80.0, 12.0),
    (200.0, 99.0, 34.0),
    (238.0, 99.0, 20.0),
    (262.0, 99.0, 18.0),
    (200.0, 118.0, 18.0),
    (222.0, 118.0, 38.0),
  ];

  static String _n(double v) {
    final s = v.toStringAsFixed(2);
    // `toFixed(2)` text, as the JS writes it into the path
    return s;
  }

  static Path _arc(double r, int side) {
    final an = 38 * math.pi / 180, cx = 108.0 + side * 30, cy = 70.0;
    final x1 = cx + side * r * math.cos(an),
        y1 = cy - r * math.sin(an),
        y2 = cy + r * math.sin(an);
    return svgPath(
      'M${_n(x1)} ${_n(y1)}A$r $r 0 0 ${side > 0 ? 1 : 0} ${_n(x1)} ${_n(y2)}',
    );
  }

  static final List<Path> _arcs = [
    for (var j = 0; j < 3; j++) ...[
      _arc(40.0 + j * 15, 1),
      _arc(40.0 + j * 15, -1),
    ],
  ];

  static const _cardD =
      'M196 54h80a14 14 0 0 1 14 14v68a14 14 0 0 1-14 14h-80a14 14 0 0 1-14-14v-12l-12 6 12-16V68a14 14 0 0 1 14-14z';
  static const _yoke = 'M76 70v32c0 18 14 30 32 30s32-12 32-30V70';

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = role(C, 'primary'), P = pj.c, V = vivid(C).c, dk = deepen(pj).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .93, 1), awake = sp(q, .04, .1);
    final said = 8 * sp(q, .18, .84);

    Paint glowP(Rect r, double o) => Paint()
      ..shader = svgRadial(
        r,
        const Offset(.5, .5),
        .5,
        [a(V, .55), a(V, 0)],
        const [0, 1],
      )
      ..color = Color.fromRGBO(0, 0, 0, o);

    // the glow
    final go = f2(err ? 0 : .25 + .35 * fin);
    if (go > 0) {
      final g = ell(108, 70, 90, 70);
      cv.drawOval(g, glowP(g, go));
    }
    // the rings: one more for every step of the form
    for (var i = 0; i < 6; i++) {
      final j = i >> 1;
      final lit = sp(q, .12 + j * .22, .2 + j * .22) * (1 - fin);
      final wave = t > 0 ? .55 + .45 * math.sin(t * 5 - j * 1.1) : 1.0;
      final o = f2(
        err ? .5 : lit * (i.isOdd ? .45 : 1) * (1 - .5 * send) * wave,
      );
      if (o <= 0) continue;
      cv.save();
      cv.translate(f2((i.isOdd ? 1 : -1) * 6 * send), 0);
      final p = err
          ? dashPath(_arcs[i], const [3, 5], 0, unit: null)
          : _arcs[i];
      cv.drawPath(
        p,
        strokeP(a(err ? C.muted : V, o), 4 - j * .7, cap: StrokeCap.round),
      );
      cv.restore();
    }
    cv.drawOval(
      ell(110, 206, 46, 7),
      fillP(a(black, .24))..maskFilter = blur(4),
    );

    // the microphone (rocks about 108 200 on an error)
    cv.save();
    if (jolting(f)) {
      final r = kf(const [0, -4, 2, 0], f.err, offs: const [0, .3, .65, 1]);
      cv.translate(108, 200);
      cv.rotate(rad(r));
      cv.translate(-108, -200);
    }
    Paint metal(Rect r) => Paint()
      ..shader = svgLinear(
        r,
        Offset.zero,
        const Offset(1, 0),
        const [Color(0xFF3A3F48), Color(0xFF9AA0AA), Color(0xFF262A31)],
        const [0, .3, 1],
      );
    cv.drawOval(ell(108, 200, 34, 8), fillP(const Color(0xFF1F2228)));
    cv.drawOval(ell(108, 197, 34, 8), metal(ell(108, 197, 34, 8)));
    cv.drawOval(ell(100, 195, 14, 2.4), fillP(a(white, .25)));
    rect(
      cv,
      104.5,
      132,
      7,
      64,
      3,
      metal(const Rect.fromLTWH(104.5, 132, 7, 64)),
    );
    cv.drawPath(
      svgPath(_yoke),
      strokeP(const Color(0xFF2C3038), 5, cap: StrokeCap.round),
    );
    cv.drawPath(
      svgPath(_yoke).shift(const Offset(-1, -1)),
      strokeP(a(white, .22), 1.4, cap: StrokeCap.round),
    );
    const head = Rect.fromLTWH(80, 26, 56, 100);
    cv.drawRRect(
      rr(80, 26, 56, 100, 28),
      Paint()
        ..shader = svgLinear(
          head,
          Offset.zero,
          const Offset(1, 0),
          const [
            Color(0xFF8D939E),
            Color(0xFFF4F6F9),
            Color(0xFFC9CED6),
            Color(0xFF7D838F),
            Color(0xFF5A606B),
          ],
          const [0, .18, .42, .8, 1],
        ),
    );
    // the grille: a 5 × 5 dot pattern, clipped to the head's top
    cv.save();
    cv.clipRRect(rr(80, 26, 56, 64, 28));
    final dot = fillP(a(const Color(0xFF2A2E36), .55));
    for (var y = 25.0; y < 90; y += 5) {
      for (var x = 80.0; x < 136; x += 5) {
        cv.drawCircle(Offset(x + 2.5, y + 2.5), 1.25, dot);
      }
    }
    final gl = strokeP(a(const Color(0xFF3A3F48), .35), 2);
    cv.drawLine(const Offset(80, 48), const Offset(136, 48), gl);
    cv.drawLine(const Offset(80, 68), const Offset(136, 68), gl);
    cv.restore();
    const band = Rect.fromLTWH(80, 86, 56, 18);
    cv.drawRect(
      band,
      Paint()
        ..shader = svgLinear(
          band,
          Offset.zero,
          const Offset(1, 0),
          [mixc(P, 70, black), mixc(P, 75, white), P, mixc(P, 55, black)],
          const [0, .22, .55, 1],
        ),
    );
    cv.drawRect(const Rect.fromLTWH(80, 86, 56, 2), fillP(a(white, .35)));
    final led = err
        ? C.error
        : fin > .3
        ? C.ok
        : awake > .5
        ? V
        : const Color(0xFF55606E);
    cv.drawCircle(const Offset(108, 114), 3.2, fillP(led));
    final breathe = t > 0 && send > 0 && fin == 0
        ? .6 + .4 * math.sin(t * 6)
        : 1.0;
    final lo = f2(err ? 0 : awake * breathe);
    if (lo > 0) {
      final g = ell(108, 114, 9, 9);
      cv.drawOval(g, glowP(g, lo));
    }
    rect(cv, 88, 32, 6, 88, 3, fillP(a(white, .45)));
    rect(cv, 69, 66, 10, 9, 3, fillP(const Color(0xFF2C3038)));
    rect(cv, 137, 66, 10, 9, 3, fillP(const Color(0xFF2C3038)));
    cv.restore();

    // the caption card
    cv.save();
    cv.translate(
      0,
      f2(-6 * eo(fin) + (t > 0 && !err ? math.sin(t * 1.3) * 1.2 : 0)),
    );
    final card = svgPath(_cardD);
    dropShadow(cv, card, 0, 6, 7, black, .2);
    cv.drawPath(card, fillP(const Color(0xFFFDFDFB)));
    cv.drawPath(svgPath('M196 54h80a14 14 0 0 1 14 14'), strokeP(white, 1.5));
    rect(cv, 196, 62, 30, 5, 2.5, fillP(a(dk, .25)));
    for (final (i, (x, y, w)) in _words.indexed) {
      rect(cv, x, y - 4, w, 8, 4, fillP(const Color(0xFFE3E5EA)));
      final k = eo(sp(said, i.toDouble(), i + 1.0));
      if (k > 0) rect(cv, x, y - 4, f2(math.max(.01, k * w)), 8, 4, fillP(dk));
    }
    if (err) {
      cv.drawPath(
        svgPath('M220 131q4-3 8 0t8 0 8 0 8 0'),
        strokeP(C.error, 2, cap: StrokeCap.round),
      );
    }
    for (var i = 0; i < 3; i++) {
      final o = f2(
        err
            ? 0
            : send *
                  (1 - fin) *
                  (t > 0
                      ? .35 + .65 * math.max(0, math.sin(t * 6 - i * .9))
                      : 1),
      );
      if (o > 0) cv.drawCircle(Offset(202.0 + i * 9, 137), 3, fillP(a(dk, o)));
    }
    final dO = f2(math.min(1, fin * 2));
    if (dO > 0) {
      cv.save();
      cv.translate(268, 132);
      cv.scale(f2(.4 + .6 * back(fin)));
      groupAlpha(cv, dO);
      final okc = role(C, 'ok');
      cv.drawCircle(Offset.zero, 11, fillP(okc.c));
      cv.drawPath(
        svgPath('M-4.6 0l3.2 3.2 6.4-6.6'),
        roundP(on(okc).c, 2.6, joinRound: true),
      );
      cv.restore();
      cv.restore();
    }
    cv.restore();
  }
}
