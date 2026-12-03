// Dating splashes A (variants/dat-a.js) — swipe dating (8), relationship-first (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Warm, sincere and inclusive: swipe apps playful, relationship apps calm.
// Cards are blank (no photos, no faces), pairs are two equal shapes, no
// promises or percentages; the only readout is the app's `sale`.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the dat-a.js helpers) -------------------------------------

/// dat-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dat-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// dat-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// dat-a.js `popIn(c, el, delay, from = .8, sp = 'soft')`: opacity and scale
/// in one spring track.
Tk _popIn(String part, num delay, [double from = .8, Spring? sp]) => Moves.scaleIn(part, delay, from: from, spring: sp ?? Spring.soft);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, before})`: an object, [before] (if
/// any), the name (margin-top [gap]) and the tagline (12 px under it),
/// centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? before}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        ?before,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// `surface(pct)`: `color-mix(in srgb, ink pct%, bg)`.
Color _surface(SplashCtx c, double pct) => cmix(c.ink, pct / 100, c.bg);

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// `lines(color, op)`: two placeholder lines 16 px in from the card's sides,
/// 18 px up from its bottom (a grid, 8 px apart) — for a card [w] wide.
Widget _lines(double w, Color color, [double op = .35]) {
  final inner = w - 32;
  return Positioned(
    left: 16,
    right: 16,
    bottom: 18,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Opacity(opacity: op, child: _box(inner * .62, 7, color, 4)),
      const SizedBox(height: 8),
      Opacity(opacity: op * .7, child: _box(inner * .40, 7, color, 4)),
    ]),
  );
}

/// A child drawn through a static CSS `rotate(deg)` about its centre.
Widget _rot(double deg, Widget child) => Transform.rotate(angle: deg * math.pi / 180, child: child);

final List<SplashDef> datingA = [
  // ===================== SWIPE DATING ==========================================

  // 1 — Flick Right ------------------------------------------------------------
  SplashDef(
    id: 'dat-flick-right',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Flick Right',
    line: 'The top card slides off to the right with a small turn, and the card behind it grows forward carrying the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Flickly', 'tagline': 'Someone new, every swipe', 'mark': 'heart', 'bg': '#2a1640', 'ink': '#fff4f7', 'accent': '#ff7a9c', 'homeBg': '#fbf4f8', 'homeInk': '#2a1640'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 186,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 36,
            top: 6,
            child: Part(
              'ff-back',
              child: SizedBox(
                width: 128,
                height: 176,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(20)),
                  child: Center(child: Part('ff-mark', child: c.mark(size: 72, color: c.bg))),
                ),
              ),
            ),
          ),
          Positioned(
            left: 36,
            top: 6,
            child: Part(
              'ff-top',
              // transform-origin: 50% 100%.
              origin: Alignment.bottomCenter,
              child: SizedBox(
                width: 128,
                height: 176,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: _surface(c, 18), borderRadius: BorderRadius.circular(20)))),
                  _lines(128, c.ink),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ff', font: 'sans', size: 46, gap: 18);
    },
    intro: (c) => [
      // The top card: lands, holds a beat, then flicks right (one track per property).
      Tk(
          'ff-top',
          const [
            Kf(t: Tf(y: 14, s: .96), off: 0, ease: Ease.out),
            Kf(t: Tf(), off: .28),
            Kf(t: Tf(), off: .4, ease: Ease.exit),
            Kf(t: Tf(x: 230, y: -12, rot: 16), off: 1),
          ],
          dur: 760,
          ease: Ease.linear),
      Tk(
          'ff-top',
          const [
            Kf(o: 0, off: 0),
            Kf(o: 1, off: .18),
            Kf(o: 1, off: .62, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ],
          dur: 760,
          ease: Ease.linear),
      // The card behind waits small, then grows forward as the top one leaves.
      Tk('ff-back', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out, delay: 60),
      Tk(
          'ff-back',
          const [
            Kf(t: Tf(y: 14, s: .88), off: 0),
            Kf(t: Tf(y: 14, s: .88), off: .45, ease: Ease.out),
            Kf(t: Tf(), off: 1),
          ],
          dur: 720,
          ease: Ease.linear),
      _popIn('ff-mark', 380, .7),
      ..._nameIn('ff', 600),
    ],
  ),

  // 2 — Deck Shuffle -----------------------------------------------------------
  SplashDef(
    id: 'dat-deck-shuffle',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Deck Shuffle',
    line: 'Four cards slide in from alternating sides, one after another, and settle into one neat stack with the logo on top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Deckmate', 'tagline': 'Shuffle into someone new', 'mark': 'spark', 'bg': '#fff4f1', 'ink': '#3b1a2a', 'accent': '#e8466b', 'homeBg': '#ffffff', 'homeInk': '#3b1a2a'},
    build: (c) {
      Widget card(int i) {
        final top = i == 3;
        return Positioned(
          left: 30,
          top: 24.0 - i * 6,
          child: Part(
            'ds-card$i',
            child: SizedBox(
              width: 120,
              height: 160,
              child: DecoratedBox(
                decoration: BoxDecoration(color: top ? c.accent : _surface(c, 8.0 + i * 5), borderRadius: BorderRadius.circular(18)),
                child: top ? Center(child: Part('ds-mark', child: c.mark(size: 66, color: c.bg))) : null,
              ),
            ),
          ),
        );
      }

      final art = SizedBox(width: 180, height: 190, child: Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < 4; i++) card(i)]));
      return _col(c, art, pre: 'ds', font: 'grotesk', size: 46, gap: 24);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++)
        Tk('ds-card$i', [Kf(o: 0, t: Tf(x: (i.isOdd ? 1 : -1) * 150.0, rot: (i.isOdd ? 1 : -1) * 12.0)), const Kf(o: 1, t: Tf())],
            dur: 440, ease: Ease.out, delay: i * 60),
      _popIn('ds-mark', 400, .7),
      ..._nameIn('ds', 560),
    ],
  ),

  // 3 — Spark Lines ------------------------------------------------------------
  SplashDef(
    id: 'dat-spark-lines',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Spark Lines',
    line: 'The logo pops in and eight short dashes burst out round it and fade; the logo stays.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sparkwise', 'tagline': 'Small sparks, real chats', 'mark': 'heart', 'bg': '#1d1033', 'ink': '#ffffff', 'accent': '#ffb3c8', 'homeBg': '#f9f5fc', 'homeInk': '#1d1033'},
    build: (c) {
      // Each ray's holder sits at (98, 100), 4 × 0, turned about (2px, 0); the
      // dash inside it spans y −9…9 — so it is a 4 × 18 box at (98, 91) turned
      // about its own centre (100, 100).
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 8; i++)
            Positioned(left: 98, top: 91, child: _rot(i * 45 + 22.5, Part('sl-ray$i', child: _box(4, 18, c.accent, 2)))),
          Positioned(left: 52, top: 54, child: Part('sl-mark', child: c.mark(size: 96, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 46, gap: 10);
    },
    intro: (c) => [
      _popIn('sl-mark', 0, .6, Spring.pop),
      // Each dash: one transform track outward, one opacity track in-and-out.
      for (var i = 0; i < 8; i++) ...[
        Tk('sl-ray$i', const [Kf(t: Tf(y: -50, sy: .4)), Kf(t: Tf(y: -90, sy: 1))], dur: 520, ease: Ease.out, delay: 150 + (i % 2) * 40),
        Tk(
            'sl-ray$i',
            const [
              Kf(o: 0, off: 0),
              Kf(o: 1, off: .2),
              Kf(o: 1, off: .5, ease: Ease.exit),
              Kf(o: 0, off: 1),
            ],
            dur: 520,
            ease: Ease.linear,
            delay: 150 + (i % 2) * 40),
      ],
      ..._nameIn('sl', 540),
    ],
  ),

  // 4 — Match Ring -------------------------------------------------------------
  SplashDef(
    id: 'dat-match-ring',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Match Ring',
    line: 'Two arcs draw from the top in opposite directions and meet at the bottom, closing one ring round the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ringlet', 'tagline': 'Meet in the middle', 'mark': 'heart', 'bg': '#14213d', 'ink': '#f8f4ff', 'accent': '#ff86a8', 'homeBg': '#f6f5fb', 'homeInk': '#14213d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      Widget arc(int sweep) => Positioned.fill(
            child: Part.builder(
              'mr-arc$sweep',
              builder: (_, v) => SvgPaint(viewBox: vb, width: 168, height: 168, draw: v.draw, shapes: [
                SvgShape.path('M84 10A74 74 0 0 $sweep 84 158', stroke: c.accent, width: 6),
              ]),
            ),
          );
      final art = Part(
        'mr-wrap',
        child: SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            arc(0),
            arc(1),
            Positioned(left: 44, top: 44, child: Part('mr-mark', child: c.mark(size: 80, color: c.ink))),
          ]),
        ),
      );
      return _col(c, art, pre: 'mr', font: 'sans', size: 46, gap: 24);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) _draw('mr-arc$i', 0, 560),
      // When the arcs close, the ring gives one small settle.
      Tk(
          'mr-wrap',
          const [
            Kf(t: Tf(s: 1), off: 0),
            Kf(t: Tf(s: 1.05), off: .4, ease: Ease.out),
            Kf(t: Tf(s: 1), off: 1),
          ],
          dur: 380,
          ease: Ease.out,
          delay: 500),
      Moves.scaleIn('mr-mark', 260, from: .85, dur: 420),
      ..._nameIn('mr', 580),
    ],
  ),

  // 5 — Match Chip -------------------------------------------------------------
  SplashDef(
    id: 'dat-match-chip',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Match Chip',
    line: 'The logo comes up, then a small pill with the new-match count pops in above the name with a little bounce.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Hellobloom',
      'tagline': 'Say hi first',
      'mark': 'heart',
      'bg': '#7a1f4b',
      'ink': '#fff3f6',
      'accent': '#ffc2d4',
      'sale': '3 new matches',
      'homeBg': '#fff7f9',
      'homeInk': '#7a1f4b'
    },
    build: (c) {
      // `.mc-chip`: margin-top 22, inline-flex, 34 tall, padding 0 16, radius
      // 17, gap 8 between the dot and the 600 14/1 text.
      final chip = Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Part(
          'mc-chip',
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(17)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle))),
              const SizedBox(width: 8),
              Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.bg, height: 1)),
            ]),
          ),
        ),
      );
      final art = Part('mc-mark', child: c.mark(size: 80, color: c.accent));
      return _col(c, art, pre: 'mc', size: 46, gap: 18, before: chip);
    },
    intro: (c) => [
      Tk('mc-mark', const [Kf(o: 0, t: Tf(y: 10, s: .9)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      Tk('mc-chip', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 220),
      Tk('mc-chip', const [Kf(t: Tf(s: .6)), Kf(t: Tf(s: 1))], spring: Spring.pop, delay: 220),
      ..._nameIn('mc', 480),
    ],
  ),

  // 6 — Tilt Reveal ------------------------------------------------------------
  SplashDef(
    id: 'dat-tilt-reveal',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Tilt Reveal',
    line: 'A diagonal wipe uncovers a tilted card with the logo on it; it eases to a gentle tilt as a second card fans out behind it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tiltly', 'tagline': 'A fresh hello every day', 'mark': 'spark', 'bg': '#fdf2e6', 'ink': '#2d1b3d', 'accent': '#7b4bd6', 'homeBg': '#ffffff', 'homeInk': '#2d1b3d'},
    build: (c) {
      // `.tr-back` rests at rotate(8deg) translateX(12px) and `.tr-tilt` at
      // rotate(-14deg); both are animated (filling both ways), so the tracks
      // carry those transforms.
      final art = SizedBox(
        width: 220,
        height: 212,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 34, top: 14, child: Part('tr-back', child: _box(132, 176, _surface(c, 14), 22))),
          Positioned(
            left: 34,
            top: 14,
            child: Part(
              'tr-tilt',
              child: Part(
                'tr-card',
                child: SizedBox(
                  width: 132,
                  height: 176,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(22)),
                    child: Center(child: Part('tr-mark', child: c.mark(size: 76, color: c.bg))),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'tr', font: 'grotesk', size: 46, gap: 14);
    },
    intro: (c) => [
      // A diagonal edge sweeps from the left; nothing shows until it starts.
      Tk(
          'tr-card',
          [
            Kf(clip: ClipPoly.pct(const [(-.4, 0), (0, 0), (-.4, 1), (-.4, 1)])),
            Kf(clip: ClipPoly.pct(const [(-.4, 0), (1.4, 0), (1, 1), (-.4, 1)])),
          ],
          dur: 460,
          ease: Ease.inOut),
      // It eases from a steep tilt to a gentle one and stays tilted.
      Tk('tr-tilt', const [Kf(t: Tf(rot: -14)), Kf(t: Tf(rot: -8))], spring: Spring.soft, delay: 360),
      // The second card fans out from behind it.
      Tk('tr-back', const [Kf(o: 0, t: Tf(rot: -12, x2: -16)), Kf(o: 1, t: Tf(rot: 8, x2: 12))], dur: 460, ease: Ease.out, delay: 380),
      Tk('tr-mark', const [Kf(o: 0, t: Tf(s: .8, rot: -8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 260),
      ..._nameIn('tr', 580),
    ],
  ),

  // 7 — Card Lift --------------------------------------------------------------
  SplashDef(
    id: 'dat-card-lift',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Card Lift',
    line: 'A small deck sits low; its top card lifts and floats up above it with the logo on it, and the deck stays below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Uplifty', 'tagline': 'Pick up a conversation', 'mark': 'chat', 'bg': '#ffe9ec', 'ink': '#3a0f1f', 'accent': '#e2385e', 'homeBg': '#fff8f9', 'homeInk': '#3a0f1f'},
    build: (c) {
      // The lifted card (108 × 144) floats over a low deck of two small cards (72 × 96).
      Widget back(double rot, double pct, double x) => Positioned(left: x, top: 0, child: _rot(rot, _box(72, 96, _surface(c, pct), 14)));
      final art = SizedBox(
        width: 160,
        height: 256,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 30,
            top: 150,
            child: Part(
              'cl-shadow',
              child: SizedBox(width: 100, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(50, 5))))),
            ),
          ),
          Positioned(
            left: 44,
            top: 160,
            child: Part('cl-deck', child: SizedBox(width: 72, height: 96, child: Stack(clipBehavior: Clip.none, children: [back(-8, 14, -6), back(6, 24, 6)]))),
          ),
          Positioned(
            left: 26,
            top: 0,
            child: Part(
              'cl-card',
              child: SizedBox(
                width: 108,
                height: 144,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                  child: Center(child: Part('cl-mark', child: c.mark(size: 64, color: const Color(0xFFFFFFFF)))),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'cl', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('cl-deck', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Tk('cl-card', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 40),
      // Rests on top of the deck, then floats up above it and settles.
      Tk(
          'cl-card',
          const [
            Kf(t: Tf(y: 136, s: .67), off: 0),
            Kf(t: Tf(y: 136, s: .67), off: .24, ease: Ease.out),
            Kf(t: Tf(), off: 1),
          ],
          dur: 780,
          ease: Ease.linear),
      // A faint shadow opens under the card as it rises (its opacity .1 is
      // the part's: the oval itself is solid ink).
      Tk('cl-shadow', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: .1, t: Tf(sx: 1))], dur: 500, ease: Ease.out, delay: 260),
      _popIn('cl-mark', 420, .7),
      ..._nameIn('cl', 600),
    ],
  ),

  // 8 — Star Glow --------------------------------------------------------------
  SplashDef(
    id: 'dat-star-glow',
    cat: 'dating',
    sub: 'swipematch',
    name: 'Star Glow',
    line: 'A star outline draws, fills in, and gives one soft glow, like sending a super like.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Starlitt', 'tagline': 'Let them know you noticed', 'mark': 'star', 'bg': '#1c1233', 'ink': '#fbf6ff', 'accent': '#ffd27a', 'homeBg': '#faf7fd', 'homeInk': '#1c1233'},
    build: (c) {
      final d = _starPath();
      const vb = Rect.fromLTWH(0, 0, 120, 120);
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: -24px → a 198 px disc; radial-gradient(circle, accent 55%
          // 0%, transparent 68%) — farthest-corner from the centre.
          Positioned(
            left: -24,
            top: -24,
            width: 198,
            height: 198,
            child: Part('sg-glow', child: RadialGlow.circleAt(colors: [cmix(c.accent, .55, transparent), c.accent.withValues(alpha: 0)], stops: const [0, .68])),
          ),
          Positioned.fill(
            child: Part(
              'sg-star',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: Part('sg-fill', child: SvgPaint(viewBox: vb, width: 150, height: 150, shapes: [SvgShape.path(d, fill: c.accent)]))),
                Positioned.fill(
                  child: Part.builder(
                    'sg-line',
                    builder: (_, v) => SvgPaint(viewBox: vb, width: 150, height: 150, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 4)]),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'sg', size: 46, gap: 22);
    },
    intro: (c) => [
      _draw('sg-line', 0, 440),
      Tk('sg-fill', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 360),
      // One small swell as it fills, then rest.
      Tk(
          'sg-star',
          const [
            Kf(t: Tf(s: 1), off: 0),
            Kf(t: Tf(s: 1.07), off: .4, ease: Ease.out),
            Kf(t: Tf(s: 1), off: 1),
          ],
          dur: 420,
          ease: Ease.out,
          delay: 380),
      // One soft glow: up, then eases down to a faint halo.
      Tk(
          'sg-glow',
          const [
            Kf(o: 0, t: Tf(s: .7), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.08), off: .4, ease: Ease.out),
            Kf(o: .45, t: Tf(s: 1), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 400),
      ..._nameIn('sg', 580),
    ],
  ),

  // ===================== RELATIONSHIP-FIRST ====================================

  // 9 — Prompt Lines -----------------------------------------------------------
  SplashDef(
    id: 'dat-prompt-lines',
    cat: 'dating',
    sub: 'relationship',
    name: 'Prompt Lines',
    line: 'A speech-bubble outline draws, and three answer lines grow from the left inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Promptwell', 'tagline': 'Start with a good question', 'mark': 'chat', 'bg': '#eef2ea', 'ink': '#1f2a22', 'accent': '#3f7d5c', 'homeBg': '#fafcf8', 'homeInk': '#1f2a22'},
    build: (c) {
      Widget line(int i, double top, double w, Color col, [double h = 9]) =>
          // transform-origin: 0 50%.
          Positioned(left: 28, top: top, child: Part('pl-line$i', origin: Alignment.centerLeft, child: _box(w, h, col, 5)));
      final art = SizedBox(
        width: 184,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder(
              'pl-bubble',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 184, 132), width: 184, height: 132, draw: v.draw, shapes: [
                SvgShape.path('M26 6h132a20 20 0 0 1 20 20v56a20 20 0 0 1-20 20H66l-26 22v-22H26a20 20 0 0 1-20-20V26A20 20 0 0 1 26 6z', stroke: c.ink, width: 4),
              ]),
            ),
          ),
          line(0, 30, 112, c.accent, 10),
          line(1, 52, 128, _surface(c, 28)),
          line(2, 72, 78, _surface(c, 28)),
        ]),
      );
      return _col(c, art, pre: 'pl', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('pl-bubble', 0, 520),
      for (var i = 0; i < 3; i++) Tk('pl-line$i', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 340, ease: Ease.out, delay: 260 + i * 90),
      ..._nameIn('pl', 600),
    ],
  ),

  // 10 — Venn Merge ------------------------------------------------------------
  SplashDef(
    id: 'dat-venn-merge',
    cat: 'dating',
    sub: 'relationship',
    name: 'Venn Merge',
    line: 'Two equal circle outlines slide together until they overlap, and the shared middle fills with colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Middleway', 'tagline': 'Where your worlds overlap', 'mark': 'knot', 'bg': '#f7efe6', 'ink': '#33201b', 'accent': '#d0644a', 'homeBg': '#fffaf5', 'homeInk': '#33201b'},
    build: (c) {
      // Circles r 48, centres 48 apart: the lens runs from (100, 22.4) to
      // (100, 105.6), x 76…124. Its fill-box centre is (100, 64), the SVG's
      // own centre, so the lens part fills the SVG with a centred origin.
      const vb = Rect.fromLTWH(0, 0, 200, 128);
      Widget svg(String part, SvgShape s) => Positioned.fill(child: Part(part, child: SvgPaint(viewBox: vb, width: 200, height: 128, shapes: [s])));
      final art = SizedBox(
        width: 200,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          svg('vm-lens', SvgShape.path('M100 22.43A48 48 0 0 1 100 105.57A48 48 0 0 1 100 22.43Z', fill: c.accent)),
          svg('vm-a', SvgShape.circle(76, 64, 48, stroke: c.ink, width: 4)),
          svg('vm-b', SvgShape.circle(124, 64, 48, stroke: c.ink, width: 4)),
        ]),
      );
      return _col(c, art, pre: 'vm', size: 46, gap: 30);
    },
    intro: (c) {
      Tk slide(String part, double x) => Tk(part, [Kf(o: 0, t: Tf(x: x)), const Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out);
      return [
        slide('vm-a', -44),
        slide('vm-b', 44),
        Tk('vm-lens', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 400),
        ..._nameIn('vm', 580),
      ];
    },
  ),
];

/// Star Glow's `d`: ten points round (60, 64), r 50 / 22, each `toFixed(1)`.
String _starPath() {
  final pts = [
    for (var i = 0; i < 10; i++)
      (() {
        final a = -math.pi / 2 + i * math.pi / 5, r = i.isOdd ? 22 : 50;
        return '${(60 + r * math.cos(a)).toStringAsFixed(1)} ${(64 + r * math.sin(a)).toStringAsFixed(1)}';
      })(),
  ];
  return 'M${pts.join('L')}Z';
}
