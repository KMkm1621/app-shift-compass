// Games splashes E (variants/gam-e.js) — strategy and game hubs. Game hubs
// are a console-like welcome, social and warm; strategy is epic but
// measured. No flashes, no randomness: every pattern is fixed. Frame 0 is
// background only, the name lands last and holds still.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the gam-e.js helpers) -----------------------------------

const _black = Color(0xFF000000);

/// gam-e.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// gam-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// gam-e.js `blurIn` (default 340 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// gam-e.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font]
/// 'grotesk' (the default here), 'sans', '' = Fraunces (`.sp-word`).
Widget _col(SplashCtx c, Widget art, {required String pre, String font = 'grotesk', double size = 46, double gap = 26}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// gam-e.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 340), _fadeUp('$pre-tag', d + 90, 280, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// A `border-radius: 50%` box with a solid `border: w` (drawn inside).
Widget _ring(double d, double w, Color color) =>
    SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w))));

/// A round avatar frame: `border: 3px solid bg` round a [size] disc,
/// `background: accent`, the photo (or nothing) cover-fit inside the border.
Widget _face(SplashCtx c, double size, Widget? inner) => SizedBox.square(dimension: size, child: AvatarFrame(fill: c.accent, ringColor: c.bg, child: inner));

// ---- Library Shelf cover motifs ----------------------------------------------

const _shelfGlyphs = [
  'M4 25 12 13l5 7 4-5 7 10z',
  'M20 7a10 10 0 1 0 6 15A8 8 0 0 1 20 7z',
  'M18 4 9 18h7l-2 10 9-14h-7z',
  'M16 26S6 20 6 13a5 5 0 0 1 10-1 5 5 0 0 1 10 1c0 7-10 13-10 13z',
  '',
  'M9 27V6M9 7h14l-4 5 4 5H9',
  'M16 5 26 16 16 27 6 16z',
  'M4 13c4-4 8-4 12 0s8 4 12 0M4 21c4-4 8-4 12 0s8 4 12 0',
  'M16 5l3.2 7 7.6.8-5.7 5.1 1.6 7.5L16 21.6l-6.7 3.8 1.6-7.5-5.7-5.1 7.6-.8z',
];
const _shelfTint = [30, 18, 24, 20, 0, 28, 16, 26, 21];

/// Round the shelf, centre last: tile i arrives `_shelfOrder.indexOf(i)`-th.
const _shelfOrder = [0, 1, 2, 5, 8, 7, 6, 3, 4];

// ---- Achievement hexagon -------------------------------------------------------

/// `polygon(50% 0, 100% 25%, 100% 75%, 50% 100%, 0 75%, 0 25%)`.
final _hex = ClipPoly.pct(const [(.5, 0), (1, .25), (1, .75), (.5, 1), (0, .75), (0, .25)]);

final List<SplashDef> gamesE = [
  // ===================== STRATEGY =============================================

  // 1 — Tower Rise -------------------------------------------------------------
  SplashDef(
    id: 'gam-tower-rise',
    cat: 'games',
    sub: 'strategy',
    name: 'Tower Rise',
    line: 'Three stone blocks drop and stack with a slight overshoot; the top block carries the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rampart', 'tagline': 'Build it higher, hold it longer', 'mark': 'shield', 'bg': '#14203a', 'ink': '#eef1f8', 'accent': '#f2b84b', 'homeBg': '#f5f6fa', 'homeInk': '#14203a'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('tw-top',
            child: Container(
              padding: const EdgeInsets.fromLTRB(26, 12, 26, 14),
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(offset: const Offset(0, 6), color: cmix(c.accent, .55, _black))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Line(c.a.brand, SplashFonts.word(c.bg, size: 42)),
                const SizedBox(height: 8),
                Part('tw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.bg))),
              ]),
            )),
        const SizedBox(height: 12),
        Part('tw-mid', child: _box(176, 30, cmix(c.ink, .26, transparent), BorderRadius.circular(9))),
        const SizedBox(height: 8),
        Part('tw-base', child: _box(224, 34, cmix(c.ink, .15, transparent), BorderRadius.circular(10))),
      ]),
    ),
    intro: (c) {
      List<Tk> drop(String part, num delay, double dy) => [
            Tk(part, [Kf(t: Tf(y: -dy)), const Kf(t: Tf())], spring: Spring.soft, delay: delay),
            Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: delay),
          ];
      return [
        ...drop('tw-base', 0, 70),
        ...drop('tw-mid', 150, 80),
        ...drop('tw-top', 310, 90),
        _fadeUp('tw-tag', 640, 300, 6),
      ];
    },
  ),

  // 2 — Card Clash -------------------------------------------------------------
  SplashDef(
    id: 'gam-card-clash',
    cat: 'games',
    sub: 'strategy',
    name: 'Card Clash',
    line: 'Two cards slide in from opposite sides and touch; one ring pushes out from the meeting point and the name appears.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Duelcraft', 'tagline': 'Every card a choice', 'mark': 'shield', 'bg': '#1b1530', 'ink': '#f3eefc', 'accent': '#e9725c', 'homeBg': '#f7f5fb', 'homeInk': '#1b1530'},
    build: (c) {
      // No stroke-linecap on the crown: SVG's butt (it is closed anyway).
      final crown = SvgPaint(
          viewBox: const Rect.fromLTWH(0, 0, 48, 40),
          width: 44,
          height: 37,
          shapes: [SvgShape.path('M4 34 8 10l10 10 6-16 6 16 10-10 4 24z', stroke: c.accent, width: 4, cap: StrokeCap.butt)]);
      Widget card(String part, Color bg, Widget inner) => Positioned(
            left: 68,
            top: 12,
            width: 84,
            height: 118,
            child: Part(part,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), boxShadow: [cssShadow(0, 10, 22, const Color.fromRGBO(0, 0, 0, .28))]),
                  child: Center(child: inner),
                )),
          );
      final art = SizedBox(
        width: 220,
        height: 142,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 70, top: 31, width: 80, height: 80, child: Part('cc-ring', child: _ring(80, 3, c.accent))),
          card('cc-l', c.accent, c.mark(size: 50, color: c.bg)),
          card('cc-r', cmix(c.ink, .14, c.bg), crown),
        ]),
      );
      return _col(c, art, pre: 'cc', font: '', size: 46, gap: 14);
    },
    intro: (c) {
      List<Kf> slide(double side) => [
            Kf(t: Tf(x: side * 190, rot: side * 18), off: 0, ease: Ease.out),
            Kf(t: Tf(x: side * 22, rot: side * 7), off: .72, ease: Ease.out),
            Kf(t: Tf(x: side * 30, rot: side * 8), off: 1),
          ];
      return [
        Tk('cc-l', slide(-1), dur: 520, ease: Ease.linear),
        Tk('cc-r', slide(1), dur: 520, ease: Ease.linear),
        _fadeIn('cc-l', 0, 160),
        _fadeIn('cc-r', 0, 160),
        // One ring pushes out from where they touch (once, ≤ 60 % opacity).
        Tk('cc-ring', const [
          Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
          Kf(o: .6, t: Tf(s: 1.1), off: .25, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 2.6), off: 1),
        ], dur: 560, ease: Ease.linear, delay: 360),
        ..._nameIn('cc', 470),
      ];
    },
  ),

  // ===================== GAME HUBS ============================================

  // 3 — Library Shelf ----------------------------------------------------------
  SplashDef(
    id: 'gam-library-shelf',
    cat: 'games',
    sub: 'gamehub',
    name: 'Library Shelf',
    line: 'Game cover tiles slide into a 3×3 grid one after another; the centre tile lights up as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Shelfplay', 'tagline': 'Your whole library, ready', 'mark': 'pad', 'bg': '#101421', 'ink': '#f2f4fb', 'accent': '#7c9bff', 'homeBg': '#f4f6fb', 'homeInk': '#101421'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 32, 32);
      final r13 = BorderRadius.circular(13);
      Widget tile(int i) {
        final centre = i == 4;
        return DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.ink, (centre ? 12 : _shelfTint[i]) / 100, c.bg), borderRadius: r13),
          child: centre
              ? Stack(alignment: Alignment.center, children: [
                  Positioned.fill(child: Part('ls-lit', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r13)))),
                  Part('ls-mark', child: c.mark(size: 42, color: c.bg)),
                ])
              : Center(
                  child: SvgPaint(viewBox: vb, width: 30, height: 30, shapes: [SvgShape.path(_shelfGlyphs[i], stroke: c.ink, opacity: .55, width: 2.6)]),
                ),
        );
      }

      final art = SizedBox(
        width: 206,
        height: 206,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 9; i++) Positioned(left: (i % 3) * 72.0, top: (i ~/ 3) * 72.0, width: 62, height: 62, child: Part('ls-t$i', child: tile(i))),
        ]),
      );
      return _col(c, art, pre: 'ls', font: 'sans', size: 42, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 9; i++) Tk('ls-t$i', const [Kf(o: 0, t: Tf(x: 22, s: .94)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: _shelfOrder.indexOf(i) * 42),
      Tk('ls-lit', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 440),
      Tk('ls-mark', const [Kf(o: 0, t: Tf(s: .7)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 480),
      ..._nameIn('ls', 560),
    ],
  ),

  // 4 — Pad Press --------------------------------------------------------------
  SplashDef(
    id: 'gam-pad-press',
    cat: 'games',
    sub: 'gamehub',
    name: 'Pad Press',
    line: 'A gamepad outline draws itself, its A button presses down with a squash, and a ring opens out into the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Couchmode', 'tagline': 'Grab a controller', 'mark': 'pad', 'bg': '#0f1a1c', 'ink': '#eaf6f4', 'accent': '#4fe3b5', 'homeBg': '#f3f8f7', 'homeInk': '#0f1a1c'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 120);
      final art = SizedBox(
        width: 200,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('pp-body',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.path('M62 16h76a36 36 0 0 1 34.8 27l8.6 34.4a18 18 0 0 1-30.4 16.6L138 82H62L49 94A18 18 0 0 1 18.6 77.4L27.2 43A36 36 0 0 1 62 16z',
                            stroke: c.ink, width: 5),
                      ]))),
          Positioned.fill(child: Part('pp-dpad', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M60 37v26M47 50h26', stroke: c.ink, opacity: .7, width: 5)]))),
          Positioned.fill(child: Part('pp-b', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(138, 40, 7, stroke: c.ink, opacity: .7, width: 3.5)]))),
          Positioned(left: 136, top: 42, width: 36, height: 36, child: Part('pp-ring', child: _ring(36, 3, c.accent))),
          Positioned(left: 144, top: 50, width: 20, height: 20, child: Part('pp-a', child: _dot(20, c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pp', size: 46, gap: 34);
    },
    intro: (c) => [
      Moves.draw('pp-body', 0, 460),
      _fadeIn('pp-dpad', 200, 260),
      _fadeIn('pp-b', 260, 240),
      Tk('pp-a', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 300),
      // The press: squash flat, rebound a touch, rest (composited on top).
      Tk('pp-a', const [
        Kf(t: Tf(sx: 1, sy: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: 1.2, sy: .68), off: .3, ease: Ease.out),
        Kf(t: Tf(sx: .94, sy: 1.06), off: .62, ease: Ease.inOut),
        Kf(t: Tf(sx: 1, sy: 1), off: 1),
      ], dur: 300, ease: Ease.linear, delay: 520, add: true),
      Tk('pp-ring', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
        Kf(o: .7, t: Tf(s: 1.2), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 4.2), off: 1),
      ], dur: 440, ease: Ease.linear, delay: 540),
      ..._nameIn('pp', 600),
    ],
  ),

  // 5 — Friends Orbit ----------------------------------------------------------
  SplashDef(
    id: 'gam-friends-orbit',
    cat: 'games',
    sub: 'gamehub',
    name: 'Friends Orbit',
    line: 'Four friends’ avatars circle the centre and spiral in together, becoming the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Playcircle', 'tagline': 'Your friends are in', 'mark': 'chat', 'bg': '#1a1230', 'ink': '#f6f1ff', 'accent': '#ffb35c', 'homeBg': '#f8f6fc', 'homeInk': '#1a1230'},
    build: (c) {
      // `border: 1.5px dashed` on a 144 px circle: Chrome strokes the round
      // border with dashes of 3 × 1.5 and gaps near 2 × 1.5, spread evenly
      // round the ring (60 of them on 2π · 71.25 ≈ 447.7 px).
      const rr = 72 - .75, n = 60;
      const per = 2 * math.pi * rr / n;
      final track = SvgPaint(
          viewBox: const Rect.fromLTWH(0, 0, 144, 144),
          width: 144,
          height: 144,
          shapes: [SvgShape.circle(72, 72, rr, stroke: cmix(c.ink, .3, transparent), width: 1.5, cap: StrokeCap.butt, start: -90, dash: const [4.5, per - 4.5])]);
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 13, top: 13, width: 144, height: 144, child: Part('fo-track', child: track)),
          // Each friend hangs on a zero-size wrapper at the centre (85, 85)
          // that turns; the face is pushed out along its turned x axis.
          for (var i = 0; i < 4; i++)
            Positioned(
              left: 85,
              top: 85,
              width: 0,
              height: 0,
              child: Part('fo-w$i',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: -21, top: -21, width: 42, height: 42, child: Part('fo-p$i', child: _face(c, 42, i < 3 ? c.avatar(i) : null))),
                  ])),
            ),
          Positioned(left: 37, top: 37, child: Part('fo-mark', child: c.mark(size: 96, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'fo', size: 44, gap: 10);
    },
    intro: (c) {
      const angles = [-90.0, 0.0, 90.0, 180.0];
      const turn = 200.0, r = 72.0, d = 620;
      return [
        for (var i = 0; i < 4; i++) ...[
          Tk('fo-w$i', [Kf(t: Tf(rot: angles[i])), Kf(t: Tf(rot: angles[i] + turn))], dur: d, ease: Ease.inOut),
          Tk('fo-p$i', [Kf(t: Tf(x: r, rot: -angles[i], s: 1)), Kf(t: Tf(x: 0, rot: -angles[i] - turn, s: .45))], dur: d, ease: Ease.inOut),
          Tk('fo-p$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .22),
            Kf(o: 1, off: .74, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: d, ease: Ease.linear, delay: i * 20),
        ],
        Tk('fo-track', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .3),
          Kf(o: 1, off: .7, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 660, ease: Ease.linear),
        Tk('fo-mark', const [Kf(o: 0, t: Tf(s: .6, rot: -30)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 520),
        ..._nameIn('fo', 600),
      ];
    },
  ),

  // 6 — Power Ring -------------------------------------------------------------
  SplashDef(
    id: 'gam-power-ring',
    cat: 'games',
    sub: 'gamehub',
    name: 'Power Ring',
    line: 'A ring draws all the way round with a soft glow, and the logo fades in at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowdeck', 'tagline': 'Ready when you are', 'mark': 'play', 'bg': '#0b0e16', 'ink': '#f1f4fb', 'accent': '#5ee0ff', 'homeBg': '#f3f6fa', 'homeInk': '#0b0e16'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 170, 170);
      Widget ring(String part, double w, double o) => Part.builder(part,
          builder: (_, v) => SvgPaint(viewBox: vb, width: 170, height: 170, draw: v.draw, shapes: [SvgShape.circle(85, 85, 74, stroke: c.accent, width: w, opacity: o, start: -90)]));
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          // No stroke-linecap on the track: a full circle, the cap never shows.
          Positioned.fill(child: Part('pr-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(85, 85, 74, stroke: c.ink, opacity: .1, width: 6, cap: StrokeCap.butt)]))),
          // `filter: blur(7px)` = a Gaussian of σ 7.
          Positioned.fill(
              child: Part('pr-glow',
                  child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7, tileMode: TileMode.decal), child: ring('pr-g', 14, .55)))),
          Positioned.fill(child: ring('pr-arc', 6, 1)),
          Positioned(left: 45, top: 45, child: Part('pr-mark', child: c.mark(size: 80, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pr', font: 'sans', size: 42, gap: 30);
    },
    intro: (c) => [
      // The faint track fades in too: frame 0 is the background only.
      Tk('pr-track', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out),
      Moves.draw('pr-arc', 0, 620),
      Moves.draw('pr-g', 0, 620),
      Tk('pr-glow', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .55, ease: Ease.inOut),
        Kf(o: .55, off: 1),
      ], dur: 820, ease: Ease.linear),
      Tk('pr-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 400),
      ..._nameIn('pr', 560),
    ],
  ),

  // 7 — Tile Mosaic ------------------------------------------------------------
  SplashDef(
    id: 'gam-tile-mosaic',
    cat: 'games',
    sub: 'gamehub',
    name: 'Tile Mosaic',
    line: 'A 4×4 mosaic of brand-colour tiles flips into place in one diagonal wave.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tilecraft', 'tagline': 'Pick up where you left off', 'mark': 'pad', 'bg': '#15112a', 'ink': '#f4f1ff', 'accent': '#ff6fa3', 'homeBg': '#f8f6fc', 'homeInk': '#15112a'},
    build: (c) {
      // A fixed colour pattern: 0 accent, 1 ink, 2 accent soft, 3 ink soft.
      const p = [0, 3, 2, 1, 3, 0, 1, 2, 2, 1, 0, 3, 1, 2, 3, 0];
      final fill = [c.accent, cmix(c.ink, .88, c.bg), cmix(c.accent, .45, c.bg), cmix(c.ink, .22, c.bg)];
      // backface-visibility: hidden never shows: the tiles turn −90° → 0°.
      final art = SizedBox(
        width: 178,
        height: 178,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 16; i++)
            Positioned(left: (i % 4) * 46.0, top: (i ~/ 4) * 46.0, width: 40, height: 40, child: Part('tm-t$i', child: _box(40, 40, fill[p[i]], BorderRadius.circular(9)))),
        ]),
      );
      return _col(c, art, pre: 'tm', size: 44, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 16; i++)
        Tk('tm-t$i', const [
          Kf(o: 0, t: Tf(persp: 400, rotY: -90), off: 0, ease: Ease.out),
          Kf(o: 1, off: .25, ease: Ease.out),
          Kf(o: 1, t: Tf(persp: 400, rotY: 0), off: 1),
        ], dur: 400, ease: Ease.linear, delay: ((i ~/ 4) + (i % 4)) * 52),
      ..._nameIn('tm', 580),
    ],
  ),

  // 8 — Party Join -------------------------------------------------------------
  SplashDef(
    id: 'gam-party-join',
    cat: 'games',
    sub: 'gamehub',
    name: 'Party Join',
    line: 'Three “+1” bubbles pop in one by one and drop into a group badge beside the name; an online line follows.',
    uses: const ['brand', 'sale', 'colours'],
    args: const {
      'brand': 'Squadup',
      'tagline': 'Play together tonight',
      'sale': '3 friends online',
      'mark': 'pad',
      'bg': '#101826',
      'ink': '#f2f6fc',
      'accent': '#8b74ff',
      'live': '#4ade80',
      'homeBg': '#f4f6fa',
      'homeInk': '#101826'
    },
    build: (c) {
      final plus = SplashFonts.sans(size: 15, weight: FontWeight.w700, height: 1, color: c.bg);
      Widget slot(int i) => Part('pj-s$i',
          child: SizedBox(
            width: 46,
            height: 46,
            child: Stack(children: [
              Positioned.fill(child: _face(c, 46, c.avatar(i))),
              Positioned.fill(child: Part('pj-plus$i', child: _face(c, 46, Center(child: Text('+1', style: plus))))),
            ]),
          ));
      // Slots overlap by 14 px (x = 0, 32, 64), the first on top (z-index 3 − i).
      final slots = SizedBox(
        width: 110,
        height: 46,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 2; i >= 0; i--) Positioned(left: i * 32.0, top: 0, child: slot(i)),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            slots,
            const SizedBox(width: 16),
            Part('pj-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 44))),
          ]),
          const SizedBox(height: 16),
          Part('pj-tag',
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _dot(8, c.a.color('live') ?? c.accent),
                const SizedBox(width: 8),
                Line(c.a.sale ?? '', SplashFonts.tag(c.muted)),
              ])),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('pj-s$i', const [
          Kf(o: 0, t: Tf(y: -38, s: .5), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: -38, s: 1.1), off: .32, ease: Ease.out),
          Kf(o: 1, t: Tf(y: -38, s: 1), off: .48, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0, s: 1), off: 1),
        ], dur: 500, ease: Ease.linear, delay: i * 100),
        Tk('pj-plus$i', const [Kf(o: 1), Kf(o: 0)], dur: 200, ease: Ease.out, delay: 380 + i * 100),
      ],
      ..._nameIn('pj', 560),
    ],
  ),

  // 9 — Achievement ------------------------------------------------------------
  SplashDef(
    id: 'gam-achievement',
    cat: 'games',
    sub: 'gamehub',
    name: 'Achievement',
    line: 'A badge drops in, one shine sweeps across it, and a season label slides out from under it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Trophy Hall',
      'tagline': 'Every win, kept',
      'sale': 'Season 7',
      'mark': 'star',
      'bg': '#17122a',
      'ink': '#f6f2ff',
      'accent': '#ffc94a',
      'homeBg': '#f8f6fc',
      'homeInk': '#17122a'
    },
    build: (c) {
      const white0 = Color(0x00FFFFFF);
      final badge = Part('ac-badge',
          child: SizedBox(
            width: 112,
            height: 128,
            child: ShapeClip(
              _hex,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ColoredBox(color: c.accent)),
                Positioned(left: 9, top: 9, right: 9, bottom: 9, child: ShapeClip(_hex, child: ColoredBox(color: cmix(c.accent, .78, _black)))),
                Positioned(
                  left: 28,
                  top: 36,
                  child: SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 64, 64),
                      width: 56,
                      height: 56,
                      shapes: [SvgShape.path('M32 8l6.5 15.5L55 25l-12.5 11 4 17L32 44l-14.5 9 4-17L9 25l16.5-1.5z', fill: c.accent)]),
                ),
                const Positioned(
                  left: 0,
                  top: -20,
                  width: 34,
                  height: 170,
                  child: Part('ac-shine',
                      child: DecoratedBox(
                          decoration: BoxDecoration(gradient: LinearGradient(colors: [white0, Color.fromRGBO(255, 255, 255, .5), white0])))),
                ),
              ]),
            ),
          ));
      final label = ShapeClip(
        // clip-path: inset(0 -20px -20px -20px): only the top edge clips.
        const ClipInset(Len(0), Len(-20), Len(-20), Len(-20)),
        child: Part('ac-label',
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 7, 14, 6),
              decoration: BoxDecoration(color: cmix(c.ink, .14, c.bg), borderRadius: BorderRadius.circular(999)),
              child: Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, ls: .06, color: c.ink), upper: true),
            )),
      );
      // The label tucks 6 px under the badge (margin-top −6; the badge's
      // z-index 2 keeps it on top).
      final art = Stack(clipBehavior: Clip.none, children: [
        Column(mainAxisSize: MainAxisSize.min, children: [const SizedBox(width: 112, height: 122), label]),
        Positioned(left: 0, right: 0, top: 0, child: Center(heightFactor: 1, child: badge)),
      ]);
      return _col(c, art, pre: 'ac', font: '', size: 44, gap: 24);
    },
    intro: (c) => [
      Tk('ac-badge', const [Kf(t: Tf(y: -90, rot: -6)), Kf(t: Tf())], spring: Spring.soft, delay: 0),
      _fadeIn('ac-badge', 0, 160),
      // One shine, left to right, then gone.
      Tk('ac-shine', const [Kf(t: Tf(x: -60, rot: 20)), Kf(t: Tf(x: 150, rot: 20))], dur: 480, ease: Ease.inOut, delay: 360),
      Tk('ac-label', const [Kf(o: 0, t: Tf(y: -26)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 420),
      ..._nameIn('ac', 560),
    ],
  ),

  // 10 — Cartridge -------------------------------------------------------------
  SplashDef(
    id: 'gam-cartridge',
    cat: 'games',
    sub: 'gamehub',
    name: 'Cartridge',
    line: 'A game cartridge slides down into a slot, clicks home, and the little screen wakes up to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Slotbox', 'tagline': 'Plug in and play', 'mark': 'pad', 'bg': '#1d1a17', 'ink': '#f7f1e8', 'accent': '#ff8a3d', 'homeBg': '#faf7f2', 'homeInk': '#1d1a17'},
    build: (c) {
      // `radial-gradient(circle at 50% 45%, …)` = farthest-corner circle on
      // the 140 × 96 screen: from (70, 43.2) to a bottom corner,
      // r = √(70² + 52.8²) ≈ 87.68 px (`RadialGlow.circleAt`).
      final art = Part('ct-dev',
          child: SizedBox(
            width: 184,
            height: 182,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 54,
                top: 0,
                width: 76,
                height: 70,
                child: Part('ct-cart',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: c.accent,
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(9), topRight: Radius.circular(9), bottomRight: Radius.circular(4), bottomLeft: Radius.circular(4))),
                      child: Stack(children: [
                        Positioned(left: 12, right: 12, top: 8, height: 12, child: _box(52, 12, cmix(c.bg, .3, c.accent), BorderRadius.circular(3))),
                      ]),
                    )),
              ),
              Positioned(
                left: 0,
                top: 26,
                width: 184,
                height: 156,
                child: Part('ct-body',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.ink, .14, c.bg), borderRadius: BorderRadius.circular(22)),
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned(left: 46, top: -3, child: _box(92, 8, cmix(c.bg, .7, _black), BorderRadius.circular(4))),
                        Positioned(
                          left: 22,
                          top: 22,
                          width: 140,
                          height: 96,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(children: [
                              Positioned.fill(child: ColoredBox(color: cmix(c.bg, .6, _black))),
                              Positioned.fill(
                                  child: Part('ct-lit',
                                      child: RadialGlow.circleAt(colors: [cmix(c.accent, .45, c.bg), cmix(c.accent, .14, c.bg)], at: const Offset(.5, .45)))),
                              Positioned(left: 44, top: 22, child: Part('ct-mark', child: c.mark(size: 52, color: c.ink))),
                            ]),
                          ),
                        ),
                        // bottom: 14 / 13 → top 156 − 14 − 6 = 136, 156 − 13 − 8 = 135.
                        Positioned(left: 30, top: 136, child: _box(22, 6, cmix(c.ink, .3, transparent), BorderRadius.circular(3))),
                        Positioned(left: 184 - 30 - 8, top: 135, child: Part('ct-led', child: _dot(8, c.accent))),
                      ]),
                    )),
              ),
            ]),
          ));
      return _col(c, art, pre: 'ct', size: 44, gap: 28);
    },
    intro: (c) => [
      _fadeIn('ct-body', 0, 220),
      // Slides down into the slot, then a short click home.
      Tk('ct-cart', const [
        Kf(o: 0, t: Tf(y: -70), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -46), off: .2, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 4), off: .78, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 40),
      Tk('ct-dev', const [
        Kf(t: Tf(y: 0), off: 0, ease: Ease.out),
        Kf(t: Tf(y: 2), off: .35, ease: Ease.out),
        Kf(t: Tf(y: 0), off: 1),
      ], dur: 200, ease: Ease.linear, delay: 380),
      // The screen wakes (a fade, not a flash) and the logo appears.
      Tk('ct-lit', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 440),
      _fadeIn('ct-led', 440, 200),
      Tk('ct-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 500),
      ..._nameIn('ct', 600),
    ],
  ),
];
