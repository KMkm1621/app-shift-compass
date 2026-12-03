// Jobs & work splashes C (variants/job-c.js) — shift work, hiring, CV builder.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Jobs is a calm, steady, respectful category: objects and abstract shapes
// only (no people, no hands), no outcomes or pressure, overshoot ≤ 1.06, no
// shakes, no loops. Every object is drawn flat in the args colours.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the job-c.js helpers) -----------------------------------

/// job-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// job-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// job-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline 12 px under it, centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name sharpens up 8 px (380 ms), the tagline
/// rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `tile(c, cls, size, radius, markSize)`: a round ([radius] null =
/// `50%`) or rounded tile in the accent, the app's mark in the background
/// colour centred on it (`display:grid; place-items:center`), the mark its
/// own part `<cls>-m`.
Widget _tile(SplashCtx c, String cls, double size, double? radius, double markSize) => Part(cls,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.accent,
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Part('$cls-m', child: c.mark(size: markSize, color: c.bg)),
    ));

/// A filled box (an `<i>` with a background and a radius).
Widget _box(Color color, {double radius = 0, BoxShape shape = BoxShape.rectangle}) => DecoratedBox(
      decoration: BoxDecoration(color: color, shape: shape, borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(radius)),
    );

/// `FN_DOTS`: the funnel's six dots (centres, px in the 200 × 196 art).
const List<(double, double)> _fnDots = [(44, 18), (100, 10), (156, 18), (70, 48), (130, 48), (100, 78)];

final List<SplashDef> jobsC = [
  // ===================== SHIFT WORK ===========================================

  // 1 — Beacon -----------------------------------------------------------------
  SplashDef(
    id: 'job-beacon',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Beacon',
    line: 'A small dot glows, sends out one soft ring, then grows into a round tile holding the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Shiftlamp', 'tagline': 'Open shifts, close to home', 'mark': 'pin', 'bg': '#1d1410', 'ink': '#fff3e8', 'accent': '#ff9a4d', 'homeBg': '#fff8f2', 'homeInk': '#2b1709'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('bc-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          ),
          Positioned.fill(child: _tile(c, 'bc-tile', 120, null, 60)),
        ]),
      );
      return _col(c, art, pre: 'bc');
    },
    intro: (c) => [
      // The tile starts as a 16 px dot, holds a beat, then grows.
      Tk('bc-tile', const [
        Kf(o: 0, t: Tf(s: .14), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .14), off: .22),
        Kf(o: 1, t: Tf(s: .14), off: .42, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 720, ease: Ease.linear),
      // One ring leaves the dot, once (one track: 0 → .5 → 0).
      Tk('bc-ring', const [
        Kf(o: 0, t: Tf(s: .14), off: 0, ease: Ease.out),
        Kf(o: .5, t: Tf(s: .5), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.5), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 120),
      Tk('bc-tile-m', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 480),
      ..._nameIn('bc', 460),
    ],
  ),

  // 2 — Stamp Down -------------------------------------------------------------
  SplashDef(
    id: 'job-stamp-down',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Stamp Down',
    line: 'The logo tile lowers onto the screen like a rubber stamp, presses once and settles, leaving a faint print.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rotawell', 'tagline': 'Your week of shifts, set', 'mark': 'check', 'bg': '#fff4ea', 'ink': '#2b1709', 'accent': '#e85d1f', 'homeBg': '#fffaf5', 'homeInk': '#2b1709'},
    build: (c) {
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('st-print',
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: c.accent, width: 2)))),
          ),
          // left/right 10, bottom -10, 16 tall: a 92 × 16 ellipse, filter: blur(6px).
          Positioned(
            left: 10,
            right: 10,
            bottom: -10,
            height: 16,
            child: Part('st-shadow',
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
                  child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(46, 8)))),
                )),
          ),
          Positioned.fill(child: _tile(c, 'st-tile', 112, 30, 58)),
        ]),
      );
      return _col(c, art, pre: 'st', font: 'sans', size: 46);
    },
    intro: (c) => [
      // Lowered from just above, a touch large; presses to .97, settles at 1.
      Tk('st-tile', const [
        Kf(o: 0, t: Tf(y: -28, s: 1.06), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -10, s: 1.04), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0, s: .97), off: .62, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 600, ease: Ease.linear),
      Tk('st-shadow', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
        Kf(o: .22, t: Tf(s: 1), off: .62, ease: Ease.out),
        Kf(o: .14, t: Tf(s: 1), off: 1),
      ], dur: 600, ease: Ease.linear),
      // The print spreads from the press and fades (one track).
      Tk('st-print', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: .45, t: Tf(s: 1.05), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.18), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 360),
      ..._nameIn('st', 440),
    ],
  ),

  // ===================== HIRING ===============================================

  // 3 — Pipeline ---------------------------------------------------------------
  SplashDef(
    id: 'job-pipeline',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Pipeline',
    line: 'A line draws through four stage dots, left to right; the last dot opens into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stagerow', 'tagline': 'Hiring, one stage at a time', 'mark': 'case', 'bg': '#0e1f2b', 'ink': '#eef6fb', 'accent': '#4cc3ff', 'homeBg': '#f4f9fc', 'homeInk': '#0e1f2b'},
    build: (c) {
      const xs = [16.0, 78.0, 140.0];
      final art = SizedBox(
        width: 264,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('pl-line',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 264, 64),
                      width: 264,
                      height: 64,
                      draw: v.draw,
                      shapes: [SvgShape.path('M16 32H204', stroke: c.accent.withValues(alpha: .55), width: 4)],
                    )),
          ),
          for (var i = 0; i < xs.length; i++)
            Positioned(left: xs[i] - 8, top: 24, width: 16, height: 16, child: Part('pl-dot$i', child: _box(c.accent, shape: BoxShape.circle))),
          Positioned(left: 200, top: 0, child: _tile(c, 'pl-tile', 64, null, 34)),
        ]),
      );
      return _col(c, art, pre: 'pl', font: 'grotesk', size: 46);
    },
    intro: (c) => [
      Moves.draw('pl-line', 40, 520),
      // Each dot appears as the line reaches it, then rests a little dimmer.
      for (var i = 0; i < 3; i++)
        Tk('pl-dot$i', const [
          Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .5, ease: Ease.out),
          Kf(o: .7, t: Tf(s: 1), off: 1),
        ], dur: 440, ease: Ease.linear, delay: i * 140),
      // The last stage: a dot that opens into the logo tile.
      Tk('pl-tile', const [Kf(o: 0, t: Tf(s: .25)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 460),
      _fadeIn('pl-tile-m', 580, 260),
      ..._nameIn('pl', 460),
    ],
  ),

  // 4 — Funnel -----------------------------------------------------------------
  SplashDef(
    id: 'job-funnel',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Funnel',
    line: 'Six dots fall into a faint funnel and narrow down into one tile with the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sievely', 'tagline': 'The right fit, found calmly', 'mark': 'star', 'bg': '#f2f5f0', 'ink': '#16241a', 'accent': '#2f8f5b', 'homeBg': '#fafcf9', 'homeInk': '#16241a'},
    build: (c) {
      Widget side(int i, String d) => Positioned.fill(
            child: Part.builder('fn-side$i',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 200, 196),
                      width: 200,
                      height: 196,
                      draw: v.draw,
                      shapes: [SvgShape.path(d, stroke: c.ink.withValues(alpha: .22), width: 3)],
                    )),
          );
      final art = SizedBox(
        width: 200,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          side(0, 'M18 4 74 104'),
          side(1, 'M182 4 126 104'),
          for (var i = 0; i < _fnDots.length; i++)
            Positioned(left: _fnDots[i].$1 - 7, top: _fnDots[i].$2 - 7, width: 14, height: 14, child: Part('fn-dot$i', child: _box(c.accent, shape: BoxShape.circle))),
          Positioned(left: 56, top: 108, child: _tile(c, 'fn-tile', 88, 26, 48)),
        ]),
      );
      return _col(c, art, pre: 'fn', size: 48, gap: 24);
    },
    intro: (c) {
      const tx = 100.0, ty = 152.0; // the tile's centre
      return [
        for (var i = 0; i < 2; i++) Moves.draw('fn-side$i', 0, 380, Ease.out),
        // Each dot: drops in, then narrows into the tile and fades (one track each).
        for (var i = 0; i < _fnDots.length; i++)
          Tk('fn-dot$i', [
            const Kf(o: 0, t: Tf(y: -14), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .32, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: (tx - _fnDots[i].$1) * .8, y: (ty - _fnDots[i].$2) * .8, s: .6), off: .82, ease: Ease.out),
            Kf(o: 0, t: Tf(x: tx - _fnDots[i].$1, y: ty - _fnDots[i].$2, s: .4), off: 1),
          ], dur: 580, ease: Ease.linear, delay: 40 + i * 30),
        Tk('fn-tile', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 470),
        ..._nameIn('fn', 460),
      ];
    },
  ),

  // 5 — Columns ----------------------------------------------------------------
  SplashDef(
    id: 'job-columns',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Columns',
    line: 'Four blank board columns slide up side by side, then gather into one tile with the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Laneboard', 'tagline': 'Your hiring board, at a glance', 'mark': 'case', 'bg': '#151a2e', 'ink': '#f1f3ff', 'accent': '#7c8cff', 'homeBg': '#f6f7ff', 'homeInk': '#151a2e'},
    build: (c) {
      // A blank card: left/right 6, 18 tall, the ink at .16.
      Widget card(double y) => Positioned(left: 6, right: 6, top: y, height: 18, child: _box(c.ink.withValues(alpha: .16), radius: 6));
      Widget colm(int i, double x, int n) => Positioned(
            left: x,
            top: 0,
            width: 42,
            height: 120,
            child: Part('cl-col$i',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .22, c.bg), borderRadius: BorderRadius.circular(12)),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: 8, right: 14, top: 8, height: 5, child: _box(c.accent, radius: 3)),
                    for (var k = 0; k < n; k++) card(20 + k * 24.0),
                  ]),
                )),
          );
      final art = SizedBox(
        width: 204,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          colm(0, 0, 3),
          colm(1, 54, 2),
          colm(2, 108, 4),
          colm(3, 162, 1),
          Positioned(left: 58, top: 16, child: _tile(c, 'cl-tile', 88, 26, 48)),
        ]),
      );
      return _col(c, art, pre: 'cl', font: 'sans', size: 46);
    },
    intro: (c) {
      const cx = [21.0, 75.0, 129.0, 183.0]; // column centres; the tile's centre is 102
      return [
        for (var i = 0; i < 4; i++)
          Tk('cl-col$i', [
            const Kf(o: 0, t: Tf(y: 26), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .42, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: .55, ease: Ease.out),
            Kf(o: 0, t: Tf(x: 102 - cx[i], sx: .5, sy: .6), off: 1),
          ], dur: 720, ease: Ease.linear, delay: i * 50),
        Tk('cl-tile', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 460),
        ..._nameIn('cl', 470),
      ];
    },
  ),

  // 6 — Highlight --------------------------------------------------------------
  SplashDef(
    id: 'job-highlight',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Highlight',
    line: 'The logo and name settle, then a soft highlighter stroke wipes across the tagline from left to right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowlist', 'tagline': 'Shortlists worth reading', 'mark': 'star', 'bg': '#fbf8f1', 'ink': '#1f2a24', 'accent': '#f2c94c', 'homeBg': '#fffdf8', 'homeInk': '#1f2a24'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('hl-mark', child: c.mark(size: 64, color: c.ink)),
        const SizedBox(height: 24),
        Part('hl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
        const SizedBox(height: 12),
        // The tagline in ink on a highlighter bar (padding 3px 8px; the bar
        // fills the padded box behind the text, isolation: isolate).
        Part('hl-tag',
            child: Stack(children: [
              Positioned.fill(child: Part('hl-bar', child: _box(cmix(c.accent, .7, c.bg), radius: 4))),
              Padding(padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8), child: Line(c.a.tagline, SplashFonts.tag(c.ink))),
            ])),
      ]),
    ),
    intro: (c) => [
      Tk('hl-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      ..._nameIn('hl', 140),
      Tk('hl-bar', const [
        Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 4)),
        Kf(clip: ClipInset(Len(0), Len.pct(0), Len(0), Len(0), radius: 4)),
      ], dur: 440, ease: Ease.inOut, delay: 360),
    ],
  ),

  // 7 — Outline Grid -----------------------------------------------------------
  SplashDef(
    id: 'job-outline-grid',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Outline Grid',
    line: 'A grid of blank rounded tiles appears; the outer ones soften and fade while the middle one sharpens into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tileforth', 'tagline': 'Roles that fit your team', 'mark': 'star', 'bg': '#102a26', 'ink': '#eefaf5', 'accent': '#5fe0a8', 'homeBg': '#f4fbf8', 'homeInk': '#102a26'},
    build: (c) {
      final cells = <Widget>[];
      var n = 0;
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 3; k++) {
          if (r == 1 && k == 1) continue;
          cells.add(Positioned(
            left: k * 50.0,
            top: r * 50.0,
            width: 40,
            height: 40,
            child: Part('og-cell${n++}',
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: c.ink, width: 2)))),
          ));
        }
      }
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          ...cells,
          Positioned(left: 42, top: 42, child: _tile(c, 'og-tile', 56, 16, 32)),
        ]),
      );
      return _col(c, art, pre: 'og', size: 48, gap: 12);
    },
    intro: (c) => [
      for (var i = 0; i < 8; i++) ...[
        Tk('og-cell$i', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: .5, off: .35, ease: Ease.out),
          Kf(o: .14, off: 1),
        ], dur: 760, ease: Ease.linear, delay: i * 20),
        Tk('og-cell$i', const [
          Kf(blur: 3, t: Tf(s: .94), off: 0, ease: Ease.out),
          Kf(blur: 0, t: Tf(s: 1), off: .35, ease: Ease.out),
          Kf(blur: 4, t: Tf(s: .96), off: 1),
        ], dur: 760, ease: Ease.linear, delay: i * 20),
      ],
      // The middle tile starts as a blank cell's size and sharpens into the logo.
      Tk('og-tile', const [
        Kf(o: 0, t: Tf(s: .71), blur: 6, off: 0, ease: Ease.out),
        Kf(o: .6, t: Tf(s: .71), blur: 3, off: .3, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), blur: 0, off: 1),
      ], dur: 640, ease: Ease.linear, delay: 60),
      _fadeIn('og-tile-m', 400, 280),
      ..._nameIn('og', 460),
    ],
  ),

  // 8 — Check Circle -----------------------------------------------------------
  SplashDef(
    id: 'job-check-circle',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Check Circle',
    line: 'A circle draws on, a tick draws inside it, and the logo settles on a soft disc.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Steadhire', 'tagline': 'Hiring, done with care', 'mark': 'check', 'bg': '#f4f1fb', 'ink': '#1f1836', 'accent': '#6a4cff', 'homeBg': '#faf9fe', 'homeInk': '#1f1836'},
    build: (c) {
      // `.cc-mark [pathLength]`: every piece that draws on, the monogram's
      // square included; slot i reads part `cc-p<i>`.
      final slots = Mark.drawSlots(c.a.mark);
      final art = SizedBox(
        width: 128,
        height: 128,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned.fill(child: Part('cc-disc', child: _box(cmix(c.accent, .12, c.bg), shape: BoxShape.circle))),
          Part('cc-mark',
              child: Builder(
                  builder: (ctx) => c.mark(size: 96, color: c.accent, drawEach: [
                        for (final s in slots) s == null ? 1.0 : Part.valuesOf(ctx, 'cc-p$s').draw,
                      ]))),
        ]),
      );
      return _col(c, art, pre: 'cc', size: 48);
    },
    intro: (c) {
      final n = Mark.drawSlots(c.a.mark).whereType<int>().length;
      return [
        Tk('cc-disc', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
        // The mark's own strokes draw in turn: the circle first, then the tick.
        for (var i = 0; i < n; i++) Moves.draw('cc-p$i', i == 0 ? 40 : 300 + (i - 1) * 120, i == 0 ? 480 : 300, i == 0 ? Ease.inOut : Ease.out),
        // The whole mark eases in (also shows a monogram letter) and settles.
        Tk('cc-mark', const [Kf(o: 0, t: Tf(s: .95)), Kf(o: 1, t: Tf(s: 1))], dur: 640, ease: Ease.out),
        ..._nameIn('cc', 460),
      ];
    },
  ),

  // 9 — Bar Stack --------------------------------------------------------------
  SplashDef(
    id: 'job-bar-stack',
    cat: 'jobs',
    sub: 'hiring',
    name: 'Bar Stack',
    line: 'Three rounded bars drop in a little out of line, then align into a neat stack under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rolestack', 'tagline': 'Every role, in order', 'mark': 'case', 'bg': '#1a1712', 'ink': '#fbf5ea', 'accent': '#e8b04a', 'homeBg': '#fdfaf4', 'homeInk': '#1a1712'},
    build: (c) {
      Widget bar(int i, double y, double w, int mix) => Positioned(
            left: (180 - w) / 2,
            top: y,
            width: w,
            height: 16,
            child: Part('bs-bar$i', child: _box(cmix(c.accent, mix / 100, c.bg), radius: 8)),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('bs-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 50))),
          const SizedBox(height: 12),
          Part('bs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 30),
          SizedBox(
            width: 180,
            height: 72,
            child: Stack(clipBehavior: Clip.none, children: [bar(0, 0, 180, 100), bar(1, 28, 140, 72), bar(2, 56, 100, 46)]),
          ),
        ]),
      );
    },
    intro: (c) {
      const off = [(-16.0, -3.0), (14.0, 2.5), (-10.0, -2.0)];
      return [
        for (var i = 0; i < 3; i++)
          Tk('bs-bar$i', [
            Kf(o: 0, t: Tf(x: off[i].$1, y: -30, rot: off[i].$2), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: off[i].$1 * .6, y: 0, rot: off[i].$2 * .6), off: .45, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 620, ease: Ease.linear, delay: i * 90),
        ..._nameIn('bs', 420),
      ];
    },
  ),

  // ===================== CV BUILDER ===========================================

  // 10 — Page Lines ------------------------------------------------------------
  SplashDef(
    id: 'job-page-lines',
    cat: 'jobs',
    sub: 'resume',
    name: 'Page Lines',
    line: 'A blank page outline draws, its text lines draw on one by one, the corner folds over and the logo shows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Folioline', 'tagline': 'Your CV, one clean page', 'mark': 'monogram', 'bg': '#f7f6f1', 'ink': '#1d1d1b', 'accent': '#0f766e', 'homeBg': '#fcfbf8', 'homeInk': '#1d1d1b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 124, 160);
      const lines = [(30, 70), (50, 100), (68, 100), (86, 78)];
      Widget drawn(String part, SvgShape shape) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, width: 124, height: 160, draw: v.draw, shapes: [shape])));
      final art = SizedBox(
        width: 124,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          // stroke-linejoin round only: SVG's own butt caps.
          drawn('pg-page', SvgShape.path('M10 4H88L120 36V156H10Z', stroke: c.ink, width: 4, cap: StrokeCap.butt)),
          for (var i = 0; i < lines.length; i++) drawn('pg-line$i', SvgShape.path('M22 ${lines[i].$1}H${lines[i].$2}', stroke: c.ink.withValues(alpha: .3), width: 5)),
          // transform-origin 104px 20px of the 124 × 160 box.
          Positioned.fill(
            child: Part('pg-fold',
                origin: const Alignment(104 / 124 * 2 - 1, 20 / 160 * 2 - 1),
                child: SvgPaint(
                  viewBox: vb,
                  width: 124,
                  height: 160,
                  shapes: [SvgShape.path('M88 4V36H120Z', fill: c.accent, stroke: c.accent, width: 4, cap: StrokeCap.butt)],
                )),
          ),
          Positioned(left: 20, top: 104, child: Part('pg-mark', child: c.mark(size: 42, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pg', size: 46, gap: 26);
    },
    intro: (c) => [
      Moves.draw('pg-page', 0, 440, Ease.out),
      for (var i = 0; i < 4; i++) Moves.draw('pg-line$i', 140 + i * 70, 260, Ease.out),
      // The corner folds over: it turns down from the top-right edge.
      Tk('pg-fold', const [
        Kf(o: 0, t: Tf(rot: -90, s: .6), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 380),
      Tk('pg-mark', const [Kf(o: 0, t: Tf(y: 6, s: .92)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 460),
      ..._nameIn('pg', 460),
    ],
  ),
];
