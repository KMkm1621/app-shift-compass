import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/realestate-2.js `realestate-dollhouse`: a home-buying app. A house with its front
/// cut away, four dark empty rooms. Each step of the form moves into one room (living room, kitchen,
/// bedroom, study): the furniture lands and the lamp goes on. While it sends smoke curls from the
/// chimney; when you are in the roof glints, a heart rises and "Love it" pops. An error puts every
/// light out, the way a power cut would (the lamps flicker once on the jolt).
class RealestateDollhouseHero extends Rig2Hero {
  const RealestateDollhouseHero();

  @override
  String get word => 'Love it';
  @override
  Offset get tagAt => const Offset(150, 6);
  @override
  int get errorMs => 420;

  static const _rooms = [
    (78.0, 132.0, 70.0, 52.0),
    (152.0, 132.0, 70.0, 52.0),
    (78.0, 78.0, 70.0, 50.0),
    (152.0, 78.0, 70.0, 50.0),
  ];

  static List<String> _furn(
    String p,
    String p30,
    String p75,
    String p70k,
    String p80,
    String dk,
  ) => [
    // living: sofa in the brand colour, a floor lamp, a rug, a picture
    '<ellipse cx="113" cy="181" rx="26" ry="3" fill="$p30"/><rect x="92" y="160" width="42" height="16" rx="5" fill="$p"/><rect x="94" y="154" width="38" height="10" rx="4" fill="$p75"/><rect x="90" y="162" width="6" height="14" rx="3" fill="$p70k"/><rect x="130" y="162" width="6" height="14" rx="3" fill="$p70k"/><path d="M142 180v-36" stroke="#3a3530" stroke-width="1.6"/><path d="M137 146h10l-2-8h-6z" fill="#f4e3c0"/><rect x="100" y="138" width="20" height="13" rx="1" fill="#ffffff" stroke="#c9a272" stroke-width="1.5"/><path d="M102 148l5-5 4 3 3-3 4 5" fill="none" stroke="#7fa46a" stroke-width="1.2"/>',
    // kitchen: counter, stools, a pendant lamp, a plant
    '<rect x="158" y="160" width="58" height="22" rx="2" fill="#e9e3da"/><rect x="158" y="158" width="58" height="4" rx="1" fill="#8a7a68"/><rect x="164" y="166" width="12" height="10" rx="1" fill="#d4cdc2"/><rect x="180" y="166" width="12" height="10" rx="1" fill="#d4cdc2"/><path d="M186 132v8" stroke="#3a3530" stroke-width="1.2"/><path d="M180 146a6 6 0 0 1 12 0z" fill="$dk"/><rect x="202" y="148" width="8" height="10" rx="2" fill="#c98b5b"/><circle cx="206" cy="144" r="6" fill="#5f9c47"/>',
    // bedroom: bed with a brand blanket, a bedside lamp
    '<rect x="88" y="104" width="8" height="22" rx="2" fill="#8a6446"/><rect x="92" y="112" width="44" height="10" rx="3" fill="#f4f1ea"/><rect x="104" y="110" width="34" height="12" rx="3" fill="$p80"/><rect x="104" y="118" width="34" height="6" rx="2" fill="$p"/><rect x="94" y="108" width="10" height="5" rx="2.5" fill="#ffffff"/><rect x="138" y="114" width="6" height="12" fill="#a77a55"/><path d="M137 104h8l-1.6 6h-4.8z" fill="#f4e3c0"/>',
    // study: desk, laptop, a chair, shelves
    '<rect x="160" y="112" width="40" height="3" fill="#8a6446"/><path d="M164 115v11M196 115v11" stroke="#8a6446" stroke-width="2"/><path d="M172 112l3-9h14l-3 9z" fill="#3a3f48"/><path d="M174 104l2-6" stroke="#ffffff" stroke-opacity=".4"/><rect x="204" y="106" width="10" height="20" rx="3" fill="$dk"/><rect x="160" y="88" width="30" height="3" fill="#8a6446"/>'
        '${[
          for (var i = 0; i < 4; i++) '<rect x="${162 + i * 6}" y="${80 + (i % 2)}" width="4" height="${8 - (i % 2)}" fill="${const ['#c96a4b', '#e9c77a', '#6b8bb5', '#7fa46a'][i]}"/>',
        ].join()}',
  ];

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = solid(C), P = pj.c, dk = deepen(pj).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final n = 4 * sp(q, .1, .84);

    final glowO = f2(err ? 0 : .3 * sp(n, 0, 4) + .7 * fin);
    if (glowO > 0) {
      final g = ell(150, 130, 130, 80);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            const [Color(0x8CFFD98A), Color(0x00FFD98A)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, glowO),
      );
    }
    cv.drawOval(
      ell(150, 198, 110, 8),
      fillP(a(black, .25))..maskFilter = blur(5),
    );
    cv.drawPath(
      svgPath('M40 192q110-10 220 0v6H40z'),
      fillP(const Color(0xFF6AA14F)),
    );
    // smoke while it sends
    final smokeOn = send > 0 || fin > 0;
    for (var i = 0; i < 3; i++) {
      final ph = t != 0 ? (t * .5 + i / 3) % 1 : (i + .5) / 3;
      final o = f2(smokeOn && !err ? .55 * math.sin(math.pi * ph) : 0);
      if (o <= 0) continue;
      cv.drawCircle(
        Offset(f2(202 + 8 * ph + math.sin(ph * 6) * 3), f2(22 - 30 * ph)),
        5.0 + i * 2,
        fillP(a(const Color(0xFFC9CCD2), o)),
      );
    }
    cv.drawRect(
      const Rect.fromLTWH(194, 30, 16, 30),
      fillP(const Color(0xFF9A6B55)),
    );
    rect(cv, 192, 26, 20, 6, 1, fillP(const Color(0xFF7D5544)));
    Paint wl(Rect r) => Paint()
      ..shader = svgLinear(
        r,
        Offset.zero,
        const Offset(1, 0),
        const [Color(0xFFFBF8F2), Color(0xFFE4DDD0)],
        const [0, 1],
      );
    cv.drawRect(
      const Rect.fromLTWH(70, 72, 160, 120),
      wl(const Rect.fromLTWH(70, 72, 160, 120)),
    );
    for (final (i, (x, y, w, h)) in _rooms.indexed) {
      cv.drawRect(Rect.fromLTWH(x, y, w, h), fillP(const Color(0xFF2B3441)));
      final l = sp(n, i + .4, i + 1.0);
      final flick = t != 0 && l > 0 && l < 1
          ? .8 + .2 * math.sin(t * 30 + i)
          : 1.0;
      var lo = f2(err ? 0 : l * flick);
      if (jolting(f)) {
        lo = kf(const [.9, 0, .6, 0], f.err, offs: const [0, .2, .4, 1]);
      }
      if (lo > 0) {
        final r = Rect.fromLTWH(x, y, w, h);
        cv.drawRect(
          r,
          Paint()
            ..shader = svgRadial(
              r,
              const Offset(.5, .3),
              .8,
              const [Color(0xFFFFF1CF), Color(0xFFF3DCAE)],
              const [0, 1],
            )
            ..color = Color.fromRGBO(0, 0, 0, lo),
        );
      }
      cv.drawRect(
        Rect.fromLTWH(x, y + h - 4, w, 4),
        fillP(a(const Color(0xFFB08A64), .8)),
      );
    }
    final furn = _furn(
      hexOf(P),
      hexOf(mixc(P, 30, white)),
      hexOf(mixc(P, 75, white)),
      hexOf(mixc(P, 70, black)),
      hexOf(mixc(P, 80, white)),
      hexOf(dk),
    );
    for (var i = 0; i < 4; i++) {
      final k = sp(n, i.toDouble(), i + .6);
      final o = f2(math.min(1, k * 3));
      if (o <= 0) continue;
      cv.save();
      cv.translate(0, f2(-16 * (1 - back(k))));
      groupAlpha(cv, o);
      svgLite(cv, furn[i], tint: err ? brightnessTint(.45) : null);
      cv.restore();
      cv.restore();
    }
    cv.drawRect(
      const Rect.fromLTWH(70, 72, 160, 120),
      strokeP(const Color(0xFFE4DDD0), 2),
    );
    final div = svgPath('M148 74v118M70 130h160');
    cv.drawPath(div, strokeP(white, 5)..shader = wl(div.getBounds()).shader);
    final roof = svgPath('M56 78L150 18l94 60z');
    cv.drawPath(
      roof,
      Paint()
        ..shader = svgLinear(
          roof.getBounds(),
          Offset.zero,
          const Offset(1, 1),
          [mixc(P, 72, white), P, mixc(P, 60, black)],
          const [0, .5, 1],
        ),
    );
    cv.drawPath(svgPath('M56 78L150 18'), strokeP(a(white, .35), 2));
    cv.drawPath(svgPath('M64 78h172'), strokeP(mixc(P, 50, black), 4));
    final gk = sp(fin, 0, .6), go = f2(math.sin(math.pi * gk));
    if (go > 0) {
      cv.save();
      cv.translate(f2(60 * gk), f2(-4 * gk));
      cv.drawPath(
        svgPath('M110 44l14-9'),
        strokeP(a(white, go), 3, cap: StrokeCap.round),
      );
      cv.restore();
    }
    final h = sp(fin, .3, 1), ho = f2(math.min(1, h * 3));
    if (ho > 0) {
      cv.save();
      cv.translate(150, f2(60 - 6 * eo(h)));
      cv.scale(f2(.6 + .7 * back(h)));
      cv.drawPath(
        svgPath('M0 6C-10-1-12-8-7-12c3-2 6-1 7 2 1-3 4-4 7-2 5 4 3 11-7 18z'),
        fillP(a(const Color(0xFFFF5A6E), ho)),
      );
      cv.restore();
    }
  }
}
