// Pets splashes C (variants/pet-c.js) — walking & sitting, grooming, pet
// supplies. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Pets are warm, steady and optimistic: grooming may be playful, sitting stays
// calm. Paws, hearts and bags are simple marks, never animal drawings; no
// cages, bars or medical cues; overshoot ≤ 1.1, nothing loops or flashes.
// Every object is drawn flat in the args colours.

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

// ---- Local helpers (the pet-c.js helpers) -----------------------------------

/// pet-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pet-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pet-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// pet-c.js `grow`: opacity 0 → 1 and scale [from] → none (default 360 ms, .92).
Tk _grow(String part, num delay, [int dur = 360, double from = .92]) =>
    Tk(part, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, word})`: an object, the name
/// (margin-top [gap], or [word] in its place) and the tagline 12 px under
/// it, centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? word}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        if (word != null) word else ...[
          SizedBox(height: gap),
          Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        ],
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name sharpens up 8 px (380 ms), the tagline
/// rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `twinkle`: a small four-point sparkle (16 × 16 box).
const String _twinkle = 'M8 0C8.9 5 11 7.1 16 8 11 8.9 8.9 11 8 16 7.1 11 5 8.9 0 8 5 7.1 7.1 5 8 0Z';

const Color _white = Color(0xFFFFFFFF);

/// `bubble(cls, x, y, s)`: a soap bubble [s] px across — a 2.5 px accent
/// ring over radial-gradient(circle at 32% 30%, white 75% 0 13%, accent 12%
/// 14%), the gradient on the padding box (the border covers the rest).
Widget _bubble(SplashCtx c, double s) => SizedBox(
      width: s,
      height: s,
      child: Stack(fit: StackFit.expand, children: [
        Padding(
          padding: const EdgeInsets.all(2.5),
          child: ClipOval(
            child: RadialGlow.circleAt(
              colors: [_white.withValues(alpha: .75), _white.withValues(alpha: .75), c.accent.withValues(alpha: .12), c.accent.withValues(alpha: .12)],
              stops: const [0, .13, .14, 1],
              at: const Offset(.32, .30),
              premul: true,
            ),
          ),
        ),
        DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2.5))),
      ]),
    );

/// A positioned [_bubble] wrapped in its part.
Widget _bubbleAt(SplashCtx c, String part, double x, double y, double s) => Positioned(left: x, top: y, child: Part(part, child: _bubble(c, s)));

final List<SplashDef> petsC = [
  // ===================== WALKING & SITTING ====================================

  // 1 — Roof Pop ---------------------------------------------------------------
  SplashDef(
    id: 'pet-roof-pop',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Roof Pop',
    line: 'The paw settles first, then a roof outline pops in over it: a place to stay while you are away.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pawstead', 'tagline': 'Sitters who feel like home', 'mark': 'paw', 'bg': '#1f3d3a', 'ink': '#f4fbf7', 'accent': '#f6b85a', 'homeBg': '#f6faf8', 'homeInk': '#1f3d3a'},
    build: (c) {
      final art = SizedBox(
        width: 170,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin 85px 64px of the 170 × 150 box.
          Positioned.fill(
            child: Part('rp-roof',
                origin: const Alignment(0, 64 / 150 * 2 - 1),
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 170, 150),
                  width: 170,
                  height: 150,
                  shapes: [SvgShape.path('M14 66 85 12 156 66', stroke: c.accent, width: 9)],
                )),
          ),
          Positioned(left: 43, top: 62, child: Part('rp-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rp', size: 50, gap: 22);
    },
    intro: (c) => [
      _fadeUp('rp-mark', 0, 360, 8),
      Tk('rp-roof', const [Kf(o: 0, t: Tf(y: 10, s: .86)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 190),
      ..._nameIn('rp', 430),
    ],
  ),

  // 2 — Sun Arc ----------------------------------------------------------------
  SplashDef(
    id: 'pet-sun-arc',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Sun Arc',
    line: 'A morning sun climbs along a faint arc over the paw and comes to rest at the top, above the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Morningtrot', 'tagline': 'Walks that start the day right', 'mark': 'paw', 'bg': '#fff4e4', 'ink': '#2b2116', 'accent': '#f08a24', 'homeBg': '#fffaf3', 'homeInk': '#2b2116'},
    build: (c) {
      final art = SizedBox(
        width: 260,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('sa-arc',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 260, 150),
                      width: 260,
                      height: 150,
                      draw: v.draw,
                      shapes: [SvgShape.path('M20 140A110 110 0 0 1 240 140', stroke: c.ink.withValues(alpha: .22), width: 4)],
                    )),
          ),
          // The arm turns about the arc's centre (transform-origin 130px 140px).
          Positioned.fill(
            child: Part('sa-arm',
                origin: const Alignment(0, 140 / 150 * 2 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 110,
                    top: 10,
                    child: Part('sa-sun',
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.accent,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: c.accent.withValues(alpha: .22), spreadRadius: 8)],
                          ),
                        )),
                  ),
                ])),
          ),
          Positioned(left: 100, top: 76, child: Part('sa-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sa', size: 46, gap: 24);
    },
    intro: (c) => [
      Moves.draw('sa-arc', 0, 520, Ease.out),
      _fadeIn('sa-sun', 40, 240),
      // The sun climbs from low on the left to the top of the arc.
      Tk('sa-arm', const [Kf(t: Tf(rot: -80)), Kf(t: Tf(rot: 0))], dur: 760, ease: Ease.out, delay: 40),
      _fadeUp('sa-mark', 220, 340, 8),
      ..._nameIn('sa', 470),
    ],
  ),

  // ===================== GROOMING =============================================

  // 3 — Bubble Pop -------------------------------------------------------------
  SplashDef(
    id: 'pet-bubble-pop',
    cat: 'pets',
    sub: 'grooming',
    name: 'Bubble Pop',
    line: 'Three soap bubbles grow in one after another; the big middle one opens and leaves the paw where it was.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lathertail', 'tagline': 'Bath day, booked', 'mark': 'paw', 'bg': '#e8f4fb', 'ink': '#123247', 'accent': '#2f8fc9', 'homeBg': '#f5fafd', 'homeInk': '#123247'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          _bubbleAt(c, 'bp-s0', 8, 82, 44),
          _bubbleAt(c, 'bp-s1', 176, 60, 34),
          _bubbleAt(c, 'bp-big', 55, 10, 120),
          Positioned(left: 75, top: 30, child: Part('bp-mark', child: c.mark(size: 80, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bp', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('bp-s0', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], spring: Spring.soft),
      Tk('bp-s1', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 90),
      // The big bubble grows in, holds a beat, then opens: widens and fades.
      Tk('bp-big', const [
        Kf(o: 0, t: Tf(s: .55), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .42),
        Kf(o: 1, t: Tf(s: 1), off: .55, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.22), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 160),
      Tk('bp-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 470),
      ..._nameIn('bp', 520),
    ],
  ),

  // 4 — Comb Sweep -------------------------------------------------------------
  SplashDef(
    id: 'pet-comb-sweep',
    cat: 'pets',
    sub: 'grooming',
    name: 'Comb Sweep',
    line: 'A comb glides once across the name, combing it into view letter by letter, then lifts away.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tidycoat', 'tagline': 'Neat coats, calm pets', 'mark': 'spark', 'bg': '#f6efe7', 'ink': '#2d2019', 'accent': '#b5562f', 'homeBg': '#fbf8f4', 'homeInk': '#2d2019'},
    build: (c) {
      final comb = SvgPaint(
        viewBox: const Rect.fromLTWH(0, 0, 110, 56),
        width: 110,
        height: 56,
        shapes: [
          SvgShape.rect(0, 2, 110, 15, rx: 7.5, fill: c.accent),
          for (var i = 0; i < 11; i++) SvgShape.path('M${6 + i * 9.8} 16L${6 + i * 9.8} 52', stroke: c.accent, width: 4),
        ],
      );
      // The word box is the name's own width (a grid item, centred); the
      // track spans it (inset -10px 0) and moves by its own width.
      final word = Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Stack(clipBehavior: Clip.none, children: [
          Part('cs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          Positioned(
            left: 0,
            right: 0,
            top: -10,
            bottom: -10,
            child: Part('cs-track',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: -55, top: 6, child: Part('cs-comb', child: comb)),
                ])),
          ),
        ]),
      );
      final art = Part('cs-mark', child: c.mark(size: 62, color: c.accent));
      return _col(c, art, pre: 'cs', word: word);
    },
    intro: (c) => [
      _grow('cs-mark', 0, 340),
      // The comb crosses the name's width; the name is revealed right behind it.
      Tk('cs-track', const [Kf(t: Tf(xp: 0)), Kf(t: Tf(xp: 1))], dur: 600, ease: Ease.inOut, delay: 140),
      Tk('cs-comb', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .16),
        Kf(o: 1, off: .8, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 700, ease: Ease.linear, delay: 140),
      Tk('cs-word', const [
        Kf(clip: ClipInset(Len(-12), Len.pct(1), Len(-12), Len(0))),
        Kf(clip: ClipInset(Len(-12), Len.pct(0), Len(-12), Len(0))),
      ], dur: 600, ease: Ease.inOut, delay: 140),
      _fadeUp('cs-tag', 660, 300, 6),
    ],
  ),

  // 5 — Snip -------------------------------------------------------------------
  SplashDef(
    id: 'pet-snip',
    cat: 'pets',
    sub: 'grooming',
    name: 'Snip',
    line: 'Two scissor blades draw open, close once with a neat snip, and the name appears right at the snip.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Snipsy', 'tagline': 'Haircuts for every coat', 'mark': 'spark', 'bg': '#21183a', 'ink': '#fbf6ff', 'accent': '#ff9bd2', 'homeBg': '#fbf8ff', 'homeInk': '#21183a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 136);
      // One `.sn-line` (a draw-on part) in its own SVG layer.
      Widget line(int i, SvgShape Function() shape) => Positioned.fill(
            child: Part.builder('sn-line$i', builder: (_, v) => SvgPaint(viewBox: vb, width: 140, height: 136, draw: v.draw, shapes: [shape()])),
          );
      // `blade(cls, side)`: m mirrors the second blade; the circle keeps
      // SVG's own butt caps (no stroke-linecap on it).
      Widget blade(String cls, int side, int first) {
        final m = side < 0 ? 1 : -1;
        return Positioned.fill(
          child: Part(cls,
              origin: const Alignment(0, 74 / 136 * 2 - 1), // transform-origin 70px 74px
              child: Stack(clipBehavior: Clip.none, children: [
                line(first, () => SvgShape.path('M${70 + m * 16} 104 L70 74 Q${70 - m * 9} 40 70 6', stroke: c.accent, width: 6)),
                line(first + 1, () => SvgShape.circle(70 + m * 22.0, 116, 12, stroke: c.accent, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter)),
              ])),
        );
      }

      final art = SizedBox(
        width: 140,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          blade('sn-a', -1, 0),
          blade('sn-b', 1, 2),
          Positioned(
            left: 65,
            top: 69,
            child: Part('sn-pin', child: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle))),
          ),
        ]),
      );
      return _col(c, art, pre: 'sn', font: 'grotesk', size: 52, gap: 24);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Moves.draw('sn-line$i', i * 50, 400, Ease.out),
      // Held open while drawing, then one snip to closed.
      Tk('sn-a', const [Kf(t: Tf(rot: -17)), Kf(t: Tf(rot: 0))], dur: 220, ease: Ease.out, delay: 470),
      Tk('sn-b', const [Kf(t: Tf(rot: 17)), Kf(t: Tf(rot: 0))], dur: 220, ease: Ease.out, delay: 470),
      _fadeIn('sn-pin', 200, 240),
      Tk('sn-word', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 600),
      _fadeUp('sn-tag', 690, 290, 6),
    ],
  ),

  // 6 — Sparkle Clean ----------------------------------------------------------
  SplashDef(
    id: 'pet-sparkle-clean',
    cat: 'pets',
    sub: 'grooming',
    name: 'Sparkle Clean',
    line: 'The paw appears and small stars pop around it one by one, then fade, like a fresh, clean coat.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glossmutt', 'tagline': 'Bath, brush and a fresh finish', 'mark': 'paw', 'bg': '#eef6f2', 'ink': '#14332a', 'accent': '#21a37a', 'homeBg': '#f7fbf9', 'homeInk': '#14332a'},
    build: (c) {
      const pts = [(-78.0, -40.0, 22.0), (70.0, -62.0, 16.0), (86.0, 22.0, 20.0), (-60.0, 58.0, 14.0), (8.0, -88.0, 13.0), (-96.0, 6.0, 12.0)];
      final art = SizedBox(
        width: 220,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 62, top: 52, child: Part('sc-mark', child: c.mark(size: 96, color: c.ink))),
          for (var i = 0; i < pts.length; i++)
            Positioned(
              left: 110 + pts[i].$1 - pts[i].$3 / 2,
              top: 100 + pts[i].$2 - pts[i].$3 / 2,
              child: Part('sc-star$i',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 16, 16), width: pts[i].$3, height: pts[i].$3, shapes: [SvgShape.path(_twinkle, fill: c.accent)])),
            ),
        ]),
      );
      return _col(c, art, pre: 'sc', size: 48, gap: 14);
    },
    intro: (c) => [
      _grow('sc-mark', 0, 380, .9),
      for (var i = 0; i < 6; i++)
        Tk('sc-star$i', const [
          Kf(o: 0, t: Tf(s: .4, rot: -30), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1, rot: 0), off: .4),
          Kf(o: 1, t: Tf(s: 1, rot: 0), off: .6, ease: Ease.out),
          Kf(o: 0, t: Tf(s: .8, rot: 10), off: 1),
        ], dur: 460, ease: Ease.linear, delay: 150 + i * 65),
      ..._nameIn('sc', 460),
    ],
  ),

  // 7 — Towel Unfold -----------------------------------------------------------
  SplashDef(
    id: 'pet-towel-unfold',
    cat: 'pets',
    sub: 'grooming',
    name: 'Towel Unfold',
    line: 'A soft striped towel unfolds from its middle out to both sides, and the heart settles on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fluffnest', 'tagline': 'Soft towels, happy tails', 'mark': 'heart', 'bg': '#fbeee8', 'ink': '#3b1d17', 'accent': '#d9684b', 'homeBg': '#fdf8f5', 'homeInk': '#3b1d17'},
    build: (c) {
      Widget stripe(double x) => Positioned(left: x, top: 0, bottom: 0, width: 8, child: ColoredBox(color: c.bg.withValues(alpha: .55)));
      final art = Part('tu-wrap',
          child: SizedBox(
            width: 200,
            height: 130,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part('tu-towel',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: ColoredBox(
                        color: c.accent,
                        child: Stack(children: [stripe(22), stripe(36), stripe(156), stripe(170)]),
                      ),
                    )),
              ),
              Positioned(left: 66, top: 31, child: Part('tu-mark', child: c.mark(size: 68, color: c.bg))),
            ]),
          ));
      return _col(c, art, pre: 'tu', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('tu-towel', const [
        Kf(clip: ClipInset(Len(0), Len.pct(.5), Len(0), Len.pct(.5), radius: 26)),
        Kf(clip: ClipInset(Len(0), Len.pct(0), Len(0), Len.pct(0), radius: 26)),
      ], dur: 540, ease: Ease.out),
      Tk('tu-wrap', const [Kf(t: Tf(sy: .9)), Kf(t: Tf())], dur: 560, ease: Ease.out),
      Tk('tu-mark', const [Kf(o: 0, t: Tf(y: -8, s: .92)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 300),
      ..._nameIn('tu', 470),
    ],
  ),

  // 8 — Soap Rise --------------------------------------------------------------
  SplashDef(
    id: 'pet-soap-rise',
    cat: 'pets',
    sub: 'grooming',
    name: 'Soap Rise',
    line: 'A handful of soap bubbles drift up a short way from behind the paw and fade as the name settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foamtail', 'tagline': 'Gentle baths, any breed', 'mark': 'paw', 'bg': '#173a4a', 'ink': '#f1fbff', 'accent': '#8fe3ff', 'homeBg': '#f3fafc', 'homeInk': '#173a4a'},
    build: (c) {
      const pts = [(22.0, 118.0, 22.0), (56.0, 132.0, 14.0), (150.0, 126.0, 20.0), (182.0, 110.0, 14.0), (100.0, 140.0, 12.0), (128.0, 100.0, 10.0), (74.0, 104.0, 10.0)];
      final art = SizedBox(
        width: 210,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < pts.length; i++) _bubbleAt(c, 'sr-b$i', pts[i].$1, pts[i].$2, pts[i].$3),
          Positioned(left: 57, top: 34, child: Part('sr-mark', child: c.mark(size: 96, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sr', size: 48, gap: 16);
    },
    intro: (c) => [
      _grow('sr-mark', 0, 400, .9),
      for (var i = 0; i < 7; i++)
        Tk('sr-b$i', [
          const Kf(o: 0, t: Tf(y: 10, s: .7), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(y: -24, s: 1), off: .35, ease: Ease.out),
          Kf(o: 0, t: Tf(y: -(70 + (i % 3) * 14.0), s: 1.06), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 60 + i * 45),
      ..._nameIn('sr', 480),
    ],
  ),

  // 9 — Mirror Shine -----------------------------------------------------------
  SplashDef(
    id: 'pet-mirror-shine',
    cat: 'pets',
    sub: 'grooming',
    name: 'Mirror Shine',
    line: 'The spark sits in a round mirror and one diagonal highlight sweeps across it, the way a fresh coat shines.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Shinecoat', 'tagline': 'Grooming that glows', 'mark': 'spark', 'bg': '#2a1830', 'ink': '#fff3fb', 'accent': '#e7a6ff', 'homeBg': '#fcf7fd', 'homeInk': '#2a1830'},
    build: (c) {
      final art = Part('ms-tile',
          child: SizedBox(
            width: 150,
            height: 150,
            child: ClipOval(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ColoredBox(color: cmix(c.bg, .78, _white))),
                // box-shadow: inset 0 0 0 3px — over the background, under the children.
                Positioned.fill(child: InsetShadow(color: c.accent.withValues(alpha: .55), spread: 3, oval: true)),
                Positioned(left: 31, top: 31, child: Part('ms-mark', child: c.mark(size: 88, color: c.accent))),
                Positioned(
                  left: 40,
                  top: -30,
                  width: 70,
                  height: 210,
                  child: Part('ms-band',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [_white.withValues(alpha: 0), _white.withValues(alpha: .62), _white.withValues(alpha: 0)], stops: const [0, .5, 1]),
                        ),
                      )),
                ),
              ]),
            ),
          ));
      return _col(c, art, pre: 'ms', size: 48, gap: 28);
    },
    intro: (c) => [
      _grow('ms-tile', 0, 380, .92),
      _fadeIn('ms-mark', 90, 320),
      // One pass, corner to corner; a single opacity + transform track.
      Tk('ms-band', const [
        Kf(o: 0, t: Tf(x: -125, rot: 24), off: 0),
        Kf(o: 1, t: Tf(x: -80, rot: 24), off: .15),
        Kf(o: 1, t: Tf(x: 80, rot: 24), off: .85),
        Kf(o: 0, t: Tf(x: 125, rot: 24), off: 1),
      ], dur: 660, ease: Ease.cb(.45, 0, .25, 1), delay: 200),
      ..._nameIn('ms', 470),
    ],
  ),

  // ===================== PET SUPPLIES =========================================

  // 10 — Bag Drop --------------------------------------------------------------
  SplashDef(
    id: 'pet-bag-drop',
    cat: 'pets',
    sub: 'petshop',
    name: 'Bag Drop',
    line: 'The shopping bag drops in from above, lands with a small give, and its shadow spreads beneath it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pantrypaws', 'tagline': 'Food and treats at your door', 'mark': 'bag', 'bg': '#fdf3e1', 'ink': '#2f1f0f', 'accent': '#d9622b', 'homeBg': '#fffaf1', 'homeInk': '#2f1f0f'},
    build: (c) {
      final art = SizedBox(
        width: 140,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          // opacity .14 at rest: the track below animates it 0 → .14.
          Positioned(
            left: 28,
            top: 116,
            child: Part('bd-shadow',
                child: Container(width: 84, height: 12, decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(42, 6))))),
          ),
          Positioned(
            left: 22,
            top: 12,
            child: Part('bd-drop', child: Part('bd-give', origin: Alignment.bottomCenter, child: c.mark(size: 96, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'bd', size: 46, gap: 24);
    },
    intro: (c) => [
      Tk('bd-drop', const [Kf(o: 0, t: Tf(y: -110)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out),
      Tk('bd-shadow', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: .14, t: Tf())], dur: 420, ease: Ease.out, delay: 80),
      // The give: a short squash on landing, back to rest.
      Tk('bd-give', const [
        Kf(t: Tf(sx: 1, sy: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: 1.06, sy: .92), off: .4, ease: Ease.out),
        Kf(t: Tf(sx: 1, sy: 1), off: 1),
      ], dur: 340, ease: Ease.linear, delay: 330),
      ..._nameIn('bd', 480),
    ],
  ),
];
