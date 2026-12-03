// Home services splashes B (variants/hsv-b.js) — handyman & repairs, beauty at home.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Trust and calm first — someone is coming into your home: drawn objects and
// soft shapes, never people; no prices, no claims; overshoot ≤ 1.08, no
// flashes, no shakes, no loops.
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

// ---- Local helpers (the hsv-b.js helpers) -------------------------------------

/// hsv-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hsv-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// hsv-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `{opacity: 0, transform: scale(s)} → {opacity: 1, transform: none}` on
/// [Ease.out].
Tk _scaleIn(String part, num delay, double from, int dur) => Moves.scaleIn(part, delay, from: from, dur: dur);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `nameSlide(c, pre, d)`: the name slides in 18 px from the left, the
/// tagline follows 90 ms later.
List<Tk> _nameSlide(String pre, num d) => [
      Tk('$pre-word', const [Kf(o: 0, t: Tf(x: -18)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: d),
      _fadeUp('$pre-tag', d + 90, 300, 6),
    ];

/// A soft highlight band: `linear-gradient(90deg, white 0, white a, white 0)`.
Widget _glint(double a) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          const Color(0x00FFFFFF),
          Color.fromRGBO(255, 255, 255, a),
          const Color(0x00FFFFFF),
        ]),
      ),
    );

/// The glint's one pass: in, held, out (`offset` .3 / .7), linear.
Tk _glintFade(String part, int dur, num delay) => Tk(
    part,
    const [Kf(o: 0, off: 0), Kf(o: 1, off: .3), Kf(o: 1, off: .7), Kf(o: 0, off: 1)],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

/// A drawn-on stroke in a [w] × [h] SVG (viewBox = the box).
Widget _drawn(String part, double w, double h, SvgShape shape) =>
    Part.builder(part, builder: (_, v) => SvgPaint(shapes: [shape], viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: v.draw));

/// A bead: `border-radius: 50%; background: radial-gradient(circle at 35%
/// 30%, #fff, accent 60%)`.
Widget _bead(double s, Color accent) => SizedBox.square(
      dimension: s,
      child: ClipOval(
        child: RadialGlow.circleAt(colors: [const Color(0xFFFFFFFF), accent], stops: const [0, .6], at: const Offset(.35, .3)),
      ),
    );

final List<SplashDef> homeservicesB = [
  // ===================== HANDYMAN & REPAIRS ===================================

  // 1 — Screw Turn ------------------------------------------------------------
  SplashDef(
    id: 'hsv-screw-turn',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Screw Turn',
    line: 'A large slotted screw head turns once while it shrinks to a dot, and the logo takes its place; the name slides in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Torqline', 'tagline': 'Small fixes, done today', 'mark': 'wrench', 'bg': '#1f2a33', 'ink': '#f4f1ea', 'accent': '#f2a541', 'homeBg': '#f6f4ef', 'homeInk': '#1f2a33'},
    build: (c) {
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('st-screw',
                child: Center(
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 96, 96), width: 96, height: 96, shapes: [
                    SvgShape.circle(48, 48, 44, fill: c.accent),
                    SvgShape.circle(48, 48, 36, stroke: c.bg, width: 3, opacity: .22),
                    SvgShape.rect(16, 43, 64, 10, rx: 5, fill: c.bg),
                  ]),
                )),
          ),
          Positioned(left: 12, top: 12, child: Part('st-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'st', font: 'grotesk', size: 46);
    },
    intro: (c) => [
      // One turn while shrinking from a big head to a small dot.
      Tk('st-screw', const [Kf(t: Tf(rot: 0, s: 1.9)), Kf(t: Tf(rot: 360, s: .18))], dur: 560, ease: Ease.inOut),
      Tk('st-screw', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .8, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 620, ease: Ease.linear),
      Tk('st-mark', const [Kf(o: 0, t: Tf(s: .6, rot: -40)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 440),
      ..._nameSlide('st', 560),
    ],
  ),

  // 2 — Tape Measure ----------------------------------------------------------
  SplashDef(
    id: 'hsv-tape-measure',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Tape Measure',
    line: 'A tape line runs out from the left with its tick marks; the logo appears at its end and the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inchwell', 'tagline': 'Measured twice, fixed once', 'mark': 'house', 'bg': '#f6f1e6', 'ink': '#22262b', 'accent': '#e7b321', 'homeBg': '#fbf8f1', 'homeInk': '#22262b'},
    build: (c) {
      final tick = c.ink.withValues(alpha: .72);
      final ticks = [
        for (var i = 0; i < 19; i++) SvgShape.rect(10.0 + i * 10 - 1, 2, 2, i % 5 == 0 ? 14 : 8, rx: 1, fill: tick),
      ];
      final art = SizedBox(
        width: 268,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 18,
            width: 200,
            height: 28,
            child: Part('tm-tape',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 28), width: 200, height: 28, shapes: [
                  SvgShape.rect(0, 0, 200, 28, rx: 4, fill: c.accent),
                  ...ticks,
                ])),
          ),
          Positioned(left: 206, top: 2, child: Part('tm-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'tm', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) => [
      Tk('tm-tape', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 4)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 4))], dur: 520, ease: Ease.out),
      Tk('tm-mark', const [Kf(o: 0, t: Tf(x: -14, s: .85)), Kf(o: 1, t: Tf())], spring: Spring.snappy, delay: 380),
      ..._nameIn('tm', 500),
    ],
  ),

  // 3 — Snap Tiles ------------------------------------------------------------
  SplashDef(
    id: 'hsv-snap-tiles',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Snap Tiles',
    line: 'Four square tiles slide in from the four edges and lock into one block; the logo sits on top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tilewright', 'tagline': 'Every job, squared away', 'mark': 'house', 'bg': '#12343b', 'ink': '#f3f7f6', 'accent': '#4fb3a5', 'homeBg': '#f2f7f6', 'homeInk': '#12343b'},
    build: (c) {
      // `border-radius: tl tr br bl`.
      Widget t(String cls, double x, double y, List<double> r) => Positioned(
            left: x,
            top: y,
            child: Part(cls,
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(r[0]),
                        topRight: Radius.circular(r[1]),
                        bottomRight: Radius.circular(r[2]),
                        bottomLeft: Radius.circular(r[3]),
                      ),
                    ),
                  ),
                )),
          );
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          t('ti-a', 0, 0, const [18, 6, 6, 6]),
          t('ti-b', 72, 0, const [6, 18, 6, 6]),
          t('ti-c', 72, 72, const [6, 6, 18, 6]),
          t('ti-d', 0, 72, const [6, 6, 6, 18]),
          Positioned(left: 34, top: 34, child: Part('ti-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ti', font: 'grotesk', size: 44);
    },
    intro: (c) {
      const from = [('ti-a', Tf(x: -200)), ('ti-b', Tf(y: -340)), ('ti-c', Tf(x: 200)), ('ti-d', Tf(y: 340))];
      return [
        for (var i = 0; i < from.length; i++) Tk(from[i].$1, [Kf(o: 0, t: from[i].$2), const Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: i * 70),
        _scaleIn('ti-mark', 470, .9, 320),
        ..._nameIn('ti', 540),
      ];
    },
  ),

  // 4 — Spark Fix -------------------------------------------------------------
  SplashDef(
    id: 'hsv-spark-fix',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Spark Fix',
    line: 'A dim, blurred logo tile pulls into sharp focus and one soft highlight passes over it once.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Mendly', 'tagline': 'Your home, back in order', 'mark': 'wrench', 'bg': '#232136', 'ink': '#f5f3ff', 'accent': '#9d8cff', 'homeBg': '#f6f5fc', 'homeInk': '#232136'},
    build: (c) {
      // `border-radius: 30px; overflow: hidden`, the glint inside.
      final art = Part('sf-tile',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: SizedBox(
              width: 120,
              height: 120,
              child: ColoredBox(
                color: c.accent,
                child: Stack(children: [
                  Center(child: c.mark(size: 72, color: c.bg)),
                  Positioned(left: -30, top: -60, width: 44, height: 240, child: Part('sf-glint', child: _glint(.7))),
                ]),
              ),
            ),
          ));
      return _col(c, art, pre: 'sf', size: 48);
    },
    intro: (c) => [
      // Dim and soft, then into focus (one track: opacity + blur + scale).
      Tk('sf-tile', const [
        Kf(o: 0, blur: 10, t: Tf(s: 1.06), off: 0, ease: Ease.out),
        Kf(o: .4, blur: 8, t: Tf(s: 1.05), off: .25, ease: Ease.out),
        Kf(o: 1, blur: 0, t: Tf(), off: 1),
      ], dur: 600, ease: Ease.linear),
      // One soft highlight crosses once.
      Tk('sf-glint', const [Kf(t: Tf(rot: 24)), Kf(t: Tf(x: 190, rot: 24))], dur: 460, ease: Ease.inOut, delay: 440),
      _glintFade('sf-glint', 460, 440),
      ..._nameIn('sf', 480),
    ],
  ),

  // ===================== BEAUTY AT HOME =======================================

  // 5 — Petal Unfold ----------------------------------------------------------
  SplashDef(
    id: 'hsv-petal-unfold',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Petal Unfold',
    line: 'Three curved petal strokes draw one after another around the logo at the centre, and the ring turns softly to rest.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Petalcall', 'tagline': 'Beauty, booked to your door', 'mark': 'leaf', 'bg': '#fbf0ec', 'ink': '#3b1d27', 'accent': '#c9577a', 'homeBg': '#fdf8f6', 'homeInk': '#3b1d27'},
    build: (c) {
      SvgShape petal(double deg) =>
          SvgShape.path('M80 42C62 32 62 12 80 2C98 12 98 32 80 42Z', xf: SvgXf.rotate(deg, 80, 80), stroke: c.accent, width: 4);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('pu-ring',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < 3; i++) _drawn('pu-p$i', 160, 160, petal(i * 120.0)),
                ])),
          ),
          Positioned(left: 56, top: 56, child: Part('pu-mark', child: c.mark(size: 48, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pu', size: 46);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _draw('pu-p$i', i * 110, 440),
      Tk('pu-ring', const [Kf(t: Tf(rot: -24)), Kf(t: Tf(rot: 0))], dur: 820, ease: Ease.out),
      _scaleIn('pu-mark', 300, .9, 360),
      ..._nameIn('pu', 480),
    ],
  ),

  // 6 — Soft Bloom ------------------------------------------------------------
  SplashDef(
    id: 'hsv-soft-bloom',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Soft Bloom',
    line: 'A wide, blurred glow of the accent colour tightens into a crisp round badge carrying the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bloomroom', 'tagline': 'Salon calm, at home', 'mark': 'monogram', 'bg': '#2a1a24', 'ink': '#fbeef3', 'accent': '#e27a9c', 'homeBg': '#fcf5f8', 'homeInk': '#2a1a24'},
    build: (c) {
      final art = SizedBox(
        width: 124,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          // `border-radius: 50%; background: radial-gradient(circle at 50%
          // 45%, color-mix(accent 78%, #fff), accent 70%)`.
          Positioned.fill(
            child: Part('sb-glow',
                child: ClipOval(
                  child: RadialGlow.circleAt(
                    colors: [cmix(c.accent, .78, const Color(0xFFFFFFFF)), c.accent],
                    stops: const [0, .7],
                    at: const Offset(.5, .45),
                  ),
                )),
          ),
          Positioned(left: 28, top: 28, child: Part('sb-mark', child: c.mark(size: 68, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'sb', size: 48);
    },
    intro: (c) => [
      Tk('sb-glow', const [
        Kf(o: 0, blur: 16, t: Tf(s: 1.7), off: 0, ease: Ease.out),
        Kf(o: .7, blur: 16, t: Tf(s: 1.6), off: .22, ease: Ease.out),
        Kf(o: 1, blur: 0, t: Tf(s: 1), off: 1),
      ], dur: 660, ease: Ease.linear),
      _scaleIn('sb-mark', 400, .92, 340),
      ..._nameIn('sb', 500),
    ],
  ),

  // 7 — Curtain Part ----------------------------------------------------------
  SplashDef(
    id: 'hsv-curtain-part',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Curtain Part',
    line: 'The background splits down the middle and its two halves slide apart like curtains to reveal the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Velvet Visit', 'tagline': 'Your stylist, in your living room', 'mark': 'spark', 'bg': '#f4ece6', 'ink': '#2e1c1a', 'accent': '#b8644f', 'homeBg': '#fbf7f4', 'homeInk': '#2e1c1a'},
    build: (c) {
      // A half of the stage in the background colour, its 3 px accent edge
      // on the inner side.
      Widget half(String cls, int i, bool left) => Expanded(
            child: Part(cls,
                child: ColoredBox(
                  color: c.bg,
                  child: Stack(children: [
                    Positioned(
                      top: 0,
                      bottom: 0,
                      right: left ? 0 : null,
                      left: left ? null : 0,
                      width: 3,
                      child: Part('cp-edge$i', child: ColoredBox(color: c.accent)),
                    ),
                  ]),
                )),
          );
      final art = Part('cp-mark',
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(color: cmix(c.accent, .14, c.bg), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: c.mark(size: 56, color: c.accent),
          ));
      return Stack(fit: StackFit.expand, children: [
        _col(c, art, pre: 'cp', size: 44, gap: 26),
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRect(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [half('cp-l', 0, true), half('cp-r', 1, false)]),
            ),
          ),
        ),
      ]);
    },
    intro: (c) => [
      Tk('cp-l', const [Kf(t: Tf(xp: 0)), Kf(t: Tf(xp: -1.02))], dur: 720, ease: Ease.drawer),
      Tk('cp-r', const [Kf(t: Tf(xp: 0)), Kf(t: Tf(xp: 1.02))], dur: 720, ease: Ease.drawer),
      for (var i = 0; i < 2; i++) Tk('cp-edge$i', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      _scaleIn('cp-mark', 120, .94, 480),
      ..._nameIn('cp', 460),
    ],
  ),

  // 8 — Mirror Glint ----------------------------------------------------------
  SplashDef(
    id: 'hsv-mirror-glint',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Mirror Glint',
    line: 'An oval mirror outline draws round the logo, one diagonal glint crosses the glass, and the name fades in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ovalle', 'tagline': 'Hair and makeup, at home', 'mark': 'monogram', 'bg': '#eef0f5', 'ink': '#1f2233', 'accent': '#7a5fc4', 'homeBg': '#f8f9fb', 'homeInk': '#1f2233'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          // `clip-path: ellipse(56px 74px at 60px 78px)`, the glint inside.
          Positioned.fill(
            child: Part('mg-glass',
                child: ShapeClip(
                  const ClipEllipse(Len(56), Len(74), cx: Len(60), cy: Len(78)),
                  child: ColoredBox(
                    color: cmix(c.accent, .10, c.bg),
                    child: Stack(children: [
                      Positioned(left: -70, top: -40, width: 28, height: 240, child: Part('mg-glint', child: _glint(.95))),
                    ]),
                  ),
                )),
          ),
          Positioned.fill(child: _drawn('mg-rim', 120, 156, SvgShape.ellipse(60, 78, 56, 74, stroke: c.accent, width: 4))),
          Positioned(left: 30, top: 48, child: Part('mg-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'mg', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('mg-rim', 0, 520),
      Tk('mg-glass', const [Kf(o: 0), Kf(o: 1)], dur: 360, ease: Ease.out, delay: 160),
      _fadeUp('mg-mark', 260, 360, 6),
      Tk('mg-glint', const [Kf(t: Tf(rot: 30)), Kf(t: Tf(x: 230, rot: 30))], dur: 480, ease: Ease.inOut, delay: 420),
      _glintFade('mg-glint', 480, 420),
      ..._nameIn('mg', 520),
    ],
  ),

  // 9 — Ribbon Draw -----------------------------------------------------------
  SplashDef(
    id: 'hsv-ribbon-draw',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Ribbon Draw',
    line: 'One continuous ribbon line draws in from the left, loops once round the logo and runs out to the right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ribbonne', 'tagline': 'Treat yourself, at home', 'mark': 'heart', 'bg': '#fdf3f6', 'ink': '#41182a', 'accent': '#d4507a', 'homeBg': '#fffafb', 'homeInk': '#41182a'},
    build: (c) {
      // In from the left into the circle's bottom point, once round, then out
      // to the right: symmetric about the centre, 56 px clear of the screen
      // edges, its lowest point 10 px above the art's foot.
      const d = 'M36 130C108 130 136 122 175 122A48 48 0 1 0 175 26A48 48 0 1 0 175 122C214 122 242 130 314 130';
      final art = SizedBox(
        width: 350,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: _drawn('rd-line', 350, 140, SvgShape.path(d, stroke: c.accent, width: 5))),
          Positioned(left: 147, top: 46, child: Part('rd-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rd', size: 46, gap: 30);
    },
    intro: (c) => [
      _draw('rd-line', 0, 760),
      _scaleIn('rd-mark', 460, .9, 360),
      ..._nameIn('rd', 560),
    ],
  ),

  // 10 — Bead Arc -------------------------------------------------------------
  SplashDef(
    id: 'hsv-bead-arc',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Bead Arc',
    line: 'Small beads appear one by one along an arc over the logo, then soften into a quiet halo as the name lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pearlside', 'tagline': 'Nails and lashes, at home', 'mark': 'spark', 'bg': '#1d2433', 'ink': '#f7f1ea', 'accent': '#e0b77a', 'homeBg': '#faf7f2', 'homeInk': '#1d2433'},
    build: (c) {
      const n = 9, r = 84.0, cx = 100.0, cy = 100.0;
      final beads = <Widget>[
        for (var i = 0; i < n; i++)
          () {
            final a = math.pi * (1 + i / (n - 1)); // left → over the top → right
            final x = cx + math.cos(a) * r, y = cy + math.sin(a) * r, s = i.isOdd ? 10.0 : 14.0;
            return Positioned(
              left: double.parse((x - s / 2).toStringAsFixed(1)),
              top: double.parse((y - s / 2).toStringAsFixed(1)),
              child: Part('ba-b$i', child: _bead(s, c.accent)),
            );
          }(),
      ];
      final art = SizedBox(
        width: 200,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          ...beads,
          Positioned(left: 68, top: 66, child: Part('ba-mark', child: c.mark(size: 64, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'ba', size: 46, gap: 22);
    },
    intro: (c) => [
      for (var i = 0; i < 9; i++) ...[
        Tk('ba-b$i', const [
          Kf(t: Tf(s: .5), off: 0, ease: Ease.out),
          Kf(t: Tf(s: 1.06), off: .55, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 340, ease: Ease.linear, delay: i * 50),
        // Pop in, then settle back to a quiet halo (one opacity track).
        Tk('ba-b$i', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .35, ease: Ease.out),
          Kf(o: .5, off: 1),
        ], dur: 900 - i * 50, ease: Ease.linear, delay: i * 50),
      ],
      _scaleIn('ba-mark', 340, .9, 360),
      ..._nameIn('ba', 520),
    ],
  ),
];
