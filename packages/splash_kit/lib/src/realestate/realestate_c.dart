// Real estate splashes C (variants/est-c.js) — agents & selling, new homes,
// property management.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Real estate is calm and plain (a home is a big decision): 600–850 ms intros,
// no shake, no flash, no loops; gauges and bars stay abstract (no figures),
// and the only value shown is the app's own `sale`.

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the est-c.js helpers) --------------------------------------

/// est-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// est-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// est-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// est-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d, dy)`: the name blurs in rising [dy], the tagline rises
/// 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d, [double dy = 8]) => [_blurIn('$pre-word', d, 380, dy), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// One SVG element of a [w] × [h] viewBox as its own drawn part (read for its
/// draw-on), stacked over its siblings.
Widget _drawn(String part, double w, double h, SvgShape shape) => Positioned.fill(
      child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: v.draw, shapes: [shape])),
    );

final List<SplashDef> realestateC = [
  // ===================== AGENTS & SELLING ======================================

  // 1 — Spotlight ---------------------------------------------------------------
  SplashDef(
    id: 'est-spotlight',
    cat: 'realestate',
    sub: 'agents',
    name: 'Spotlight',
    line: 'A soft circle of light opens on the logo, then widens over the name below it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brightlist', 'tagline': 'Your home, shown at its best', 'mark': 'house', 'bg': '#14181f', 'ink': '#f4f1ea', 'accent': '#f2c14e', 'homeBg': '#f7f5f0', 'homeInk': '#14181f'},
    build: (c) {
      final art = Part('sl-art', child: SizedBox.square(dimension: 96, child: Center(child: c.mark(size: 84, color: c.accent))));
      return Stack(children: [
        // left / top 50 % less the 180 px margin: (195 − 180, 422 − 180).
        Positioned(
          left: 15,
          top: 242,
          width: 360,
          height: 360,
          child: Part('sl-glow',
              child: RadialGlow.circleAt(colors: [cmix(c.accent, .14, transparent), transparent], stops: const [0, .68], premul: true)),
        ),
        Positioned.fill(child: Part('sl-lit', child: _col(c, art, pre: 'sl'))),
      ]);
    },
    intro: (c) => [
      // The column is ~200 px tall around the screen centre (422): the mark's
      // centre sits near 370. The light opens there, then widens to all of it.
      Tk('sl-glow', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 640, ease: Ease.out),
      Tk('sl-lit', const [
        Kf(clip: ClipCircle(Len(0), cy: Len(370)), off: 0, ease: Ease.out),
        Kf(clip: ClipCircle(Len(70), cy: Len(370)), off: .4, ease: Ease.inOut),
        Kf(clip: ClipCircle(Len(300), cy: Len(422)), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 20),
      Tk('sl-art', const [Kf(t: Tf(s: .92)), Kf(t: Tf(s: 1))], dur: 520, ease: Ease.out, delay: 20),
      ..._nameIn('sl', 440),
    ],
  ),

  // 2 — Compare bars ------------------------------------------------------------
  SplashDef(
    id: 'est-compare-bars',
    cat: 'realestate',
    sub: 'agents',
    name: 'Compare Bars',
    line: 'Three plain bars rise side by side and the middle one lights up in the accent colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Valuewell', 'tagline': 'Know what your home is worth', 'mark': 'pin', 'bg': '#f4f6f2', 'ink': '#18261f', 'accent': '#2e9e6b', 'homeBg': '#ffffff', 'homeInk': '#18261f'},
    build: (c) {
      const radius = BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8), bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3));
      // The flex row sits at left 10, bottom 6 of the 136 × 104 box (bar
      // bottoms at y 98), bars 32 wide, 14 apart: x 10, 56, 102.
      Widget bar(String cls, double x, double h, bool lit) => Positioned(
            left: x,
            top: 98 - h,
            child: Part(cls,
                child: SizedBox(
                  width: 32,
                  height: h,
                  child: Stack(children: [
                    Positioned.fill(child: _box(32, h, cmix(c.ink, .16, c.bg), radius)),
                    if (lit) Positioned.fill(child: Part('cb-lit', child: _box(32, h, c.accent, radius))),
                  ]),
                )),
          );
      final art = SizedBox(
        width: 136,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          bar('cb-1', 10, 58, false),
          bar('cb-2', 56, 94, true),
          bar('cb-3', 102, 74, false),
          _drawn('cb-base', 136, 104, SvgShape.path('M2 101H134', stroke: c.ink, opacity: .4, width: 3)),
        ]),
      );
      return _col(c, art, pre: 'cb', font: 'sans', size: 46);
    },
    intro: (c) {
      Tk rise(String part, num d) => Tk(part, const [
            Kf(clip: ClipInset(Len.pct(1), Len(0), Len(0), Len(0), radii: [8, 8, 3, 3])),
            Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radii: [8, 8, 3, 3])),
          ], dur: 420, ease: Ease.out, delay: d);
      return [
        _draw('cb-base', 0, 340, Ease.out),
        rise('cb-1', 60),
        rise('cb-2', 130),
        rise('cb-3', 200),
        Tk('cb-lit', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out, delay: 440),
        ..._nameIn('cb', 460),
      ];
    },
  ),

  // ===================== NEW HOMES =============================================

  // 3 — Blueprint grid ----------------------------------------------------------
  SplashDef(
    id: 'est-blueprint-grid',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Blueprint Grid',
    line: 'Faint grid lines draw across a blueprint, then the house logo draws over them in one line.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gridhome', 'tagline': 'New homes, planned with care', 'mark': 'house', 'bg': '#163d66', 'ink': '#eef5ff', 'accent': '#8cc8ff', 'homeBg': '#f3f7fc', 'homeInk': '#163d66'},
    build: (c) {
      final lines = [
        for (final p in const [0, 44, 88, 132, 176]) ...['M$p 0V176', 'M0 ${p}H176'],
      ];
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < lines.length; i++) _drawn('bg-line$i', 176, 176, SvgShape.path(lines[i], stroke: c.ink, opacity: .22, width: 1.5)),
          Positioned(left: 28, top: 24, child: c.markPieces('bg-m', size: 120, color: c.accent)),
        ]),
      );
      return _col(c, art, pre: 'bg', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) {
      // `.bg-mark path, circle, rect`: every shape of the mark in DOM order,
      // each drawn 90 ms after the one before (its index counts them all).
      // Filled shapes and a monogram's letter have no stroke to draw: they
      // stay as they are, as in the HTML.
      final k = c.a.mark;
      final shapes = Mark.isImageLogo(k) ? const <SvgShape>[] : Mark.shapes(k, const Color(0xFF000000));
      return [
        for (var i = 0; i < 10; i++) _draw('bg-line$i', i * 28, 300, Ease.out),
        if (Mark.isImageLogo(k)) _draw('bg-m0', 300, 420),
        for (var i = 0; i < shapes.length; i++)
          if (Mark.drawsOn(shapes[i])) _draw('bg-m$i', 300 + i * 90, 420),
        ..._nameIn('bg', 470),
      ];
    },
  ),

  // 4 — Crane lift --------------------------------------------------------------
  SplashDef(
    id: 'est-crane-lift',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Crane Lift',
    line: 'Two blocks and a roof are lowered in on thin cables, one by one, and stack into a small house.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Cranefield', 'tagline': 'Homes going up near you', 'mark': 'house', 'bg': '#f6f1e7', 'ink': '#2a241c', 'accent': '#e0892b', 'homeBg': '#fffcf6', 'homeInk': '#2a241c'},
    build: (c) {
      Widget block(String cls, double x, double y, double w, double h, Color fill, {bool roof = false}) => Positioned(
            left: x,
            top: y,
            child: Part(cls,
                child: SizedBox(
                  width: w,
                  height: h,
                  child: Stack(clipBehavior: Clip.none, children: [
                    // The cable: centred, its bottom on the block's top, 150 tall.
                    Positioned(left: w / 2 - 1, top: -150, child: Part('$cls-cable', child: _box(2, 150, cmix(c.ink, .4, c.bg), BorderRadius.zero))),
                    Positioned.fill(
                      child: roof
                          ? ShapeClip(ClipPoly.pct(const [(.5, 0), (1, 1), (0, 1)]), child: ColoredBox(color: fill))
                          : _box(w, h, fill, BorderRadius.circular(6)),
                    ),
                  ]),
                )),
          );
      final art = SizedBox(
        width: 96,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          block('cl-1', 0, 64, 46, 46, c.ink),
          block('cl-2', 50, 64, 46, 46, c.ink),
          block('cl-3', 0, 10, 96, 50, c.accent, roof: true),
        ]),
      );
      return _col(c, art, pre: 'cl', size: 48);
    },
    intro: (c) {
      List<Tk> lower(String part, num d) => [
            Tk(part, const [Kf(t: Tf(y: -84)), Kf(t: Tf(y: 0))], dur: 420, ease: Ease.out, delay: d),
            Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: d),
            // The cable shows while it carries the block, then lets go (one track).
            Tk('$part-cable', const [Kf(o: 1, off: 0), Kf(o: 1, off: .7, ease: Ease.exit), Kf(o: 0, off: 1)], dur: 600, ease: Ease.linear, delay: d),
          ];
      return [
        ...lower('cl-1', 0),
        ...lower('cl-2', 130),
        ...lower('cl-3', 260),
        ..._nameIn('cl', 480),
      ];
    },
  ),

  // 5 — Floor stack -------------------------------------------------------------
  SplashDef(
    id: 'est-floor-stack',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Floor Stack',
    line: 'Floor slabs build upward one at a time, a roof line tops them, and the name settles above.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Storeyline', 'tagline': 'Apartments, floor by floor', 'mark': 'arch', 'bg': '#1d2430', 'ink': '#f3f0e8', 'accent': '#e9b872', 'homeBg': '#f6f4ef', 'homeInk': '#1d2430'},
    build: (c) {
      final slab = cmix(c.ink, .78, c.bg);
      // flex-direction: column-reverse — the first floor at the bottom, the
      // roof (last in the DOM) on top, 7 px apart.
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('fs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 12),
          Part('fs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 30),
          Part('fs-roof', child: _box(148, 8, c.accent, BorderRadius.circular(4))),
          for (var i = 3; i >= 0; i--) ...[
            const SizedBox(height: 7),
            Part('fs-f$i', child: _box(128, 14, slab, BorderRadius.circular(4))),
          ],
        ]),
      );
    },
    intro: (c) {
      Tk slab(String part, num d) => Tk(part, const [
            Kf(clip: ClipInset(Len(0), Len.pct(.5), Len(0), Len.pct(.5), radius: 4), t: Tf(y: 6)),
            Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 4), t: Tf()),
          ], dur: 340, ease: Ease.out, delay: d);
      return [
        for (var i = 0; i < 4; i++) slab('fs-f$i', i * 75),
        slab('fs-roof', 300),
        // The name comes down onto the stack and stops.
        ..._nameIn('fs', 460, -10),
      ];
    },
  ),

  // 6 — Ribbon cut --------------------------------------------------------------
  SplashDef(
    id: 'est-ribbon-cut',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Ribbon Cut',
    line: 'A ribbon stretches across the name and parts down the middle, both ends dropping away to reveal it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ribbonway', 'tagline': 'Show homes now open', 'mark': 'arch', 'bg': '#fbf6ef', 'ink': '#2b1f1a', 'accent': '#c8423a', 'homeBg': '#ffffff', 'homeInk': '#2b1f1a'},
    build: (c) {
      final hi = cmix(c.accent, .7, const Color(0xFFFFFFFF)), lo = cmix(c.accent, .7, const Color(0xFF000000));
      // A half: 150 × 44 of accent; `box-shadow: inset 0 5px 0 hi, inset 0
      // -5px 0 lo` (no blur) = a 5 px band of each at the top and bottom.
      Widget half(String cls, Alignment origin) => Part(cls,
          origin: origin,
          child: SizedBox(
            width: 150,
            height: 44,
            child: ColoredBox(
              color: c.accent,
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                SizedBox(width: 150, height: 5, child: ColoredBox(color: hi)),
                SizedBox(width: 150, height: 5, child: ColoredBox(color: lo)),
              ]),
            ),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('rc-mark', child: c.mark(size: 60, color: c.ink)),
          const SizedBox(height: 30),
          // The 300 × 44 ribbon centred on the name's box (left / top 50 %,
          // margins −150 / −22), drawn over it.
          Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            Part('rc-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
            SizedBox(
              width: 300,
              height: 44,
              child: Row(children: [half('rc-l', Alignment.centerLeft), half('rc-r', Alignment.centerRight)]),
            ),
          ]),
          const SizedBox(height: 12),
          Part('rc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      Tk sweep(String part, num d) => Tk(part, const [
            Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))),
            Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
          ], dur: 240, ease: Ease.out, delay: d);
      List<Tk> part(String p, double x, double r) => [
            Tk(p, [const Kf(t: Tf()), Kf(t: Tf(x: x, rot: r))], dur: 420, ease: Ease.out, delay: 420),
            Tk(p, const [Kf(o: 1), Kf(o: 0)], dur: 360, ease: Ease.out, delay: 440),
          ];
      return [
        _fadeUp('rc-mark', 0, 340, 8),
        sweep('rc-l', 0),
        sweep('rc-r', 200),
        ...part('rc-l', -26, 18),
        ...part('rc-r', 26, -18),
        Tk('rc-word', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 430),
        _fadeUp('rc-tag', 540, 300, 6),
      ];
    },
  ),

  // 7 — Wire solid --------------------------------------------------------------
  SplashDef(
    id: 'est-wire-solid',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Wire Solid',
    line: 'A building drawn in thin lines fills with colour from the ground up, windows and all.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Solidframe', 'tagline': 'Built new, built right', 'mark': 'house', 'bg': '#eef1f4', 'ink': '#1b2633', 'accent': '#4a7bd0', 'homeBg': '#ffffff', 'homeInk': '#1b2633'},
    build: (c) {
      const outline = 'M18 168V30H78V70H132V168Z';
      const wins = <(double, double, double, double)>[
        (30, 46, 14, 16), (54, 46, 14, 16), (30, 74, 14, 16), (54, 74, 14, 16), //
        (30, 102, 14, 16), (54, 102, 14, 16), (30, 130, 14, 16), (54, 130, 14, 16),
        (92, 86, 12, 14), (110, 86, 12, 14), (92, 114, 12, 14), (110, 114, 12, 14), (97, 142, 20, 26),
      ];
      const vb = Rect.fromLTWH(0, 0, 150, 176);
      final art = SizedBox(
        width: 150,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ws-fill',
                child: SvgPaint(viewBox: vb, width: 150, height: 176, shapes: [
                  SvgShape.path(outline, fill: c.accent),
                  for (final (x, y, w, h) in wins) SvgShape.rect(x, y, w, h, rx: 2, fill: c.bg),
                ])),
          ),
          _drawn('ws-out', 150, 176, SvgShape.path(outline, stroke: c.ink, width: 4)),
          _drawn('ws-ground', 150, 176, SvgShape.path('M4 168H146', stroke: c.ink, width: 4)),
          for (var i = 0; i < wins.length; i++) _drawn('ws-win$i', 150, 176, SvgShape.rect(wins[i].$1, wins[i].$2, wins[i].$3, wins[i].$4, rx: 2, stroke: c.ink, width: 2.5)),
        ]),
      );
      return _col(c, art, pre: 'ws', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('ws-ground', 0, 300, Ease.out),
      _draw('ws-out', 40, 420),
      for (var i = 0; i < 13; i++) _draw('ws-win$i', 140 + i * 14, 260, Ease.out),
      // The colour rises from the ground line to the roof.
      Tk('ws-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.full)], dur: 440, ease: Ease.inOut, delay: 360),
      ..._nameIn('ws', 480),
    ],
  ),

  // 8 — Plot pins ---------------------------------------------------------------
  SplashDef(
    id: 'est-plot-pins',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Plot Pins',
    line: 'A grid of building plots pops in, one plot lights up, and the release note appears beneath it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Plotpick', 'tagline': 'Choose your plot, then your home', 'mark': 'pin', 'bg': '#f2f4ec', 'ink': '#1f2a1c', 'accent': '#5b9a3c', 'sale': 'New phase open', 'homeBg': '#ffffff', 'homeInk': '#1f2a1c'},
    build: (c) {
      Widget tile(int i) => Part('pp-t$i',
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: cmix(c.ink, .07, c.bg),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: cmix(c.ink, .22, c.bg), width: 2),
            ),
            child: i != 5
                ? null
                : Stack(clipBehavior: Clip.none, children: [
                    // inset: −2px over the 2 px border: the tile's whole box.
                    Positioned(
                      left: -2,
                      top: -2,
                      right: -2,
                      bottom: -2,
                      child: Part('pp-lit',
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(8)),
                            child: Center(child: _box(10, 10, c.bg, BorderRadius.circular(5))),
                          )),
                    ),
                  ]),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var r = 0; r < 3; r++) ...[
            if (r > 0) const SizedBox(height: 8),
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var col = 0; col < 3; col++) ...[if (col > 0) const SizedBox(width: 8), tile(r * 3 + col)],
            ]),
          ],
          const SizedBox(height: 16),
          Part('pp-sale',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: cmix(c.ink, .3, c.bg), width: 1.5),
                ),
                child: Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1.2, color: c.ink)),
              )),
          const SizedBox(height: 24),
          Part('pp-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
          const SizedBox(height: 12),
          Part('pp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 9; i++) ...() {
        final d = ((i % 3) + i ~/ 3) * 40;
        return [
          Tk('pp-t$i', const [Kf(t: Tf(s: .9)), Kf(t: Tf(s: 1))], spring: Spring.soft, delay: d),
          Tk('pp-t$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: d),
        ];
      }(),
      Tk('pp-lit', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 360),
      _fadeUp('pp-sale', 420, 300, 6),
      ..._nameIn('pp', 480),
    ],
  ),

  // 9 — Sunrise roof ------------------------------------------------------------
  SplashDef(
    id: 'est-sunrise-roof',
    cat: 'realestate',
    sub: 'newbuild',
    name: 'Sunrise Roof',
    line: 'A roofline draws on, a warm sun rises slowly behind it, then the name and tagline fade in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Dawnroof', 'tagline': 'First light in your new home', 'mark': 'house', 'bg': '#fdf1e4', 'ink': '#3a2418', 'accent': '#f08a4b', 'homeBg': '#fffaf4', 'homeInk': '#3a2418'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          // clip-path: inset(0 0 8px 0) — the sun hides under the horizon.
          Positioned(
            left: 0,
            top: 0,
            width: 200,
            height: 124,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 64, top: 12, child: Part('sr-sun', child: _box(72, 72, c.accent, BorderRadius.circular(36)))),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part('sr-cover',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 132), width: 200, height: 132, shapes: [SvgShape.path('M16 124 100 50 184 124Z', fill: c.bg)])),
          ),
          _drawn('sr-roof', 200, 132, SvgShape.path('M16 124 100 50 184 124', stroke: c.ink, width: 6)),
          _drawn('sr-chim', 200, 132, SvgShape.path('M138 90V66h16v42', stroke: c.ink, width: 6)),
          _drawn('sr-line', 200, 132, SvgShape.path('M0 124H200', stroke: c.ink, opacity: .3, width: 3)),
        ]),
      );
      return _col(c, art, pre: 'sr', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('sr-line', 0, 360, Ease.out),
      _fadeIn('sr-cover', 0, 200),
      _draw('sr-roof', 60, 420),
      _draw('sr-chim', 300, 260, Ease.out),
      // The sun climbs from under the horizon (clipped) to behind the peak.
      Tk('sr-sun', const [Kf(t: Tf(y: 116)), Kf(t: Tf(y: 0))], dur: 620, ease: Ease.out, delay: 160),
      Tk('sr-sun', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 160),
      _blurIn('sr-word', 460, 380),
      _fadeIn('sr-tag', 600, 300),
    ],
  ),

  // ===================== PROPERTY MANAGEMENT ====================================

  // 10 — Ledger check -----------------------------------------------------------
  SplashDef(
    id: 'est-ledger-check',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Ledger Check',
    line: 'Three ledger rows draw in one under another and a tick strokes on at the end of each.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tallyhouse', 'tagline': 'Rent, repairs and leases in order', 'mark': 'check', 'bg': '#f3f5f9', 'ink': '#172433', 'accent': '#2f9d74', 'homeBg': '#ffffff', 'homeInk': '#172433'},
    build: (c) {
      const rows = <(int, int)>[(18, 104), (62, 84), (106, 116)];
      final art = SizedBox(
        width: 200,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < rows.length; i++) ...[
            _drawn('lc-label$i', 200, 136, SvgShape.path('M14 ${rows[i].$1}H${rows[i].$2}', stroke: c.ink, opacity: .55, width: 8)),
            _drawn('lc-rule$i', 200, 136, SvgShape.path('M14 ${rows[i].$1 + 18}H186', stroke: c.ink, opacity: .18, width: 2)),
            _drawn('lc-tick$i', 200, 136, SvgShape.path('M158 ${rows[i].$1 - 1}l7 7 15-15', stroke: c.accent, width: 5)),
          ],
        ]),
      );
      return _col(c, art, pre: 'lc', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _draw('lc-label$i', i * 110, 300, Ease.out),
      for (var i = 0; i < 3; i++) _draw('lc-rule$i', 40 + i * 110, 360),
      for (var i = 0; i < 3; i++) _draw('lc-tick$i', 300 + i * 110, 240, Ease.out),
      ..._nameIn('lc', 480),
    ],
  ),
];
