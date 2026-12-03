// Sports splashes D (variants/spt-d.js) — golf (6) and cycling (4).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Golf is premium and quiet: long ease-outs, one soft spring at most, nothing
// hurries. Cycling is steady: even paces that ease into their stop, no speed
// streaks, no blur trails. The only figure shown is the app's own `sale`.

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

// ---- Local helpers (the spt-d.js helpers) -------------------------------------

/// spt-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// spt-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// spt-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// spt-d.js `quiet`: a long, quiet ease-out for golf.
const Curve _quiet = Cubic(.16, 1, .3, 1);

/// spt-d.js `steady`: an even ride that still eases into its stop (cycling).
const Curve _steady = Cubic(.33, .55, .3, 1);

const Color _black = Color(0xFF000000);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => font == 'grotesk' ? SplashFonts.wordGrotesk(c.ink, size: size) : SplashFonts.word(c.ink, size: size);

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]), the tagline (12 px under it) and [after], centred.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d, dur)`: the name blurs in ([dur], default 380), the
/// tagline rises 6 px 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// `chip(c, pre)`: the app's `sale` in a small outlined pill (margin-top 18,
/// padding 7 14, 1.5 px accent 70 % border, 600 13/1.2 sans).
Widget _chip(SplashCtx c, String pre) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Part(
        '$pre-chip',
        child: Builder(
          builder: (context) => Container(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: c.accent.withValues(alpha: .7), width: cssBorderWidth(context, 1.5)),
            ),
            child: Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1.2)),
          ),
        ),
      ),
    );

/// One SVG layer of a [w] × [h] box (viewBox the same px).
Widget _layer(double w, double h, List<SvgShape> shapes, [double draw = 1]) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// `transform-origin: x y` (px) of a [w] × [h] box.
Alignment _at(double x, double y, double w, double h) => Alignment(x / w * 2 - 1, y / h * 2 - 1);

/// Wheel Wipe's `sweep(p)`: a clockwise sweep from 12 o'clock as a polygon —
/// the centre and 13 edge points on a circle of 80 % (wide enough to cover
/// the corners); the same point count in every keyframe.
ClipPoly _sweep(double p) {
  final pts = <(double, double)>[(.5, .5)];
  for (var k = 0; k <= 12; k++) {
    final a = (p * 360 * k / 12 - 90) * math.pi / 180;
    pts.add((toFixed(50 + math.cos(a) * 80, 2) / 100, toFixed(50 + math.sin(a) * 80, 2) / 100));
  }
  return ClipPoly.pct(pts);
}

final List<SplashDef> sportsD = [
  // ===================== GOLF ==================================================

  // 1 — Flag Pop ----------------------------------------------------------------
  SplashDef(
    id: 'spt-flag-pop',
    cat: 'sports',
    sub: 'golf',
    name: 'Flag Pop',
    line: 'A flag pole springs up out of a hole on the green and its flag unfurls; the logo sits beside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pinhigh', 'tagline': 'Book the round, keep the card', 'mark': 'monogram', 'bg': '#103222', 'ink': '#f2f8ee', 'accent': '#e9d27a', 'homeBg': '#f5f8f2', 'homeInk': '#103222'},
    build: (c) {
      const w = 70.0, h = 112.0;
      final flag = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          // No transform-origin: an SVG child scales about the viewBox's 0 0.
          Positioned.fill(
              child: Part('fp-hole',
                  origin: Alignment.topLeft,
                  child: _layer(w, h, [SvgShape.ellipse(12, 104, 12, 5, fill: cmix(c.bg, .55, _black), stroke: c.ink.withValues(alpha: .3), width: 1.5)]))),
          Positioned.fill(
            child: Part('fp-pole',
                origin: _at(12, 104, w, h),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: _layer(w, h, [SvgShape.rect(10, 10, 4, 94, rx: 2, fill: c.ink)])),
                  // The flag's clip is on its fill-box (x 14–60, y 12–38).
                  svgFillBox(const Rect.fromLTWH(14, 12, 46, 26), [SvgShape.path('M14 12h46l-10 13 10 13H14z', fill: c.accent)], part: 'fp-flag'),
                ])),
          ),
        ]),
      );
      final art = SizedBox(
        height: 112,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          flag,
          const SizedBox(width: 20),
          Padding(padding: const EdgeInsets.only(bottom: 6), child: Part('fp-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'fp', size: 50, gap: 30);
    },
    intro: (c) => [
      Tk('fp-hole', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out),
      // The pole springs up from the hole (a soft spring, ≤ 2 % over).
      Tk('fp-pole', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], spring: Spring.soft, delay: 100),
      Tk('fp-flag', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 360, ease: Ease.out, delay: 300),
      Tk('fp-mark', const [Kf(o: 0, t: Tf(x: -10)), Kf(o: 1, t: Tf())], dur: 420, ease: _quiet, delay: 380),
      ..._nameIn('fp', 500),
    ],
  ),

  // 2 — Contours ----------------------------------------------------------------
  SplashDef(
    id: 'spt-contours',
    cat: 'sports',
    sub: 'golf',
    name: 'Contours',
    line: 'Faint contour lines of a green come into focus one ring at a time; the logo rests on top of them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Greenlay', 'tagline': 'Read every green before you play', 'mark': 'pin', 'bg': '#f1efe6', 'ink': '#1d3324', 'accent': '#4f8a5b', 'homeBg': '#faf9f4', 'homeInk': '#1d3324'},
    build: (c) {
      const rings = [(150.0, 92.0, 136.0, 70.0, -6.0), (146.0, 90.0, 110.0, 56.0, -3.0), (142.0, 88.0, 86.0, 44.0, 2.0), (140.0, 86.0, 62.0, 32.0, 6.0), (139.0, 85.0, 40.0, 21.0, 10.0)];
      final art = SizedBox(
        width: 300,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ct-map',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < rings.length; i++)
                    Positioned.fill(
                        child: Part('ct-ring$i',
                            child: _layer(300, 180, [
                              SvgShape.ellipse(rings[i].$1, rings[i].$2, rings[i].$3, rings[i].$4,
                                  rot: rings[i].$5, stroke: c.accent.withValues(alpha: toFixed(.28 + i * .1, 2)), width: 1.6),
                            ]))),
                ])),
          ),
          Positioned(left: 104, top: 42, child: Part('ct-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ct', size: 48, gap: 20);
    },
    intro: (c) => [
      // The whole map sharpens while each ring fades in from the outside in.
      Tk('ct-map', const [Kf(blur: 6, t: Tf(s: 1.04)), Kf(blur: 0, t: Tf(s: 1))], dur: 700, ease: _quiet),
      for (var i = 0; i < 5; i++) Tk('ct-ring$i', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: i * 70),
      Tk('ct-mark', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 440, ease: _quiet, delay: 300),
      ..._nameIn('ct', 460),
    ],
  ),

  // 3 — Tee Wipe ----------------------------------------------------------------
  SplashDef(
    id: 'spt-tee-wipe',
    cat: 'sports',
    sub: 'golf',
    name: 'Tee Wipe',
    line: 'A ball on a small tee appears, then a slow sideways wipe uncovers the logo beside it; the tee time sits under the name.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Teebright', 'tagline': 'Tee times at courses near you', 'mark': 'monogram', 'sale': 'Tee 07:50', 'bg': '#14261f', 'ink': '#eef6ef', 'accent': '#9fd3a6', 'homeBg': '#f3f8f4', 'homeInk': '#14261f'},
    build: (c) {
      final dimple = c.bg.withValues(alpha: .35);
      final tee = _layer(30, 64, [
        SvgShape.path('M5 34h20l-7 6v20a3 3 0 0 1-6 0V40z', fill: c.accent),
        SvgShape.circle(15, 21, 12, fill: c.ink),
        SvgShape.circle(11, 18, 1.4, fill: dimple),
        SvgShape.circle(17, 15, 1.4, fill: dimple),
        SvgShape.circle(18, 23, 1.4, fill: dimple),
      ]);
      final art = SizedBox(
        height: 88,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Part('tw-tee', child: tee),
          const SizedBox(width: 16),
          Part('tw-mark', child: c.mark(size: 88, color: c.ink)),
        ]),
      );
      return _col(c, art, pre: 'tw', size: 48, gap: 28, after: _chip(c, 'tw'));
    },
    intro: (c) => [
      Tk('tw-tee', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('tw-mark', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 520, ease: Ease.inOut, delay: 160),
      ..._nameIn('tw', 480),
      _fadeUp('tw-chip', 640, 300, 6),
    ],
  ),

  // 4 — Cup Ripple --------------------------------------------------------------
  SplashDef(
    id: 'spt-cup-ripple',
    cat: 'sports',
    sub: 'golf',
    name: 'Cup Ripple',
    line: 'A cup on the green sends two soft rings outward and the logo rises gently out of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Holewell', 'tagline': 'Your club, your course, your card', 'mark': 'monogram', 'bg': '#0f2b2a', 'ink': '#eff7f4', 'accent': '#7fd1b9', 'homeBg': '#f2f8f6', 'homeInk': '#0f2b2a'},
    build: (c) {
      const w = 180.0, h = 150.0;
      final o = _at(90, 134, w, h);
      Widget ring(String part) => Positioned.fill(child: Part(part, origin: o, child: _layer(w, h, [SvgShape.ellipse(90, 134, 30, 9, stroke: c.accent, width: 2)])));
      final art = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          ring('cr-ring1'),
          ring('cr-ring2'),
          Positioned.fill(
              child: Part('cr-cup',
                  origin: o, child: _layer(w, h, [SvgShape.ellipse(90, 134, 30, 9, fill: cmix(c.bg, .5, _black), stroke: c.ink.withValues(alpha: .35), width: 1.5)]))),
          Positioned(left: 48, top: 20, child: Part('cr-mark', origin: Alignment.bottomCenter, child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cr', size: 48, gap: 22);
    },
    intro: (c) {
      Tk ripple(String part, num delay) => Tk(
          part,
          const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
            Kf(o: .7, t: Tf(s: 1.3), off: .2, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 2.6), off: 1),
          ],
          dur: 720,
          ease: Ease.linear,
          delay: delay);
      return [
        Tk('cr-cup', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out),
        ripple('cr-ring1', 80),
        ripple('cr-ring2', 240),
        Tk('cr-mark', const [Kf(o: 0, t: Tf(y: 26, s: .9)), Kf(o: 1, t: Tf())], dur: 520, ease: _quiet, delay: 200),
        ..._nameIn('cr', 480),
      ];
    },
  ),

  // 5 — Yardage -----------------------------------------------------------------
  SplashDef(
    id: 'spt-yardage',
    cat: 'sports',
    sub: 'golf',
    name: 'Yardage',
    line: 'A yardage rule slides out tick by tick under the logo and a small marker comes to rest on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Carrymark', 'tagline': 'Know the distance to every pin', 'mark': 'pin', 'bg': '#1a2a1c', 'ink': '#f3f6ec', 'accent': '#d8e07a', 'homeBg': '#f6f8f1', 'homeInk': '#1a2a1c'},
    build: (c) {
      const n = 25, w = 240.0;
      final ticks = [
        for (var i = 0; i < n; i++)
          if (i % 6 == 0)
            SvgShape.rect(toFixed(toFixed(i * w / (n - 1)) - 1), 0, 2, 20, rx: 1, fill: c.accent)
          else
            SvgShape.rect(toFixed(toFixed(i * w / (n - 1)) - 1), 8, 2, 12, rx: 1, fill: c.ink.withValues(alpha: .45)),
      ];
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('yd-mark', child: c.mark(size: 80, color: c.ink)),
        const SizedBox(height: 26),
        SizedBox(
          width: w,
          height: 34,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, bottom: 0, width: w, height: 20, child: Part('yd-rule', child: _layer(w, 20, ticks))),
            // left = 18 × 240 / 24 − 7 = 173.0
            Positioned(
                left: toFixed(18 * w / (n - 1) - 7),
                top: 0,
                width: 14,
                height: 10,
                child: Part('yd-marker', child: _layer(14, 10, [SvgShape.path('M0 0h14L7 10z', fill: c.accent)]))),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'yd', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('yd-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: _quiet),
      // The rule slides out from the left: the clip opens as it travels in.
      Tk('yd-rule', [Kf(clip: ClipInset.pct(0, 1, 0, 0), t: const Tf(x: -24)), Kf(clip: ClipInset.pct(0, 0, 0, 0), t: const Tf())], dur: 560, ease: Ease.inOut, delay: 80),
      Tk('yd-marker', const [Kf(o: 0, t: Tf(x: -150)), Kf(o: 1, t: Tf())], dur: 600, ease: _quiet, delay: 180),
      ..._nameIn('yd', 480),
    ],
  ),

  // 6 — Slow Glide --------------------------------------------------------------
  SplashDef(
    id: 'spt-slow-glide',
    cat: 'sports',
    sub: 'golf',
    name: 'Slow Glide',
    line: 'A thin horizon line opens from the centre and the logo glides up 12 px above it on a long, quiet ease.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Roughmoor', 'tagline': 'A members’ club, in your pocket', 'mark': 'monogram', 'bg': '#22261f', 'ink': '#f4f1e8', 'accent': '#c9b37e', 'homeBg': '#f8f6f0', 'homeInk': '#22261f'},
    build: (c) {
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('sg-mark', child: c.mark(size: 84, color: c.accent)),
        const SizedBox(height: 22),
        Part('sg-line',
            child: SizedBox(
                width: 120,
                height: 1.5,
                child: DecoratedBox(decoration: BoxDecoration(color: c.accent.withValues(alpha: .7), borderRadius: BorderRadius.circular(1))))),
      ]);
      return _col(c, art, pre: 'sg', size: 50, gap: 24);
    },
    intro: (c) => [
      Tk('sg-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 560, ease: _quiet),
      Tk('sg-mark', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 760, ease: _quiet, delay: 60),
      ..._nameIn('sg', 420, 420),
    ],
  ),

  // ===================== CYCLING ===============================================

  // 7 — Route Draw --------------------------------------------------------------
  SplashDef(
    id: 'spt-route-draw',
    cat: 'sports',
    sub: 'cycling',
    name: 'Route Draw',
    line: 'A winding ride route draws on from a start dot and ends right under the logo; the week’s distance follows the name.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Lanewind', 'tagline': 'Routes worth riding, saved', 'mark': 'pin', 'sale': '82 km this week', 'bg': '#fbf3e8', 'ink': '#2a1a10', 'accent': '#e2622b', 'homeBg': '#fffaf4', 'homeInk': '#2a1a10'},
    build: (c) {
      const w = 280.0, h = 190.0;
      final art = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('rd-route',
                  builder: (_, v) => _layer(w, h, [SvgShape.path('M18 172C60 176 66 132 104 140S150 182 186 160 172 112 140 108', stroke: c.accent, width: 5)], v.draw))),
          Positioned.fill(child: Part('rd-start', origin: _at(18, 172, w, h), child: _layer(w, h, [SvgShape.circle(18, 172, 6, fill: c.bg, stroke: c.accent, width: 3)]))),
          Positioned.fill(child: Part('rd-end', origin: _at(140, 108, w, h), child: _layer(w, h, [SvgShape.circle(140, 108, 7, fill: c.accent)]))),
          Positioned(left: 104, top: 20, child: Part('rd-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rd', font: 'grotesk', size: 46, gap: 18, after: _chip(c, 'rd'));
    },
    intro: (c) => [
      Tk('rd-start', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out),
      _draw('rd-route', 60, 620, _steady),
      Tk('rd-end', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 600),
      Tk('rd-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 440),
      ..._nameIn('rd', 520, 340),
      _fadeUp('rd-chip', 680, 280, 6),
    ],
  ),

  // 8 — Elevation ---------------------------------------------------------------
  SplashDef(
    id: 'spt-elevation',
    cat: 'sports',
    sub: 'cycling',
    name: 'Elevation',
    line: 'The outline of a climb’s elevation draws left to right, then fills up from below with the accent; the logo sits above.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Climbline', 'tagline': 'Every climb, mapped and timed', 'mark': 'monogram', 'bg': '#13202e', 'ink': '#eef3f8', 'accent': '#f08a3c', 'homeBg': '#f4f7fa', 'homeInk': '#13202e'},
    build: (c) {
      const top = 'M0 92L30 80 52 84 80 60 104 66 132 34 156 44 178 22 204 40 228 52 252 46 280 70';
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('el-mark', child: c.mark(size: 76, color: c.ink)),
        const SizedBox(height: 18),
        SizedBox(
          width: 280,
          height: 100,
          child: Stack(clipBehavior: Clip.none, children: [
            // The fill's clip is on its fill-box (x 0–280, y 22–100).
            svgFillBox(const Rect.fromLTWH(0, 22, 280, 78), [SvgShape.path('${top}V100H0z', fill: c.accent.withValues(alpha: .3))], part: 'el-fill'),
            Positioned.fill(child: Part.builder('el-line', builder: (_, v) => _layer(280, 100, [SvgShape.path(top, stroke: c.accent, width: 3.5)], v.draw))),
            // No stroke-linecap: SVG's butt ends.
            Positioned.fill(
                child: Part('el-base', child: _layer(280, 100, [SvgShape.path('M0 100H280', stroke: c.ink.withValues(alpha: .25), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'el', font: 'grotesk', size: 46, gap: 24);
    },
    intro: (c) => [
      Tk('el-base', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out),
      _draw('el-line', 40, 560, _steady),
      Tk('el-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.out, delay: 460),
      Tk('el-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 300),
      ..._nameIn('el', 520, 340),
    ],
  ),

  // 9 — Wheel Wipe --------------------------------------------------------------
  SplashDef(
    id: 'spt-wheel-wipe',
    cat: 'sports',
    sub: 'cycling',
    name: 'Wheel Wipe',
    line: 'A tyre ring draws round once while a sweep follows it like a turning wheel, revealing the logo inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rimturn', 'tagline': 'Rides, routes and your club', 'mark': 'monogram', 'bg': '#f2f4ef', 'ink': '#1b2420', 'accent': '#2f9e6e', 'homeBg': '#fafbf8', 'homeInk': '#1b2420'},
    build: (c) {
      String f(double v) => v.toStringAsFixed(1);
      final spokeColour = c.accent.withValues(alpha: .25);
      final spokes = [
        for (var i = 0; i < 8; i++)
          SvgShape.path('M80 80L${f(80 + math.sin(i * math.pi / 4) * 62)} ${f(80 - math.cos(i * math.pi / 4) * 62)}',
              stroke: spokeColour, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ];
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ww-disc',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.accent, .14, c.bg)),
                  child: Stack(children: [
                    Positioned.fill(child: _layer(160, 160, spokes)),
                    Center(child: c.mark(size: 76, color: c.ink)),
                  ]),
                )),
          ),
          // pathLength 1, rotate(-90 80 80): draws on from 12 o'clock; no
          // stroke-linecap, so butt ends.
          Positioned.fill(
              child: Part.builder('ww-tyre',
                  builder: (_, v) => _layer(160, 160, [SvgShape.circle(80, 80, 77, stroke: c.accent, width: 6, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter)], v.draw))),
        ]),
      );
      return _col(c, art, pre: 'ww', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('ww-tyre', 0, 640, Ease.inOut),
      Tk('ww-disc', [for (var i = 0; i <= 16; i++) Kf(clip: _sweep(i / 16), off: i / 16)], dur: 640, ease: Ease.inOut),
      Tk('ww-disc', const [Kf(t: Tf(rot: -60)), Kf(t: Tf(rot: 0))], dur: 760, ease: _steady),
      ..._nameIn('ww', 520, 340),
    ],
  ),

  // 10 — Pack Dots --------------------------------------------------------------
  SplashDef(
    id: 'spt-pack-dots',
    cat: 'sports',
    sub: 'cycling',
    name: 'Pack Dots',
    line: 'A line of five dots rolls in from the left like a riding group, gathers in the middle and becomes the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Paceling', 'tagline': 'Group rides, planned together', 'mark': 'monogram', 'bg': '#241a2e', 'ink': '#f5f0fa', 'accent': '#ffb35c', 'homeBg': '#faf7fc', 'homeInk': '#241a2e'},
    build: (c) {
      final art = SizedBox(
        width: 92,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 5; i++)
            Positioned(
                left: 39,
                top: 39,
                width: 14,
                height: 14,
                child: Part('pd-dot$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
          Positioned.fill(child: Part('pd-mark', child: c.mark(size: 92, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pd', font: 'grotesk', size: 48, gap: 28);
    },
    intro: (c) => [
      // Each dot: in from the left to its place in the line, then into the
      // middle, shrinking as the mark takes over. One track per property.
      for (var i = 0; i < 5; i++)
        Tk(
            'pd-dot$i',
            [
              Kf(t: Tf(x: (i - 2) * 26.0 - 150, s: 1), off: 0, ease: _steady),
              Kf(t: Tf(x: (i - 2) * 26.0, s: 1), off: .55, ease: Ease.out),
              const Kf(t: Tf(x: 0, s: .6), off: 1),
            ],
            dur: 680,
            ease: Ease.linear,
            delay: (4 - i) * 40),
      for (var i = 0; i < 5; i++)
        Tk(
            'pd-dot$i',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .25),
              Kf(o: 1, off: .72, ease: Ease.exit),
              Kf(o: 0, off: 1),
            ],
            dur: 720,
            ease: Ease.linear,
            delay: (4 - i) * 40),
      Tk('pd-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 520),
      ..._nameIn('pd', 560, 340),
    ],
  ),
];
