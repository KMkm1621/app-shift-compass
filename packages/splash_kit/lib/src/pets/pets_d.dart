// Pets splashes D (variants/pet-d.js) — pet supplies (6) and adoption (4).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Pets are warm, steady and optimistic: the shop may hop and pop a little,
// adoption stays calm (no bounce). No cages, no rescue drama, no sad animals;
// paws and hearts are simple marks.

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

// ---- Local helpers (the pet-d.js helpers) -------------------------------------

/// pet-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pet-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pet-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// pet-d.js `popIn`: opacity 0 → 1 and scale [s0] → 1 on one spring.
Tk _popIn(String part, num delay, [Spring? sp, double s0 = .9]) => Moves.scaleIn(part, delay, from: s0, spring: sp ?? Spring.soft);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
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

/// A path drawn on (`pathLength="1"`, animated with `draw`).
Widget _drawn(String part, Rect vb, SvgShape s) => Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, width: vb.width, height: vb.height, draw: v.draw, shapes: [s]));

const Color _white = Color(0xFFFFFFFF);

final List<SplashDef> petsD = [
  // ===================== PET SUPPLIES =========================================

  // 1 — Bowl Fill --------------------------------------------------------------
  SplashDef(
    id: 'pet-bowl-fill',
    cat: 'pets',
    sub: 'petshop',
    name: 'Bowl Fill',
    line: 'A food bowl outline draws on, then fills upward with the brand colour and the paw shows in it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brimbowl', 'tagline': 'Fresh food, right on time', 'mark': 'paw', 'bg': '#fff6e8', 'ink': '#2d2012', 'accent': '#e8892b', 'homeBg': '#fffaf2', 'homeInk': '#2d2012'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 112);
      final art = SizedBox(
        width: 180,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('bf-fill',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M16 40h148c-2 36-32 60-74 60S18 76 16 40z', fill: c.accent)])),
                  Positioned(left: 70, top: 46, child: c.mark(size: 40, color: c.bg)),
                ])),
          ),
          Positioned.fill(child: _drawn('bf-rim', vb, SvgShape.path('M90 106C42 106 10 76 10 34h160c0 42-32 72-80 72z', stroke: c.ink, width: 6))),
        ]),
      );
      return _col(c, art, pre: 'bf', size: 48);
    },
    intro: (c) => [
      Moves.draw('bf-rim', 0, 440),
      // The fill rises from the bottom of the bowl to just under the rim.
      Tk('bf-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 460, ease: Ease.out, delay: 300),
      ..._nameIn('bf', 500),
    ],
  ),

  // 2 — Box Open ---------------------------------------------------------------
  SplashDef(
    id: 'pet-box-open',
    cat: 'pets',
    sub: 'petshop',
    name: 'Box Open',
    line: 'A delivery box arrives, its two flaps fold open and the paw rises up out of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Parcelpup', 'tagline': 'Supplies to your door', 'mark': 'paw', 'bg': '#eef3f8', 'ink': '#16243a', 'accent': '#c98a4b', 'homeBg': '#f7f9fc', 'homeInk': '#16243a'},
    build: (c) {
      final flap = cmix(c.accent, .78, c.ink);
      Widget box(double w, double h, Color color, double r) =>
          SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r))));
      final art = SizedBox(
        width: 240,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 88, top: 30, child: Part('bo-mk', child: Part('bo-rise', child: c.mark(size: 64, color: c.ink)))),
          Positioned.fill(
            child: Part('bo-box',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 50, top: 116, child: box(140, 80, c.accent, 8)),
                  Positioned(left: 112, top: 116, child: box(16, 34, c.bg.withValues(alpha: c.bg.a * .55), 0)),
                  // transform-origin: 5px 50% / 65px 50% of a 70 × 10 flap.
                  Positioned(left: 50, top: 111, child: Part('bo-fl', origin: const Alignment(5 / 70 * 2 - 1, 0), child: box(70, 10, flap, 5))),
                  Positioned(left: 120, top: 111, child: Part('bo-fr', origin: const Alignment(65 / 70 * 2 - 1, 0), child: box(70, 10, flap, 5))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'bo', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('bo-box', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('bo-fl', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -135))], dur: 380, ease: Ease.out, delay: 240),
      Tk('bo-fr', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 135))], dur: 380, ease: Ease.out, delay: 290),
      // The paw starts hidden behind the box front and rises out of it.
      _fadeIn('bo-mk', 420, 160),
      Tk('bo-rise', const [Kf(t: Tf(y: 84)), Kf(t: Tf())], dur: 440, ease: Ease.out, delay: 420),
      ..._nameIn('bo', 580),
    ],
  ),

  // 3 — Tag Tilt ---------------------------------------------------------------
  SplashDef(
    id: 'pet-tag-tilt',
    cat: 'pets',
    sub: 'petshop',
    name: 'Tag Tilt',
    line: 'Beside the shopping bag, a price tag with the offer swings in from its hole and settles level.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Tagtrot', 'tagline': 'Treats and toys for every pet', 'mark': 'bag', 'sale': 'Treat time', 'bg': '#fdf0f3', 'ink': '#3a1424', 'accent': '#b8305f', 'homeBg': '#fff8fa', 'homeInk': '#3a1424'},
    build: (c) {
      final sale = c.a.sale ?? '';
      // The label is `padding: 0 18px 0 32px` round its one-line text, so
      // its width — and the swing's origin 15px 50% — is computed from the
      // measured text.
      final w = 32 + SplashFonts.measure(sale, face: SplashFace.sans, size: 16, weight: FontWeight.w700) + 18;
      final label = Part(
        'tt-swing',
        origin: Alignment(15 / w * 2 - 1, 0),
        child: ShapeClip(
          const ClipPoly([(Len(16), Len(0)), (Len.pct(1), Len(0)), (Len.pct(1), Len.pct(1)), (Len(16), Len.pct(1)), (Len(0), Len.pct(.5))]),
          child: Container(
            height: 46,
            padding: const EdgeInsets.only(left: 32, right: 18),
            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(10)),
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.centerLeft, children: [
              Positioned(
                left: 11 - 32,
                top: 19,
                child: SizedBox(width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle))),
              ),
              Line(sale, SplashFonts.sans(size: 16, weight: FontWeight.w700, color: _white, height: 1)),
            ]),
          ),
        ),
      );
      final art = Padding(
        padding: const EdgeInsets.only(left: 18),
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
          Part('tt-mk', child: c.mark(size: 72, color: c.accent)),
          const SizedBox(width: 16),
          label,
        ]),
      );
      return _col(c, art, pre: 'tt', size: 50);
    },
    intro: (c) {
      final calm = Ease.cb(.45, 0, .25, 1);
      return [
        _popIn('tt-mk', 0),
        // A damped swing round the tag's hole: one opacity + rotate track.
        Tk('tt-swing', [
          const Kf(o: 0, t: Tf(rot: -32), off: 0, ease: Ease.out),
          Kf(o: 1, t: const Tf(rot: 10), off: .32, ease: calm),
          Kf(o: 1, t: const Tf(rot: -4), off: .6, ease: calm),
          const Kf(o: 1, t: Tf(rot: 1.5), off: .8, ease: Ease.out),
          const Kf(o: 1, t: Tf(rot: 0), off: 1),
        ], dur: 700, ease: Ease.linear, delay: 120),
        ..._nameIn('tt', 500),
      ];
    },
  ),

  // 4 — Cart Roll --------------------------------------------------------------
  SplashDef(
    id: 'pet-cart-roll',
    cat: 'pets',
    sub: 'petshop',
    name: 'Cart Roll',
    line: 'A little shopping cart rolls in along a line from the left and parks in the middle, and the name is there where it passed.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Trundlepaw', 'tagline': 'The pet aisle, delivered', 'mark': 'bag', 'bg': '#1f3b2d', 'ink': '#f2f7ee', 'accent': '#9fd36a', 'homeBg': '#f6faf3', 'homeInk': '#1f3b2d'},
    build: (c) {
      const cartVb = Rect.fromLTWH(0, 0, 60, 54);
      // `transform-box: fill-box; transform-origin: center`: the wheel's box
      // is its circle (x ± 5.5, 46 ± 5.5), so it turns about (x, 46).
      Widget wheel(int i, double x) => Positioned.fill(
            child: Part('cr-wheel$i',
                origin: Alignment(x / 60 * 2 - 1, 46 / 54 * 2 - 1),
                child: SvgPaint(viewBox: cartVb, shapes: [
                  SvgShape.circle(x, 46, 5.5, fill: c.bg, stroke: c.accent, width: 4),
                  SvgShape.path('M$x 42.5v7', stroke: c.accent, width: 2.5),
                ])),
          );
      final art = SizedBox(
        width: 300,
        height: 68,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: _drawn('cr-ground', const Rect.fromLTWH(0, 0, 300, 68), SvgShape.path('M6 64h288', stroke: c.ink.withValues(alpha: c.ink.a * .28), width: 3))),
          Positioned(
            left: 120,
            top: 10,
            width: 60,
            height: 54,
            child: Part('cr-cart',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: SvgPaint(viewBox: cartVb, shapes: [
                      SvgShape.path('M2 6h9l7 26h30l7-20H14', stroke: c.accent, width: 4.5),
                      SvgShape.path('M18 32l-3 8h38', stroke: c.accent, width: 4),
                    ]),
                  ),
                  wheel(0, 22),
                  wheel(1, 46),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'cr', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) {
      const roll = 760;
      return [
        Moves.draw('cr-ground', 0, 420, Ease.out),
        // The cart rolls in from the left and slows to park in the middle of
        // the line (it stays: the end frame keeps it); the wheels stop with it.
        _fadeIn('cr-cart', 0, 160),
        Tk('cr-cart', const [Kf(t: Tf(x: -250)), Kf(t: Tf())], dur: roll, ease: Ease.out),
        for (var i = 0; i < 2; i++) Tk('cr-wheel$i', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 720))], dur: roll, ease: Ease.out),
        // The name is uncovered behind the cart as it passes, left to right.
        Tk('cr-word', const [
          Kf(clip: ClipInset(Len(-12), Len.pct(1), Len(-12), Len(-12))),
          Kf(clip: ClipInset(Len(-12), Len(-12), Len(-12), Len(-12))),
        ], dur: 480, ease: Ease.out, delay: 180),
        _fadeUp('cr-tag', 560, 300, 6),
      ];
    },
  ),

  // 5 — Letter Hop -------------------------------------------------------------
  SplashDef(
    id: 'pet-letter-hop',
    cat: 'pets',
    sub: 'petshop',
    name: 'Letter Hop',
    line: 'The paw pops in, then the letters of the name hop up into place one after another like a playful pup.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fetchly', 'tagline': 'Toys that get them going', 'mark': 'paw', 'bg': '#2a2350', 'ink': '#fff6e6', 'accent': '#ffb347', 'homeBg': '#fbf9ff', 'homeInk': '#2a2350'},
    build: (c) {
      final l = _hopLetters(c);
      final word = SplashFonts.wordGrotesk(c.ink, size: 52);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('lh-mk', child: c.mark(size: 76, color: c.accent)),
          const SizedBox(height: 26),
          // data-role="name": zoomed as one piece by engine.js `fitName`.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < l.length; i++) Part('lh-l$i', child: Line(l[i], word))])),
          const SizedBox(height: 12),
          Part('lh-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _hopLetters(c).length;
      final step = n > 1 ? math.min(30, 300 / (n - 1)) : 0;
      const t0 = 260;
      final last = t0 + step * (n - 1);
      return [
        _popIn('lh-mk', 0, Spring.pop),
        for (var i = 0; i < n; i++)
          Tk('lh-l$i', const [
            Kf(o: 0, t: Tf(y: 16), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(y: -6), off: .45, ease: Ease.out),
            Kf(o: 1, t: Tf(y: 0), off: 1),
          ], dur: 340, ease: Ease.linear, delay: t0 + i * step),
        _fadeUp('lh-tag', math.min(680, last + 180), 280, 6),
      ];
    },
  ),

  // 6 — Chip Pop ---------------------------------------------------------------
  SplashDef(
    id: 'pet-chip-pop',
    cat: 'pets',
    sub: 'petshop',
    name: 'Chip Pop',
    line: 'Under the shopping bag, the shop’s sections pop in as small rounded chips one by one, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'categories'],
    args: const {
      'brand': 'Nibblenook',
      'tagline': 'Every pet, one shop',
      'mark': 'bag',
      'categories': ['Dog', 'Cat', 'Fish', 'Bird'],
      'bg': '#f2f7ec',
      'ink': '#1f2b14',
      'accent': '#4f9a2e',
      'homeBg': '#fafcf7',
      'homeInk': '#1f2b14'
    },
    build: (c) {
      // `(c.a.categories || []).slice(0, 4)`: the app's own words only.
      final words = c.a.ownCategories.take(4).toList();
      final style = SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1);
      Widget chip(int i, String w) => Part('cp-chip$i', child: Builder(builder: (context) {
            final b = cssBorderWidth(context, 1.5);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), // Container adds the border
              decoration: BoxDecoration(
                color: cmix(c.accent, .16, c.bg),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: cmix(c.accent, .55, c.bg), width: b),
              ),
              child: Line(w, style),
            );
          }));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('cp-mk', child: c.mark(size: 68, color: c.accent)),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (var i = 0; i < words.length; i++) chip(i, words[i])]),
        ),
      ]);
      return _col(c, art, pre: 'cp', size: 46, gap: 26);
    },
    intro: (c) => [
      _popIn('cp-mk', 0),
      for (var i = 0; i < c.a.ownCategories.take(4).length; i++) _popIn('cp-chip$i', 180 + i * 70, Spring.pop),
      ..._nameIn('cp', 520),
    ],
  ),

  // ===================== ADOPTION =============================================

  // 7 — Heart Home -------------------------------------------------------------
  SplashDef(
    id: 'pet-heart-home',
    cat: 'pets',
    sub: 'adoption',
    name: 'Heart Home',
    line: 'A large heart strokes on, and a small house outline draws itself inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hearthpaw', 'tagline': 'Meet your new best friend', 'mark': 'heart', 'bg': '#fff4ec', 'ink': '#33221a', 'accent': '#d9645a', 'homeBg': '#fffaf6', 'homeInk': '#33221a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 164);
      final art = SizedBox(
        width: 180,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: _drawn('hh-heart', vb,
                  SvgShape.path('M90 156C60 138 12 106 12 60c0-24 18-42 40-42 16 0 30 9 38 24 8-15 22-24 38-24 22 0 40 18 40 42 0 46-48 78-78 96z', stroke: c.accent, width: 7))),
          Positioned.fill(child: _drawn('hh-roof', vb, SvgShape.path('M58 96 90 68l32 28', stroke: c.ink, width: 6))),
          Positioned.fill(child: _drawn('hh-walls', vb, SvgShape.path('M67 90v32h46V90', stroke: c.ink, width: 6))),
        ]),
      );
      return _col(c, art, pre: 'hh', size: 48, gap: 26);
    },
    intro: (c) => [
      Moves.draw('hh-heart', 0, 560),
      Moves.draw('hh-roof', 380, 320, Ease.out),
      Moves.draw('hh-walls', 480, 320, Ease.out),
      ..._nameIn('hh', 560),
    ],
  ),

  // 8 — Open Arms --------------------------------------------------------------
  SplashDef(
    id: 'pet-open-arms',
    cat: 'pets',
    sub: 'adoption',
    name: 'Open Arms',
    line: 'Two curves sweep in from the sides and wrap round the heart until they almost meet, like an embrace.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kinfold', 'tagline': 'Families and pets, matched', 'mark': 'heart', 'bg': '#f4f1fa', 'ink': '#2a2433', 'accent': '#6f58c4', 'homeBg': '#fbfaff', 'homeInk': '#2a2433'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 180);
      Widget arm(String part, String d) => Positioned.fill(child: _drawn(part, vb, SvgShape.path(d, stroke: c.accent, width: 8)));
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part('oa-l',
                  child: Stack(clipBehavior: Clip.none, children: [arm('oa-a0', 'M10 90A80 80 0 0 1 82 10.4'), arm('oa-a1', 'M10 90A80 80 0 0 0 82 169.6')]))),
          Positioned.fill(
              child: Part('oa-r',
                  child: Stack(clipBehavior: Clip.none, children: [arm('oa-b0', 'M170 90A80 80 0 0 0 98 10.4'), arm('oa-b1', 'M170 90A80 80 0 0 1 98 169.6')]))),
          Positioned(left: 52, top: 54, child: Part('oa-mk', child: c.mark(size: 76, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'oa', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('oa-l', const [Kf(o: 0, t: Tf(x: -46)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('oa-r', const [Kf(o: 0, t: Tf(x: 46)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 60),
      // Each arm draws from its outer middle toward the top and bottom.
      for (var i = 0; i < 2; i++) Moves.draw('oa-a$i', 40, 560, Ease.out),
      for (var i = 0; i < 2; i++) Moves.draw('oa-b$i', 100, 560, Ease.out),
      Tk('oa-mk', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 300),
      ..._nameIn('oa', 560),
    ],
  ),

  // 9 — Paw Hand ---------------------------------------------------------------
  SplashDef(
    id: 'pet-paw-hand',
    cat: 'pets',
    sub: 'adoption',
    name: 'Paw Hand',
    line: 'A paw outline and an open hand outline pop in from either side and meet in the middle, a first hello.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Palmpaw', 'tagline': 'Say hello to a new friend', 'mark': 'paw', 'bg': '#e9f5f3', 'ink': '#163632', 'accent': '#2a8676', 'homeBg': '#f6fbfa', 'homeInk': '#163632'},
    build: (c) {
      SvgShape r(double x, double y, double w, double h, double rx, [SvgXf? xf]) => SvgShape.rect(x, y, w, h, rx: rx, fill: c.bg, stroke: c.accent, width: 3.5, xf: xf);
      final hand = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 72, 72), width: 88, height: 88, shapes: [
        r(16, 34, 8, 28, 4, const SvgXf.rotate(-40, 20, 60)),
        for (final (x, y) in const [(18.0, 14.0), (28.0, 7.0), (38.0, 9.0), (48.0, 17.0)]) r(x, y, 8, 42 - y, 4),
        r(15, 34, 44, 32, 14),
      ]);
      final art = Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
          Part('ph-paw', child: Transform.rotate(angle: -12 * math.pi / 180, child: c.mark(size: 84, color: c.ink))),
          const SizedBox(width: 2),
          Part('ph-hand', child: hand),
        ]),
      );
      return _col(c, art, pre: 'ph', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('ph-paw', const [Kf(o: 0, t: Tf(x: -40, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft),
      Tk('ph-hand', const [Kf(o: 0, t: Tf(x: 40, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 120),
      ..._nameIn('ph', 520),
    ],
  ),

  // 10 — Porch Light -----------------------------------------------------------
  SplashDef(
    id: 'pet-porch-light',
    cat: 'pets',
    sub: 'adoption',
    name: 'Porch Light',
    line: 'On a dark evening, a warm circle of porch light comes softly into focus around the little house.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Porchglow', 'tagline': 'Welcome a friend home', 'mark': 'house', 'bg': '#1b2033', 'ink': '#fbf1df', 'accent': '#f4b860', 'homeBg': '#fdf9f2', 'homeInk': '#1b2033'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          // radial-gradient(circle closest-side, …): on a square, the
          // closest-side ellipse is that circle.
          Positioned.fill(
            child: Part('pl-glow',
                child: RadialGlow(
                  colors: [c.accent, cmix(c.accent, .78, transparent), cmix(c.accent, .22, transparent), c.accent.withValues(alpha: 0)],
                  stops: const [0, .46, .78, 1],
                  premul: true,
                )),
          ),
          Positioned(left: 62, top: 60, child: Part('pl-mk', child: c.mark(size: 76, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'pl', size: 48, gap: 20);
    },
    intro: (c) => [
      Tk('pl-glow', const [Kf(o: 0, t: Tf(s: 1.12), blur: 10), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 640, ease: Ease.out),
      Tk('pl-mk', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 260),
      ..._nameIn('pl', 520),
    ],
  ),
];

/// Letter Hop's letters: `[...c.a.brand]` (code points), a space kept as a
/// no-break space (`&nbsp;`).
List<String> _hopLetters(SplashCtx c) => [for (final r in c.a.brand.runes) r == 0x20 ? ' ' : String.fromCharCode(r)];
