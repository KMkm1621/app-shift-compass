// Design and art splashes C (variants/dsn-c.js) — AI image, colour &
// palettes, fonts & type. Every swatch is a mix of the app's own colours
// (or the accent turned round the hue wheel). Frame 0 is background only,
// the name lands last and holds still.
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

// ---- Local helpers (the dsn-c.js helpers) ------------------------------------

/// dsn-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dsn-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dsn-c.js `hue(deg)`: the accent turned round the hue wheel (0 = the
/// accent itself).
Color _hue(SplashCtx c, double deg) => deg % 360 != 0 ? hueShift(c.accent, deg % 360) : c.accent;

/// dsn-c.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font]
/// '' = Fraunces (`.sp-word`), 'sans', 'grotesk'. A null [art] = the HTML's
/// empty art (no grid item).
Widget _col(SplashCtx c, Widget? art, {required String pre, String font = '', double size = 48, double gap = 28}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      ?art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// dsn-c.js `nameIn`: the name rises, the tagline 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_fadeUp('$pre-word', d, 320, 8), _fadeUp('$pre-tag', d + 80, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _disc(double d, Color color, {List<BoxShadow>? shadow}) =>
    SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow)));

/// `transform: scale(.9) → scale(1)` with opacity, 320 ms out (the marks).
Tk _markIn(String part, num delay, [int dur = 320]) => Tk(part, const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: dur, ease: Ease.out, delay: delay);

// ---- Colour Wheel segments ------------------------------------------------------

/// The 12 ring segments, built as dsn-c.js builds them (points `toFixed(2)`).
final List<String> _wheelSegs = () {
  const R = 92.0, r = 56.0, cx = 100.0, cy = 100.0, n = 12, gap = 1.6;
  String pt(double rad, double deg) {
    final t = (deg - 90) * math.pi / 180;
    return '${(cx + math.cos(t) * rad).toStringAsFixed(2)} ${(cy + math.sin(t) * rad).toStringAsFixed(2)}';
  }

  return [
    for (var i = 0; i < n; i++)
      () {
        final a0 = i * 30 - 15 + gap, a1 = i * 30 + 15 - gap;
        return 'M${pt(R, a0)}A$R $R 0 0 1 ${pt(R, a1)}L${pt(r, a1)}A$r $r 0 0 0 ${pt(r, a0)}Z';
      }(),
  ];
}();

final List<SplashDef> designC = [
  // ===================== AI IMAGE =============================================

  // 1 — Variation Strip --------------------------------------------------------
  SplashDef(
    id: 'dsn-variation-strip',
    cat: 'design',
    sub: 'aiart',
    name: 'Variation Strip',
    line: 'Three abstract picture variations slide in as a strip; the outer two fade away and the middle one grows and carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Mirageo', 'tagline': 'Three takes, one keeper', 'mark': 'spark', 'bg': '#120f24', 'ink': '#f4f0ff', 'accent': '#ff8fb1', 'homeBg': '#f7f5fc', 'homeInk': '#120f24'},
    build: (c) {
      // Three takes on one scene: a sun over a hill, in different light.
      final looks = <(List<Color>, double, List<double>, Color)>[
        ([cmix(c.accent, .55, c.bg), cmix(c.ink, .22, c.bg)], 170, [30, 34, 34], cmix(c.accent, .30, c.bg)),
        ([c.accent, cmix(c.accent, .38, c.bg)], 165, [86, 30, 36], cmix(c.ink, .16, c.bg)),
        ([cmix(c.ink, .40, c.bg), cmix(c.accent, .62, c.bg)], 190, [64, 22, 28], cmix(c.accent, .45, c.ink)),
      ];
      const size = Size(136, 172);
      Widget tile(int k) {
        final (sky, deg, sun, hill) = looks[k];
        final sd = sun[2];
        return SizedBox.fromSize(
          size: size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: cssLinear(deg, size, sky)),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: sun[0], top: sun[1], width: sd, height: sd, child: Opacity(opacity: .85, child: _disc(sd, cmix(c.ink, .82, c.accent)))),
                Positioned(
                  left: -30,
                  top: 116,
                  width: 196,
                  height: 120,
                  child: DecoratedBox(decoration: BoxDecoration(color: hill, borderRadius: const BorderRadius.all(Radius.elliptical(98, 60)))),
                ),
              ]),
            ),
          ),
        );
      }

      final art = Part('vs-row',
          child: SizedBox.fromSize(
            size: size,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 0, child: Part('vs-l', child: tile(0))),
              Positioned(left: 0, top: 0, child: Part('vs-r', child: tile(2))),
              Positioned.fill(
                child: Part('vs-mid',
                    child: Stack(clipBehavior: Clip.none, children: [
                      tile(1),
                      Positioned(left: 34, top: 52, child: Part('vs-mark', child: c.mark(size: 68, color: c.ink))),
                    ])),
              ),
            ]),
          ));
      return _col(c, art, pre: 'vs', size: 50, gap: 30);
    },
    intro: (c) {
      List<Tk> side(String part, double dir) => [
            Tk(part, [
              Kf(t: Tf(x: dir * 112, s: .74), off: 0, ease: Ease.linear),
              Kf(t: Tf(x: dir * 112, s: .74), off: .46, ease: Ease.out),
              Kf(t: Tf(x: dir * 140, s: .68), off: 1),
            ], dur: 760, ease: Ease.linear),
            // One opacity track: in, hold while the strip slides, out.
            Tk(part, const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .26),
              Kf(o: 1, off: .46, ease: Ease.exit),
              Kf(o: 0, off: .84),
              Kf(o: 0, off: 1),
            ], dur: 760, ease: Ease.linear),
          ];
      return [
        // The strip slides in from the right and stops with the middle take centred.
        Tk('vs-row', const [Kf(t: Tf(x: 150)), Kf(t: Tf())], dur: 440, ease: Ease.out),
        ...side('vs-l', -1),
        ...side('vs-r', 1),
        // The middle take is kept: it grows to full size.
        Tk('vs-mid', const [
          Kf(t: Tf(s: .74), off: 0, ease: Ease.linear),
          Kf(t: Tf(s: .74), off: .46, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 760, ease: Ease.linear),
        _fadeIn('vs-mid', 0, 200),
        _markIn('vs-mark', 500),
        ..._nameIn('vs', 560),
      ];
    },
  ),

  // ===================== COLOUR & PALETTES ====================================

  // 2 — Palette Shuffle --------------------------------------------------------
  SplashDef(
    id: 'dsn-palette-shuffle',
    cat: 'design',
    sub: 'colour',
    name: 'Palette Shuffle',
    line: 'Seven colour bands shuffle twice like cards and lock into one smooth light-to-dark strip.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Chromaset', 'tagline': 'Palettes that hold together', 'mark': 'monogram', 'bg': '#f3f1ec', 'ink': '#1b1d2a', 'accent': '#3d5bd9', 'homeBg': '#fbfaf7', 'homeInk': '#1b1d2a'},
    build: (c) {
      final tones = [
        cmix(c.accent, .16, c.bg),
        cmix(c.accent, .36, c.bg),
        cmix(c.accent, .62, c.bg),
        c.accent,
        cmix(c.accent, .78, c.ink),
        cmix(c.accent, .56, c.ink),
        cmix(c.accent, .36, c.ink),
      ];
      // `clip-path: inset(0 round 16px)`.
      final art = SizedBox(
        width: 216,
        height: 166,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < tones.length; i++) Positioned(left: 0, top: i * 24.0, child: Part('ps-band$i', child: _box(216, 22, tones[i]))),
          ]),
        ),
      );
      return _col(c, art, pre: 'ps', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) {
      const first = [4, 0, 6, 2, 5, 1, 3], second = [2, 5, 1, 6, 0, 3, 4];
      return [
        for (var i = 0; i < 7; i++) ...[
          _fadeIn('ps-band$i', i * 20, 200),
          // Two shuffles, then home; the 2 px gaps close as the strip locks.
          Tk('ps-band$i', [
            Kf(t: Tf(y: (first[i] - i) * 24.0, sy: 1), off: 0, ease: Ease.inOut),
            Kf(t: Tf(y: (second[i] - i) * 24.0, sy: 1), off: .44, ease: Ease.out),
            const Kf(t: Tf(y: 0, sy: 1.1), off: 1),
          ], dur: 720, ease: Ease.linear, delay: 60),
        ],
        ..._nameIn('ps', 600),
      ];
    },
  ),

  // 3 — Swatch Fan -------------------------------------------------------------
  SplashDef(
    id: 'dsn-swatch-fan',
    cat: 'design',
    sub: 'colour',
    name: 'Swatch Fan',
    line: 'A deck of colour chips fans out from its rivet like a paint guide, then folds back to one chip with its colour code.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Fandeck', 'tagline': 'Every shade, at hand', 'mark': 'monogram', 'sale': '#E6AE45', 'bg': '#1c2a23', 'ink': '#f4efe4', 'accent': '#e6ae45', 'homeBg': '#f7f5ef', 'homeInk': '#1c2a23'},
    build: (c) {
      // DOM order = stacking: the accent chip is last, on top.
      final chips = [cmix(c.accent, .45, c.ink), cmix(c.accent, .40, c.bg), cmix(c.accent, .72, c.ink), cmix(c.accent, .66, c.bg), c.accent];
      final shadow = [cssShadow(0, 2, 10, cmix(c.bg, .5, transparent))];
      Widget chip(int i) => SizedBox(
            width: 76,
            height: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(color: chips[i], borderRadius: BorderRadius.circular(12), boxShadow: shadow),
              child: i == chips.length - 1
                  ? Stack(children: [
                      Positioned(
                        left: 6,
                        right: 6,
                        bottom: 30,
                        height: 34,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(7)),
                          child: Center(child: Line(c.a.sale ?? '', SplashFonts.sans(size: 12, weight: FontWeight.w600, color: c.bg, height: 1, ls: .02))),
                        ),
                      ),
                    ])
                  : null,
            ),
          );
      final art = SizedBox(
        width: 76,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin: 38px 184px on 76 × 200.
          for (var i = 0; i < chips.length; i++) Positioned(left: 0, top: 0, child: Part('sf-chip$i', origin: const Alignment(0, 184 / 100 - 1), child: chip(i))),
          Positioned(
            left: 31,
            top: 177,
            width: 14,
            height: 14,
            child: Part('sf-rivet',
                child: Stack(fit: StackFit.expand, children: [
                  _disc(14, c.bg),
                  InsetShadow(spread: 3, color: cmix(c.ink, .70, c.bg), oval: true),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sf', size: 48, gap: 30);
    },
    intro: (c) {
      const angles = [-44.0, 44.0, -22.0, 22.0, 0.0];
      return [
        for (var i = 0; i < angles.length; i++) ...[
          _fadeIn('sf-chip$i', i * 24, 180),
          // Out to its angle, a beat open, then folded back home.
          Tk('sf-chip$i', [
            const Kf(t: Tf(rot: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(rot: angles[i]), off: .44, ease: Ease.linear),
            Kf(t: Tf(rot: angles[i]), off: .52, ease: Ease.inOut),
            const Kf(t: Tf(rot: 0), off: 1),
          ], dur: 760, ease: Ease.linear, delay: 20),
        ],
        Tk('sf-rivet', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 60),
        ..._nameIn('sf', 600),
      ];
    },
  ),

  // 4 — Colour Wheel -----------------------------------------------------------
  SplashDef(
    id: 'dsn-colour-wheel',
    cat: 'design',
    sub: 'colour',
    name: 'Colour Wheel',
    line: 'A ring of hue segments turns a third of the way round and stops with the app\'s colour at twelve o\'clock, under a pointer.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Spectrel', 'tagline': 'Spin up a colour scheme', 'mark': 'sun', 'bg': '#121216', 'ink': '#f3f3ef', 'accent': '#ff6b4a', 'homeBg': '#f6f6f3', 'homeInk': '#121216'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      final art = SizedBox(
        width: 200,
        height: 224,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 90,
            top: 0,
            width: 20,
            height: 14,
            child: Part('cw-ptr',
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 20, 14),
                  shapes: [SvgShape.path('M2 1h16L10 13z', fill: c.ink, stroke: c.ink, width: 2, cap: StrokeCap.butt)],
                )),
          ),
          Positioned(
            left: 0,
            top: 24,
            width: 200,
            height: 200,
            child: Part('cw-wheel',
                child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                  // transform-origin: 100px 100px = the wheel's centre.
                  for (var i = 0; i < _wheelSegs.length; i++)
                    Part('cw-seg$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_wheelSegs[i], fill: _hue(c, i * 30.0))])),
                ])),
          ),
          Positioned(left: 72, top: 96, child: Part('cw-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cw', font: 'grotesk', size: 48, gap: 28);
    },
    intro: (c) => [
      for (var i = 0; i < 12; i++) _fadeIn('cw-seg$i', i * 22, 220),
      // A third of a turn, a hair past, back to rest: accent at the top.
      Tk('cw-wheel', const [
        Kf(t: Tf(rot: -120), off: 0, ease: Ease.out),
        Kf(t: Tf(rot: 3), off: .78, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 780, ease: Ease.linear),
      // `.cw-key` is the first segment.
      Tk('cw-seg0', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: 1.06))], dur: 300, ease: Ease.out, delay: 620),
      Tk('cw-ptr', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 560),
      _markIn('cw-mark', 200, 340),
      ..._nameIn('cw', 600),
    ],
  ),

  // 5 — Gradient Sweep ---------------------------------------------------------
  SplashDef(
    id: 'dsn-gradient-sweep',
    cat: 'design',
    sub: 'colour',
    name: 'Gradient Sweep',
    line: 'A two-colour gradient band slides through a round window and comes to rest on the app\'s colour, with the logo on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Blendary', 'tagline': 'Gradients, blended right', 'mark': 'star', 'bg': '#fbf5f0', 'ink': '#2a1520', 'accent': '#c13f78', 'homeBg': '#fdfaf7', 'homeInk': '#2a1520'},
    build: (c) {
      const band = Size(468, 156);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          // `clip-path: circle(78px at 78px 78px)` on the 156 window.
          Positioned(
            left: 2,
            top: 2,
            width: 156,
            height: 156,
            child: ClipOval(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: band.width,
                  height: band.height,
                  child: Part('gs-band',
                      child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(90, band, [cmix(c.accent, .18, c.bg), c.accent, c.accent], [0, .64, 1])))),
                ),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('gs-ring',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 160, 160),
                      draw: v.draw,
                      shapes: [SvgShape.circle(80, 80, 79, stroke: c.ink, opacity: .2, width: 1.5, start: -90, cap: StrokeCap.butt)],
                    )),
          ),
          Positioned(left: 46, top: 46, child: Part('gs-mark', child: c.mark(size: 68, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'gs', size: 48, gap: 30);
    },
    intro: (c) => [
      Moves.draw('gs-ring', 0, 420, Ease.out),
      _fadeIn('gs-band', 60, 140),
      // Through the window, light end first, to rest on the solid accent.
      Tk('gs-band', const [Kf(t: Tf(x: 156)), Kf(t: Tf(x: -312))], dur: 720, ease: Ease.cb(.6, 0, .2, 1), delay: 60),
      _markIn('gs-mark', 560),
      ..._nameIn('gs', 600),
    ],
  ),

  // 6 — Eyedropper -------------------------------------------------------------
  SplashDef(
    id: 'dsn-eyedropper',
    cat: 'design',
    sub: 'colour',
    name: 'Eyedropper',
    line: 'An eyedropper dips into a swatch, draws up the colour, moves over the logo and lets one drop fall that fills it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pickhue', 'tagline': 'Pick any colour you see', 'mark': 'star', 'bg': '#edf2f4', 'ink': '#162330', 'accent': '#14937d', 'homeBg': '#f8fafb', 'homeInk': '#162330'},
    build: (c) {
      // The liquid group's box (the clip-path reference): x 10.5–19.5,
      // y 31–78 in the dropper's 30 × 84 viewBox.
      const liquidBox = Rect.fromLTWH(10.5, 31, 9, 47);
      final dropper = SizedBox(
        width: 30,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 30, 84), shapes: [
              SvgShape.rect(7, 0, 16, 24, rx: 8, fill: c.ink),
              SvgShape.rect(4, 22, 22, 6, rx: 3, fill: c.ink),
            ]),
          ),
          Positioned.fromRect(
            rect: liquidBox,
            child: Part('ed-liquid',
                child: SvgPaint(viewBox: liquidBox, shapes: [
                  SvgShape.rect(10.5, 31, 9, 36, rx: 2, fill: c.accent),
                  SvgShape.path('M11 67h8l-3.2 11h-1.6z', fill: c.accent),
                ])),
          ),
          Positioned.fill(
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 30, 84), shapes: [
              SvgShape.path('M9 28h12v40l-4 13h-4l-4-13z', stroke: c.ink, width: 2.2, cap: StrokeCap.butt),
            ]),
          ),
        ]),
      );
      final art = SizedBox(
        width: 200,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 14, top: 150, child: Part('ed-swatch', child: _disc(40, c.accent))),
          Positioned(left: 58, top: 104, child: Part('ed-empty', child: Opacity(opacity: .22, child: c.mark(size: 84, color: c.ink)))),
          Positioned(left: 58, top: 104, child: Part('ed-fill', child: c.mark(size: 84, color: c.accent))),
          // border-radius: 50% 50% 50% 50% / 60% 60% 40% 40% on 10 × 13.
          Positioned(
            left: 95,
            top: 92,
            child: Part('ed-drop',
                child: _box(10, 13, c.accent, cssEllipticalRadii(10, 13, const [5, 5, 5, 5], const [7.8, 7.8, 5.2, 5.2]))),
          ),
          Positioned(left: 19, top: 78, child: Part('ed-dropper', child: dropper)),
        ]),
      );
      return _col(c, art, pre: 'ed', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      // The swatch: there, picked from (it shrinks a little), then gone.
      Tk('ed-swatch', const [
        Kf(o: 0, t: Tf(s: .8), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .25, ease: Ease.linear),
        Kf(o: 1, t: Tf(s: 1), off: .45, ease: Ease.out),
        Kf(o: 0, t: Tf(s: .7), off: 1),
      ], dur: 620, ease: Ease.linear),
      _fadeIn('ed-empty', 80, 300),
      _fadeIn('ed-dropper', 0, 180),
      // Dip, a short hold while it draws, then over to the logo.
      Tk('ed-dropper', const [
        Kf(t: Tf(x: 0, y: -24), off: 0, ease: Ease.out),
        Kf(t: Tf(x: 0, y: 0), off: .3, ease: Ease.linear),
        Kf(t: Tf(x: 0, y: 0), off: .42, ease: Ease.inOut),
        Kf(t: Tf(x: 66, y: -66), off: 1),
      ], dur: 620, ease: Ease.linear),
      Tk('ed-liquid', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 160, ease: Ease.out, delay: 190),
      // One drop falls from the tip into the logo.
      Tk('ed-drop', [
        const Kf(o: 0, t: Tf(y: 0, s: .6), off: 0, ease: Ease.out),
        Kf(o: 1, t: const Tf(y: 4, s: 1), off: .25, ease: Ease.cb(.5, 0, .75, .5)),
        const Kf(o: 1, t: Tf(y: 24, s: 1), off: .8, ease: Ease.out),
        const Kf(o: 0, t: Tf(y: 28, s: .8), off: 1),
      ], dur: 240, ease: Ease.linear, delay: 600),
      // The colour fills the logo from the bottom up.
      Tk('ed-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 260, ease: Ease.out, delay: 700),
      ..._nameIn('ed', 600),
    ],
  ),

  // 7 — Tint Steps -------------------------------------------------------------
  SplashDef(
    id: 'dsn-tint-steps',
    cat: 'design',
    sub: 'colour',
    name: 'Tint Steps',
    line: 'Seven tints of one colour drop into a row one after another, lightest first, building a tint ramp.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tintwise', 'tagline': 'Every tint, in order', 'mark': 'monogram', 'bg': '#fff9f1', 'ink': '#2b1b10', 'accent': '#c8561f', 'homeBg': '#fffcf8', 'homeInk': '#2b1b10'},
    build: (c) {
      final tones = [
        cmix(c.accent, .14, c.bg),
        cmix(c.accent, .30, c.bg),
        cmix(c.accent, .48, c.bg),
        cmix(c.accent, .66, c.bg),
        cmix(c.accent, .84, c.bg),
        c.accent,
        cmix(c.accent, .66, c.ink),
      ];
      final edge = cmix(c.ink, .07, transparent);
      final art = SizedBox(
        height: 80,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < tones.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Part('ts-t$i',
                child: SizedBox(
                  width: 34,
                  height: 44.0 + i * 6,
                  child: Stack(fit: StackFit.expand, children: [
                    _box(34, 44.0 + i * 6, tones[i], BorderRadius.circular(10)),
                    InsetShadow(spread: 1, color: edge, radius: 10),
                  ]),
                )),
          ],
        ]),
      );
      return _col(c, art, pre: 'ts', size: 48, gap: 32);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) Tk('ts-t$i', const [Kf(o: 0, t: Tf(y: -18)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: i * 55),
      ..._nameIn('ts', 560),
    ],
  ),

  // 8 — Harmony Dots -----------------------------------------------------------
  SplashDef(
    id: 'dsn-harmony-dots',
    cat: 'design',
    sub: 'colour',
    name: 'Harmony Dots',
    line: 'Six colour dots leave twelve o\'clock, travel round a ring to opposite places and pair up across it with thin lines.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Accordia', 'tagline': 'Colours that agree', 'mark': 'globe', 'bg': '#0e1a2b', 'ink': '#eef3fa', 'accent': '#7cc4ff', 'homeBg': '#f5f8fc', 'homeInk': '#0e1a2b'},
    build: (c) {
      const angles = [0.0, 180.0, 60.0, 240.0, 120.0, 300.0];
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      Widget shape(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          shape('hd-ring', SvgShape.circle(100, 100, 84, stroke: c.ink, opacity: .18, width: 1.5, start: -90, cap: StrokeCap.butt)),
          for (var i = 0; i < 3; i++)
            shape('hd-line$i', SvgShape.path('M100 16V184', stroke: c.ink, opacity: .28, width: 1.5, xf: SvgXf.rotate(i * 60.0, 100, 100))),
          Positioned.fill(child: Part('hd-hub', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(100, 100, 4, fill: c.ink)]))),
          // Each arm turns about the box's centre (100, 100).
          for (var i = 0; i < angles.length; i++)
            Positioned.fill(
              child: Part('hd-arm$i',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 90,
                      top: 6,
                      child: Part('hd-dot$i', child: _disc(20, _hue(c, angles[i]), shadow: [BoxShadow(color: c.bg, spreadRadius: 3)])),
                    ),
                  ])),
            ),
        ]),
      );
      return _col(c, art, pre: 'hd', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      const angles = [0.0, 180.0, 60.0, 240.0, 120.0, 300.0];
      return [
        Moves.draw('hd-ring', 0, 520, Ease.inOut),
        for (var i = 0; i < angles.length; i++) ...[
          _fadeIn('hd-dot$i', 40 + i * 30, 160),
          Tk('hd-arm$i', [const Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: angles[i]))], dur: 560, ease: Ease.out, delay: 60 + i * 30),
        ],
        for (var i = 0; i < 3; i++) Moves.draw('hd-line$i', 520 + i * 50, 260, Ease.out),
        Tk('hd-hub', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 520),
        ..._nameIn('hd', 600),
      ];
    },
  ),

  // ===================== FONTS & TYPE =========================================

  // 9 — Glyph Reveal -----------------------------------------------------------
  SplashDef(
    id: 'dsn-glyph-reveal',
    cat: 'design',
    sub: 'typeface',
    name: 'Glyph Reveal',
    line: 'The brand\'s first letter, huge, is wiped in from the left, then shrinks down into the name as it sets.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Serifly', 'tagline': 'Type with character', 'mark': 'monogram', 'bg': '#f1ece2', 'ink': '#1e1912', 'accent': '#8c3b2e', 'homeBg': '#faf7f1', 'homeInk': '#1e1912'},
    build: (c) {
      final b = c.a.brand.trim();
      final initial = b.isEmpty ? 'S' : b.characters.first;
      return Stack(fit: StackFit.expand, children: [
        _col(c, null, pre: 'gr', size: 54, gap: 0),
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Part('gr-big',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Line(initial, SplashFonts.display(size: 300, weight: FontWeight.w600, color: c.accent, height: 1)),
                  )),
            ),
          ),
        ),
      ]);
    },
    intro: (c) {
      // The HTML measures the big letter's and the name's centres. Both are
      // centred on the stage: the column is the 54 px name, 12, the 19.5 px
      // tagline (15 × 1.3), so the name's centre is (12 + 19.5) / 2 above
      // the big letter's: dy = -15.75 → toFixed(1) = -15.8.
      const dy = -15.8;
      return [
        // The wipe, left to right.
        Tk('gr-big', [Kf(clip: ClipInset.pct(-.1, 1, -.1, -.1)), Kf(clip: ClipInset.pct(-.1, -.1, -.1, -.1))], dur: 440, ease: Ease.cb(.4, 0, .2, 1)),
        // A beat, then down into the name.
        Tk('gr-big', [
          const Kf(t: Tf(y: 0, s: 1), off: 0, ease: Ease.linear),
          const Kf(t: Tf(y: 0, s: 1), off: .56, ease: Ease.inOut),
          const Kf(t: Tf(y: dy, s: .18), off: 1),
        ], dur: 780, ease: Ease.linear),
        Tk('gr-big', const [Kf(o: 1, off: 0, ease: Ease.linear), Kf(o: 1, off: .78, ease: Ease.out), Kf(o: 0, off: 1)], dur: 780, ease: Ease.linear),
        Tk('gr-word', const [Kf(o: 0, t: Tf(s: 1.06)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 600),
        _fadeUp('gr-tag', 680, 300, 6),
      ];
    },
  ),

  // 10 — Weight Shift ----------------------------------------------------------
  SplashDef(
    id: 'dsn-weight-shift',
    cat: 'design',
    sub: 'typeface',
    name: 'Weight Shift',
    line: 'A weight slider runs from thin to bold and the name cross-fades from a light, airy cut to a heavy one as its spacing tightens.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Heftly', 'tagline': 'Find the right weight', 'mark': 'monogram', 'bg': '#ecebe4', 'ink': '#151612', 'accent': '#6a4bd8', 'homeBg': '#f8f8f4', 'homeInk': '#151612'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 148,
          height: 20,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, top: 8, child: Part('ws-track', child: _box(148, 4, cmix(c.ink, .18, transparent), BorderRadius.circular(2)))),
            Positioned(left: 0, top: 0, child: Part('ws-knob', child: _disc(20, c.accent, shadow: [BoxShadow(color: c.bg, spreadRadius: 4)]))),
          ]),
        ),
        const SizedBox(height: 30),
        Stack(alignment: Alignment.center, children: [
          Part('ws-thin', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 54, weight: FontWeight.w400, ls: .06))),
          Part('ws-bold', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 54, weight: FontWeight.w800, ls: -.01))),
        ]),
        const SizedBox(height: 12),
        Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      // bold.offsetWidth / thin.offsetWidth (whole px, as offsetWidth is).
      final thin = jsRound(SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: 54, weight: FontWeight.w400, ls: .06)).toDouble();
      final bold = jsRound(SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: 54, weight: FontWeight.w800, ls: -.01)).toDouble();
      final r = bold / (thin == 0 ? 1 : thin);
      final rf = toFixed(r, 4), ri = toFixed(1 / r, 4);
      return [
        _fadeIn('ws-track', 0, 260),
        _fadeIn('ws-knob', 60, 220),
        // The knob pops in at the light end, then slides to the heavy end.
        Tk('ws-knob', const [
          Kf(t: Tf(x: 0, s: .6), off: 0, ease: Ease.out),
          Kf(t: Tf(x: 0, s: 1), off: .3, ease: Ease.linear),
          Kf(t: Tf(x: 0, s: 1), off: .38, ease: Ease.inOut),
          Kf(t: Tf(x: 128, s: 1), off: 1),
        ], dur: 780, ease: Ease.linear, delay: 60),
        // Light cut: in, then out as the heavy cut takes its place.
        Tk('ws-thin', [
          const Kf(o: 0, t: Tf(sx: 1), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(sx: 1), off: .3, ease: Ease.linear),
          const Kf(o: 1, t: Tf(sx: 1), off: .36, ease: Ease.inOut),
          Kf(o: 0, t: Tf(sx: rf), off: 1),
        ], dur: 760, ease: Ease.linear, delay: 60),
        Tk('ws-bold', [
          Kf(o: 0, t: Tf(sx: ri), off: 0, ease: Ease.linear),
          Kf(o: 0, t: Tf(sx: ri), off: .36, ease: Ease.inOut),
          const Kf(o: 1, t: Tf(sx: 1), off: 1),
        ], dur: 760, ease: Ease.linear, delay: 60),
        _fadeUp('ws-tag', 680, 300, 6),
      ];
    },
  ),
];
