// Pets splashes E (variants/pet-e.js) — adoption (3) and pet trackers (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Adoption is warm and hopeful (no cages, no guilt); trackers are a calm
// ping (no red, no alarm, no countdown, no map tiles). Every object is drawn
// flat in the args colours.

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

// ---- Local helpers (the pet-e.js helpers) -------------------------------------

/// pet-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pet-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pet-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'grotesk'.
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

/// `nameIn(c, pre, d, tagDur)`: the name sharpens up 8 px (380 ms), the
/// tagline rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d, [int tagDur = 300]) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, tagDur, 6)];

/// A filled circle [s] across.
Widget _dot(double s, Color color) => SizedBox(width: s, height: s, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// A filled ellipse [w] × [h] (`border-radius: 50%`).
Widget _oval(double w, double h, Color color) => SizedBox(
    width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h / 2)))));

const Color _white = Color(0xFFFFFFFF);

final List<SplashDef> petsE = [
  // ===================== ADOPTION =============================================

  // 1 — Match Pair -------------------------------------------------------------
  SplashDef(
    id: 'pet-match-pair',
    cat: 'pets',
    sub: 'adoption',
    name: 'Match Pair',
    line: 'Two soft circles slide in from either side and overlap into one mark, a heart drawn where they meet.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kinpaw', 'tagline': 'Meet the one who fits', 'mark': 'heart', 'bg': '#fff4ea', 'ink': '#2d1c12', 'accent': '#e86f4c', 'homeBg': '#fffaf5', 'homeInk': '#2d1c12'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 18, top: 8, child: Part('mp-l', child: _dot(104, c.accent))),
          // Its opacity (.42) is the track's end value.
          Positioned(left: 78, top: 8, child: Part('mp-r', child: _dot(104, c.accent))),
          Positioned(left: 77, top: 37, child: Part.builder('mp-mark', builder: (_, v) => c.mark(size: 46, color: c.ink, draw: v.draw))),
        ]),
      );
      return _col(c, art, pre: 'mp', size: 50);
    },
    intro: (c) => [
      Tk('mp-l', const [Kf(o: 0, t: Tf(x: -56)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('mp-r', const [Kf(t: Tf(x: 56)), Kf(t: Tf())], spring: Spring.snappy, delay: 50),
      Tk('mp-r', const [Kf(o: 0), Kf(o: .42)], dur: 360, ease: Ease.out, delay: 50),
      // The heart draws where the two circles meet (every `[pathLength]` of
      // the mark at once).
      Moves.draw('mp-mark', 340, 420, Ease.out),
      ..._nameIn('mp', 460),
    ],
  ),

  // 2 — Name Card --------------------------------------------------------------
  SplashDef(
    id: 'pet-name-card',
    cat: 'pets',
    sub: 'adoption',
    name: 'Name Card',
    line: 'A rounded card rises with the logo at its top, the pet’s name and age on a chip, and the brand set across it.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Hearthling',
      'tagline': 'Shelter pets, ready for home',
      'mark': 'paw',
      'sale': 'Milo · 3 yrs',
      'bg': '#f3e6d6',
      'ink': '#2a1d14',
      'accent': '#b9572f',
      'homeBg': '#fffaf3',
      'homeInk': '#2a1d14'
    },
    build: (c) {
      final card = cmix(_white, .55, c.bg);
      // The card is `data-fit-box`: it shrinks to its content between 270
      // and 358 px, so a long name (and the nowrap tagline) keeps to its
      // inner width, 358 − 2 × 22 = 314 at most. The Column gets exactly
      // that room and each `Line` sets itself smaller to it, as fitName.
      return Center(
        child: Part(
          'nc-card',
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 270, maxWidth: 358),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(80, 50, 20, .14))],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('nc-mark', child: c.mark(size: 52, color: c.accent)),
                  const SizedBox(height: 20),
                  Part('nc-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
                  const SizedBox(height: 10),
                  Part('nc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                  const SizedBox(height: 18),
                  Part(
                    'nc-chip',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.accent, .14, card), borderRadius: BorderRadius.circular(999)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        child: Text(c.a.sale ?? '',
                            textAlign: TextAlign.center, style: SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1.2)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
    },
    intro: (c) => [
      Tk('nc-card', const [Kf(o: 0, t: Tf(y: 36, s: .96)), Kf(o: 1, t: Tf())], dur: 500, ease: Ease.out),
      _fadeUp('nc-mark', 180, 320, 8),
      _fadeUp('nc-chip', 300, 300, 6),
      ..._nameIn('nc', 420),
    ],
  ),

  // 3 — Confetti Dots ----------------------------------------------------------
  SplashDef(
    id: 'pet-confetti-dots',
    cat: 'pets',
    sub: 'adoption',
    name: 'Confetti Dots',
    line: 'The heart mark pops in and a ring of soft dots bursts out of it and settles around it, like a small welcome.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Welcomewag', 'tagline': 'Adoption days near you', 'mark': 'heart', 'bg': '#fdf3e3', 'ink': '#2b1e10', 'accent': '#e9802f', 'homeBg': '#fffaf2', 'homeInk': '#2b1e10'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final d in _cdDots)
            Positioned(left: 100 - d.s / 2, top: 100 - d.s / 2, child: Part('cd-dot${d.i}', child: _dot(d.s, d.i % 3 == 1 ? c.ink : c.accent))),
          Positioned(
            left: 52,
            top: 52,
            child: Part(
              'cd-disc',
              child: SizedBox(
                width: 96,
                height: 96,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .18, c.bg), shape: BoxShape.circle),
                  child: Center(child: c.mark(size: 54, color: c.accent)),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'cd', size: 46, gap: 18);
    },
    intro: (c) => [
      Moves.scaleIn('cd-disc', 0, from: .9, spring: Spring.soft),
      for (final d in _cdDots)
        Tk('cd-dot${d.i}', [const Kf(o: 0, t: Tf(x: 0, y: 0, s: .5)), Kf(o: d.op, t: Tf(x: d.dx, y: d.dy, s: 1))], dur: 560, ease: Ease.out, delay: 200 + d.i * 14),
      ..._nameIn('cd', 480),
    ],
  ),

  // ===================== PET TRACKER ==========================================

  // 4 — Ping Ring --------------------------------------------------------------
  SplashDef(
    id: 'pet-ping-ring',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Ping Ring',
    line: 'The pin sits on a soft disc; one thin ring draws round it, drifts outward and fades — a single quiet ping.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pawbeacon', 'tagline': 'A quiet check-in, any time', 'mark': 'pin', 'bg': '#0e1f24', 'ink': '#e8f7f3', 'accent': '#5fd3b4', 'homeBg': '#f3faf8', 'homeInk': '#0e1f24'},
    build: (c) {
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'pr-ring',
              child: Part.builder(
                'pr-arc',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 180), width: 180, height: 180, draw: v.draw, shapes: [
                  SvgShape.circle(90, 90, 58, stroke: c.accent, width: 2.5, start: -90),
                ]),
              ),
            ),
          ),
          Positioned(left: 42, top: 42, child: Part('pr-disc', child: _dot(96, cmix(c.accent, .2, c.bg)))),
          Positioned(left: 62, top: 60, child: Part('pr-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pr', size: 48, gap: 14);
    },
    intro: (c) => [
      Tk('pr-disc', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      _fadeUp('pr-mark', 100, 340, 8),
      Moves.draw('pr-arc', 120, 320, Ease.out),
      // The ring leaves once: one opacity track (in, hold, out) and one scale track.
      Tk('pr-ring', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: .9, t: Tf(s: 1), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.55), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 120),
      ..._nameIn('pr', 440),
    ],
  ),

  // 5 — Route Line -------------------------------------------------------------
  SplashDef(
    id: 'pet-route-line',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Route Line',
    line: 'A dotted walk route curves in from the lower left and ends on the logo, which settles on its disc.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Wanderleash', 'tagline': 'Every walk, traced gently', 'mark': 'paw', 'bg': '#10232b', 'ink': '#eaf6f8', 'accent': '#7cc8f0', 'homeBg': '#f2f8fb', 'homeInk': '#10232b'},
    build: (c) {
      final art = SizedBox(
        width: 240,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'rl-route',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 160), width: 240, height: 160, shapes: [
                SvgShape.circle(14, 146, 5, fill: c.accent, opacity: .7),
                // `stroke-dasharray="0 12"` with round caps: a row of dots.
                SvgShape.path('M14 146C58 150 48 92 84 88S98 64 112 62', stroke: c.accent, width: 5, dash: const [0, 12]),
              ]),
            ),
          ),
          Positioned(
            left: 112,
            top: 12,
            child: Part(
              'rl-disc',
              child: SizedBox(
                width: 96,
                height: 96,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .2, c.bg), shape: BoxShape.circle),
                  child: Center(child: c.mark(size: 54, color: c.ink)),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'rl', size: 46, gap: 24);
    },
    intro: (c) => [
      // The dots appear along the way, left to right (a reveal, not a draw: the dashes are the dots).
      Tk('rl-route', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, .52, 0, 0))], dur: 520, ease: Ease.inOut),
      Moves.scaleIn('rl-disc', 360, from: .9, spring: Spring.snappy),
      ..._nameIn('rl', 480, 280),
    ],
  ),

  // 6 — Collar Bead ------------------------------------------------------------
  SplashDef(
    id: 'pet-collar-bead',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Collar Bead',
    line: 'A collar circle draws round the logo and a small tag bead drops onto its lowest point and settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Collarly', 'tagline': 'Their day, on one quiet collar', 'mark': 'pin', 'bg': '#132126', 'ink': '#eef7f4', 'accent': '#f2b552', 'homeBg': '#f7f8f4', 'homeInk': '#132126'},
    build: (c) {
      final art = SizedBox(
        width: 180,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder(
              'cb-ring',
              // `transform="rotate(90 90 88)"`: the ring starts at 6 o'clock.
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 196), width: 180, height: 196, draw: v.draw, shapes: [
                SvgShape.circle(90, 88, 70, stroke: c.accent, width: 7, start: 90),
              ]),
            ),
          ),
          Positioned(
            left: 73,
            top: 150,
            child: Part(
              'cb-bead',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 34, 42), width: 34, height: 42, shapes: [
                SvgShape.circle(17, 9, 5, stroke: c.ink.withValues(alpha: .7), width: 2.5),
                SvgShape.circle(17, 27, 14, fill: c.accent),
                SvgShape.circle(17, 27, 5, fill: c.bg, opacity: .35),
              ]),
            ),
          ),
          Positioned(left: 60, top: 58, child: Part('cb-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cb', size: 46, gap: 18);
    },
    intro: (c) => [
      Moves.draw('cb-ring', 0, 460),
      _fadeUp('cb-mark', 140, 340, 8),
      Tk('cb-bead', const [Kf(t: Tf(y: -34)), Kf(t: Tf())], spring: Spring.soft, delay: 360),
      _fadeIn('cb-bead', 360, 200),
      ..._nameIn('cb', 470, 280),
    ],
  ),

  // 7 — Activity Bars ----------------------------------------------------------
  SplashDef(
    id: 'pet-activity-bars',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Activity Bars',
    line: 'Three rounded bars grow up from a base line like a day’s activity chart, then the name lands under them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pawmeter', 'tagline': 'A day of play, at a glance', 'mark': 'paw', 'bg': '#0f1d2a', 'ink': '#eaf3fb', 'accent': '#6fd0e8', 'homeBg': '#f3f8fc', 'homeInk': '#0f1d2a'},
    build: (c) {
      final art = SizedBox(
        width: 170,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          // Each bar's opacity is its track's end value.
          for (var i = 0; i < _abBars.length; i++)
            Positioned(
              left: _abBars[i].$1,
              top: 112 - _abBars[i].$2,
              child: Part('ab-bar$i',
                  origin: Alignment.bottomCenter,
                  child: SizedBox(
                      width: 32,
                      height: _abBars[i].$2,
                      child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(16))))),
            ),
          Positioned.fill(
            child: Part.builder(
              'ab-base',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 170, 124), width: 170, height: 124, draw: v.draw, shapes: [
                SvgShape.path('M8 120H162', stroke: c.ink.withValues(alpha: .3), width: 3),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ab', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Moves.draw('ab-base', 0, 340, Ease.out),
      for (var i = 0; i < _abBars.length; i++)
        Tk('ab-bar$i', [const Kf(o: 0, t: Tf(sy: .08)), Kf(o: _abBars[i].$3, t: const Tf())], dur: 460, ease: Ease.out, delay: 110 + i * 90),
      ..._nameIn('ab', 470),
    ],
  ),

  // 8 — Zone Settle ------------------------------------------------------------
  SplashDef(
    id: 'pet-zone-settle',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Zone Settle',
    line: 'A rounded, dashed home-zone outline scales softly in around the pin and holds, the pin resting inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Yardkeep', 'tagline': 'Home turf, softly watched', 'mark': 'pin', 'bg': '#102420', 'ink': '#eafaf3', 'accent': '#64dba0', 'homeBg': '#f2faf6', 'homeInk': '#102420'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'zs-zone',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 160), width: 220, height: 160, shapes: [
                SvgShape.rect(4, 4, 212, 152, rx: 52, fill: c.accent.withValues(alpha: .08), stroke: c.accent, width: 2.5, dash: const [10, 9]),
              ]),
            ),
          ),
          // Its opacity (.35) is the track's end value.
          Positioned(left: 94, top: 110, child: Part('zs-dot', child: _oval(32, 10, c.accent))),
          Positioned(left: 78, top: 46, child: Part('zs-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'zs', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('zs-zone', const [Kf(o: 0, t: Tf(s: 1.12)), Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out),
      Tk('zs-dot', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: .35, t: Tf())], dur: 360, ease: Ease.out, delay: 200),
      _fadeUp('zs-mark', 180, 380, 10),
      ..._nameIn('zs', 450),
    ],
  ),

  // 9 — Pin Fall ---------------------------------------------------------------
  SplashDef(
    id: 'pet-pin-fall',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Pin Fall',
    line: 'The pin drops onto its spot with one small bounce while its soft shadow spreads under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Whiskerpin', 'tagline': 'Always know their spot', 'mark': 'pin', 'bg': '#11202f', 'ink': '#eef4fb', 'accent': '#8fb8ff', 'homeBg': '#f4f7fc', 'homeInk': '#11202f'},
    build: (c) {
      final art = SizedBox(
        width: 140,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          // Its opacity (.3) is the track's end value.
          Positioned(left: 36, top: 112, child: Part('pf-shadow', child: _oval(68, 16, c.accent))),
          Positioned(left: 28, top: 12, child: Part('pf-pin', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pf', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('pf-pin', const [Kf(t: Tf(y: -64)), Kf(t: Tf())], spring: Spring.soft),
      _fadeIn('pf-pin', 0, 220),
      Tk('pf-shadow', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: .3, t: Tf())], dur: 480, ease: Ease.out, delay: 80),
      ..._nameIn('pf', 430),
    ],
  ),

  // 10 — Arc Sweep -------------------------------------------------------------
  SplashDef(
    id: 'pet-arc-sweep',
    cat: 'pets',
    sub: 'pettrack',
    name: 'Arc Sweep',
    line: 'A soft arc over the logo carries one bright stroke across, and the logo brightens as it passes.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Furscope', 'tagline': 'Gentle updates, all day long', 'mark': 'paw', 'bg': '#0c1a22', 'ink': '#e6f4f7', 'accent': '#7fe0c8', 'homeBg': '#f2f9f9', 'homeInk': '#0c1a22'},
    build: (c) {
      const arc = 'M20 132A90 90 0 0 1 200 132';
      const vb = Rect.fromLTWH(0, 0, 220, 140);
      final art = SizedBox(
        width: 220,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('as-track', child: SvgPaint(viewBox: vb, width: 220, height: 140, shapes: [SvgShape.path(arc, stroke: c.ink.withValues(alpha: .16), width: 4)])),
          ),
          // The beam: one dash (.22 of the arc) parked at offset .23, before
          // the path's start, until its track moves it.
          Positioned.fill(
            child: Part.builder(
              'as-beam',
              builder: (_, v) => SvgPaint(viewBox: vb, width: 220, height: 140, shapes: [
                SvgShape.path(arc, stroke: c.accent, width: 5, dash: const [.22, 1.3], dashOffset: v.v ?? .23, pathLength: 1),
              ]),
            ),
          ),
          // Its opacity (.4) is the track's end value.
          Positioned(left: 80, top: 66, child: Part('as-dim', child: c.mark(size: 60, color: c.ink))),
          Positioned(left: 80, top: 66, child: Part('as-lit', child: c.mark(size: 60, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'as', size: 48, gap: 22);
    },
    intro: (c) => [
      _fadeIn('as-track', 0, 300),
      Tk('as-dim', const [Kf(o: 0), Kf(o: .4)], dur: 300, ease: Ease.out, delay: 40),
      // One pass, one track: dash travels end to end while it fades in and out.
      Tk('as-beam', const [
        Kf(v: .23, o: 0, off: 0),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .8),
        Kf(v: -1.01, o: 0, off: 1),
      ], dur: 620, ease: Ease.inOut, delay: 100),
      Tk('as-lit', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 360),
      ..._nameIn('as', 470),
    ],
  ),
];

/// pet-confetti-dots: 12 dots on a ring from 12 o'clock, radius 92 / 80
/// alternating, offsets `toFixed(1)` as the HTML's `data-dx` / `data-dy`.
final List<({int i, double s, double dx, double dy, double op})> _cdDots = [
  for (var i = 0; i < 12; i++)
    () {
      final ang = -math.pi / 2 + (i / 12) * math.pi * 2;
      final r = i.isOdd ? 80.0 : 92.0;
      const sizes = [12.0, 8.0, 11.0, 14.0, 9.0, 10.0, 13.0, 10.0, 9.0, 14.0, 11.0, 8.0];
      return (
        i: i,
        s: sizes[i],
        dx: toFixed(math.cos(ang) * r, 1),
        dy: toFixed(math.sin(ang) * r, 1),
        op: i % 3 == 1 ? .28 : (i % 3 == 2 ? .55 : .9),
      );
    }(),
];

/// pet-activity-bars: (left, height, opacity) of each bar.
const List<(double, double, double)> _abBars = [(22, 56, .5), (69, 100, 1), (116, 74, .72)];
