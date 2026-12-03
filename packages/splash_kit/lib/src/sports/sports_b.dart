// Sports splashes B (variants/spt-b.js) — fantasy sports (5), club & team (5).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Fantasy is confident and energetic but never looks like betting (no odds,
// chips, coins or cash); clubs are calm and friendly. No real crests, kits or
// scores: the only value shown is the app's own (`sale`, `categories`). No
// flashing, no speed streaks, overshoot ≤ 1.08, no loops.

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

// ---- Local helpers (the spt-b.js helpers) -------------------------------------

/// spt-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// spt-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// spt-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]), the tagline (margin-top 12) — centred on screen (`.sp-col` gap 0).
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(Color color, [BorderRadius radius = BorderRadius.zero]) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius));

/// `transform-origin: x y` (px) of a [w] × [h] box.
Alignment _at(double x, double y, double w, double h) => Alignment(x / w * 2 - 1, y / h * 2 - 1);

// Tile Shuffle's 2 × 2 board.
const double _ts = 56;
const _tsQ = [(0, 0), (1, 0), (0, 1), (1, 1)];
const _tsFrom = [1, 3, 0, 2]; // each tile starts in another tile's place
const _tsR = [
  [22.0, 0.0, 0.0, 0.0],
  [0.0, 22.0, 0.0, 0.0],
  [0.0, 0.0, 0.0, 22.0],
  [0.0, 0.0, 22.0, 0.0],
]; // tl tr br bl (CSS `0 0 0 22px` = bottom-left, `0 0 22px 0` = bottom-right)

final List<SplashDef> sportsB = [
  // ===================== FANTASY ==============================================

  // 1 — Podium -----------------------------------------------------------------
  SplashDef(
    id: 'spt-podium',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Podium',
    line: 'Three podium steps rise side by side, the middle one tallest, and the logo rises up onto the top step.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rostrum', 'tagline': 'Your league, ranked weekly', 'mark': 'star', 'bg': '#151234', 'ink': '#ffffff', 'accent': '#7ee0c3', 'homeBg': '#f6f5fb', 'homeInk': '#151234'},
    build: (c) {
      const steps = [(0.0, 58.0, 24), (72.0, 90.0, 100), (144.0, 40.0, 24)];
      const r = BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9), bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3));
      final art = SizedBox(
        width: 204,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          // The logo sits before the steps, so it climbs out from behind them.
          Positioned(left: 70, top: 14, child: Part('pd-mark', child: c.mark(size: 64, color: c.ink))),
          for (var i = 0; i < steps.length; i++)
            Positioned(
              left: steps[i].$1,
              bottom: 0,
              width: 60,
              height: steps[i].$2,
              child: Part('pd-step$i', child: _box(steps[i].$3 == 100 ? c.accent : cmix(c.ink, steps[i].$3 / 100, transparent), r)),
            ),
        ]),
      );
      return _col(c, art, pre: 'pd', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      const order = [0, 140, 70]; // left, centre (tallest, last), right
      return [
        for (var i = 0; i < 3; i++) ...[
          Tk('pd-step$i', const [
            Kf(clip: ClipInset(Len.pct(1), Len(0), Len(0), Len(0), radii: [9, 9, 3, 3])),
            Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radii: [9, 9, 3, 3])),
          ], dur: 380, ease: Ease.out, delay: order[i]),
          Tk('pd-step$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: order[i]),
        ],
        // The logo climbs out from behind the top step and settles on it.
        Tk('pd-mark', const [
          Kf(o: 0, t: Tf(y: 64), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: -5), off: .7, ease: Ease.inOut),
          Kf(o: 1, t: Tf(y: 0), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 300),
        ..._nameIn('pd', 520),
      ];
    },
  ),

  // 2 — Tile Shuffle -----------------------------------------------------------
  SplashDef(
    id: 'spt-tile-shuffle',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Tile Shuffle',
    line: 'Four tiles of the logo appear out of order, slide round into their places and snap together.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Benchmix', 'tagline': 'Shuffle your fantasy squad', 'mark': 'bolt', 'bg': '#0f1d33', 'ink': '#ffffff', 'accent': '#ff8a4c', 'homeBg': '#f5f7fb', 'homeInk': '#0f1d33'},
    build: (c) {
      final art = Part(
        'ts-board',
        child: SizedBox(
          width: _ts * 2,
          height: _ts * 2,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 4; i++)
              Positioned(
                left: _tsQ[i].$1 * _ts,
                top: _tsQ[i].$2 * _ts,
                width: _ts,
                height: _ts,
                child: Part(
                  'ts-tile$i',
                  // overflow: hidden — the tile shows its quarter of the board.
                  child: ClipRect(
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: -_tsQ[i].$1 * _ts,
                        top: -_tsQ[i].$2 * _ts,
                        width: _ts * 2,
                        height: _ts * 2,
                        child: ColoredBox(color: c.accent, child: Center(child: c.mark(size: 70, color: c.bg))),
                      ),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ts', font: 'grotesk', size: 46, gap: 36);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) ...() {
        final (qx, qy) = _tsQ[i];
        final (sx, sy) = _tsQ[_tsFrom[i]];
        // Start spread apart (a 12 px gap), in the wrong place.
        final dx = sx * (_ts + 12) - 6 - qx * _ts, dy = sy * (_ts + 12) - 6 - qy * _ts;
        return [
          Tk('ts-tile$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: i * 45),
          Tk('ts-tile$i', [
            Kf(t: Tf(x: dx, y: dy, s: .88), off: 0, ease: Ease.out),
            Kf(t: Tf(x: dx, y: dy, s: 1), off: .3, ease: Ease.inOut),
            const Kf(t: Tf(x: 0, y: 0, s: 1), off: 1),
          ], dur: 640, ease: Ease.linear, delay: i * 45),
          Tk('ts-tile$i', [
            const Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 10)),
            Kf(clip: ClipInset(const Len(0), const Len(0), const Len(0), const Len(0), radii: _tsR[i])),
          ], dur: 240, ease: Ease.out, delay: 470 + i * 45),
        ];
      }(),
      // The snap: the joined board gives one small settle.
      Tk('ts-board', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(s: 1.04), off: .4, ease: Ease.inOut),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 300, ease: Ease.linear, delay: 640),
      ..._nameIn('ts', 560),
    ],
  ),

  // 3 — Bracket ----------------------------------------------------------------
  SplashDef(
    id: 'spt-bracket',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Bracket',
    line: 'A four-entry tournament bracket draws round by round, and its final line ends at the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bracketeer', 'tagline': 'Brackets for every league', 'mark': 'trophy', 'bg': '#101828', 'ink': '#f4f6fb', 'accent': '#5ad1ff', 'homeBg': '#f5f7fb', 'homeInk': '#101828'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 212, 150);
      SvgShape ln(String d, bool hot) => SvgShape.path(d, stroke: hot ? c.accent : c.ink, opacity: hot ? 1 : .34, width: 3.5);
      // One drawn group per round (every path of a round draws at once).
      Widget round(String part, List<SvgShape> shapes) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(shapes: shapes, viewBox: vb, width: 212, height: 150, draw: v.draw)));
      const ys = [15.0, 55.0, 95.0, 135.0];
      final art = SizedBox(
        width: 212,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // An SVG element's transform-origin is the viewBox origin (0 0):
          // the dots scale in from the top-left of the drawing.
          for (var i = 0; i < 4; i++)
            Positioned.fill(
              child: Part(
                'bk-dot$i',
                origin: Alignment.topLeft,
                child: SvgPaint(viewBox: vb, width: 212, height: 150, shapes: [SvgShape.circle(5, ys[i], 5, fill: i > 0 ? c.ink : c.accent, opacity: i > 0 ? .45 : 1)]),
              ),
            ),
          round('bk-r1', [ln('M14 55H54V35', false), ln('M14 95H54V115', false), ln('M14 135H54V115', false), ln('M14 15H54V35', true)]),
          round('bk-r2', [ln('M54 115H104V75', false), ln('M54 35H104V75', true)]),
          round('bk-r3', [ln('M104 75H138', true)]),
          Positioned(left: 146, top: 43, child: Part('bk-mark', child: c.mark(size: 64, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bk', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('bk-dot$i', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: i * 30),
      _draw('bk-r1', 80, 280, Ease.out),
      _draw('bk-r2', 330, 240, Ease.inOut),
      _draw('bk-r3', 540, 170, Ease.out),
      Tk('bk-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 600),
      ..._nameIn('bk', 580),
    ],
  ),

  // 4 — Lineup Dots ------------------------------------------------------------
  SplashDef(
    id: 'spt-lineup-dots',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Lineup Dots',
    line: 'Three dim, soft position dots sit on a line; the middle one comes into focus and grows into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Formline', 'tagline': 'Set your lineup, your way', 'mark': 'spark', 'bg': '#0d2a24', 'ink': '#effaf5', 'accent': '#c6f36b', 'homeBg': '#f4faf7', 'homeInk': '#0d2a24'},
    build: (c) {
      Widget dot(String part, double x) => Positioned(
            left: x - 11,
            top: 37,
            width: 22,
            height: 22,
            child: Part(part, child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle))),
          );
      final art = SizedBox(
        width: 240,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 47, width: 240, height: 2, child: Part('ld-line', child: _box(cmix(c.ink, .16, transparent), BorderRadius.circular(1)))),
          dot('ld-side0', 30),
          dot('ld-mid', 120),
          dot('ld-side1', 210),
          Positioned(
            left: 76,
            top: 4,
            width: 88,
            height: 88,
            child: Part(
              'ld-disc',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: Part('ld-mark', child: c.mark(size: 50, color: c.bg))),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ld', size: 48, gap: 32);
    },
    intro: (c) => [
      Tk('ld-line', const [Kf(clip: ClipInset(Len(0), Len.pct(.5), Len(0), Len.pct(.5))), Kf(clip: ClipInset(Len(0), Len.pct(0), Len(0), Len.pct(0)))], dur: 420, ease: Ease.out),
      // The side dots stay dim and a touch soft: bench positions.
      for (var i = 0; i < 2; i++)
        Tk('ld-side$i', const [Kf(o: 0, t: Tf(s: .7), blur: 6), Kf(o: .32, t: Tf(s: 1), blur: 1.5)], dur: 360, ease: Ease.out, delay: 40 + i * 70),
      // The middle dot sharpens, then grows away into the disc.
      Tk('ld-mid', const [
        Kf(o: 0, t: Tf(s: .7), blur: 6, off: 0, ease: Ease.out),
        Kf(o: .32, t: Tf(s: 1), blur: 1.5, off: .4, ease: Ease.out),
        Kf(o: .9, t: Tf(s: 1.3), blur: 0, off: .62, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 3.4), blur: 0, off: 1),
      ], dur: 640, ease: Ease.linear, delay: 70),
      Tk('ld-disc', const [Kf(o: 0, t: Tf(s: .6), blur: 6), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 400, ease: Ease.out, delay: 400),
      Tk('ld-mark', const [Kf(o: 0, t: Tf(s: .8, rot: -24)), Kf(o: 1, t: Tf(s: 1, rot: 0))], dur: 340, ease: Ease.out, delay: 500),
      ..._nameIn('ld', 560),
    ],
  ),

  // 5 — Trophy Draw ------------------------------------------------------------
  SplashDef(
    id: 'spt-trophy-draw',
    cat: 'sports',
    sub: 'fantasy',
    name: 'Trophy Draw',
    line: 'The trophy logo strokes on piece by piece — cup, handles, stand — over a soft glow, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Cupwell', 'tagline': 'Fantasy leagues with friends', 'mark': 'trophy', 'bg': '#22143d', 'ink': '#fff8ea', 'accent': '#f7b84b', 'homeBg': '#fbf8f2', 'homeInk': '#22143d'},
    build: (c) {
      // Always the trophy (`{ ...c.a, mark: 'trophy' }`), whatever the app's
      // mark: its three paths — cup, handles, stand — each its own part
      // (`tw-p0` … `tw-p2`).
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: -6px 0 10px.
          Positioned(
            left: 0,
            right: 0,
            top: -6,
            bottom: 10,
            child: Part('tw-glow', child: RadialGlow(colors: [cmix(c.accent, .24, transparent), transparent], premul: true)),
          ),
          Positioned(
            left: 11,
            top: 9,
            width: 128,
            height: 128,
            child: c.markPieces('tw-p', size: 128, color: c.accent, kind: 'trophy'),
          ),
        ]),
      );
      return _col(c, art, pre: 'tw', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('tw-p0', 0, 420, Ease.inOut),
      _draw('tw-p1', 220, 320, Ease.out),
      _draw('tw-p2', 380, 320, Ease.out),
      Tk('tw-glow', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 160),
      ..._nameIn('tw', 560),
    ],
  ),

  // ===================== CLUB & TEAM ==========================================

  // 6 — Squash Pop -------------------------------------------------------------
  SplashDef(
    id: 'spt-squash-pop',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Squash Pop',
    line: 'The logo tile pops up from its base, stretched tall, hops once and lands with one gentle squash over a soft shadow.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Teamsheet', 'tagline': 'Your club in one place', 'mark': 'monogram', 'bg': '#fff6ec', 'ink': '#2a1a0f', 'accent': '#e0662f', 'homeBg': '#fffaf4', 'homeInk': '#2a1a0f'},
    build: (c) {
      final art = SizedBox(
        width: 112,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 14,
            top: 110,
            width: 84,
            height: 12,
            child: Part('sq-shadow', child: RadialGlow(colors: [cmix(c.ink, .22, transparent), transparent], premul: true)),
          ),
          Positioned(
            left: 4,
            top: 0,
            width: 104,
            height: 104,
            child: Part(
              'sq-tile',
              origin: Alignment.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30)),
                child: Center(child: c.mark(size: 60, color: const Color(0xFFFFFFFF))),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'sq', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      // Up from its base, stretched tall, a small hop, then one squash as it
      // lands on the shadow (origin: the tile's base).
      Tk('sq-tile', const [
        Kf(o: 0, t: Tf(y: 36, sx: .94, sy: 1.08), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -6, sx: .97, sy: 1.04), off: .45, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0, sx: 1.07, sy: .92), off: .7, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0, sx: 1, sy: 1), off: 1),
      ], dur: 760, ease: Ease.linear),
      Tk('sq-shadow', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: 1, t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 260),
      ..._nameIn('sq', 560),
    ],
  ),

  // 7 — Roster Chips -----------------------------------------------------------
  SplashDef(
    id: 'spt-roster-chips',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Roster Chips',
    line: 'Four short chips — the club app’s sections — slide in from both sides and stack into a roster under the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'categories'],
    args: const {
      'brand': 'Rosterly',
      'tagline': 'Squads, sessions and fees',
      'mark': 'star',
      'bg': '#eef4f2',
      'ink': '#13302a',
      'accent': '#1f7a62',
      'categories': ['Fixtures', 'Squad', 'Training', 'Fees'],
      'homeBg': '#f7faf9',
      'homeInk': '#13302a',
    },
    build: (c) {
      final words = c.a.ownCategories.take(4).toList();
      Widget chip(int i) => Part(
            'rc-chip$i',
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(999),
                boxShadow: [cssShadow(0, 1, 2, cmix(c.ink, .12, transparent))],
              ),
              child: Line(words[i], SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1.25)),
            ),
          );
      // grid-template-columns: auto auto, gap 8: even chips end-aligned in
      // the first column, odd ones start-aligned in the second.
      Widget column(int from, CrossAxisAlignment align) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: align, children: [
            for (var i = from; i < words.length; i += 2) ...[if (i > from) const SizedBox(height: 8), chip(i)],
          ]);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part(
          'rc-mark',
          child: SizedBox(
            width: 84,
            height: 84,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
              child: Center(child: c.mark(size: 50, color: const Color(0xFFFFFFFF))),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          column(0, CrossAxisAlignment.end),
          if (words.length > 1) ...[const SizedBox(width: 8), column(1, CrossAxisAlignment.start)],
        ]),
      ]);
      return _col(c, art, pre: 'rc', font: 'sans', size: 44, gap: 28);
    },
    intro: (c) => [
      Tk('rc-mark', const [Kf(o: 0, t: Tf(s: .9, y2: 6)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 0),
      for (var i = 0; i < c.a.ownCategories.take(4).length; i++)
        Tk('rc-chip$i', [Kf(o: 0, t: Tf(x: i.isOdd ? 36 : -36)), const Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 140 + i * 70),
      ..._nameIn('rc', 540),
    ],
  ),

  // 8 — Fixture Page -----------------------------------------------------------
  SplashDef(
    id: 'spt-fixture-page',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Fixture Page',
    line: 'A desk calendar appears and its blank page flips up over the top, showing the logo and the next fixture.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Kickboard', 'tagline': 'Every fixture, on the calendar', 'mark': 'monogram', 'bg': '#f3f5fb', 'ink': '#151c33', 'accent': '#3b5bdb', 'sale': 'Sat · 10:30', 'homeBg': '#fafbfe', 'homeInk': '#151c33'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      Widget ring({double? left, double? right}) =>
          Positioned(left: left, right: right, top: -6, width: 10, height: 16, child: _box(c.ink, BorderRadius.circular(5)));
      const bottom = BorderRadius.vertical(bottom: Radius.circular(14));
      final leaf = Part.builder(
        'fp-leaf',
        origin: Alignment.topCenter,
        builder: (_, v) => Backface(
          t: v.t,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: white, borderRadius: bottom),
            child: Stack(children: [
              for (final y in const [34.0, 56.0, 78.0, 100.0])
                Positioned(left: 22, right: 22, top: y, height: 3, child: _box(cmix(c.ink, .09, transparent), BorderRadius.circular(2))),
            ]),
          ),
        ),
      );
      // width: max-content; min-width: 156 — the body's content plus its
      // 18 px side padding sets the card's width.
      final art = Part(
        'fp-card',
        child: DropShadow(
          y: 8,
          blur: 14,
          color: cmix(c.ink, .14, transparent),
          child: IntrinsicWidth(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 156),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  height: 26,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: _box(c.accent, const BorderRadius.vertical(top: Radius.circular(14)))),
                    ring(left: 38),
                    ring(right: 38),
                  ]),
                ),
                SizedBox(
                  height: 128,
                  child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
                    Positioned.fill(child: _box(white, bottom)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Part('fp-mark', child: c.mark(size: 54, color: c.accent)),
                        const SizedBox(height: 8),
                        Part('fp-when', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1.2))),
                      ]),
                    ),
                    Positioned.fill(child: leaf),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'fp', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('fp-card', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      // The blank page flips up over the binding and is gone.
      Tk('fp-leaf', const [
        Kf(t: Tf(persp: 520, rotX: 0), o: 1, off: 0, ease: Ease.inOut),
        Kf(t: Tf(persp: 520, rotX: -180), o: 0, off: 1),
      ], dur: 480, ease: Ease.linear, delay: 280),
      Tk('fp-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 500),
      _fadeUp('fp-when', 560, 280, 4),
      ..._nameIn('fp', 580),
    ],
  ),

  // 9 — Notice Pin -------------------------------------------------------------
  SplashDef(
    id: 'spt-notice-pin',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Notice Pin',
    line: 'A notice card with the logo drops onto the board, swings a little past and settles, and a pin pops in on top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clubnote', 'tagline': 'Club news on one board', 'mark': 'paper', 'bg': '#ece3d4', 'ink': '#2b2118', 'accent': '#2f6fd6', 'homeBg': '#faf7f1', 'homeInk': '#2b2118'},
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 13,
            top: 16,
            width: 124,
            height: 124,
            child: Part(
              'np-card',
              origin: _at(62, 8, 124, 124), // transform-origin: 50% 8px
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [cssShadow(0, 8, 16, cmix(c.ink, .16, transparent))],
                ),
                child: Center(child: c.mark(size: 64, color: c.ink)),
              ),
            ),
          ),
          Positioned(
            left: 66,
            top: 9,
            width: 18,
            height: 18,
            child: Part(
              'np-pin',
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [cssShadow(0, 2, 3, cmix(c.ink, .30, transparent))]),
                // radial-gradient(circle at 35% 35%, …) — farthest-corner.
                child: ClipOval(
                  child: RadialGlow.circleAt(colors: [cmix(c.accent, .55, const Color(0xFFFFFFFF)), c.accent], stops: const [0, .6], at: const Offset(.35, .35)),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'np', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk('np-card', const [
        Kf(o: 0, t: Tf(y: -60, rot: -9), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 5, rot: -1), off: .6, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0, rot: -3), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 0),
      Tk('np-pin', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.06), off: .6, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 320, ease: Ease.linear, delay: 460),
      ..._nameIn('np', 540),
    ],
  ),

  // 10 — Touchline -------------------------------------------------------------
  SplashDef(
    id: 'spt-touchline',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Touchline',
    line: 'A dashed touchline draws across the screen, and the logo drops down to sit on it at the centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Touchway', 'tagline': 'Team news from the sideline', 'mark': 'check', 'bg': '#123d2b', 'ink': '#f2fbf5', 'accent': '#9be37a', 'homeBg': '#f4faf6', 'homeInk': '#123d2b'},
    build: (c) {
      final art = SizedBox(
        width: 358,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 98,
            width: 358,
            height: 4,
            child: Part(
              'tl-line',
              // No stroke-linecap: SVG's butt ends.
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 358, 4), width: 358, height: 4, shapes: [
                SvgShape.path('M0 2H358', stroke: c.ink, opacity: .7, width: 4, dash: const [14, 10], cap: StrokeCap.butt),
              ]),
            ),
          ),
          Positioned(
            left: 137,
            top: 8,
            width: 84,
            height: 84,
            child: Part(
              'tl-mark',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: c.mark(size: 48, color: c.bg)),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'tl', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('tl-line', const [Kf(clip: ClipInset(Len(-2), Len.pct(1), Len(-2), Len(0))), Kf(clip: ClipInset(Len(-2), Len.pct(0), Len(-2), Len(0)))], dur: 560, ease: Ease.inOut),
      Tk('tl-mark', const [
        Kf(o: 0, t: Tf(y: -26), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 2), off: .7, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 0), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 340),
      ..._nameIn('tl', 560),
    ],
  ),
];
