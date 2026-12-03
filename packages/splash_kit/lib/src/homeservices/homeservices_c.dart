// Home services splashes C (variants/hsv-c.js) — beauty at home, moving &
// storage, laundry.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Home services is calm and trustworthy: objects and simple shapes, never
// people; no prices or claims (the only number is the app's `sale`), nothing
// that reads as damage; overshoot ≤ 1.08, no flashes, shakes or loops.

import 'dart:ui' as ui;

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

// ---- Local helpers (the hsv-c.js helpers) -------------------------------------

/// hsv-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hsv-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// hsv-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// hsv-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]) and the tagline (12 px under it), centred on screen;
/// [after] below the tagline.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, List<Widget> after = const []}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ...after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `card(pct)`: a flat cardboard colour from the accent (moving boxes).
Color _card(SplashCtx c, double pct) => cmix(c.accent, pct / 100, c.bg);

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A filled box with an inset `0 0 0 [ring]px` box-shadow; [children] paint
/// over the shadow (CSS paints an inset shadow under the box's content).
Widget _ringBox(Color fill, Color ringColor, double ring, BorderRadius radius, {List<Widget> children = const []}) => Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: radius))),
      Positioned.fill(child: InsetShadow(color: ringColor, spread: ring, radii: radius)),
      ...children,
    ]);

final List<SplashDef> homeservicesC = [
  // ===================== BEAUTY AT HOME =======================================

  // 1 — Door Arrive ------------------------------------------------------------
  SplashDef(
    id: 'hsv-door-arrive',
    cat: 'homeservices',
    sub: 'beautyhome',
    name: 'Door Arrive',
    line: 'A rounded door grows up from the floor, the logo steps forward through it, and the visit time lands under the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Callbloom',
      'tagline': 'Salon care, at your door',
      'mark': 'monogram',
      'sale': 'Stylist at 6 pm',
      'bg': '#fcefeb',
      'ink': '#3b1a23',
      'accent': '#c94f6d',
      'homeBg': '#fff8f6',
      'homeInk': '#3b1a23',
    },
    build: (c) {
      const r66 = Radius.circular(66), r10 = Radius.circular(10);
      const doorR = BorderRadius.only(topLeft: r66, topRight: r66, bottomRight: r10, bottomLeft: r10);
      final art = SizedBox(
        width: 132,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('da-door', origin: Alignment.bottomCenter, child: _ringBox(_card(c, 20), _card(c, 46), 4, doorR))),
          Positioned(left: -14, right: -14, bottom: -2, height: 4, child: Part('da-sill', child: DecoratedBox(decoration: BoxDecoration(color: _card(c, 46), borderRadius: BorderRadius.circular(2))))),
          Positioned(left: 30, top: 52, child: Part('da-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      final sale = c.a.sale ?? '';
      return _col(c, art, pre: 'da', size: 48, gap: 26, after: [
        if (sale.isNotEmpty) ...[
          const SizedBox(height: 18),
          Part('da-sale',
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
                _box(7, 7, c.accent, BorderRadius.circular(3.5)),
                const SizedBox(width: 8),
                Line(sale, SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1)),
              ])),
        ],
      ]);
    },
    intro: (c) => [
      Tk('da-door', const [Kf(o: 0, t: Tf(sy: .82)), Kf(o: 1, t: Tf(sy: 1))], dur: 440, ease: Ease.out),
      Tk('da-sill', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf(sx: 1))], dur: 360, ease: Ease.out, delay: 40),
      // The mark steps through: from slightly behind (small, low) to the front.
      Tk('da-mark', const [Kf(o: 0, t: Tf(y: 14, s: .86)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 260),
      ..._nameIn('da', 440),
      if ((c.a.sale ?? '').isNotEmpty) _fadeUp('da-sale', 640, 300, 6),
    ],
  ),

  // ===================== MOVING & STORAGE =====================================

  // 2 — Box Stack --------------------------------------------------------------
  SplashDef(
    id: 'hsv-box-stack',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Box Stack',
    line: 'Three moving boxes drop one on another with a light bounce; the logo sits on the face of the top box.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stackhaul', 'tagline': 'Moving made light', 'mark': 'house', 'bg': '#fff3e2', 'ink': '#2a1c0d', 'accent': '#e0741d', 'homeBg': '#fffaf3', 'homeInk': '#2a1c0d'},
    build: (c) {
      Widget box(String part, double x, double y, double w, double h, [Widget? extra]) => Positioned(
            left: x,
            top: y,
            width: w,
            height: h,
            child: Part(part,
                child: _ringBox(_card(c, 38), _card(c, 62), 3, BorderRadius.circular(6), children: [
                  // The tape stripe down the middle: left 50 %, 14 wide, margin-left −7.
                  Positioned(left: w / 2 - 7, top: 0, width: 14, height: h, child: ColoredBox(color: _card(c, 16))),
                  ?extra,
                ])),
          );
      final top = Positioned.fill(
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(color: _card(c, 16), borderRadius: BorderRadius.circular(10)),
            child: Padding(padding: const EdgeInsets.all(6), child: c.mark(size: 40, color: c.ink)),
          ),
        ),
      );
      final art = SizedBox(
        width: 168,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          box('bs-0', 0, 112, 168, 60),
          box('bs-1', 16, 56, 136, 56),
          box('bs-2', 32, 0, 104, 56, top),
        ]),
      );
      return _col(c, art, pre: 'bs', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('bs-$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 150),
        // A soft spring: lands with a one-pixel bounce (≤ 1.02).
        Tk('bs-$i', const [Kf(t: Tf(y: -64)), Kf(t: Tf())], spring: Spring.soft, delay: i * 150),
      ],
      ..._nameIn('bs', 520),
    ],
  ),

  // 3 — Route Pin --------------------------------------------------------------
  SplashDef(
    id: 'hsv-route-pin',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Route Pin',
    line: 'A dashed route runs from a start dot across to a map pin, and the pin is the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hopover', 'tagline': 'From old place to new', 'mark': 'pin', 'bg': '#16323a', 'ink': '#f1f6f3', 'accent': '#ffb84d', 'homeBg': '#f4f8f7', 'homeInk': '#16323a'},
    build: (c) {
      final art = SizedBox(
        width: 236,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('rp-route',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 236, 150), width: 236, height: 150, shapes: [
                  SvgShape.path('M22 128C70 128 74 82 118 84S166 68 170 62', stroke: c.ink, opacity: .55, width: 4, dash: const [1, 11]),
                ])),
          ),
          Positioned(left: 12, top: 118, child: Part('rp-start', child: _box(20, 20, c.ink, BorderRadius.circular(10)))),
          Positioned(left: 132, top: -7, child: Part('rp-pin', origin: Alignment.bottomCenter, child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'rp', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('rp-start', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out),
      // The dashed route is revealed left to right (it only ever moves right).
      Tk('rp-route', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 520, ease: Ease.inOut, delay: 80),
      Tk('rp-pin', const [Kf(o: 0, t: Tf(y: -16, s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 500),
      ..._nameIn('rp', 560),
    ],
  ),

  // 4 — Van Pass ---------------------------------------------------------------
  SplashDef(
    id: 'hsv-van-pass',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Van Pass',
    line: 'A simple moving van drives in along a road and parks above the name, which is revealed behind it as it goes.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Vanstead', 'tagline': 'Your move, door to door', 'mark': 'house', 'bg': '#eef3f6', 'ink': '#14263a', 'accent': '#2f7fd6', 'homeBg': '#f7fafc', 'homeInk': '#14263a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 128, 66);
      final van = SvgPaint(viewBox: vb, width: 128, height: 66, shapes: [
        SvgShape.rect(0, 4, 82, 48, rx: 7, fill: c.accent),
        SvgShape.path('M86 18h20c4 0 7 2 9 5l9 13c2 3 3 6 3 9v4c0 2-2 3-4 3H86z', fill: c.accent),
        SvgShape.path('M94 24h11c2 0 3 1 4 2l7 10H94z', fill: c.bg, opacity: .85),
        SvgShape.rect(10, 14, 32, 5, rx: 2.5, fill: c.bg, opacity: .55),
        SvgShape.circle(24, 54, 10, fill: c.ink),
        SvgShape.circle(24, 54, 4, fill: c.bg),
        SvgShape.circle(104, 54, 10, fill: c.ink),
        SvgShape.circle(104, 54, 4, fill: c.bg),
      ]);
      final word = Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 50));
      return Center(
        child: SizedBox(
          width: 390,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // The van parks on a road above the name (it stays in the end
            // frame); the 342 px road keeps 24 px from the sides, the van
            // centred on it.
            SizedBox(
              width: 342,
              height: 72,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, right: 0, bottom: 0, height: 3, child: Part('vp-road', child: Opacity(opacity: .16, child: _box(342, 3, c.ink, BorderRadius.circular(2))))),
                Positioned(left: 107, bottom: 1, child: Part('vp-van', child: van)),
              ]),
            ),
            const SizedBox(height: 14),
            // `.vp-clip` (padding 6 4 10, `data-name-outer`).
            Part('vp-clip', child: Padding(padding: const EdgeInsets.fromLTRB(4, 6, 4, 10), child: Part('vp-word', child: word))),
            const SizedBox(height: 8),
            Part('vp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    // The van drives in from off the left edge and slows to park (a 4 px roll
    // past its spot, then back); the name is wiped on left to right just
    // behind it. The road holds .16 (its own opacity) inside the part: the
    // track's 0 → .16 is 0 → 1 of it.
    intro: (c) => [
      Tk('vp-road', const [Kf(t: Tf(sx: 0), o: 0), Kf(t: Tf(sx: 1), o: 1)], dur: 520, ease: Ease.out),
      Tk('vp-van', const [Kf(t: Tf(x: -270), off: 0, ease: Ease.out), Kf(t: Tf(x: 4), off: .82, ease: Ease.out), Kf(t: Tf(), off: 1)], dur: 780, ease: Ease.linear),
      Tk('vp-van', const [Kf(o: 0, off: 0), Kf(o: 1, off: .08), Kf(o: 1, off: 1)], dur: 780, ease: Ease.linear),
      Tk('vp-clip', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 600, ease: Ease.out, delay: 180),
      Tk('vp-word', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 180),
      _fadeUp('vp-tag', 640, 300, 6),
    ],
  ),

  // 5 — Tape Seal --------------------------------------------------------------
  SplashDef(
    id: 'hsv-tape-seal',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Tape Seal',
    line: 'A strip of packing tape wipes across the top of a box, and the logo appears on the box front.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sealway', 'tagline': 'Packed, sealed, delivered', 'mark': 'house', 'bg': '#f3ede3', 'ink': '#2b2017', 'accent': '#b5743c', 'homeBg': '#faf7f2', 'homeInk': '#2b2017'},
    build: (c) {
      final art = SizedBox(
        width: 184,
        height: 146,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ts-box',
                child: _ringBox(_card(c, 46), _card(c, 70), 3, BorderRadius.circular(8), children: [
                  Positioned(left: 0, right: 0, top: 34, height: 3, child: ColoredBox(color: _card(c, 70))),
                ])),
          ),
          Positioned(
            left: -10,
            right: -10,
            top: 24,
            height: 22,
            child: Part('ts-tape',
                child: Opacity(opacity: .92, child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .22, const Color(0xFFFFFFFF)), borderRadius: BorderRadius.circular(3))))),
          ),
          Positioned(left: 66, top: 66, child: Part('ts-mark', child: c.mark(size: 52, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ts', size: 50, gap: 30);
    },
    intro: (c) => [
      Tk('ts-box', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      Tk('ts-tape', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 3)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 3))], dur: 460, ease: Ease.inOut, delay: 180),
      Tk('ts-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 520),
      ..._nameIn('ts', 520),
    ],
  ),

  // 6 — Load In ----------------------------------------------------------------
  SplashDef(
    id: 'hsv-load-in',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Load In',
    line: 'The logo slides down into an open box outline, and the two flaps fold shut over it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Packnest', 'tagline': 'Storage that comes to you', 'mark': 'house', 'bg': '#1f2b24', 'ink': '#eef4ec', 'accent': '#9fd47a', 'homeBg': '#f4f8f2', 'homeInk': '#1f2b24'},
    build: (c) {
      // Each flap hinges on a top corner of the box (its own rotating layer):
      // transform-origin 2.5px / 73.5px, 2.5px of the 76 × 5 bar.
      Widget flap(String part, double x, double ox) => Positioned(
            left: x,
            top: 52,
            child: Part(part, origin: Alignment(ox / 76 * 2 - 1, 0), child: _box(76, 5, c.ink, BorderRadius.circular(3))),
          );
      final art = SizedBox(
        width: 160,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 44, top: 68, child: Part('li-in', child: c.mark(size: 72, color: c.accent))),
          Positioned.fill(
            child: Part.builder('li-box',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 168), width: 160, height: 168, draw: v.draw, shapes: [
                      SvgShape.path('M6 54V162H154V54', stroke: c.ink, width: 5),
                    ])),
          ),
          flap('li-fl', 4, 2.5),
          flap('li-fr', 80, 73.5),
        ]),
      );
      return _col(c, art, pre: 'li', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('li-box', 0, 380, Ease.out),
      // Flaps start open (turned outward) and fold shut once the logo is in.
      Tk('li-fl', const [
        Kf(o: 0, t: Tf(rot: -130), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(rot: -130), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(rot: 0), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 40),
      Tk('li-fr', const [
        Kf(o: 0, t: Tf(rot: 130), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(rot: 130), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(rot: 0), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 80),
      Tk('li-in', const [Kf(o: 0, t: Tf(y: -70)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 180),
      ..._nameIn('li', 520),
    ],
  ),

  // 7 — Lift Up ----------------------------------------------------------------
  SplashDef(
    id: 'hsv-lift-up',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Lift Up',
    line: 'A storage block rises into place on a flat platform while its shadow below gathers tight; the name fades in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hoistly', 'tagline': 'Storage, lifted off your hands', 'mark': 'house', 'bg': '#1f2a33', 'ink': '#f3f5f2', 'accent': '#f2a541', 'homeBg': '#f6f7f5', 'homeInk': '#1f2a33'},
    build: (c) {
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          // The shadow (#000, its opacity animated 0 → .32 by the intro), blur(3px).
          Positioned(
            left: 25,
            top: 150,
            width: 120,
            height: 16,
            child: Part('lu-shadow',
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3, tileMode: TileMode.decal),
                  child: const Opacity(
                    opacity: .32,
                    child: DecoratedBox(decoration: BoxDecoration(color: Color(0xFF000000), borderRadius: BorderRadius.all(Radius.elliptical(60, 8)))),
                  ),
                )),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 170,
            height: 140,
            child: Part('lu-lift',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 35,
                    top: 12,
                    width: 100,
                    height: 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                      child: Center(child: c.mark(size: 60, color: c.bg)),
                    ),
                  ),
                  Positioned(left: 10, top: 118, child: _box(150, 6, c.ink, BorderRadius.circular(3))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'lu', font: 'sans', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('lu-lift', [
        const Kf(o: 0, t: Tf(y: 46), off: 0, ease: Ease.out),
        Kf(o: 1, t: const Tf(y: 34), off: .2, ease: Ease.cb(.3, .6, .25, 1)),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 760, ease: Ease.linear),
      // The shadow starts wide and faint and gathers tight under the platform
      // (the part's opacity 0 → 1 of its own .32).
      Tk('lu-shadow', const [Kf(o: 0, t: Tf(sx: 1.5)), Kf(o: 1, t: Tf(sx: 1))], dur: 700, ease: Ease.out, delay: 60),
      ..._nameIn('lu', 500),
    ],
  ),

  // 8 — Door Swing -------------------------------------------------------------
  SplashDef(
    id: 'hsv-door-swing',
    cat: 'homeservices',
    sub: 'moving',
    name: 'Door Swing',
    line: 'A front door hinged on its left edge swings open inward, and the logo is waiting in the doorway.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Keyturn', 'tagline': 'Settle in sooner', 'mark': 'house', 'bg': '#f4efe6', 'ink': '#22303a', 'accent': '#2f6f73', 'homeBg': '#fbf8f3', 'homeInk': '#22303a'},
    build: (c) {
      const r8 = Radius.circular(8), r2 = Radius.circular(2);
      const doorR = BorderRadius.only(topLeft: r8, topRight: r8, bottomRight: r2, bottomLeft: r2);
      // The art's own `perspective: 520px` (origin its centre) and the door's
      // `perspective(520px) rotateY()` both apply, as in CSS. The door never
      // turns past 76°, so its hidden back face never shows.
      final art = SizedBox(
        width: 128,
        height: 176,
        child: Perspective(
          depth: 520,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('dw-frame',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cmix(c.accent, .14, c.bg),
                      borderRadius: doorR,
                      boxShadow: [BoxShadow(color: c.ink, spreadRadius: 5)],
                    ),
                  )),
            ),
            Positioned(left: 28, top: 56, child: Part('dw-mark', child: c.mark(size: 72, color: c.accent))),
            Positioned.fill(
              child: Part('dw-door',
                  origin: Alignment.centerLeft,
                  child: Stack(children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: doorR))),
                    Positioned(right: 14, top: 88, child: _box(9, 9, c.bg, BorderRadius.circular(4.5))),
                  ])),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'dw', size: 50, gap: 32);
    },
    intro: (c) => [
      _fadeIn('dw-frame', 0, 260),
      Tk('dw-door', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .2), Kf(o: 1, off: 1)], dur: 760, ease: Ease.linear),
      // Opens inward (away from us) and rests ajar as a narrow slice.
      Tk('dw-door', const [
        Kf(t: Tf(persp: 520, rotY: 0), off: 0, ease: Ease.linear),
        Kf(t: Tf(persp: 520, rotY: 0), off: .22, ease: Ease.inOut),
        Kf(t: Tf(persp: 520, rotY: 76), off: 1),
      ], dur: 760, ease: Ease.linear),
      Tk('dw-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 380),
      ..._nameIn('dw', 500),
    ],
  ),

  // ===================== LAUNDRY ==============================================

  // 9 — Drum Turn --------------------------------------------------------------
  SplashDef(
    id: 'hsv-drum-turn',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Drum Turn',
    line: 'A round washer drum turns once and slows to a stop, with the logo still in its middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Spinroom', 'tagline': 'Wash & fold, picked up', 'mark': 'check', 'bg': '#e9f1ff', 'ink': '#132550', 'accent': '#3b6cf6', 'homeBg': '#f6f9ff', 'homeInk': '#132550'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('dt-rim', child: SvgPaint(viewBox: vb, width: 160, height: 160, shapes: [SvgShape.circle(80, 80, 76, stroke: c.ink, opacity: .16, width: 6)])),
          ),
          Positioned.fill(
            child: Part('dt-drum',
                child: SvgPaint(viewBox: vb, width: 160, height: 160, shapes: [
                  SvgShape.circle(80, 80, 64, stroke: c.accent, width: 5, dash: const [24, 9.5]),
                  for (final d in const [0.0, 120.0, 240.0]) SvgShape.rect(76, 14, 8, 18, rx: 4, fill: c.accent, xf: SvgXf.rotate(d, 80, 80)),
                ])),
          ),
          Positioned(left: 46, top: 46, child: Part('dt-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'dt', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('dt-rim', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out),
      Tk('dt-drum', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 40),
      // One full turn that slows to rest (no loop).
      Tk('dt-drum', const [Kf(t: Tf(rot: -360)), Kf(t: Tf(rot: 0))], dur: 900, ease: Ease.cb(.3, .55, .25, 1), delay: 40),
      Tk('dt-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 300),
      ..._nameIn('dt', 480),
    ],
  ),

  // 10 — Suds Clear ------------------------------------------------------------
  SplashDef(
    id: 'hsv-suds-clear',
    cat: 'homeservices',
    sub: 'laundry',
    name: 'Suds Clear',
    line: 'A cluster of soap suds puffs up, then thins away as the logo clears in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lathery', 'tagline': 'Fresh laundry, every week', 'mark': 'check', 'bg': '#e8f6f7', 'ink': '#0e2f38', 'accent': '#2a9fb0', 'homeBg': '#f5fbfb', 'homeInk': '#0e2f38'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      final edge = cmix(c.accent, .14, white), ring = cmix(c.accent, .40, transparent);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 44, top: 44, child: Part('sc-mark', child: c.mark(size: 72, color: c.accent))),
          for (var i = 0; i < _suds.length; i++)
            () {
              final (x, y, r) = _suds[i];
              return Positioned(
                left: x - r,
                top: y - r,
                width: 2 * r,
                height: 2 * r,
                child: Part('sc-sud$i',
                    child: Stack(children: [
                      // radial-gradient(circle at 34% 30%, #fff, mix 70%).
                      Positioned.fill(child: ClipOval(child: RadialGlow.circleAt(colors: [white, edge], stops: const [0, .7], at: const Offset(.34, .30)))),
                      Positioned.fill(child: InsetShadow(color: ring, spread: 2, oval: true)),
                    ])),
              );
            }(),
        ]),
      );
      return _col(c, art, pre: 'scl', size: 50, gap: 10);
    },
    intro: (c) {
      const order = [0, 2, 1, 4, 3, 5, 6, 7, 8];
      return [
        // One track each: puff up, hold, thin away (rising a little).
        for (var i = 0; i < _suds.length; i++)
          () {
            final d = order.indexOf(i) * 30;
            return Tk('sc-sud$i', const [
              Kf(o: 0, t: Tf(y: 0, s: .5), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(y: 0, s: 1), off: .36, ease: Ease.inOut),
              Kf(o: 1, t: Tf(y: -2, s: 1.02), off: .5, ease: Ease.out),
              Kf(o: 0, t: Tf(y: -10, s: 1.06), off: 1),
            ], dur: 720 - d, ease: Ease.linear, delay: d);
          }(),
        _blurIn('sc-mark', 380, 420, 0),
        ..._nameIn('scl', 520),
      ];
    },
  ),
];

/// Suds Clear's bubbles: [x, y, r] around the 160 × 160 centre.
const List<(double, double, double)> _suds = [
  (80, 80, 34),
  (46, 60, 24),
  (114, 58, 26),
  (40, 104, 22),
  (118, 106, 24),
  (80, 36, 20),
  (80, 126, 22),
  (18, 78, 14),
  (144, 82, 14),
];
