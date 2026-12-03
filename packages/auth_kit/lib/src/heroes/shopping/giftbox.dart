import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/shopping.js `shopping-giftbox`: an open box in the brand
/// colour on a nest of tissue. A sweater (.34), a bottle (.56) and a card
/// (.78) drop in as the form fills; the lid hovers while it sends, lands, a
/// satin ribbon wraps it and the bow pops, with a Wrapped tag. An error leaves
/// the lid askew and a red tag on the box.
class GiftboxHero extends AuVectorHero {
  const GiftboxHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    final dark = mix(P, .62, _black),
        side = mix(P, .78, _black),
        lite = mix(P, .8, _white);
    final hex = C.hex['primary'] ?? '';
    var lightBox = false;
    if (RegExp(r'^#[0-9a-f]{6}$', caseSensitive: false).hasMatch(hex)) {
      final v = [
        for (var i = 1; i < 7; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16) / 255,
      ];
      lightBox = .2126 * v[0] + .7152 * v[1] + .0722 * v[2] > .55;
    }
    final rib0 = hx(lightBox ? '#4a3a36' : '#fffaf1');
    final rib1 = hx(lightBox ? '#2e2422' : '#f3e6cf');
    final rib2 = hx(lightBox ? '#1f1817' : '#d6c19c');
    Paint ribP(String d) =>
        shaderP(lin(svgBox(d), 0, 0, 1, 0, [(0, rib0), (.5, rib1), (1, rib2)]));
    Paint ribR(Rect r) =>
        shaderP(lin(r, 0, 0, 1, 0, [(0, rib0), (.5, rib1), (1, rib2)]));
    Paint sideP(String d) =>
        shaderP(lin(svgBox(d), 0, 0, 1, 0, [(0, side), (1, dark)]));

    final hide = bad != null ? 0.0 : sp(q, .955, .97);
    final ap = sp(q, .86, .9),
        land = sp(q, .93, .97),
        wrap = sp(q, .95, .99),
        pop = sp(q, .96, 1);
    final run = erring(f);

    // the glow
    final glowA = bad != null ? 0.0 : pop;
    if (glowA > 0) {
      final r = ell(150, 140, 140, 90);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(C.accent, .22)), (1, so(C.accent, 0))]),
          glowA,
        ),
      );
    }
    // the stars
    final starC = mix(C.hl, .55, _white);
    for (final (i, (x, y, s)) in const [
      (64.0, 92.0, 7.0),
      (248.0, 150.0, 5.0),
      (88.0, 58.0, 4.5),
      (236.0, 54.0, 6.0),
    ].indexed) {
      final tw = still ? .6 : .5 + .5 * math.sin(t * 2.2 + i * 1.7);
      final a = bad != null ? .12 : (.25 + .75 * pop) * tw;
      final d =
          'M$x ${y - s}Q${x + s * .18} ${y - s * .18} ${x + s} ${y}Q${x + s * .18} ${y + s * .18} $x ${y + s}'
          'Q${x - s * .18} ${y + s * .18} ${x - s} ${y}Q${x - s * .18} ${y - s * .18} $x ${y - s}Z';
      canvas.drawPath(svgPath(d), fillP(starC, a));
    }

    // gb-j (the jolt) > gb-all (placed, filtered offline)
    canvas.save();
    if (run) {
      canvas.translate(
        0,
        kf(sub(f, 400, 400), const [(0, 0), (.3, -8), (.6, 3), (1, 0)]),
      );
    }
    group(
      canvas,
      filter: bad == 'offline'
          ? CssFx.of([CssFx.saturate(.2), CssFx.brightness(.96)])
          : null,
      () {
        canvas.save();
        canvas.translate(150, 122);
        canvas.scale(1.22);
        canvas.translate(-161, -150);
        _box(
          canvas,
          f,
          P,
          dark,
          lite,
          rib0,
          rib1,
          rib2,
          ribP,
          ribR,
          sideP,
          hide,
          ap,
          land,
          wrap,
          pop,
          still,
          run,
        );
        canvas.restore();
      },
    );
    canvas.restore();

    // the string and the Wrapped tag
    final tg = bad != null ? 0.0 : sp(q, .97, 1);
    if (tg > 0) {
      canvas.drawPath(
        svgPath('M153 72C168 56 186 46 200 40'),
        strokeP(rib2, 1.3, a: tg),
      );
      canvas.save();
      canvas.translate(234, 36 + 8 * (1 - back(tg)));
      scenePill(canvas, 'Wrapped', fill: C.ok, check: true, alpha: tg);
      canvas.restore();
    }
  }

  void _box(
    Canvas canvas,
    AuHeroFrame f,
    Color P,
    Color dark,
    Color lite,
    Color rib0,
    Color rib1,
    Color rib2,
    Paint Function(String) ribP,
    Paint Function(Rect) ribR,
    Paint Function(String) sideP,
    double hide,
    double ap,
    double land,
    double wrap,
    double pop,
    bool still,
    bool run,
  ) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    canvas.drawOval(ell(164, 204, 96, 8), fillP(_black, .16));
    const inner = 'M86 126L116 110H236L206 126Z';
    canvas.drawPath(
      svgPath(inner),
      shaderP(
        lin(svgBox(inner), 0, 0, 0, 1, [(0, mix(P, .45, _black)), (1, dark)]),
      ),
    );
    // the tissue
    group(canvas, opacity: 1 - hide, () {
      canvas.save();
      if (!still) {
        canvas.translate(0, ((math.sin(t * 1.6) * .6) * 100).round() / 100);
      }
      const tis =
          'M92 126L98 104L112 116L122 96L136 112L150 92L160 110L176 94L186 108L204 92L212 108L230 100L232 112L206 126Z';
      canvas.drawPath(
        svgPath(tis),
        shaderP(
          lin(svgBox(tis), 0, 0, 1, 1, [
            (0, hx('#fffdf9')),
            (1, mix(P, .14, hx('#efe7de'))),
          ]),
        ),
      );
      canvas.drawPath(
        svgPath('M122 96L126 124M150 92L148 122M176 94L172 120M204 92L200 118'),
        strokeP(_white, .8, a: .7),
      );
      canvas.restore();
    });
    // the items
    void item(double at, void Function() draw) {
      final k = sp(q, at - .1, at);
      final a = math.min(1.0, k * 2.5) * (1 - hide);
      if (a <= 0) return;
      canvas.save();
      canvas.translate(0, (1 - back(k)) * -70);
      group(canvas, opacity: a, draw);
      canvas.restore();
    }

    item(.34, () {
      canvas.save();
      canvas.translate(128, 112);
      canvas.rotate(-6 * math.pi / 180);
      canvas.drawRRect(rrect(-28, -9, 56, 18, 5), fillP(hx('#e9dcc7')));
      canvas.drawRRect(rrect(-28, -9, 56, 6, 3), fillP(hx('#f4ead9')));
      canvas.drawPath(
        svgPath(
          'M-20 -2v10M-14 -2v10M-8 -2v10M-2 -2v10M4 -2v10M10 -2v10M16 -2v10',
        ),
        strokeP(hx('#d3c2a6'), 1.1),
      );
      canvas.drawPath(svgPath('M-28 1h56'), strokeP(hx('#cdbb9d'), 1));
      canvas.restore();
    });
    item(.56, () {
      canvas.save();
      canvas.translate(170, 98);
      final b = rrect(-10, -12, 20, 25, 5);
      canvas.drawRRect(
        b,
        shaderP(
          lin(b.outerRect, 0, 0, 1, 0, [
            (0, so(mix(C.hl, .4, _white), .95)),
            (1, so(mix(C.hl, .6, hx('#b9c7d8')), .9)),
          ]),
        ),
      );
      canvas.drawRRect(b, strokeP(_black, 1, a: .08));
      canvas.drawRRect(rrect(-6, -8, 5, 15, 2.5), fillP(_white, .6));
      canvas.drawRRect(rrect(-4, -20, 8, 8, 1.5), fillP(hx('#d4ae5c')));
      canvas.drawRRect(rrect(-4, -20, 3, 8, 1), fillP(hx('#f0d48a')));
      canvas.restore();
    });
    item(.78, () {
      canvas.save();
      canvas.translate(204, 100);
      canvas.rotate(12 * math.pi / 180);
      canvas.drawRRect(rrect(-15, -10, 30, 20, 2), fillP(hx('#fffdf8')));
      canvas.drawPath(
        svgPath('M-15 -10L0 2L15 -10'),
        strokeP(hx('#e3d7c4'), 1.2),
      );
      canvas.drawCircle(const Offset(0, 2), 4, fillP(P));
      canvas.drawPath(
        svgPath('M-2 1.5l1.5 1.5 2.6-3'),
        strokeP(C.onPrimary, 1, cap: StrokeCap.round),
      );
      canvas.restore();
    });
    canvas.drawPath(
      svgPath('M86 126L104 120L128 124L150 118L176 123L206 126Z'),
      fillP(hx('#f7efe5')),
    );
    const front = 'M86 126H206V204H86Z';
    canvas.drawPath(
      svgPath(front),
      shaderP(
        lin(svgBox(front), 0, 0, 1, 1, [
          (0, lite),
          (.55, P),
          (1, mix(P, .86, _black)),
        ]),
      ),
    );
    const sd = 'M206 126L236 110V188L206 204Z';
    canvas.drawPath(svgPath(sd), sideP(sd));
    canvas.drawPath(svgPath('M86 126H206'), strokeP(_white, 1.6, a: .5));
    canvas.drawPath(
      svgPath('M90 132V198'),
      strokeP(_white, 3, cap: StrokeCap.round, a: .22),
    );
    final ribA = bad != null ? 0.0 : wrap;
    group(canvas, opacity: ribA, () {
      canvas.drawRect(
        const Rect.fromLTWH(141, 126, 12, 78),
        ribR(const Rect.fromLTWH(141, 126, 12, 78)),
      );
      canvas.drawPath(
        svgPath('M216 120.7L222 117.5V195.5L216 198.7Z'),
        fillP(rib2),
      );
    });
    // the lid
    final lidA = math.min(1.0, ap * 3);
    if (lidA > 0) {
      group(canvas, opacity: lidA, () {
        final y = bad != null
            ? -30.0
            : -60 +
                  34 * eo(ap) +
                  26 * back(land) -
                  (still ? 0 : (1 - land) * ap * 2 * math.sin(t * 2.2));
        canvas.save();
        canvas.translate(0, y);
        if (bad != null) rotateAbout(canvas, -7, 160, 120);
        const top = 'M82 120L112 104H240L210 120Z';
        canvas.drawPath(
          svgPath(top),
          shaderP(
            lin(svgBox(top), 0, 1, .3, 0, [(0, lite), (1, mix(P, .6, _white))]),
          ),
        );
        canvas.drawPath(svgPath('M82 120H210V136H82Z'), fillP(P));
        canvas.drawPath(svgPath('M82 120H210'), strokeP(_white, 1.4, a: .45));
        const ls = 'M210 120L240 104V120L210 136Z';
        canvas.drawPath(svgPath(ls), sideP(ls));
        canvas.drawPath(
          svgPath('M82 136H210L240 120'),
          strokeP(_black, 1.2, a: .18),
        );
        group(canvas, opacity: bad != null ? 0 : wrap, () {
          const r1 = 'M141 120L171 104H183L153 120Z',
              r2 = 'M97 112L103 109H231L225 112Z';
          canvas.drawPath(svgPath(r1), ribP(r1));
          canvas.drawPath(svgPath(r2), ribP(r2));
          canvas.drawRect(
            const Rect.fromLTWH(141, 120, 12, 16),
            ribR(const Rect.fromLTWH(141, 120, 12, 16)),
          );
          canvas.drawPath(
            svgPath('M216 116.8L222 113.6V129.6L216 132.8Z'),
            fillP(rib2),
          );
        });
        group(canvas, opacity: bad != null ? 0 : math.min(1.0, pop * 3), () {
          canvas.save();
          scaleAbout(
            canvas,
            .4 + .6 * back(pop),
            .4 + .6 * back(pop),
            162,
            111,
          );
          for (final d in const [
            'M162 111C150 96 132 94 134 104C136 113 152 114 162 111Z',
            'M162 111C174 96 192 94 190 104C188 113 172 114 162 111Z',
          ]) {
            canvas.drawPath(svgPath(d), ribP(d));
            canvas.drawPath(svgPath(d), strokeP(rib2, 1));
          }
          canvas.drawPath(
            svgPath(
              'M159 112L150 128L156 126L158 132L163 114ZM165 112L174 127L168 126L166 132L161 114Z',
            ),
            fillP(rib1),
          );
          canvas.drawOval(ell(162, 111, 5, 4), fillP(rib0));
          canvas.drawOval(ell(162, 111, 5, 4), strokeP(rib2, 1));
          canvas.restore();
        });
        canvas.restore();
      });
    }
    // the error tag
    if (bad != null) {
      canvas.save();
      canvas.translate(146, 168);
      var a = 1.0;
      if (run) {
        final e = sub(f, 280, 400);
        a = kf(e, const [(0, 0), (1, 1)]);
        canvas.translate(0, kf(e, const [(0, -10), (1, 0)]));
        canvas.rotate(kf(e, const [(0, -8), (1, 0)]) * math.pi / 180);
      }
      group(canvas, opacity: a, () {
        canvas.drawPath(
          svgPath('M-40 -13H30L40 0L30 13H-40Z'),
          fillP(bad == 'offline' ? C.muted : C.error),
        );
        canvas.drawCircle(const Offset(-32, 0), 2.8, fillP(P));
        svgText(canvas, sceneWord(bad), -2, 4.5, size: 12, anchor: 'middle');
      });
      canvas.restore();
    }
  }
}
