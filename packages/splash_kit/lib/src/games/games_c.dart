// Games splashes C (variants/gam-c.js) — trivia, arcade and board. Frame 0
// is background only, intro ≤ 1000 ms, one idea each, the name lands last
// and holds still. Arcade is juicy (squash and stretch, overshoot, at most
// one short decaying shake); board is calm. Fixed patterns only.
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

// ---- Local helpers (the gam-c.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// gam-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// gam-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// gam-c.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// gam-c.js `FALL` (a fall that speeds up but never ends at full speed) and
/// `RISE` — this file's own curves (not [Ease.fall]).
const Curve _fall = Cubic(.4, 0, .75, .45);
const Curve _rise = Cubic(.25, .55, .6, 1);

/// gam-c.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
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

/// gam-c.js `nameIn`: the name blurs in, the tagline rises 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// gam-c.js `star`: a five-point star in a 24 viewBox (fill + a 1.5 round-
/// joined stroke of the same colour).
Widget _star(double s, Color fill) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 24, 24), width: s, height: s, shapes: [
      SvgShape.path('M12 1.5l3.1 6.6 7.2.9-5.3 5 1.4 7.1L12 17.6l-6.4 3.5 1.4-7.1-5.3-5 7.2-.9z', fill: fill, stroke: fill, width: 1.5, cap: StrokeCap.butt),
    ]);

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// gam-c.js `board`: a faint board of [cols] × [rows] squares of [sq] px
/// around the art box, the target square at ([tc], [tr]); each square is
/// part `<cls>-sq<i>` (row-major), the board `<cls>-board`.
Widget _board(SplashCtx c, String cls, int cols, int rows, int tc, int tr, double sq) => Positioned(
      left: -tc * sq,
      top: -tr * sq,
      width: cols * sq,
      height: rows * sq,
      child: Part('$cls-board',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(children: [
              for (var r = 0; r < rows; r++)
                for (var q = 0; q < cols; q++)
                  Positioned(
                    left: q * sq,
                    top: r * sq,
                    width: sq,
                    height: sq,
                    child: Part('$cls-sq${r * cols + q}', child: ColoredBox(color: cmix(c.ink, (r + q).isEven ? .15 : .06, transparent))),
                  ),
            ]),
          )),
    );

/// The squares settle in on a diagonal: `data-k` = row + column.
List<Tk> _boardIn(String cls, int cols, int rows, double step) => [
      for (var r = 0; r < rows; r++)
        for (var q = 0; q < cols; q++) Tk('$cls-sq${r * cols + q}', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: (r + q) * step),
    ];

// ---- Shapes -------------------------------------------------------------------

const _bulbD = 'M60 10C38 10 20 27 20 49c0 13 6 23 15 31 6 5 9 11 9 18h32c0-7 3-13 9-18 9-8 15-18 15-31 0-22-18-39-40-39z';
const _filD = 'M50 98V80l5-9 5 9 5-9 5 9v18';
const _knightD = 'M16 46c0-9 3-14 9-19-3 1-7 2-10 4l-3-4c0-6 5-12 11-16l1-5 4 4c8 1 14 8 14 20v16z';

/// Star burst peaks `[x, y, size]` (every star stays above the name).
const _burst = [(-124.0, -30.0, 16.0), (-98.0, -92.0, 20.0), (-46.0, -132.0, 14.0), (6.0, -150.0, 22.0), (56.0, -126.0, 16.0), (104.0, -88.0, 20.0), (128.0, -26.0, 14.0), (-14.0, -104.0, 12.0)];

/// Pixel build: the 6 × 6 grid of 14 px less its four corners (row-major).
final List<(int, int)> _pixels = [
  for (var r = 0; r < 6; r++)
    for (var q = 0; q < 6; q++)
      if (!((r == 0 || r == 5) && (q == 0 || q == 5))) (r, q),
];

final List<SplashDef> gamesC = [
  // ===================== TRIVIA ===============================================

  // 1 — Lightbulb --------------------------------------------------------------
  SplashDef(
    id: 'gam-lightbulb',
    cat: 'games',
    sub: 'trivia',
    name: 'Lightbulb',
    line: 'A bulb outline draws itself, its filament warms from dim to bright, and its soft light brings up the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Brightwit', 'tagline': 'Trivia that lights you up', 'mark': 'spark', 'bg': '#24165c', 'ink': '#ffffff', 'accent': '#ffd23f', 'homeBg': '#f6f3ff', 'homeInk': '#24165c'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 140);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 120,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -40,
            top: -44,
            width: 200,
            height: 172,
            child: Part('lb-glow', child: RadialGlow(colors: [cmix(c.accent, .34, transparent), transparent], premul: true)),
          ),
          Positioned.fill(child: Part('lb-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_bulbD, fill: c.accent, opacity: .2)]))),
          // No stroke-linecap on the outline: SVG's butt (its dash ends).
          drawn('lb-bulb', SvgShape.path(_bulbD, stroke: c.ink, width: 5, cap: StrokeCap.butt)),
          drawn('lb-base', SvgShape.path('M46 110h28M49 120h22M55 130h10', stroke: c.ink, width: 5, join: StrokeJoin.miter)),
          drawn('lb-dim', SvgShape.path(_filD, stroke: c.ink, width: 4, opacity: .45)),
          Positioned.fill(
              child: Part('lb-warm',
                  child: DropShadow(blur: 6, color: c.accent, child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_filD, stroke: c.accent, width: 4.5)])))),
        ]),
      );
      return _col(c, art, pre: 'lb', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('lb-bulb', 0, 440, Ease.inOut),
      _draw('lb-base', 200, 260, Ease.out),
      _draw('lb-dim', 260, 260, Ease.out),
      // The filament warms: the bright copy fades over the dim one.
      Tk('lb-warm', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 460),
      Tk('lb-fill', const [Kf(o: 0), Kf(o: 1)], dur: 360, ease: Ease.out, delay: 500),
      Tk('lb-glow', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: 500),
      ..._nameIn('lb', 560),
    ],
  ),

  // ===================== ARCADE ===============================================

  // 2 — Runner dash ------------------------------------------------------------
  SplashDef(
    id: 'gam-runner-dash',
    cat: 'games',
    sub: 'arcade',
    name: 'Runner Dash',
    line: 'A speed streak shoots across the screen and leaves the logo behind, which settles out of a short motion blur.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dashline', 'tagline': 'Run further every day', 'mark': 'bolt', 'bg': '#1b1446', 'ink': '#ffffff', 'accent': '#ff5c93', 'homeBg': '#f7f5ff', 'homeInk': '#1b1446'},
    build: (c) {
      const trails = [(24.0, 22.0, 40.0), (44.0, 44.0, 62.0), (30.0, 66.0, 44.0)];
      // linear-gradient(90deg, transparent, accent 70%, mix): mixed
      // premultiplied, as CSS (the fade keeps the accent's hue).
      final (cs, st) = premulStops([transparent, c.accent, cmix(c.accent, .4, _white)], const [0, .7, 1]);
      final art = SizedBox(
        width: 220,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 20,
            top: 42,
            width: 180,
            height: 9,
            child: Part('rd-streak',
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), gradient: cssLinear(90, const Size(180, 9), cs, st)))),
          ),
          for (var i = 0; i < trails.length; i++)
            Positioned(
              left: trails[i].$1 - 8,
              top: trails[i].$2,
              width: trails[i].$3,
              height: 5,
              child: Part('rd-trail$i', child: _box(trails[i].$3, 5, c.accent, BorderRadius.circular(3))),
            ),
          Positioned(left: 68, top: 4, child: Part('rd-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rd', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) {
      const ops = [.55, .8, .45];
      return [
        // A constant-speed pass from off the left edge to off the right.
        Tk('rd-streak', const [
          Kf(o: 0, t: Tf(x: -330, sx: .6), off: 0),
          Kf(o: 1, t: Tf(x: -200, sx: 1), off: .25),
          Kf(o: 1, t: Tf(x: 180, sx: 1.1), off: .85),
          Kf(o: 0, t: Tf(x: 320, sx: .8), off: 1),
        ], dur: 420, ease: Ease.linear),
        // Speed trails left behind, then they slip back and fade.
        for (var i = 0; i < 3; i++)
          Tk('rd-trail$i', [
            Kf(o: 0, clip: ClipInset.pct(0, 0, 0, 1), t: Tf.none, off: 0, ease: Ease.out),
            Kf(o: ops[i], clip: ClipInset.full, t: Tf.none, off: .35, ease: Ease.out),
            Kf(o: 0, clip: ClipInset.full, t: const Tf(x: -26), off: 1),
          ], dur: 520, ease: Ease.linear, delay: 180 + i * 40),
        // The logo: skewed and blurred by speed, overshoots a hair, settles.
        Tk('rd-mark', const [
          Kf(o: 0, t: Tf(x: -90, skewX: -18, sx: 1.25), blur: 6, off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(x: 8, skewX: 6, sx: .96), blur: 1, off: .55, ease: Ease.out),
          Kf(o: 1, t: Tf(), blur: 0, off: 1),
        ], dur: 520, ease: Ease.linear, delay: 150),
        ..._nameIn('rd', 440),
      ];
    },
  ),

  // 3 — Match cascade ----------------------------------------------------------
  SplashDef(
    id: 'gam-match-cascade',
    cat: 'games',
    sub: 'arcade',
    name: 'Match Cascade',
    line: 'Three gems line up and pop; the logo and two new gems drop into the gap, land with a squash and settle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gemfall', 'tagline': 'Match, pop, repeat', 'mark': 'spark', 'bg': '#1f0f3d', 'ink': '#ffffff', 'accent': '#ffcc33', 'homeBg': '#f8f5ff', 'homeInk': '#1f0f3d'},
    build: (c) {
      // A gem: a rounded square (radius s / 5) turned 45°, its 135° gradient
      // turning with it.
      Widget gem(String part, double x, double y, double s) => Positioned(
            left: x - s / 2,
            top: y - s / 2,
            width: s,
            height: s,
            child: Part(part,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(s / 5), gradient: cssLinear(135, Size(s, s), [cmix(c.accent, .55, _white), c.accent], const [0, .6]))),
                )),
          );
      const xs = [40.0, 90.0, 140.0];
      final art = SizedBox(
        width: 180,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) gem('mc-old$i', xs[i], 55, 30),
          for (var i = 0; i < 12; i++)
            Positioned(left: xs[i ~/ 4] - 3, top: 52, width: 6, height: 6, child: Part('mc-bit$i', child: _box(6, 6, c.accent, BorderRadius.circular(1.5)))),
          gem('mc-l', 22, 62, 18),
          gem('mc-r', 158, 62, 18),
          Positioned(left: 54, top: 19, width: 72, height: 72, child: Part('mc-mark', origin: Alignment.bottomCenter, child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'mc', font: 'sans', size: 48, gap: 26);
    },
    intro: (c) {
      Tk drop(String part, num delay, double h) => Tk(part, [
            Kf(o: 0, t: Tf(y: -h, sx: .96, sy: 1.06), off: 0, ease: _fall),
            Kf(o: 1, t: Tf(y: -h * .6, sx: .96, sy: 1.06), off: .2, ease: _fall),
            const Kf(o: 1, t: Tf(y: 0, sx: 1.14, sy: .84), off: .62, ease: Ease.out),
            const Kf(o: 1, t: Tf(y: -5, sx: .97, sy: 1.04), off: .8, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 440, ease: Ease.linear, delay: delay);
      // [-1, -1], [1, -1], [-1, 1], [1, 1] × 22 for each gem's four bits.
      const dirs = [(-1.0, -1.0), (1.0, -1.0), (-1.0, 1.0), (1.0, 1.0)];
      return [
        // Line up: each gem drops into place, a quick stagger.
        for (var i = 0; i < 3; i++)
          Tk('mc-old$i', [
            Kf(o: 0, t: const Tf(y: -14, s: .9), off: 0, ease: Spring.snappy.curve),
            const Kf(o: 1, t: Tf(), off: .45, ease: Ease.out),
            const Kf(o: 1, t: Tf(s: 1.22), off: .72, ease: Ease.out),
            const Kf(o: 0, t: Tf(s: .4), off: 1),
          ], dur: 520, ease: Ease.linear, delay: i * 60),
        // Pop: four bits fly out of each gem and are gone by ~620 ms.
        for (var i = 0; i < 12; i++)
          Tk('mc-bit$i', [
            const Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dirs[i % 4].$1 * 22 * .4, y: dirs[i % 4].$2 * 22 * .4), off: .3, ease: Ease.out),
            // scale(.5) rotate(90deg): a uniform scale, so the order is moot.
            Kf(o: 0, t: Tf(x: dirs[i % 4].$1 * 22, y: dirs[i % 4].$2 * 22, s: .5, rot: 90), off: 1),
          ], dur: 280, ease: Ease.linear, delay: 360 + (i ~/ 4) * 30),
        // New pieces fall in: the logo first, then the two side gems.
        drop('mc-mark', 400, 130),
        drop('mc-l', 470, 110),
        drop('mc-r', 500, 110),
        ..._nameIn('mc', 560),
      ];
    },
  ),

  // 4 — Pixel build ------------------------------------------------------------
  SplashDef(
    id: 'gam-pixel-build',
    cat: 'games',
    sub: 'arcade',
    name: 'Pixel Build',
    line: 'Square pixels fly in from a fixed scatter and snap into a blocky tile, which smooths into the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bitforge', 'tagline': 'Build your own levels', 'mark': 'wrench', 'bg': '#0f1a2e', 'ink': '#ffffff', 'accent': '#5cf28c', 'homeBg': '#f3f8f5', 'homeInk': '#0f1a2e'},
    build: (c) {
      const p = 14.0;
      final art = SizedBox(
        width: 84,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _pixels.length; i++)
            Positioned(left: _pixels[i].$2 * p, top: _pixels[i].$1 * p, width: p - 1, height: p - 1, child: Part('pb-px$i', child: ColoredBox(color: c.accent))),
          Positioned.fill(
            child: Part('pb-tile',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(20)),
                  child: Center(child: Part('pb-mark', child: c.mark(size: 60, color: c.bg))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'pb', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      // A fixed scatter (golden-angle spiral), never random.
      for (var i = 0; i < _pixels.length; i++) ...() {
        final a = i * 2.39996, r = 120 + ((i * 53) % 90);
        final dx = jsRound(math.cos(a) * r).toDouble(), dy = jsRound(math.sin(a) * r).toDouble(), rot = ((i * 47) % 120) - 60.0;
        // One track per pixel: fly in, hold, fade under the smooth tile.
        final d0 = ((i * 37) % 9) * 20, t = 720 - d0;
        return [
          Tk('pb-px$i', [
            Kf(o: 0, t: Tf(x: dx, y: dy, rot: rot, s: .6), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx * .25, y: dy * .25, rot: rot * .2), off: toFixed(160 / t, 3), ease: Ease.out),
            Kf(o: 1, t: Tf.none, off: toFixed(360 / t, 3), ease: Ease.linear),
            Kf(o: 1, t: Tf.none, off: toFixed((600 - d0) / t, 3), ease: Ease.exit),
            const Kf(o: 0, t: Tf.none, off: 1),
          ], dur: t, ease: Ease.linear, delay: d0),
        ];
      }(),
      // The blocky tile smooths: the real tile fades over the pixels with a
      // small squash, then the pixels go.
      Tk('pb-tile', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.08, sy: .92), off: .4, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 380, ease: Ease.linear, delay: 470),
      Tk('pb-mark', const [Kf(o: 0, t: Tf(s: .8), blur: 3), Kf(o: 1, t: Tf(), blur: 0)], dur: 320, ease: Ease.out, delay: 520),
      ..._nameIn('pb', 560),
    ],
  ),

  // 5 — Star burst -------------------------------------------------------------
  SplashDef(
    id: 'gam-star-burst',
    cat: 'games',
    sub: 'arcade',
    name: 'Star Burst',
    line: 'The logo pops in and eight stars burst up and out of it, arc over and fall away under gravity before the name lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Starhop', 'tagline': 'Collect every star', 'mark': 'star', 'bg': '#2b0f4c', 'ink': '#ffffff', 'accent': '#ffd84d', 'homeBg': '#faf6ff', 'homeInk': '#2b0f4c'},
    build: (c) {
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _burst.length; i++)
            Positioned(left: 48 - _burst[i].$3 / 2, top: 48 - _burst[i].$3 / 2, child: Part('sb-star$i', child: _star(_burst[i].$3, c.accent))),
          Positioned(left: 4, top: 4, child: Part('sb-mark', child: c.mark(size: 88, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sb', size: 50, gap: 26);
    },
    intro: (c) => [
      Moves.scaleIn('sb-mark', 30, from: .5, spring: Spring.pop),
      // Up and out (decelerating), then over the top and down (gravity),
      // fading out before they get anywhere near the name.
      for (var i = 0; i < _burst.length; i++)
        Tk('sb-star$i', [
          const Kf(o: 0, t: Tf(s: .3), off: 0, ease: _rise),
          Kf(o: 1, t: Tf(x: _burst[i].$1 * .6, y: _burst[i].$2 * .7, rot: (i.isOdd ? 160 : -160) * .3), off: .22, ease: _rise),
          Kf(o: 1, t: Tf(x: _burst[i].$1, y: _burst[i].$2, rot: (i.isOdd ? 160 : -160) * .6), off: .5, ease: _fall),
          Kf(o: 0, t: Tf(x: _burst[i].$1 * 1.25, y: _burst[i].$2 + 64, rot: i.isOdd ? 160 : -160, s: .7), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 140 + (i % 3) * 20),
      ..._nameIn('sb', 420),
    ],
  ),

  // 6 — Bounce ball ------------------------------------------------------------
  SplashDef(
    id: 'gam-bounce-ball',
    cat: 'games',
    sub: 'arcade',
    name: 'Bounce Ball',
    line: 'A ball drops in and bounces three times, each lower with less squash, and comes to rest as a dot after the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Boinkly', 'tagline': 'Tap, bounce, go', 'mark': 'pad', 'bg': '#ff6b35', 'ink': '#1b1030', 'accent': '#ffffff', 'homeBg': '#fff6f0', 'homeInk': '#1b1030'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // flex, align-items: flex-end, gap 8: a 16 px spacer, the name, the
        // ball's 16 px box 6 px above the row's bottom.
        Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          const SizedBox(width: 16),
          const SizedBox(width: 8),
          Part('bb-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 52))),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Part('bb-x',
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: Part('bb-y',
                      child: Part('bb-ball',
                          origin: Alignment.bottomCenter,
                          child: SizedBox(width: 16, height: 16, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))))),
                )),
          ),
        ]),
        const SizedBox(height: 14),
        Part('bb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.ink))),
      ]),
    ),
    intro: (c) {
      const t = 820, d = 0;
      return [
        Tk('bb-ball', const [Kf(o: 0), Kf(o: 1)], dur: 100, ease: Ease.out, delay: d),
        // Drifts right as it bounces (decelerating across all three).
        Tk('bb-x', const [Kf(t: Tf(x: -170)), Kf(t: Tf())], dur: t, ease: const Cubic(.2, .55, .35, 1), delay: d),
        // Three bounces, each lower; the last one eases into rest.
        Tk('bb-y', const [
          Kf(t: Tf(y: -300), off: 0, ease: _fall),
          Kf(t: Tf(y: 0), off: .32, ease: _rise),
          Kf(t: Tf(y: -104), off: .52, ease: _fall),
          Kf(t: Tf(y: 0), off: .68, ease: _rise),
          Kf(t: Tf(y: -34), off: .79, ease: _fall),
          Kf(t: Tf(y: 0), off: .88, ease: Ease.out),
          Kf(t: Tf(y: 0), off: 1),
        ], dur: t, ease: Ease.linear, delay: d),
        // Decaying squash at each contact, stretch while falling fast.
        Tk('bb-ball', const [
          Kf(t: Tf(sx: .9, sy: 1.14), off: 0, ease: Ease.linear),
          Kf(t: Tf(sx: .88, sy: 1.16), off: .3, ease: Ease.out),
          Kf(t: Tf(sx: 1.4, sy: .6), off: .33, ease: Ease.out),
          Kf(t: Tf(s: 1), off: .4, ease: Ease.linear),
          Kf(t: Tf(sx: .94, sy: 1.08), off: .66, ease: Ease.out),
          Kf(t: Tf(sx: 1.22, sy: .8), off: .69, ease: Ease.out),
          Kf(t: Tf(s: 1), off: .75, ease: Ease.linear),
          Kf(t: Tf(sx: 1.1, sy: .9), off: .885, ease: Ease.out),
          Kf(t: Tf(s: 1), off: .96),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: t, ease: Ease.linear, delay: d),
        _blurIn('bb-word', 520, 380),
        _fadeUp('bb-tag', 620, 300, 6),
      ];
    },
  ),

  // 7 — Combo ------------------------------------------------------------------
  SplashDef(
    id: 'gam-combo',
    cat: 'games',
    sub: 'arcade',
    name: 'Combo',
    line: 'x2, x3, x4 pop in one after another, each a step bigger, a streak pip lighting with each; x4 gives one short shake and stays above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Streakr', 'tagline': 'Keep the combo going', 'mark': 'spark', 'bg': '#101833', 'ink': '#ffffff', 'accent': '#ff4fd8', 'homeBg': '#f6f7ff', 'homeInk': '#101833'},
    build: (c) {
      Widget n(int k, double s) => Part('cb-$k', child: Line('x$k', SplashFonts.grotesk(size: s, weight: FontWeight.w700, color: c.accent, height: 1, ls: -.02)));
      Widget pip(int k) => Part('cb-p$k', child: SizedBox(width: 10, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // One 140 × 80 grid cell: the three counters, all centred.
          SizedBox(width: 140, height: 80, child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [n(2, 44), n(3, 58), n(4, 74)])),
          const SizedBox(height: 10),
          Row(mainAxisSize: MainAxisSize.min, children: [pip(1), const SizedBox(width: 9), pip(2), const SizedBox(width: 9), pip(3)]),
          const SizedBox(height: 20),
          Part('cb-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 54))),
          const SizedBox(height: 12),
          Part('cb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      Tk pop(String part, num delay, double rot, double out) => Tk(part, [
            Kf(o: 0, t: Tf(s: .5, rot: rot * 2), off: 0, ease: Ease.pop),
            Kf(o: 1, t: Tf(s: 1, rot: rot), off: .55, ease: Ease.out),
            Kf(o: 0, t: Tf(s: out, rot: rot), off: 1),
          ], dur: 300, ease: Ease.linear, delay: delay);
      // A streak pip pops as each counter peaks.
      Tk pip(int k, num delay) => Tk('cb-p$k', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: delay);
      return [
        pop('cb-2', 0, -8, 1.15),
        pip(1, 120),
        pop('cb-3', 170, 6, 1.15),
        pip(2, 290),
        // x4: pops, one decaying shake (240 ms), then settles and stays.
        // `scale(s) rotate(a) translateX(x)`: the shake is along its own
        // turned axis (x2).
        Tk('cb-4', const [
          Kf(o: 0, t: Tf(s: .5, rot: -12, x2: 0), off: 0, ease: Ease.pop),
          Kf(o: 1, t: Tf(s: 1.06, rot: -4, x2: 0), off: .3, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.06, rot: -4, x2: -7), off: .42, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1.06, rot: -4, x2: 6), off: .54, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1.06, rot: -4, x2: -3), off: .66, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1, rot: -4, x2: 0), off: 1),
        ], dur: 480, ease: Ease.linear, delay: 340),
        pip(3, 460),
        Tk('cb-word', const [Kf(o: 0, t: Tf(s: .85), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 340, ease: Ease.out, delay: 600),
        _fadeUp('cb-tag', 680, 280, 6),
      ];
    },
  ),

  // 8 — Power bar --------------------------------------------------------------
  SplashDef(
    id: 'gam-power-bar',
    cat: 'games',
    sub: 'arcade',
    name: 'Power Bar',
    line: 'A segmented power bar fills left to right; full, it gives a springy squash and settles, charged, above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Overcharge', 'tagline': 'Charge up, play on', 'mark': 'pad', 'bg': '#0c1022', 'ink': '#ffffff', 'accent': '#ffb800', 'homeBg': '#f6f7fb', 'homeInk': '#0c1022'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('pw-bar',
            origin: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(border: Border.all(width: 2, color: cmix(c.ink, .45, transparent)), borderRadius: BorderRadius.circular(9)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 8; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Part('pw-seg$i', origin: Alignment.bottomCenter, child: _box(22, 20, cmix(c.accent, (62 + i * 5) / 100, _white), BorderRadius.circular(4))),
                ],
              ]),
            )),
        const SizedBox(height: 26),
        Part('pw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
        const SizedBox(height: 12),
        Part('pw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      // The empty frame first, then each segment pops in left to right;
      // full, the bar squashes on its base, stretches and settles.
      Tk('pw-bar', const [
        Kf(o: 0, t: Tf(s: .94), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .3, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .66, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.06, sy: .82), off: .76, ease: Ease.inOut),
        Kf(o: 1, t: Tf(sx: .98, sy: 1.08), off: .88, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 760, ease: Ease.linear),
      for (var i = 0; i < 8; i++) Tk('pw-seg$i', const [Kf(o: 0, t: Tf(sy: .3)), Kf(o: 1, t: Tf())], spring: Spring.snappy, delay: 70 + i * 48),
      Tk('pw-word', const [Kf(o: 0, t: Tf(sy: .6), blur: 5), Kf(o: 1, t: Tf(), blur: 0)], dur: 360, ease: Ease.out, delay: 580),
      _fadeUp('pw-tag', 640, 280, 6),
    ],
  ),

  // ===================== BOARD ================================================

  // 9 — Pawn opening -----------------------------------------------------------
  SplashDef(
    id: 'gam-pawn-opening',
    cat: 'games',
    sub: 'board',
    name: 'Pawn Opening',
    line: 'On a small board a pawn slides two squares forward; the board fades away and the pawn stays as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rookery', 'tagline': 'Chess and friends', 'mark': 'monogram', 'bg': '#2d2218', 'ink': '#f5ecd9', 'accent': '#d8b06a', 'homeBg': '#faf6ee', 'homeInk': '#2d2218'},
    build: (c) {
      const sq = 66.0;
      final art = SizedBox(
        width: sq,
        height: sq,
        child: Stack(clipBehavior: Clip.none, children: [
          _board(c, 'po', 5, 4, 2, 1, sq),
          Positioned.fill(child: Part('po-target', child: InsetShadow(color: cmix(c.accent, .55, transparent), spread: 2, radius: 6))),
          Positioned.fill(
            child: Part('po-pawn',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 56, 56), width: sq, height: sq, shapes: [
                  SvgShape.circle(28, 15, 8, fill: c.accent),
                  SvgShape.path('M21 25h14l-2 3c0 4 2 10 6 16H17c4-6 6-12 6-16z', fill: c.accent),
                  SvgShape.rect(13, 44, 30, 6, rx: 3, fill: c.accent),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'po', size: 50, gap: 26);
    },
    intro: (c) => [
      // The board settles in, a calm diagonal stagger.
      ..._boardIn('po', 5, 4, 22),
      Tk('po-board', const [Kf(o: 1), Kf(o: 0)], dur: 220, ease: Ease.exit, delay: 560),
      Tk('po-target', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .4),
        Kf(o: 1, off: .75, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 220),
      // e2–e4: appear on the start square, glide two squares forward.
      Tk('po-pawn', const [
        Kf(o: 0, t: Tf(y: 138), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 132), off: .25, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 60),
      ..._nameIn('po', 500),
    ],
  ),

  // 10 — Knight hop ------------------------------------------------------------
  SplashDef(
    id: 'gam-knight-hop',
    cat: 'games',
    sub: 'board',
    name: 'Knight Hop',
    line: 'A knight hops an L-shaped arc across a small board, its shadow following below, and lands on the bright logo square.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Forkwise', 'tagline': 'Think three moves ahead', 'mark': 'monogram', 'bg': '#14213d', 'ink': '#eef1f6', 'accent': '#e9c46a', 'homeBg': '#f5f7fb', 'homeInk': '#14213d'},
    build: (c) {
      const sq = 66.0;
      // A plain drawn horse-head piece (generic, not any set's design).
      Widget kn(Color fill) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 56, 56), width: sq, height: sq, shapes: [
            SvgShape.path(_knightD, fill: fill),
            SvgShape.rect(13, 44, 30, 6, rx: 3, fill: fill),
            SvgShape.circle(25, 20, 2.2, fill: c.bg),
          ]);
      final art = SizedBox(
        width: sq,
        height: sq,
        child: Stack(clipBehavior: Clip.none, children: [
          _board(c, 'kh', 4, 3, 2, 1, sq),
          Positioned.fill(child: Part('kh-tile', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(14))))),
          Positioned.fill(
            child: Part('kh-x',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: Part('kh-sy',
                        child: Stack(clipBehavior: Clip.none, children: [
                          // border-radius: 50% on 38 × 10: elliptical corners.
                          // Its opacity (.35) comes from its track.
                          Positioned(
                              left: 14,
                              top: 52,
                              width: 38,
                              height: 10,
                              child: Part('kh-shadow', child: _box(38, 10, _black, cssEllipticalRadii(38, 10, const [19, 19, 19, 19], const [5, 5, 5, 5])))),
                        ])),
                  ),
                  Positioned.fill(
                    child: Part('kh-y',
                        child: Part('kh-body',
                            origin: Alignment.bottomCenter,
                            child: Stack(children: [
                              Positioned.fill(child: Part('kh-light', child: kn(c.ink))),
                              Positioned.fill(child: Part('kh-dark', child: kn(c.bg))),
                            ]))),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'kh', size: 50, gap: 26);
    },
    intro: (c) {
      const sq = 66.0, t = 520, d = 160;
      return [
        ..._boardIn('kh', 4, 3, 24),
        Tk('kh-tile', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 60),
        Tk('kh-board', const [Kf(o: 1), Kf(o: 0)], dur: 220, ease: Ease.exit, delay: 640),
        // Across two squares (x), and from one row below up to the tile, with
        // the hop on top (y); the shadow tracks the board under it.
        Tk('kh-x', const [Kf(t: Tf(x: -2 * sq)), Kf(t: Tf())], dur: t, ease: Ease.inOut, delay: d),
        Tk('kh-y', const [
          Kf(o: 0, t: Tf(y: sq), off: 0, ease: _rise),
          Kf(o: 1, t: Tf(y: sq * .6), off: .12, ease: _rise),
          Kf(o: 1, t: Tf(y: -46), off: .5, ease: _fall),
          Kf(o: 1, t: Tf(y: 0), off: .92, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0), off: 1),
        ], dur: t, ease: Ease.linear, delay: d),
        Tk('kh-sy', const [Kf(t: Tf(y: sq)), Kf(t: Tf())], dur: t, ease: Ease.inOut, delay: d),
        Tk('kh-shadow', const [
          Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(o: .35, t: Tf(s: 1), off: .12, ease: Ease.inOut),
          Kf(o: .15, t: Tf(s: .55), off: .5, ease: Ease.inOut),
          Kf(o: .35, t: Tf(s: 1), off: .85, ease: Ease.exit),
          Kf(o: 0, t: Tf(s: 1), off: 1),
        ], dur: t + 120, ease: Ease.linear, delay: d),
        // Lands with a small squash, then the piece turns to the tile's ink.
        Tk('kh-body', const [
          Kf(t: Tf(), off: 0, ease: Ease.linear),
          Kf(t: Tf(sx: 1.1, sy: .88), off: .45, ease: Ease.out),
          Kf(t: Tf(), off: 1),
        ], dur: 260, ease: Ease.linear, delay: d + t - 120),
        Tk('kh-light', const [Kf(o: 1), Kf(o: 0)], dur: 200, ease: Ease.out, delay: d + t - 60),
        Tk('kh-dark', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: d + t - 60),
        ..._nameIn('kh', 560),
      ];
    },
  ),
];
