// Home services splashes E (variants/hsv-e.js) — Lawn & garden, Care at home.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Trust and calm first — someone is coming into your home: objects and soft
// shapes, never people; care at home has no bounce, no urgency and no medical
// symbols, the garden pair allows one small settle (≤ 1.08). No loops.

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

// ---- Local helpers (the hsv-e.js helpers) -------------------------------------

/// hsv-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hsv-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// hsv-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// hsv-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
  'sans' => SplashFonts.wordSans(c.ink, size: size),
  'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
  _ => SplashFonts.word(c.ink, size: size),
};

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, List<Widget> after = const []}) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ...after,
    ],
  ),
);

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 90 ms
/// later.
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `nameSoft(c, pre, d)`: care at home — the name only rises and clears, a
/// touch slower.
List<Tk> _nameSoft(String pre, num d) => [_fadeUp('$pre-word', d, 420, 8), _fadeUp('$pre-tag', d + 100, 340, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) => SizedBox(
  width: w,
  height: h,
  child: DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: radius),
  ),
);

/// JS `toFixed(n)` of a coordinate, back to a number.
double _fx(double v, int n) => double.parse(v.toStringAsFixed(n));

/// Circle Close's three arcs: from [a0]° (0 = 12 o'clock) a third of the way
/// round, the end points `toFixed(2)` as the HTML writes them.
String _ccArc(double a0) {
  const r = 72.0, cc = 80.0;
  String p(double deg) {
    final a = (deg - 90) * math.pi / 180;
    return '${(cc + math.cos(a) * r).toStringAsFixed(2)} ${(cc + math.sin(a) * r).toStringAsFixed(2)}';
  }

  return 'M${p(a0)}A72 72 0 0 1 ${p(a0 + 120)}';
}

final List<SplashDef> homeservicesE = [
  // ===================== LAWN & GARDEN =========================================

  // 1 — Rain Sprout -------------------------------------------------------------
  SplashDef(
    id: 'hsv-rain-sprout',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Rain Sprout',
    line: 'Three raindrops fall one after another; the logo pops up where the last one lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dewfield', 'tagline': 'Lawns kept green', 'mark': 'leaf', 'bg': '#14321f', 'ink': '#eef8e6', 'accent': '#7fcf62', 'homeBg': '#f3f8ef', 'homeInk': '#14321f'},
    build: (c) {
      Widget drop(int i, double x, double y) => Positioned(
        left: x - 7,
        top: y - 20,
        child: Part(
          'rs-drop$i',
          child: SvgPaint(
            viewBox: const Rect.fromLTWH(0, 0, 14, 20),
            width: 14,
            height: 20,
            shapes: [SvgShape.path('M7 0C9 5 14 9 14 13.5A7 7 0 0 1 0 13.5C0 9 5 5 7 0Z', fill: c.accent)],
          ),
        ),
      );
      // 36 × 10 with a 2 px border (border-box), border-radius 50 %.
      Widget ring(int i, double x, double y) => Positioned(
        left: x - 18,
        top: y - 5,
        child: Part(
          'rs-ring$i',
          child: SizedBox(
            width: 36,
            height: 10,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: c.accent, width: 2),
                borderRadius: const BorderRadius.all(Radius.elliptical(18, 5)),
              ),
            ),
          ),
        ),
      );
      final art = SizedBox(
        width: 170,
        height: 150,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ring(0, 32, 140),
            ring(1, 138, 140),
            drop(0, 32, 140),
            drop(1, 138, 140),
            drop(2, 85, 100),
            // transform-origin: 40px 70px of the 80 × 80 mark.
            Positioned(
              left: 45,
              top: 60,
              child: Part(
                'rs-mark',
                origin: const Alignment(0, 70 / 80 * 2 - 1),
                child: c.mark(size: 80, color: c.accent),
              ),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'rs', font: 'grotesk', size: 50, gap: 26);
    },
    intro: (c) {
      // Each drop: appears high, falls at a steady speed and is gone on landing.
      Tk fall(int i, num delay, double dy) => Tk(
        'rs-drop$i',
        [Kf(o: 0, t: Tf(y: -dy), off: 0), Kf(o: 1, t: Tf(y: -dy * .7), off: .25), const Kf(o: 1, t: Tf(y: 0), off: .9), const Kf(o: 0, t: Tf(y: 2), off: 1)],
        dur: 300,
        ease: Ease.linear,
        delay: delay,
      );
      return [
        fall(0, 0, 110),
        fall(1, 140, 110),
        fall(2, 280, 90),
        // A small ring where each of the first two lands (one track: in, out).
        for (var i = 0; i < 2; i++)
          Tk(
            'rs-ring$i',
            const [Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out), Kf(o: .7, t: Tf(s: .9), off: .35, ease: Ease.out), Kf(o: 0, t: Tf(s: 1.4), off: 1)],
            dur: 420,
            ease: Ease.linear,
            delay: 270 + i * 140,
          ),
        // The logo pops where the last drop lands (soft spring, ≈ 1 % overshoot).
        Moves.scaleIn('rs-mark', 540, from: .6, spring: Spring.soft),
        ..._nameIn('rs', 560),
      ];
    },
  ),

  // 2 — Vine Ring ---------------------------------------------------------------
  SplashDef(
    id: 'hsv-vine-ring',
    cat: 'homeservices',
    sub: 'garden',
    name: 'Vine Ring',
    line: 'A vine draws a ring around the logo and two leaves open on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ivyhollow', 'tagline': 'Gardens, gently tended', 'mark': 'sun', 'bg': '#f2f0e4', 'ink': '#1f3a26', 'accent': '#4f9a4a', 'homeBg': '#faf9f2', 'homeInk': '#1f3a26'},
    build: (c) {
      const r = 74.0, cc = 86.0;
      // Each leaf hangs from a point on the ring (x, y `toFixed(1)`), turned
      // deg − 50 (or + 130 flipped) about it; the leaf SVG is 34 × 18 with
      // its base at (0, 9) on that point.
      Widget leaf(int i, double deg, bool flip) {
        final a = (deg - 90) * math.pi / 180;
        final x = _fx(cc + math.cos(a) * r, 1), y = _fx(cc + math.sin(a) * r, 1);
        return Positioned(
          left: x,
          top: y - 9,
          child: Transform.rotate(
            angle: (deg + (flip ? 130 : -50)) * math.pi / 180,
            alignment: Alignment.centerLeft,
            child: Part(
              'vr-leaf$i',
              origin: Alignment.centerLeft,
              child: SvgPaint(
                viewBox: const Rect.fromLTWH(0, 0, 34, 18),
                width: 34,
                height: 18,
                shapes: [
                  SvgShape.path('M0 9C8 -1 24 -2 34 9 24 20 8 19 0 9Z', fill: c.accent),
                  SvgShape.path('M2 9H26', stroke: c.bg.withValues(alpha: c.bg.a * .55), width: 1.6),
                ],
              ),
            ),
          ),
        );
      }

      final art = SizedBox(
        width: 172,
        height: 172,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Part.builder(
                'vr-ring',
                builder: (_, v) => SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 172, 172),
                  draw: v.draw,
                  shapes: [SvgShape.circle(cc, cc, r, stroke: c.accent, width: 4, start: -90)],
                ),
              ),
            ),
            leaf(0, 130, false),
            leaf(1, 290, true),
            Positioned(
              left: 52,
              top: 52,
              child: Part('vr-mark', child: c.mark(size: 68, color: c.ink)),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'vr', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('vr-ring', 0, 560, Ease.inOut),
      // The leaves open as the vine passes them (130° then 290°).
      for (var i = 0; i < 2; i++)
        Tk(
          'vr-leaf$i',
          const [Kf(o: 0, t: Tf(rot: -35, s: .5)), Kf(o: 1, t: Tf(rot: 0, s: 1))],
          dur: 380,
          ease: Ease.out,
          delay: 280 + i * 140,
        ),
      Tk(
        'vr-mark',
        const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))],
        dur: 420,
        ease: Ease.out,
        delay: 160,
      ),
      ..._nameIn('vr', 460),
    ],
  ),

  // ===================== CARE AT HOME ==========================================

  // 3 — Cupped Hands ------------------------------------------------------------
  SplashDef(
    id: 'hsv-cupped-hands',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Cupped Hands',
    line: 'Two soft curves rise from below and cup the logo, then settle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hearthkeep', 'tagline': 'Care that comes to you', 'mark': 'heart', 'bg': '#f6efe6', 'ink': '#2e2520', 'accent': '#c7774f', 'homeBg': '#fbf7f2', 'homeInk': '#2e2520'},
    build: (c) {
      // The paths set no linejoin (SVG's miter); smooth curves, no corners.
      Widget curve(String part, String d) => Positioned.fill(
        child: Part(
          part,
          child: SvgPaint(
            viewBox: const Rect.fromLTWH(0, 0, 168, 150),
            shapes: [SvgShape.path(d, stroke: c.accent, width: 7, join: StrokeJoin.miter)],
          ),
        ),
      );
      final art = SizedBox(
        width: 168,
        height: 150,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            curve('ch-l', 'M18 50C14 96 40 132 78 140'),
            curve('ch-r', 'M150 50C154 96 128 132 90 140'),
            Positioned(
              left: 48,
              top: 40,
              child: Part('ch-mark', child: c.mark(size: 72, color: c.ink)),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'ch', size: 46, gap: 26);
    },
    intro: (c) => [
      // Both curves rise and lean in a little, the right one a beat later.
      Tk(
        'ch-l',
        const [Kf(o: 0, t: Tf(x: -6, y: 26)), Kf(o: 1, t: Tf())],
        dur: 640,
        ease: Ease.out,
      ),
      Tk(
        'ch-r',
        const [Kf(o: 0, t: Tf(x: 6, y: 26)), Kf(o: 1, t: Tf())],
        dur: 640,
        ease: Ease.out,
        delay: 70,
      ),
      Tk(
        'ch-mark',
        const [Kf(o: 0, t: Tf(y: 8, s: .95)), Kf(o: 1, t: Tf())],
        dur: 480,
        ease: Ease.out,
        delay: 200,
      ),
      ..._nameSoft('ch', 400),
    ],
  ),

  // 4 — Thread Loop -------------------------------------------------------------
  SplashDef(
    id: 'hsv-thread-loop',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Thread Loop',
    line: 'One thread draws a loose loop around the logo and ties a small knot just under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Kinloop',
      'tagline': 'Looking after the ones you love',
      'mark': 'monogram',
      'bg': '#f3eee9',
      'ink': '#2a2430',
      'accent': '#b0566c',
      'homeBg': '#faf7f4',
      'homeInk': '#2a2430',
    },
    build: (c) {
      // One path in the 150 × 160 art box: a loop round the logo, then a small
      // tie under it. It stays above the name, so a long name or tagline never
      // meets the thread.
      const d =
          'M58 132C20 116 16 14 75 12C134 10 132 112 94 132C86 136 80 138 75 142'
          'C66 148 64 158 75 158C86 158 84 148 75 142C70 138 62 140 56 146';
      return Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // position: absolute; left: 50%; top: 0; margin-left: −75px — under
            // the positioned column items that follow it.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 160,
              child: OverflowBox(
                minWidth: 150,
                maxWidth: 150,
                child: Part.builder(
                  'tl-thread',
                  builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 150, 160),
                    width: 150,
                    height: 160,
                    draw: v.draw,
                    shapes: [SvgShape.path(d, stroke: c.accent, width: 3)],
                  ),
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: Center(
                    child: Part('tl-mark', child: c.mark(size: 72, color: c.ink)),
                  ),
                ),
                const SizedBox(height: 30),
                Part('tl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
                const SizedBox(height: 12),
                Part('tl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ],
            ),
          ],
        ),
      );
    },
    intro: (c) => [
      _draw('tl-thread', 0, 800, Ease.cb(.45, .05, .25, 1)),
      Tk(
        'tl-mark',
        const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())],
        dur: 440,
        ease: Ease.out,
        delay: 140,
      ),
      ..._nameSoft('tl', 380),
    ],
  ),

  // 5 — Warm Glow ---------------------------------------------------------------
  SplashDef(
    id: 'hsv-warm-glow',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Warm Glow',
    line: 'A blurred warm circle comes into focus and the logo fades in inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowhaven', 'tagline': 'Warmth, kindness, company', 'mark': 'heart', 'bg': '#2a1f1c', 'ink': '#fbeee2', 'accent': '#f0a35e', 'homeBg': '#fbf5ef', 'homeInk': '#2a1f1c'},
    build: (c) {
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Part(
                'wg-disc',
                child: ClipOval(
                  child: RadialGlow.circleAt(colors: [cmix(c.accent, .62, c.bg), cmix(c.accent, .34, c.bg)], stops: const [0, 1], at: const Offset(.5, .42)),
                ),
              ),
            ),
            Part('wg-mark', child: c.mark(size: 72, color: c.ink)),
          ],
        ),
      );
      return _col(c, art, pre: 'wg', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk(
        'wg-disc',
        const [Kf(o: 0, t: Tf(s: 1.14), blur: 14), Kf(o: 1, t: Tf(s: 1), blur: 0)],
        dur: 640,
        ease: Ease.out,
      ),
      Tk(
        'wg-mark',
        const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())],
        dur: 440,
        ease: Ease.out,
        delay: 280,
      ),
      ..._nameSoft('wg', 400),
    ],
  ),

  // 6 — Lit Doorway -------------------------------------------------------------
  SplashDef(
    id: 'hsv-lit-doorway',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Lit Doorway',
    line: 'A front door swings open and warm light spills out across the background.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lanternway', 'tagline': 'Someone kind at the door', 'mark': 'house', 'bg': '#1c2230', 'ink': '#f6efe3', 'accent': '#f3c27a', 'homeBg': '#f8f4ec', 'homeInk': '#1c2230'},
    build: (c) {
      const r55 = Radius.circular(55), r3 = Radius.circular(3);
      const doorR = BorderRadius.only(topLeft: r55, topRight: r55, bottomRight: r3, bottomLeft: r3);
      const r60 = Radius.circular(60), r4 = Radius.circular(4);
      final art = SizedBox(
        width: 120,
        height: 170,
        child: Part(
          'ld-door',
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                left: 5,
                top: 5,
                right: 5,
                bottom: 5,
                child: Part(
                  'ld-light',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: doorR,
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cmix(c.accent, .7, const Color(0xFFFFFFFF)), c.accent]),
                    ),
                  ),
                ),
              ),
              // perspective: 520px on the leaf's parent (origin its centre);
              // the leaf turns on its left edge (transform-origin 0 50%).
              Positioned.fill(
                left: 5,
                top: 5,
                right: 5,
                bottom: 5,
                child: Perspective(
                  depth: 520,
                  child: Part(
                    'ld-leaf',
                    origin: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: BoxDecoration(borderRadius: doorR, color: cmix(c.ink, .14, c.bg)),
                      child: Stack(children: [Positioned(right: 14, top: 92, child: _box(8, 8, c.accent, BorderRadius.circular(4)))]),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(topLeft: r60, topRight: r60, bottomRight: r4, bottomLeft: r4),
                    border: Border.all(color: cmix(c.ink, .82, c.bg), width: 5),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      // The spill: 560 × 620 centred on the stage, raised 120 px (margin
      // −430 0 0 −280 → left 195 − 280 = −85, top 422 − 430 = −8);
      // transform-origin 50 % 40 %.
      return Stack(
        fit: StackFit.expand,
        children: [
          StageBox(
            children: [
              Positioned(
                left: -85,
                top: -8,
                width: 560,
                height: 620,
                child: Part(
                  'ld-spill',
                  origin: const Alignment(0, -.2),
                  child: RadialGlow(
                    colors: [
                      c.accent.withValues(alpha: c.accent.a * .26),
                      c.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _col(c, art, pre: 'ld', size: 46, gap: 30),
        ],
      );
    },
    intro: (c) => [
      _fadeIn('ld-door', 0, 280),
      // The door turns away on its hinge; the light behind it comes up.
      Tk(
        'ld-leaf',
        const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: -72))],
        dur: 560,
        ease: Ease.inOut,
        delay: 200,
      ),
      _fadeIn('ld-light', 240, 420),
      // Warm light spreads across the room.
      Tk(
        'ld-spill',
        const [Kf(o: 0, t: Tf(sx: .45, sy: .35)), Kf(o: 1, t: Tf(s: 1))],
        dur: 560,
        ease: Ease.out,
        delay: 300,
      ),
      ..._nameSoft('ld', 420),
    ],
  ),

  // 7 — Slow Rise ---------------------------------------------------------------
  SplashDef(
    id: 'hsv-slow-rise',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Slow Rise',
    line: 'The logo and the name float up a few pixels on one long, gentle ease.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gentlebrook', 'tagline': 'Steady care, every day', 'mark': 'house', 'bg': '#eef1ec', 'ink': '#24332c', 'accent': '#5f8a74', 'homeBg': '#f7f9f6', 'homeInk': '#24332c'},
    build: (c) {
      final art = Part(
        'sr-mark',
        child: SizedBox(
          width: 92,
          height: 92,
          child: DecoratedBox(
            decoration: BoxDecoration(color: cmix(c.accent, .16, c.bg), borderRadius: BorderRadius.circular(30)),
            child: Center(child: c.mark(size: 60, color: c.accent)),
          ),
        ),
      );
      return _col(c, art, pre: 'sr', size: 46, gap: 26);
    },
    intro: (c) {
      final ease = Ease.cb(.22, .8, .3, 1);
      Tk rise(String part, num delay, int dur) => Tk(
        part,
        const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())],
        dur: dur,
        ease: ease,
        delay: delay,
      );
      return [rise('sr-mark', 0, 760), rise('sr-word', 150, 680), rise('sr-tag', 250, 600)];
    },
  ),

  // 8 — Circle Close ------------------------------------------------------------
  SplashDef(
    id: 'hsv-circle-close',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Circle Close',
    line: 'A ring draws in three pieces that meet and close into one circle behind the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Roundcare', 'tagline': 'Close to home, close to you', 'mark': 'heart', 'bg': '#f4eef4', 'ink': '#2d2433', 'accent': '#8a5fa8', 'homeBg': '#faf7fa', 'homeInk': '#2d2433'},
    build: (c) {
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < 3; i++)
              Positioned.fill(
                child: Part.builder(
                  'cc-seg$i',
                  builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 160, 160),
                    draw: v.draw,
                    shapes: [SvgShape.path(_ccArc(i * 120.0), stroke: c.accent, width: 6)],
                  ),
                ),
              ),
            Positioned(
              left: 44,
              top: 44,
              child: Part('cc-mark', child: c.mark(size: 72, color: c.ink)),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'cc', size: 46, gap: 28);
    },
    intro: (c) => [
      // Each piece draws most of its third, pauses with a gap, then closes it
      // (dashoffset 1 → .16 → 0; engine.js starts a 1 at 1.02: draw −.02).
      for (var i = 0; i < 3; i++)
        Tk(
          'cc-seg$i',
          const [Kf(draw: -.02, off: 0, ease: Ease.out), Kf(draw: .84, off: .62, ease: Ease.inOut), Kf(draw: 1, off: 1)],
          dur: 640,
          ease: Ease.linear,
          delay: i * 70,
        ),
      Tk(
        'cc-mark',
        const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())],
        dur: 440,
        ease: Ease.out,
        delay: 260,
      ),
      ..._nameSoft('cc', 400),
    ],
  ),

  // 9 — Visit Tick --------------------------------------------------------------
  SplashDef(
    id: 'hsv-visit-tick',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Visit Tick',
    line: 'A ring appears, a small check draws inside it, and the next visit time fades in under the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Dropby',
      'tagline': 'Visits you can count on',
      'mark': 'check',
      'sale': 'Tomorrow · 9:00',
      'bg': '#e9f0f2',
      'ink': '#1d2c33',
      'accent': '#3d7f8f',
      'homeBg': '#f6f9fa',
      'homeInk': '#1d2c33',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 112, 112);
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The ring is an SVG element: its transform-origin is the SVG's
            // 0 0 (no transform-box), so it scales from the top-left corner.
            Positioned.fill(
              child: Part(
                'vt-ring',
                origin: Alignment.topLeft,
                child: SvgPaint(
                  viewBox: vb,
                  shapes: [SvgShape.circle(56, 56, 50, fill: cmix(c.accent, .12, c.bg), stroke: c.accent, width: 5)],
                ),
              ),
            ),
            Positioned.fill(
              child: Part.builder(
                'vt-check',
                builder: (_, v) => SvgPaint(
                  viewBox: vb,
                  draw: v.draw,
                  shapes: [SvgShape.path('M35 57 50 72 78 42', stroke: c.accent, width: 7)],
                ),
              ),
            ),
          ],
        ),
      );
      // display: flex; align-items: center; gap: 8px; 600 14px/1.2 Inter.
      final visit = Part(
        'vt-visit',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _box(7, 7, c.accent, BorderRadius.circular(3.5)),
            const SizedBox(width: 8),
            Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1.2)),
          ],
        ),
      );
      return _col(c, art, pre: 'vt', font: 'sans', size: 46, gap: 28, after: [const SizedBox(height: 18), visit]);
    },
    intro: (c) => [
      Tk(
        'vt-ring',
        const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))],
        dur: 380,
        ease: Ease.out,
      ),
      _draw('vt-check', 240, 340, Ease.out),
      ..._nameSoft('vt', 340),
      _fadeUp('vt-visit', 540, 320, 6),
    ],
  ),

  // 10 — Roof Door --------------------------------------------------------------
  SplashDef(
    id: 'hsv-roof-door',
    cat: 'homeservices',
    sub: 'homecare',
    name: 'Roof Door',
    line: 'A simple house outline draws on, and the logo takes the place of its front door.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gablewell', 'tagline': 'Help at home, room by room', 'mark': 'heart', 'bg': '#f7f2ea', 'ink': '#2b2a26', 'accent': '#b8684a', 'homeBg': '#fcf9f4', 'homeInk': '#2b2a26'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 196, 170);
      Widget drawn(String part, String d) => Positioned.fill(
        child: Part.builder(
          part,
          builder: (_, v) => SvgPaint(
            viewBox: vb,
            draw: v.draw,
            shapes: [SvgShape.path(d, stroke: c.ink, width: 6)],
          ),
        ),
      );
      // Roof, then the walls with a door-width gap at the foot for the logo.
      final art = SizedBox(
        width: 196,
        height: 170,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            drawn('rd-roof', 'M14 78 98 12 182 78'),
            drawn('rd-walls', 'M68 164H32V66M164 66V164H128'),
            Positioned(
              left: 72,
              top: 114,
              child: Part('rd-mark', child: c.mark(size: 52, color: c.accent)),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'rd', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('rd-roof', 0, 420, Ease.inOut),
      _draw('rd-walls', 220, 440, Ease.inOut),
      Tk(
        'rd-mark',
        const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())],
        dur: 420,
        ease: Ease.out,
        delay: 420,
      ),
      ..._nameSoft('rd', 400),
    ],
  ),
];
