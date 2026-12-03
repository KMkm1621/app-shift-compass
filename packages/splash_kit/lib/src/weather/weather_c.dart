// Weather splashes C (variants/wea-c.js) — air quality, surf & tides, snow &
// mountains. Calm sky and quiet data: 600–850 ms intros, no loops. A number
// on a splash is the app's sample value from `sale`, shown as decoration.
// Every colour is the app's accent, ink or background (or a mix of them).
// Frame 0 is background only, the name lands last and holds still.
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

// ---- Local helpers (the wea-c.js helpers) ------------------------------------

/// wea-c.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// wea-c.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// wea-c.js `blurIn` (dy 8, blur 5px).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy, 5);

/// wea-c.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 340), _fadeUp('$pre-tag', d + 90, 280, 6)];

/// wea-c.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font]
/// '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) {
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

/// wea-c.js `curve(f, x0, x1, step)`: a sampled curve as an SVG polyline
/// path, f(x) → y over [x0, x1] — the same samples and the same
/// `toFixed(1)` numbers, so the `d` string is identical.
String _curve(double Function(double) f, double x0, double x1, [double step = 3]) {
  final pts = <String>[];
  for (var x = x0; x <= x1 + .01; x += step) {
    pts.add('${x.toStringAsFixed(1)} ${f(x).toStringAsFixed(1)}');
  }
  return 'M${pts.join(' L')}';
}

/// A full-box SVG of [w] × [h] (viewBox the same, overflow visible).
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// A drawn-on SVG element: one part over the whole [w] × [h] box.
Widget _drawn(String part, double w, double h, SvgShape shape) =>
    Positioned.fill(child: Part.builder(part, builder: (_, v) => _svg(w, h, [shape], draw: v.draw)));

/// Swell Line's wave: y(x) = 70 − 22·cos(2π(x − 140)/140).
double _swellY(double x) => 70 - 22 * math.cos((2 * math.pi * (x - 140)) / 140);

// Peak Draw's snowcap polygon. Its clip-path's reference box is the SVG
// element's stroke box (`border-box` → stroke-box in Chrome): the points'
// box (103.4–148.6 × 30–66) out by half the 2 px round-joined stroke.
const Rect _capBox = Rect.fromLTRB(102.4, 29, 149.6, 67);

// Barrel Curl's body: the path's box (no stroke) is x 6–194, y 18–150.
const Rect _bodyBox = Rect.fromLTRB(6, 18, 194, 150);

final List<SplashDef> weatherC = [
  // ===================== AIR QUALITY ==========================================

  // 1 — Wind Wisp --------------------------------------------------------------
  SplashDef(
    id: 'wea-wind-wisp',
    cat: 'weather',
    sub: 'airquality',
    name: 'Wind Wisp',
    line: 'A soft haze hangs in the air; three curled wind strokes draw across it and carry it away to the right.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Airwisp', 'tagline': 'Clean air, made simple', 'mark': 'leaf', 'bg': '#eaf3f6', 'ink': '#16313b', 'accent': '#2f8fa8', 'homeBg': '#f6fafb', 'homeInk': '#16313b'},
    build: (c) {
      final haze = cmix(c.ink, .16, c.bg);
      Widget blob(double x, double y, double s) => Positioned(
            left: x,
            top: y,
            width: s,
            height: s,
            child: RadialGlow(colors: [haze, haze.withValues(alpha: 0)]),
          );
      const strokes = [
        'M18 46H150C172 46 182 30 172 18C164 9 148 13 150 27',
        'M34 80H200C222 80 230 98 218 110C208 119 192 113 196 101',
        'M10 114H112C130 114 136 128 128 138',
      ];
      final art = SizedBox(
        width: 240,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ww-haze', child: Stack(clipBehavior: Clip.none, children: [blob(-10, 0, 130), blob(70, 30, 120), blob(140, -6, 120)]))),
          for (var i = 0; i < strokes.length; i++) _drawn('ww-s$i', 240, 150, SvgShape.path(strokes[i], stroke: c.accent, width: 7)),
        ]),
      );
      return _col(c, art, pre: 'ww', size: 48, gap: 30);
    },
    intro: (c) => [
      // The haze shows, then is carried off to the right (one track each).
      Tk('ww-haze', const [
        Kf(o: 0, t: Tf(x: 0), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 0), off: .22, ease: Ease.inOut),
        Kf(o: 0, t: Tf(x: 40), off: 1),
      ], dur: 780, ease: Ease.linear),
      for (var i = 0; i < 3; i++) Moves.draw('ww-s$i', 120 + i * 90, 520),
      ..._nameIn('ww', 480),
    ],
  ),

  // ===================== SURF & TIDES =========================================

  // 2 — Swell Line -------------------------------------------------------------
  SplashDef(
    id: 'wea-swell-line',
    cat: 'weather',
    sub: 'marine',
    name: 'Swell Line',
    line: 'A long swell line draws across the screen and the logo rides up its face to rest on the crest.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crestline', 'tagline': 'Swell forecasts for every break', 'mark': 'sun', 'bg': '#fbf3e8', 'ink': '#0f3550', 'accent': '#e8693c', 'homeBg': '#fffaf3', 'homeInk': '#0f3550'},
    build: (c) {
      final art = SizedBox(
        width: 280,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          _drawn('sl-back', 280, 104, SvgShape.path(_curve((x) => _swellY(x) + 14, 20, 260), stroke: c.ink, opacity: .16, width: 4)),
          _drawn('sl-wave', 280, 104, SvgShape.path(_curve(_swellY, 0, 280), stroke: c.ink, width: 6)),
          // transform-origin: 20px 40px on the 40 px mark = its bottom centre.
          Positioned(left: 120, top: 6, child: Part('sl-mark', origin: Alignment.bottomCenter, child: c.mark(size: 40, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 46, gap: 30);
    },
    intro: (c) {
      double slope(double x) => 22 * (2 * math.pi / 140) * math.sin((2 * math.pi * (x - 140)) / 140);
      // The logo rides from the trough up the face to the crest (sampled path).
      const xs = [70.0, 84.0, 98.0, 112.0, 126.0, 140.0];
      return [
        Moves.draw('sl-wave', 0, 540),
        Moves.draw('sl-back', 90, 520),
        Tk('sl-mark', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 220),
        Tk('sl-mark', [
          for (var i = 0; i < xs.length; i++)
            Kf(
              t: Tf(x: toFixed(xs[i] - 140), y: toFixed(_swellY(xs[i]) - 48), rot: toFixed(math.atan(slope(xs[i])) * 180 / math.pi * .5)),
              off: i / (xs.length - 1),
            ),
        ], dur: 560, ease: Ease.out, delay: 220),
        ..._nameIn('sl', 480),
      ];
    },
  ),

  // 3 — Tide Rise --------------------------------------------------------------
  SplashDef(
    id: 'wea-tide-rise',
    cat: 'weather',
    sub: 'marine',
    name: 'Tide Rise',
    line: 'Inside a round window the water rises with a gentle wave on top and stops at its level; the height sits above it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Tidesway', 'tagline': 'Tide times, beautifully clear', 'mark': 'wave', 'sale': '2.4 m', 'bg': '#102a43', 'ink': '#eaf4ff', 'accent': '#4fa3ff', 'homeBg': '#f3f8ff', 'homeInk': '#102a43'},
    build: (c) {
      final water = '${_curve((x) => 8 + 6 * math.sin((2 * math.pi * x) / 70), 0, 280, 3.5)} L280 100 L0 100Z';
      final art = SizedBox(
        width: 156,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          // `transform="rotate(90 78 78)"`: the ring starts at 6 o'clock.
          _drawn('tr-ring', 156, 156, SvgShape.circle(78, 78, 75, stroke: c.ink, opacity: .3, width: 3, start: 90, cap: StrokeCap.butt)),
          // The round window: `inset: 8px; border-radius: 50%; overflow: hidden`.
          Positioned(
            left: 8,
            top: 8,
            width: 140,
            height: 140,
            child: ClipOval(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 70,
                  width: 140,
                  height: 80,
                  child: Part('tr-water',
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned(left: 0, top: 0, width: 280, height: 100, child: Part('tr-wave', child: _svg(280, 100, [SvgShape.path(water, fill: c.accent)]))),
                      ])),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 40,
            child: Part('tr-val', child: Center(child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 22, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.01)))),
          ),
        ]),
      );
      return _col(c, art, pre: 'tr', size: 46, gap: 28);
    },
    intro: (c) => [
      Moves.draw('tr-ring', 0, 520, Ease.out),
      // The water rises behind the round window's clip to its level.
      Tk('tr-water', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .2), Kf(o: 1, off: 1)], dur: 680, ease: Ease.linear, delay: 60),
      Tk('tr-water', const [Kf(t: Tf(y: 76)), Kf(t: Tf())], dur: 680, ease: Ease.out, delay: 60),
      Tk('tr-wave', const [Kf(t: Tf(x: -70)), Kf(t: Tf())], dur: 760, ease: Ease.out, delay: 60),
      _fadeUp('tr-val', 360, 300, 6),
      ..._nameIn('tr', 470),
    ],
  ),

  // 4 — Set Stack --------------------------------------------------------------
  SplashDef(
    id: 'wea-set-stack',
    cat: 'weather',
    sub: 'marine',
    name: 'Set Stack',
    line: 'Three wave lines rise one after another, back to front, like a set of swells rolling in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Setwave', 'tagline': 'Read the sets before you paddle', 'mark': 'wave', 'bg': '#e6f2ec', 'ink': '#173a33', 'accent': '#1f8a70', 'homeBg': '#f5faf7', 'homeInk': '#173a33'},
    build: (c) {
      SvgShape line(double w, double y, double p, double sw) {
        final x0 = 110 - w / 2, k = (2 * math.pi) / 64;
        return SvgShape.path(_curve((x) => y - 7 * math.sin(k * (x - x0)), x0, x0 + w, 2.5), stroke: cmix(c.accent, p, c.bg), width: sw);
      }

      final art = SizedBox(
        width: 220,
        height: 118,
        child: Stack(clipBehavior: Clip.none, children: [
          _drawn('ss-w0', 220, 118, line(128, 18, .38, 7)),
          _drawn('ss-w1', 220, 118, line(160, 56, .68, 8)),
          _drawn('ss-w2', 220, 118, line(192, 96, 1, 9)),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('ss-w$i', const [Kf(o: 0, t: Tf(y: 22)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: i * 110),
        Moves.draw('ss-w$i', i * 110, 480, Ease.out),
      ],
      ..._nameIn('ss', 460),
    ],
  ),

  // 5 — Tide Clock -------------------------------------------------------------
  SplashDef(
    id: 'wea-tide-clock',
    cat: 'weather',
    sub: 'marine',
    name: 'Tide Clock',
    line: 'A half dial runs from a low-water ripple to a high-water crest; its hand turns from low to high and the tide time shows below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Halftide', 'tagline': 'Low to high, at a glance', 'mark': 'wave', 'sale': 'High 14:20', 'bg': '#24203f', 'ink': '#f1effa', 'accent': '#8fd9c8', 'homeBg': '#f7f6fc', 'homeInk': '#24203f'},
    build: (c) {
      const cx = 110.0, cy = 112.0, r = 88.0;
      const arc = 'M${cx - r} ${cy}A$r $r 0 0 1 ${cx + r} $cy';
      final ticks = [
        for (var i = 0; i < 7; i++)
          () {
            final a = math.pi - (i / 6) * math.pi;
            final x1 = toFixed(cx + math.cos(a) * (r - 14)), y1 = toFixed(cy - math.sin(a) * (r - 14));
            final x2 = toFixed(cx + math.cos(a) * (r - 22)), y2 = toFixed(cy - math.sin(a) * (r - 22));
            return SvgShape.path('M$x1 ${y1}L$x2 $y2', stroke: c.ink, opacity: .35, width: 2.5);
          }(),
      ];
      final art = SizedBox(
        width: 220,
        height: 142,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('tc-track', child: _svg(220, 142, [SvgShape.path(arc, stroke: c.ink, opacity: .18, width: 8)]))),
          Positioned.fill(
            child: Part.builder('tc-fill',
                builder: (_, v) => _svg(220, 142, [SvgShape.path(arc, stroke: c.accent, width: 8, dash: Moves.lineDash, dashOffset: v.v ?? 1.001, pathLength: 1)])),
          ),
          Positioned.fill(child: Part('tc-ticks', child: _svg(220, 142, ticks))),
          Positioned.fill(
            child: Part('tc-ends',
                child: _svg(220, 142, [
                  SvgShape.path('M12 134q5 -4 10 0t10 0', stroke: c.ink, opacity: .6, width: 3),
                  SvgShape.path('M188 140q4 -14 10 -14t10 14', stroke: c.ink, opacity: .6, width: 3),
                ])),
          ),
          // transform-origin: 3px 56px on the 6 × 58 hand.
          Positioned(
            left: cx - 3,
            top: cy - 56,
            width: 6,
            height: 58,
            child: Part('tc-hand',
                origin: const Alignment(0, 56 / 29 - 1),
                child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3)))),
          ),
          Positioned(
            left: cx - 9,
            top: cy - 9,
            width: 18,
            height: 18,
            child: Part('tc-hub', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
          ),
        ]),
      );
      return _col(
        c,
        Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 16),
          Part('tc-val', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 17, weight: FontWeight.w600, color: c.ink, height: 1, ls: .01))),
        ]),
        pre: 'tc',
        font: 'grotesk',
        size: 46,
        gap: 22,
      );
    },
    intro: (c) => [
      _fadeIn('tc-track', 0, 260),
      _fadeIn('tc-ticks', 60, 300),
      _fadeIn('tc-ends', 100, 300),
      Tk('tc-hub', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 40),
      _fadeIn('tc-hand', 60, 160),
      // Low (pointing left) to high (pointing right), easing into place.
      Tk('tc-hand', const [Kf(t: Tf(rot: -90)), Kf(t: Tf(rot: 64))], dur: 680, ease: Ease.inOut, delay: 80),
      Moves.dashMove('tc-fill', 1.001, .144, 80, 680, Ease.inOut),
      _fadeUp('tc-val', 420, 280, 6),
      ..._nameIn('tc', 470),
    ],
  ),

  // 6 — Barrel Curl ------------------------------------------------------------
  SplashDef(
    id: 'wea-barrel-curl',
    cat: 'weather',
    sub: 'marine',
    name: 'Barrel Curl',
    line: 'A breaking wave draws its face and curls its lip over; the logo settles in the hollow pocket beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Curlsurf', 'tagline': 'Find your perfect wave', 'mark': 'sun', 'bg': '#06343a', 'ink': '#e9fbf6', 'accent': '#7ee3cf', 'homeBg': '#f2fbf8', 'homeInk': '#06343a'},
    build: (c) {
      const face = 'M6 150C56 150 74 120 80 88C88 46 110 18 146 18C176 18 194 42 190 68C186 92 160 100 146 88';
      final art = SizedBox(
        width: 200,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          // The body's clip-path insets are of its own box (see [_bodyBox]).
          Positioned.fromRect(
            rect: _bodyBox,
            child: Part('bc-body',
                child: SvgPaint(viewBox: _bodyBox, shapes: [
                  SvgShape.path('M6 150C56 150 74 120 80 88C88 46 110 18 146 18C176 18 194 42 190 68L194 150Z', fill: cmix(c.accent, .16, c.bg)),
                ])),
          ),
          _drawn('bc-curl', 200, 156, SvgShape.path(face, stroke: c.accent, width: 9)),
          _drawn('bc-foam', 200, 156, SvgShape.path('M28 150H194', stroke: c.ink, opacity: .35, width: 3)),
          Positioned(left: 139, top: 40, child: Part('bc-mark', child: c.mark(size: 34, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'bc', size: 46, gap: 28);
    },
    intro: (c) => [
      Moves.draw('bc-curl', 0, 600),
      Moves.draw('bc-foam', 60, 460, Ease.out),
      Tk('bc-body', [Kf(o: 0, clip: ClipInset.pct(0, 1, 0, 0)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.inOut, delay: 60),
      Tk('bc-mark', const [Kf(o: 0, t: Tf(x: -14, y: 10, s: .85)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 420),
      ..._nameIn('bc', 500),
    ],
  ),

  // 7 — Shore Wash -------------------------------------------------------------
  SplashDef(
    id: 'wea-shore-wash',
    cat: 'weather',
    sub: 'marine',
    name: 'Shore Wash',
    line: 'A thin sheet of sea washes up the sand over the middle of the screen and slides back, leaving a lace of foam and the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Foamline', 'tagline': 'Beach days, planned', 'mark': 'wave', 'bg': '#efe3cc', 'ink': '#243640', 'accent': '#2f8ea3', 'homeBg': '#faf5ec', 'homeInk': '#243640'},
    build: (c) {
      String edge(double y, double a, double k) => _curve((x) => y + a * math.sin(k * x), 0, 420, 4);
      const white = Color(0xFFFFFFFF);
      final top = edge(14, 8, .045);
      // The sea sheet is wider than the phone (left −15, 420 wide).
      final wash = StageBox(children: [
        Positioned(
          left: -15,
          top: 300,
          width: 420,
          height: 560,
          child: Part('sw-wash',
              child: _svg(420, 560, [
                SvgShape.path('$top L420 560 L0 560Z', fill: cmix(c.accent, .26, c.bg)),
                SvgShape.path(top, stroke: white, opacity: .85, width: 5),
                SvgShape.path(edge(40, 6, .06), stroke: white, opacity: .45, width: 3),
              ])),
        ),
      ]);
      final lace = SizedBox(
        width: 200,
        height: 20,
        child: Stack(clipBehavior: Clip.none, children: [
          _drawn('sw-lace', 200, 20, SvgShape.path(_curve((x) => 10 - 5 * math.sin(.11 * (x - 100) + math.pi / 2), 0, 200, 2.5), stroke: c.accent, width: 4)),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        wash,
        _col(c, lace, pre: 'sw', size: 50, gap: 30),
      ]);
    },
    intro: (c) => [
      // Up the sand, then back down and gone — one track for both properties.
      Tk('sw-wash', const [
        Kf(o: 0, t: Tf(y: 260), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -10), off: .48, ease: Ease.inOut),
        Kf(o: 0, t: Tf(y: 240), off: 1),
      ], dur: 860, ease: Ease.linear),
      Tk('sw-lace', const [Kf(draw: -.02, o: 0), Kf(draw: 1, o: 1)], dur: 440, ease: Ease.out, delay: 380),
      ..._nameIn('sw', 470),
    ],
  ),

  // 8 — Wind Barb --------------------------------------------------------------
  SplashDef(
    id: 'wea-wind-barb',
    cat: 'weather',
    sub: 'marine',
    name: 'Wind Barb',
    line: 'A wind barb swings round its station circle to point into the wind, then its feathers draw on; the speed sits below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Gustline', 'tagline': 'Wind, direction and gusts', 'mark': 'wave', 'sale': '14 kn', 'bg': '#e7edf1', 'ink': '#1b2a36', 'accent': '#c9522f', 'homeBg': '#f6f8fa', 'homeInk': '#1b2a36'},
    build: (c) {
      const feathers = ['M88 20L118 8', 'M88 34L118 22', 'M88 48L104 42'];
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          // `transform="rotate(-90 88 88)"`: the ring starts at 12 o'clock.
          _drawn('wb-ring', 176, 176, SvgShape.circle(88, 88, 84, stroke: c.ink, opacity: .14, width: 2, start: -90, cap: StrokeCap.butt)),
          Positioned.fill(child: Part('wb-n', child: _svg(176, 176, [SvgShape.path('M88 0V10', stroke: c.ink, opacity: .45, width: 3)]))),
          // transform-origin: 88px 88px = the box's centre.
          Positioned.fill(
            child: Part('wb-barb',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: _svg(176, 176, [SvgShape.path('M88 80V18', stroke: c.ink, width: 5)])),
                  for (var i = 0; i < feathers.length; i++) _drawn('wb-f$i', 176, 176, SvgShape.path(feathers[i], stroke: c.accent, width: 5)),
                ])),
          ),
          _drawn('wb-st', 176, 176, SvgShape.circle(88, 88, 8, stroke: c.ink, width: 4, cap: StrokeCap.butt)),
        ]),
      );
      return _col(
        c,
        Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 14),
          Part('wb-val', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 18, weight: FontWeight.w600, color: c.ink, height: 1, ls: .01))),
        ]),
        pre: 'wb',
        font: 'grotesk',
        size: 46,
        gap: 26,
      );
    },
    intro: (c) => [
      Moves.draw('wb-ring', 0, 520, Ease.out),
      _fadeIn('wb-n', 60, 260),
      Moves.draw('wb-st', 20, 300, Ease.out),
      _fadeIn('wb-barb', 40, 180),
      // Swings round into the wind with a tiny settle.
      Tk('wb-barb', const [Kf(t: Tf(rot: -150)), Kf(t: Tf(rot: -40))], spring: Spring.soft, delay: 40),
      for (var i = 0; i < 3; i++) Moves.draw('wb-f$i', 380 + i * 70, 220, Ease.out),
      _fadeUp('wb-val', 430, 260, 6),
      ..._nameIn('wb', 480),
    ],
  ),

  // ===================== SNOW & MOUNTAINS =====================================

  // 9 — Peak Draw --------------------------------------------------------------
  SplashDef(
    id: 'wea-peak-draw',
    cat: 'weather',
    sub: 'mountain',
    name: 'Peak Draw',
    line: 'A mountain ridge draws left to right, then a snowcap pours down from the highest peak.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Summitry', 'tagline': 'Mountain forecasts, peak by peak', 'mark': 'star', 'bg': '#2a2f36', 'ink': '#f3f6f9', 'accent': '#f2b56b', 'homeBg': '#f7f7f8', 'homeInk': '#2a2f36'},
    build: (c) {
      const ridge = 'M4 136L60 84L84 100L124 30L164 82L184 70L236 136';
      final art = SizedBox(
        width: 240,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('pk-body', child: _svg(240, 140, [SvgShape.path('${ridge}Z', fill: cmix(c.accent, .18, c.bg))]))),
          // The cap's clip-path insets are of its stroke box (see [_capBox]).
          Positioned.fromRect(
            rect: _capBox,
            child: Part('pk-cap',
                child: SvgPaint(viewBox: _capBox, shapes: [
                  SvgShape.path('M103.4 66L124 30L148.6 62L140 55L132 64L122 55L112 65Z', fill: c.ink, stroke: c.ink, width: 2, cap: StrokeCap.butt),
                ])),
          ),
          _drawn('pk-ridge', 240, 140, SvgShape.path(ridge, stroke: c.accent, width: 5)),
        ]),
      );
      return _col(c, art, pre: 'pk', size: 46, gap: 30);
    },
    intro: (c) => [
      Moves.draw('pk-ridge', 0, 560),
      Tk('pk-body', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: 200),
      // The snowcap pours down from the summit.
      Tk('pk-cap', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 380, ease: Ease.out, delay: 400),
      ..._nameIn('pk', 480),
    ],
  ),

  // 10 — Flake Settle ----------------------------------------------------------
  SplashDef(
    id: 'wea-flake-settle',
    cat: 'weather',
    sub: 'mountain',
    name: 'Flake Settle',
    line: 'Eight small snowflakes drift down a short way, turning, and come to rest in a row on a line under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Flakefall', 'tagline': 'Fresh snow reports', 'mark': 'star', 'bg': '#f4f1f8', 'ink': '#221d3a', 'accent': '#6b5fd6', 'homeBg': '#fbfafd', 'homeInk': '#221d3a'},
    build: (c) {
      final flake = SvgPaint(
        viewBox: const Rect.fromLTWH(-6, -6, 12, 12),
        shapes: [SvgShape.path('M0-5.5V5.5M-4.76-2.75 4.76 2.75M-4.76 2.75 4.76-2.75', stroke: c.accent, width: 1.8)],
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('fs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 6),
          SizedBox(
            width: 220,
            height: 18,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 8; i++) Positioned(left: 11.5 + i * 26, top: 0, width: 15, height: 15, child: Part('fs-f$i', child: flake)),
              Positioned(
                left: 0,
                top: 16,
                width: 220,
                height: 4,
                child: Part.builder('fs-line',
                    builder: (_, v) => _svg(220, 4, [SvgShape.path('M110 2H4M110 2H216', stroke: c.ink, opacity: .3, width: 2.5)], draw: v.draw)),
              ),
            ]),
          ),
          const SizedBox(height: 7),
          Part('fs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const order = [3, 0, 5, 2, 7, 1, 6, 4];
      return [
        Tk('fs-line', const [Kf(draw: -.02, o: 0), Kf(draw: 1, o: 1)], dur: 420, ease: Ease.out),
        for (var i = 0; i < 8; i++) ...[
          Tk('fs-f$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: order[i] * 34),
          Tk('fs-f$i', [Kf(t: Tf(x: i.isOdd ? 4 : -4, y: -36, rot: -60)), const Kf(t: Tf())], dur: 560, ease: Ease.out, delay: order[i] * 34),
        ],
        ..._nameIn('fs', 470),
      ];
    },
  ),
];
