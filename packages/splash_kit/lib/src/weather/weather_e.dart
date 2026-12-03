// Weather splashes E (variants/wea-e.js) — storm alerts and sun & moon.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Weather is calm sky, quiet data: eased entrances, no bounce, no loops, no
// strobes; storm splashes stay calm (no red, no warning text). A number shown
// is the app's sample `sale`, decoration only — never a live reading. Every
// colour is the app's bg / ink / accent or a mix of them.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the wea-e.js helpers) -------------------------------------

/// wea-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// wea-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// wea-e.js `blurIn` (default 360 ms, dy 8, blur 6 px).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy, 6);

/// wea-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// wea-e.js `calm`: a soft in-out for sky shifts.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// `mix(p, a = accent, b = bg)`: `color-mix(in srgb, a p%, b)`.
Color _mix(SplashCtx c, double p, [Color? a, Color? b]) => cmix(a ?? c.accent, p / 100, b ?? c.bg);

/// `mix(p, a, 'transparent')`.
Color _clear(Color a, double p) => cmix(a, p / 100, transparent);

/// `col(c, art, {pre, font, size, gap})`: an object (or several, the grid's
/// items), the name (margin-top [gap]) and the tagline (12 px under it),
/// centred on screen. [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, List<Widget> art, {required String pre, String font = '', double size = 48, double gap = 28, Color? tagColor}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      ...art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(tagColor ?? c.muted))),
    ]),
  );
}

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A round `radial-gradient(closest-side, colour, transparent)` patch.
Widget _glow(Color col) => ClipOval(child: RadialGlow(colors: [col, col.withValues(alpha: 0)]));

/// A plain disc (`border-radius: 50%; background`), with optional shadows.
Widget _disc(Color col, [List<BoxShadow>? shadows]) => DecoratedBox(decoration: BoxDecoration(color: col, shape: BoxShape.circle, boxShadow: shadows));

/// Day Length: the daylight share read from `sale` ("14 h 12 m", "9h 40m");
/// a value it cannot read gives 58 %.
double _dayShare(String? sale) {
  final m = RegExp(r'(\d{1,2})\s*h\D*(\d{1,2})?', caseSensitive: false).firstMatch(sale ?? '');
  if (m == null) return .58;
  final h = int.parse(m.group(1)!) + (m.group(2) == null ? 0 : int.parse(m.group(2)!)) / 60;
  return math.min(.9, math.max(.15, h / 24));
}

final List<SplashDef> weatherE = [
  // ===================== STORM ALERTS =========================================

  // 1 — Signal Bars ------------------------------------------------------------
  SplashDef(
    id: 'wea-signal-bars',
    cat: 'weather',
    sub: 'alerts',
    name: 'Signal Bars',
    line: 'A baseline draws and three bars rise from it one after another, short to tall, like a steady signal.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Calmfront',
      'tagline': 'Storm notices, calmly told',
      'mark': 'shield',
      'bg': '#18222e',
      'ink': '#eef3f7',
      'accent': '#f0b24a',
      'homeBg': '#f4f6f8',
      'homeInk': '#18222e',
    },
    build: (c) {
      const bars = [(21.0, 46.0, 45.0), (60.0, 80.0, 72.0), (99.0, 114.0, 100.0)];
      final art = SizedBox(
        width: 150,
        height: 134,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < bars.length; i++)
            Positioned(
              left: bars[i].$1,
              top: 134 - 14 - bars[i].$2, // bottom: 14px
              width: 30,
              height: bars[i].$2,
              child: Part('sb-bar$i', child: DecoratedBox(decoration: BoxDecoration(color: _mix(c, bars[i].$3), borderRadius: BorderRadius.circular(7)))),
            ),
          Positioned.fill(
            child: Part.builder('sb-base',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 150, 134),
                    width: 150,
                    height: 134,
                    draw: v.draw,
                    shapes: [SvgShape.path('M8 128H142', stroke: c.ink.withValues(alpha: .28), width: 3)])),
          ),
        ]),
      );
      return _col(c, [art], pre: 'sb', font: 'sans', size: 48, gap: 32);
    },
    intro: (c) => [
      _draw('sb-base', 0, 340, Ease.out),
      for (var i = 0; i < 3; i++)
        Tk('sb-bar$i', [
          Kf(clip: ClipInset.pct(1, 0, 0, 0, radius: 7), t: const Tf(y: 6)),
          Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 7), t: const Tf()),
        ], dur: 440, ease: Ease.out, delay: 110 + i * 110),
      ..._nameIn('sb', 500),
    ],
  ),

  // 2 — Clear After ------------------------------------------------------------
  SplashDef(
    id: 'wea-clear-after',
    cat: 'weather',
    sub: 'alerts',
    name: 'Clear After',
    line: 'Two grey clouds part and drift out to the sides; behind them a pale sky glow warms and the sun mark shows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Afterclear',
      'tagline': 'Blue sky, after the rain',
      'mark': 'sun',
      'bg': '#d6e1ea',
      'ink': '#1c2a38',
      'accent': '#f3c25e',
      'homeBg': '#f6f8fa',
      'homeInk': '#1c2a38',
    },
    build: (c) {
      final cloudCol = _mix(c, 24, c.ink);
      Widget cloud(String part, double x, bool flip) {
        Widget svg = SvgPaint(
          viewBox: const Rect.fromLTWH(0, 0, 150, 84),
          width: 150,
          height: 84,
          shapes: [SvgShape.path('M32 84A32 32 0 0 1 28 20.2 40 40 0 0 1 102 16 30 30 0 0 1 120 84Z', fill: cloudCol)],
        );
        if (flip) svg = Transform.flip(flipX: true, child: svg);
        return Positioned(left: x, top: 38, width: 150, height: 84, child: Part(part, child: svg));
      }

      final cool = _mix(c, 10, c.ink);
      final art = SizedBox(
        width: 240,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          // background: currentColor; box-shadow: 0 0 34px 14px currentColor —
          // the colour is the animated `color`.
          Positioned(
            left: 50,
            top: 10,
            width: 140,
            height: 140,
            child: Part.builder('ca-glow', builder: (_, v) {
              final col = v.color ?? cool;
              return _disc(col, [cssShadow(0, 0, 34, col, spread: 14)]);
            }),
          ),
          Positioned(left: 80, top: 40, child: Part('ca-mark', child: c.mark(size: 80, color: c.ink))),
          cloud('ca-l', 6, false),
          cloud('ca-r', 84, true),
        ]),
      );
      return _col(c, [art], pre: 'ca', size: 48, gap: 30);
    },
    intro: (c) {
      // One track per cloud: show, hold a beat, drift out and fade.
      Tk part(String p, double dx) => Tk(p, [
            const Kf(o: 0, t: Tf(x: 0), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(x: 0), off: .2, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: dx * .45), off: .62, ease: Ease.out),
            Kf(o: 0, t: Tf(x: dx), off: 1),
          ], dur: 720, ease: Ease.linear);
      return [
        part('ca-l', -96),
        part('ca-r', 96),
        _fadeIn('ca-glow', 180, 360),
        // The sky tint warms: cool grey to the app's warm accent.
        Tk('ca-glow', [Kf(color: _mix(c, 10, c.ink)), Kf(color: _mix(c, 62))], dur: 560, ease: _calm, delay: 300, oklab: true),
        Tk('ca-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 320),
        ..._nameIn('ca', 520),
      ];
    },
  ),

  // ===================== SUN & MOON ===========================================

  // 3 — Sun Arc ----------------------------------------------------------------
  SplashDef(
    id: 'wea-sun-arc',
    cat: 'weather',
    sub: 'astro',
    name: 'Sun Arc',
    line: 'A dashed day arc draws over a horizon and the sun climbs it from the edge to its morning spot; the sunrise time sits below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Dawnarc',
      'tagline': 'Sunrise, sunset, every day',
      'mark': 'sun',
      'sale': '06:42',
      'bg': '#fbf0e2',
      'ink': '#2a2233',
      'accent': '#df6b33',
      'homeBg': '#fffaf4',
      'homeInk': '#2a2233',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 132);
      final art = SizedBox(
        width: 240,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sa-arc',
                child: SvgPaint(viewBox: vb, width: 240, height: 132, shapes: [
                  SvgShape.path('M20 128A100 100 0 0 1 220 128', stroke: c.ink.withValues(alpha: .42), width: 3, dash: const [3, 9]),
                ])),
          ),
          Positioned.fill(
            child: Part.builder('sa-hz',
                builder: (_, v) => SvgPaint(
                    viewBox: vb,
                    width: 240,
                    height: 132,
                    draw: v.draw,
                    shapes: [SvgShape.path('M120 128H2M120 128H238', stroke: c.ink.withValues(alpha: .5), width: 3)])),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 240,
            height: 127,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: 240,
                  height: 128,
                  // transform-origin: 120px 128px = the bottom centre.
                  child: Part('sa-turn',
                      origin: Alignment.bottomCenter,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned(
                          left: 4,
                          top: 112,
                          width: 32,
                          height: 32,
                          child: Part('sa-sun', child: _disc(c.accent, [BoxShadow(color: _clear(c.accent, 22), spreadRadius: 8)])),
                        ),
                      ])),
                ),
              ]),
            ),
          ),
        ]),
      );
      final time = Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Part('sa-time', child: Line(c.a.sale ?? '', SplashFonts.wordGrotesk(c.accent, size: 22))),
      );
      return _col(c, [art, time], pre: 'sa', size: 48, gap: 24);
    },
    intro: (c) => [
      _draw('sa-hz', 0, 380, Ease.out),
      // The dashed arc is revealed left to right (dashes stay dashes).
      Tk('sa-arc', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.inOut, delay: 100),
      _fadeIn('sa-sun', 160, 240),
      Tk('sa-turn', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 42))], dur: 640, ease: Ease.out, delay: 180),
      _fadeUp('sa-time', 440, 300, 6),
      ..._nameIn('sa', 520),
    ],
  ),

  // 4 — Moon Phase -------------------------------------------------------------
  SplashDef(
    id: 'wea-moon-phase',
    cat: 'weather',
    sub: 'astro',
    name: 'Moon Phase',
    line: 'A moon fades in as a thin crescent and its shadow edge sweeps across until it is a bright gibbous.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Waxwell',
      'tagline': 'Every phase of the moon',
      'mark': 'star',
      'bg': '#101528',
      'ink': '#eceef8',
      'accent': '#e8dcb8',
      'homeBg': '#f6f6fb',
      'homeInk': '#101528',
    },
    build: (c) {
      final dark = _mix(c, 14);
      final art = SizedBox(
        width: 148,
        height: 148,
        child: Part('mp-moon',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: -16, top: -16, right: -16, bottom: -16, child: _glow(_clear(c.accent, 16))),
              Positioned.fill(child: Part('mp-dark', child: _disc(dark))),
              Positioned.fill(child: Part('mp-half', child: ShapeClip(ClipInset.pct(0, 0, 0, .5), child: _disc(c.accent)))),
              // Inline scaleX(.8) / scaleX(.001): their tracks hold those
              // first keyframes before they start.
              Positioned.fill(child: Part('mp-shade', child: _disc(dark))),
              Positioned.fill(child: Part('mp-lit', child: _disc(c.accent))),
            ])),
      );
      return _col(c, [art], pre: 'mp', size: 50, gap: 38);
    },
    intro: (c) => [
      Tk('mp-moon', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      // The terminator: the shadow ellipse narrows to the middle, then the
      // lit ellipse widens past it (one continuous sweep, then a settle).
      Tk('mp-shade', const [Kf(t: Tf(sx: .8)), Kf(t: Tf(sx: .001))], dur: 300, ease: const Cubic(.4, 0, .7, 1), delay: 200),
      Tk('mp-lit', const [Kf(t: Tf(sx: .001)), Kf(t: Tf(sx: .58))], dur: 380, ease: Ease.out, delay: 500),
      ..._nameIn('mp', 520),
    ],
  ),

  // 5 — Golden Hour ------------------------------------------------------------
  SplashDef(
    id: 'wea-golden-hour',
    cat: 'weather',
    sub: 'astro',
    name: 'Golden Hour',
    line: 'The blue evening sky slowly turns amber while a low sun eases down to the horizon; then the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Emberhour',
      'tagline': 'Chase the golden light',
      'mark': 'sun',
      'bg': '#1f3a66',
      'ink': '#fff6ea',
      'accent': '#e48a3c',
      'homeBg': '#fff8f0',
      'homeInk': '#1f2a40',
    },
    build: (c) {
      final sun = cmix(c.accent, .72, c.ink);
      final art = SizedBox(
        width: 220,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: -40,
            width: 220,
            height: 146,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 56,
                  top: 40,
                  width: 108,
                  height: 108,
                  child: Part('gh-sun', child: _disc(sun, [cssShadow(0, 0, 40, _clear(c.accent, 45), spread: 12)])),
                ),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('gh-hz',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 220, 112),
                    width: 220,
                    height: 112,
                    draw: v.draw,
                    shapes: [SvgShape.path('M110 108H0M110 108H220', stroke: c.ink.withValues(alpha: .55), width: 3)])),
          ),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: Part('gh-sky',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_mix(c, 22), _mix(c, 40), _mix(c, 62), _mix(c, 78)],
                    stops: const [0, .45, .8, 1],
                  ),
                ),
              )),
        ),
        // The tagline sits on the amber sky, not on bg: full ink reads there.
        _col(c, [art], pre: 'gh', size: 50, gap: 30, tagColor: c.ink),
      ]);
    },
    intro: (c) => [
      Tk('gh-sky', const [Kf(o: 0), Kf(o: 1)], dur: 760, ease: _calm),
      _fadeIn('gh-sun', 40, 360),
      Tk('gh-sun', const [Kf(t: Tf(y: -26)), Kf(t: Tf())], dur: 720, ease: Ease.out, delay: 40),
      _draw('gh-hz', 120, 420, Ease.out),
      ..._nameIn('gh', 540),
    ],
  ),

  // 6 — Eclipse ----------------------------------------------------------------
  SplashDef(
    id: 'wea-eclipse',
    cat: 'weather',
    sub: 'astro',
    name: 'Eclipse',
    line: 'A dark disc slides across the sun, a corona ring glows around it, then the disc slides on and the sun is back.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Umbrawatch',
      'tagline': 'Eclipses on your calendar',
      'mark': 'sun',
      'bg': '#0d0f1a',
      'ink': '#f2efe6',
      'accent': '#ffc35a',
      'homeBg': '#f7f6f2',
      'homeInk': '#0d0f1a',
    },
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: -6px; border 3px; box-shadow: 0 0 30px 8px (outside, no
          // background), inset 0 0 18px 4px (inside the border).
          Positioned(
            left: -6,
            top: -6,
            right: -6,
            bottom: -6,
            child: Part('ec-corona',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: OuterShadow(oval: true, shadows: [cssShadow(0, 0, 30, _clear(c.accent, 50), spread: 8)])),
                  Positioned.fill(
                    left: 3,
                    top: 3,
                    right: 3,
                    bottom: 3,
                    child: InsetShadow(oval: true, blur: 18, spread: 4, color: _clear(c.accent, 40)),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.accent, .7, c.ink), width: 3))),
                  ),
                ])),
          ),
          Positioned(left: 6, top: 6, right: 6, bottom: 6, child: Part('ec-sun', child: _disc(c.accent))),
          Positioned(left: 4, top: 4, right: 4, bottom: 4, child: Part('ec-disc', child: _disc(cmix(c.ink, .05, c.bg)))),
        ]),
      );
      return _col(c, [art], pre: 'ec', size: 50, gap: 36);
    },
    intro: (c) => [
      Tk('ec-sun', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out),
      // One track: slide in, cover, hold, slide on and fade.
      Tk('ec-disc', const [
        Kf(o: 0, t: Tf(x: -118), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -90), off: .12, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 0), off: .42),
        Kf(o: 1, t: Tf(x: 0), off: .58, ease: Ease.inOut),
        Kf(o: 0, t: Tf(x: 118), off: 1),
      ], dur: 860, ease: Ease.linear, delay: 80),
      Tk('ec-corona', const [
        Kf(o: 0, t: Tf(s: .96), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .45, ease: Ease.inOut),
        Kf(o: .3, t: Tf(s: 1), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 300),
      ..._nameIn('ec', 600),
    ],
  ),

  // 7 — Star Field -------------------------------------------------------------
  SplashDef(
    id: 'wea-star-field',
    cat: 'weather',
    sub: 'astro',
    name: 'Star Field',
    line: 'About twenty small stars fade in one by one across a night sky around the name, and stay still.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Starmeadow',
      'tagline': 'Clear nights for stargazing',
      'mark': 'star',
      'bg': '#0a1030',
      'ink': '#eef1ff',
      'accent': '#a9bbff',
      'homeBg': '#f5f6ff',
      'homeInk': '#0a1030',
    },
    build: (c) {
      // Fixed positions (px, inside a 330 × 380 field), kept off the text band.
      const pts = [
        (22.0, 18.0, 3.0), (96.0, 6.0, 2.0), (184.0, 30.0, 4.0), (246.0, 10.0, 2.5), (313.0, 44.0, 3.0), //
        (58.0, 72.0, 2.0), (132.0, 96.0, 3.5), (214.0, 80.0, 2.0), (284.0, 112.0, 2.5), (14.0, 128.0, 2.5),
        (36.0, 260.0, 3.0), (112.0, 288.0, 2.0), (190.0, 262.0, 2.5), (262.0, 284.0, 3.5), (316.0, 250.0, 2.0),
        (70.0, 344.0, 2.5), (150.0, 362.0, 3.0), (228.0, 340.0, 2.0), (300.0, 366.0, 2.5), (8.0, 318.0, 2.0),
      ];
      return Center(
        child: SizedBox(
          width: 330,
          height: 380,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < pts.length; i++) ...() {
              final (x, y, r) = pts[i];
              final col = i % 3 != 0 ? c.ink : c.accent;
              return [
                Positioned(
                  left: x - r,
                  top: y - r,
                  width: r * 2,
                  height: r * 2,
                  child: Part('sf-star$i', child: _disc(col, [cssShadow(0, 0, r * 2, _clear(col, 50))])),
                ),
              ];
            }(),
            Positioned(
              left: 0,
              right: 0,
              top: 150,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part('sf-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
                const SizedBox(height: 12),
                Part('sf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ]),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      const order = [4, 11, 0, 17, 8, 2, 14, 6, 19, 9, 13, 1, 16, 5, 10, 18, 3, 12, 7, 15];
      return [
        for (var i = 0; i < 20; i++)
          Tk('sf-star$i', [const Kf(o: 0, t: Tf(s: .6)), Kf(o: i % 4 != 0 ? .75 : 1, t: const Tf(s: 1))], dur: 340, ease: Ease.out, delay: order[i] * 24),
        ..._nameIn('sf', 500),
      ];
    },
  ),

  // 8 — Azimuth ----------------------------------------------------------------
  SplashDef(
    id: 'wea-azimuth',
    cat: 'weather',
    sub: 'astro',
    name: 'Azimuth',
    line: 'A compass ring draws and its needle swings round to the sunrise bearing, where a small sun appears on the rim.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Eastmark',
      'tagline': 'Where the sun comes up',
      'mark': 'sun',
      'bg': '#f2eee4',
      'ink': '#1f2a2e',
      'accent': '#d2602f',
      'homeBg': '#fbf9f4',
      'homeInk': '#1f2a2e',
    },
    build: (c) {
      const r = 76.0, cx = 90.0, cy = 90.0, vb = Rect.fromLTWH(0, 0, 180, 180);
      const bear = 68 * math.pi / 180;
      final tickCol = c.ink.withValues(alpha: .42);
      final ticks = [
        for (var i = 0; i < 24; i++) ...() {
          final a = (i / 24) * math.pi * 2;
          final r0 = i % 6 != 0 ? 66.0 : 60.0, r1 = 70.0;
          String f(double v) => toFixed(v, 1).toString();
          return [
            SvgShape.path('M${f(cx + math.sin(a) * r0)} ${f(cy - math.cos(a) * r0)}L${f(cx + math.sin(a) * r1)} ${f(cy - math.cos(a) * r1)}', stroke: tickCol, width: 2.5),
          ];
        }(),
      ];
      final sx = cx + math.sin(bear) * r, sy = cy - math.cos(bear) * r;
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          // <circle> has no stroke-linecap: butt ends while it draws on.
          Positioned.fill(
            child: Part.builder('az-ring',
                builder: (_, v) => SvgPaint(
                    viewBox: vb, width: 180, height: 180, draw: v.draw, shapes: [SvgShape.circle(cx, cy, r, stroke: c.ink.withValues(alpha: .3), width: 3, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(child: Part('az-ticks', child: SvgPaint(viewBox: vb, width: 180, height: 180, shapes: ticks))),
          Positioned.fill(child: Part('az-north', child: SvgPaint(viewBox: vb, width: 180, height: 180, shapes: [SvgShape.path('M90 2 96 12H84Z', fill: c.ink)]))),
          // transform-origin: 90px 90px = the centre.
          Positioned.fill(
            child: Part('az-needle',
                child: SvgPaint(viewBox: vb, width: 180, height: 180, shapes: [
                  SvgShape.path('M90 30 99 90H81Z', fill: c.accent),
                  SvgShape.path('M90 150 99 90H81Z', fill: _mix(c, 22, c.ink)),
                  SvgShape.circle(90, 90, 7, fill: c.ink),
                ])),
          ),
          Positioned(
            left: toFixed(sx - 11, 1),
            top: toFixed(sy - 11, 1),
            width: 22,
            height: 22,
            child: Part('az-sun', child: _disc(c.accent, [BoxShadow(color: _mix(c, 24), spreadRadius: 5)])),
          ),
        ]),
      );
      return _col(c, [art], pre: 'az', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('az-ring', 0, 420, Ease.out),
      _fadeIn('az-ticks', 60, 340),
      _fadeIn('az-north', 120, 260),
      _fadeIn('az-needle', 100, 200),
      // The needle swings past the bearing by a few degrees, then settles.
      Tk('az-needle', const [
        Kf(t: Tf(rot: -40), off: 0, ease: Ease.out),
        Kf(t: Tf(rot: 74), off: .72, ease: Ease.inOut),
        Kf(t: Tf(rot: 68), off: 1),
      ], dur: 700, ease: Ease.linear, delay: 100),
      Tk('az-sun', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 560),
      ..._nameIn('az', 500),
    ],
  ),

  // 9 — Day Length -------------------------------------------------------------
  SplashDef(
    id: 'wea-day-length',
    cat: 'weather',
    sub: 'astro',
    name: 'Day Length',
    line: 'A night–day–night bar wipes in from the left; the bright middle is the share of the day with light, its hours above.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Lightspan',
      'tagline': 'Your daylight, measured',
      'mark': 'sun',
      'sale': '14 h 12 m',
      'bg': '#13283a',
      'ink': '#eef5f8',
      'accent': '#ffcf6e',
      'homeBg': '#f4f8fa',
      'homeInk': '#13283a',
    },
    build: (c) {
      // The day segment's width is the daylight share, read from `sale`.
      const w = 270.0;
      final share = _dayShare(c.a.sale);
      final d = jsRound(w * share).toDouble(), l = jsRound((w - d) / 2).toDouble();
      Widget tick(String part, double x) => Positioned(
            left: x - 1.5,
            top: 66,
            width: 3,
            height: 8,
            child: Part(part, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
          );
      final art = SizedBox(
        width: w,
        height: 74,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Part('dl-time', child: Center(child: Line(c.a.sale ?? '', SplashFonts.wordGrotesk(c.accent, size: 22)))),
          ),
          Positioned(
            left: 0,
            top: 46,
            width: w,
            height: 16,
            child: Part('dl-bar',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(children: [
                    Positioned.fill(child: ColoredBox(color: _mix(c, 18, c.ink))),
                    Positioned(left: l, top: 0, width: d, height: 16, child: ColoredBox(color: c.accent)),
                  ]),
                )),
          ),
          tick('dl-t0', l),
          tick('dl-t1', l + d),
        ]),
      );
      return _col(c, [art], pre: 'dl', size: 50, gap: 34);
    },
    intro: (c) => [
      Tk('dl-bar', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 8)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 8))], dur: 560, ease: Ease.inOut),
      for (var i = 0; i < 2; i++) _fadeUp('dl-t$i', 300 + i * 160, 260, -6),
      _fadeUp('dl-time', 360, 320, 6),
      ..._nameIn('dl', 520),
    ],
  ),

  // 10 — Moonrise --------------------------------------------------------------
  SplashDef(
    id: 'wea-moonrise',
    cat: 'weather',
    sub: 'astro',
    name: 'Moonrise',
    line: 'A horizon draws out from the middle and the moon rises from behind it, its soft halo opening as it clears.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Moonbank',
      'tagline': 'Tonight’s moon, rising',
      'mark': 'star',
      'bg': '#141a33',
      'ink': '#eef0fa',
      'accent': '#d6daf2',
      'homeBg': '#f5f6fc',
      'homeInk': '#141a33',
    },
    build: (c) {
      Widget crater(double x, double y, double s, double p) => Positioned(left: x, top: y, width: s, height: s, child: _disc(_mix(c, p)));
      final art = SizedBox(
        width: 240,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          // clip-path: inset(-60px -60px 6px -60px) — only the horizon cuts it.
          Positioned.fill(
            child: ShapeClip(
              const ClipInset(Len(-60), Len(-60), Len(6), Len(-60)),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 30, top: -6, width: 180, height: 180, child: Part('mr-halo', child: _glow(_clear(c.accent, 30)))),
                Positioned(
                  left: 78,
                  top: 42,
                  width: 84,
                  height: 84,
                  child: Part('mr-moon',
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(child: _disc(c.accent)),
                        crater(18, 22, 16, 82),
                        crater(48, 46, 12, 84),
                        crater(44, 16, 8, 86),
                      ])),
                ),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('mr-hz',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 240, 176),
                    width: 240,
                    height: 176,
                    draw: v.draw,
                    shapes: [SvgShape.path('M120 170H6M120 170H234', stroke: c.ink.withValues(alpha: .4), width: 3)])),
          ),
        ]),
      );
      return _col(c, [art], pre: 'mr', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('mr-hz', 0, 380, Ease.out),
      Tk('mr-moon', const [Kf(t: Tf(y: 134)), Kf(t: Tf())], dur: 760, ease: Ease.out, delay: 80),
      Tk('mr-halo', const [Kf(o: 0, t: Tf(y: 60, s: .8)), Kf(o: 1, t: Tf())], dur: 700, ease: Ease.out, delay: 220),
      ..._nameIn('mr', 520),
    ],
  ),
];
