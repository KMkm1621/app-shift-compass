// Weather splashes A (variants/wea-a.js) — forecast, radar & rain.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Weather is calm: a morning sky, quiet data. A number shown here is the app's
// sample value (`sale`), never a live reading; rain passes once and nothing
// loops, flashes or shakes. Every object is drawn flat in the args colours.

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

// ---- Local helpers (the wea-a.js helpers) ---------------------------------------

/// wea-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// wea-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// wea-a.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for sky tints.
const Curve _calm = Cubic(.45, 0, .25, 1);

const _white = Color(0xFFFFFFFF);

TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Color? tagColor}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(tagColor ?? c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// The leading number of a sample value ("21°" → "21"), else the value.
String _num(String? v) => RegExp(r'-?\d+(?:[.,]\d+)?').firstMatch(v ?? '')?.group(0) ?? (v ?? '');

/// 136 × 76.
const _cloudPath = 'M30 76A30 30 0 0 1 26 16.3 36 36 0 0 1 92 14 26 26 0 0 1 112 76Z';

/// An SVG drawn 1:1 into a [w] × [h] box (viewBox = the box), overflow visible.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw);

Widget _disc(double size, Color color, {List<BoxShadow>? shadow}) =>
    SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow)));

final List<SplashDef> weatherA = [
  // ===================== FORECAST =============================================

  // 1 — Sky Dawn ---------------------------------------------------------------
  SplashDef(
    id: 'wea-sky-dawn',
    cat: 'weather',
    sub: 'forecast',
    name: 'Sky Dawn',
    line: 'The night sky warms to a morning blue while a sun disc rises 40 px; the name fades in under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Daybreaker',
      'tagline': 'The morning, forecast',
      'mark': 'sun',
      'bg': '#1c2547',
      'ink': '#fff8ee',
      'accent': '#ffc96b',
      'homeBg': '#f3f6fb',
      'homeInk': '#1c2547',
    },
    build: (c) {
      // The day tint is mixed from the app's own night colour and accent.
      final day = CssBackground([
        CssLinearLayer(180, [
          cmix(c.bg, .62, const Color(0xFF7FB2EC)),
          cmix(c.bg, .56, const Color(0xFF8DBBEE)),
          cmix(c.bg, .42, const Color(0xFFEAA98C)),
        ], const [0, .58, 1]),
      ]);
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 10,
            top: 10,
            child: Part('sy-sun', child: _disc(76, c.accent, shadow: [cssShadow(0, 0, 48, c.accent.withValues(alpha: .4), spread: 10)])),
          ),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: Part('sy-day', child: day)),
        // The tagline reads on the day tint, not on the night bg: full ink.
        _col(c, art, pre: 'sy', size: 50, gap: 34, tagColor: c.ink),
      ]);
    },
    intro: (c) => [
      Tk('sy-day', const [Kf(o: 0), Kf(o: 1)], dur: 860, ease: _calm),
      Tk('sy-sun', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 720, ease: Ease.out, delay: 60),
      Tk('sy-word', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 420),
      _fadeIn('sy-tag', 520, 340),
    ],
  ),

  // 2 — Cloud Part -------------------------------------------------------------
  SplashDef(
    id: 'wea-cloud-part',
    cat: 'weather',
    sub: 'forecast',
    name: 'Cloud Part',
    line: 'Two clouds drift in together, then slide apart to the sides and reveal the logo between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Cloudgap',
      'tagline': 'Clear spells, called early',
      'mark': 'sun',
      'bg': '#d6e6f5',
      'ink': '#14304d',
      'accent': '#d98a12',
      'homeBg': '#f4f8fc',
      'homeInk': '#14304d',
    },
    build: (c) {
      Widget cloud(String cls, double x, bool flip, Color fill) {
        final svg = _svg(136, 76, [SvgShape.path(_cloudPath, fill: fill)]);
        return Positioned(
          left: x,
          top: 34,
          width: 136,
          height: 76,
          child: Part(cls, child: flip ? Transform.flip(flipX: true, child: svg) : svg),
        );
      }

      final art = SizedBox(
        width: 280,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 98, top: 14, child: Part('cp-mark', child: c.mark(size: 84, color: c.accent))),
          cloud('cp-r', 106, true, cmix(_white, .72, c.bg)),
          cloud('cp-l', 38, false, _white),
        ]),
      );
      return _col(c, art, pre: 'cp', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('cp-l', 0, 220),
      _fadeIn('cp-r', 40, 220),
      Tk('cp-l', const [Kf(t: Tf()), Kf(t: Tf(x: -60))], dur: 620, ease: Ease.inOut, delay: 180),
      Tk('cp-r', const [Kf(t: Tf()), Kf(t: Tf(x: 60))], dur: 620, ease: Ease.inOut, delay: 200),
      Tk('cp-mark', const [Kf(o: 0, t: Tf(s: .88)), Kf(o: 1, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 320),
      ..._nameIn('cp', 480),
    ],
  ),

  // 3 — Hourly Ribbon ----------------------------------------------------------
  SplashDef(
    id: 'wea-hourly-ribbon',
    cat: 'weather',
    sub: 'forecast',
    name: 'Hourly Ribbon',
    line: 'A line draws across six hour ticks while a temperature dot rides along it to the last hour.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Hourwise',
      'tagline': 'Every hour, ahead of time',
      'mark': 'sun',
      'bg': '#0f2b3d',
      'ink': '#eef7fb',
      'accent': '#ffb86b',
      'homeBg': '#f2f7fa',
      'homeInk': '#0f2b3d',
      'sale': '21°',
    },
    build: (c) {
      final tickC = c.ink.withValues(alpha: .45);
      final art = SizedBox(
        width: 280,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('hr-line',
                builder: (_, v) => _svg(280, 84, [
                      SvgShape.path('M10 60H270', stroke: c.ink.withValues(alpha: .55), width: 3, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1),
                    ])),
          ),
          for (var i = 0; i < 6; i++)
            Positioned.fill(
              child: Part('hr-tick$i', child: _svg(280, 84, [SvgShape.path('M${10 + i * 52} 50V70', stroke: tickC, width: 2.5)])),
            ),
          Positioned(
            left: 2,
            top: 52,
            width: 16,
            height: 16,
            child: Part('hr-dot',
                child: Stack(clipBehavior: Clip.none, children: [
                  _disc(16, c.accent, shadow: [BoxShadow(color: c.accent.withValues(alpha: .26), spreadRadius: 5)]),
                  Positioned(
                    right: -4,
                    bottom: 26,
                    child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 20, weight: FontWeight.w700, color: c.accent, height: 1)),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'hr', font: 'grotesk', size: 46, gap: 34);
    },
    intro: (c) {
      // Line and dot share one pace: constant to 230 px, then ease to the end.
      const dur = 640, d0 = 40, k = .85, run = 230 / 260;
      double at(double p) => d0 + (p <= run ? dur * k * (p / run) : dur * k + dur * (1 - k) * ((p - run) / (1 - run)));
      return [
        Tk('hr-line', const [
          Kf(v: 1.02, off: 0),
          Kf(v: 1 - run, off: k, ease: Ease.out),
          Kf(v: 0, off: 1),
        ], dur: dur, ease: Ease.linear, delay: d0),
        for (var i = 0; i < 6; i++) Tk('hr-tick$i', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: jsRound(at(i / 5))),
        _fadeIn('hr-dot', d0, 160),
        Tk('hr-dot', const [
          Kf(t: Tf(), off: 0),
          Kf(t: Tf(x: 230), off: k, ease: Ease.out),
          Kf(t: Tf(x: 260), off: 1),
        ], dur: dur, ease: Ease.linear, delay: d0),
        ..._nameIn('hr', 460),
      ];
    },
  ),

  // 4 — Ombre Settle -----------------------------------------------------------
  SplashDef(
    id: 'wea-ombre-settle',
    cat: 'weather',
    sub: 'forecast',
    name: 'Ombre Settle',
    line: 'A tall sky-gradient band grows from 90 % to full size while its colour warms from cool to golden.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Skytone',
      'tagline': 'Today, in one colour',
      'mark': 'sun',
      'bg': '#f6f1ea',
      'ink': '#2a2433',
      'accent': '#e27c52',
      'homeBg': '#fbf8f4',
      'homeInk': '#2a2433',
    },
    build: (c) {
      final art = Part('om-band',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(68),
            child: SizedBox(
              width: 136,
              height: 204,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: CssBackground([
                    CssLinearLayer(180, [cmix(c.accent, .18, const Color(0xFF5F8FD0)), cmix(c.accent, .30, const Color(0xFFC9DAF0))], const [0, 1]),
                  ]),
                ),
                Positioned.fill(
                  child: Part('om-warm',
                      child: CssBackground([
                        CssLinearLayer(180, [c.accent, cmix(c.accent, .4, const Color(0xFFFFE3B8))], const [0, 1]),
                      ])),
                ),
                Positioned(left: 38, top: 40, child: Part('om-mark', child: c.mark(size: 60, color: _white))),
              ]),
            ),
          ));
      return _col(c, art, pre: 'om', size: 50, gap: 30);
    },
    intro: (c) => [
      Tk('om-band', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 680, ease: Ease.out),
      Tk('om-warm', const [Kf(o: 0), Kf(o: 1)], dur: 620, ease: _calm, delay: 200),
      Tk('om-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 300),
      ..._nameIn('om', 460),
    ],
  ),

  // 5 — Degree Ring ------------------------------------------------------------
  SplashDef(
    id: 'wea-degree-ring',
    cat: 'weather',
    sub: 'forecast',
    name: 'Degree Ring',
    line: 'A small degree circle draws on, and the temperature beside it fades in large; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Degreely',
      'tagline': 'A calm look at the day',
      'mark': 'sun',
      'bg': '#fbf3e6',
      'ink': '#1d2a3a',
      'accent': '#d4572c',
      'homeBg': '#fdf9f3',
      'homeInk': '#1d2a3a',
      'sale': '19°',
    },
    build: (c) {
      final art = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Part('dg-num', child: Line(_num(c.a.sale), SplashFonts.display(size: 108, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.04))),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Part.builder('dg-ring',
              builder: (_, v) => _svg(32, 32, [SvgShape.circle(16, 16, 11, stroke: c.accent, width: 6, start: -90)], draw: v.draw)),
        ),
      ]);
      return _col(c, art, pre: 'dg', size: 44, gap: 22);
    },
    intro: (c) => [
      Moves.draw('dg-ring', 0, 460, Ease.out),
      Tk('dg-num', const [Kf(o: 0, blur: 6), Kf(o: 1, blur: 0)], dur: 480, ease: Ease.out, delay: 160),
      ..._nameIn('dg', 440),
    ],
  ),

  // 6 — Icon Morph -------------------------------------------------------------
  SplashDef(
    id: 'wea-icon-morph',
    cat: 'weather',
    sub: 'forecast',
    name: 'Icon Morph',
    line: 'A sun shows its rays, the rays draw back in, a cloud drifts over it and the pair settles as one icon.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Sunshift',
      'tagline': 'Sun, cloud, the next hour',
      'mark': 'cloud',
      'bg': '#2c4a7a',
      'ink': '#ffffff',
      'accent': '#ffd166',
      'homeBg': '#f1f5fb',
      'homeInk': '#1d3357',
    },
    build: (c) {
      final rays = [
        for (var i = 0; i < 8; i++)
          () {
            final a = (i / 8) * math.pi * 2;
            return SvgShape.path(
                'M${toFixed(62 + math.cos(a) * 40, 1)} ${toFixed(56 + math.sin(a) * 40, 1)}L${toFixed(62 + math.cos(a) * 52, 1)} ${toFixed(56 + math.sin(a) * 52, 1)}',
                stroke: c.accent,
                width: 7);
          }(),
      ];
      final icon = Part('im-icon',
          child: SizedBox(
            width: 184,
            height: 136,
            child: Stack(clipBehavior: Clip.none, children: [
              // transform-origin: 62px 56px (the sun's centre).
              Positioned.fill(child: Part('im-rays', origin: const Alignment(62 / 184 * 2 - 1, 56 / 136 * 2 - 1), child: _svg(184, 136, rays))),
              Positioned(left: 30, top: 24, child: Part('im-sun', child: _disc(64, c.accent))),
              Positioned(left: 44, top: 56, width: 136, height: 76, child: Part('im-cloud', child: _svg(136, 76, [SvgShape.path(_cloudPath, fill: c.ink)]))),
            ]),
          ));
      // `margin-left: -26px`: the column sees a 158 px item, the box sits 26 px
      // left of it.
      final art = SizedBox(
        width: 158,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [Positioned(left: -26, top: 0, width: 184, height: 136, child: icon)]),
      );
      return _col(c, art, pre: 'im', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('im-sun', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out),
      // Rays: out, hold a beat, then draw back into the disc (one track).
      Tk('im-rays', const [
        Kf(o: 0, t: Tf(s: .8), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .4, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: .55, ease: Ease.inOut),
        Kf(o: 0, t: Tf(s: .6), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 40),
      Tk('im-cloud', const [Kf(o: 0, t: Tf(x: 28)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 340),
      // The pair settles as one icon.
      Tk('im-icon', const [Kf(t: Tf(s: 1.06)), Kf(t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 520),
      ..._nameIn('im', 500),
    ],
  ),

  // 7 — Horizon Line -----------------------------------------------------------
  SplashDef(
    id: 'wea-horizon-line',
    cat: 'weather',
    sub: 'forecast',
    name: 'Horizon Line',
    line: 'A horizon draws left to right, then a warm sky tint and the top of the sun wipe upward from it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Farview',
      'tagline': 'See the week coming',
      'mark': 'sun',
      'bg': '#f2ece3',
      'ink': '#26313b',
      'accent': '#e07b4f',
      'homeBg': '#faf7f2',
      'homeInk': '#26313b',
    },
    build: (c) {
      final art = SizedBox(
        width: 300,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 300,
            height: 130,
            child: Part('hz-sky',
                child: ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      child: RadialGlow(
                        size: const Size(.5, 1),
                        at: const Offset(.5, 1),
                        colors: [cmix(c.accent, .46, c.bg), cmix(c.accent, .18, c.bg), c.bg],
                        stops: const [0, .55, 1],
                      ),
                    ),
                    Positioned(left: 118, top: 98, child: _disc(64, c.accent)),
                  ]),
                )),
          ),
          Positioned.fill(
            child: Part.builder('hz-line', builder: (_, v) => _svg(300, 132, [SvgShape.path('M4 130H296', stroke: c.ink, width: 3)], draw: v.draw)),
          ),
        ]),
      );
      return _col(c, art, pre: 'hz', size: 50, gap: 32);
    },
    intro: (c) => [
      Moves.draw('hz-line', 0, 520, Ease.inOut),
      Tk('hz-sky', const [
        Kf(clip: ClipInset(Len.pct(1), Len(0), Len(0), Len(0))),
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
      ], dur: 560, ease: Ease.out, delay: 300),
      ..._nameIn('hz', 460),
    ],
  ),

  // ===================== RADAR & RAIN =========================================

  // 8 — Radar Sweep ------------------------------------------------------------
  SplashDef(
    id: 'wea-radar-sweep',
    cat: 'weather',
    sub: 'radar',
    name: 'Radar Sweep',
    line: 'A sweep arm turns once around a round scope, and three soft rain patches appear as it passes them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Rainscan',
      'tagline': 'Rain, minute by minute',
      'mark': 'cloud',
      'bg': '#0a1d22',
      'ink': '#e6faf4',
      'accent': '#3ccf9e',
      'homeBg': '#f2f8f6',
      'homeInk': '#0a1d22',
    },
    build: (c) {
      final grid = c.ink.withValues(alpha: .2);
      final blobFill = [c.accent.withValues(alpha: .8), c.accent.withValues(alpha: .3), c.accent.withValues(alpha: 0)];
      // The patches' turn (`rotate(t)`) is part of their transform track.
      final blobs = [
        for (var i = 0; i < _blobs.length; i++)
          () {
            final (deg, r, w, h, _) = _blobs[i];
            final a = deg * math.pi / 180, x = 105 + math.sin(a) * r, y = 105 - math.cos(a) * r;
            return Positioned(
              left: toFixed(x - w / 2, 1),
              top: toFixed(y - h / 2, 1),
              width: w,
              height: h,
              child: Part('rd-blob$i', child: RadialGlow(colors: blobFill, stops: const [0, .6, 1])),
            );
          }(),
      ];
      final art = SizedBox(
        width: 210,
        height: 210,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('rd-scope',
                child: _svg(210, 210, [
                  for (final r in const [100.0, 66.0, 33.0]) SvgShape.circle(105, 105, r, stroke: grid, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.path('M105 5V205M5 105H205', stroke: grid, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          ...blobs,
          Positioned.fill(
            child: Part('rd-arm',
                child: _svg(210, 210, [
                  SvgShape.path('M105 105L40.7 28.4A100 100 0 0 1 105 5Z',
                      gradient: SvgGradient([c.accent.withValues(alpha: 0), c.accent.withValues(alpha: .34)], stops: const [0, 1], x1: 40, y1: 40, x2: 105, y2: 30, userSpace: true)),
                  SvgShape.path('M105 105V5', stroke: c.accent, width: 2.5),
                ])),
          ),
          Positioned(left: 100, top: 100, child: Part('rd-hub', child: _disc(10, c.accent))),
        ]),
      );
      return _col(c, art, pre: 'rd', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      // One turn: constant speed to 300°, then eased to rest at 12 o'clock.
      const d0 = 80, dur = 820, k = .8;
      double at(double deg) => d0 + dur * k * (deg / 300);
      return [
        _fadeIn('rd-scope', 0, 300),
        Tk('rd-hub', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 20),
        _fadeIn('rd-arm', d0, 140),
        Tk('rd-arm', const [
          Kf(t: Tf(rot: 0), off: 0),
          Kf(t: Tf(rot: 300), off: k, ease: Ease.out),
          Kf(t: Tf(rot: 360), off: 1),
        ], dur: dur, ease: Ease.linear, delay: d0),
        for (var i = 0; i < _blobs.length; i++)
          Tk('rd-blob$i', [Kf(o: 0, t: Tf(rot: _blobs[i].$5, s: .7)), Kf(o: 1, t: Tf(rot: _blobs[i].$5, s: 1))],
              dur: 300, ease: Ease.out, delay: jsRound(at(_blobs[i].$1))),
        ..._nameIn('rd', 500),
      ];
    },
  ),

  // 9 — Drop Ripple ------------------------------------------------------------
  SplashDef(
    id: 'wea-drop-ripple',
    cat: 'weather',
    sub: 'radar',
    name: 'Drop Ripple',
    line: 'One raindrop falls and lands; two rings spread from where it hit and settle around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Dropwise',
      'tagline': 'Know when the rain starts',
      'mark': 'cloud',
      'bg': '#e6f0f3',
      'ink': '#16303d',
      'accent': '#2a7db0',
      'homeBg': '#f5f9fa',
      'homeInk': '#16303d',
    },
    build: (c) {
      Widget ring(String cls, double s, double w) => Positioned(
            left: 110 - s / 2,
            top: 110 - s / 2,
            width: s,
            height: s,
            child: Part(cls, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: w)))),
          );
      final art = SizedBox(
        width: 220,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          ring('dp-r2', 212, 1.5),
          ring('dp-r1', 142, 2.5),
          Positioned(
            left: 99,
            top: 84,
            width: 22,
            height: 30,
            child: Part('dp-drop', child: _svg(22, 30, [SvgShape.path('M11 0C15 8 22 14 22 20A11 11 0 0 1 0 20C0 14 7 8 11 0Z', fill: c.accent)])),
          ),
          Positioned(left: 72, top: 72, child: Part('dp-mark', child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'dp', size: 48, gap: 26);
    },
    intro: (c) => [
      // The drop falls (gravity), lands on the centre and is gone (one track).
      Tk('dp-drop', const [
        Kf(o: 0, t: Tf(y: -120), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -104), off: .16, ease: Cubic(.45, 0, .8, .5)),
        Kf(o: 1, t: Tf(y: 0, s: 1), off: .8, ease: Ease.out),
        Kf(o: 0, t: Tf(y: 4, sx: 1.3, sy: .5), off: 1),
      ], dur: 380, ease: Ease.linear),
      for (final (s, d, o) in const [('dp-r1', 290, .6), ('dp-r2', 370, .32)]) ...[
        Tk(s, const [Kf(t: Tf(s: .12)), Kf(t: Tf(s: 1))], dur: 620, ease: Ease.out, delay: d),
        Tk(s, [const Kf(o: 0), Kf(o: o)], dur: 300, ease: Ease.out, delay: d),
      ],
      Tk('dp-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 340),
      ..._nameIn('dp', 500),
    ],
  ),

  // 10 — Rain Streaks ----------------------------------------------------------
  SplashDef(
    id: 'wea-rain-streaks',
    cat: 'weather',
    sub: 'radar',
    name: 'Rain Streaks',
    line: 'Seven slanted rain streaks fall into place one after another above the name, and hold there as a small shower.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Drizzly',
      'tagline': 'Showers, timed to the minute',
      'mark': 'cloud',
      'bg': '#1b2232',
      'ink': '#f0f3fa',
      'accent': '#86b4ff',
      'homeBg': '#f3f5fa',
      'homeInk': '#1b2232',
    },
    build: (c) {
      final streak = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(1.5),
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accent.withValues(alpha: 0), c.accent]),
        ),
      );
      // A 200 × 92 box above the name: a band of slanted streaks.
      final art = SizedBox(
        width: 200,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _streaks.length; i++)
            Positioned(
              left: _streaks[i].$1,
              top: _streaks[i].$2,
              width: 3,
              height: _streaks[i].$3,
              child: Transform.rotate(angle: 18 * math.pi / 180, child: Part('rs-s$i', child: streak)),
            ),
        ]),
      );
      return _col(c, art, pre: 'rs', size: 54, gap: 26);
    },
    intro: (c) {
      const order = [2, 0, 4, 1, 5, 3, 6];
      return [
        // Each streak falls along its slant and slows into place (one track).
        for (var i = 0; i < _streaks.length; i++)
          Tk('rs-s$i', const [Kf(o: 0, t: Tf(y: -64)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: order[i] * 42),
        ..._nameIn('rs', 440),
      ];
    },
  ),
];

/// Radar patches: [angle clockwise from 12 o'clock, distance, w, h, turn].
const List<(double, double, double, double, double)> _blobs = [(62, 52, 50, 34, 20), (158, 60, 40, 30, -30), (246, 44, 56, 36, 10)];

/// Rain streaks: [x, y, length] inside a 200 × 92 box above the name,
/// alternately high and low, centred on the box.
const List<(double, double, double)> _streaks = [(21, 30, 44), (47, 6, 52), (73, 34, 40), (99, 8, 56), (125, 30, 46), (151, 4, 52), (177, 28, 42)];
