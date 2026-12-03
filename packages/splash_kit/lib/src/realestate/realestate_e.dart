// Real estate splashes E (variants/est-e.js) — Mortgages (3) + Rooms & flatmates (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Mortgages stay sober (no bounce, no claims, curves without axis or numbers);
// the flatmate ones may pop a little. The only figure is the app's `sale`.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the est-e.js helpers) -------------------------------------

/// est-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// est-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// est-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, size, gap})`: an object, the name (Fraunces, margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in, the tagline rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// An SVG drawn at its viewBox size (`width`/`height` = the viewBox's).
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// `<g class="x">` round one SVG part, laid over the whole viewBox.
Widget _layer(Widget child) => Positioned.fill(child: child);

/// A `<path>` element of the mark (not a `<circle>`, `<rect>` or `<ellipse>`):
/// what `.x-mark path` selects.
bool _isPathEl(SvgShape s) => s.circle == null && s.rect == null && s.ellipse == null;

/// Chat Bubbles' sample name (its args' `brand`): engine.js `fitName` leaves
/// the design's own name alone.
const _cbSample = 'Roomtalk';

/// Curve Draw's six bars: (left, top) in px of the 220 × 140 art, each top
/// 16 px under the curve at its centre (x 24 … 184), all down to y 136.
const List<(double, double)> _cdBars = [(15, 35), (47, 41), (79, 53), (111, 68), (143, 86), (175, 106)];

final List<SplashDef> realestateE = [
  // ===================== MORTGAGES ===========================================

  // 1 — Curve Draw -------------------------------------------------------------
  SplashDef(
    id: 'est-curve-draw',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Curve Draw',
    line: 'A smooth curve eases down from left to right like a balance being paid off, a dot rests at its end, and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Amortly', 'tagline': 'Your mortgage, step by step', 'mark': 'house', 'bg': '#0f2a3d', 'ink': '#f3f7fa', 'accent': '#7fd1c1', 'homeBg': '#f4f8fa', 'homeInk': '#0f2a3d'},
    build: (c) {
      const d = 'M12 18C78 20 140 64 208 104';
      const vb = Rect.fromLTWH(0, 0, 220, 140);
      // `color-mix(in srgb, accent 26%, transparent)` = the accent at .26.
      final barColor = c.accent.withValues(alpha: c.accent.a * .26);
      final art = SizedBox(
        width: 220,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // Each bar's top 16 px under the curve at its centre, on one
          // baseline at y 136; transform-origin 50% 100%.
          for (final (i, (x, y)) in _cdBars.indexed)
            Positioned(
              left: x,
              top: y,
              width: 18,
              height: 136 - y,
              child: Part('cd-bar$i', origin: Alignment.bottomCenter, child: _box(18, 136 - y, barColor, BorderRadius.circular(4))),
            ),
          _layer(Part.builder('cd-line', builder: (_, v) => _svg(220, 140, [SvgShape.path(d, stroke: c.accent, width: 5)], draw: v.draw))),
          // transform-box: fill-box; transform-origin: center → the dot's centre (208, 104).
          _layer(Part('cd-dot', origin: svgOrigin(const Size(220, 140), vb, 208, 104), child: _svg(220, 140, [SvgShape.circle(208, 104, 9, fill: c.ink)]))),
        ]),
      );
      return _col(c, art, pre: 'cd', size: 50, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < _cdBars.length; i++)
        Tk('cd-bar$i', const [Kf(o: 0, t: Tf(sy: .2)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: i * 45),
      _draw('cd-line', 120, 560),
      Tk('cd-dot', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 600),
      ..._nameIn('cd', 480),
    ],
  ),

  // 2 — Rate Card --------------------------------------------------------------
  SplashDef(
    id: 'est-rate-card',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Rate Card',
    line: 'A white card comes into focus out of a soft blur showing the app\'s figure, and the name and tagline settle under it.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Fixedwell', 'tagline': 'Rates you can read at a glance', 'mark': 'house', 'bg': '#e9eef4', 'ink': '#14243a', 'accent': '#2f6bd8', 'card': '#ffffff', 'sale': 'Step 2 of 4', 'homeBg': '#f6f8fb', 'homeInk': '#14243a'},
    build: (c) {
      final card = c.a.color('card') ?? const Color(0xFFFFFFFF);
      // 236 wide, padding 20 22 22, a grid of two rows 18 apart, centred.
      final art = Part(
        'rc-card',
        child: Container(
          width: 236,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [cssShadow(0, 18, 40, const Color.fromRGBO(20, 36, 58, .45), spread: -22)],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              c.mark(size: 30, color: c.accent),
              const SizedBox(width: 10),
              _box(64, 6, c.ink.withValues(alpha: c.ink.a * .14), BorderRadius.circular(3)),
            ]),
            const SizedBox(height: 18),
            Part('rc-sale', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 30, weight: FontWeight.w700, color: c.ink, ls: -.01, height: 1))),
          ]),
        ),
      );
      return _col(c, art, pre: 'rc', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('rc-card', const [Kf(o: 0, t: Tf(s: .97), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 480, ease: Ease.out),
      _fadeUp('rc-sale', 220, 320, 6),
      ..._nameIn('rc', 420),
    ],
  ),

  // 3 — Lock Roof --------------------------------------------------------------
  SplashDef(
    id: 'est-lock-roof',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Lock Roof',
    line: 'A roof and walls draw on, a padlock body sets in the middle, and its shackle draws and drops shut with a small click.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Haventerm', 'tagline': 'Lock in a home loan, calmly', 'mark': 'house', 'bg': '#16213a', 'ink': '#f5f1e8', 'accent': '#e3b25c', 'homeBg': '#f7f5f0', 'homeInk': '#16213a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 150);
      Widget drawn(String name, String d, Color col) =>
          _layer(Part.builder(name, builder: (_, v) => _svg(160, 150, [SvgShape.path(d, stroke: col, width: 6)], draw: v.draw)));
      final art = SizedBox(
        width: 160,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('lr-roof', 'M14 74 80 20 146 74', c.ink),
          drawn('lr-walls', 'M32 62V138H128V62', c.ink),
          _layer(Part('lr-shackle', child: Part.builder('lr-arc', builder: (_, v) => _svg(160, 150, [SvgShape.path('M68 98V84a12 12 0 0 1 24 0V98', stroke: c.accent, width: 6)], draw: v.draw)))),
          // transform-box: fill-box → the body's box 58..102 × 94..126, centre (80, 110).
          _layer(Part('lr-body',
              origin: svgOrigin(const Size(160, 150), vb, 80, 110),
              child: _svg(160, 150, [
                SvgShape.rect(58, 94, 44, 32, rx: 7, fill: c.accent),
                SvgShape.circle(80, 108, 4, fill: c.bg),
                SvgShape.path('M80 110v7', stroke: c.bg, width: 3),
              ]))),
        ]),
      );
      return _col(c, art, pre: 'lr', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('lr-roof', 0, 400),
      _draw('lr-walls', 120, 400),
      Tk('lr-body', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 300),
      _draw('lr-arc', 380, 240, Ease.out),
      // The click: the open shackle drops 7 px into the body, once.
      Tk('lr-shackle', const [Kf(t: Tf(y: -7)), Kf(t: Tf(y: 0))], dur: 160, ease: Ease.out, delay: 640),
      ..._nameIn('lr', 470),
    ],
  ),

  // ===================== ROOMS & FLATMATES ===================================

  // 4 — Overlap Circles --------------------------------------------------------
  SplashDef(
    id: 'est-overlap-circles',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Overlap Circles',
    line: 'Two rings slide in from either side until they overlap, and the shared middle fills with the accent colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bothways', 'tagline': 'Rooms that suit you both', 'mark': 'chat', 'bg': '#fff4e4', 'ink': '#2b2116', 'accent': '#ff6a3d', 'homeBg': '#fffaf2', 'homeInk': '#2b2116'},
    build: (c) {
      final art = SizedBox(
        width: 184,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-box: fill-box → the lens's box 64..120 × 18..110, centre (92, 64) = the SVG's centre.
          _layer(Part('oc-lens', child: _svg(184, 128, [SvgShape.path('M92 18.04A56 56 0 0 1 92 109.96A56 56 0 0 1 92 18.04Z', fill: c.accent)]))),
          _layer(Part('oc-l', child: _svg(184, 128, [SvgShape.circle(60, 64, 56, stroke: c.ink, width: 5)]))),
          _layer(Part('oc-r', child: _svg(184, 128, [SvgShape.circle(124, 64, 56, stroke: c.ink, width: 5)]))),
        ]),
      );
      return _col(c, art, pre: 'oc', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('oc-l', const [Kf(o: 0, t: Tf(x: -44)), Kf(o: 1, t: Tf(x: 0))], spring: Spring.soft),
      Tk('oc-r', const [Kf(o: 0, t: Tf(x: 44)), Kf(o: 1, t: Tf(x: 0))], spring: Spring.soft, delay: 40),
      Tk('oc-lens', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 360),
      ..._nameIn('oc', 460),
    ],
  ),

  // 5 — Door Row ---------------------------------------------------------------
  SplashDef(
    id: 'est-door-row',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Door Row',
    line: 'Three doors pop up in a row one after another, and the middle one swings open on the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Doorshare', 'tagline': 'A room behind every door', 'mark': 'key', 'bg': '#f2ecff', 'ink': '#261a4a', 'accent': '#7b5cff', 'homeBg': '#faf8ff', 'homeInk': '#261a4a'},
    build: (c) {
      const r = BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3));
      // A door: 72 × 112, transform-origin 50% 100%.
      Widget door(String cls, List<Widget> inner) =>
          Part(cls, origin: Alignment.bottomCenter, child: SizedBox(width: 72, height: 112, child: Stack(clipBehavior: Clip.none, children: inner)));
      List<Widget> panel(Color knob) => [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: r))),
            Positioned(right: 11, top: 58, child: _box(8, 8, knob, BorderRadius.circular(4))),
          ];
      final mid = [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r))),
        Positioned.fill(child: Center(child: c.mark(size: 44, color: c.bg))),
        // transform-origin 0 50%; turned 76° at most, so its back never shows.
        Positioned.fill(child: Part('dr-panel', origin: Alignment.centerLeft, child: Stack(clipBehavior: Clip.none, children: panel(c.accent)))),
      ];
      final art = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        door('dr-1', panel(c.bg)),
        const SizedBox(width: 14),
        door('dr-2', mid),
        const SizedBox(width: 14),
        door('dr-3', panel(c.bg)),
      ]);
      return _col(c, art, pre: 'dr', size: 46, gap: 30);
    },
    intro: (c) {
      Tk pop(String part, int d) => Tk(part, const [Kf(o: 0, t: Tf(y: 10, s: .9)), Kf(o: 1, t: Tf(y: 0, s: 1))], spring: Spring.pop, delay: d);
      return [
        pop('dr-1', 0),
        pop('dr-2', 90),
        pop('dr-3', 180),
        Tk('dr-panel', const [Kf(t: Tf(persp: 420, rotY: 0)), Kf(t: Tf(persp: 420, rotY: 76))], dur: 420, ease: Ease.out, delay: 380),
        ..._nameIn('dr', 480),
      ];
    },
  ),

  // 6 — Sofa Draw --------------------------------------------------------------
  SplashDef(
    id: 'est-sofa-draw',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Sofa Draw',
    line: 'A sofa outline draws on, and one cushion drops onto the seat with a small bounce.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Couchmate', 'tagline': 'Share a place that feels like home', 'mark': 'house', 'bg': '#e9f4ee', 'ink': '#183326', 'accent': '#e07a2f', 'homeBg': '#f5faf7', 'homeInk': '#183326'},
    build: (c) {
      Widget drawn(String name, String d) => _layer(Part.builder(name, builder: (_, v) => _svg(200, 112, [SvgShape.path(d, stroke: c.ink, width: 5)], draw: v.draw)));
      final art = SizedBox(
        width: 200,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('sf-back', 'M40 58V32a12 12 0 0 1 12-12H148a12 12 0 0 1 12 12V58'),
          drawn('sf-seat', 'M24 66a12 12 0 0 1 24 0V78H152V66a12 12 0 0 1 24 0V98H24Z'),
          drawn('sf-legs', 'M40 98v10M160 98v10'),
          _layer(Part('sf-cush', child: _svg(200, 112, [SvgShape.rect(80, 48, 44, 28, rx: 9, fill: c.accent)]))),
        ]),
      );
      return _col(c, art, pre: 'sf', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('sf-back', 0, 420),
      _draw('sf-seat', 100, 460),
      _draw('sf-legs', 380, 200, Ease.out),
      Tk('sf-cush', const [Kf(o: 0, t: Tf(y: -28)), Kf(o: 1, t: Tf(y: 0))], spring: Spring.pop, delay: 420),
      ..._nameIn('sf', 480),
    ],
  ),

  // 7 — Chat Bubbles -----------------------------------------------------------
  SplashDef(
    id: 'est-chat-bubbles',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Chat Bubbles',
    line: 'A small white bubble pops in, then a coloured reply bubble pops beside it and the name types into it letter by letter.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Roomtalk', 'tagline': 'Meet your next flatmate', 'mark': 'chat', 'bg': '#fdf1e6', 'ink': '#2a1d14', 'accent': '#22665a', 'card': '#ffffff', 'homeBg': '#fffaf5', 'homeInk': '#2a1d14'},
    build: (c) {
      final card = c.a.color('card') ?? const Color(0xFFFFFFFF);
      final letters = c.a.brand.characters.toList();
      final style = SplashFonts.word(c.bg, size: 38);
      // data-role="name": engine.js `fitName` zooms the letters (CSS zoom on
      // .cb-word) until the reply bubble round them — the name plus its 26 px
      // side paddings — is within the stage's 358 px, in up to four rounds.
      // The name's width is the sum of its inline-block letters (each glyph
      // plus its −.02em letter-spacing).
      var w = 0.0;
      for (final l in letters) {
        w += SplashFonts.measure(l, size: 38, ls: -.02);
      }
      var k = 1.0;
      if (c.a.brand != _cbSample) {
        for (var round = 0; round < 4; round++) {
          final ext = 52 + w * k;
          final f = ext <= kNameMax + .5 ? 1.0 : kNameMax / ext;
          if (f >= .995) break;
          k *= math.max(.2, f);
        }
      }
      final row = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < letters.length; i++) Part('cb-l$i', child: Line(letters[i], style)),
      ]);
      final word = k == 1 ? row : SizedBox(width: w * k, height: 38 * k, child: FittedBox(fit: BoxFit.contain, child: row));
      final dots = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          _box(9, 9, c.ink.withValues(alpha: c.ink.a * .5), BorderRadius.circular(4.5)),
        ],
      ]);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // margin-right 120 px: the bubble sits 60 px left of the centre line.
          Padding(
            padding: const EdgeInsets.only(right: 120),
            child: Part(
              'cb-b1',
              origin: Alignment.bottomLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22), bottomRight: Radius.circular(22), bottomLeft: Radius.circular(6)),
                  boxShadow: [cssShadow(0, 10, 26, const Color.fromRGBO(42, 29, 20, .5), spread: -18)],
                ),
                child: dots,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Part(
            'cb-b2',
            origin: Alignment.bottomRight,
            child: Container(
              padding: const EdgeInsets.fromLTRB(26, 16, 26, 18),
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(26), topRight: Radius.circular(26), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(26)),
              ),
              child: word,
            ),
          ),
          const SizedBox(height: 14),
          Part('cb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = c.a.brand.characters.length;
      final step = n > 1 ? math.min(40.0, 260 / (n - 1)) : 0.0;
      const t0 = 330.0;
      final last = t0 + step * (n - 1);
      return [
        Tk('cb-b1', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop),
        Tk('cb-b2', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 200),
        for (var i = 0; i < n; i++) Tk('cb-l$i', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 140, ease: Ease.out, delay: t0 + i * step),
        _fadeUp('cb-tag', math.min(660, last + 60), 280, 6),
      ];
    },
  ),

  // 8 — Key Split --------------------------------------------------------------
  SplashDef(
    id: 'est-key-split',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Key Split',
    line: 'A key outline draws on, then parts into two matching halves that slide apart, and the name settles between them below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Halfkey', 'tagline': 'Split the rent, share the keys', 'mark': 'key', 'bg': '#1d1b3a', 'ink': '#f4f0ff', 'accent': '#ffb86b', 'homeBg': '#f8f7fd', 'homeInk': '#1d1b3a'},
    build: (c) {
      Widget half(String g, String p, String d) =>
          _layer(Part(g, child: Part.builder(p, builder: (_, v) => _svg(200, 80, [SvgShape.path(d, stroke: c.accent, width: 6)], draw: v.draw))));
      final art = SizedBox(
        width: 200,
        height: 80,
        child: Stack(clipBehavior: Clip.none, children: [
          half('ks-gl', 'ks-l', 'M96 40H58M58 40a22 22 0 1 0 0 .01'),
          half('ks-gr', 'ks-r', 'M104 40H180M156 40v16M172 40v12'),
        ]),
      );
      return _col(c, art, pre: 'ks', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('ks-l', 0, 320),
      _draw('ks-r', 220, 300, Ease.out),
      Tk('ks-gl', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: -30))], dur: 360, ease: Ease.out, delay: 500),
      Tk('ks-gr', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 30))], dur: 360, ease: Ease.out, delay: 500),
      ..._nameIn('ks', 460),
    ],
  ),

  // 9 — Warm Bloom -------------------------------------------------------------
  SplashDef(
    id: 'est-warm-bloom',
    cat: 'realestate',
    sub: 'roommates',
    name: 'Warm Bloom',
    line: 'Three warm, blurred circles drift together and come into focus, and the logo draws on over them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hearthmate', 'tagline': 'Warm rooms, good company', 'mark': 'house', 'bg': '#fff1e8', 'ink': '#3a1f14', 'accent': '#ff7a45', 'homeBg': '#fff9f5', 'homeInk': '#3a1f14'},
    build: (c) {
      Widget dot(String cls, double x, double y, double r) =>
          Positioned(left: x - r, top: y - r, child: Part(cls, child: _box(r * 2, r * 2, c.accent, BorderRadius.circular(r))));
      return _col(
        c,
        SizedBox(
          width: 170,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            dot('wb-1', 62, 62, 46),
            dot('wb-2', 108, 62, 46),
            dot('wb-3', 85, 100, 46),
            Positioned(left: 51, top: 43, child: _wbMark(c, 68)),
          ]),
        ),
        pre: 'wb',
        size: 48,
        gap: 28,
      );
    },
    intro: (c) {
      Tk bloom(String part, double dx, double dy, double o, int d) =>
          Tk(part, [Kf(o: 0, t: Tf(x: dx, y: dy, s: 1.12), blur: 12), Kf(o: o, t: const Tf(x: 0, y: 0, s: 1), blur: 0)], dur: 560, ease: Ease.out, delay: d);
      // `.wb-mark path`: only the mark's <path> elements draw on, in turn.
      final k = c.a.mark;
      final paths = Mark.isImageLogo(k) ? const <int>[] : [for (final (i, s) in Mark.shapes(k, c.ink).indexed) if (_isPathEl(s)) i];
      return [
        bloom('wb-1', -26, -14, .45, 0),
        bloom('wb-2', 26, -14, .6, 60),
        bloom('wb-3', 0, 26, .8, 120),
        for (var j = 0; j < paths.length; j++) _draw('wb-mark${paths[j]}', 360 + j * 80, 340, Ease.out),
        ..._nameIn('wb', 480),
      ];
    },
  ),

  // 10 — City Tag --------------------------------------------------------------
  SplashDef(
    id: 'est-city-tag',
    cat: 'realestate',
    sub: 'roommates',
    name: 'City Tag',
    line: 'A label with the city on it slides in from the side and stops just above the name, swinging straight as it lands.',
    uses: const ['brand', 'tagline', 'city', 'colours'],
    args: const {'brand': 'Roomtown', 'tagline': 'Rooms to rent near you', 'mark': 'pin', 'bg': '#1e2a44', 'ink': '#f6f1e7', 'accent': '#ffb547', 'city': 'Leeds', 'homeBg': '#f7f6f2', 'homeInk': '#1e2a44'},
    build: (c) {
      final art = Part(
        'ct-label',
        origin: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _box(12, 12, c.bg, BorderRadius.circular(6)),
            const SizedBox(width: 12),
            Line((c.a['city'] as String?) ?? '', SplashFonts.grotesk(size: 22, weight: FontWeight.w700, color: c.bg, height: 1)),
          ]),
        ),
      );
      return _col(c, art, pre: 'ct', size: 50, gap: 22);
    },
    intro: (c) => [
      Tk('ct-label', const [Kf(o: 0, t: Tf(x: 140, rot: -6)), Kf(o: 1, t: Tf(x: 0, rot: 0))], spring: Spring.soft),
      ..._nameIn('ct', 400),
    ],
  ),
];

/// Warm Bloom's mark (`.wb-mark`): each piece of `Mark.shapes` its own part
/// `wb-mark` + its index so its `<path>` elements draw on one by one (the circles and
/// other pieces stay as they are, as in the HTML); a monogram's letter is
/// static, an image logo is shown whole.
Widget _wbMark(SplashCtx c, double size) {
  final k = c.a.mark;
  if (Mark.isImageLogo(k)) return c.mark(size: size, color: c.ink);
  final sh = Mark.shapes(k, c.ink);
  return SizedBox.square(
    dimension: size,
    child: Stack(clipBehavior: Clip.none, children: [
      for (var i = 0; i < sh.length; i++) Positioned.fill(child: Part.builder('wb-mark$i', builder: (_, v) => SvgPaint(shapes: [sh[i]], draw: _isPathEl(sh[i]) ? v.draw : 1))),
      if (Mark.isMonogram(k)) Positioned.fill(child: c.mark(size: size, color: c.ink, paths: false)),
    ]),
  );
}
