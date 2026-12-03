// Productivity splashes A (variants/prd-a.js) — tasks and notes.
// Speed is the brand: short intros (≈ 800 ms), calm ease-out, at most one
// ≤ 1.05 overshoot, no confetti or shake. Task words come from args
// categories. Frame 0 is background only, the name lands last and holds still.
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

// ---- Local helpers (the prd-a.js helpers) --------------------------------------

const _white = Color(0xFFFFFFFF);

/// prd-a.js `fadeUp` (default 300 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// prd-a.js `fadeIn` (default 240 ms).
Tk _fadeIn(String part, num delay, [int dur = 240]) => Moves.fadeIn(part, delay, dur);

/// prd-a.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// One small pulse 1 → [peak] → 1 (the single allowed overshoot).
Tk _pulse(String part, num delay, [int dur = 280, double peak = 1.05]) => Tk(part, [
      const Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
      Kf(t: Tf(s: peak), off: .4, ease: Ease.inOut),
      const Kf(t: Tf(s: 1), off: 1),
    ], dur: dur, ease: Ease.linear, delay: delay);

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// `nameBlock(c, p, font, size)`: the name over the tagline, 10 px apart.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _nameBlock(SplashCtx c, String p, String font, double size) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return _col(10, [
    Part('$p-word', child: Line(c.a.brand, st)),
    Part('$p-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// `words(c)`.
List<String> _words(SplashCtx c) {
  final w = c.a['categories'] as List?;
  return (w == null ? const ['Inbox', 'Today', 'Upcoming', 'Projects'] : w.cast<String>());
}

Color _hex(String s) => SplashArgs.parseHex(s) ?? const Color(0xFF000000);

// ---- Page peel geometry (prd-a.js `peelShapes`) ---------------------------------

const double _ps = 148;

/// Cover and flap outlines for a diagonal peel from the top-right corner,
/// peeled length [l] (0 … 2·PS); five points each, every number toFixed(1).
/// The flap's points are shifted by PS (its box starts PS left of the page).
(ClipPoly, ClipPoly) _peelShapes(double l) {
  const s = _ps;
  ClipPoly p(List<List<double>> pts, [double dx = 0]) => ClipPoly.px([for (final q in pts) (toFixed(q[0] + dx), toFixed(q[1]))]);
  final cover = l <= s
      ? [
          [0.0, 0.0],
          [s - l, 0.0],
          [s, l],
          [s, s],
          [0.0, s],
        ]
      : [
          [0.0, l - s],
          [0.0, l - s],
          [2 * s - l, s],
          [2 * s - l, s],
          [0.0, s],
        ];
  final flap = l <= s
      ? [
          [s - l, 0.0],
          [s - l, l],
          [s, l],
          [s, l],
          [s - l, 0.0],
        ]
      : [
          [s - l, l - s],
          [s - l, l],
          [2 * s - l, l],
          [2 * s - l, s],
          [0.0, l - s],
        ];
  return (p(cover), p(flap, s));
}

// ---- Shared row art -------------------------------------------------------------

Widget _box(double w, double h, Color c, double r) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r))));

final List<SplashDef> productivityA = [
  // 1 — Circle tick -------------------------------------------------------------
  SplashDef(
    id: 'prd-circle-tick',
    cat: 'productivity',
    sub: 'tasks',
    name: 'Circle tick',
    line: 'A ring fills clockwise, a check draws inside it, the badge nudges to 1.05 and back, the name rises.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Roundup',
      'tagline': 'Close every loop',
      'mark': 'check',
      'bg': '#0f1a2e',
      'ink': '#ffffff',
      'accent': '#4ade80',
      'categories': ['Plan the week', 'Call Priya', 'Send invoice', 'Gym at 6'],
      'homeBg': '#f6f8fb',
      'homeInk': '#0f1a2e',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 124, 124);
      return Center(
        child: _col(30, [
          Part('ct-ico',
              child: SizedBox(
                width: 124,
                height: 124,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: Part('ct-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(62, 62, 52, stroke: c.accent, width: 8, opacity: .2)]))),
                  Positioned.fill(
                      child: Part.builder('ct-ring',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(62, 62, 52, stroke: c.accent, width: 8, start: -90)]))),
                  Positioned.fill(
                      child: Part.builder('ct-check',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M40 64l15 15 30-32', stroke: c.accent, width: 9)]))),
                ]),
              )),
          _nameBlock(c, 'ct', 'sans', 46),
        ]),
      );
    },
    intro: (c) => [
      _fadeIn('ct-track', 0, 200),
      _draw('ct-ring', 30, 400, Ease.cb(.45, 0, .2, 1)),
      _draw('ct-check', 340, 220, Ease.out),
      _pulse('ct-ico', 480, 280),
      _fadeUp('ct-word', 500, 300),
      _fadeUp('ct-tag', 560, 260, 6),
    ],
  ),

  // 2 — List stack --------------------------------------------------------------
  SplashDef(
    id: 'prd-list-stack',
    cat: 'productivity',
    sub: 'tasks',
    name: 'List stack',
    line: 'Three task rows rise 60 ms apart, each one ticks in turn, then the name settles under them.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {
      'brand': 'Stacklist',
      'tagline': 'Your day, in order',
      'mark': 'check',
      'bg': '#f6f4ef',
      'ink': '#1c1b19',
      'accent': '#e4572e',
      'categories': ['Reply to Sam', 'Book the dentist', 'Ship the deck', 'Water the plants'],
      'homeBg': '#fbfaf7',
      'homeInk': '#1c1b19',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 24, 24);
      const sh = Color.fromRGBO(28, 27, 25, .06);
      final ws = _words(c).take(3).toList();
      const bars = [30.0, 22.0, 38.0];
      Widget row(int i) => Part('ls-row$i',
          child: SizedBox(
            width: 268,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(15), boxShadow: [cssShadow(0, 1, 2, sh), cssShadow(0, 8, 20, sh)]),
              // display:flex; align-items:center; gap:14px; padding:0 18px —
              // placed absolutely so a wider fallback font cannot overflow.
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 18,
                  top: 15,
                  width: 24,
                  height: 24,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(12, 12, 10, stroke: c.ink, width: 1.8, opacity: .28)])),
                    Positioned.fill(child: Part('ls-fill$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(12, 12, 11, fill: c.accent)]))),
                    Positioned.fill(
                        child: Part.builder('ls-check$i',
                            builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: const [SvgShape.path('M7.5 12.4l3 3 6-6.4', stroke: _white, width: 2.4)]))),
                  ]),
                ),
                Positioned(
                  left: 56,
                  top: 19,
                  child: Part('ls-text$i', child: Line(ws[i], SplashFonts.sans(size: 16, weight: FontWeight.w500, height: 1, color: c.ink), align: TextAlign.left)),
                ),
                Positioned(right: 18, top: 23, child: _box(bars[i], 8, cmix(c.ink, .1, transparent), 4)),
              ]),
            ),
          ));
      return Center(
        child: _col(34, [
          _col(10, [for (var i = 0; i < ws.length; i++) row(i)]),
          _nameBlock(c, 'ls', '', 46),
        ]),
      );
    },
    intro: (c) {
      final n = math.min(3, _words(c).length);
      return [
        for (var i = 0; i < n; i++) ...[
          _fadeUp('ls-row$i', i * 60, 320, 18),
          Tk('ls-fill$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 200, ease: Ease.out, delay: 200 + i * 60),
          _draw('ls-check$i', 200 + i * 60 + 60, 180, Ease.out),
          Tk('ls-text$i', const [Kf(o: 1), Kf(o: .5)], dur: 200, ease: Ease.out, delay: 200 + i * 60 + 60),
        ],
        _fadeUp('ls-word', 480, 300),
        _fadeUp('ls-tag', 540, 260, 6),
      ];
    },
  ),

  // 3 — Check stroke ------------------------------------------------------------
  SplashDef(
    id: 'prd-check-stroke',
    cat: 'productivity',
    sub: 'tasks',
    name: 'Check stroke',
    line: 'One big freehand check is struck in two moves — a short dip, then a long flick up — as it swings level, and the name wipes in along the flick.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Tickly',
      'tagline': 'Done feels good',
      'mark': 'check',
      'bg': '#5b4cf0',
      'ink': '#ffffff',
      'accent': '#d4f56b',
      'categories': ['Today', 'Next', 'Someday', 'Done'],
      'homeBg': '#f7f6ff',
      'homeInk': '#211a6b',
    },
    build: (c) {
      // No ring: one bold open check, pivoting about its corner (58, 104) of 160 × 120.
      return Center(
        child: _col(30, [
          Part('cs-art',
              origin: const Alignment(58 / 80 - 1, 104 / 60 - 1),
              child: SizedBox(
                width: 160,
                height: 120,
                child: Part.builder('cs-check',
                    builder: (_, v) => SvgPaint(
                          shapes: [SvgShape.path('M18 64L58 104L144 18', stroke: c.accent, width: 20)],
                          viewBox: const Rect.fromLTWH(0, 0, 160, 120),
                          draw: v.draw,
                        )),
              )),
          _nameBlock(c, 'cs', 'grotesk', 48),
        ]),
      );
    },
    intro: (c) => [
      // The short leg is about a third of the stroke: it dips in fast, the pen
      // turns at the corner, and the long leg flicks up and eases out.
      Tk('cs-check', const [
        Kf(draw: -.02, off: 0, ease: Ease.out), // offset 1 → 1.02 in engine.js
        Kf(draw: .32, off: .34, ease: Cubic(.55, 0, .2, 1)),
        Kf(draw: 1, off: 1),
      ], dur: 460, ease: Ease.linear, delay: 20),
      Tk('cs-art', const [Kf(t: Tf(rot: -14, x2: 0, y2: 6)), Kf(t: Tf())], dur: 560, ease: Ease.out),
      Tk('cs-word', [Kf(clip: ClipInset.pct(-.2, 1, -.2, 0)), Kf(clip: ClipInset.pct(-.2, 0, -.2, 0))], dur: 380, ease: Ease.inOut, delay: 400),
      _fadeIn('cs-word', 400, 80),
      _fadeUp('cs-tag', 600, 280, 6),
    ],
  ),

  // 4 — Strike-through ----------------------------------------------------------
  SplashDef(
    id: 'prd-strike-through',
    cat: 'productivity',
    sub: 'tasks',
    name: 'Strike-through',
    line: 'A task appears, a line strikes through it, and it lifts away as the wordmark rises into its place.',
    uses: const ['brand', 'tagline', 'categories[0]', 'colours'],
    args: const {
      'brand': 'Crossoff',
      'tagline': 'Less list, more done',
      'mark': 'check',
      'bg': '#fff8e7',
      'ink': '#1d1a14',
      'accent': '#d9381e',
      'categories': ['Write the brief', 'Pay rent', 'Call Mum', 'Plan Q4'],
      'homeBg': '#fffcf3',
      'homeInk': '#1d1a14',
    },
    build: (c) {
      final w = _words(c);
      // The task (26 px, line-height 1) with its strike line: left/right
      // −8 px, top 50 % − 1 px, 3 px tall, scaled from its left end.
      final task = Stack(clipBehavior: Clip.none, children: [
        Line(w.isEmpty ? '' : w[0], SplashFonts.sans(size: 26, weight: FontWeight.w500, height: 1, color: c.ink)),
        Positioned(
          left: -8,
          right: -8,
          top: 12,
          height: 3,
          child: Part('so-line', origin: Alignment.centerLeft, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
        ),
      ]);
      return Center(
        child: _col(12, [
          // display:grid; place-items:center; both in grid-area 1/1.
          Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            Part('so-task', child: Part('so-task-in', child: task)),
            Part('so-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          ]),
          Part('so-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('so-task-in', 0, 220, 6),
      Tk('so-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 260, ease: Ease.inOut, delay: 180),
      Tk('so-task', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: -16))], dur: 220, ease: Ease.out, delay: 460),
      Tk('so-word', const [Kf(o: 0, t: Tf(y: 16), blur: 5), Kf(o: 1, t: Tf(), blur: 0)], dur: 340, ease: Ease.out, delay: 500),
      _fadeUp('so-tag', 580, 260, 6),
    ],
  ),

  // 5 — Priority flags ----------------------------------------------------------
  SplashDef(
    id: 'prd-priority-flags',
    cat: 'productivity',
    sub: 'tasks',
    name: 'Priority flags',
    line: 'Three priority flags drop in and settle; the low ones step away and the top flag stays above the name.',
    uses: const ['brand', 'tagline', 'flags[3]', 'colours'],
    args: const {
      'brand': 'Firstly',
      'tagline': 'First things first',
      'mark': 'check',
      'bg': '#ffffff',
      'ink': '#111827',
      'accent': '#e5484d',
      'flags': ['#3b82f6', '#e5484d', '#f5a524'],
      'categories': ['Urgent', 'This week', 'Later', 'Waiting'],
      'homeBg': '#f8f9fb',
      'homeInk': '#111827',
    },
    build: (c) {
      Widget flag(Color col) => SvgPaint(width: 70, height: 102, viewBox: const Rect.fromLTWH(0, 0, 44, 64), shapes: [
            SvgShape.rect(8, 4, 3.6, 58, rx: 1.8, fill: col),
            SvgShape.path('M11.6 7H36l-6.5 10.5L36 28H11.6z', fill: col, stroke: col, width: 2, cap: StrokeCap.butt),
          ]);
      final fl = ((c.a['flags'] as List?) ?? const ['#3b82f6', '#e5484d', '#f5a524']).cast<String>();
      return Center(
        child: _col(30, [
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < fl.length; i++) ...[
              if (i > 0) const SizedBox(width: 22),
              Part('pf-$i', child: Part('pf-in$i', child: flag(_hex(fl[i])))),
            ],
          ]),
          _nameBlock(c, 'pf', 'sans', 46),
        ]),
      );
    },
    intro: (c) {
      const order = [0, 2, 1]; // low, medium, then the top priority (centre)
      return [
        for (var i = 0; i < order.length; i++)
          Tk('pf-in${order[i]}', const [Kf(o: 0, t: Tf(y: -46)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: i * 60),
        // The two lower priorities slide out toward the edges and fade.
        Tk('pf-0', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: -14, y: 8))], dur: 220, ease: Ease.out, delay: 460),
        Tk('pf-2', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: 14, y: 8))], dur: 220, ease: Ease.out, delay: 460),
        _pulse('pf-1', 480, 280),
        _fadeUp('pf-word', 520, 300),
        _fadeUp('pf-tag', 580, 260, 6),
      ];
    },
  ),

  // 6 — Inbox zero --------------------------------------------------------------
  SplashDef(
    id: 'prd-inbox-zero',
    cat: 'productivity',
    sub: 'tasks',
    name: 'Inbox zero',
    line: 'Four inbox rows fold upward into a single dot, and the dot opens into the logo above the name.',
    uses: const ['brand', 'tagline', 'mark', 'categories[4]', 'colours'],
    args: const {
      'brand': 'Clearday',
      'tagline': 'Clear the deck by nine',
      'mark': 'monogram',
      'bg': '#111418',
      'ink': '#f3f4f6',
      'accent': '#60a5fa',
      'categories': ['Team standup', 'Invoice #204', 'Flight check-in', 'Weekly review'],
      'homeBg': '#f6f7f9',
      'homeInk': '#111418',
    },
    build: (c) {
      final ws = _words(c).take(4).toList();
      const bars = [34.0, 22.0, 28.0, 18.0];
      Widget row(int i) => Positioned(
            left: 65,
            top: 330 + i * 54.0,
            width: 260,
            height: 44,
            child: Part('iz-r$i',
                child: Part('iz-in$i',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.ink, .08, transparent), borderRadius: BorderRadius.circular(12)),
                      // display:flex; align-items:center; gap:12px; padding:0 16px.
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned(left: 16, top: 18, child: SizedBox(width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
                        Positioned(
                          left: 36,
                          top: 15,
                          child: Line(ws[i], SplashFonts.sans(size: 14, weight: FontWeight.w500, height: 1, color: c.ink), align: TextAlign.left),
                        ),
                        Positioned(right: 16, top: 19, child: _box(bars[i], 6, cmix(c.ink, .22, transparent), 3)),
                      ]),
                    ))),
          );
      final t = c.a.brand.trim();
      return StageBox(children: [
        for (var i = 0; i < ws.length; i++) row(i),
        Positioned(
            left: 187,
            top: 346,
            width: 16,
            height: 16,
            child: Part('iz-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
        Positioned(
          left: 155,
          top: 314,
          width: 80,
          height: 80,
          child: Part('iz-mark',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: Line(t.isEmpty ? '' : t[0].toUpperCase(), SplashFonts.grotesk(size: 40, weight: FontWeight.w700, height: 1, color: c.bg))),
              )),
        ),
        Positioned(left: 0, right: 0, top: 420, child: Align(alignment: Alignment.topCenter, child: _nameBlock(c, 'iz', 'grotesk', 44))),
      ]);
    },
    intro: (c) {
      final n = math.min(4, _words(c).length);
      return [
        for (var i = 0; i < n; i++) ...[
          _fadeUp('iz-in$i', i * 30, 240, 12),
          Tk('iz-r$i', [
            const Kf(o: 1, t: Tf(), off: 0, ease: Ease.inOut),
            const Kf(o: 1, off: .55, ease: Ease.inOut),
            Kf(o: 0, t: Tf(y: 354 - (352 + i * 54.0), sx: .06, sy: .36), off: 1),
          ], dur: 250, ease: Ease.linear, delay: 300 + i * 20),
        ],
        Tk('iz-dot', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .45, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 2.2), off: 1),
        ], dur: 330, ease: Ease.linear, delay: 440),
        Tk('iz-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 580),
        _fadeUp('iz-word', 600, 260),
        _fadeUp('iz-tag', 650, 220, 6),
      ];
    },
  ),

  // 7 — Caret type --------------------------------------------------------------
  SplashDef(
    id: 'prd-caret-type',
    cat: 'productivity',
    sub: 'notes',
    name: 'Caret type',
    line: 'A text caret blinks twice, then the name types itself out at 35 ms a letter; the caret steps away.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Jotter',
      'tagline': 'Write it down before it’s gone',
      'mark': 'book',
      'bg': '#17181c',
      'ink': '#f4efe6',
      'accent': '#ffb547',
      'categories': ['Ideas', 'Journal', 'Work', 'Reading'],
      'homeBg': '#fbf8f1',
      'homeInk': '#17181c',
    },
    build: (c) {
      const size = 54.0;
      final st = SplashFonts.wordGrotesk(c.ink, size: size, weight: FontWeight.w600);
      final chars = [for (final r in c.a.brand.runes) String.fromCharCode(r)];
      // A caret: top .06em, 3 px wide, .92em tall, radius 2.
      Widget caret(String part) => Part(part, child: _box(3, .92 * size, c.accent, 2));
      return Center(
        child: _col(12, [
          // Each letter an inline-block span (position:relative) holding its
          // caret at right −5 px; the first also holds the blinking one at
          // left −6 px.
          FitWidth(child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < chars.length; i++)
              Stack(clipBehavior: Clip.none, children: [
                Part('ty-g$i', child: Line(chars[i] == ' ' ? ' ' : chars[i], st)),
                if (i == 0) Positioned(left: -6, top: .06 * size, child: caret('ty-c0')),
                Positioned(right: -5, top: .06 * size, child: caret('ty-cc$i')),
              ]),
          ])),
          Part('ty-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const t0 = 400, step = 35;
      final n = c.a.brand.runes.length, end = t0 + (n - 1) * step;
      final caretOut = math.max(end + 160, 700);
      // Two blinks (on · off · on · off), sharp edges like a real caret.
      final out = <Tk>[
        Tk('ty-c0', const [
          Kf(o: 0, off: 0),
          Kf(o: 1, off: .02),
          Kf(o: 1, off: .32),
          Kf(o: 0, off: .34),
          Kf(o: 0, off: .56),
          Kf(o: 1, off: .58),
          Kf(o: 1, off: .9),
          Kf(o: 0, off: .92),
          Kf(o: 0, off: 1),
        ], dur: t0, ease: Ease.linear),
      ];
      for (var i = 0; i < n; i++) {
        final t = t0 + i * step, last = i == n - 1, dur = last ? caretOut + 140 - t : step;
        out.add(Tk('ty-g$i', const [Kf(o: 0), Kf(o: 1)], dur: 16, ease: Ease.linear, delay: t));
        out.add(Tk(
            'ty-cc$i',
            last
                ? [const Kf(o: 0, off: 0), const Kf(o: 1, off: .02), Kf(o: 1, off: (caretOut - t) / dur), const Kf(o: 0, off: 1)]
                : const [Kf(o: 0, off: 0), Kf(o: 1, off: .04), Kf(o: 1, off: .96), Kf(o: 0, off: 1)],
            dur: dur,
            ease: Ease.linear,
            delay: t));
      }
      return [...out, _fadeUp('ty-tag', end + 60, 260, 6)];
    },
  ),

  // 8 — Page peel ---------------------------------------------------------------
  SplashDef(
    id: 'prd-page-peel',
    cat: 'productivity',
    sub: 'notes',
    name: 'Page peel',
    line: 'A blank page’s corner lifts into a dog-ear, then the page folds away and shows the logo beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Leafnote',
      'tagline': 'A fresh page for every idea',
      'mark': 'book',
      'bg': '#e4ebe1',
      'ink': '#1d2b22',
      'accent': '#2f6b4a',
      'categories': ['Ideas', 'Meetings', 'Recipes', 'Reading'],
      'homeBg': '#f7faf5',
      'homeInk': '#1d2b22',
    },
    build: (c) {
      const paper = Color(0xFFFBFAF6);
      // Bars: 72 / 88 / 56 % of the 104 px content box (148 − 2 × 22).
      const bw = [72.0, 88.0, 56.0];
      return Center(
        child: _col(30, [
          Part('pp-wrap',
              child: DropShadow(
                y: 8,
                blur: 16,
                color: const Color.fromRGBO(29, 43, 34, .14),
                child: SizedBox(
                  width: _ps,
                  height: _ps,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                        child: DecoratedBox(
                            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(34)),
                            child: Center(child: c.mark(size: 76, color: paper)))),
                    Positioned.fill(
                      child: Part('pp-cover',
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 22),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  for (var i = 0; i < 3; i++) ...[
                                    if (i > 0) const SizedBox(height: 12),
                                    _box(bw[i] / 100 * 104, 8, cmix(c.ink, .12, transparent), 4),
                                  ],
                                ]),
                              ),
                            )),
                      ),
                    Positioned(
                      left: -_ps,
                      top: 0,
                      width: 2 * _ps,
                      height: 2 * _ps,
                      child: Part('pp-flap',
                            child: DecoratedBox(
                                decoration: BoxDecoration(
                                    gradient: cssLinear(135, const Size(2 * _ps, 2 * _ps), const [Color(0xFFDCD8CB), Color(0xFFF4F2EA)], const [0, .6])))),
                      ),
                  ]),
                ),
              )),
          _nameBlock(c, 'pp', '', 44),
        ]),
      );
    },
    intro: (c) {
      // L(t): a quick lift to a dog-ear, a beat, then the full fold away.
      const n = 32;
      double eo(double x) => 1 - math.pow(1 - x, 3).toDouble();
      double eio(double x) => x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3) / 2;
      double l(double u) => u < .3
          ? .3 * _ps * eo(u / .3)
          : u < .42
              ? .3 * _ps
              : .3 * _ps + 1.7 * _ps * eio((u - .42) / .58);
      final cov = <Kf>[], flp = <Kf>[];
      for (var i = 0; i <= n; i++) {
        final u = i / n, len = l(u);
        final (cs, fs) = _peelShapes(len);
        cov.add(Kf(clip: cs, off: u));
        flp.add(Kf(clip: fs, o: len < _ps ? 1 : math.max(0, 1 - (len - _ps) / (.35 * _ps)), off: u));
      }
      return [
        _fadeIn('pp-wrap', 0, 200),
        Tk('pp-cover', cov, dur: 600, ease: Ease.linear, delay: 100),
        Tk('pp-flap', flp, dur: 600, ease: Ease.linear, delay: 100),
        _fadeUp('pp-word', 540, 300),
        _fadeUp('pp-tag', 600, 260, 6),
      ];
    },
  ),

  // 9 — Block assemble ----------------------------------------------------------
  SplashDef(
    id: 'prd-block-assemble',
    cat: 'productivity',
    sub: 'notes',
    name: 'Block assemble',
    line: 'Four content blocks slide in from four sides and snap into a page; the page card closes behind them as the icon.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Blockpad',
      'tagline': 'Notes, built from blocks',
      'mark': 'book',
      'bg': '#f1f0ff',
      'ink': '#1b1838',
      'accent': '#6c5ce7',
      'categories': ['Pages', 'Tables', 'Boards', 'Docs'],
      'homeBg': '#faf9ff',
      'homeInk': '#1b1838',
    },
    build: (c) {
      const sh1 = Color.fromRGBO(27, 24, 56, .06), sh2 = Color.fromRGBO(27, 24, 56, .10);
      final b = <(double, double, double, double, double, Color)>[
        (18, 20, 64, 14, 7, c.accent),
        (18, 46, 96, 40, 10, cmix(c.accent, .24, _white)),
        (18, 96, 44, 52, 10, cmix(c.accent, .6, _white)),
        (70, 96, 44, 52, 10, cmix(c.ink, .14, _white)),
      ];
      return Center(
        child: _col(32, [
          Part('ba-page',
              child: SizedBox(
                width: 132,
                height: 168,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: Part('ba-card',
                        child: DecoratedBox(
                            decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 1, 2, sh1), cssShadow(0, 14, 30, sh2)]))),
                  ),
                  for (var i = 0; i < b.length; i++)
                    Positioned(left: b[i].$1, top: b[i].$2, child: Part('ba-b$i', child: _box(b[i].$3, b[i].$4, b[i].$6, b[i].$5))),
                ]),
              )),
          _nameBlock(c, 'ba', 'sans', 46),
        ]),
      );
    },
    intro: (c) {
      const from = [
        [-80.0, -34.0, -8.0],
        [86.0, -14.0, 6.0],
        [-70.0, 46.0, 7.0],
        [80.0, 54.0, -6.0],
      ];
      return [
        for (var i = 0; i < 4; i++)
          Tk('ba-b$i', [Kf(o: 0, t: Tf(x: from[i][0], y: from[i][1], rot: from[i][2])), const Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: i * 50),
        Tk('ba-card', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 340),
        _pulse('ba-page', 360, 260, 1.03),
        _fadeUp('ba-word', 480, 300),
        _fadeUp('ba-tag', 540, 260, 6),
      ];
    },
  ),

  // 10 — Graph links ------------------------------------------------------------
  SplashDef(
    id: 'prd-graph-links',
    cat: 'productivity',
    sub: 'notes',
    name: 'Graph links',
    line: 'Note nodes pop in, links draw between them, and the little graph turns into place as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Nodebook',
      'tagline': 'Ideas, connected',
      'mark': 'spark',
      'bg': '#0e0f14',
      'ink': '#eceef5',
      'accent': '#a78bfa',
      'categories': ['Ideas', 'People', 'Projects', 'Sources'],
      'homeBg': '#f7f6fb',
      'homeInk': '#0e0f14',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      const cc = [75.0, 75.0];
      const p = [
        [75.0, 18.0],
        [129.0, 57.0],
        [108.0, 121.0],
        [42.0, 121.0],
        [21.0, 57.0],
      ];
      Widget ln(String part, List<double> a, List<double> b, Color col, double op) => Positioned.fill(
          child: Part.builder(part,
              builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                    SvgShape.path('M${_n(a[0])} ${_n(a[1])}L${_n(b[0])} ${_n(b[1])}', stroke: col, width: 2.6, opacity: op),
                  ])));
      Widget node(String part, double x, double y, double r, Color col) => Positioned(
          left: x - r,
          top: y - r,
          width: 2 * r,
          height: 2 * r,
          child: Part(part, child: DecoratedBox(decoration: BoxDecoration(color: col, shape: BoxShape.circle))));
      return Center(
        child: _col(30, [
          Part('gl-g',
              child: SizedBox(
                width: 150,
                height: 150,
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < 5; i++) ln('gl-e$i', p[i], p[(i + 1) % 5], c.ink, .38),
                  for (var i = 0; i < 5; i++) ln('gl-s$i', cc, p[i], c.accent, .8),
                  for (var i = 0; i < 5; i++) node('gl-n$i', p[i][0], p[i][1], 8, c.ink),
                  node('gl-c', 75, 75, 12, c.accent),
                ]),
              )),
          _nameBlock(c, 'gl', 'grotesk', 46),
        ]),
      );
    },
    intro: (c) {
      Tk pop(String part, num delay) => Tk(part, const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: delay);
      return [
        Tk('gl-g', const [Kf(t: Tf(rot: -14, s: .94)), Kf(t: Tf())], dur: 760, ease: Ease.out),
        pop('gl-c', 0),
        for (var i = 0; i < 5; i++) pop('gl-n$i', 50 + i * 40),
        for (var i = 0; i < 5; i++) _draw('gl-s$i', 160 + i * 40, 220, Ease.out),
        for (var i = 0; i < 5; i++) _draw('gl-e$i', 300 + i * 40, 200, Ease.out),
        _fadeUp('gl-word', 540, 300),
        _fadeUp('gl-tag', 600, 260, 6),
      ];
    },
  ),
];

/// A whole-number coordinate written as JS does (`75`, not `75.0`).
String _n(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
