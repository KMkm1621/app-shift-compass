// Home services splashes D (variants/hsv-d.js) — laundry and lawn & garden.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Home services is calm and trustworthy: objects and soft shapes only, no
// people, no prices or claims, no bounce beyond a light settle, no loops.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the hsv-d.js helpers) -------------------------------------

/// hsv-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hsv-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// hsv-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// hsv-d.js `blurIn` (default 360 ms, dy 8, blur 6 px).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `{opacity: 0, transform: scale(s)} → {opacity: 1, transform: scale(1)}`.
Tk _scaleUp(String part, double from, int dur, num delay) =>
    Tk(part, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf(s: 1))], dur: dur, ease: Ease.out, delay: delay);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A colour at a stroke / fill opacity.
Color _op(Color c, double o) => c.withValues(alpha: c.a * o);

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// `leafSvg`: a small leaf (pointed both ends) in a 30 × 30 box, with a vein
/// in the background colour.
Widget _leaf(SplashCtx c, Color fill) => SvgPaint(
      viewBox: const Rect.fromLTWH(0, 0, 30, 30),
      width: 30,
      height: 30,
      shapes: [
        SvgShape.path('M3 27C3 12 12 3 27 3c0 15-9 24-24 24z', fill: fill),
        SvgShape.path('M5 25 20 10', stroke: _op(c.bg, .45), width: 1.6),
      ],
    );

/// Water Line's wave: six crests over 360 px, filled down to 170.
final String _wave = 'M0 12${List.filled(6, ' q15 -9 30 0 t30 0').join()}V170H0Z';

double _rad(double deg) => deg * math.pi / 180;

final List<SplashDef> homeservicesD = [
  // ===================== LAUNDRY ==============================================

  // 1 — Fold Reveal ------------------------------------------------------------
  SplashDef(
    id: 'hsv-fold-reveal',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Fold Reveal',
    line: 'A folded square of cloth opens out in two steps, sideways then down, and the logo sits on the open cloth.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Creasefree',
      'tagline': 'Washed, pressed and folded',
      'mark': 'monogram',
      'bg': '#eef3fb',
      'ink': '#14254a',
      'accent': '#4a74e0',
      'homeBg': '#f7f9fd',
      'homeInk': '#14254a',
      'categories': ['Wash & fold', 'Ironing', 'Dry clean', 'Bedding'],
      'sale': 'Back tomorrow',
    },
    build: (c) {
      // Each piece hides its back (`backface-visibility: hidden`).
      Widget piece(String part, double x, double y, double w, double h, BorderRadius r, Alignment origin) => Positioned(
            left: x,
            top: y,
            child: Part.builder(part, origin: origin, builder: (_, v) => Backface(t: v.t, child: _box(w, h, c.accent, r))),
          );
      const r20 = Radius.circular(20);
      final art = SizedBox(
        width: 150,
        height: 150,
        // `perspective: 640px` on the art (origin its centre).
        child: Perspective(
          depth: 640,
          child: Stack(clipBehavior: Clip.none, children: [
            piece('fr-q', 0, 0, 75, 75, const BorderRadius.only(topLeft: r20), Alignment.bottomRight),
            piece('fr-r', 75, 0, 75, 75, const BorderRadius.only(topRight: r20), Alignment.centerLeft),
            piece('fr-b', 0, 75, 150, 75, const BorderRadius.only(bottomLeft: r20, bottomRight: r20), Alignment.topCenter),
            Positioned.fill(
              child: Part('fr-crease',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 150), shapes: [
                    SvgShape.path('M75 10V140M10 75H140', stroke: _op(c.bg, .28), width: 2),
                  ])),
            ),
            Positioned(left: 39, top: 39, child: Part('fr-mark', child: c.mark(size: 72, color: c.bg))),
          ]),
        ),
      );
      return _col(c, art, pre: 'fr', size: 46);
    },
    intro: (c) => [
      _scaleUp('fr-q', .92, 240, 0),
      // Step one: the right half unfolds sideways; step two: the bottom half unfolds down.
      Tk('fr-r', const [Kf(t: Tf(rotY: -180)), Kf(t: Tf(rotY: 0))], dur: 300, ease: Ease.out, delay: 160),
      Tk('fr-b', const [Kf(t: Tf(rotX: 180)), Kf(t: Tf(rotX: 0))], dur: 320, ease: Ease.out, delay: 400),
      _fadeIn('fr-crease', 620, 260),
      _scaleUp('fr-mark', .92, 300, 560),
      ..._nameIn('fr', 520),
    ],
  ),

  // 2 — Hanger Draw ------------------------------------------------------------
  SplashDef(
    id: 'hsv-hanger-draw',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Hanger Draw',
    line: 'A clothes hanger draws itself in one line, its hook curling round the logo at the top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Hangtidy',
      'tagline': 'Your shirts, back on the rail',
      'mark': 'spark',
      'bg': '#162036',
      'ink': '#eef2fb',
      'accent': '#7fb0ff',
      'homeBg': '#f5f7fc',
      'homeInk': '#162036',
      'categories': ['Shirts', 'Dry clean', 'Wash & fold', 'Ironing'],
      'sale': 'Pickup at 8:00',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 164);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 200,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('hg-body', SvgShape.path('M100 96 26 140Q16 147 28 150H172Q184 147 174 140Z', stroke: c.ink, width: 6)),
          drawn('hg-hook', SvgShape.path('M100 96V70A28 28 0 1 1 128 42', stroke: c.accent, width: 6)),
          Positioned(left: 82, top: 24, child: Part('hg-mark', child: c.mark(size: 36, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'hg', size: 46, gap: 24);
    },
    intro: (c) => [
      _draw('hg-body', 0, 440),
      _draw('hg-hook', 320, 340, Ease.out),
      _scaleUp('hg-mark', .9, 300, 560),
      ..._nameIn('hg', 520),
    ],
  ),

  // 3 — Water Line -------------------------------------------------------------
  SplashDef(
    id: 'hsv-water-line',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Water Line',
    line: 'Inside a round washer window a wavy water line rises past the logo, then settles just over half way.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Rinsery',
      'tagline': 'Fresh laundry, door to door',
      'mark': 'check',
      'bg': '#f1f6ff',
      'ink': '#112148',
      'accent': '#8db8ff',
      'homeBg': '#f8fbff',
      'homeInk': '#112148',
      'categories': ['Wash & fold', 'Bedding', 'Delicates', 'Ironing'],
      'sale': 'Back in 24 h',
    },
    build: (c) {
      Widget wave(String part, double op, double dy) => Positioned(
            left: 0,
            top: dy,
            child: Part(part,
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 360, 170),
                  width: 360,
                  height: 170,
                  shapes: [SvgShape.path(_wave, fill: _op(c.accent, op))],
                )),
          );
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('wl-ring',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 140), draw: v.draw, shapes: [
                      SvgShape.circle(70, 70, 66, stroke: _op(c.ink, .32), width: 5, start: -90),
                    ])),
          ),
          // `clip-path: circle(50%)` on the 116 px window.
          Positioned(
            left: 12,
            top: 12,
            child: ShapeClip(
              const ClipCircle(Len.pct(.5)),
              child: SizedBox(
                width: 116,
                height: 116,
                child: Stack(clipBehavior: Clip.none, children: [wave('wl-back', .45, 0), wave('wl-front', 1, 6)]),
              ),
            ),
          ),
          Positioned(left: 38, top: 38, child: Part('wl-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'wl', size: 48);
    },
    intro: (c) {
      // One transform track per wave: it drifts left at an even pace while it
      // rises past its rest, then settles back a few pixels.
      List<Kf> rise(double x0, double y0, double x1, double y1, double x2, double y2) => [
            Kf(t: Tf(x: x0, y: y0), off: 0, ease: Ease.out),
            Kf(t: Tf(x: x1, y: y1), off: .7, ease: Ease.out),
            Kf(t: Tf(x: x2, y: y2), off: 1),
          ];
      return [
        _draw('wl-ring', 0, 420, Ease.out),
        Tk('wl-back', rise(-10, 124, -46, 46, -58, 52), dur: 760, ease: Ease.linear, delay: 60),
        Tk('wl-front', rise(0, 124, -40, 48, -50, 54), dur: 760, ease: Ease.linear, delay: 120),
        _fadeIn('wl-back', 60, 160),
        _fadeIn('wl-front', 60, 160),
        _scaleUp('wl-mark', .92, 320, 280),
        ..._nameIn('wl', 520),
      ];
    },
  ),

  // 4 — Fresh Haze -------------------------------------------------------------
  SplashDef(
    id: 'hsv-fresh-haze',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Fresh Haze',
    line: 'A soft white haze lifts up and away from the name as it comes into focus, like steam off warm laundry.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Airlinen',
      'tagline': 'Clean sheets, every week',
      'mark': 'cloud',
      'bg': '#26324f',
      'ink': '#f2f5ff',
      'accent': '#a9c4ff',
      'homeBg': '#f6f8ff',
      'homeInk': '#26324f',
      'categories': ['Bedding', 'Towels', 'Wash & fold', 'Curtains'],
      'sale': 'Tomorrow · 9:00',
    },
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('fh-mark', child: c.mark(size: 60, color: c.accent)),
        const SizedBox(height: 26),
        // A grid as big as the name; the 300 × 120 haze is centred on it, on top.
        Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          Part('fh-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const Positioned.fill(
            child: OverflowBox(
              minWidth: 300,
              maxWidth: 300,
              minHeight: 120,
              maxHeight: 120,
              child: Part('fh-haze',
                  child: RadialGlow(colors: [Color(0x9EFFFFFF), Color(0x38FFFFFF), Color(0x00FFFFFF)], stops: [0, .55, 1])),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Part('fh-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      // One opacity track (in, hold, out) and one transform track (it lifts).
      Tk('fh-haze', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .24),
        Kf(o: 1, off: .4, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 780, ease: Ease.linear),
      Tk('fh-haze', const [Kf(t: Tf(y: 6, s: .96)), Kf(t: Tf(y: -54, s: 1.12))], dur: 780, ease: Ease.out, delay: 120),
      _fadeUp('fh-mark', 80, 340, 8),
      Tk('fh-word', const [Kf(o: 0, blur: 6), Kf(o: 1, blur: 0)], dur: 460, ease: Ease.out, delay: 220),
      _fadeUp('fh-tag', 560, 300, 6),
    ],
  ),

  // 5 — Ready Check ------------------------------------------------------------
  SplashDef(
    id: 'hsv-ready-check',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Ready Check',
    line: 'Three small ticks draw one under another, slide together and become one round check above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Donefold',
      'tagline': 'Laundry, ready when you are',
      'mark': 'check',
      'bg': '#ffffff',
      'ink': '#0f1d3d',
      'accent': '#2f62e8',
      'homeBg': '#f5f8ff',
      'homeInk': '#0f1d3d',
      'categories': ['Wash & fold', 'Dry clean', 'Shoes', 'Ironing'],
      'sale': 'Ready at 5 pm',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 120);
      Widget tick(int i, double dy) => Positioned(
            left: 45,
            top: 49 + dy,
            child: Part('rc-t$i',
                child: Part.builder('rc-tp$i',
                    builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 30, 22), width: 30, height: 22, draw: v.draw, shapes: [
                          SvgShape.path('M5 11l6 6L25 4', stroke: _op(c.ink, .55), width: 4),
                        ]))),
          );
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          tick(0, -36),
          tick(1, 0),
          tick(2, 36),
          drawn('rc-ring', SvgShape.circle(60, 60, 50, stroke: c.accent, width: 6, start: -90)),
          drawn('rc-check', SvgShape.path('M38 61l15 15 30-32', stroke: c.accent, width: 8)),
        ]),
      );
      return _col(c, art, pre: 'rc', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) {
      const dys = [-36.0, 0.0, 36.0];
      return [
        for (var i = 0; i < 3; i++) _draw('rc-tp$i', i * 80, 220, Ease.out),
        // They slide together onto the middle one …
        for (var i = 0; i < 3; i++) Tk('rc-t$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -dys[i]))], dur: 220, ease: Ease.out, delay: 400),
        // … and fade as the one check takes their place.
        for (var i = 0; i < 3; i++) Tk('rc-t$i', const [Kf(o: 1), Kf(o: 0)], dur: 180, ease: Ease.out, delay: 540),
        _draw('rc-ring', 500, 320, Ease.out),
        _draw('rc-check', 600, 260, Ease.out),
        ..._nameIn('rc', 540),
      ];
    },
  ),

  // ===================== LAWN & GARDEN ========================================

  // 6 — Sprout Draw ------------------------------------------------------------
  SplashDef(
    id: 'hsv-sprout-draw',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Sprout Draw',
    line: 'A stem draws up out of a line of soil, two leaves unfurl off it and the logo sits at the top as the bud.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Sproutwell',
      'tagline': 'Planting and garden care',
      'mark': 'leaf',
      'bg': '#f2f5ea',
      'ink': '#1b3320',
      'accent': '#4f9a4a',
      'homeBg': '#fafbf5',
      'homeInk': '#1b3320',
      'categories': ['Planting', 'Mowing', 'Hedges', 'Clean-up'],
      'sale': 'Every other Friday',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 172);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      // `transform-box: view-box; transform-origin: ox oy` (viewBox = px here).
      Widget lf(String part, String d, double ox, double oy) => Positioned.fill(
            child: Part(part,
                origin: Alignment(ox / 160 * 2 - 1, oy / 172 * 2 - 1), child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(d, fill: c.accent)])),
          );
      final art = SizedBox(
        width: 160,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('sd-soil', SvgShape.path('M34 164H126', stroke: _op(c.ink, .35), width: 4)),
          drawn('sd-stem', SvgShape.path('M80 164C80 138 77 118 80 86', stroke: c.accent, width: 5)),
          lf('sd-l', 'M79 132C66 114 48 112 36 118 46 134 64 140 79 132Z', 79, 132),
          lf('sd-r', 'M80 116C93 98 111 96 124 101 115 118 96 124 80 116Z', 80, 116),
          Positioned(
            left: 52,
            top: 28,
            child: Part('sd-bud',
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    child: Center(child: c.mark(size: 32, color: c.bg)),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sd', size: 46, gap: 22);
    },
    intro: (c) {
      Tk unfurl(String part, double deg, num delay) =>
          Tk(part, [Kf(o: 0, t: Tf(rot: deg, s: .45)), const Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: delay);
      return [
        _draw('sd-soil', 0, 280, Ease.out),
        _draw('sd-stem', 100, 400),
        unfurl('sd-l', 40, 320),
        unfurl('sd-r', -40, 400),
        Tk('sd-bud', const [Kf(o: 0, t: Tf(y: 10, s: .9)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 460),
        ..._nameIn('sd', 540),
      ];
    },
  ),

  // 7 — Seed Grow --------------------------------------------------------------
  SplashDef(
    id: 'hsv-seed-grow',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Seed Grow',
    line: 'A small seed appears and the logo grows out of it with a light settle; three leaves pop in around it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Seedside',
      'tagline': 'Gardens that grow with you',
      'mark': 'leaf',
      'bg': '#173c2a',
      'ink': '#effbe9',
      'accent': '#9ad86a',
      'homeBg': '#f4faef',
      'homeInk': '#173c2a',
      'categories': ['Planting', 'Lawns', 'Pruning', 'Clean-up'],
      'sale': 'Sat · 10:00',
    },
    build: (c) {
      // A 30 × 30 wrapper turned by a fixed transform (origin its centre),
      // the leaf inside it the animated part.
      Widget leaf(int i, double x, double y, Matrix4 m) => Positioned(
            left: x,
            top: y,
            child: Transform(alignment: Alignment.center, transform: m, child: Part('sg-l$i', child: _leaf(c, c.accent))),
          );
      final art = SizedBox(
        width: 170,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 76,
            top: 62,
            child: Part('sg-seed', child: _box(18, 26, c.accent, const BorderRadius.all(Radius.elliptical(9, 13)))),
          ),
          Positioned(left: 41, top: 31, child: Part('sg-mark', child: c.mark(size: 88, color: c.ink))),
          leaf(0, 4, 14, Matrix4.rotationZ(_rad(-20))),
          // scaleX(-1) rotate(-20deg)
          leaf(1, 136, 14, Matrix4.diagonal3Values(-1, 1, 1)..multiply(Matrix4.rotationZ(_rad(-20)))),
          leaf(2, 70, 118, Matrix4.rotationZ(_rad(135))),
        ]),
      );
      return _col(c, art, pre: 'sg', size: 48, gap: 24);
    },
    intro: (c) => [
      // The seed: one opacity track (in, hold, out as the logo takes over).
      Tk('sg-seed', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .3),
        Kf(o: 1, off: .55, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 480, ease: Ease.linear),
      Tk('sg-seed', const [Kf(t: Tf(s: .7)), Kf(t: Tf(s: 1))], dur: 260, ease: Ease.out),
      Tk('sg-mark', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 200),
      Tk('sg-mark', const [Kf(t: Tf(s: .35)), Kf(t: Tf(s: 1))], spring: Spring.soft, delay: 200),
      for (var i = 0; i < 3; i++) Tk('sg-l$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 360 + i * 70),
      ..._nameIn('sg', 540),
    ],
  ),

  // 8 — Mow Stripes ------------------------------------------------------------
  SplashDef(
    id: 'hsv-mow-stripes',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Mow Stripes',
    line: 'Lawn stripes are mown across the screen one pass at a time, up then down, then fade into the background.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Stripelawn',
      'tagline': 'Lawns mown, edges trimmed',
      'mark': 'house',
      'bg': '#16351f',
      'ink': '#f0fbe9',
      'accent': '#8fd06a',
      'homeBg': '#f3f9ef',
      'homeInk': '#16351f',
      'categories': ['Mowing', 'Edging', 'Hedges', 'Clean-up'],
      'sale': 'Every other Friday',
    },
    build: (c) => Stack(fit: StackFit.expand, children: [
      // Six full-height bands across the stage (390 / 6 = 65 px each, every
      // band .5 px wider so no seam shows); they span the stage's width.
      Positioned.fill(
        child: Part('ms-lawn',
            child: LayoutBuilder(builder: (_, box) {
              const n = 6;
              final w = box.maxWidth / n;
              return Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < n; i++)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: i * w,
                    width: w + .5,
                    child: Part('ms-b$i', child: ColoredBox(color: i.isOdd ? const Color(0xFF2C6338) : const Color(0xFF3A7A44))),
                  ),
              ]);
            })),
      ),
      _col(c, Part('ms-mark', child: c.mark(size: 64, color: c.accent)), pre: 'ms', size: 48, gap: 22),
    ]),
    intro: (c) => [
      for (var i = 0; i < 6; i++)
        Tk('ms-b$i', [Kf(clip: i.isOdd ? ClipInset.pct(1, 0, 0, 0) : ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.full)],
            dur: 300, ease: Ease.inOut, delay: i * 56),
      Tk('ms-lawn', const [Kf(o: 1), Kf(o: 0)], dur: 260, ease: Ease.out, delay: 560),
      _fadeUp('ms-mark', 560, 300, 8),
      ..._nameIn('ms', 600),
    ],
  ),

  // 9 — Leaf Drift -------------------------------------------------------------
  SplashDef(
    id: 'hsv-leaf-drift',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Leaf Drift',
    line: 'Three leaves drift down on gentle curved paths and come to rest around the logo above the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Leafturn',
      'tagline': 'Seasonal garden clean-ups',
      'mark': 'house',
      'bg': '#fbf4ea',
      'ink': '#2b2116',
      'accent': '#c9742f',
      'homeBg': '#fdf9f3',
      'homeInk': '#2b2116',
      'categories': ['Clean-up', 'Leaves', 'Hedges', 'Gutters'],
      'sale': 'Sat · 10:00',
    },
    build: (c) {
      Widget leaf(int i, double x, double y, double rot, Color fill) => Positioned(
            left: x,
            top: y,
            child: Part('ld-l$i', child: Transform.rotate(angle: _rad(rot), child: _leaf(c, fill))),
          );
      final art = SizedBox(
        width: 230,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 83, top: 28, child: Part('ld-mark', child: c.mark(size: 64, color: c.ink))),
          leaf(0, 23, 58, -30, c.accent),
          leaf(1, 180, 18, 40, const Color(0xFF8F9A3A)),
          leaf(2, 166, 84, 120, const Color(0xFFB8572A)),
        ]),
      );
      return _col(c, art, pre: 'ld', size: 48, gap: 20);
    },
    intro: (c) {
      const paths = [
        [[-70.0, -150.0, -50.0], [10.0, -80.0, 25.0], [-12.0, -30.0, -10.0]],
        [[60.0, -170.0, 50.0], [-20.0, -100.0, -25.0], [14.0, -36.0, 10.0]],
        [[-40.0, -190.0, -40.0], [30.0, -110.0, 30.0], [-10.0, -40.0, -8.0]],
      ];
      Tf tf(List<double> p) => Tf(x: p[0], y: p[1], rot: p[2]);
      return [
        for (var i = 0; i < 3; i++) ...[
          Tk('ld-l$i', [
            Kf(t: tf(paths[i][0]), off: 0),
            Kf(t: tf(paths[i][1]), off: .45),
            Kf(t: tf(paths[i][2]), off: .78),
            const Kf(t: Tf(x: 0, y: 0, rot: 0), off: 1),
          ], dur: 720, ease: Ease.out, delay: i * 90),
          Tk('ld-l$i', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: i * 90),
        ],
        _scaleUp('ld-mark', .92, 320, 340),
        ..._nameIn('ld', 540),
      ];
    },
  ),

  // 10 — Garden Sun ------------------------------------------------------------
  SplashDef(
    id: 'hsv-garden-sun',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Garden Sun',
    line: 'A warm sun rises from behind a low horizon line and comes into focus behind the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Sunplot',
      'tagline': 'A garden you can enjoy',
      'mark': 'leaf',
      'bg': '#13301f',
      'ink': '#f3fbec',
      'accent': '#f2c75c',
      'homeBg': '#f6faf0',
      'homeInk': '#13301f',
      'categories': ['Planting', 'Mowing', 'Watering', 'Pruning'],
      'sale': 'Tomorrow · 8:00',
    },
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          // `clip-path: inset(0 0 0 0)`: the sun rises from behind the 118 px edge.
          Positioned(
            left: 0,
            top: 0,
            width: 200,
            height: 118,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 45,
                  top: 6,
                  child: Part('gs-sun',
                      child: SizedBox(
                        width: 110,
                        height: 110,
                        child: ClipOval(
                          child: RadialGlow.circleAt(colors: [cmix(c.accent, .55, const Color(0xFFFFFFFF)), c.accent], stops: const [0, .62], at: const Offset(.4, .36)),
                        ),
                      )),
                ),
                Positioned(left: 72, top: 33, child: Part('gs-mark', child: c.mark(size: 56, color: c.bg))),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('gs-line',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 132), draw: v.draw, shapes: [
                      SvgShape.path('M10 119H190', stroke: _op(c.ink, .4), width: 3),
                    ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'gs', size: 48, gap: 24);
    },
    intro: (c) => [
      _draw('gs-line', 0, 360, Ease.out),
      Tk('gs-sun', const [Kf(o: 0, t: Tf(y: 112), blur: 6), Kf(o: 1, t: Tf(y: 0), blur: 0)], dur: 640, ease: Ease.out, delay: 80),
      Tk('gs-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 440),
      ..._nameIn('gs', 520),
    ],
  ),
];
