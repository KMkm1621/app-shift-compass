// Auto & EV splashes E (variants/aut-e.js) — car companion and auto parts.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Auto is calm, trustworthy and a little premium; parts are practical. Nothing
// races: whatever turns or slides moves at an even pace and stops gently,
// pulses play once, and the only figure is the app's own `sale`.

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

// ---- Local helpers (the aut-e.js helpers) -------------------------------------

/// aut-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// aut-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// aut-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// aut-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, tag})`: an object, the name
/// (margin-top [gap]) and the tagline (12 px under it, or the splash's own
/// [tag]), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? tag}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        tag ?? Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

const _white = Color(0xFFFFFFFF);

// ---- Phone Link: the two arcs -------------------------------------------------

/// aut-e.js `arc(x0, y0, cx, cy, x1, y1, n = 7)`: n points along the
/// quadratic curve, each written `toFixed(1)` in the transform.
List<(double, double)> _arc(double x0, double y0, double cx, double cy, double x1, double y1, [int n = 7]) => [
      for (var i = 0; i < n; i++)
        () {
          final t = i / (n - 1), u = 1 - t;
          return (toFixed(u * u * x0 + 2 * u * t * cx + t * t * x1), toFixed(u * u * y0 + 2 * u * t * cy + t * t * y1));
        }(),
    ];

// ---- Part Blueprint: the grid and the nut --------------------------------------

String _f1(double v) => v.toStringAsFixed(1);

final String _bpGrid = [for (var i = 0; i <= 10; i++) 'M${i * 20} 0V160M0 ${i * 16}H200'].join();

String _bpHex(double cx, double cy, double r) => '${[
      for (var i = 0; i < 6; i++)
        () {
          final a = math.pi / 6 + i * math.pi / 3;
          return '${i > 0 ? 'L' : 'M'}${_f1(cx + r * math.cos(a))} ${_f1(cy + r * math.sin(a))}';
        }(),
    ].join()}Z';

// ---- Tyre Spin: tread and spokes ---------------------------------------------

final String _tsTread = [
  for (var i = 0; i < 20; i++)
    () {
      final a = (i / 20) * math.pi * 2;
      const r0 = 62.0, r1 = 70.0;
      return 'M${_f1(70 + math.cos(a) * r0)} ${_f1(70 + math.sin(a) * r0)}L${_f1(70 + math.cos(a) * r1)} ${_f1(70 + math.sin(a) * r1)}';
    }(),
].join();

final String _tsSpokes = [
  for (var i = 0; i < 5; i++)
    () {
      final a = (i / 5) * math.pi * 2 - math.pi / 2;
      return 'M${_f1(70 + math.cos(a) * 12)} ${_f1(70 + math.sin(a) * 12)}L${_f1(70 + math.cos(a) * 34)} ${_f1(70 + math.sin(a) * 34)}';
    }(),
].join();

// ---- Part Code: the typed tagline ---------------------------------------------

/// `[...c.a.tagline]`: one span per code point (a space is `&nbsp;`).
List<String> _pcChars(SplashCtx c) => [for (final r in c.a.tagline.runes) String.fromCharCode(r)];

/// The tag's font: `.sp-tag` (15 / 1.3) in Space Grotesk 500, .06em,
/// uppercase.
TextStyle _pcStyle(Color color) => SplashFonts.grotesk(size: 15, weight: FontWeight.w500, color: color, height: 1.3, ls: .06);

/// Each span's width (`offsetWidth`): the uppercase glyph's advance plus
/// .06em letter-spacing. The spans sit one after another from the tag's left
/// edge, so `offsetLeft` of span k is the sum of the widths before it.
List<double> _pcWidths(SplashCtx c) =>
    [for (final ch in _pcChars(c)) SplashFonts.measure(ch.toUpperCase(), face: SplashFace.grotesk, size: 15, weight: FontWeight.w500, ls: .06)];

/// `step = Math.min(24, 380 / Math.max(1, ch.length))`.
double _pcStep(int n) => math.min(24, 380 / math.max(1, n));

// ---- Catalogue Page: a page of the catalogue ----------------------------------

/// The seven ruled lines: grid at left / right 14, top 18, gap 9; each 5 px
/// tall, `w%` of the 72 px wide grid.
Widget _cpLines(SplashCtx c) => Stack(children: [
      for (var i = 0; i < 7; i++)
        Positioned(
          left: 14,
          top: 18 + i * 14.0,
          child: Opacity(
            opacity: .14,
            child: _box(72 * const [70, 92, 80, 92, 56, 86, 74][i] / 100, 5, c.ink, BorderRadius.circular(3)),
          ),
        ),
    ]);

/// `border-radius: 2px 8px 8px 2px` (a right-hand page).
const _cpRight = BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(8), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(2));

/// `border-radius: 8px 2px 2px 8px` (the left-hand page).
const _cpLeft = BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(2), bottomRight: Radius.circular(2), bottomLeft: Radius.circular(8));

/// `box-shadow: 0 1px 0 rgba(0,0,0,.06), 0 10px 22px rgba(0,0,0,.10)` (CSS
/// paints the first on top; Flutter's first is at the bottom).
final _cpShadow = [cssShadow(0, 10, 22, const Color.fromRGBO(0, 0, 0, .10)), cssShadow(0, 1, 0, const Color.fromRGBO(0, 0, 0, .06))];

final List<SplashDef> autoE = [
  // ===================== CAR COMPANION ========================================

  // 1 — Fob Press ---------------------------------------------------------------
  SplashDef(
    id: 'aut-fob-press',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Fob Press',
    line: 'A key fob rises into view, its round button presses in once and one soft ring leaves it; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Keyvale', 'tagline': 'Your car answers first', 'mark': 'car', 'bg': '#101418', 'ink': '#eef2f5', 'accent': '#62c6f0', 'homeBg': '#f4f6f8', 'homeInk': '#101418'},
    build: (c) {
      final art = SizedBox(
        width: 104,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'fp-fob',
              child: Stack(children: [
                Positioned.fill(child: _box(104, 150, cmix(c.ink, .09, c.bg), BorderRadius.circular(44))),
                Positioned.fill(child: InsetShadow(spread: 2, color: cmix(c.ink, .22, transparent), radius: 44)),
                Positioned(left: 38, top: 12, child: _box(28, 6, cmix(c.ink, .24, transparent), BorderRadius.circular(3))),
                // bottom 18: top = 150 − 18 − 24.
                Positioned(left: 40, top: 108, width: 24, height: 24, child: InsetShadow(spread: 2, color: cmix(c.ink, .26, transparent), oval: true)),
              ]),
            ),
          ),
          Positioned(
            left: 16,
            top: 38,
            child: Part('fp-ring',
                child: Container(width: 72, height: 72, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          ),
          Positioned(
            left: 16,
            top: 38,
            child: Part('fp-btn',
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
                  child: c.mark(size: 44, color: c.bg),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'fp', font: 'sans', size: 46);
    },
    intro: (c) => [
      _fadeUp('fp-fob', 0, 360, 14),
      _fadeUp('fp-btn', 60, 340, 14),
      // The press: in, then a gentle return (no overshoot past rest).
      Tk('fp-btn', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(s: .88), off: .35, ease: Ease.out),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 340, add: true),
      // One ring leaves the button: a single 0 → .55 → 0 track.
      Tk('fp-ring', const [
        Kf(o: 0, t: Tf(s: 1), off: 0),
        Kf(o: .55, t: Tf(s: 1.15), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.9), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 430),
      ..._nameIn('fp', 520),
    ],
  ),

  // 2 — Dash Wake ---------------------------------------------------------------
  SplashDef(
    id: 'aut-dash-wake',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Dash Wake',
    line: 'A thin line of light grows upward in the dark, then opens sideways into the logo, like a dashboard waking.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dashmere', 'tagline': 'Every drive, quietly in hand', 'mark': 'car', 'bg': '#0c1016', 'ink': '#e9eef5', 'accent': '#7dd3c8', 'homeBg': '#f3f6f8', 'homeInk': '#0c1016'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin 50% 100%.
          Positioned(
            left: 59,
            top: 4,
            child: Part('dw-line',
                origin: Alignment.bottomCenter,
                child: Container(
                  width: 2,
                  height: 112,
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1), boxShadow: [cssShadow(0, 0, 12, c.accent)]),
                )),
          ),
          Positioned.fill(child: Part('dw-mark', child: Center(child: c.mark(size: 112, color: c.accent)))),
        ]),
      );
      return _col(c, art, pre: 'dw', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('dw-line', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 320, ease: Ease.out),
      // One opacity track: on, hold, hand over to the mark.
      Tk('dw-line', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .55, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 620, ease: Ease.linear),
      Tk('dw-mark', [Kf(clip: ClipInset.pct(0, .5, 0, .5), o: .6), Kf(clip: ClipInset.pct(0, 0, 0, 0), o: 1)], dur: 420, ease: Ease.inOut, delay: 280),
      ..._nameIn('dw', 500),
    ],
  ),

  // 3 — Phone Link --------------------------------------------------------------
  SplashDef(
    id: 'aut-phone-link',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Phone Link',
    line: 'Two small dots travel along two curved paths, one from each side, and meet where the logo appears.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linkaro', 'tagline': 'Phone and car, in step', 'mark': 'car', 'bg': '#eef2f6', 'ink': '#14202e', 'accent': '#2f7de1', 'homeBg': '#ffffff', 'homeInk': '#14202e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 150);
      Widget path(String part, String d) => Positioned.fill(
            child: Part(part,
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path(d, stroke: c.ink.withValues(alpha: .2), width: 2, dash: const [.02, .025], pathLength: 1),
                ])),
          );
      Widget dot(String part) => Positioned(
            left: -7,
            top: -7,
            child: Part(part, child: Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
          );
      final art = SizedBox(
        width: 260,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          path('pl-path0', 'M10 130Q40 40 130 75'),
          path('pl-path1', 'M250 130Q220 40 130 75'),
          dot('pl-a'),
          dot('pl-b'),
          Positioned(
            left: 90,
            top: 35,
            child: Part('pl-mark',
                child: Container(
                  width: 80,
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(24)),
                  child: c.mark(size: 54, color: _white),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'pl', font: 'sans', size: 44, gap: 24);
    },
    intro: (c) {
      Tk travel(String part, List<(double, double)> pts) {
        final n = pts.length;
        return Tk(part, [for (var i = 0; i < n; i++) Kf(t: Tf(x: pts[i].$1, y: pts[i].$2), off: i / (n - 1))], dur: 520, ease: Ease.inOut, delay: 60);
      }

      Tk fade(String part) => Tk(part, const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .2),
            Kf(o: 1, off: .8, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 640, ease: Ease.linear, delay: 20);
      return [
        _fadeIn('pl-path0', 0, 260),
        _fadeIn('pl-path1', 0, 260),
        travel('pl-a', _arc(10, 130, 40, 40, 130, 75)),
        fade('pl-a'),
        travel('pl-b', _arc(250, 130, 220, 40, 130, 75)),
        fade('pl-b'),
        Moves.scaleIn('pl-mark', 540, from: .9, spring: Spring.soft),
        ..._nameIn('pl', 600),
      ];
    },
  ),

  // ===================== AUTO PARTS ===========================================

  // 4 — Part Blueprint ----------------------------------------------------------
  SplashDef(
    id: 'aut-part-blueprint',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Part Blueprint',
    line: 'A faint grid appears, then a nut and a bolt draw on in thin lines, like a technical drawing.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Gridbolt', 'tagline': 'Parts drawn to fit', 'mark': 'wrench', 'bg': '#132a4a', 'ink': '#eaf1fb', 'accent': '#8cc0ff', 'homeBg': '#f5f8fc', 'homeInk': '#132a4a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 160);
      final shapes = [
        SvgShape.path(_bpHex(60, 80, 38), stroke: c.accent, width: 2.5),
        // rotate(-90 60 80): the ring starts at 12 o'clock.
        SvgShape.circle(60, 80, 17, stroke: c.accent, width: 2.5, start: -90),
        SvgShape.path('M118 40h56v20h-56z', stroke: c.accent, width: 2.5),
        SvgShape.path('M130 60v74h32V60', stroke: c.accent, width: 2.5),
        SvgShape.path('M130 74l32 8M130 90l32 8M130 106l32 8M130 122l32 8', stroke: c.accent, width: 2.5),
      ];
      final art = SizedBox(
        width: 200,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          // No stroke-linecap / linejoin: SVG's own butt / miter.
          Positioned.fill(
            child: Part('bp-grid',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path(_bpGrid, stroke: c.accent.withValues(alpha: .16), width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          for (var i = 0; i < shapes.length; i++)
            Positioned.fill(child: Part.builder('bp-d$i', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [shapes[i]]))),
          Positioned.fill(
            child: Part.builder('bp-dim',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.path('M118 148h56M118 143v10M174 143v10', stroke: c.ink.withValues(alpha: .5), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'bp', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('bp-grid', 0, 320),
      for (var i = 0; i < 5; i++) _draw('bp-d$i', 80 + i * 70, 380),
      _draw('bp-dim', 420, 260, Ease.out),
      ..._nameIn('bp', 520),
    ],
  ),

  // 5 — Bolt Thread -------------------------------------------------------------
  SplashDef(
    id: 'aut-bolt-thread',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Bolt Thread',
    line: 'A bolt\'s thread draws on from top to bottom, then the hex head turns one face to tighten.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Threadwell', 'tagline': 'Every fixing, sorted by size', 'mark': 'wrench', 'bg': '#f3f1ed', 'ink': '#1b1d21', 'accent': '#c9452b', 'homeBg': '#ffffff', 'homeInk': '#1b1d21'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 160);
      final head = Positioned(
        left: 18,
        top: 18,
        child: Part(
          'bt-head',
          // overflow: hidden; clip-path: inset(0 round 5px).
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              width: 84,
              height: 34,
              child: ColoredBox(
                color: c.accent,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -28,
                    top: 0,
                    width: 168,
                    height: 34,
                    child: Part('bt-faces',
                        child: Stack(clipBehavior: Clip.none, children: [
                          for (var i = 0; i < 6; i++)
                            Positioned(left: i * 28.0 + 13, top: 0, width: 2, height: 34, child: Opacity(opacity: .55, child: ColoredBox(color: c.bg))),
                        ])),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
      final art = SizedBox(
        width: 120,
        height: 160,
        child: Part(
          'bt-bolt',
          child: Stack(clipBehavior: Clip.none, children: [
            head,
            // The shank: linejoin round, SVG's own butt caps.
            Positioned.fill(
              child: Part.builder('bt-shank',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.path('M42 52V146h36V52', stroke: c.ink, width: 3.5, cap: StrokeCap.butt),
                      ])),
            ),
            for (var i = 0; i < 6; i++)
              Positioned.fill(
                child: Part.builder('bt-th$i',
                    builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                          SvgShape.path('M42 ${62 + i * 13}l36 8', stroke: c.ink, width: 3, join: StrokeJoin.miter),
                        ])),
              ),
          ]),
        ),
      );
      return _col(c, art, pre: 'bt', font: 'sans', size: 46, gap: 24);
    },
    intro: (c) => [
      _fadeUp('bt-head', 0, 300, 8),
      _draw('bt-shank', 60, 320, Ease.out),
      for (var i = 0; i < 6; i++) _draw('bt-th$i', 140 + i * 45, 200, Ease.out),
      // One face of the hex slides past: the head turns 60° and stops.
      Tk('bt-faces', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 28))], dur: 420, ease: Ease.inOut, delay: 440),
      Tk('bt-bolt', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: 4))], dur: 420, ease: Ease.inOut, delay: 440),
      ..._nameIn('bt', 560),
    ],
  ),

  // 6 — Fit Check ---------------------------------------------------------------
  SplashDef(
    id: 'aut-fit-check',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Fit Check',
    line: 'Two halves slide in from each side, lock at a dovetail joint and become one block that carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fitmesh', 'tagline': 'Matched to your model', 'mark': 'wrench', 'bg': '#ffffff', 'ink': '#17191e', 'accent': '#2a6f5f', 'homeBg': '#f6f7f8', 'homeInk': '#17191e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 100);
      final art = Part(
        'fc-join',
        child: SizedBox(
          width: 180,
          height: 100,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('fc-l',
                  child: Part.builder('fc-lp',
                      builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                            SvgShape.path('M14 0H90L80 34 100 34 100 66 80 66 90 100H14A14 14 0 0 1 0 86V14A14 14 0 0 1 14 0Z', fill: v.color ?? c.ink),
                          ]))),
            ),
            Positioned.fill(
              child: Part('fc-r',
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M89.5 0H166A14 14 0 0 1 180 14V86A14 14 0 0 1 166 100H89.5L79.5 66 99.5 66 99.5 34 79.5 34Z', fill: c.accent),
                  ])),
            ),
            Positioned.fill(child: Part('fc-mark', child: Center(child: c.mark(size: 56, color: _white)))),
          ]),
        ),
      );
      return _col(c, art, pre: 'fc', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) {
      Tk slide(String part, double dx) => Tk(part, [Kf(o: 0, t: Tf(x: dx)), const Kf(o: 1, t: Tf(x: 0))], dur: 420, ease: Ease.out, delay: 0);
      return [
        slide('fc-l', -70),
        slide('fc-r', 70),
        // The click: a small settle of the whole join, then one colour.
        Tk('fc-join', const [Kf(t: Tf(s: 1), off: 0), Kf(t: Tf(s: 1.04), off: .3, ease: Ease.out), Kf(t: Tf(s: 1), off: 1)], dur: 300, ease: Ease.linear, delay: 400),
        Tk('fc-lp', [Kf(color: c.ink), Kf(color: c.accent)], dur: 260, ease: Ease.out, delay: 420),
        Tk('fc-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 470),
        ..._nameIn('fc', 540),
      ];
    },
  ),

  // 7 — Catalogue Page ----------------------------------------------------------
  SplashDef(
    id: 'aut-catalogue-page',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Catalogue Page',
    line: 'An open catalogue turns one page over its spine, and the new page shows the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Leafparts',
      'tagline': 'The whole catalogue, one tap',
      'mark': 'wrench',
      'bg': '#efe9df',
      'ink': '#1f1c18',
      'accent': '#b5462e',
      'paper': '#fffdf8',
      'homeBg': '#fbf8f3',
      'homeInk': '#1f1c18'
    },
    build: (c) {
      final paper = c.a.color('paper') ?? const Color(0xFFFFFDF8);
      Widget page(BorderRadius r, Widget inner, {List<BoxShadow>? shadow}) => Container(
            width: 100,
            height: 136,
            decoration: BoxDecoration(color: paper, borderRadius: r, boxShadow: shadow),
            child: inner,
          );
      // The leaf's front (an inset 1 px shade at the spine) and back
      // (`rotateY(180deg)` in the leaf: drawn mirrored here, so the turned
      // leaf shows it the right way round).
      final front = Stack(children: [
        page(_cpRight, _cpLines(c)),
        const Positioned.fill(child: InsetShadow(x: 1, color: Color.fromRGBO(0, 0, 0, .08), radii: _cpRight)),
      ]);
      final back = Transform.flip(flipX: true, child: page(_cpRight, _cpLines(c)));
      final book = SizedBox(
        width: 200,
        height: 136,
        // perspective: 700px (origin 50% 50% = the spine, where the leaf turns).
        child: Perspective(
          depth: 700,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, top: 0, child: page(_cpLeft, _cpLines(c), shadow: _cpShadow)),
            Positioned(left: 100, top: 0, child: page(_cpRight, Center(child: c.mark(size: 60, color: c.accent)), shadow: _cpShadow)),
            // transform-origin 0 50%.
            Positioned(
              left: 100,
              top: 0,
              width: 100,
              height: 136,
              child: Part.builder('cp-leaf', origin: Alignment.centerLeft, builder: (_, v) => Backface(t: v.t, back: back, child: front)),
            ),
            Positioned(left: 99, top: 0, width: 2, height: 136, child: Opacity(opacity: .12, child: ColoredBox(color: c.ink))),
          ]),
        ),
      );
      return _col(c, Part('cp-book', child: book), pre: 'cp', size: 44, gap: 30);
    },
    intro: (c) => [
      _fadeUp('cp-book', 0, 340, 12),
      Tk('cp-leaf', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: -180))], dur: 560, ease: Ease.inOut, delay: 200),
      ..._nameIn('cp', 580),
    ],
  ),

  // 8 — Tyre Spin ---------------------------------------------------------------
  SplashDef(
    id: 'aut-tyre-spin',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Tyre Spin',
    line: 'A tyre outline draws on, turns slowly for half a turn and comes to a gentle stop.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Treadwise', 'tagline': 'Tyres for every road', 'mark': 'wrench', 'bg': '#1a1c20', 'ink': '#f1f2f4', 'accent': '#f0b429', 'homeBg': '#f6f6f7', 'homeInk': '#1a1c20'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 140);
      // stroke-linecap round on the <svg>; no linejoin (SVG's miter).
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      Widget still(String part, SvgShape s) => Positioned.fill(child: Part(part, child: SvgPaint(viewBox: vb, shapes: [s])));
      final art = Part(
        'ts-tyre',
        child: SizedBox(
          width: 140,
          height: 140,
          child: Stack(clipBehavior: Clip.none, children: [
            drawn('ts-o', SvgShape.circle(70, 70, 66, stroke: c.ink, width: 5, start: -90, join: StrokeJoin.miter)),
            still('ts-tr', SvgShape.path(_tsTread, stroke: c.ink.withValues(alpha: .5), width: 3, join: StrokeJoin.miter)),
            drawn('ts-rim', SvgShape.circle(70, 70, 40, stroke: c.accent, width: 4, start: -90, join: StrokeJoin.miter)),
            still('ts-sp', SvgShape.path(_tsSpokes, stroke: c.accent, width: 4, join: StrokeJoin.miter)),
            still('ts-hub', SvgShape.circle(70, 70, 7, fill: c.accent)),
          ]),
        ),
      );
      return _col(c, art, pre: 'ts', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('ts-o', 0, 380, Ease.out),
      _draw('ts-rim', 80, 340, Ease.out),
      _fadeIn('ts-tr', 140, 300),
      _fadeIn('ts-sp', 160, 280),
      _fadeIn('ts-hub', 160, 240),
      // Half a turn at an even pace that eases to a stop.
      Tk('ts-tyre', const [Kf(t: Tf(rot: -180)), Kf(t: Tf(rot: 0))], dur: 760, ease: Ease.cb(.3, .3, .25, 1), delay: 40),
      ..._nameIn('ts', 540),
    ],
  ),

  // 9 — Part Code ---------------------------------------------------------------
  SplashDef(
    id: 'aut-part-code',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Part Code',
    line: 'The logo and name settle, then the tagline types in letter by letter like a part number, a cursor at its end.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Partlyx', 'tagline': 'Search by part number', 'mark': 'wrench', 'bg': '#ffffff', 'ink': '#15171b', 'accent': '#d23a2a', 'homeBg': '#f6f6f7', 'homeInk': '#15171b'},
    build: (c) {
      final chars = _pcChars(c), ws = _pcWidths(c);
      final style = _pcStyle(c.muted);
      // The tag is spelt in spans (engine.js fitName zooms it as one piece).
      // Its line box is 15 × 1.3 = 19.5 tall; the caret sits at left 0 + 3
      // (margin), top 50% − 7.5 = 2.25.
      final tag = Part(
        'pc-tag',
        child: NameZoom(
          child: Stack(clipBehavior: Clip.none, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < chars.length; i++)
                SizedBox(width: ws[i], height: 19.5, child: Part('pc-ch$i', child: Line(chars[i], style, align: TextAlign.left, upper: true))),
              if (chars.isEmpty) const SizedBox(height: 19.5),
            ]),
            Positioned(left: 3, top: 2.25, child: Part('pc-caret', child: SizedBox(width: 8, height: 15, child: ColoredBox(color: c.accent)))),
          ]),
        ),
      );
      final art = Part(
        'pc-mark',
        child: Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(20)),
          child: c.mark(size: 52, color: _white),
        ),
      );
      return _col(c, art, pre: 'pc', font: 'sans', size: 46, gap: 24, tag: tag);
    },
    intro: (c) {
      final ws = _pcWidths(c);
      final n = ws.length;
      final step = _pcStep(n);
      // The cursor keeps pace with the typing: it sits at the right edge of
      // each letter as that letter appears. The HTML reads offsetLeft +
      // offsetWidth from the layout: the sum of the spans' widths up to it.
      final xs = <double>[];
      var pre = 0.0;
      for (final w in ws) {
        pre += w;
        xs.add(pre);
      }
      return [
        Tk('pc-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
        _blurIn('pc-word', 120, 360),
        Moves.show('pc-tag', 380),
        for (var i = 0; i < n; i++) Tk('pc-ch$i', const [Kf(o: 0), Kf(o: 1)], dur: 40, ease: Ease.out, delay: 420 + (i + 1) * step - 30),
        Tk('pc-caret', const [Kf(o: 0), Kf(o: 1)], dur: 80, ease: Ease.out, delay: 380),
        if (n > 0)
          Tk('pc-caret', [
            const Kf(t: Tf(x: 0), off: 0),
            for (var i = 0; i < n; i++) Kf(t: Tf(x: xs[i]), off: (i + 1) / n),
          ], dur: (n * step).round(), ease: Ease.linear, delay: 420),
      ];
    },
    wait: (c) => [
      Tk('pc-caret', const [Kf(o: 1), Kf(o: 1, off: .5), Kf(o: .15, off: .55), Kf(o: .15, off: .95), Kf(o: 1)], dur: 1100, ease: Ease.linear, iterations: double.infinity),
    ],
  ),

  // 10 — Exploded View ----------------------------------------------------------
  SplashDef(
    id: 'aut-exploded-view',
    cat: 'auto',
    sub: 'autoparts',
    name: 'Exploded View',
    line: 'Four quarters of the logo drift in from the corners and meet, assembling it like an exploded parts diagram.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kitwright', 'tagline': 'Every part, in its place', 'mark': 'wrench', 'bg': '#20262e', 'ink': '#eef1f4', 'accent': '#ff8a3d', 'homeBg': '#f5f6f7', 'homeInk': '#20262e'},
    build: (c) {
      // clip-path: inset(t r b l) for each quarter.
      final q = [ClipInset.pct(0, .5, .5, 0), ClipInset.pct(0, 0, .5, .5), ClipInset.pct(.5, .5, 0, 0), ClipInset.pct(.5, 0, 0, .5)];
      final art = SizedBox(
        width: 130,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ev-tile', child: InsetShadow(spread: 2, color: cmix(c.ink, .18, transparent), radius: 32))),
          for (var i = 0; i < 4; i++)
            Positioned.fill(child: Part('ev-q$i', child: ShapeClip(q[i], child: Center(child: c.mark(size: 96, color: c.accent))))),
        ]),
      );
      return _col(c, art, pre: 'ev', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) {
      const dirs = [(-1, -1), (1, -1), (-1, 1), (1, 1)];
      return [
        for (var i = 0; i < 4; i++)
          Tk('ev-q$i', [Kf(o: 0, t: Tf(x: dirs[i].$1 * 34.0, y: dirs[i].$2 * 34.0)), const Kf(o: 1, t: Tf(x: 0, y: 0))], dur: 560, ease: Ease.out, delay: i * 50),
        _fadeIn('ev-tile', 420, 320),
        ..._nameIn('ev', 560),
      ];
    },
  ),
];
