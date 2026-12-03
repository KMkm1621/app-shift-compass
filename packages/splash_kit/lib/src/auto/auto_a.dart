// Auto & EV splashes A (variants/aut-a.js) — buy & sell cars (8), EV charging (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Calm, trustworthy, a little premium: no speed, no claims, nothing races —
// anything that drives moves at an even pace and stops gently. The only
// number shown is the app's own `sale`. Overshoot ≤ 1.08, no loops.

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

// ---- Local helpers (the aut-a.js helpers) -------------------------------------

/// aut-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// aut-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// aut-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// aut-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// An even, unhurried glide that still eases into its stop.
final Curve _glide = Ease.cb(.33, .55, .3, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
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

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 70 ms later (260 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 70, 260, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

final List<SplashDef> autoA = [
  // ===================== BUY & SELL CARS =======================================

  // 1 — Key Handover -----------------------------------------------------------
  SplashDef(
    id: 'aut-key-handover',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Key Handover',
    line: 'A car key slides in from the right and docks beside the logo; the name fades up under them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Keyloft', 'tagline': 'Your next car, handed over', 'mark': 'car', 'bg': '#101c2e', 'ink': '#f4f6fa', 'accent': '#f2b45a', 'homeBg': '#f5f7fb', 'homeInk': '#101c2e'},
    build: (c) {
      final key = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 96, 40), width: 96, height: 40, shapes: [
        SvgShape.rect(2, 4, 34, 32, rx: 12, fill: c.accent),
        SvgShape.circle(13, 20, 4.5, fill: c.bg),
        SvgShape.path('M36 15h52l6 5-6 5H74l-3 4-3-4h-4l-3 4-3-4H36z', fill: c.ink.withValues(alpha: .86)),
      ]);
      // A flex row 96 px tall, items centred, gap 14.
      final art = SizedBox(
        height: 96,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Part('kh-mark', child: c.mark(size: 88, color: c.ink)),
          const SizedBox(width: 14),
          Part('kh-key', child: key),
        ]),
      );
      return _col(c, art, pre: 'kh', size: 50, gap: 26);
    },
    intro: (c) => [
      Moves.scaleIn('kh-mark', 0, from: .92, dur: 380),
      _fadeIn('kh-key', 60, 240),
      Tk('kh-key', const [Kf(t: Tf(x: 150)), Kf(t: Tf())], dur: 560, ease: _glide, delay: 60),
      ..._nameIn('kh', 460),
    ],
  ),

  // 2 — Listing Flip -----------------------------------------------------------
  SplashDef(
    id: 'aut-listing-flip',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Listing Flip',
    line: 'A blank listing card turns face up to show the logo and the name, like a new car posted for sale.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lotcard', 'tagline': 'Cars listed by real owners', 'mark': 'car', 'bg': '#17222b', 'ink': '#eef3f6', 'accent': '#7cc4e8', 'homeBg': '#f3f7fa', 'homeInk': '#17222b'},
    build: (c) {
      final tint = cmix(c.ink, .07, c.bg);
      final r20 = BorderRadius.circular(20);
      Widget bar(double f) => FractionallySizedBox(widthFactor: f, child: _box(double.infinity, 8, c.ink.withValues(alpha: .14), 4));
      final card = Builder(builder: (context) {
        final b = cssBorderWidth(context, 1.5);
        // The blank back (`rotateY(180deg)`, backface hidden): two bars,
        // left 24 / right 24 / bottom 26 of the padding box (inside the
        // border), 70 % and 44 % of that width.
        final backFace = DecoratedBox(
          decoration: BoxDecoration(color: tint, borderRadius: r20, border: Border.all(color: cmix(c.ink, .18, transparent), width: b)),
          child: Stack(children: [
            Positioned(
              left: 24 + b,
              right: 24 + b,
              bottom: 26 + b,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [bar(.7), const SizedBox(height: 10), bar(.44)]),
            ),
          ]),
        );
        final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: backFace);
        // The face (`data-fit-box`): a flex column centred in the card,
        // padding 0 22: the mark, the name 20 under it, the nowrap tagline 10
        // under that. engine.js keeps a long name and the nowrap tagline to
        // the box's width less its padding (268 − 44 = 224, the border not
        // taken off), so both get exactly that room, centred.
        final front = DecoratedBox(
          decoration: BoxDecoration(color: tint, borderRadius: r20, border: Border.all(color: cmix(c.accent, .55, transparent), width: b)),
          child: Stack(children: [
            Positioned(
              left: 22,
              right: 22,
              top: b,
              bottom: b,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Part('lf-mark', child: c.mark(size: 72, color: c.accent)),
                const SizedBox(height: 20),
                Part('lf-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
                const SizedBox(height: 10),
                Part('lf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ]),
            ),
          ]),
        );
        return SizedBox(width: 268, height: 220, child: Part.builder('lf-turn', builder: (_, v) => Backface(t: v.t, back: back, child: front)));
      });
      return Center(child: Part('lf-card', child: card));
    },
    intro: (c) => [
      _fadeUp('lf-card', 0, 320, 14),
      // Starts showing its blank back, turns over once and settles (the
      // card's `perspective: 900px` written on the turn).
      Tk('lf-turn', const [Kf(t: Tf(persp: 900, rotY: -180)), Kf(t: Tf(persp: 900, rotY: 0))], dur: 560, ease: Ease.inOut, delay: 100),
      Moves.scaleIn('lf-mark', 440, from: .92, dur: 300),
      ..._nameIn('lf', 480, 340),
    ],
  ),

  // 3 — Showroom Light ---------------------------------------------------------
  SplashDef(
    id: 'aut-showroom-light',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Showroom Light',
    line: 'A soft circle of light widens from above, like a showroom spotlight, and reveals the logo on the floor.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lumenlot', 'tagline': 'Hand-picked cars, on show', 'mark': 'car', 'bg': '#0c0d12', 'ink': '#f6f3ec', 'accent': '#e8c98a', 'homeBg': '#f7f5f0', 'homeInk': '#0c0d12'},
    build: (c) {
      final a0 = c.accent.withValues(alpha: 0);
      final art = SizedBox(
        width: 240,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          // The beam: 300 × 356 from 170 px above, cut to a trapezoid.
          Positioned(
            left: -30,
            right: -30,
            top: -170,
            height: 356,
            child: ShapeClip(
              ClipPoly.pct(const [(.42, 0), (.58, 0), (1, 1), (0, 1)]),
              child: Part(
                'sl-beam',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [a0, c.accent.withValues(alpha: .16), c.accent.withValues(alpha: .18), a0],
                      stops: const [0, .4, .62, .94],
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          Positioned(
            left: 30,
            right: 30,
            top: 150,
            height: 34,
            child: Part('sl-floor', child: RadialGlow(colors: [c.accent.withValues(alpha: .3), a0])),
          ),
          Positioned(left: 66, top: 52, child: Part('sl-mark', child: c.mark(size: 108, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 50, gap: 24);
    },
    intro: (c) => [
      // The light opens from a point above, widening down over the stage.
      Tk('sl-beam', const [
        Kf(o: 0, clip: ClipCircle(Len.pct(0), cx: Len.pct(.5), cy: Len.pct(0))),
        Kf(o: 1, clip: ClipCircle(Len.pct(1.1), cx: Len.pct(.5), cy: Len.pct(0))),
      ], dur: 700, ease: Ease.out),
      Tk('sl-floor', const [Kf(o: 0, t: Tf(sx: .3)), Kf(o: 1, t: Tf(sx: 1))], dur: 520, ease: Ease.out, delay: 200),
      Moves.blurIn('sl-mark', 260, 460, 6, 4),
      ..._nameIn('sl', 460),
    ],
  ),

  // 4 — Road Line --------------------------------------------------------------
  SplashDef(
    id: 'aut-road-line',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Road Line',
    line: 'A dashed centre line runs in under the name at an easy pace and closes into one solid underline.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Laneward', 'tagline': 'Buy and sell, door to door', 'mark': 'car', 'bg': '#1b2420', 'ink': '#f1f4ef', 'accent': '#f0cf4f', 'homeBg': '#f4f6f2', 'homeInk': '#1b2420'},
    build: (c) {
      // 200 × 6, clip-path: inset(0 round 3px) over both layers.
      final line = ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 200,
          height: 6,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              top: 0,
              width: 352,
              height: 6,
              child: Part('rl-dash',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 352, 6), width: 352, height: 6, shapes: [
                    for (var i = 0; i < 9; i++) SvgShape.rect(i * 40.0, 0, 24, 6, rx: 3, fill: c.accent),
                  ])),
            ),
            Positioned.fill(
              child: Part.builder('rl-solid',
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 6), draw: v.draw, shapes: [SvgShape.path('M3 3H197', stroke: c.accent, width: 6)])),
            ),
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('rl-mark', child: c.mark(size: 76, color: c.ink)),
          const SizedBox(height: 22),
          Part('rl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          line,
          const SizedBox(height: 12),
          Part('rl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('rl-mark', 0, 380, 8),
      // The dashes glide in from the right at an even pace (one track each).
      Tk('rl-dash', const [Kf(t: Tf(x: 40)), Kf(t: Tf(x: -120))], dur: 620, ease: Ease.linear, delay: 60),
      Tk('rl-dash', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .3),
        Kf(o: 1, off: .7, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 680, ease: Ease.linear, delay: 60),
      // …and close into one solid underline.
      _draw('rl-solid', 420, 360, Ease.inOut),
      ..._nameIn('rl', 300),
    ],
  ),

  // 5 — Card Fan ---------------------------------------------------------------
  SplashDef(
    id: 'aut-card-fan',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Card Fan',
    line: 'Three listing card edges fan out behind the logo, then fold into one neat stack.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fanlane', 'tagline': 'Every car, side by side', 'mark': 'car', 'bg': '#241a30', 'ink': '#f6f1fa', 'accent': '#c9a6f2', 'homeBg': '#f8f5fb', 'homeInk': '#241a30'},
    build: (c) {
      // transform-origin 60px 150px = the card's bottom centre.
      Widget card(String part, double op) => Positioned(
            left: 30,
            top: 16,
            width: 120,
            height: 150,
            child: Part(
              part,
              origin: Alignment.bottomCenter,
              child: Builder(
                builder: (context) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.accent, op, c.bg),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cmix(c.accent, .6, transparent), width: cssBorderWidth(context, 1.5)),
                  ),
                ),
              ),
            ),
          );
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          card('cf-c1', .22),
          card('cf-c2', .30),
          card('cf-c3', .40),
          Positioned(left: 52, top: 52, child: Part('cf-mark', child: c.mark(size: 76, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cf', size: 48, gap: 26);
    },
    intro: (c) {
      Tk fan(String part, double deg, double dx, double sy, num delay) => Tk(part, [
            const Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx, rot: deg), off: .48, ease: Ease.inOut),
            Kf(o: 1, t: Tf(y: sy), off: 1),
          ], dur: 700, ease: Ease.linear, delay: delay);
      return [
        fan('cf-c1', -16, -22, -12, 0),
        fan('cf-c2', 16, 22, -6, 40),
        fan('cf-c3', 0, 0, 0, 80),
        Moves.scaleIn('cf-mark', 220, from: .9, dur: 400),
        ..._nameIn('cf', 460),
      ];
    },
  ),

  // 6 — Tag String -------------------------------------------------------------
  SplashDef(
    id: 'aut-tag-string',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Tag String',
    line: 'A blank tag on a string swings below the logo and slowly comes to rest.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Swingrow', 'tagline': 'A fair deal on every car', 'mark': 'car', 'bg': '#13262b', 'ink': '#eef7f6', 'accent': '#f39b6d', 'homeBg': '#f2f8f7', 'homeInk': '#13262b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 176);
      final art = SizedBox(
        width: 160,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 44, top: 0, child: Part('ts-mark', child: c.mark(size: 72, color: c.ink))),
          // transform-origin 80px 58px of the 160 × 176 swing.
          Positioned.fill(
            child: Part(
              'ts-swing',
              origin: const Alignment(0, 58 / 176 * 2 - 1),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: Part.builder('ts-string',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M80 58V104', stroke: c.ink.withValues(alpha: .6), width: 2.5)])),
                ),
                Positioned.fill(
                  child: Part('ts-card',
                      child: SvgPaint(viewBox: vb, shapes: [
                        SvgShape.path('M62 112l18-12 18 12v52a6 6 0 0 1-6 6H68a6 6 0 0 1-6-6z', fill: c.accent),
                        SvgShape.circle(80, 113, 4.5, fill: c.bg),
                      ])),
                ),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ts', size: 48, gap: 22);
    },
    intro: (c) => [
      _fadeUp('ts-mark', 0, 360, 6),
      _draw('ts-string', 80, 220, Ease.out),
      _fadeIn('ts-card', 160, 220),
      // A damped swing: each pass smaller, easing through the turns.
      Tk('ts-swing', const [
        Kf(t: Tf(rot: 14), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: -8), off: .32, ease: Ease.inOut),
        Kf(t: Tf(rot: 4), off: .6, ease: Ease.inOut),
        Kf(t: Tf(rot: -1.5), off: .82, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 740, ease: Ease.linear, delay: 100),
      ..._nameIn('ts', 460),
    ],
  ),

  // 7 — Drive In ---------------------------------------------------------------
  SplashDef(
    id: 'aut-drive-in',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Drive In',
    line: 'A simple car rolls in from the left at an easy, even pace, wheels turning, and stops gently on centre.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rollhaven', 'tagline': 'Find it, test it, drive it home', 'mark': 'car', 'bg': '#f1ede4', 'ink': '#1d2430', 'accent': '#2f6fd6', 'homeBg': '#faf8f3', 'homeInk': '#1d2430'},
    build: (c) {
      // Each wheel turns about its circle's centre (transform-box: fill-box):
      // a 36 px box round (x, 66), the stroke reaching r 15.
      Widget wheel(String part, int x) => Positioned(
            left: x - 18.0,
            top: 48,
            width: 36,
            height: 36,
            child: Part(part,
                child: SvgPaint(viewBox: Rect.fromLTWH(x - 18.0, 48, 36, 36), shapes: [
                  SvgShape.circle(x.toDouble(), 66, 12, fill: c.bg, stroke: c.ink, width: 6),
                  SvgShape.path('M$x 58V74M${x - 8} 66H${x + 8}', stroke: c.ink, width: 3),
                ])),
          );
      final car = SizedBox(
        width: 180,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 100), shapes: [
              SvgShape.path('M28 66H14V50l16-6 20-22h56l24 22 18 6v16h-12M66 66h48', stroke: c.ink, width: 6),
              SvgShape.path('M40 44h96', stroke: c.accent, width: 5),
              SvgShape.path('M86 24v20', stroke: c.ink, width: 5),
            ]),
          ),
          wheel('di-w1', 46),
          wheel('di-w2', 134),
        ]),
      );
      final art = SizedBox(
        width: 180,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -30,
            right: -30,
            top: 81,
            height: 3,
            // The track's opacity 0 → 1 replaces the inline `opacity: .18`
            // (the animation fills forwards), so the road ends at full ink.
            child: Part('di-road', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(2)))),
          ),
          Positioned.fill(child: Part('di-car', child: car)),
        ]),
      );
      return _col(c, art, pre: 'di', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      // Distance 220 px; wheel radius 15 px → 220 / 15 rad ≈ 840°, same curve.
      const dur = 760;
      return [
        Tk('di-road', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.out),
        _fadeIn('di-car', 0, 200),
        Tk('di-car', const [Kf(t: Tf(x: -220)), Kf(t: Tf())], dur: dur, ease: _glide),
        for (final w in ['di-w1', 'di-w2']) Tk(w, const [Kf(t: Tf(rot: -840)), Kf(t: Tf(rot: 0))], dur: dur, ease: _glide),
        ..._nameIn('di', 460, 360),
      ];
    },
  ),

  // 8 — Garage Door ------------------------------------------------------------
  SplashDef(
    id: 'aut-garage-door',
    cat: 'auto',
    sub: 'carbuy',
    name: 'Garage Door',
    line: 'A ribbed garage door rolls up inside its frame to show the logo waiting inside; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ribdoor Autos', 'tagline': 'Sell your car from home', 'mark': 'car', 'bg': '#1f1d1b', 'ink': '#f5f1ea', 'accent': '#e07a4b', 'homeBg': '#f8f5f0', 'homeInk': '#1f1d1b'},
    build: (c) {
      final door = DecoratedBox(
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3)),
        child: Stack(children: [
          for (var i = 0; i < 6; i++)
            Positioned(left: 0, right: 0, top: i * 22.0 + 20, height: 2, child: ColoredBox(color: c.bg.withValues(alpha: .35))),
        ]),
      );
      final art = SizedBox(
        width: 212,
        height: 166,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('gd-frame',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 212, 166), draw: v.draw, shapes: [
                      SvgShape.path('M4 164V18L106 2l102 16v146', stroke: c.ink, width: 5),
                    ])),
          ),
          // The opening: 176 × 138, clip-path inset(0).
          Positioned(
            left: 18,
            top: 26,
            width: 176,
            height: 138,
            child: ClipRect(
              child: Stack(children: [
                Positioned(left: 40, top: 24, child: Part('gd-mark', child: c.mark(size: 96, color: c.ink))),
                Positioned.fill(child: Part('gd-door', child: door)),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'gd', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('gd-frame', 0, 420, Ease.out),
      _fadeIn('gd-door', 20, 200),
      Tk('gd-door', const [Kf(t: Tf()), Kf(t: Tf(yp: -1.01))], dur: 520, ease: Ease.inOut, delay: 200),
      _fadeIn('gd-mark', 240, 360),
      ..._nameIn('gd', 460),
    ],
  ),

  // ===================== EV CHARGING ===========================================

  // 9 — Bolt Draw --------------------------------------------------------------
  SplashDef(
    id: 'aut-bolt-draw',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Bolt Draw',
    line: 'A lightning bolt outline strokes on, then fills with colour from the bottom up.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Voltwren', 'tagline': 'Charge on your way', 'mark': 'bolt', 'bg': '#07262b', 'ink': '#e8fbf8', 'accent': '#3fe0b8', 'homeBg': '#f0faf8', 'homeInk': '#07262b'},
    build: (c) {
      const d = 'M66 6 24 70h32l-8 50 48-68H62z';
      final art = SizedBox(
        width: 120,
        height: 126,
        child: Stack(clipBehavior: Clip.none, children: [
          // `clip-path` on an SVG path is taken on its fill box (the path's
          // own bounds, 24…96 × 6…120, no stroke), so the fill's part is that
          // box; inset(0) at the end trims its stroke there, as Chrome does.
          svgFillBox(const Rect.fromLTWH(24, 6, 72, 114), [SvgShape.path(d, fill: c.accent, stroke: c.accent, width: 7, cap: StrokeCap.butt)], part: 'bd-fill'),
          Positioned.fill(
            child: Part.builder('bd-line',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 120, 126), draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 7)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'bd', font: 'grotesk', size: 50, gap: 28);
    },
    intro: (c) => [
      _draw('bd-line', 0, 480, Ease.inOut),
      Tk('bd-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 340, ease: Ease.out, delay: 400),
      ..._nameIn('bd', 460),
    ],
  ),

  // 10 — Charge Bar ------------------------------------------------------------
  SplashDef(
    id: 'aut-charge-bar',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Charge Bar',
    line: "A battery outline draws on and fills to the app's charge level; the level and then the name follow.",
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Chargemere', 'tagline': 'Every charger, one app', 'mark': 'bolt', 'bg': '#0f1d24', 'ink': '#eef8fb', 'accent': '#5fd38d', 'homeBg': '#f2f8fa', 'homeInk': '#0f1d24', 'sale': '82% charged'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 92);
      final art = SizedBox(
        width: 200,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          // `stroke-linecap` unset on the shell: SVG's butt ends while it draws.
          Positioned.fill(
            child: Part.builder('cb-shell',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.rect(3, 3, 178, 86, rx: 18, stroke: c.ink, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(
            child: Part.builder('cb-nub', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M190 32v28', stroke: c.ink, width: 7)])),
          ),
          Positioned(
            left: 14,
            top: 14,
            width: 156,
            height: 64,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Part('cb-fill', origin: Alignment.centerLeft, child: ColoredBox(color: c.accent, child: const SizedBox.expand())),
            ),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 16),
          Part('cb-level', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 17, weight: FontWeight.w600, color: c.accent, height: 1))),
          const SizedBox(height: 22),
          Part('cb-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
          const SizedBox(height: 12),
          Part('cb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final m = RegExp(r'(\d{1,3})\s*%').firstMatch(c.a.sale ?? '');
      final level = math.max(.08, math.min(1.0, m != null ? int.parse(m.group(1)!) / 100 : .8));
      return [
        _draw('cb-shell', 0, 400, Ease.inOut),
        _draw('cb-nub', 260, 160, Ease.out),
        Tk('cb-fill', [const Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: level))], dur: 520, ease: Ease.out, delay: 200),
        _fadeUp('cb-level', 400, 300, 6),
        ..._nameIn('cb', 460),
      ];
    },
  ),
];
