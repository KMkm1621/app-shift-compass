// Health splashes A (variants/hlt-a.js) — gym and running.
// Energetic but never strobing: springs are allowed, nothing blinks, no
// bodies, no body-weight or before/after imagery, and any number shown is a
// goal from args — never a live reading.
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

// ---- Local helpers (the hlt-a.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// hlt-a.js `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hlt-a.js `fadeIn(c, el, delay, dur = 200)`.
Tk _fadeIn(String part, num delay, [int dur = 200]) => Moves.fadeIn(part, delay, dur);

/// hlt-a.js `io`: a smooth in-out progress curve, sampled into keyframes.
double _io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// hlt-a.js `inv`: the inverse of [_io] (bisection, 30 steps).
double _inv(double p) {
  double lo = 0, hi = 1;
  for (var i = 0; i < 30; i++) {
    final m = (lo + hi) / 2;
    if (_io(m) < p) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return (lo + hi) / 2;
}

const int _n = 32;

/// `io(i / N)` for i = 0 … N.
final List<double> _ks = [for (var i = 0; i <= _n; i++) _io(i / _n)];

/// A stroke drawn along [_ks] (`strokeDasharray '1 1'`, offset `1 − p`;
/// engine.js turns the first 1 into 1.02, i.e. draw −.02).
List<Kf> _drawKs() => [for (var i = 0; i <= _n; i++) Kf(off: i / _n, draw: i == 0 ? -.02 : _ks[i])];

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _box(Color color, double r, {List<BoxShadow>? shadow, BorderRadius? radius}) => DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: radius ?? BorderRadius.circular(r), boxShadow: shadow),
    );

/// `.sp-center > .sp-col` with [gap].
Widget _centerCol(double gap, Widget top, Widget bottom) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [top, SizedBox(height: gap), bottom]),
    );

/// hlt-a.js `lockup(c, word, tag, {cls, size, style})`: the name over the
/// tagline, gap 10. [cls] is `grotesk` / `sans` / `''` (display).
Widget _lockup(SplashCtx c, {String cls = 'grotesk', double size = 44, bool upper = false, double? ls, FontWeight? weight}) {
  final style = switch (cls) {
    'sans' => SplashFonts.wordSans(c.ink, size: size, ls: ls ?? -.03, weight: weight ?? FontWeight.w700),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size, ls: ls ?? -.02, weight: weight ?? FontWeight.w700),
    _ => SplashFonts.word(c.ink, size: size, ls: ls ?? -.02, weight: weight ?? FontWeight.w600),
  };
  return Column(mainAxisSize: MainAxisSize.min, children: [
    Part('hx-word', child: Line(c.a.brand, style, upper: upper)),
    const SizedBox(height: 10),
    Part('hx-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// hlt-a.js `nameIn(c, delay, dur = 320)`.
List<Tk> _nameIn(num delay, [int dur = 320]) => [
      _fadeUp('hx-word', delay, dur, 10),
      _fadeUp('hx-tag', delay + 60, math.min(300, 1000 - delay.toInt() - 60), 6),
    ];

/// An opacity `composite: 'add'` from 0 to −1: a fade out on top of the
/// element's own opacity (`Tk(add: true)` adds opacity).
Tk _fadeOutAdd(String part, num delay, int dur) => Tk(part, const [Kf(o: 0), Kf(o: -1)], dur: dur, ease: Ease.out, delay: delay, add: true);

// ---- Timer sweep --------------------------------------------------------------

/// The 12 dial ticks: (d, width).
final List<(String, double)> _tsTicks = [
  for (var i = 0; i < 12; i++)
    () {
      final a = (i / 12) * math.pi * 2 - math.pi / 2, r0 = 77.0, r1 = i % 3 != 0 ? 81.0 : 84.0;
      String p(double r) => '${(84 + math.cos(a) * r).toStringAsFixed(1)} ${(84 + math.sin(a) * r).toStringAsFixed(1)}';
      return ('M${p(r0)}L${p(r1)}', i % 3 != 0 ? 2.0 : 3.0);
    }(),
];

// ---- Route trace --------------------------------------------------------------

const _rtRoute = 'M40 186C80 190 70 132 110 134S158 172 194 148 222 82 254 74C278 68 268 112 238 112C206 112 182 96 150 102';

/// The dot's positions along the route at `io(i / N)` of its length
/// (`path.getPointAtLength(p * len)`, toFixed(1)), measured with Skia.
final List<Offset> _rtPts = () {
  final metrics = parseSvgPath(_rtRoute).computeMetrics().toList();
  final len = metrics.fold<double>(0, (a, m) => a + m.length);
  Offset at(double d) {
    var rest = d;
    for (final m in metrics) {
      if (rest <= m.length) return m.getTangentForOffset(rest)!.position;
      rest -= m.length;
    }
    final last = metrics.last;
    return last.getTangentForOffset(last.length)!.position;
  }

  return [
    for (final p in _ks)
      () {
        final q = at(p * len);
        return Offset(toFixed(q.dx), toFixed(q.dy));
      }(),
  ];
}();

final List<SplashDef> healthA = [
  // 1 — Plate Load: the bar extends, two plates slide on from each side and
  // settle, the logo locks between them.
  SplashDef(
    id: 'hlt-plate-load',
    cat: 'health',
    sub: 'gym',
    name: 'Plate Load',
    line: 'The bar extends, two plates slide on from each side and settle, the logo locks between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ironvale', 'tagline': 'Train with a plan', 'mark': 'monogram', 'bg': '#111316', 'ink': '#f5f5f2', 'accent': '#ff5a36'},
    build: (c) {
      List<Widget> plates(String side) {
        double m(double x, double w) => side == 'l' ? x : 320 - x - w;
        return [
          _at(m(84, 22), 14, 22, 112, Part('pl-${side}1', child: _box(c.ink, 7))),
          _at(m(58, 20), 36, 20, 68, Part('pl-${side}2', child: _box(c.accent, 6))),
          _at(m(110, 8), 55, 8, 30, Part('pl-col-$side', child: _box(c.muted, 3))),
        ];
      }

      return _centerCol(
        34,
        SizedBox(
          width: 320,
          height: 140,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(8, 64, 304, 12, Part('pl-bar', child: _box(cmix(c.ink, .34, c.bg), 6))),
            ...plates('l'),
            ...plates('r'),
            _at(128, 38, 64, 64, Part('pl-mark', child: c.mark(size: 64))),
          ]),
        ),
        _lockup(c, size: 46, upper: true, ls: .04),
      );
    },
    intro: (c) {
      Tk slide(String part, double dx, num delay) => Tk(part, [Kf(o: 0, t: Tf(x: dx)), const Kf(o: 1, t: Tf())], spring: Spring.snappy, delay: delay);
      return [
        Tk('pl-bar', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 340, ease: Ease.out),
        slide('pl-l1', -70, 110),
        slide('pl-r1', 70, 110),
        slide('pl-l2', -70, 200),
        slide('pl-r2', 70, 200),
        slide('pl-col-l', -14, 330),
        slide('pl-col-r', 14, 330),
        Tk('pl-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 420),
        ..._nameIn(600),
      ];
    },
  ),

  // 2 — Rep Counter: numbers 1, 2, 3 roll up like an odometer; the next tick
  // brings the logo in on a lit tile.
  SplashDef(
    id: 'hlt-rep-counter',
    cat: 'health',
    sub: 'gym',
    name: 'Rep Counter',
    line: 'Numbers 1, 2, 3 roll up like an odometer; the next tick brings the logo in on a lit tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Repwise', 'tagline': 'Count every set', 'mark': 'check', 'bg': '#12141f', 'ink': '#f3f5ff', 'accent': '#b8f26a'},
    build: (c) {
      Widget cell(int n) => SizedBox(
            height: 132,
            child: Center(child: Text('$n', style: SplashFonts.grotesk(size: 84, weight: FontWeight.w700, color: c.ink, height: 1))),
          );
      final base = cmix(c.ink, .09, c.bg);
      return _centerCol(
        30,
        SizedBox(
          width: 132,
          height: 132,
          child: Part.builder(
            'rc-box',
            builder: (_, v) => ClipRRect(
              borderRadius: BorderRadius.circular(38),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ColoredBox(color: v.color ?? base)),
                Positioned(left: 0, right: 0, top: 0, child: Part('rc-col', child: Column(mainAxisSize: MainAxisSize.min, children: [cell(1), cell(2), cell(3)]))),
                Positioned.fill(child: Part('rc-mark', child: Center(child: c.mark(size: 70, color: c.bg)))),
              ]),
            ),
          ),
        ),
        _lockup(c, cls: 'sans', size: 46),
      );
    },
    intro: (c) {
      const t = 720, d = 40;
      Kf k(double y, double off, [Curve? ease]) => Kf(t: Tf(y: y), off: off, ease: ease);
      return [
        Tk('rc-box', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out),
        Tk('rc-col', [k(132, 0, Ease.out), k(0, .2), k(0, .3, Ease.out), k(-132, .48), k(-132, .58, Ease.out), k(-264, .76), k(-264, .84, Ease.inOut), k(-396, 1)],
            dur: t, ease: Ease.linear, delay: d),
        Tk('rc-mark', const [Kf(t: Tf(y: 132)), Kf(t: Tf())], dur: (t * .16).round(), ease: Ease.inOut, delay: d + t * .84),
        // From a color-mix() value: the browser interpolates in Oklab.
        Tk('rc-box', [Kf(color: cmix(c.ink, .09, c.bg)), Kf(color: c.accent)], dur: 220, ease: Ease.out, delay: d + t * .84, oklab: true),
        ..._nameIn(640),
      ];
    },
  ),

  // 3 — Timer Sweep: an interval timer sweeps a full turn, lighting its
  // ticks; the logo appears in the dial.
  SplashDef(
    id: 'hlt-timer-sweep',
    cat: 'health',
    sub: 'gym',
    name: 'Timer Sweep',
    line: 'An interval timer sweeps a full turn, lighting its ticks; the logo appears in the dial.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Intervl', 'tagline': 'Work hard, rest smart', 'mark': 'spark', 'bg': '#eef1f4', 'ink': '#0f141a', 'accent': '#2c5cff'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      Widget svg(List<SvgShape> shapes, {double draw = 1}) => SvgPaint(shapes: shapes, viewBox: vb, draw: draw);
      return _centerCol(
        32,
        SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('ts-track', child: svg([SvgShape.circle(84, 84, 68, stroke: cmix(c.ink, .12, c.bg), width: 7)]))),
            // The circle turned −90°: it starts at 12 o'clock and runs clockwise.
            Positioned.fill(
              child: Part.builder('ts-arc', builder: (_, v) => svg([SvgShape.path('M84 16a68 68 0 1 1 0 136a68 68 0 1 1 0 -136', stroke: c.accent, width: 7)], draw: v.draw)),
            ),
            for (var i = 0; i < 12; i++) Positioned.fill(child: Part('ts-tick$i', child: svg([SvgShape.path(_tsTicks[i].$1, stroke: c.ink, width: _tsTicks[i].$2)]))),
            Positioned.fill(
              child: Part('ts-hand', child: svg([SvgShape.path('M84 84V24', stroke: c.ink, width: 3), SvgShape.circle(84, 84, 5, fill: c.ink)])),
            ),
            _at(52, 52, 64, 64, Part('ts-mark', child: c.mark(size: 64, color: c.accent))),
          ]),
        ),
        _lockup(c, size: 44),
      );
    },
    intro: (c) {
      const t = 640, d = 40;
      return [
        _fadeIn('ts-track', 0, 200),
        Tk('ts-arc', _drawKs(), dur: t, ease: Ease.linear, delay: d),
        Tk('ts-hand', [
          const Kf(o: 0, t: Tf(), off: 0),
          for (var i = 1; i <= _n; i++) Kf(off: i / _n, o: 1, t: Tf(rot: toFixed(_ks[i] * 360, 2))),
        ], dur: t, ease: Ease.linear, delay: d),
        _fadeOutAdd('ts-hand', d + t, 160),
        for (var i = 0; i < 12; i++) _fadeIn('ts-tick$i', d + (_inv(i / 12) * t).round(), 140),
        Tk('ts-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: d + t - 80),
        ..._nameIn(640),
      ];
    },
  ),

  // 4 — Sweat Drop: a drop falls and splashes on the baseline, which spreads
  // into a line the name rises from.
  SplashDef(
    id: 'hlt-sweat-drop',
    cat: 'health',
    sub: 'gym',
    name: 'Sweat Drop',
    line: 'A drop falls and splashes on the baseline, which spreads into a line the name rises from.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Drench', 'tagline': 'Earn every drop', 'mark': 'wave', 'bg': '#0c2632', 'ink': '#ecfaff', 'accent': '#3fd0ff'},
    build: (c) {
      Widget centred(double bottom, double w, double h, Widget child) =>
          Positioned(left: 0, right: 0, bottom: bottom, height: h, child: Center(child: SizedBox(width: w, height: h, child: child)));
      final dot = DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle));
      return _centerCol(
        14,
        Stack(clipBehavior: Clip.none, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRect(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
                child: Part('sd-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 54, ls: -.01))),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(width: 210, height: 4, child: Part('sd-line', child: _box(c.accent, 2))),
          ]),
          centred(
            4,
            28,
            38,
            Part('sd-drop',
                origin: Alignment.bottomCenter,
                child: SvgPaint(
                  shapes: [SvgShape.path('M14 1C14 1 2 17 2 25a12 12 0 0 0 24 0C26 17 14 1 14 1z', fill: c.accent)],
                  viewBox: const Rect.fromLTWH(0, 0, 28, 38),
                )),
          ),
          centred(
            -4,
            120,
            12,
            Part('sd-ring',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: c.accent, width: 2),
                    borderRadius: const BorderRadius.all(Radius.elliptical(60, 6)),
                  ),
                )),
          ),
          centred(6, 6, 6, Part('sd-dot0', child: dot)),
          centred(6, 6, 6, Part('sd-dot1', child: dot)),
        ]),
        Part('sd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      );
    },
    intro: (c) {
      const hit = 380;
      final fall = Ease.cb(.5, 0, .9, .55);
      Tk arc(String part, double dx) => Tk(part, [
            const Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx * .6, y: -30), off: .45, ease: Ease.cb(.4, 0, 1, 1)),
            Kf(o: 0, t: Tf(x: dx, y: -6, s: .6), off: 1),
          ], dur: 380, ease: Ease.linear, delay: hit);
      return [
        Tk('sd-drop', [
          Kf(o: 0, t: const Tf(y: -200), off: 0, ease: fall),
          Kf(o: 1, t: const Tf(y: -150), off: .12, ease: fall),
          const Kf(o: 1, t: Tf(), off: .78, ease: Ease.out),
          const Kf(o: 0, t: Tf(sx: 1.5, sy: .3), off: 1),
        ], dur: 480, ease: Ease.linear),
        Tk('sd-ring', const [
          Kf(o: 0, t: Tf(s: .3), off: 0, ease: Ease.out),
          Kf(o: .9, t: Tf(s: .5), off: .12, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.5), off: 1),
        ], dur: 440, ease: Ease.linear, delay: hit),
        arc('sd-dot0', -44),
        arc('sd-dot1', 44),
        Tk('sd-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: hit - 10),
        Tk('sd-word', const [Kf(t: Tf(yp: 1.1)), Kf(t: Tf())], dur: 460, ease: Ease.drawer, delay: 460),
        _fadeUp('sd-tag', 640, 300, 6),
      ];
    },
  ),

  // 5 — Kettlebell Swing: a kettlebell glyph swings in on a damped pendulum
  // and comes to rest beside the name.
  SplashDef(
    id: 'hlt-kettlebell-swing',
    cat: 'health',
    sub: 'gym',
    name: 'Kettlebell Swing',
    line: 'A kettlebell glyph swings in on a damped pendulum and comes to rest beside the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hinge', 'tagline': 'Swing into strength', 'mark': 'monogram', 'bg': '#1b1915', 'ink': '#f6efe2', 'accent': '#e8b84a'},
    build: (c) => _centerCol(
      14,
      Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: SizedBox(
            width: 60,
            height: 60,
            child: Part('kb-move',
                child: Part('kb',
                    // transform-origin: 30px 5px
                    origin: const Alignment(0, 5 / 30 - 1),
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 60, 60), shapes: [
                      SvgShape.path('M15 28C10 15 15 5 30 5S50 15 45 28', stroke: c.ink, width: 6.5),
                      SvgShape.path('M30 16A21 21 0 0 1 47.5 48.6L45.6 51.8A3 3 0 0 1 43 53H17a3 3 0 0 1-2.6-1.2L12.5 48.6A21 21 0 0 1 30 16z', fill: c.ink),
                      SvgShape.rect(21, 34, 18, 5, rx: 2.5, fill: c.accent),
                    ]))),
          ),
        ),
        const SizedBox(width: 16),
        Part('hx-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 56, ls: -.035))),
      ]),
      Part('hx-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ),
    intro: (c) {
      // Damped pendulum about the handle: θ(t) = 44·e^(−5t)·cos(12.5t), 44° → 0.
      final swing = Moves.pendulum(44, .8, k: 5, w: 12.5, n: 28);
      return [
        Tk('kb-move', const [Kf(o: 0, t: Tf(x: -26, y: -30)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
        Tk('kb', [for (final a in swing) Kf(t: Tf(rot: a))], dur: 800, ease: Ease.linear, delay: 20),
        Tk('hx-word', const [Kf(o: 0, t: Tf(x: -12)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 520),
        _fadeUp('hx-tag', 640, 300, 6),
      ];
    },
  ),

  // 6 — Power Bar: a segmented effort bar fills left to right; the last
  // segment lights up in the accent.
  SplashDef(
    id: 'hlt-power-bar',
    cat: 'health',
    sub: 'gym',
    name: 'Power Bar',
    line: 'A segmented effort bar fills left to right; the last segment lights up in the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Surge', 'tagline': 'Push a little further', 'mark': 'spark', 'bg': '#170f2a', 'ink': '#f7f3ff', 'accent': '#ff3fa4'},
    build: (c) {
      Widget seg(int i) => SizedBox(
            width: 24,
            height: 46,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _box(cmix(c.ink, .12, c.bg), 7)),
              Positioned.fill(
                child: Part('pb-fill$i',
                    child: i == 7
                        ? _box(c.accent, 7, shadow: [cssShadow(0, 0, 22, cmix(c.accent, .6, transparent))])
                        : _box(cmix(c.ink, (50 + i * 6) / 100, c.bg), 7)),
              ),
            ]),
          );
      return _centerCol(
        36,
        Part('pb-track',
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 8; i++) ...[if (i > 0) const SizedBox(width: 6), seg(i)],
            ])),
        _lockup(c, cls: 'sans', size: 52, weight: FontWeight.w800),
      );
    },
    intro: (c) => [
      _fadeIn('pb-track', 0, 180),
      for (var i = 0; i < 7; i++) Tk('pb-fill$i', const [Kf(o: 0, t: Tf(sy: .82)), Kf(o: 1, t: Tf(sy: 1))], dur: 200, ease: Ease.out, delay: 90 + i * 55),
      Tk('pb-fill7', const [
        Kf(o: 0, t: Tf(s: .86), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.14), off: .45, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 90 + 7 * 55),
      ..._nameIn(600),
    ],
  ),

  // 7 — Diagonal Cut: a fast diagonal band slices across and leaves the logo
  // and the name revealed behind it.
  SplashDef(
    id: 'hlt-diagonal-cut',
    cat: 'health',
    sub: 'gym',
    name: 'Diagonal Cut',
    line: 'A fast diagonal band slices across and leaves the logo and the name revealed behind it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Vektor', 'tagline': 'Strength, no shortcuts', 'mark': 'spark', 'bg': '#f1f0ec', 'ink': '#0b0b0c', 'accent': '#ffcc12'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      _centerCol(
        22,
        Part('dc-mark', child: c.mark(size: 60)),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Part('dc-word',
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 58, ls: .01), upper: true),
              )),
          const SizedBox(height: 12),
          SizedBox(width: 72, height: 8, child: Part('dc-slash', child: ColoredBox(color: c.accent))),
          const SizedBox(height: 12),
          Part('dc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 12, weight: FontWeight.w600, ls: .12), upper: true)),
        ]),
      ),
      // `.sp-center` (a grid) with a 1300 px tall item: its auto row grows to
      // 1300 and starts at the top, so the box sits at y 0 … 1300 (centred
      // only across: x 95), not centred on the phone.
      IgnorePointer(
        child: StageBox(children: [
          _at(95, 0, 200, 1300, Transform.rotate(angle: 22 * math.pi / 180, child: Part('dc-band', child: ColoredBox(color: c.accent)))),
        ]),
      ),
    ]),
    intro: (c) {
      ClipPoly clip(double x) => ClipPoly.pct([(-.4, 0), (x / 100, 0), ((x - 40) / 100, 1), (-.4, 1)]);
      List<Tk> cut(String part, num delay, int dur) => [
            Tk(part, [Kf(clip: clip(0)), Kf(clip: clip(140))], dur: dur, ease: Ease.inOut, delay: delay),
            _fadeIn(part, delay, 80),
          ];
      return [
        Tk('dc-band', [
          const Kf(o: 0, t: Tf(y: -1500), off: 0, ease: Ease.linear),
          Kf(o: 1, t: const Tf(y: -1440), off: .06, ease: Ease.cb(.6, 0, .35, 1)),
          const Kf(o: 1, t: Tf(y: 1400), off: 1),
        ], dur: 540, ease: Ease.linear),
        ...cut('dc-mark', 140, 340),
        ...cut('dc-word', 220, 380),
        Tk('dc-slash', const [Kf(o: 0, t: Tf(skewX: -22, x: -24)), Kf(o: 1, t: Tf(skewX: -22))], dur: 300, ease: Ease.out, delay: 520),
        _fadeUp('dc-tag', 600, 300, 6),
      ];
    },
  ),

  // 8 — Route Trace: a GPS route draws across a quiet street grid, a dot
  // rides it to the end, the pin drops there.
  SplashDef(
    id: 'hlt-route-trace',
    cat: 'health',
    sub: 'run',
    name: 'Route Trace',
    line: 'A GPS route draws across a quiet street grid, a dot rides it to the end, the pin drops there.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Wayrun', 'tagline': 'Every route, remembered', 'mark': 'pin', 'bg': '#0e1726', 'ink': '#eef4ff', 'accent': '#ff7b2c'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 220);
      return _centerCol(
        30,
        SizedBox(
          width: 300,
          height: 220,
          child: Part('rt-map',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: ColoredBox(color: cmix(c.ink, .05, c.bg))),
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M-10 58H310M-10 150H310M66 -10V230M182 -10V230M-10 230L140 -10M240 -10 310 120', stroke: cmix(c.ink, .1, transparent), width: 6),
                    ]),
                  ),
                  Positioned.fill(child: Part.builder('rt-route', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(_rtRoute, stroke: c.accent, width: 5)]))),
                  Positioned.fill(child: Part('rt-start', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(40, 186, 6, stroke: c.accent, width: 3)]))),
                  Positioned.fill(
                    child: Part('rt-dot', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(0, 0, 7, fill: c.accent, stroke: c.ink, width: 3)])),
                  ),
                  _at(128, 62, 44, 44, Part('rt-pin', child: c.mark(size: 44))),
                ]),
              )),
        ),
        _lockup(c, cls: 'sans', size: 46),
      );
    },
    intro: (c) {
      const t = 640, d = 40;
      return [
        _fadeIn('rt-map', 0, 220),
        _fadeIn('rt-start', 40, 160),
        Tk('rt-route', _drawKs(), dur: t, ease: Ease.linear, delay: d),
        Tk('rt-dot', [for (var i = 0; i <= _n; i++) Kf(off: i / _n, o: i == 0 ? 0 : 1, t: Tf(x: _rtPts[i].dx, y: _rtPts[i].dy))], dur: t, ease: Ease.linear, delay: d),
        _fadeOutAdd('rt-dot', d + t - 20, 160),
        Tk('rt-pin', const [Kf(o: 0, t: Tf(y: -18)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: d + t - 60),
        ..._nameIn(660, 300),
      ];
    },
  ),

  // 9 — Pace Splits: six split bars rise one after another, each a little
  // taller, the last in the accent; then the name.
  SplashDef(
    id: 'hlt-pace-splits',
    cat: 'health',
    sub: 'run',
    name: 'Pace Splits',
    line: 'Six split bars rise one after another, each a little taller, the last in the accent; then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Cadence', 'tagline': 'Faster with every split', 'mark': 'wave', 'bg': '#f1f6f3', 'ink': '#10221c', 'accent': '#00a077'},
    build: (c) {
      const hs = [58.0, 72.0, 68.0, 88.0, 102.0, 126.0];
      const r = BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9), bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3));
      return _centerCol(
        30,
        Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            height: 126,
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var i = 0; i < 6; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                SizedBox(width: 26, height: hs[i], child: Part('ps-bar$i', child: _box(i == 5 ? c.accent : cmix(c.ink, (18 + i * 7) / 100, c.bg), 0, radius: r))),
              ],
            ]),
          ),
          const SizedBox(height: 8),
          SizedBox(width: 240, height: 2, child: Part('ps-base', child: _box(cmix(c.ink, .3, c.bg), 1))),
        ]),
        _lockup(c, cls: 'sans', size: 48),
      );
    },
    intro: (c) => [
      Tk('ps-base', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 300, ease: Ease.out),
      for (var i = 0; i < 6; i++) ...[
        Tk('ps-bar$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.full)], dur: 340, ease: Ease.drawer, delay: 80 + i * 70),
        _fadeIn('ps-bar$i', 80 + i * 70, 120),
      ],
      ..._nameIn(600),
    ],
  ),

  // 10 — Finish Tape: a finish tape stretches across, snaps apart at the
  // centre, and the logo behind it is revealed.
  SplashDef(
    id: 'hlt-finish-tape',
    cat: 'health',
    sub: 'run',
    name: 'Finish Tape',
    line: 'A finish tape stretches across, snaps apart at the centre, and the logo behind it is revealed.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Breakline', 'tagline': 'Run your own race', 'mark': 'star', 'bg': '#fbf5ec', 'ink': '#1c1611', 'accent': '#e0362a'},
    build: (c) {
      final tape = Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ColoredBox(color: c.accent)),
        Positioned(left: 0, right: 0, top: 5.5, height: 3, child: ColoredBox(color: cmix(_white, .55, c.accent))),
      ]);
      // transform-box: fill-box; origin 0% 50% (left half) / 100% 50% (right).
      Widget half(String part, double x, Alignment origin) => _at(x, 0, 171, 14, Part(part, origin: origin, child: tape));
      return _centerCol(
        30,
        SizedBox(
          width: 342,
          height: 96,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Center(child: Part('ft-mark', child: c.mark(size: 84)))),
            _at(0, 41, 342, 14, Stack(clipBehavior: Clip.none, children: [half('ft-l', 0, Alignment.centerLeft), half('ft-r', 171, Alignment.centerRight)])),
          ]),
        ),
        _lockup(c, cls: '', size: 48),
      );
    },
    intro: (c) {
      const snap = 470;
      List<Tk> tape(String part, double s) => [
            Tk(part, const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 340, ease: Ease.out),
            Tk(part, [
              Kf(t: const Tf(), o: 0, off: 0, ease: Ease.cb(.2, .7, .3, 1)),
              Kf(t: Tf(x: -s * 6, y: 4, rot: s * 12), o: -.1, off: .45, ease: Ease.out),
              Kf(t: Tf(x: -s * 34, y: 40, rot: s * 30), o: -1, off: 1),
            ], dur: 380, ease: Ease.linear, delay: snap, add: true),
          ];
      return [
        ...tape('ft-l', 1),
        ...tape('ft-r', -1),
        Tk('ft-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: snap),
        ..._nameIn(600),
      ];
    },
  ),
];
