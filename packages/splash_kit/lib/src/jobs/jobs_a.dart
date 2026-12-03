// Jobs & work splashes A (variants/job-a.js) — job search (8) and freelance (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Jobs is a calm, steady, respectful category: objects and abstract shapes
// only (no people, no outcomes, no pressure), soft eases, overshoot ≤ 1.04,
// no loops. Every object is drawn flat in the args colours.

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

// ---- Local helpers (the job-a.js helpers) -------------------------------------

/// job-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// job-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// job-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, size, gap})`: an object, the name (margin-top [gap])
/// and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `tile(c, size, radius, markSize)`: a flat tile in the accent colour with
/// the app's mark centred on it in the background colour.
Widget _tile(SplashCtx c, double size, double radius, double markSize) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(radius)),
      child: c.mark(size: markSize, color: c.bg),
    );

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

final List<SplashDef> jobsA = [
  // ===================== JOB SEARCH ===========================================

  // 1 — Lens Sweep -------------------------------------------------------------
  SplashDef(
    id: 'job-lens-sweep',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Lens Sweep',
    line: 'A magnifying glass draws on at the start of the name and glides across it; the name sharpens behind it and the glass comes back to rest above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Roleglass', 'tagline': 'Look closer at every role', 'mark': 'case', 'bg': '#eef3fb', 'ink': '#14213d', 'accent': '#2f6fd6', 'homeBg': '#f8fafd', 'homeInk': '#14213d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 64, 64);
      final lens = SizedBox(
        width: 64,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          // rotate(-90 26 26): the ring draws on from 12 o'clock.
          Positioned.fill(
            child: Part.builder('ls-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.circle(26, 26, 19, fill: cmix(c.accent, .10, transparent), stroke: c.accent, width: 4.5, start: -90),
                    ])),
          ),
          Positioned.fill(
            child: Part.builder('ls-handle',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M40 40 56 56', stroke: c.accent, width: 6)])),
          ),
        ]),
      );
      // The row is the name's own box (inline-block); the track fills it and
      // moves by its own width. The lens: left −26, top 50 % − 30.
      final row = Stack(clipBehavior: Clip.none, children: [
        Part('ls-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
        Positioned.fill(
          child: Part('ls-track',
              child: LayoutBuilder(
                builder: (_, box) => Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: -26, top: box.maxHeight / 2 - 30, child: Part('ls-lens', child: lens)),
                ]),
              )),
        ),
      ]);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          row,
          const SizedBox(height: 14),
          Part('ls-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _draw('ls-ring', 0, 300, Ease.out),
      _draw('ls-handle', 160, 180, Ease.out),
      // The glass glides from the name's left edge to its right (its own width),
      // then comes back to the middle.
      Tk('ls-track', const [
        Kf(t: Tf(xp: 0), off: 0, ease: Ease.inOut),
        Kf(t: Tf(xp: 1), off: .6, ease: Ease.inOut),
        Kf(t: Tf(xp: .5), off: 1),
      ], dur: 620, ease: Ease.linear, delay: 220),
      // One track: in with the draw, held through the glide, then it lifts to
      // rest above the name (the end frame keeps the glass).
      Tk('ls-lens', const [
        Kf(o: 0, t: Tf(x: 0, y: 0), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 0, y: 0), off: .14),
        Kf(o: 1, t: Tf(x: 0, y: 0), off: .72, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -6, y: -78), off: 1),
      ], dur: 960, ease: Ease.linear),
      // The name sharpens behind the glass: faint and blurred first, clear as it passes.
      Tk('ls-word', const [
        Kf(o: 0, blur: 8, off: 0, ease: Ease.out),
        Kf(o: .55, blur: 7, off: .3, ease: Ease.inOut),
        Kf(o: 1, blur: 0, off: 1),
      ], dur: 860, ease: Ease.linear),
      _fadeUp('ls-tag', 680, 300, 6),
    ],
  ),

  // 2 — Pin Ripple -------------------------------------------------------------
  SplashDef(
    id: 'job-pin-ripple',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Pin Ripple',
    line: 'A map pin drops gently onto a small dot, and one soft ring ripples out from where it lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nearwork', 'tagline': 'Roles close to home', 'mark': 'pin', 'bg': '#f1f7f5', 'ink': '#123029', 'accent': '#1f8a70', 'homeBg': '#f9fcfb', 'homeInk': '#123029'},
    build: (c) {
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 26,
            top: 108,
            width: 80,
            height: 26,
            child: Part('pr-ring',
                child: DecoratedBox(
                    decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.elliptical(40, 13)),
                  border: Border.all(color: c.accent, width: 2),
                ))),
          ),
          Positioned(
            left: 61,
            top: 116,
            child: Part('pr-dot', child: _box(10, 10, c.accent, BorderRadius.circular(5))),
          ),
          Positioned(left: 30, top: 52, child: Part('pr-pin', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pr', size: 50, gap: 26);
    },
    intro: (c) => [
      Tk('pr-dot', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out),
      Tk('pr-pin', const [Kf(o: 0, t: Tf(y: -64)), Kf(o: 1, t: Tf(y: 0))], dur: 440, ease: Ease.out, delay: 60),
      // One ring, once: grows from the dot and fades in a single track.
      Tk('pr-ring', const [
        Kf(o: 0, t: Tf(s: .15), off: 0, ease: Ease.out),
        Kf(o: .7, t: Tf(s: .55), off: .25, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.35), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 380),
      ..._nameIn('pr', 440),
    ],
  ),

  // 3 — Card Stack -------------------------------------------------------------
  SplashDef(
    id: 'job-card-stack',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Card Stack',
    line: 'Three blank result cards fan out like a small hand of listings, then gather and fold into the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rolefold', 'tagline': 'Openings, neatly sorted', 'mark': 'case', 'bg': '#f4f2fb', 'ink': '#1e1a3a', 'accent': '#5b4bd6', 'homeBg': '#fbfaff', 'homeInk': '#1e1a3a'},
    build: (c) {
      // 92 × 116 border-box, padding 16 14, a 1.5 px border; a column of
      // three bars, 9 px apart; transform-origin 50% 100%.
      Widget card(int i) => Positioned(
            left: 29,
            top: 6,
            child: Part(
              'cs-card-$i',
              origin: Alignment.bottomCenter,
              child: Builder(
                builder: (context) => Container(
                  width: 92,
                  height: 116,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                  decoration: BoxDecoration(
                    color: cmix(c.ink, .05, c.bg),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: cmix(c.ink, .16, transparent), width: cssBorderWidth(context, 1.5)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    _box(34, 7, c.accent.withValues(alpha: .75), BorderRadius.circular(4)),
                    const SizedBox(height: 9),
                    _box(60, 6, c.ink.withValues(alpha: .2), BorderRadius.circular(3)),
                    const SizedBox(height: 9),
                    _box(46, 6, c.ink.withValues(alpha: .2), BorderRadius.circular(3)),
                  ]),
                ),
              ),
            ),
          );
      final art = SizedBox(
        width: 150,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) card(i),
          Positioned(left: 27, top: 16, child: Part('cs-tile', child: _tile(c, 96, 26, 58))),
        ]),
      );
      return _col(c, art, pre: 'cs', size: 48, gap: 26);
    },
    intro: (c) {
      const fan = [-14.0, 0.0, 14.0];
      return [
        for (var i = 0; i < 3; i++)
          Tk('cs-card-$i', [
            const Kf(t: Tf(y: 8, rot: 0, s: 1), off: 0, ease: Ease.out),
            Kf(t: Tf(x: fan[i] * 1.9, rot: fan[i], s: 1), off: .45),
            Kf(t: Tf(x: fan[i] * 1.9, rot: fan[i], s: 1), off: .58, ease: Ease.inOut),
            const Kf(t: Tf(y: 10, rot: 0, s: .78), off: 1),
          ], dur: 780, ease: Ease.linear, delay: i * 30),
        for (var i = 0; i < 3; i++)
          Tk('cs-card-$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .2),
            Kf(o: 1, off: .74, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 780, ease: Ease.linear, delay: i * 30),
        Tk('cs-tile', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 560),
        ..._nameIn('cs', 580),
      ];
    },
  ),

  // 4 — Underline --------------------------------------------------------------
  SplashDef(
    id: 'job-underline',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Underline',
    line: 'The logo rises, the name fades in beneath it, and an accent underline draws from left to right under the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Vocara', 'tagline': 'Work worth underlining', 'mark': 'case', 'bg': '#fbf8f2', 'ink': '#20242c', 'accent': '#d26a2e', 'homeBg': '#fffdf9', 'homeInk': '#20242c'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('ul-mark', child: c.mark(size: 60, color: c.accent)),
        const SizedBox(height: 22),
        // The row is the name's own box; the line spans it 10 px under its
        // bottom (transform-origin 0 50%).
        Stack(clipBehavior: Clip.none, children: [
          Part('ul-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          Positioned(
            left: 0,
            right: 0,
            bottom: -10,
            height: 4,
            child: Part('ul-line',
                origin: Alignment.centerLeft,
                child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
          ),
        ]),
        const SizedBox(height: 24),
        Part('ul-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      _fadeUp('ul-mark', 0, 340, 10),
      _blurIn('ul-word', 140, 380),
      Tk('ul-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 400, ease: Ease.inOut, delay: 400),
      _fadeUp('ul-tag', 560, 300, 6),
    ],
  ),

  // 5 — Search Pill ------------------------------------------------------------
  SplashDef(
    id: 'job-search-pill',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Search Pill',
    line: 'A search bar opens, the app\'s name types into it letter by letter, then the bar folds into a round logo badge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Seekwell', 'tagline': 'Search the work you want', 'mark': 'case', 'bg': '#f2f5f9', 'ink': '#172033', 'accent': '#3459c9', 'homeBg': '#fafbfd', 'homeInk': '#172033'},
    build: (c) {
      final letters = [for (final r in c.a.brand.runes) r == 32 ? ' ' : String.fromCharCode(r)];
      final typed = SplashFonts.sans(size: 20, weight: FontWeight.w600, color: c.ink, height: 1);
      final art = SizedBox(
        width: 264,
        height: 56,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'sq-pillbg',
              child: Builder(
                builder: (context) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.ink, .06, c.bg),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: cmix(c.ink, .18, transparent), width: cssBorderWidth(context, 1.5)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 17,
            child: Part('sq-glass',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 24, 24), width: 22, height: 22, shapes: [
                  SvgShape.circle(10, 10, 7, stroke: c.accent, width: 2.6, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.path('M15.5 15.5 21 21', stroke: c.accent, width: 2.6, join: StrokeJoin.miter),
                ])),
          ),
          // left 54, right 20: 190 px, overflow hidden, letters from the left.
          Positioned(
            left: 54,
            right: 20,
            top: 0,
            height: 56,
            child: Part(
              'sq-typed',
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.centerLeft,
                  maxWidth: double.infinity,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < letters.length; i++) Part('sq-l$i', child: Text(letters[i], maxLines: 1, softWrap: false, style: typed)),
                  ]),
                ),
              ),
            ),
          ),
          Positioned(
            left: 104,
            top: 0,
            width: 56,
            height: 56,
            child: Part('sq-badge', child: Center(child: c.mark(size: 32, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'sq', size: 46, gap: 28);
    },
    intro: (c) {
      final n = c.a.brand.runes.length;
      final step = n > 1 ? (240 / (n - 1) < 34 ? 240 / (n - 1) : 34.0) : 0.0;
      // The bar opens from its middle, holds while the name types, then folds to a circle.
      const closed = ClipInset(Len(0), Len.pct(.44), Len(0), Len.pct(.44), radius: 28);
      const open = ClipInset(Len(0), Len.pct(0), Len(0), Len.pct(0), radius: 28);
      const folded = ClipInset(Len(0), Len(104), Len(0), Len(104), radius: 28);
      return [
        Tk('sq-pillbg', const [
          Kf(o: 0, clip: closed, off: 0, ease: Ease.out),
          Kf(o: 1, clip: open, off: .32),
          Kf(o: 1, clip: open, off: .64, ease: Ease.inOut),
          Kf(o: 1, clip: folded, off: 1),
        ], dur: 880, ease: Ease.linear),
        Tk('sq-glass', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .3),
          Kf(o: 1, off: .65, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 680, ease: Ease.linear, delay: 60),
        for (var i = 0; i < n; i++) Tk('sq-l$i', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 200 + i * step),
        Tk('sq-typed', const [Kf(o: 1), Kf(o: 0)], dur: 160, ease: Ease.exit, delay: 560),
        Tk('sq-badge', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 680),
        ..._nameIn('sq', 600),
      ];
    },
  ),

  // 6 — Panel Part -------------------------------------------------------------
  SplashDef(
    id: 'job-panel-part',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Panel Part',
    line: 'Two closed panels slide apart like a pair of doors and show the logo waiting between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Doorwork', 'tagline': 'Every opening, one place', 'mark': 'case', 'bg': '#122033', 'ink': '#eef3fa', 'accent': '#7fb2ff', 'homeBg': '#f6f8fb', 'homeInk': '#122033'},
    build: (c) {
      Widget panel(String cls, double x) => Positioned(
            left: x,
            top: 4,
            child: Part(cls, child: _box(62, 124, cmix(c.accent, .78, c.bg), BorderRadius.circular(14))),
          );
      final art = SizedBox(
        width: 160,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 40, top: 26, child: Part('pp-mark', child: c.mark(size: 80, color: c.ink))),
          panel('pp-l', 18),
          panel('pp-r', 80),
        ]),
      );
      return _col(c, art, pre: 'pp', size: 48, gap: 26);
    },
    intro: (c) {
      List<Kf> part(double dx) => [
            const Kf(t: Tf(x: 0), off: 0),
            const Kf(t: Tf(x: 0), off: .22, ease: Ease.inOut),
            Kf(t: Tf(x: dx), off: 1),
          ];
      const fade = [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .18),
        Kf(o: 1, off: .6, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ];
      return [
        Tk('pp-l', part(-66), dur: 760, ease: Ease.linear),
        Tk('pp-r', part(66), dur: 760, ease: Ease.linear),
        Tk('pp-l', fade, dur: 760, ease: Ease.linear),
        Tk('pp-r', fade, dur: 760, ease: Ease.linear),
        Tk('pp-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 220),
        ..._nameIn('pp', 520),
      ];
    },
  ),

  // 7 — Spotlight --------------------------------------------------------------
  SplashDef(
    id: 'job-spotlight',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Spotlight',
    line: 'A soft circle of light opens in the dark, and the logo and the blurred name come into focus inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brightrole', 'tagline': 'Find where you shine', 'mark': 'case', 'bg': '#111a2b', 'ink': '#f4f1ea', 'accent': '#e9c46a', 'homeBg': '#f8f7f3', 'homeInk': '#111a2b'},
    build: (c) {
      // A 380 px disc centred on the stage (left/top 50 %, margin −190),
      // border-radius 50 %; `radial-gradient(circle, …)` = farthest-corner.
      final disc = SizedBox(
        width: 380,
        height: 380,
        child: Part(
          'sl-disc',
          child: ClipOval(
            child: RadialGlow.circleAt(
              colors: [cmix(c.accent, .22, c.bg), cmix(c.accent, .12, c.bg), c.bg],
              stops: const [0, .42, .70],
            ),
          ),
        ),
      );
      return Stack(fit: StackFit.expand, children: [
        Center(child: OverflowBox(maxWidth: 380, maxHeight: 380, child: disc)),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sl-mark', child: c.mark(size: 52, color: c.accent)),
            const SizedBox(height: 20),
            Part('sl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
            const SizedBox(height: 12),
            Part('sl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      // circle(r%): % of the 380 px box (its diagonal / √2).
      Tk('sl-disc', const [
        Kf(o: 0, clip: ClipCircle(Len.pct(.08))),
        Kf(o: 1, clip: ClipCircle(Len.pct(.5))),
      ], dur: 720, ease: Ease.out),
      Tk('sl-mark', const [Kf(o: 0, blur: 6, t: Tf(s: .94)), Kf(o: 1, blur: 0, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 160),
      Tk('sl-word', const [Kf(o: 0, blur: 10), Kf(o: 1, blur: 0)], dur: 520, ease: Ease.out, delay: 300),
      _fadeUp('sl-tag', 620, 300, 6),
    ],
  ),

  // 8 — Path Dots --------------------------------------------------------------
  SplashDef(
    id: 'job-path-dots',
    cat: 'jobs',
    sub: 'jobsearch',
    name: 'Path Dots',
    line: 'Small dots step one by one along a gentle curving path, and the last one grows into the logo badge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stepway', 'tagline': 'One step to your next role', 'mark': 'case', 'bg': '#f3f7ee', 'ink': '#1d2b17', 'accent': '#4f8a2b', 'homeBg': '#fafcf7', 'homeInk': '#1d2b17'},
    build: (c) {
      // A cubic from the lower left to the top centre; the dots sit on it
      // (left / top = point − 6, toFixed(1), as the HTML writes them).
      const p = [(24.0, 132.0), (84.0, 136.0), (120.0, 110.0), (120.0, 46.0)];
      (double, double) at(double t) {
        final u = 1 - t, k = [u * u * u, 3 * u * u * t, 3 * u * t * t, t * t * t];
        var x = 0.0, y = 0.0;
        for (var i = 0; i < 4; i++) {
          x += k[i] * p[i].$1;
          y += k[i] * p[i].$2;
        }
        return (x, y);
      }

      final path = Path()
        ..moveTo(p[0].$1, p[0].$2)
        ..cubicTo(p[1].$1, p[1].$2, p[2].$1, p[2].$2, p[3].$1, p[3].$2);
      const ts = [0.0, .26, .5, .72];
      final art = SizedBox(
        width: 240,
        height: 144,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('pd-path',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 144), draw: v.draw, shapes: [
                      SvgShape.fromPath(path, stroke: c.ink.withValues(alpha: .18), width: 2.5),
                    ])),
          ),
          for (var i = 0; i < ts.length; i++)
            Positioned(
              left: toFixed(at(ts[i]).$1 - 6),
              top: toFixed(at(ts[i]).$2 - 6),
              child: Part('pd-dot$i', child: _box(12, 12, c.accent, BorderRadius.circular(6))),
            ),
          Positioned(
            left: 86,
            top: 12,
            child: Part('pd-badge', child: SizedBox(width: 68, height: 68, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
          ),
          Positioned(left: 99, top: 25, child: Part('pd-mark', child: c.mark(size: 42, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'pd', size: 48, gap: 22);
    },
    intro: (c) => [
      _draw('pd-path', 0, 520, Ease.inOut),
      // Each dot: in, then rests a little lighter (one track per dot).
      for (var i = 0; i < 4; i++)
        Tk('pd-dot$i', const [
          Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .4, ease: Ease.out),
          Kf(o: .45, t: Tf(s: 1), off: 1),
        ], dur: 460, ease: Ease.linear, delay: 40 + i * 110),
      // The last dot arrives dot-sized, then grows into the badge.
      Tk('pd-badge', const [
        Kf(o: 0, t: Tf(s: .18), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .18), off: .2, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 500, ease: Ease.linear, delay: 470),
      Tk('pd-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 700),
      ..._nameIn('pd', 600),
    ],
  ),

  // ===================== FREELANCE ============================================

  // 9 — Two Halves -------------------------------------------------------------
  SplashDef(
    id: 'job-two-halves',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Two Halves',
    line: 'Two half rings, one in each colour, turn in from above and below and close into one ring around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pairwork', 'tagline': 'Your skills, their project', 'mark': 'case', 'bg': '#1a1626', 'ink': '#f5f0ff', 'accent': '#c4a1ff', 'homeBg': '#f8f6fc', 'homeInk': '#1a1626'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 112, 112);
      Widget half(String cls, String d, Color stroke) => Positioned(
            left: 0,
            top: 0,
            child: Part(cls, child: SvgPaint(viewBox: vb, width: 112, height: 112, shapes: [SvgShape.path(d, stroke: stroke, width: 10)])),
          );
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          half('th-l', 'M56 8A48 48 0 0 0 56 104', c.accent),
          half('th-r', 'M56 8A48 48 0 0 1 56 104', cmix(c.ink, .70, c.bg)),
          Positioned(left: 28, top: 28, child: Part('th-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'th', size: 48, gap: 28);
    },
    intro: (c) => [
      // Each half turns a quarter as it comes in: the lower bowl rises into the
      // left half, the upper dome drops into the right half.
      Tk('th-l', const [Kf(o: 0, t: Tf(y: 40, rot: -90)), Kf(o: 1, t: Tf(y: 0, rot: 0))], dur: 600, ease: Ease.out),
      Tk('th-r', const [Kf(o: 0, t: Tf(y: -40, rot: -90)), Kf(o: 1, t: Tf(y: 0, rot: 0))], dur: 600, ease: Ease.out, delay: 70),
      Tk('th-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 420),
      ..._nameIn('th', 520),
    ],
  ),

  // 10 — Tile Grid -------------------------------------------------------------
  SplashDef(
    id: 'job-tile-grid',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Tile Grid',
    line: 'The logo sits in the middle square of a three-by-three grid, and the eight soft tiles around it slide out from the centre one by one, clockwise.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tessework', 'tagline': 'Small jobs, well made', 'mark': 'case', 'bg': '#f6f2ea', 'ink': '#251d14', 'accent': '#b4501f', 'homeBg': '#fcfaf6', 'homeInk': '#251d14'},
    build: (c) {
      // 34 px cells, 8 px apart; the corners a deeper tint than the edges. The
      // centre square comes last so the tiles slide out from under it.
      Widget cell(int i) => Positioned(
            left: (i % 3) * 42.0,
            top: (i ~/ 3) * 42.0,
            child: Part(
              'tg-cell-$i',
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == 4 ? c.accent : cmix(c.accent, i.isOdd ? .22 : .40, c.bg),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: i == 4 ? c.mark(size: 22, color: c.bg) : null,
              ),
            ),
          );
      final art = SizedBox(
        width: 118,
        height: 118,
        child: Stack(clipBehavior: Clip.none, children: [for (final i in const [0, 1, 2, 3, 5, 6, 7, 8, 4]) cell(i)]),
      );
      return _col(c, art, pre: 'tg', size: 48, gap: 28);
    },
    intro: (c) {
      const ring = [0, 1, 2, 5, 8, 7, 6, 3]; // clockwise from the top left
      return [
        Tk('tg-cell-4', const [Kf(o: 0, t: Tf(s: .7)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
        // Each tile starts on the centre square, small, and slides out to its place.
        for (var j = 0; j < ring.length; j++)
          Tk('tg-cell-${ring[j]}', [
            Kf(o: 0, t: Tf(x: (1 - ring[j] % 3) * 42.0, y: (1 - ring[j] ~/ 3) * 42.0, s: .6)),
            const Kf(o: 1, t: Tf(x: 0, y: 0, s: 1)),
          ], dur: 360, ease: Ease.out, delay: 120 + j * 45),
        ..._nameIn('tg', 560),
      ];
    },
  ),
];
