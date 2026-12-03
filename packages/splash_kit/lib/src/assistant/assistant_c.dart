// AI assistant splashes C (variants/ast-c.js) — AI search, AI writing, AI
// coding. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Calm and trustworthy: a highlighter, a pen line, a margin tick, a nib, a
// dial, a page — and for code, abstract bars and drawn braces. Every colour
// comes from the args (bg, ink, accent and mixes).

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

// ---- Local helpers (the ast-c.js helpers) ---------------------------------------

/// ast-c.js `fadeUp` (default 280 ms, dy 6).
Tk _fadeUp(String part, num delay, [int dur = 280, double dy = 6]) => Moves.fadeUp(part, delay, dur, dy);

/// ast-c.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// ast-c.js `blurIn` (default 340 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `mix(a, p, b = var(--sp-bg))`.
Color _mix(SplashCtx c, Color a, double p, [Color? b]) => cmix(a, p / 100, b ?? c.bg);

/// `inOut`: one opacity track that comes in, holds and leaves.
Tk _inOut(String part, num delay, int dur, double a, double b, [double top = 1]) => Tk(
    part,
    [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: top, off: a),
      Kf(o: top, off: b, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, tagGap})`: an object, the name
/// (margin-top [gap]) and the tagline (margin-top 12), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 320), _fadeUp('$pre-tag', d + 80, 260)];

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _disc(double size, Color color) => SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// `.x-clip { padding: 8px 4px 12px; margin: -8px -4px -12px }` wiped by
/// `inset(0 100% 0 0)` → `inset(0)`: the clip box reaches 4 px left / right,
/// 8 up and 12 down of the word. In the word's own px, right = W + 4
/// (`Len(4, 1)`) → −4.
const _wipeFrom = ClipInset(Len(-8), Len(4, 1), Len(-12), Len(-4));
const _wipeTo = ClipInset(Len(-8), Len(-4), Len(-12), Len(-4));

final List<SplashDef> assistantC = [
  // ===================== AI SEARCH ============================================

  // 1 — Highlight Scan -----------------------------------------------------------
  SplashDef(
    id: 'ast-highlight-scan',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Highlight Scan',
    line: 'A highlighter band wipes across under the name, and the name appears just behind its edge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Siftly', 'tagline': 'Find it, then read it', 'mark': 'globe', 'bg': '#f5f3ec', 'ink': '#18212b', 'accent': '#e8b928', 'homeBg': '#fbfaf6', 'homeInk': '#18212b'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('hs-mark', child: c.mark(size: 56, color: c.ink)),
        const SizedBox(height: 28),
        Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: -14,
              right: -14,
              top: 22,
              height: 30,
              child: Part('hs-band', origin: Alignment.centerLeft, child: _box(double.infinity, 30, _mix(c, c.accent, 72), BorderRadius.circular(5)))),
          Part('hs-clip', child: Part('hs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52)))),
        ]),
        const SizedBox(height: 16),
        Part('hs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      _fadeUp('hs-mark', 0, 300, 8),
      Tk('hs-band', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 500, ease: Ease.inOut, delay: 160),
      // The name trails the band's leading edge, left to right.
      Tk('hs-clip', const [Kf(clip: _wipeFrom), Kf(clip: _wipeTo)], dur: 500, ease: Ease.inOut, delay: 230),
      Tk('hs-word', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 230),
      _fadeUp('hs-tag', 620, 260),
    ],
  ),

  // ===================== AI WRITING ===========================================

  // 2 — Ink Line ---------------------------------------------------------------
  SplashDef(
    id: 'ast-ink-line',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Ink Line',
    line: 'One flowing pen line swoops in under where the name will sit and curls at its end; the name fades in over it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Quillory', 'tagline': 'Your words, only smoother', 'mark': 'book', 'bg': '#f8f2e9', 'ink': '#2a2019', 'accent': '#2f5f8f', 'homeBg': '#fcf9f4', 'homeInk': '#2a2019'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 320, 120);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            // The 320 × 120 svg: left 50 %, margin-left −160 (centred on the
            // word), top −34 — so the line runs below the name's baseline.
            Positioned(
              left: 0,
              right: 0,
              top: -34,
              height: 120,
              child: OverflowBox(
                minWidth: 320,
                maxWidth: 320,
                minHeight: 120,
                maxHeight: 120,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: Part.builder('il-line',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                                SvgShape.path('M6 70C40 104 112 106 164 100S258 92 284 102C304 110 314 96 301 89 289 83 281 95 294 103 302 107 310 106 316 102',
                                    stroke: c.accent, width: 3.5),
                              ]))),
                  // An SVG element scales from the viewBox origin
                  // (transform-box: view-box; transform-origin 0 0).
                  Positioned.fill(
                      child: Part('il-dot', origin: Alignment.topLeft, child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(316, 102, 4.5, fill: c.accent)]))),
                ]),
              ),
            ),
            Part('il-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          ]),
          const SizedBox(height: 28),
          Part('il-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Moves.draw('il-line', 0, 640, Ease.inOut),
      Tk('il-dot', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 600),
      Tk('il-word', const [Kf(o: 0, blur: 5), Kf(o: 1, blur: 0)], dur: 380, ease: Ease.out, delay: 400),
      _fadeUp('il-tag', 560, 260),
    ],
  ),

  // 3 — Cross Out --------------------------------------------------------------
  SplashDef(
    id: 'ast-cross-out',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Cross Out',
    line: 'A plain word is struck through and dims, a better word fades in beside it, then the name lands below.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Betterword',
      'tagline': 'Say it the way you mean it',
      'mark': 'book',
      'bg': '#1e1b27',
      'ink': '#f3efe7',
      'accent': '#ff8d5e',
      'homeBg': '#f8f6f2',
      'homeInk': '#1e1b27',
      'categories': ['good', 'vivid'],
    },
    build: (c) {
      final w = c.a.wordsOr(2, const ['good', 'vivid']);
      final row = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Part('co-old',
            child: Stack(clipBehavior: Clip.none, children: [
              Line(w[0], SplashFonts.sans(size: 22, weight: FontWeight.w500, color: c.muted, height: 1)),
              // top 52 % of the 22 px line, margin-top −1.5.
              Positioned(
                  left: -4,
                  right: -4,
                  top: .52 * 22 - 1.5,
                  height: 3,
                  child: Part('co-strike', origin: Alignment.centerLeft, child: _box(double.infinity, 3, c.accent, BorderRadius.circular(2)))),
            ])),
        // gap: 18px.
        Padding(
          padding: const EdgeInsets.only(left: 18),
          child: Part('co-new', child: Line(w[1], SplashFonts.display(size: 26, weight: FontWeight.w600, color: c.accent, height: 1))),
        ),
      ]);
      return _col(c, row, pre: 'co', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) {
      final w = c.a.wordsOr(2, const ['good', 'vivid']);
      // (co-new.offsetWidth + 18) / 2: the plain word starts centred alone.
      final dx = (jsRound(SplashFonts.measure(w[1], size: 26, weight: FontWeight.w600)) + 18) / 2;
      return [
        // The plain word: in, held while the line strikes it, then dimmed (one track).
        Tk('co-old', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .3),
          Kf(o: 1, off: .62, ease: Ease.out),
          Kf(o: .45, off: 1),
        ], dur: 640, ease: Ease.linear),
        // It starts alone in the centre, then steps aside to make room for the better word.
        Tk('co-old', [Kf(t: Tf(x: dx)), const Kf(t: Tf())], dur: 340, ease: Ease.out, delay: 340),
        Tk('co-strike', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 240, ease: Ease.inOut, delay: 170),
        _blurIn('co-new', 380, 300, 6),
        ..._nameIn('co', 500),
      ];
    },
  ),

  // 4 — Margin Tick ------------------------------------------------------------
  SplashDef(
    id: 'ast-margin-tick',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Margin Tick',
    line: 'A page with a margin line and a few grey lines appears; a pencil tick draws in the margin beside one line, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Marginly', 'tagline': 'A second read, every time', 'mark': 'check', 'bg': '#edf1e9', 'ink': '#1f2b23', 'accent': '#cf4630', 'homeBg': '#f7f9f5', 'homeInk': '#1f2b23'},
    build: (c) {
      const ws = [118.0, 98.0, 124.0, 70.0];
      final art = Part('mt-page',
          child: SizedBox(
            width: 200,
            height: 132,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: _mix(c, c.ink, 3), borderRadius: BorderRadius.circular(14)))),
              Positioned.fill(child: InsetShadow(color: _mix(c, c.ink, 16), spread: 2, radius: 14)),
              Positioned(
                  left: 42, top: 12, width: 2, height: 108, child: Part('mt-margin', origin: Alignment.topCenter, child: _box(2, 108, _mix(c, c.accent, 50), BorderRadius.circular(1)))),
              for (var i = 0; i < ws.length; i++)
                Positioned(
                    left: 58,
                    top: 26 + i * 24.0,
                    width: ws[i],
                    height: 8,
                    child: Part('mt-bar$i', origin: Alignment.centerLeft, child: _box(ws[i], 8, _mix(c, c.ink, 18), BorderRadius.circular(4)))),
              Positioned.fill(
                  child: Part.builder('mt-tick',
                      builder: (_, v) => SvgPaint(
                          viewBox: const Rect.fromLTWH(0, 0, 200, 132), draw: v.draw, shapes: [SvgShape.path('M13 50 21 58 34 40', stroke: c.accent, width: 4.5)]))),
            ]),
          ));
      return _col(c, art, pre: 'mt', size: 50, gap: 32);
    },
    intro: (c) => [
      Tk('mt-page', const [Kf(o: 0, t: Tf(y: 8, s: .97)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('mt-margin', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: 90),
      for (var i = 0; i < 4; i++) Tk('mt-bar$i', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 130 + i * 45),
      Moves.draw('mt-tick', 390, 230, Ease.out),
      ..._nameIn('mt', 560),
    ],
  ),

  // 5 — Paragraph Lines --------------------------------------------------------
  SplashDef(
    id: 'ast-paragraph-lines',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Paragraph Lines',
    line: 'Three grey line bars grow left to right like a paragraph; the top bar gives way to the name and the next to the tagline.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Paraline', 'tagline': 'Drafts that read clean', 'mark': 'book', 'bg': '#fbfaf6', 'ink': '#1b1d23', 'accent': '#3c64e8', 'homeBg': '#ffffff', 'homeInk': '#1b1d23'},
    build: (c) {
      // left: 50 %; margin-left: −115 — every bar starts 115 px left of the
      // column's centre (a 230 px box centred on it, the bar at its left).
      Widget bar(String part, double top, double w, double h, Color color) => Positioned(
            left: 0,
            right: 0,
            top: top,
            height: h,
            child: OverflowBox(
              minWidth: 230,
              maxWidth: 230,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Part(part, origin: Alignment.centerLeft, child: _box(w, h, color, BorderRadius.circular(h / 2))),
              ),
            ),
          );
      return Center(
        child: Stack(clipBehavior: Clip.none, children: [
          bar('pl-1', 19, 230, 16, _mix(c, c.ink, 14)),
          bar('pl-2', 73, 190, 10, _mix(c, c.ink, 12)),
          bar('pl-3', 104, 140, 10, _mix(c, c.ink, 12)),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Part('pl-clip', child: Part('pl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54)))),
            const SizedBox(height: 14),
            Part('pl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ]),
      );
    },
    intro: (c) {
      Tk grow(String part, int delay) => Tk(part, const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 380, ease: Ease.out, delay: delay);
      return [
        grow('pl-1', 0), grow('pl-2', 70), grow('pl-3', 140),
        // Each bar: in, hold, then gives way (one opacity track each).
        _inOut('pl-1', 0, 640, .12, .62),
        _inOut('pl-2', 70, 700, .12, .7),
        _inOut('pl-3', 140, 600, .14, .66),
        // The top bar turns into the name: revealed left to right in its place.
        Tk('pl-clip', const [Kf(clip: _wipeFrom), Kf(clip: _wipeTo)], dur: 420, ease: Ease.inOut, delay: 360),
        Tk('pl-word', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 360),
        _fadeUp('pl-tag', 580, 260, 4),
      ];
    },
  ),

  // 6 — Nib Drop ---------------------------------------------------------------
  SplashDef(
    id: 'ast-nib-drop',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Nib Drop',
    line: 'A pen nib drops into place and a small pool of ink spreads out from its tip; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nibwell', 'tagline': 'Write with a steady hand', 'mark': 'book', 'bg': '#142229', 'ink': '#eef3f0', 'accent': '#e8b24a', 'homeBg': '#f5f8f6', 'homeInk': '#142229'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 10, top: 94, width: 100, height: 24, child: Part('nd-ring', child: InsetShadow(color: c.accent, spread: 1.5, oval: true))),
          Positioned(
              left: 30,
              top: 100,
              width: 60,
              height: 12,
              child: Part('nd-pool',
                  child: DecoratedBox(decoration: BoxDecoration(color: _mix(c, c.accent, 78), borderRadius: const BorderRadius.all(Radius.elliptical(30, 6)))))),
          Positioned(
            left: 28,
            top: 0,
            width: 64,
            height: 100,
            child: Part('nd-nib',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 64, 100), shapes: [
                  SvgShape.path('M32 100 10 54C6 44 8 32 16 22L20 6H44L48 22C56 32 58 44 54 54Z', fill: c.accent),
                  SvgShape.path('M18 22H46', stroke: c.bg, width: 2.5),
                  SvgShape.path('M32 94V50', stroke: c.bg, width: 2.5),
                  SvgShape.circle(32, 45, 5, fill: c.bg),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'nd', size: 50, gap: 26);
    },
    intro: (c) => [
      Tk('nd-nib', const [Kf(o: 0, t: Tf(y: -64)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      Tk('nd-pool', const [Kf(o: 0, t: Tf(sx: .15, sy: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 330),
      Tk('nd-ring', const [
        Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
        Kf(o: .55, t: Tf(s: .8), off: .35, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.15), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 360),
      ..._nameIn('nd', 520),
    ],
  ),

  // 7 — Tone Dial --------------------------------------------------------------
  SplashDef(
    id: 'ast-tone-dial',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Tone Dial',
    line: 'A small arc gauge with three tone words as ticks; its needle sweeps from the left and settles on the middle one.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Tuneprose',
      'tagline': 'Find the tone that fits',
      'mark': 'book',
      'bg': '#f3eef8',
      'ink': '#251c33',
      'accent': '#7440cf',
      'homeBg': '#faf8fc',
      'homeInk': '#251c33',
      'categories': ['Breezy', 'Just right', 'Formal'],
    },
    build: (c) {
      final w = c.a.wordsOr(3, const ['Breezy', 'Just right', 'Formal']);
      const cx = 130.0, cy = 124.0;
      (double, double) pt(double deg, double r) => (cx + math.cos(deg * math.pi / 180) * r, cy - math.sin(deg * math.pi / 180) * r);
      const angs = [150.0, 90.0, 30.0];
      const vb = Rect.fromLTWH(0, 0, 260, 136);
      const arc = 'M46 124A84 84 0 0 1 214 124';
      final tickColor = c.ink.withValues(alpha: c.ink.a * .42);
      final ticks = [
        for (final a in angs)
          () {
            final (x1, y1) = pt(a, 96);
            final (x2, y2) = pt(a, 104);
            return SvgShape.path('M${toFixed(x1, 1)} ${toFixed(y1, 1)}L${toFixed(x2, 1)} ${toFixed(y2, 1)}', stroke: tickColor, width: 3);
          }(),
      ];
      final label = SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.muted, height: 16 / 13);
      Widget lab(int i) {
        final (x, y) = pt(angs[i], i == 1 ? 122 : 134);
        // left x, top y − 8, width 0, the word centred on x.
        return Positioned(
          left: toFixed(x, 1),
          top: toFixed(y - 8, 1),
          width: 0,
          height: 16,
          child: Part('td-l$i',
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                child: i == 1 ? Part.builder('td-on', builder: (_, v) => Line(w[i], label.copyWith(color: v.color ?? c.muted))) : Line(w[i], label),
              )),
        );
      }

      final art = SizedBox(
        width: 260,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('td-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(arc, stroke: c.ink.withValues(alpha: c.ink.a * .13), width: 10)]))),
          Positioned.fill(
              child: Part.builder('td-arc',
                  builder: (_, v) =>
                      SvgPaint(viewBox: vb, shapes: [SvgShape.path(arc, stroke: c.accent, width: 10, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1)]))),
          Positioned.fill(child: Part('td-ticks', child: SvgPaint(viewBox: vb, shapes: ticks))),
          for (var i = 0; i < 3; i++) lab(i),
          // transform-origin 2.5px 62px of the 5 × 64 needle.
          Positioned(
              left: 127.5,
              top: 62,
              width: 5,
              height: 64,
              child: Part('td-needle', origin: const Alignment(0, 62 / 64 * 2 - 1), child: _box(5, 64, c.ink, BorderRadius.circular(3)))),
          Positioned(left: 121, top: 115, width: 18, height: 18, child: Part('td-hub', child: _disc(18, c.ink))),
        ]),
      );
      return _col(c, art, pre: 'td', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      final sweep = Ease.cb(.3, .6, .3, 1);
      return [
        _fadeIn('td-track', 0, 260),
        _fadeIn('td-ticks', 50, 280),
        for (var i = 0; i < 3; i++) _fadeUp('td-l$i', 80 + i * 50, 260, 4),
        Tk('td-hub', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 60),
        _fadeIn('td-needle', 80, 160),
        // Sweep from the left, a hair past the middle, back to "just right".
        Tk('td-needle', [
          Kf(t: const Tf(rot: -90), off: 0, ease: sweep),
          const Kf(t: Tf(rot: 7), off: .74, ease: Ease.inOut),
          const Kf(t: Tf(rot: 0), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 120),
        Moves.dashMove('td-arc', 1.02, .5, 120, 520, sweep),
        Tk('td-on', [Kf(color: c.muted), Kf(color: c.accent)], dur: 220, ease: Ease.out, delay: 560),
        ..._nameIn('td', 520),
      ];
    },
  ),

  // 8 — Page Unfold ------------------------------------------------------------
  SplashDef(
    id: 'ast-page-unfold',
    cat: 'assistant',
    sub: 'aiwrite',
    name: 'Page Unfold',
    line: 'A page with a big folded-over corner unfolds flat, uncovering the name and tagline written on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Openleaf', 'tagline': 'Every draft, freshly turned', 'mark': 'book', 'bg': '#1f3838', 'ink': '#f6f1e6', 'accent': '#ef9f5a', 'homeBg': '#f7f7f3', 'homeInk': '#1f3838'},
    build: (c) {
      // The name stays on its page (data-fit): a long one is set smaller
      // (the page can't grow past the screen) — fitTo(pu-word, 298).
      final size = fitTo(SplashFonts.measure(c.a.brand, size: 46, weight: FontWeight.w600, ls: -.02), 46, 298);
      return Center(
        child: Part('pu-page',
            child: Stack(children: [
              Container(
                constraints: const BoxConstraints(minWidth: 250, maxWidth: 358),
                padding: const EdgeInsets.fromLTRB(30, 40, 30, 36),
                decoration: BoxDecoration(color: _mix(c, c.ink, 10), borderRadius: BorderRadius.circular(16)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('pu-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
                  const SizedBox(height: 12),
                  // .sp-tag wraps (no nowrap): a tagline wider than the page's 298 px
                  // text area (358 − 2 × 30) goes onto a second line, centred.
                  Part('pu-tag', child: Text(c.a.tagline, textAlign: TextAlign.center, style: SplashFonts.tag(_mix(c, c.ink, 80)))),
                ]),
              ),
              Positioned.fill(
                  child: Part('pu-flap', child: DecoratedBox(decoration: BoxDecoration(color: _mix(c, c.accent, 82), borderRadius: BorderRadius.circular(16))))),
            ])),
      );
    },
    intro: (c) {
      ClipPoly page(double fx, double fy) => ClipPoly.pct([(0, 0), (1, 0), (1, 1 - fy), (1 - fx, 1), (0, 1)]);
      ClipPoly flap(double fx, double fy) => ClipPoly.pct([(1 - fx, 1), (1, 1 - fy), (1 - fx, 1 - fy)]);
      return [
        Tk('pu-page', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        // The corner folds back: page and flap clip together (one track each).
        Tk('pu-page', [Kf(clip: page(.72, .84)), Kf(clip: page(0, 0))], dur: 600, ease: Ease.inOut, delay: 140),
        Tk('pu-flap', [Kf(clip: flap(.72, .84)), Kf(clip: flap(0, 0))], dur: 600, ease: Ease.inOut, delay: 140),
        // Flat at last: the flap is gone (its own opacity track; the page hides it on frame 0).
        Tk('pu-flap', const [Kf(o: 1, off: 0), Kf(o: 1, off: .8, ease: Ease.out), Kf(o: 0, off: 1)], dur: 600, ease: Ease.linear, delay: 140),
        Tk('pu-word', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 420),
        _fadeUp('pu-tag', 520, 260, 4),
      ];
    },
  ),

  // ===================== AI CODING ============================================

  // 9 — Ghost Accept -----------------------------------------------------------
  SplashDef(
    id: 'ast-ghost-accept',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Ghost Accept',
    line: 'Abstract code bars; after a blinking caret a faint ghost bar appears, then fills solid in the accent as the caret steps past it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tabwise', 'tagline': 'Suggestions you can take', 'mark': 'monogram', 'bg': '#0f1519', 'ink': '#e6eef2', 'accent': '#4fd2a6', 'homeBg': '#f4f7f8', 'homeInk': '#0f1519'},
    build: (c) {
      Widget b(double x, double y, double w, Color color) => Positioned(left: x, top: y, width: w, height: 10, child: _box(w, 10, color, BorderRadius.circular(5)));
      // The row divs are static blocks with only absolute bars in them: the
      // whole 200 px art is their containing block.
      Widget row(String part, List<Widget> bars) => Positioned.fill(child: Part(part, child: Stack(clipBehavior: Clip.none, children: bars)));
      final art = SizedBox(
        width: 200,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          row('ga-r0', [b(0, 6, 40, _mix(c, c.ink, 42)), b(48, 6, 70, _mix(c, c.accent, 45))]),
          row('ga-r1', [b(20, 40, 44, _mix(c, c.ink, 42))]),
          Positioned(left: 72, top: 40, width: 124, height: 10, child: Part('ga-ghost', child: _box(124, 10, _mix(c, c.ink, 16), BorderRadius.circular(5)))),
          Positioned(left: 72, top: 40, width: 124, height: 10, child: Part('ga-solid', child: _box(124, 10, c.accent, BorderRadius.circular(5)))),
          Positioned(left: 66, top: 33, width: 2.5, height: 24, child: Part('ga-caret', child: _box(2.5, 24, c.ink, BorderRadius.circular(1)))),
          row('ga-r2', [b(0, 74, 30, _mix(c, c.ink, 30)), b(38, 74, 86, _mix(c, c.ink, 22))]),
        ]),
      );
      return _col(c, art, pre: 'ga', font: 'grotesk', size: 48, gap: 34);
    },
    intro: (c) => [
      _fadeUp('ga-r0', 0, 260, 4),
      _fadeUp('ga-r1', 40, 260, 4),
      _fadeUp('ga-r2', 80, 260, 4),
      // Caret: shows, blinks twice, then holds.
      Tk('ga-caret', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .1),
        Kf(o: 1, off: .3, ease: Ease.exit),
        Kf(o: 0, off: .4),
        Kf(o: 0, off: .48, ease: Ease.out),
        Kf(o: 1, off: .58),
        Kf(o: 1, off: .74, ease: Ease.exit),
        Kf(o: 0, off: .82),
        Kf(o: 0, off: .88, ease: Ease.out),
        Kf(o: 1, off: 1),
      ], dur: 460, ease: Ease.linear, delay: 40),
      Tk('ga-ghost', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 200),
      // Accept: the ghost fills solid left to right as the caret steps to its end.
      Tk('ga-solid', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 5)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 5))], dur: 320, ease: Ease.inOut, delay: 500),
      Tk('ga-caret', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 132))], dur: 320, ease: Ease.inOut, delay: 500),
      ..._nameIn('ga', 560),
    ],
  ),

  // 10 — Bracket Clasp ---------------------------------------------------------
  SplashDef(
    id: 'ast-bracket-clasp',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Bracket Clasp',
    line: 'Two drawn curly braces slide in from the sides and close around the logo, which gives a small nudge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clasply', 'tagline': 'A careful pair for your code', 'mark': 'monogram', 'bg': '#f1f3f8', 'ink': '#141a2c', 'accent': '#d2386c', 'homeBg': '#f9fafc', 'homeInk': '#141a2c'},
    build: (c) {
      Widget brace(String part, double x, bool flip) {
        final svg = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 28, 88), shapes: [
          SvgShape.path('M24 4C13 4 12 10 12 20V34C12 40 9 44 4 44 9 44 12 48 12 54V68C12 78 13 84 24 84', stroke: c.accent, width: 5),
        ]);
        // scaleX(-1) about the svg's centre.
        return Positioned(left: x, top: 0, width: 28, height: 88, child: Part(part, child: flip ? Transform.flip(flipX: true, child: svg) : svg));
      }

      final art = SizedBox(
        width: 180,
        height: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          brace('bc-l', 20, false),
          brace('bc-r', 132, true),
          Positioned(left: 58, top: 12, child: Part('bc-nudge', child: Part('bc-mark', child: c.mark(size: 64, color: c.ink)))),
        ]),
      );
      return _col(c, art, pre: 'bc', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('bc-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out),
      Tk('bc-l', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out, delay: 140),
      Tk('bc-r', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out, delay: 180),
      Tk('bc-l', const [Kf(t: Tf(x: -64)), Kf(t: Tf())], spring: Spring.snappy, delay: 140),
      Tk('bc-r', const [Kf(t: Tf(x: 64)), Kf(t: Tf())], spring: Spring.snappy, delay: 180),
      // The clasp: the logo gives once as the braces close.
      Tk('bc-nudge', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(s: .93), off: .35, ease: Ease.out),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 320, ease: Ease.linear, delay: 340),
      ..._nameIn('bc', 480),
    ],
  ),
];
