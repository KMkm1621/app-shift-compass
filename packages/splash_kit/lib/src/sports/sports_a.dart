// Sports splashes A (variants/spt-a.js) — live scores (8), fantasy sports (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Confident and energetic, never betting: no odds, chips of money, coins or
// "win" cues; no real crests, kits or scores (the only number is the app's
// `sale`); a neutral ring, never one sport's ball. Nothing flashes, no speed
// streaks, overshoot ≤ 1.08, no loops.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the spt-a.js helpers) -------------------------------------

/// spt-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// spt-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// spt-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// spt-a.js `initial(c)`: the brand's first letter, upper case ('S' with no brand).
String _initial(SplashCtx c) {
  final b = (c.a.brand.isEmpty ? 'S' : c.a.brand).trim();
  return b.isEmpty ? '' : b[0].toUpperCase();
}

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]), the tagline (12 px under it) and [after], centred on
/// screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, List<Widget> after = const []}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ...after,
      ]),
    );

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

final List<SplashDef> sportsA = [
  // ===================== LIVE SCORES ===========================================

  // 1 — Ticker Wipe -------------------------------------------------------------
  SplashDef(
    id: 'spt-ticker-wipe',
    cat: 'sports',
    sub: 'livescores',
    name: 'Ticker Wipe',
    line: 'An accent bar wipes across from left to right like a score ticker, uncovering the logo behind it; the name fades in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Matchwire', 'tagline': 'Results the minute they land', 'mark': 'monogram', 'bg': '#0b1420', 'ink': '#f1f5fb', 'accent': '#ff6a3d', 'homeBg': '#f4f7fb', 'homeInk': '#0b1420'},
    build: (c) {
      final art = SizedBox(
        width: 132,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 20, top: 4, child: Part('tw-mark', child: c.mark(size: 88, color: c.ink))),
          Positioned.fill(child: Part('tw-bar', child: _box(132, 96, c.accent, BorderRadius.circular(10)))),
        ]),
      );
      return _col(c, art, pre: 'tw', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) => [
      // One clip track: the bar grows from the left edge, then leaves to the right.
      Tk('tw-bar', [
        Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 10), off: 0, ease: Ease.inOut),
        Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 10), off: .46, ease: Ease.inOut),
        Kf(clip: ClipInset.pct(0, 0, 0, 1, radius: 10), off: 1),
      ], dur: 620, ease: Ease.linear),
      // The logo is uncovered right behind the bar's trailing edge.
      Tk('tw-mark', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 335, ease: Ease.inOut, delay: 285),
      ..._nameIn('tw', 500),
    ],
  ),

  // 2 — Live Dot ----------------------------------------------------------------
  SplashDef(
    id: 'spt-live-dot',
    cat: 'sports',
    sub: 'livescores',
    name: 'Live Dot',
    line: 'A small live dot pops in and sends out one ripple; the ripple opens up the logo where the dot was.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pulsepitch', 'tagline': 'Follow every match, live', 'mark': 'spark', 'bg': '#111520', 'ink': '#ffffff', 'accent': '#ff4d6a', 'homeBg': '#f6f7fb', 'homeInk': '#111520'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 44,
            top: 44,
            child: Part(
              'ld-ring',
              child: Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))),
            ),
          ),
          Positioned(left: 14, top: 14, child: Part('ld-mark', child: c.mark(size: 92, color: c.ink))),
          Positioned(
            left: 50,
            top: 50,
            child: Part('ld-dot', child: Container(width: 20, height: 20, decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'ld', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('ld-dot', const [Kf(t: Tf(s: .5)), Kf(t: Tf(s: 1))], spring: Spring.soft),
      // The dot gives way as the logo opens (one opacity track: in, hold, out).
      Tk('ld-dot', [
        const Kf(o: 0, off: 0),
        const Kf(o: 1, off: .2),
        const Kf(o: 1, off: .62, ease: Ease.exit),
        const Kf(o: 0, off: 1),
      ], dur: 560, ease: Ease.linear),
      // One ripple, once: grows out and fades.
      Tk('ld-ring', [
        const Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        const Kf(o: .7, t: Tf(s: 1.6), off: .18, ease: Ease.out),
        const Kf(o: 0, t: Tf(s: 4.6), off: 1),
      ], dur: 680, ease: Ease.linear, delay: 160),
      Tk('ld-mark', [const Kf(o: 0, clip: ClipCircle(Len.pct(0))), const Kf(o: 1, clip: ClipCircle(Len.pct(.72)))], dur: 520, ease: Ease.out, delay: 220),
      ..._nameIn('ld', 500),
    ],
  ),

  // 3 — Score Flip --------------------------------------------------------------
  SplashDef(
    id: 'spt-score-flip',
    cat: 'sports',
    sub: 'livescores',
    name: 'Score Flip',
    line: 'The two halves of a scoreboard flip tile turn down to show the app’s initial, then the tile gives way to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tallyhall', 'tagline': 'The board, in your pocket', 'mark': 'star', 'bg': '#141414', 'ink': '#f6f2e8', 'accent': '#f5c542', 'homeBg': '#faf8f3', 'homeInk': '#141414'},
    build: (c) {
      final tile = cmix(c.ink, .12, c.bg);
      final letter = Line(_initial(c), SplashFonts.grotesk(size: 76, weight: FontWeight.w700, height: 1, color: c.accent));
      // A half: 88 × 56 at top 0 (top) or 57 (bottom), clipped; inside, the
      // whole 88 × 113 tile face with the letter centred, at top 0 / −57.
      Widget half(String cls, bool top) => Positioned(
            left: 0,
            top: top ? 0 : 57,
            width: 88,
            height: 56,
            child: Part(
              cls,
              origin: top ? Alignment.bottomCenter : Alignment.topCenter,
              child: ClipRRect(
                borderRadius: top ? const BorderRadius.vertical(top: Radius.circular(12)) : const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: ColoredBox(
                  color: tile,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: 0, top: top ? 0 : -57, width: 88, height: 113, child: Center(child: letter)),
                  ]),
                ),
              ),
            ),
          );
      final art = SizedBox(
        width: 120,
        height: 113,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 16,
            top: 0,
            width: 88,
            height: 113,
            // `perspective: 400px` on the tile (origin its centre).
            child: Part('sf-tile', child: Perspective(depth: 400, child: Stack(clipBehavior: Clip.none, children: [half('sf-top', true), half('sf-bot', false)]))),
          ),
          Positioned(left: 12, top: 8, child: Part('sf-mark', child: c.mark(size: 96, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sf', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('sf-top', const [Kf(o: 0, t: Tf(rotX: 80)), Kf(o: 1, t: Tf(rotX: 0))], dur: 260, ease: Ease.out),
      Tk('sf-bot', const [Kf(o: 0, t: Tf(rotX: -80)), Kf(o: 1, t: Tf(rotX: 0))], dur: 260, ease: Ease.out, delay: 140),
      // The tile gives way to the logo (one track: holds, then lifts away).
      Tk('sf-tile', [
        const Kf(o: 1, t: Tf(s: 1), off: 0),
        const Kf(o: 1, t: Tf(s: 1), off: .55, ease: Ease.out),
        const Kf(o: 0, t: Tf(s: .9), off: 1),
      ], dur: 640, ease: Ease.linear),
      Moves.scaleIn('sf-mark', 400, from: .9, dur: 340),
      ..._nameIn('sf', 540),
    ],
  ),

  // 4 — Clock Ring --------------------------------------------------------------
  SplashDef(
    id: 'spt-clock-ring',
    cat: 'sports',
    sub: 'livescores',
    name: 'Clock Ring',
    line: 'The stopwatch crown clicks down and a second hand sweeps one turn, lighting the twelve minute ticks as it passes; the logo pops in at the centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Minutemark', 'tagline': 'Every minute of the match', 'mark': 'monogram', 'bg': '#0d1b16', 'ink': '#eefaf3', 'accent': '#3ee08a', 'homeBg': '#f3faf6', 'homeInk': '#0d1b16'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 184);
      Widget svg(List<SvgShape> shapes) => SvgPaint(viewBox: vb, width: 168, height: 184, shapes: shapes);
      // Twelve ticks round the face, clockwise from 12 o'clock (each point
      // toFixed(1)); the quarters are longer and in the accent.
      SvgShape tick(int i) {
        final a = i * math.pi / 6;
        final q = i % 3 == 0;
        String p(double r) => '${(84 + r * math.sin(a)).toStringAsFixed(1)} ${(100 - r * math.cos(a)).toStringAsFixed(1)}';
        return SvgShape.path('M${p(q ? 54 : 60)}L${p(68)}', stroke: q ? c.accent : c.ink.withValues(alpha: .55), width: q ? 5 : 3);
      }

      final art = SizedBox(
        width: 168,
        height: 184,
        child: Stack(clipBehavior: Clip.none, children: [
          // SVG children move about the SVG's origin (no CSS box): top left.
          Positioned.fill(
            child: Part('cr-crown', origin: Alignment.topLeft, child: svg([SvgShape.rect(72, 0, 24, 10, rx: 5, fill: c.ink), SvgShape.rect(80, 9, 8, 10, fill: c.ink)])),
          ),
          Positioned.fill(
            child: Part('cr-face', origin: Alignment.topLeft, child: svg([SvgShape.circle(84, 100, 78, stroke: c.ink.withValues(alpha: .22), width: 3)])),
          ),
          for (var i = 0; i < 12; i++) Positioned.fill(child: Part('cr-tick$i', origin: Alignment.topLeft, child: svg([tick(i)]))),
          // The hand: 4 × 58 at (82, 44), turning about 50% 56px = the face's centre.
          Positioned(
            left: 82,
            top: 44,
            child: Part('cr-hand', origin: const Alignment(0, 56 / 58 * 2 - 1), child: _box(4, 58, c.accent, BorderRadius.circular(2))),
          ),
          Positioned(left: 50, top: 66, child: Part('cr-mark', child: c.mark(size: 68, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'cr', font: 'sans', size: 46, gap: 24);
    },
    intro: (c) => [
      _fadeIn('cr-face', 0, 240),
      // The crown drops in and clicks down once (one track: in, press, back).
      Tk('cr-crown', const [
        Kf(o: 0, t: Tf(y: -6), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 3), off: .5, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0), off: 1),
      ], dur: 260, ease: Ease.linear),
      // The second hand: one constant turn, then it gives way to the logo.
      Tk('cr-hand', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 360))], dur: 540, ease: Ease.linear, delay: 60),
      Tk('cr-hand', const [
        Kf(o: 0, off: 0),
        Kf(o: 1, off: .06),
        Kf(o: 1, off: .8, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 700, ease: Ease.linear, delay: 60),
      // Each tick lights as the hand passes it (45 ms a tick).
      for (var i = 0; i < 12; i++) _fadeIn('cr-tick$i', 60 + i * 45, 180),
      Moves.scaleIn('cr-mark', 560, from: .6, spring: Spring.pop),
      ..._nameIn('cr', 600),
    ],
  ),

  // 5 — Kick-off Focus ----------------------------------------------------------
  SplashDef(
    id: 'spt-kickoff-focus',
    cat: 'sports',
    sub: 'livescores',
    name: 'Kick-off Focus',
    line: 'The logo sharpens from a soft blur inside a faint centre circle, like a match coming into focus; the name slides up.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kickfold', 'tagline': 'Never miss a kick-off', 'mark': 'monogram', 'bg': '#13241a', 'ink': '#f2f8ef', 'accent': '#c8f04a', 'homeBg': '#f5f9f2', 'homeInk': '#13241a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 176, 176);
      final line = c.ink.withValues(alpha: .16);
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          // The circle scales about the SVG's origin (an SVG child: top left).
          Positioned.fill(
            child: Part('kf-circle', origin: Alignment.topLeft, child: SvgPaint(viewBox: vb, width: 176, height: 176, shapes: [SvgShape.circle(88, 88, 84, stroke: line, width: 2)])),
          ),
          // The half-way line runs past the SVG (overflow visible); no
          // linecap = butt ends.
          Positioned.fill(
            child: Part(
              'kf-half',
              origin: Alignment.topLeft,
              child: SvgPaint(viewBox: vb, width: 176, height: 176, shapes: [SvgShape.path('M-40 88H58M118 88H216', stroke: line, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter)]),
            ),
          ),
          Positioned.fill(child: Center(child: Part('kf-mark', child: c.mark(size: 92, color: c.accent)))),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 26),
          // The name slides up out of a cropped row: inset(-6px -40px -10px -40px).
          ShapeClip(
            const ClipInset(Len(-6), Len(-40), Len(-10), Len(-40)),
            child: Part('kf-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 48))),
          ),
          const SizedBox(height: 12),
          Part('kf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('kf-circle', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 520, ease: Ease.out),
      _fadeIn('kf-half', 60, 420),
      Tk('kf-mark', const [Kf(o: 0, blur: 12, t: Tf(s: 1.06)), Kf(o: 1, blur: 0, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 40),
      Tk('kf-word', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 420),
      _fadeUp('kf-tag', 520, 280, 6),
    ],
  ),

  // 6 — Stat Bars ---------------------------------------------------------------
  SplashDef(
    id: 'spt-stat-bars',
    cat: 'sports',
    sub: 'livescores',
    name: 'Stat Bars',
    line: 'Three thin stat bars grow up to different heights, then fold away into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Statyard', 'tagline': 'Numbers behind every game', 'mark': 'trophy', 'bg': '#0f1830', 'ink': '#eef2ff', 'accent': '#5cc8ff', 'homeBg': '#f4f6fd', 'homeInk': '#0f1830'},
    build: (c) {
      Widget bar(int i, double x, double h) => Positioned(
            left: x,
            bottom: 4,
            child: Part('sb-b$i', origin: Alignment.bottomCenter, child: _box(12, h, c.accent, BorderRadius.circular(6))),
          );
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          bar(0, 28, 56),
          bar(1, 50, 100),
          bar(2, 72, 76),
          Positioned(left: 10, top: 10, child: Part('sb-mark', child: c.mark(size: 92, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sb', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) => [
      // Each bar: one transform track (grow, hold, fold down) and one opacity track.
      for (var i = 0; i < 3; i++)
        Tk('sb-b$i', [
          const Kf(t: Tf(sy: 0), off: 0, ease: Ease.out),
          const Kf(t: Tf(sy: 1), off: .5),
          const Kf(t: Tf(sy: 1), off: .62, ease: Ease.inOut),
          const Kf(t: Tf(sy: .12), off: 1),
        ], dur: 640, ease: Ease.linear, delay: i * 70),
      for (var i = 0; i < 3; i++)
        Tk('sb-b$i', [
          const Kf(o: 0, off: 0),
          const Kf(o: 1, off: .12),
          const Kf(o: 1, off: .7, ease: Ease.exit),
          const Kf(o: 0, off: 1),
        ], dur: 640, ease: Ease.linear, delay: i * 70),
      Moves.scaleIn('sb-mark', 500, from: .9, dur: 360),
      ..._nameIn('sb', 580),
    ],
  ),

  // 7 — Ring Settle -------------------------------------------------------------
  SplashDef(
    id: 'spt-ring-settle',
    cat: 'sports',
    sub: 'livescores',
    name: 'Ring Settle',
    line: 'A ring grows just past its size and settles, with the logo coming to rest inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Arenaloop', 'tagline': 'Your leagues, all in one place', 'mark': 'monogram', 'bg': '#1a0f2e', 'ink': '#f7f2ff', 'accent': '#b98bff', 'homeBg': '#f7f4fd', 'homeInk': '#1a0f2e'},
    build: (c) {
      final art = SizedBox(
        width: 156,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('rs-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 5)))),
          ),
          Positioned.fill(child: Center(child: Part('rs-mark', child: c.mark(size: 84, color: c.ink)))),
        ]),
      );
      return _col(c, art, pre: 'rs', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('rs-ring', [
        const Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
        const Kf(o: 1, t: Tf(s: 1.06), off: .55, ease: Ease.inOut),
        const Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 620, ease: Ease.linear),
      Moves.scaleIn('rs-mark', 220, from: .92, dur: 420),
      ..._nameIn('rs', 480),
    ],
  ),

  // 8 — Score Chip --------------------------------------------------------------
  SplashDef(
    id: 'spt-score-chip',
    cat: 'sports',
    sub: 'livescores',
    name: 'Score Chip',
    line: 'The logo and name come up, then a small chip with the app’s live count slides in under them.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Fixturely', 'tagline': 'Today’s games at a glance', 'mark': 'check', 'bg': '#f3f6f1', 'ink': '#13221a', 'accent': '#1f9d55', 'sale': '3 games live', 'homeBg': '#ffffff', 'homeInk': '#13221a'},
    build: (c) {
      // inline-flex, height 34 (border-box), padding 0 14, border 1.5 px,
      // gap 8, items centred; the Container adds the border to its padding.
      final chip = Builder(
        builder: (context) => Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: cmix(c.ink, .22, transparent), width: cssBorderWidth(context, 1.5)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Part('sc-dot', child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
            const SizedBox(width: 8),
            Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, height: 1, color: c.ink)),
          ]),
        ),
      );
      final art = Part('sc-mark', child: c.mark(size: 80, color: c.accent));
      return _col(c, art, pre: 'sc', font: 'grotesk', size: 46, gap: 24, after: [const SizedBox(height: 20), Part('sc-chip', child: chip)]);
    },
    intro: (c) => [
      Moves.scaleIn('sc-mark', 0, from: .9, spring: Spring.soft),
      ..._nameIn('sc', 200),
      Tk('sc-chip', const [Kf(o: 0, t: Tf(x: -28)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 460),
      Tk('sc-dot', const [Kf(t: Tf(s: .6)), Kf(t: Tf(s: 1))], spring: Spring.soft, delay: 500),
    ],
  ),

  // ===================== FANTASY ===============================================

  // 9 — Card Deal ---------------------------------------------------------------
  SplashDef(
    id: 'spt-card-deal',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Card Deal',
    line: 'Three plain player cards slide up and fan out; the logo lands on the front card.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Draftdeck', 'tagline': 'Build the squad you believe in', 'mark': 'trophy', 'bg': '#151a3d', 'ink': '#f5f6ff', 'accent': '#ffcf4a', 'homeBg': '#f6f6fd', 'homeInk': '#151a3d'},
    build: (c) {
      final back = cmix(c.ink, .16, c.bg);
      // A card: 84 × 116 at (62, 8), radius 14, turning about 50 % 120 %.
      Widget card(String cls, Color bg, [List<Widget> inner = const []]) => Positioned(
            left: 62,
            top: 8,
            child: Part(
              cls,
              origin: const Alignment(0, 1.4),
              child: SizedBox(
                width: 84,
                height: 116,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
                  child: Stack(clipBehavior: Clip.none, children: inner),
                ),
              ),
            ),
          );
      // The front card's inside (a grid, items centred): the 56 px mark with
      // margin-top −12 sits at (116 − 44) / 2 − 12 = 24 from the top, 14 from
      // the left; the line row (left / right 16, bottom 14) holds one 44 × 5
      // bar centred: left 16 + 4 = 20, top 116 − 14 − 5 = 97.
      final front = [
        Positioned(left: 14, top: 24, child: Part('cd-mark', child: c.mark(size: 56, color: c.bg))),
        Positioned(left: 20, top: 97, child: _box(44, 5, c.bg.withValues(alpha: .3), BorderRadius.circular(3))),
      ];
      final art = SizedBox(
        width: 208,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          card('cd-c0', back),
          card('cd-c2', back),
          card('cd-c1', c.accent, front),
        ]),
      );
      return _col(c, art, pre: 'cd', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) {
      Tk deal(String el, double rot, double x, num delay) =>
          Tk(el, [const Kf(o: 0, t: Tf(y: 60)), Kf(o: 1, t: Tf(x: x, rot: rot))], dur: 460, ease: Ease.out, delay: delay);
      return [
        deal('cd-c1', 0, 0, 0),
        deal('cd-c0', -12, -22, 120),
        deal('cd-c2', 12, 22, 170),
        Tk('cd-mark', const [Kf(o: 0, t: Tf(y: -14, s: .92)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 400),
        ..._nameIn('cd', 540),
      ];
    },
  ),

  // 10 — Draft Grid -------------------------------------------------------------
  SplashDef(
    id: 'spt-draft-grid',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Draft Grid',
    line: 'A grid of small squares fills in from the corners like a draft board; the logo appears in the open gap at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Squadgrid', 'tagline': 'Draft day, every week', 'mark': 'trophy', 'bg': '#f4f2ff', 'ink': '#1d1747', 'accent': '#6a4cff', 'homeBg': '#ffffff', 'homeInk': '#1d1747'},
    build: (c) {
      final cells = <Widget>[];
      var i = 0;
      for (final (r, q, pick, _) in _draftCells) {
        // A pick is the accent at full opacity, the rest the ink at .16 (one
        // flat square: its opacity as the colour's alpha).
        cells.add(Positioned(
          left: q * 24.0,
          top: r * 24.0,
          child: Part('dg-cell${i++}', child: _box(16, 16, pick ? c.accent : c.ink.withValues(alpha: .16), BorderRadius.circular(4))),
        ));
      }
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          ...cells,
          Positioned(left: 52, top: 52, child: Part('dg-mark', child: c.mark(size: 56, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'dg', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) => [
      // Outer ring first, inward; each cell eases in (its resting opacity is in its colour).
      for (var i = 0; i < _draftCells.length; i++)
        Tk('dg-cell$i', const [Kf(t: Tf(s: .6), o: 0), Kf(t: Tf(s: 1), o: 1)], dur: 280, ease: Ease.out, delay: _draftCells[i].$4 * 40),
      Moves.scaleIn('dg-mark', 420, from: .9, spring: Spring.soft),
      ..._nameIn('dg', 540),
    ],
  ),
];

/// Draft Grid's cells in DOM order: (row, column, pick, `data-d`) — a 7 × 7
/// grid with the centre 3 × 3 left open; `data-d` = (3 − ring) × 3 +
/// (r + q) % 3, ring the cell's square distance from the centre.
final List<(int, int, bool, int)> _draftCells = () {
  const picks = {'0,1', '1,5', '4,0', '5,6', '6,2', '2,6'};
  final out = <(int, int, bool, int)>[];
  for (var r = 0; r < 7; r++) {
    for (var q = 0; q < 7; q++) {
      if (r >= 2 && r <= 4 && q >= 2 && q <= 4) continue;
      final ring = [(r - 3).abs(), (q - 3).abs()].reduce((a, b) => a > b ? a : b);
      out.add((r, q, picks.contains('$r,$q'), (3 - ring) * 3 + ((r + q) % 3)));
    }
  }
  return out;
}();
