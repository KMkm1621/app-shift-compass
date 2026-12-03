// Weather splashes D (variants/wea-d.js) — snow & mountains, storm alerts.
// Frame 0 is background only, intro ≤ 1000 ms, one idea each, the name lands
// last and holds still. Weather is calm: quiet sky, quiet data. A number
// shown is the app's sample value (`sale`), never a live reading. Storm
// splashes stay calm — no strobes, no shaking, no warning text; the one
// brighten (Cloud Glow) rises and falls slowly. Every colour is the app's
// bg, ink or accent (or a mix of them).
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

// ---- Local helpers (the wea-d.js helpers) ---------------------------------------

/// wea-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// wea-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// wea-d.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// wea-d.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `rest`: a long, slowing settle.
final Curve _rest = Ease.cb(.16, 1, .3, 1);

/// `cubic-bezier(.45,0,.25,1)`: the slow in-out of the glows.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// `f(n)` = `n.toFixed(1)`.
double _f(double n) => toFixed(n, 1);

/// A number as written into a `d` string (`toFixed(1)` prints `75.0` as
/// `75.0`; the parser reads it back the same).
String _n(double n) => _f(n).toString();

/// The word style for `col`'s [font] ('' = Fraunces, 'sans', 'grotesk').
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name ([gap] below
/// it), the tagline 12 px under the name — centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// One drawn-on SVG shape filling its box, read from part [part].
Widget _drawn(String part, Rect vb, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));

/// The transform origin of an SVG element with `transform-box: fill-box;
/// transform-origin: center` — its own centre ([x], [y] in the viewBox),
/// in a box that shows the viewBox 1:1 ([w] × [h]).
Alignment _at(double x, double y, double w, double h) => Alignment(x / w * 2 - 1, y / h * 2 - 1);

// ---- Snowflake Build: the arms and twigs ----------------------------------------

const double _sfC = 75;

/// The six arms' `d` strings, as the HTML writes them (ends `toFixed(1)`).
final List<String> _sfArms = [
  for (var k = 0; k < 6; k++)
    () {
      final r = (k * 60) * math.pi / 180;
      return 'M$_sfC $_sfC' 'L${_n(_sfC + math.sin(r) * 64)} ${_n(_sfC - math.cos(r) * 64)}';
    }(),
];

/// The 24 twigs (per arm: at 30 and 48 along it, each side), in DOM order.
/// The twig's far end is computed from the unrounded base, as the HTML does.
final List<String> _sfTwigs = [
  for (var k = 0; k < 6; k++)
    for (final (d, len) in const [(30.0, 15.0), (48.0, 11.0)])
      for (final s in const [-1, 1])
        () {
          final r = (k * 60) * math.pi / 180;
          final bx = _sfC + math.sin(r) * d, by = _sfC - math.cos(r) * d;
          final q = r + s * math.pi / 4;
          return 'M${_n(bx)} ${_n(by)}L${_n(bx + math.sin(q) * len)} ${_n(by - math.cos(q) * len)}';
        }(),
];

// ---- Cloud Glow: an SVG radial gradient fill ------------------------------------

const String _cgD = 'M30 76A30 30 0 0 1 26 16.3 36 36 0 0 1 92 14 26 26 0 0 1 112 76Z';
const Rect _cgVb = Rect.fromLTWH(0, 0, 136, 76);

/// `<path fill="url(#wcg-glow)">` with `<radialGradient cx="52%" cy="58%"
/// r="58%">` (objectBoundingBox: an ellipse on the path's exact box), stops
/// accent at opacity 1, .35 (.55) and 0. One hue, so straight and
/// premultiplied mixing agree.
SvgShape _cgGlow(Color accent) => SvgShape.path(_cgD,
    gradient: SvgGradient.radial([accent, accent.withValues(alpha: accent.a * .35), accent.withValues(alpha: 0)], stops: const [0, .55, 1], cx: .52, cy: .58, r: .58));

// ---- Calm Eye: three spiral bands -------------------------------------------------

/// `arm(base)`: 25 points from radius 34 out to 86 over 150°, `toFixed(1)`.
String _ceArm(double base) {
  const C = 90.0;
  final pts = <String>[];
  for (var i = 0; i <= 24; i++) {
    final t = i / 24, a = (base + t * 150) * math.pi / 180, r = 34 + t * 52;
    pts.add('${_n(C + math.cos(a) * r)} ${_n(C + math.sin(a) * r)}');
  }
  return 'M${pts.join('L')}';
}

// ---- Path Cone: the track, the cone and its dots ---------------------------------

const List<double> _p0 = [30, 140], _p1 = [110, 140], _p2 = [190, 104], _p3 = [264, 40];

/// `at(t)`: the point on the track and its unit normal.
({List<double> p, List<double> n}) _coneAt(double t) {
  final u = 1 - t;
  final p = [for (var k = 0; k < 2; k++) u * u * u * _p0[k] + 3 * u * u * t * _p1[k] + 3 * u * t * t * _p2[k] + t * t * t * _p3[k]];
  final d = [for (var k = 0; k < 2; k++) 3 * u * u * (_p1[k] - _p0[k]) + 6 * u * t * (_p2[k] - _p1[k]) + 3 * t * t * (_p3[k] - _p2[k])];
  var L = math.sqrt(d[0] * d[0] + d[1] * d[1]);
  if (L == 0) L = 1;
  return (p: p, n: [-d[1] / L, d[0] / L]);
}

/// The cone polygon as a closed path: the left edge out, the right edge back.
final String _coneD = () {
  const N = 24;
  final left = <String>[], right = <String>[];
  for (var i = 0; i <= N; i++) {
    final t = i / N, a = _coneAt(t), w = 3 + t * 30;
    left.add('${_n(a.p[0] + a.n[0] * w)} ${_n(a.p[1] + a.n[1] * w)}');
    right.insert(0, '${_n(a.p[0] - a.n[0] * w)} ${_n(a.p[1] - a.n[1] * w)}');
  }
  return 'M${[...left, ...right].join('L')}Z';
}();

/// The three dots' centres (`toFixed(1)`).
final List<(double, double)> _coneDots = [
  for (final t in const [0.0, .36, .68]) (_f(_coneAt(t).p[0]), _f(_coneAt(t).p[1])),
];

final List<SplashDef> weatherD = [
  // ===================== SNOW & MOUNTAINS =====================================

  // 1 — Snowflake Build ------------------------------------------------------------
  SplashDef(
    id: 'wea-snowflake-build',
    cat: 'weather',
    sub: 'mountain',
    name: 'Snowflake Build',
    line: 'A six-armed snowflake draws out from its centre while it turns a twelfth of a turn, then the name settles.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Flurrytop', 'tagline': 'Fresh snow, every morning', 'mark': 'spark', 'bg': '#10223a', 'ink': '#eef5fb', 'accent': '#9fd2ff', 'homeBg': '#f3f7fb', 'homeInk': '#10223a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      final art = Part(
        'sf-spin',
        child: SizedBox(
          width: 150,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _sfArms.length; i++) _drawn('sf-arm$i', vb, SvgShape.path(_sfArms[i], stroke: c.accent, width: 5)),
            for (var i = 0; i < _sfTwigs.length; i++) _drawn('sf-twig$i', vb, SvgShape.path(_sfTwigs[i], stroke: c.accent, width: 4)),
            // transform-box: fill-box → its own centre, the box's centre.
            Positioned.fill(child: Part('sf-core', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(_sfC, _sfC, 8, fill: c.ink)]))),
          ]),
        ),
      );
      return _col(c, art, pre: 'sf', size: 50, gap: 34);
    },
    intro: (c) => [
      Tk('sf-core', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out),
      Tk('sf-spin', const [Kf(t: Tf(rot: -30)), Kf(t: Tf(rot: 0))], dur: 820, ease: _rest),
      for (var i = 0; i < _sfArms.length; i++) _draw('sf-arm$i', 40 + i * 25, 440, Ease.out),
      for (var i = 0; i < _sfTwigs.length; i++) _draw('sf-twig$i', 260 + (i ~/ 2) * 18, 260, Ease.out),
      ..._nameIn('sf', 470),
    ],
  ),

  // 2 — Depth Gauge ----------------------------------------------------------------
  SplashDef(
    id: 'wea-depth-gauge',
    cat: 'weather',
    sub: 'mountain',
    name: 'Depth Gauge',
    line: 'Snow rises up a striped snow stake to its depth mark, and the depth (the app\'s sample value) rides up with it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Powderpost', 'tagline': 'Snow depth on every slope', 'mark': 'cloud', 'sale': '32 cm', 'bg': '#1b2a3d', 'ink': '#f3f7fb', 'accent': '#ff8a4c', 'homeBg': '#f4f7fb', 'homeInk': '#1b2a3d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'dg-stake',
              child: SvgPaint(viewBox: vb, shapes: [
                SvgShape.rect(78, 6, 26, 194, rx: 6, fill: c.accent),
                for (var i = 0; i < 11; i++) SvgShape.path('M78 ${22 + i * 16}H${i % 3 == 0 ? 92 : 86}', stroke: c.bg, width: 3),
              ]),
            ),
          ),
          Positioned.fill(
            child: ClipRect(
              child: Part(
                'dg-snow',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path('M0 200V138Q0 123 16 121C48 117 68 120 91 115 122 110 158 118 184 116Q200 115 200 131V200Z', fill: c.ink),
                ]),
              ),
            ),
          ),
          Positioned(
            left: 112,
            top: 86,
            child: Part(
              'dg-level',
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 12, height: 3, decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 6),
                Line(c.a.sale ?? '', SplashFonts.sans(size: 16, weight: FontWeight.w600, color: c.ink, height: 1)),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'dg', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('dg-stake', const [Kf(o: 0, t: Tf(y: -12)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // The snow mass rises from below the ground line to its depth.
      Tk('dg-snow', const [Kf(o: 0, t: Tf(y: 96), off: 0), Kf(o: 1, off: .12), Kf(o: 1, t: Tf(), off: 1)], dur: 700, ease: Ease.out, delay: 100),
      // The depth label rides the snow's top edge.
      Tk('dg-level', const [Kf(o: 0, t: Tf(y: 96), off: 0), Kf(o: 0, off: .3), Kf(o: 1, t: Tf(), off: 1)], dur: 700, ease: Ease.out, delay: 100),
      ..._nameIn('dg', 480),
    ],
  ),

  // 3 — Ridge Layers ---------------------------------------------------------------
  SplashDef(
    id: 'wea-ridge-layers',
    cat: 'weather',
    sub: 'mountain',
    name: 'Ridge Layers',
    line: 'Three mountain ridges rise into place, the far one slow and the near one quicker, like depth in a dusk view.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fellcrest', 'tagline': 'Summit forecasts, ridge by ridge', 'mark': 'cloud', 'bg': '#2a2f4f', 'ink': '#f4efe8', 'accent': '#e9a77c', 'homeBg': '#f6f3ee', 'homeInk': '#2a2f4f'},
    build: (c) {
      Widget ridge(String cls, String d, Color fill) => Positioned.fill(
            child: Part(cls, child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 300, 150), shapes: [SvgShape.path(d, fill: fill)])),
          );
      final art = SizedBox(
        width: 300,
        height: 150,
        child: ClipRect(
          child: Stack(children: [
            Positioned(
              left: 206,
              top: 22,
              width: 30,
              height: 30,
              child: Part('rl-sun', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .82, c.bg), shape: BoxShape.circle))),
            ),
            ridge('rl-back', 'M0 150V92L40 70 78 84 120 40 160 72 200 56 240 78 300 50V150Z', cmix(c.accent, .30, c.bg)),
            ridge('rl-mid', 'M0 150V110L50 88 96 104 150 70 196 98 246 84 300 104V150Z', cmix(c.accent, .62, c.bg)),
            ridge('rl-front', 'M0 150V128L60 110 120 124 180 102 240 120 300 112V150Z', c.accent),
          ]),
        ),
      );
      return _col(c, art, pre: 'rl', size: 50, gap: 30);
    },
    intro: (c) {
      Tk rise(String el, double dy, int dur, num delay) => Tk(el, [Kf(o: 0, t: Tf(y: dy)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);
      return [
        rise('rl-back', 16, 820, 0),
        rise('rl-mid', 28, 640, 70),
        rise('rl-front', 40, 480, 140),
        Tk('rl-sun', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out, delay: 220),
        ..._nameIn('rl', 460),
      ];
    },
  ),

  // 4 — Lift Line ------------------------------------------------------------------
  SplashDef(
    id: 'wea-lift-line',
    cat: 'weather',
    sub: 'mountain',
    name: 'Lift Line',
    line: 'A cable draws up the slope and a gondola glides along behind it, swinging gently as it stops.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Liftside', 'tagline': 'Lifts, slopes and snow', 'mark': 'cloud', 'bg': '#f4efe6', 'ink': '#1f2a33', 'accent': '#c8423a', 'homeBg': '#fbf8f3', 'homeInk': '#1f2a33'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 160);
      final art = SizedBox(
        width: 300,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          _drawn('ll-cable', vb, SvgShape.path('M10 150L290 30', stroke: cmix(c.ink, .70, c.bg), width: 2.5)),
          Positioned.fill(child: Part('ll-st0', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(10, 150, 6, fill: c.ink)]))),
          Positioned.fill(child: Part('ll-st1', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(290, 30, 6, fill: c.ink)]))),
          Positioned(
            left: 128,
            top: 90,
            width: 44,
            height: 56,
            child: Part(
              'll-gon',
              // transform-origin: 22px 2px in the 44 × 56 box.
              child: Part(
                'll-swing',
                origin: const Alignment(0, 2 / 56 * 2 - 1),
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 44, 56), width: 44, height: 56, shapes: [
                  SvgShape.path('M22 2V17', stroke: c.ink, width: 2.5),
                  SvgShape.circle(22, 2, 3.5, fill: c.ink),
                  SvgShape.rect(2, 16, 40, 36, rx: 9, fill: c.accent),
                  SvgShape.rect(8, 22, 28, 12, rx: 3, fill: c.bg),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'll', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) Tk('ll-st$i', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: i * 380),
      _draw('ll-cable', 0, 600, Ease.out),
      // The gondola follows the drawn cable (it never passes the drawing end).
      Tk('ll-gon', const [Kf(o: 0, t: Tf(x: -120, y: 51.4), off: 0), Kf(o: 1, off: .2), Kf(o: 1, t: Tf(), off: 1)], dur: 680, ease: Ease.out, delay: 160),
      Tk('ll-swing', const [Kf(t: Tf(rot: 6)), Kf(t: Tf(rot: 0))], dur: 640, ease: Ease.out, delay: 260),
      ..._nameIn('ll', 470),
    ],
  ),

  // 5 — Frost Edge -----------------------------------------------------------------
  SplashDef(
    id: 'wea-frost-edge',
    cat: 'weather',
    sub: 'mountain',
    name: 'Frost Edge',
    line: 'The logo sharpens out of a soft blur while a pale frost glow around it fades back, like breath clearing off glass.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rimefield', 'tagline': 'Frost and freeze outlooks', 'mark': 'spark', 'bg': '#0f2a33', 'ink': '#eaf8fb', 'accent': '#8fe3f0', 'homeBg': '#f2f9fb', 'homeInk': '#0f2a33'},
    build: (c) {
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: -34px → a 238 px disc; radial-gradient(closest-side, …).
          Positioned(
            left: -34,
            top: -34,
            width: 238,
            height: 238,
            child: Part('fe-tint', child: RadialGlow(colors: [cmix(c.accent, .48, c.bg), cmix(c.accent, .14, c.bg), c.bg], stops: const [0, .6, 1])),
          ),
          Positioned.fill(
            child: Part(
              'fe-ring',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 170, 170), shapes: [
                SvgShape.circle(85, 85, 80, stroke: c.accent, width: 2, dash: const [1, 9]),
              ]),
            ),
          ),
          Positioned(left: 37, top: 37, child: Part('fe-mark', child: c.mark(size: 96, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'fe', size: 50, gap: 30);
    },
    intro: (c) => [
      // One opacity track: the frost glow comes up, then fades back.
      Tk('fe-tint', [const Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3, ease: _calm), const Kf(o: .2, off: 1)], dur: 880, ease: Ease.linear),
      Tk('fe-mark', const [Kf(o: 0, blur: 8, t: Tf(s: 1.06)), Kf(o: 1, blur: 0, t: Tf(s: 1))], dur: 680, ease: Ease.out, delay: 60),
      Tk('fe-ring', const [Kf(o: 0, t: Tf(rot: -24)), Kf(o: .7, t: Tf(rot: 0))], dur: 760, ease: _rest, delay: 100),
      ..._nameIn('fe', 460),
    ],
  ),

  // ===================== STORM ALERTS =========================================

  // 6 — Shield Settle --------------------------------------------------------------
  SplashDef(
    id: 'wea-shield-settle',
    cat: 'weather',
    sub: 'alerts',
    name: 'Shield Settle',
    line: 'A shield outline draws around the logo and fills in softly, a calm sign that the app is watching the sky.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stillward', 'tagline': 'Storm notes, calmly told', 'mark': 'cloud', 'bg': '#14202b', 'ink': '#f2f4f2', 'accent': '#f2b84b', 'homeBg': '#f5f6f4', 'homeInk': '#14202b'},
    build: (c) {
      const d = 'M66 6 122 26V66C122 104 98 130 66 146 34 130 10 104 10 66V26Z';
      const vb = Rect.fromLTWH(0, 0, 132, 152);
      final art = SizedBox(
        width: 132,
        height: 152,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ss-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(d, fill: cmix(c.accent, .20, c.bg))]))),
          _drawn('ss-line', vb, SvgShape.path(d, stroke: c.accent, width: 5)),
          Positioned(left: 36, top: 40, child: Part('ss-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      _draw('ss-line', 0, 620, Ease.inOut),
      _fadeIn('ss-fill', 360, 440),
      Tk('ss-mark', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 300),
      ..._nameIn('ss', 480),
    ],
  ),

  // 7 — Watch Ring -----------------------------------------------------------------
  SplashDef(
    id: 'wea-watch-ring',
    cat: 'weather',
    sub: 'alerts',
    name: 'Watch Ring',
    line: 'One soft ring grows out from the logo and fades, once — a quiet heads-up, never a pulsing alarm.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Heedful', 'tagline': 'Heads-up for the week ahead', 'mark': 'globe', 'bg': '#1c1a2e', 'ink': '#f1effa', 'accent': '#b7a6ff', 'homeBg': '#f6f5fb', 'homeInk': '#1c1a2e'},
    build: (c) {
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 20,
            top: 20,
            width: 120,
            height: 120,
            child: Part('wr-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          ),
          Positioned(
            left: 20,
            top: 20,
            width: 120,
            height: 120,
            child: Part('wr-disc', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.accent, .18, c.bg)))),
          ),
          Positioned(left: 46, top: 46, child: Part('wr-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'wr', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('wr-disc', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      Tk('wr-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 80),
      // One ring, once: grows and fades out (a single opacity track).
      Tk('wr-ring', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: .7, t: Tf(s: 1.14), off: .22, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.62), off: 1),
      ], dur: 780, ease: Ease.linear, delay: 140),
      ..._nameIn('wr', 460),
    ],
  ),

  // 8 — Cloud Glow -----------------------------------------------------------------
  SplashDef(
    id: 'wea-cloud-glow',
    cat: 'weather',
    sub: 'alerts',
    name: 'Cloud Glow',
    line: 'A dark storm cloud brightens once from inside, slowly, then dims back to a soft glow as the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nimbra', 'tagline': 'Thunderstorm outlooks', 'mark': 'cloud', 'bg': '#141824', 'ink': '#eef1f7', 'accent': '#ffd98a', 'homeBg': '#f4f5f8', 'homeInk': '#141824'},
    build: (c) {
      final art = SizedBox(
        width: 218,
        height: 122,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('cg-base', child: SvgPaint(viewBox: _cgVb, shapes: [SvgShape.path(_cgD, fill: cmix(c.ink, .20, c.bg))]))),
          Positioned.fill(child: Part('cg-glow', child: SvgPaint(viewBox: _cgVb, shapes: [_cgGlow(c.accent)]))),
        ]),
      );
      return _col(c, art, pre: 'cg', size: 50, gap: 34);
    },
    intro: (c) {
      // translateY(8px) on an SVG <path> is in user units: 8 × the viewBox
      // scale (218 × 122 over 136 × 76).
      final dy = 8 * svgScale(const Size(218, 122), _cgVb);
      return [
        Tk('cg-base', [Kf(o: 0, t: Tf(y: dy)), const Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
        // One slow brighten: 420 ms up, 420 ms down to a faint glow.
        Tk('cg-glow', [Kf(o: 0, off: 0, ease: _calm), Kf(o: .9, off: .5, ease: _calm), const Kf(o: .22, off: 1)], dur: 840, ease: Ease.linear, delay: 120),
        ..._nameIn('cg', 480),
      ];
    },
  ),

  // 9 — Calm Eye -------------------------------------------------------------------
  SplashDef(
    id: 'wea-calm-eye',
    cat: 'weather',
    sub: 'alerts',
    name: 'Calm Eye',
    line: 'Three spiral bands draw outward and turn a little, slowing to rest, with the logo still in the calm centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hushwind', 'tagline': 'Storm tracks, quietly', 'mark': 'sun', 'bg': '#0e2430', 'ink': '#eaf6f6', 'accent': '#6fd1c4', 'homeBg': '#f2f8f8', 'homeInk': '#0e2430'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 180);
      const bases = [0.0, 120.0, 240.0], mixes = [1.0, .72, .48];
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'ce-spin',
              child: Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < 3; i++) _drawn('ce-arm$i', vb, SvgShape.path(_ceArm(bases[i]), stroke: cmix(c.accent, mixes[i], c.bg), width: 9)),
              ]),
            ),
          ),
          Positioned(left: 64, top: 64, child: Part('ce-mark', child: c.mark(size: 52, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ce', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('ce-spin', const [Kf(t: Tf(rot: -40)), Kf(t: Tf(rot: 0))], dur: 900, ease: _rest),
      for (var i = 0; i < 3; i++) _draw('ce-arm$i', 30 + i * 50, 520, Ease.out),
      Tk('ce-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 240),
      ..._nameIn('ce', 470),
    ],
  ),

  // 10 — Path Cone -----------------------------------------------------------------
  SplashDef(
    id: 'wea-path-cone',
    cat: 'weather',
    sub: 'alerts',
    name: 'Path Cone',
    line: 'A storm track draws across the screen and a widening forecast cone opens along it, ending at a single point.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Conecast', 'tagline': 'Where the storm is headed', 'mark': 'wave', 'bg': '#f2efe8', 'ink': '#1d2633', 'accent': '#3a6fd8', 'homeBg': '#faf8f4', 'homeInk': '#1d2633'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 170);
      Widget disc(String part, double x, double y, double r, Color fill) => Positioned.fill(
            // transform-box: fill-box → the circle's own centre.
            child: Part(part, origin: _at(x, y, 300, 170), child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(x, y, r, fill: fill)])),
          );
      final art = SizedBox(
        width: 300,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'pc-cone',
              child: SvgPaint(viewBox: vb, shapes: [
                SvgShape.path(_coneD, fill: cmix(c.accent, .24, c.bg), stroke: cmix(c.accent, .55, c.bg), width: 1.5),
              ]),
            ),
          ),
          _drawn('pc-track', vb, SvgShape.path('M30,140C110,140 190,104 264,40', stroke: c.ink, width: 3)),
          for (var i = 0; i < _coneDots.length; i++) disc('pc-dot$i', _coneDots[i].$1, _coneDots[i].$2, 5, c.ink),
          disc('pc-end', _p3[0], _p3[1], 8, c.accent),
        ]),
      );
      return _col(c, art, pre: 'pc', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) {
      Tk dot(String el, num delay) => Tk(el, const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: delay);
      return [
        _draw('pc-track', 0, 620, Ease.inOut),
        Tk('pc-cone', const [
          Kf(clip: ClipInset(Len(-10), Len.pct(1), Len(-10), Len(0))),
          Kf(clip: ClipInset(Len(-10), Len(-10), Len(-10), Len(0))),
        ], dur: 680, ease: Ease.inOut, delay: 80),
        for (final (i, d) in const [20, 250, 400].indexed) dot('pc-dot$i', d),
        dot('pc-end', 600),
        ..._nameIn('pc', 480),
      ];
    },
  ),
];
