// Auto & EV splashes C (variants/aut-c.js) — car service, car wash and fuel
// prices.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Calm and trustworthy, a little premium; the car wash is allowed to play a
// little (foam, brushes, spray). Nothing races: anything that moves goes at an
// even pace and stops gently; no claims, the only number is the app's `sale`.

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

// ---- Local helpers (the aut-c.js helpers) --------------------------------------

/// aut-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// aut-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// aut-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// aut-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// aut-c.js `calm`: a soft in-out for lifts and passes.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in, the tagline rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// An SVG of a [w] × [h] viewBox at its own size.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// The four-key opacity track `0 →(out) 1 @a, 1 @b →(exit / [e2]) 0`.
List<Kf> _inHoldOut(double a, double b, [Curve e2 = Ease.exit]) => [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: 1, off: a),
      Kf(o: 1, off: b, ease: e2),
      const Kf(o: 0, off: 1),
    ];

final List<SplashDef> autoC = [
  // ===================== CAR SERVICE ==========================================

  // 1 — Lift Rise --------------------------------------------------------------
  SplashDef(
    id: 'aut-lift-rise',
    cat: 'auto',
    sub: 'carservice',
    name: 'Lift Rise',
    line: 'The car settles onto a lift bar between two posts, then the bar raises it a few pixels and holds it level.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Liftline', 'tagline': 'Your car, in good hands', 'mark': 'car', 'bg': '#eef0f2', 'ink': '#1b2129', 'accent': '#d9582a', 'homeBg': '#f7f8f9', 'homeInk': '#1b2129'},
    build: (c) {
      const postR = BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomLeft: Radius.circular(1), bottomRight: Radius.circular(1));
      Widget post(int i, double x) =>
          Positioned(left: x, top: 30, child: Part('lr-post$i', child: _box(8, 116, cmix(c.ink, .26, c.bg), postR)));
      final art = SizedBox(
        width: 212,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 146, child: Part('lr-ground', child: _box(212, 4, cmix(c.ink, .16, c.bg), BorderRadius.circular(2)))),
          post(0, 10),
          post(1, 194),
          Positioned.fill(
            child: Part('lr-lift',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 14, top: 118, child: Part('lr-bar', child: _box(184, 10, c.accent, BorderRadius.circular(5)))),
                  Positioned(left: 46, top: -1, child: Part('lr-car', child: c.mark(size: 120, color: c.ink))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'lr', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      _fadeIn('lr-ground', 0, 260),
      for (var i = 0; i < 2; i++)
        Tk('lr-post$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 360, ease: Ease.out, delay: 30 + i * 50),
      Tk('lr-bar', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: 1, t: Tf(sx: 1))], dur: 340, ease: Ease.out, delay: 120),
      Tk('lr-car', const [Kf(o: 0, t: Tf(y: -10)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 170),
      // The lift raises bar and car together, a few pixels, and holds level.
      Tk('lr-lift', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -14))], dur: 440, ease: _calm, delay: 470),
      ..._nameIn('lr', 560),
    ],
  ),

  // 2 — Tool Row ---------------------------------------------------------------
  SplashDef(
    id: 'aut-tool-row',
    cat: 'auto',
    sub: 'carservice',
    name: 'Tool Row',
    line: 'A screwdriver, a ratchet and a spanner rise in turn, then fade back behind the car mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Toolbench', 'tagline': 'Servicing, booked in minutes', 'mark': 'car', 'bg': '#16191e', 'ink': '#f2efe9', 'accent': '#f08a3c', 'homeBg': '#f6f4f0', 'homeInk': '#16191e'},
    build: (c) {
      SvgShape p(String d) => SvgShape.path(d, stroke: c.ink, width: 4.5);
      SvgShape o(double cx, double cy, double r) => SvgShape.circle(cx, cy, r, stroke: c.ink, width: 4.5);
      final tools = [
        // screwdriver: handle, collar, shaft, tip
        [p('M22 8h12a3 3 0 0 1 3 3v26a3 3 0 0 1-3 3H22a3 3 0 0 1-3-3V11a3 3 0 0 1 3-3zM24 16v16M32 16v16'), p('M28 40v54M24 94h8')],
        // ratchet: round head with a drive square, long handle
        [o(28, 20, 13), p('M24 16h8v8h-8z'), p('M28 33v58')],
        // spanner: open jaw at the top, ring at the bottom
        [p('M20 8v10a8 8 0 0 0 16 0V8M28 26v52'), o(28, 88, 8)],
      ];
      final art = SizedBox(
        width: 240,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) Positioned(left: 16 + i * 76.0, top: 8, child: Part('tw-tool$i', child: _svg(56, 104, tools[i]))),
          Positioned(
            left: 62,
            top: -2,
            width: 116,
            height: 116,
            child: Part('tw-disc', child: RadialGlow(colors: [c.bg, c.bg, transparent], stops: const [0, .72, 1], premul: true)),
          ),
          Positioned(left: 66, top: 2, child: Part('tw-mark', child: c.mark(size: 108, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'tw', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('tw-tool$i', const [Kf(t: Tf(y: 26)), Kf(t: Tf())], dur: 400, ease: Ease.out, delay: i * 80),
        // One opacity track each: up to full, hold, back to a faint row.
        Tk('tw-tool$i', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .34),
          Kf(o: 1, off: .55, ease: Ease.inOut),
          Kf(o: .16, off: 1),
        ], dur: 760, ease: Ease.linear, delay: i * 80),
      ],
      _fadeIn('tw-disc', 380, 300),
      Tk('tw-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 400),
      ..._nameIn('tw', 540),
    ],
  ),

  // ===================== CAR WASH =============================================

  // 3 — Foam Blobs -------------------------------------------------------------
  SplashDef(
    id: 'aut-foam-blobs',
    cat: 'auto',
    sub: 'carwash',
    name: 'Foam Blobs',
    line: 'Soft foam bubbles float up and pop away, and the sparkle mark comes up clean through them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foamly', 'tagline': 'A spotless car, no queue', 'mark': 'spark', 'bg': '#1d5ea8', 'ink': '#ffffff', 'accent': '#bfe3ff', 'homeBg': '#eef6ff', 'homeInk': '#0f2f55'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      final art = SizedBox(
        width: 212,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _foam.length; i++)
            Positioned(
              left: _foam[i].$1 - _foam[i].$3 / 2,
              top: _foam[i].$2 - _foam[i].$3 / 2,
              width: _foam[i].$3,
              height: _foam[i].$3,
              child: Part('fb-blob$i',
                  child: const Stack(fit: StackFit.expand, children: [
                    ClipOval(
                      child: RadialGlow.circleAt(
                        colors: [white, white, Color(0x9EFFFFFF), Color(0x47FFFFFF)],
                        stops: [0, .18, .46, 1],
                        at: Offset(.34, .30),
                      ),
                    ),
                    InsetShadow(color: Color(0xB3FFFFFF), spread: 1.5, oval: true),
                  ])),
            ),
          Positioned(left: 52, top: 31, child: Part('fb-mark', child: c.mark(size: 108, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'fb', size: 50, gap: 24);
    },
    intro: (c) {
      const order = [0, 4, 2, 6, 1, 5, 3, 8, 7];
      return [
        // Each bubble: one track that floats up, swells a touch, then fades.
        for (var i = 0; i < _foam.length; i++)
          Tk('fb-blob$i', const [
            Kf(o: 0, t: Tf(y: 46, s: .7), off: 0, ease: Ease.out),
            Kf(o: .95, t: Tf(y: 18, s: .9), off: .3, ease: _calm),
            Kf(o: 0, t: Tf(y: -34, s: 1.06), off: 1),
          ], dur: 640, ease: Ease.linear, delay: order[i] * 34),
        _blurIn('fb-mark', 300, 420, 14),
        ..._nameIn('fb', 560),
      ];
    },
  ),

  // 4 — Squeegee Clear ---------------------------------------------------------
  SplashDef(
    id: 'aut-squeegee-clear',
    cat: 'auto',
    sub: 'carwash',
    name: 'Squeegee Clear',
    line: 'A squeegee blade wipes a misted pane from top to bottom and leaves the car mark crisp behind it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Squeegly', 'tagline': 'Streak-free, every visit', 'mark': 'car', 'bg': '#eaf4fb', 'ink': '#0d2a44', 'accent': '#1592b8', 'homeBg': '#f6fbff', 'homeInk': '#0d2a44'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      const drops = [(30.0, 30.0, 5.0), (62.0, 98.0, 4.0), (170.0, 36.0, 6.0), (188.0, 104.0, 4.0), (118.0, 116.0, 5.0), (96.0, 22.0, 3.0)];
      final r26 = BorderRadius.circular(26);
      final art = SizedBox(
        width: 220,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sq-pane',
                child: Stack(fit: StackFit.expand, children: [
                  DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .05, c.bg), borderRadius: r26)),
                  InsetShadow(color: cmix(c.ink, .14, transparent), spread: 2, radius: 26),
                ])),
          ),
          Positioned(left: 54, top: 12, child: Part('sq-mark', child: c.mark(size: 112, color: c.ink))),
          Positioned.fill(
            child: Part('sq-mist',
                child: ClipRRect(
                  borderRadius: r26,
                  child: Stack(fit: StackFit.expand, children: [
                    ColoredBox(color: cmix(white, .62, c.bg)),
                    for (final (x, y, r) in drops)
                      Positioned(
                        left: x - r,
                        top: y - r,
                        width: r * 2,
                        height: r * 2,
                        child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .12, transparent), shape: BoxShape.circle)),
                      ),
                  ]),
                )),
          ),
          Positioned(
            left: -10,
            top: -5,
            width: 240,
            height: 10,
            child: Part('sq-blade',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 112, top: -24, child: _box(16, 26, cmix(c.ink, .8, c.bg), BorderRadius.circular(5))),
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(5)))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sq', font: 'sans', size: 44, gap: 32);
    },
    intro: (c) => [
      _fadeIn('sq-pane', 0, 240),
      _fadeIn('sq-mark', 0, 240),
      _fadeIn('sq-mist', 0, 200),
      // The mist is cleared exactly where the blade has passed.
      Tk('sq-mist', [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(1, 0, 0, 0))], dur: 480, ease: Ease.inOut, delay: 260),
      Tk('sq-blade', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: 140))], dur: 480, ease: Ease.inOut, delay: 260),
      Tk('sq-blade', _inHoldOut(.16, .84), dur: 640, ease: Ease.linear, delay: 150),
      ..._nameIn('sq', 580),
    ],
  ),

  // 5 — Brush Roller -----------------------------------------------------------
  SplashDef(
    id: 'aut-brush-roller',
    cat: 'auto',
    sub: 'carwash',
    name: 'Brush Roller',
    line: 'Two upright roller brushes close in on the car from either side, spinning down to a stop as they reach it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brushwell', 'tagline': 'The wash that takes care', 'mark': 'car', 'bg': '#0f2f4a', 'ink': '#f1f7fc', 'accent': '#3fc1c9', 'homeBg': '#f2f8fc', 'homeInk': '#0f2f4a'},
    build: (c) {
      // Bristle bands, 16 px apart, long enough to turn four bands either way.
      Widget roller(String cls, double x) => Positioned(
            left: x,
            top: 0,
            width: 34,
            height: 150,
            child: Part(cls,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: ColoredBox(color: c.accent)),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: -80,
                      height: 320,
                      child: Part('$cls-s',
                          child: Stack(clipBehavior: Clip.none, children: [
                            for (var i = 0; i < 20; i++)
                              Positioned(
                                left: 4,
                                right: 4,
                                top: i * 16.0,
                                height: 6,
                                child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.bg, .28, transparent), borderRadius: BorderRadius.circular(3))),
                              ),
                          ])),
                    ),
                  ]),
                )),
          );
      final art = SizedBox(
        width: 228,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 54, top: 15, child: Part('br-car', child: c.mark(size: 120, color: c.ink))),
          roller('br-r1', 0),
          roller('br-r2', 194),
        ]),
      );
      return _col(c, art, pre: 'br', size: 50, gap: 26);
    },
    intro: (c) {
      const dur = 700;
      // Each roller slides in from its side while its bristles spin, and both
      // slow to a stop together as it reaches the car (left spins down, right up).
      List<Tk> roll(String cls, double dx, double dy, int delay) => [
            Tk(cls, [
              Kf(o: 0, t: Tf(x: dx), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(x: dx * .55), off: .3, ease: Ease.out),
              const Kf(o: 1, t: Tf(), off: 1),
            ], dur: dur, ease: Ease.linear, delay: delay),
            Tk('$cls-s', [Kf(t: Tf(y: dy)), const Kf(t: Tf())], dur: dur, ease: Ease.out, delay: delay),
          ];
      return [
        ...roll('br-r1', -64, -64, 30),
        ...roll('br-r2', 64, 64, 90),
        Moves.scaleIn('br-car', 220, from: .94, dur: 420),
        ..._nameIn('br', 580),
      ];
    },
  ),

  // 6 — Roofline Gleam ---------------------------------------------------------
  SplashDef(
    id: 'aut-roofline-gleam',
    cat: 'auto',
    sub: 'carwash',
    name: 'Roofline Gleam',
    line: 'One soft light glides along the car mark’s roofline, front to back, and fades as the name settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sheenline', 'tagline': 'A showroom shine, any day', 'mark': 'car', 'bg': '#101820', 'ink': '#eef2f6', 'accent': '#ffd37a', 'homeBg': '#f5f7f9', 'homeInk': '#101820'},
    build: (c) {
      final art = SizedBox(
        width: 136,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('rg-mark', child: c.mark(size: 136, color: c.ink))),
          Positioned.fill(
            child: Part.builder('rg-gleam',
                builder: (_, v) => SvgPaint(width: 136, height: 136, shapes: [
                      SvgShape.path('M13 32 21 21H41L51 32', stroke: c.accent, width: 4.5, dash: const [.22, 2], dashOffset: v.v ?? .22, pathLength: 1),
                    ])),
          ),
          // The dot's CSS rest transform (the roofline's first corner) is
          // never seen: its translate track holds that key before and after.
          Positioned(
            left: 0,
            top: 0,
            width: 26,
            height: 26,
            child: Part('rg-dot',
                child: RadialGlow(
                  colors: [const Color(0xFFFFFFFF), const Color(0xFFFFFFFF), cmix(c.accent, .7, transparent), transparent],
                  stops: const [0, .22, .46, 1],
                  premul: true,
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'rg', size: 48, gap: 18);
    },
    intro: (c) {
      const dur = 540, delay = 300;
      final fade = _inHoldOut(.16, .74);
      return [
        Tk('rg-mark', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
        // A short bright stretch of the roofline travels front to back …
        Tk('rg-gleam', const [Kf(v: .22), Kf(v: -.78)], dur: dur, ease: Ease.linear, delay: delay),
        Tk('rg-gleam', fade, dur: dur, ease: Ease.linear, delay: delay),
        // … with a soft glow at its head, corner to corner at the same speed:
        // `ROOF` × 136 / 64 − 13, toFixed(1).
        Tk('rg-dot', const [
          Kf(t: Tf(x: 14.6, y: 55.0), off: 0),
          Kf(t: Tf(x: 31.6, y: 31.6), off: .281),
          Kf(t: Tf(x: 74.1, y: 31.6), off: .693),
          Kf(t: Tf(x: 95.4, y: 55.0), off: 1),
        ], dur: dur, ease: Ease.linear, delay: delay),
        Tk('rg-dot', fade, dur: dur, ease: Ease.linear, delay: delay),
        ..._nameIn('rg', 500),
      ];
    },
  ),

  // 7 — Defog ------------------------------------------------------------------
  SplashDef(
    id: 'aut-defog',
    cat: 'auto',
    sub: 'carwash',
    name: 'Defog',
    line: 'A rear-window outline draws on, a soft haze lifts off it, and three wavy heat lines rise inside, left to right.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mistless', 'tagline': 'Clear glass, inside and out', 'mark': 'car', 'bg': '#16212d', 'ink': '#e8f1f8', 'accent': '#8ccff5', 'homeBg': '#f3f7fb', 'homeInk': '#16212d'},
    build: (c) {
      // The rear-defrost sign in a 160 × 120 viewBox at 192 × 144: a window,
      // three wavy lines rising with arrowheads.
      const win = 'M22 92L14 30Q12 18 26 16Q80 6 134 16Q148 18 146 30L138 92Q137 100 128 100H32Q23 100 22 92Z';
      const vb = Rect.fromLTWH(0, 0, 160, 120);
      Widget svg(List<SvgShape> shapes, [double draw = 1]) => SvgPaint(viewBox: vb, width: 192, height: 144, draw: draw, shapes: shapes);
      final art = SizedBox(
        width: 192,
        height: 144,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part.builder('df-win', builder: (_, v) => svg([SvgShape.path(win, stroke: c.ink, width: 5)], v.draw))),
          for (var i = 0; i < 3; i++) ...[
            Positioned.fill(
                child: Part.builder('df-wave$i',
                    builder: (_, v) => svg([SvgShape.path('M${56 + i * 24} 86c-6-4-6-12 0-16s6-12 0-16s-6-12 0-16', stroke: c.accent, width: 5)], v.draw))),
            Positioned.fill(
                child: Part('df-head$i', child: svg([SvgShape.path('M${49 + i * 24} 45L${56 + i * 24} 37L${63 + i * 24} 45', stroke: c.accent, width: 5)]))),
          ],
          Positioned(
            left: -24,
            top: -16,
            width: 240,
            height: 176,
            child: Part('df-haze',
                child: RadialGlow(
                  colors: [cmix(c.ink, .40, c.bg), cmix(c.ink, .40, c.bg), transparent],
                  stops: const [0, .42, 1],
                  premul: true,
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'df', size: 50, gap: 30);
    },
    intro: (c) => [
      _draw('df-win', 0, 440, Ease.out),
      // The haze: one track — in over the glass, then lifts and thins away.
      Tk('df-haze', const [
        Kf(o: 0, t: Tf(y: 8, s: .92), off: 0, ease: Ease.out),
        Kf(o: .9, t: Tf(y: 0, s: .96), off: .24, ease: Ease.inOut),
        Kf(o: 0, t: Tf(y: -30, s: 1.08), off: 1),
      ], dur: 780, ease: Ease.linear),
      // Heat lines rise in turn, each topped by its arrowhead.
      for (var i = 0; i < 3; i++) ...[
        _draw('df-wave$i', 300 + i * 90, 340, Ease.out),
        _fadeIn('df-head$i', 560 + i * 90, 200),
      ],
      ..._nameIn('df', 560),
    ],
  ),

  // 8 — Droplet Draw -----------------------------------------------------------
  SplashDef(
    id: 'aut-droplet-draw',
    cat: 'auto',
    sub: 'carwash',
    name: 'Droplet Draw',
    line: 'A water droplet outline draws on, fills from the bottom with the accent, and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Dropshine', 'tagline': 'Wash, rinse, drive on', 'mark': 'spark', 'bg': '#f4f9ff', 'ink': '#0c2440', 'accent': '#2b7fe0', 'homeBg': '#ffffff', 'homeInk': '#0c2440'},
    build: (c) {
      const d = 'M52 6C52 6 14 52 14 82a38 38 0 0 0 76 0C90 52 52 6 52 6Z';
      final art = SizedBox(
        width: 104,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          // The fill's clip-path box is the path's own box (an SVG element's
          // reference box, no stroke): x 14–90, y 6–120.
          svgFillBox(const Rect.fromLTWH(14, 6, 76, 114), [SvgShape.path(d, fill: c.accent)], part: 'dd-fill'),
          Positioned.fill(
              child: Part.builder('dd-line', builder: (_, v) => _svg(104, 128, [SvgShape.path(d, stroke: c.accent, width: 5)], draw: v.draw))),
          Positioned.fill(
              child: Part.builder('dd-shine',
                  builder: (_, v) =>
                      _svg(104, 128, const [SvgShape.path('M34 78c0 10 6 18 15 21', stroke: Color(0xFFFFFFFF), width: 5, opacity: .85)], draw: v.draw))),
        ]),
      );
      return _col(c, art, pre: 'dd', size: 50, gap: 28);
    },
    intro: (c) => [
      _draw('dd-line', 0, 460, Ease.out),
      Tk('dd-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 400, ease: Ease.out, delay: 320),
      _draw('dd-shine', 620, 260, Ease.out),
      ..._nameIn('dd', 560),
    ],
  ),

  // 9 — Wash Arch --------------------------------------------------------------
  SplashDef(
    id: 'aut-wash-arch',
    cat: 'auto',
    sub: 'carwash',
    name: 'Wash Arch',
    line: 'A wash arch lowers over the car mark, its nozzles give one soft spray, then it lifts away.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Archwash', 'tagline': 'Drive in, shine out', 'mark': 'car', 'bg': '#e9f2fb', 'ink': '#10263d', 'accent': '#2a72d1', 'homeBg': '#f7fbff', 'homeInk': '#10263d'},
    build: (c) {
      const xs = [52, 76, 100, 124, 148];
      final art = SizedBox(
        width: 200,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 44, top: 48, child: Part('wa-car', child: c.mark(size: 112, color: c.ink))),
          Positioned.fill(
            child: Part('wa-arch',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: _svg(200, 164, [
                      SvgShape.path('M12 160V46a34 34 0 0 1 34-34h108a34 34 0 0 1 34 34v114', stroke: c.accent, width: 10, join: StrokeJoin.miter),
                      for (final x in xs) SvgShape.circle(x.toDouble(), 17, 4, fill: c.bg),
                    ]),
                  ),
                  Positioned.fill(
                    child: Part('wa-spray',
                        child: _svg(200, 164, [
                          for (final x in xs)
                            SvgShape.path('M$x 28v14M${x - 7} 29l-4 12M${x + 7} 29l4 12', stroke: c.accent, width: 2.5, opacity: .7, join: StrokeJoin.miter),
                        ])),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'wa', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('wa-car', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 60),
      // The arch: down, a short hold for the spray, then up and away.
      Tk('wa-arch', const [
        Kf(t: Tf(y: -44), off: 0, ease: Ease.out),
        Kf(t: Tf(y: 0), off: .42),
        Kf(t: Tf(y: 0), off: .62, ease: Ease.exit),
        Kf(t: Tf(y: -52), off: 1),
      ], dur: 900, ease: Ease.linear),
      Tk('wa-arch', _inHoldOut(.22, .68), dur: 900, ease: Ease.linear),
      Tk('wa-spray', const [
        Kf(o: 0, t: Tf(y: -4), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0), off: .4, ease: Ease.inOut),
        Kf(o: 0, t: Tf(y: 4), off: 1),
      ], dur: 400, ease: Ease.linear, delay: 340),
      ..._nameIn('wa', 560),
    ],
  ),

  // ===================== FUEL PRICES ==========================================

  // 10 — Pin Drop --------------------------------------------------------------
  SplashDef(
    id: 'aut-pin-drop',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Pin Drop',
    line: 'A map pin swings down into place, rocking once on its tip before it stands still, and its centre fills with the accent dot.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pumpmap', 'tagline': 'Fuel prices along your route', 'mark': 'pin', 'bg': '#fff6e5', 'ink': '#2a1c06', 'accent': '#c96f00', 'homeBg': '#fffbf3', 'homeInk': '#2a1c06'},
    build: (c) {
      final art = SizedBox(
        width: 104,
        height: 116,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 30,
            top: 104,
            width: 44,
            height: 10,
            child: Part('pd-shadow',
                child: DecoratedBox(
                    decoration: BoxDecoration(color: cmix(c.ink, .18, transparent), borderRadius: const BorderRadius.all(Radius.elliptical(22, 5))))),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 104,
            height: 104,
            // transform-origin: 50% 92% (the pin's tip).
            child: Part('pd-pin',
                origin: const Alignment(0, .84),
                child: Stack(clipBehavior: Clip.none, children: [
                  c.mark(size: 104, color: c.ink),
                  // (32 × 104 / 64 − 8, 25 × 104 / 64 − 8), toFixed(1).
                  Positioned(
                    left: 44.0,
                    top: 32.6,
                    width: 16,
                    height: 16,
                    child: Part('pd-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'pd', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('pd-pin', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out),
      // Lowers on a slant, rocks once on its tip and stands still (no bounce).
      Tk('pd-pin', const [
        Kf(t: Tf(y: -34, rot: -16), off: 0, ease: Ease.out),
        Kf(t: Tf(y: 0, rot: 7), off: .42, ease: Ease.inOut),
        Kf(t: Tf(y: 0, rot: -2.5), off: .72, ease: Ease.inOut),
        Kf(t: Tf(y: 0, rot: 0), off: 1),
      ], dur: 780, ease: Ease.linear),
      Tk('pd-shadow', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: 80),
      Tk('pd-dot', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 520),
      ..._nameIn('pd', 580),
    ],
  ),
];

/// Foam Blobs' bubbles: x, y (centre, in the art box), size.
const List<(double, double, double)> _foam = [
  (34, 118, 34),
  (70, 146, 24),
  (96, 104, 44),
  (138, 140, 30),
  (168, 110, 38),
  (56, 84, 20),
  (150, 72, 22),
  (112, 152, 18),
  (186, 150, 20),
];
