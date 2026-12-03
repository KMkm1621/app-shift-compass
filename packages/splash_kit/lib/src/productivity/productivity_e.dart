// Productivity splashes E (variants/prd-e.js) — focus, AI, CRM and utilities.
// A calm category: quick, no bounce, 600–850 ms intros; the AI sparkle plays
// once and rests. Frame 0 is the background only; the name lands last.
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

// ---- Local helpers (the prd-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// prd-e.js `fadeUp` (default 320 ms, dy 10), `fadeIn` (300), `blurIn` (360, dy 8), `draw`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// `calm`: a soft in-out for breathing / sweeping.
const _calm = Cubic(.45, 0, .25, 1);

/// `cubic-bezier(.3,.6,.3,1)` (the gauge sweep).
const _sweep = Cubic(.3, .6, .3, 1);

/// `cubic-bezier(.4,0,.6,1)` (the funnel leads).
const _lead = Cubic(.4, 0, .6, 1);

enum _Font { display, sans, grotesk }

/// `col(c, art, {pre, font, size, gap})`: the object, the name ([size],
/// `margin-top: gap`), the tagline (`margin-top: 12px`) — centred on screen.
Widget _colLayout(SplashCtx c, Widget art, String pre, {_Font font = _Font.display, double size = 48, double gap = 28}) {
  final style = switch (font) {
    _Font.display => SplashFonts.word(c.ink, size: size),
    _Font.sans => SplashFonts.wordSans(c.ink, size: size),
    _Font.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, style)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// An SVG layer filling a [w] × [h] box (`viewBox 0 0 w h`, overflow visible).
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw);

/// `<line>`s as one path (`x1 y1 x2 y2`, already toFixed(1)).
String _lines(List<(double, double, double, double)> ls) => ls.map((l) => 'M${l.$1} ${l.$2}L${l.$3} ${l.$4}').join();

/// A circle of [d] px in [color].
Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

// prd-stopwatch-ticks: 12 dial ticks (build's `ticks`, toFixed(1)).
final String _swTicks = _lines([
  for (var i = 0; i < 12; i++)
    () {
      final a = i / 12 * math.pi * 2, r0 = i % 3 != 0 ? 58.0 : 54.0, r1 = 63.0;
      return (toFixed(80 + math.sin(a) * r0, 1), toFixed(96 - math.cos(a) * r0, 1), toFixed(80 + math.sin(a) * r1, 1), toFixed(96 - math.cos(a) * r1, 1));
    }(),
]);

// prd-sun-cloud: 8 rays.
final String _scRays = _lines([
  for (var i = 0; i < 8; i++)
    () {
      final a = i / 8 * math.pi * 2;
      return (toFixed(70 + math.cos(a) * 50, 1), toFixed(66 + math.sin(a) * 50, 1), toFixed(70 + math.cos(a) * 62, 1), toFixed(66 + math.sin(a) * 62, 1));
    }(),
]);

// prd-gauge: 11 ticks over the half-dial.
final String _ggTicks = _lines([
  for (var i = 0; i < 11; i++)
    () {
      final a = math.pi - i / 10 * math.pi, r0 = i % 5 != 0 ? 70.0 : 66.0, r1 = 76.0;
      return (toFixed(110 + math.cos(a) * r0, 1), toFixed(116 - math.sin(a) * r0, 1), toFixed(110 + math.cos(a) * r1, 1), toFixed(116 - math.sin(a) * r1, 1));
    }(),
]);

// prd-bars-trend geometry.
const _btH = [44.0, 66.0, 56.0, 88.0, 112.0];
const _btW = 26.0, _btStep = 44.0;
const _btRadii = [7.0, 7.0, 3.0, 3.0];

// prd-funnel lead columns.
const _fnXs = [38.0, 62.0, 86.0, 106.0, 126.0, 148.0];
const _fnOrder = [3, 1, 4, 0, 2, 5];

const _star = 'M22 0C23.6 14.5 29.5 20.4 44 22 29.5 23.6 23.6 29.5 22 44 20.4 29.5 14.5 23.6 0 22 14.5 20.4 20.4 14.5 22 0Z';

final List<SplashDef> productivityE = [
  // ===================== FOCUS ================================================

  // 1 — Timer ring -------------------------------------------------------------
  SplashDef(
    id: 'prd-timer-ring',
    cat: 'productivity',
    sub: 'focus',
    name: 'Timer Ring',
    line: 'A full ring appears and unwinds a quarter, like a focus timer starting; the logo sits at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stillhour', 'tagline': 'One block of deep work', 'mark': 'monogram', 'bg': '#12302b', 'ink': '#eef6f1', 'accent': '#8fd6a8', 'homeBg': '#f4f8f5', 'homeInk': '#12302b'},
    build: (c) => _colLayout(
      c,
      SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('tr-track',
                child: _svg(176, 176, [SvgShape.circle(88, 88, 80, stroke: c.ink.withValues(alpha: .14), width: 6, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          // dasharray '1 2' from offset 0: the ring shows 0 … 1 − offset of its length.
          Positioned.fill(
            child: Part.builder('tr-arc', builder: (_, v) => _svg(176, 176, [SvgShape.circle(88, 88, 80, stroke: c.accent, width: 6, start: -90)], draw: v.draw)),
          ),
          Positioned(left: 54, top: 54, child: Part('tr-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      ),
      'tr',
    ),
    intro: (c) => [
      _fadeIn('tr-track', 0, 300),
      _fadeIn('tr-arc', 20, 240),
      // Unwinds from full: the end retracts back toward 12 o'clock (offset 0 → .25).
      Tk('tr-arc', const [Kf(draw: 1), Kf(draw: .75)], dur: 560, ease: Ease.inOut, delay: 260),
      Tk('tr-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 220),
      ..._nameIn('tr', 420),
    ],
  ),

  // 2 — Seedling ---------------------------------------------------------------
  SplashDef(
    id: 'prd-seedling',
    cat: 'productivity',
    sub: 'focus',
    name: 'Seedling',
    line: 'A stem draws up out of a line of soil and opens two leaves, one each side; the name settles under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sapling', 'tagline': 'Focus that grows', 'mark': 'leaf', 'bg': '#f3efe4', 'ink': '#1e3527', 'accent': '#3f8f57', 'homeBg': '#faf8f2', 'homeInk': '#1e3527'},
    build: (c) {
      Widget leaf(String name, double x, double y, double w, double h, String d) => Positioned(
            left: x,
            top: y,
            child: Part(name, child: _svg(w, h, [SvgShape.path(d, fill: c.accent)])),
          );
      return _colLayout(
        c,
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part.builder('sd-soil',
                  builder: (_, v) => _svg(160, 160, [SvgShape.path('M80 150H36M80 150H124', stroke: c.ink.withValues(alpha: .3), width: 4)], draw: v.draw)),
            ),
            Positioned.fill(
              child: Part.builder('sd-stem', builder: (_, v) => _svg(160, 160, [SvgShape.path('M80 150C80 124 80 100 80 64', stroke: c.accent, width: 5)], draw: v.draw)),
            ),
            // transform-origin 80px 104px / 80px 84px of the 160 box.
            Positioned.fill(
              child: Part('sd-l',
                  origin: const Alignment(0, 104 / 80 - 1),
                  child: Stack(clipBehavior: Clip.none, children: [leaf('sd-lv', 30, 66, 50, 40, 'M50 38C30 40 8 30 0 6 24 0 44 12 50 38Z')])),
            ),
            Positioned.fill(
              child: Part('sd-r',
                  origin: const Alignment(0, 84 / 80 - 1),
                  child: Stack(clipBehavior: Clip.none, children: [leaf('sd-rv', 80, 34, 54, 50, 'M0 48C2 22 22 2 54 0 52 30 30 50 0 48Z')])),
            ),
          ]),
        ),
        'sd',
        size: 50,
      );
    },
    intro: (c) => [
      // Soil draws out from the middle, both ways (one path, two subpaths).
      Tk('sd-soil', const [Kf(draw: -.02, o: 0), Kf(draw: 1, o: 1)], dur: 360, ease: Ease.out),
      _draw('sd-stem', 120, 380, Ease.out),
      // Leaves unfold from the stem: a reveal outward plus a small turn.
      Tk('sd-lv', [Kf(clip: ClipInset.pct(0, 0, 0, 1)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 380, ease: Ease.out, delay: 330),
      Tk('sd-l', const [Kf(t: Tf(rot: 18)), Kf(t: Tf(rot: 0))], dur: 420, ease: Ease.out, delay: 330),
      Tk('sd-rv', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 380, ease: Ease.out, delay: 420),
      Tk('sd-r', const [Kf(t: Tf(rot: -18)), Kf(t: Tf(rot: 0))], dur: 420, ease: Ease.out, delay: 420),
      ..._nameIn('sd', 440),
    ],
  ),

  // 3 — Stopwatch ticks --------------------------------------------------------
  SplashDef(
    id: 'prd-stopwatch-ticks',
    cat: 'productivity',
    sub: 'focus',
    name: 'Stopwatch Ticks',
    line: 'A stopwatch hand ticks three times; the hand lifts away and a check draws in the dial — the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lapwise', 'tagline': 'Count the hours that count', 'mark': 'check', 'bg': '#fafaf7', 'ink': '#17181b', 'accent': '#e8512f', 'homeBg': '#ffffff', 'homeInk': '#17181b'},
    build: (c) => _colLayout(
      c,
      SizedBox(
        width: 160,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sw-body',
                child: _svg(160, 172, [
                  SvgShape.rect(70, 2, 20, 9, rx: 4.5, fill: c.ink),
                  SvgShape.rect(77, 10, 6, 10, fill: c.ink),
                ])),
          ),
          // No stroke-linecap on the dial: SVG's butt.
          Positioned.fill(
            child: Part.builder('sw-dial',
                builder: (_, v) => _svg(160, 172, [SvgShape.circle(80, 96, 72, stroke: c.ink, width: 6, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter)], draw: v.draw)),
          ),
          Positioned.fill(child: Part('sw-ticks', child: _svg(160, 172, [SvgShape.path(_swTicks, stroke: c.ink.withValues(alpha: .38), width: 3)]))),
          Positioned.fill(
            child: Part.builder('sw-check', builder: (_, v) => _svg(160, 172, [SvgShape.path('M50 98 70 118 112 74', stroke: c.accent, width: 9)], draw: v.draw)),
          ),
          // transform-origin 80px 96px of the 160 × 172 box.
          Positioned.fill(
            child: Part('sw-hand',
                origin: const Alignment(0, 96 / 86 - 1),
                child: _svg(160, 172, [
                  SvgShape.path('M80 104V48', stroke: c.accent, width: 5),
                  SvgShape.circle(80, 96, 7, fill: c.accent),
                ])),
          ),
        ]),
      ),
      'sw',
      font: _Font.grotesk,
    ),
    intro: (c) {
      List<Kf> tick(double o0, double o1, double deg) => [Kf(t: Tf(rot: deg - 30), off: o0, ease: Ease.out), Kf(t: Tf(rot: deg), off: o1)];
      return [
        _draw('sw-dial', 0, 360, Ease.out),
        _fadeIn('sw-body', 40, 260),
        // Three crisp ticks (each a short eased step, then a hold).
        Tk(
            'sw-hand',
            [
              const Kf(t: Tf(rot: 0), off: 0, ease: Ease.linear),
              ...tick(.16, .28, 30),
              ...tick(.42, .54, 60),
              ...tick(.68, .80, 90),
              const Kf(t: Tf(rot: 90), off: 1),
            ],
            dur: 520,
            ease: Ease.linear,
            delay: 80),
        // The hand lifts away, ticks recede; the check draws: the logo.
        Tk(
            'sw-hand',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .235),
              Kf(o: 1, off: .765, ease: Ease.exit),
              Kf(o: 0, off: 1),
            ],
            dur: 680,
            ease: Ease.linear,
            delay: 80),
        Tk(
            'sw-ticks',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .36),
              Kf(o: 1, off: .72, ease: Ease.exit),
              Kf(o: 0, off: 1),
            ],
            dur: 720,
            ease: Ease.linear,
            delay: 80),
        _draw('sw-check', 640, 260, Ease.out),
        ..._nameIn('sw', 480),
      ];
    },
  ),

  // 4 — Single breath ----------------------------------------------------------
  SplashDef(
    id: 'prd-single-breath',
    cat: 'productivity',
    sub: 'focus',
    name: 'Single Breath',
    line: 'A soft orb fades in and breathes in once (0.96 → 1) as one quiet ring leaves it; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stillair', 'tagline': 'Breathe in, then begin', 'mark': 'monogram', 'bg': '#1a2236', 'ink': '#edf0f8', 'accent': '#a8b8ff', 'homeBg': '#f5f6fb', 'homeInk': '#1a2236'},
    build: (c) {
      // radial-gradient(circle at 38% 34%, …): farthest-corner, the bottom-right
      // corner of the 132 box — √(81.84² + 87.12²) = 119.53 px.
      const r = 119.53 / 132;
      return _colLayout(
        c,
        SizedBox(
          width: 150,
          height: 150,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
              left: 9,
              top: 9,
              right: 9,
              bottom: 9,
              child: Part('br-halo',
                  child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 1.5)))),
            ),
            Part('br-orb',
                child: SizedBox(
                  width: 132,
                  height: 132,
                  child: ClipOval(
                    child: Stack(alignment: Alignment.center, children: [
                      Positioned.fill(
                        child: RadialGlow(
                          colors: [cmix(c.accent, .7, _white), c.accent, cmix(c.accent, .62, c.bg)],
                          stops: const [0, .55, 1],
                          at: const Offset(.38, .34),
                          size: const Size(r, r),
                        ),
                      ),
                      Opacity(opacity: .55, child: _dot(58, cmix(c.accent, .45, _white))),
                    ]),
                  ),
                )),
          ]),
        ),
        'br',
        size: 52,
        gap: 22,
      );
    },
    intro: (c) => [
      _fadeIn('br-orb', 0, 320),
      Tk('br-orb', const [Kf(t: Tf(s: .96)), Kf(t: Tf(s: 1))], dur: 820, ease: _calm),
      // One ring leaves the orb, once (≤ 40 % opacity).
      Tk(
          'br-halo',
          const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
            Kf(o: .4, t: Tf(s: 1.12), off: .35, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.32), off: 1),
          ],
          dur: 700,
          ease: Ease.linear,
          delay: 120),
      Tk('br-word', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: 380),
      _fadeIn('br-tag', 480, 340),
    ],
  ),

  // ===================== AI ===================================================

  // 5 — Sparkle once -----------------------------------------------------------
  SplashDef(
    id: 'prd-sparkle-once',
    cat: 'productivity',
    sub: 'ai',
    name: 'Sparkle Once',
    line: 'A four-point sparkle turns in and twinkles once, then rests above the name as it writes in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Glimmer', 'tagline': 'Ask anything, write better', 'mark': 'spark', 'bg': '#f7f5f0', 'ink': '#1c1b1a', 'accent': '#6d4fe0', 'homeBg': '#fbfaf7', 'homeInk': '#1c1b1a'},
    build: (c) {
      Widget star(double s) => _svgScaled(s, [SvgShape.path(_star, fill: c.accent)]);
      // The sparkle above the name. `.so-clip` (padding 6px 2px 10px, margin
      // 18px -2px -10px) is the name's own box: engine.js fits it to 358, so
      // the word keeps to 354.
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: -28,
                top: -28,
                right: -28,
                bottom: -28,
                child: Part('so-glow', child: RadialGlow(colors: [c.accent.withValues(alpha: .3), c.accent.withValues(alpha: 0)])),
              ),
              Positioned.fill(child: Part('so-star', child: star(64))),
              Positioned(left: 60, top: -12, child: Part('so-mini', child: star(16))),
            ]),
          ),
          const SizedBox(height: 18),
          CssMargin(
            margin: const EdgeInsets.fromLTRB(-2, 0, -2, -10),
            child: Part('so-clip',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 10),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 354),
                    child: Part('so-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
                  ),
                )),
          ),
          const SizedBox(height: 12),
          Part('so-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      // One twinkle: turn in, a touch past full size, back to rest.
      Tk(
          'so-star',
          const [
            Kf(o: 0, t: Tf(rot: -50, s: .8), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(rot: 6, s: 1.1), off: .6, ease: Ease.inOut),
            Kf(o: 1, t: Tf(rot: 0, s: 1), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 40),
      Tk(
          'so-glow',
          const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .45, ease: Ease.inOut),
            Kf(o: 0, off: 1),
          ],
          dur: 620,
          ease: Ease.linear,
          delay: 120),
      Tk('so-mini', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 340),
      // The name writes in left to right.
      Tk('so-clip', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 520, ease: Ease.inOut, delay: 200),
      Tk('so-word', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 200),
      _fadeUp('so-tag', 520, 300, 6),
    ],
  ),

  // 6 — Dots to mark -----------------------------------------------------------
  SplashDef(
    id: 'prd-dots-to-mark',
    cat: 'productivity',
    sub: 'ai',
    name: 'Dots to Mark',
    line: 'Three thinking dots appear and lift once in a wave, then gather into the centre and hand over to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ponder', 'tagline': 'Think it through, together', 'mark': 'spark', 'bg': '#111317', 'ink': '#f2f1ed', 'accent': '#6fd3c3', 'homeBg': '#f6f6f3', 'homeInk': '#111317'},
    build: (c) => _colLayout(
      c,
      SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned(
              left: 41 + const [-28.0, 0.0, 28.0][i],
              top: 41,
              width: 14,
              height: 14,
              child: Part('dm-x$i', child: Part('dm-d$i', child: _dot(14, c.ink))),
            ),
          Positioned(left: 12, top: 12, child: Part('dm-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      ),
      'dm',
      font: _Font.sans,
      gap: 30,
    ),
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('dm-d$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: i * 60),
        // One lift each, staggered: the "thinking" wave, played once.
        Tk(
            'dm-x$i',
            [
              const Kf(t: Tf(), off: 0, ease: Ease.out),
              const Kf(t: Tf(y: -9), off: .3, ease: Ease.inOut),
              const Kf(t: Tf(), off: .55, ease: Ease.inOut),
              const Kf(t: Tf(), off: .62, ease: Ease.inOut),
              Kf(t: Tf(x: const [28.0, 0.0, -28.0][i], s: .6), off: 1),
            ],
            dur: 560,
            ease: Ease.linear,
            delay: 80 + i * 70),
        Tk('dm-x$i', const [Kf(o: 1), Kf(o: 0)], dur: 150, ease: Ease.exit, delay: 520 + i * 40),
      ],
      Tk('dm-mark', const [Kf(o: 0, t: Tf(s: .85, rot: -20)), Kf(o: 1, t: Tf(s: 1, rot: 0))], dur: 340, ease: Ease.out, delay: 540),
      ..._nameIn('dm', 520),
    ],
  ),

  // ===================== CRM ==================================================

  // 7 — Bars & trend -----------------------------------------------------------
  SplashDef(
    id: 'prd-bars-trend',
    cat: 'productivity',
    sub: 'crm',
    name: 'Bars & Trend',
    line: 'Five bars rise in turn and a trend line draws across their tops to a bright end point.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Closewell', 'tagline': 'Close more deals', 'mark': 'wave', 'bg': '#0d2238', 'ink': '#ffffff', 'accent': '#ffb547', 'homeBg': '#f5f7fa', 'homeInk': '#0d2238'},
    build: (c) {
      // pts = (i·44 + 22, 140 − h − 16); the dot sits on the last one (198, 12).
      final pts = [for (var i = 0; i < 5; i++) (i * _btStep + 22, 140 - _btH[i] - 16)];
      final d = 'M${pts.map((p) => '${p.$1} ${p.$2}').join(' L')}';
      final (ex, ey) = pts.last;
      return _colLayout(
        c,
        SizedBox(
          width: 220,
          height: 140,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 5; i++)
              Positioned(
                left: i * _btStep + 9,
                bottom: 0,
                width: _btW,
                height: _btH[i],
                child: Part('bt-bar$i',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: cmix(c.ink, i == 4 ? .30 : .17, transparent),
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(7), topRight: Radius.circular(7), bottomRight: Radius.circular(3), bottomLeft: Radius.circular(3)),
                      ),
                    )),
              ),
            Positioned.fill(
              child: Part.builder('bt-line', builder: (_, v) => _svg(220, 140, [SvgShape.path(d, stroke: c.accent, width: 4)], draw: v.draw)),
            ),
            Positioned(
              left: ex - 8,
              top: ey - 8,
              child: Part('bt-dot',
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 0, 0, cmix(c.accent, .28, transparent), spread: 5)]),
                    ),
                  )),
            ),
          ]),
        ),
        'bt',
        font: _Font.sans,
        gap: 34,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...[
        Tk('bt-bar$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0, radii: _btRadii)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radii: _btRadii))], dur: 360, ease: Ease.out, delay: i * 50),
        Tk('bt-bar$i', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: i * 50),
      ],
      _draw('bt-line', 280, 440, Ease.inOut),
      Tk('bt-dot', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 680),
      ..._nameIn('bt', 500),
    ],
  ),

  // 8 — Funnel -----------------------------------------------------------------
  SplashDef(
    id: 'prd-funnel',
    cat: 'productivity',
    sub: 'crm',
    name: 'Funnel',
    line: 'Six leads drop into a three-band funnel, narrow through it and settle at the spout as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Leadwell', 'tagline': 'Every lead, one place', 'mark': 'monogram', 'bg': '#f4f2fd', 'ink': '#1d1640', 'accent': '#5b3ff0', 'homeBg': '#fbfaff', 'homeInk': '#1d1640'},
    build: (c) {
      Widget band(int i, String d, double mix) {
        final col = cmix(c.accent, mix / 100, c.bg);
        return Positioned.fill(child: Part('fn-b$i', child: _svg(186, 222, [SvgShape.path(d, fill: col, stroke: col, width: 6)])));
      }

      return _colLayout(
        c,
        SizedBox(
          width: 186,
          height: 222,
          child: Stack(clipBehavior: Clip.none, children: [
            band(0, 'M6 30L180 30L150 66L36 66Z', 16),
            band(1, 'M42 76L144 76L122 108L64 108Z', 30),
            band(2, 'M70 118L116 118L104 142L82 142Z', 48),
            for (var i = 0; i < 6; i++) Positioned(left: _fnXs[i] - 5, top: 4, child: Part('fn-lead$i', child: _dot(10, c.accent))),
            Positioned(left: 61, top: 154, child: Part('fn-mark', child: c.mark(size: 64, color: c.accent))),
          ]),
        ),
        'fn',
        font: _Font.sans,
        size: 46,
        gap: 26,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('fn-b$i', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: i * 50),
      for (var i = 0; i < 6; i++)
        () {
          final x = _fnXs[i], mid = 93 + (x - 93) * .35;
          return Tk(
              'fn-lead$i',
              [
                const Kf(o: 0, t: Tf(y: -14, s: .7), off: 0, ease: Ease.out),
                const Kf(o: 1, t: Tf(y: 6, s: 1), off: .22, ease: _lead),
                Kf(o: 1, t: Tf(x: toFixed(mid - x, 1), y: 84, s: .9), off: .6, ease: _lead),
                Kf(o: 0, t: Tf(x: 93 - x, y: 168, s: .6), off: 1),
              ],
              dur: 520,
              ease: Ease.linear,
              delay: 60 + _fnOrder[i] * 40);
        }(),
      Tk('fn-mark', const [Kf(o: 0, t: Tf(y: -10, s: .85)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 520),
      ..._nameIn('fn', 540),
    ],
  ),

  // ===================== UTILITIES ============================================

  // 9 — Sun & cloud ------------------------------------------------------------
  SplashDef(
    id: 'prd-sun-cloud',
    cat: 'productivity',
    sub: 'utilities',
    name: 'Sun & Cloud',
    line: 'A sun turns in with its rays, then one flat cloud drifts in over its lower edge — the weather mark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Clearly', 'tagline': 'Weather, done beautifully', 'mark': 'globe', 'bg': '#2a64c8', 'ink': '#ffffff', 'accent': '#ffd54a', 'homeBg': '#eef4ff', 'homeInk': '#0f2a55'},
    build: (c) => _colLayout(
      c,
      SizedBox(
        width: 210,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin 70px 66px of the 210 × 150 box.
          Positioned.fill(
            child: Part('sc-rays', origin: const Alignment(70 / 105 - 1, 66 / 75 - 1), child: _svg(210, 150, [SvgShape.path(_scRays, stroke: c.accent, width: 7)])),
          ),
          Positioned(left: 34, top: 30, child: Part('sc-sun', child: _dot(72, c.accent))),
          Positioned(
            left: 64,
            top: 64,
            child: Part('sc-cloud', child: _svg(136, 76, [const SvgShape.path('M30 76A30 30 0 0 1 26 16.3 36 36 0 0 1 92 14 26 26 0 0 1 112 76Z', fill: _white)])),
          ),
        ]),
      ),
      'sc',
      font: _Font.sans,
      size: 50,
      gap: 32,
    ),
    intro: (c) => [
      Tk('sc-sun', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      Tk('sc-rays', const [Kf(o: 0, t: Tf(rot: -60, s: .9)), Kf(o: 1, t: Tf(rot: 0, s: 1))], dur: 620, ease: Ease.out, delay: 60),
      Tk('sc-cloud', const [Kf(o: 0, t: Tf(x: 46)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out, delay: 240),
      ..._nameIn('sc', 460),
    ],
  ),

  // 10 — Gauge -----------------------------------------------------------------
  SplashDef(
    id: 'prd-gauge',
    cat: 'productivity',
    sub: 'utilities',
    name: 'Gauge',
    line: 'A half-dial draws; its needle sweeps from empty, passes the mark by a hair and settles on the reading.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Meterly', 'tagline': 'Every reading at a glance', 'mark': 'wave', 'bg': '#0f1417', 'ink': '#f1f4f3', 'accent': '#44d98e', 'homeBg': '#f4f7f6', 'homeInk': '#0f1417'},
    build: (c) {
      const arc = 'M14 116A96 96 0 0 1 206 116';
      return _colLayout(
        c,
        SizedBox(
          width: 220,
          height: 128,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('gg-track', child: _svg(220, 128, [SvgShape.path(arc, stroke: c.ink.withValues(alpha: .13), width: 12)]))),
            // dasharray '1 2', offset 1.02 → .3: 1 − offset of the arc shows.
            Positioned.fill(child: Part.builder('gg-arc', builder: (_, v) => _svg(220, 128, [SvgShape.path(arc, stroke: c.accent, width: 12)], draw: v.draw))),
            Positioned.fill(child: Part('gg-ticks', child: _svg(220, 128, [SvgShape.path(_ggTicks, stroke: c.ink.withValues(alpha: .4), width: 2.5)]))),
            // transform-origin 2.5px 68px of the 5 × 70 needle.
            Positioned(
              left: 107.5,
              top: 48,
              width: 5,
              height: 70,
              child: Part('gg-needle',
                  origin: const Alignment(0, 68 / 35 - 1), child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3)))),
            ),
            Positioned(left: 100, top: 106, child: Part('gg-hub', child: _dot(20, c.ink))),
          ]),
        ),
        'gg',
        font: _Font.grotesk,
        gap: 36,
      );
    },
    intro: (c) => [
      _fadeIn('gg-track', 0, 260),
      _fadeIn('gg-ticks', 60, 300),
      Tk('gg-hub', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 60),
      _fadeIn('gg-needle', 80, 160),
      // Sweep from empty (pointing left) to 70 %, a hair past, then settle.
      Tk(
          'gg-needle',
          const [
            Kf(t: Tf(rot: -90), off: 0, ease: _sweep),
            Kf(t: Tf(rot: 42), off: .72, ease: Ease.inOut),
            Kf(t: Tf(rot: 36), off: 1),
          ],
          dur: 680,
          ease: Ease.linear,
          delay: 100),
      Tk('gg-arc', const [Kf(draw: -.02), Kf(draw: .7)], dur: 560, ease: _sweep, delay: 100),
      ..._nameIn('gg', 460),
    ],
  ),
];

/// An `<svg viewBox="0 0 44 44" width=s height=s>` star.
Widget _svgScaled(double s, List<SvgShape> shapes) => SvgPaint(shapes: shapes, viewBox: const Rect.fromLTWH(0, 0, 44, 44), width: s, height: s);
