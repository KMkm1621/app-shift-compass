// Medical & pharmacy splashes B (variants/med-b.js) — pharmacy & meds, clinics & hospitals.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Medical is calm, warm and practical — a clinic you trust, not an emergency
// room: one motion beat, then still; overshoot ≤ 1.08, no loops, no shake.
// No red plus on white, no blood, needles or ECG lines; the only number is the
// app's own `sale` value, shown as decoration. Every object is drawn flat in
// the args colours.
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

// ---- Local helpers (the med-b.js helpers) -------------------------------------

/// med-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// med-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// med-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// med-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for doors and turns.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// med-b.js `pop`: a gentle pop .9 → 1.04 → 1 (overshoot well under 1.08).
Tk _pop(String part, num delay, [int dur = 320, double from = .9]) => Tk(
    part,
    [
      Kf(o: 0, t: Tf(s: from), off: 0, ease: Ease.out),
      const Kf(o: 1, t: Tf(s: 1.04), off: .6, ease: Ease.inOut),
      const Kf(o: 1, t: Tf(s: 1), off: 1),
    ],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

/// `{opacity: 0, transform: …} → {opacity: 1, transform: none}` on [Ease.out].
Tk _in(String part, Tf from, int dur, num delay) => Tk(part, [Kf(o: 0, t: from), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans'.
TextStyle _word(SplashCtx c, String font, double size) => font == 'sans' ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size);

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, List<Widget> after = const []}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ...after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `chip(c, cls)`: the app's short value (`sale`) as a soft pill in the accent
/// tint (margin-top 18, padding 9 × 16, 600 15/1.1 Inter).
List<Widget> _chip(SplashCtx c, String cls) => [
      const SizedBox(height: 18),
      Part(cls,
          child: DecoratedBox(
            decoration: BoxDecoration(color: cmix(c.accent, .16, c.bg), borderRadius: BorderRadius.circular(999)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
              child: Line(c.a.sale ?? '', SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.ink, height: 1.1)),
            ),
          )),
    ];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A drawn-on stroke in a [w] × [h] SVG (viewBox = the box).
Widget _drawn(String part, double w, double h, SvgShape shape) =>
    Part.builder(part, builder: (_, v) => SvgPaint(shapes: [shape], viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: v.draw));

/// `ROUTE`: a soft S-curve (cubic Bézier) from the pharmacy (left) to the door
/// (pin, right), sampled at 201 points; 14 dots spread along 94 % of its
/// length, each `toFixed(1)`.
final ({List<double> start, List<double> end, List<(double, double)> dots}) _route = () {
  const p = [
    [22.0, 150.0],
    [90.0, 40.0],
    [150.0, 176.0],
    [204.0, 86.0],
  ];
  List<double> at(double t) {
    final u = 1 - t;
    return [for (var k = 0; k < 2; k++) u * u * u * p[0][k] + 3 * u * u * t * p[1][k] + 3 * u * t * t * p[2][k] + t * t * t * p[3][k]];
  }

  final pts = [for (var i = 0; i <= 200; i++) at(i / 200)];
  final len = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    final dx = pts[i][0] - pts[i - 1][0], dy = pts[i][1] - pts[i - 1][1];
    len.add(len[i - 1] + math.sqrt(dx * dx + dy * dy));
  }
  final total = len.last;
  const n = 14;
  final dots = <(double, double)>[];
  for (var k = 1; k <= n; k++) {
    final want = (k / (n + 1)) * total * .94;
    var i = 1;
    while (len[i] < want) {
      i++;
    }
    dots.add((toFixed(pts[i][0]), toFixed(pts[i][1])));
  }
  return (start: p[0], end: p[3], dots: dots);
}();

final List<SplashDef> medicalB = [
  // ===================== PHARMACY & MEDS ======================================

  // 1 — Pill Row ---------------------------------------------------------------
  SplashDef(
    id: 'med-pill-row',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Pill Row',
    line: 'Four round pills pop in along a row, one after another; the last and biggest one holds the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pillary', 'tagline': 'Your pharmacy, one tap away', 'mark': 'pill', 'bg': '#eef6f2', 'ink': '#0f2d24', 'accent': '#1d8a67', 'homeBg': '#f7fbf9', 'homeInk': '#0f2d24'},
    build: (c) {
      // A 40 px pill, its score line (left / right 9, top 19, 2 px, bg at .7).
      Widget small(int i) => Part('pr-p$i',
          child: SizedBox(
            width: 40,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(color: cmix(c.accent, (22 + i * 14) / 100, c.bg), shape: BoxShape.circle),
              child: Stack(children: [
                Positioned(left: 9, right: 9, top: 19, height: 2, child: Opacity(opacity: .7, child: _box(22, 2, c.bg, BorderRadius.circular(1)))),
              ]),
            ),
          ));
      final art = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++) ...[small(i), const SizedBox(width: 14)],
        Part('pr-last',
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Part('pr-mark', child: c.mark(size: 46, color: c.bg)),
            )),
      ]);
      return _col(c, art, pre: 'pr', size: 50, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _pop('pr-p$i', i * 70, 300),
      _pop('pr-last', 210, 360),
      _in('pr-mark', const Tf(s: .8, rot: -20), 320, 360),
      ..._nameIn('pr', 440),
    ],
  ),

  // 2 — Route Draw -------------------------------------------------------------
  SplashDef(
    id: 'med-route-draw',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Route Draw',
    line: 'A dotted delivery route appears dot by dot from the pharmacy to a map pin, and the pin drops in holding the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Medrunner', 'tagline': 'Prescriptions to your door', 'mark': 'pill', 'bg': '#eaf3fb', 'ink': '#0d2638', 'accent': '#1f6fc0', 'homeBg': '#f6fafd', 'homeInk': '#0d2638'},
    build: (c) {
      final sx = _route.start[0], sy = _route.start[1], ex = _route.end[0], ey = _route.end[1];
      final dot = cmix(c.ink, .38, c.bg);
      final art = SizedBox(
        width: 250,
        height: 166,
        child: Stack(clipBehavior: Clip.none, children: [
          // `box-sizing: border-box; border: 4px solid ink`, round.
          Positioned(
            left: sx - 10,
            top: sy - 10,
            child: Part('rd-start',
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 4)),
                )),
          ),
          for (var i = 0; i < _route.dots.length; i++)
            Positioned(
              left: _route.dots[i].$1 - 4,
              top: _route.dots[i].$2 - 4,
              child: Part('rd-dot$i', child: Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle))),
            ),
          Positioned(
            left: ex - 14,
            top: ey - 4,
            child: Part('rd-shadow',
                child: _box(28, 8, cmix(c.ink, .18, c.bg), const BorderRadius.all(Radius.elliptical(14, 4)))),
          ),
          // transform-origin 30px 74px = its bottom centre.
          Positioned(
            left: ex - 30,
            top: ey - 74,
            width: 60,
            height: 74,
            child: Part('rd-pin',
                origin: Alignment.bottomCenter,
                child: Stack(clipBehavior: Clip.none, children: [
                  SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 60, 74), width: 60, height: 74, shapes: [
                    SvgShape.path('M30 73S3 46 3 29a27 27 0 0 1 54 0c0 17-27 44-27 44z', fill: c.accent),
                    SvgShape.circle(30, 29, 18, fill: c.bg),
                  ]),
                  Positioned(left: 16, top: 15, child: c.mark(size: 28, color: c.accent)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'rd', font: 'sans', size: 46, gap: 14);
    },
    intro: (c) => [
      _pop('rd-start', 0, 260, .7),
      for (var i = 0; i < _route.dots.length; i++)
        Tk('rd-dot$i', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 200, ease: Ease.out, delay: 60 + i * 26),
      _in('rd-pin', const Tf(y: -16, s: .94), 360, 400),
      _fadeIn('rd-shadow', 440, 300),
      ..._nameIn('rd', 480),
    ],
  ),

  // 3 — Shelf Slide ------------------------------------------------------------
  SplashDef(
    id: 'med-shelf-slide',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Shelf Slide',
    line: 'Three rounded shelves slide in from alternate sides, bottom first, and the name settles onto the top one.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Shelfwise', 'tagline': 'Everyday health, on the shelf', 'mark': 'pill', 'bg': '#fff7ee', 'ink': '#2a1a0c', 'accent': '#c8641e', 'homeBg': '#fffbf6', 'homeInk': '#2a1a0c'},
    build: (c) {
      Color mix(int p) => cmix(c.accent, p / 100, c.bg);
      Widget bar(double w, int p) => _box(w, 10, mix(p), BorderRadius.circular(5));
      Widget box(double w, double h, double r, int p) => _box(w, h, mix(p), BorderRadius.circular(r));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('ss-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 8),
          Part('ss-1', child: bar(250, 100)),
          const SizedBox(height: 12),
          Part('ss-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 8),
          Part('ss-2', child: bar(210, 55)),
          const SizedBox(height: 20),
          Part('ss-3',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  box(24, 30, 7, 38),
                  const SizedBox(width: 10),
                  box(30, 22, 11, 52),
                  const SizedBox(width: 10),
                  box(20, 34, 6, 30),
                ]),
                bar(170, 32),
              ])),
        ]),
      );
    },
    intro: (c) {
      Tk slide(String part, double dx, num delay) => _in(part, Tf(x: dx), 420, delay);
      return [
        slide('ss-3', -56, 0),
        slide('ss-2', 56, 110),
        slide('ss-1', -56, 220),
        // The name comes down and rests on the top shelf.
        Tk('ss-word', const [Kf(o: 0, t: Tf(y: -18), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 400, ease: Ease.out, delay: 400),
        _fadeUp('ss-tag', 500, 300, 6),
      ];
    },
  ),

  // 4 — Refill Ring ------------------------------------------------------------
  SplashDef(
    id: 'med-refill-ring',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Refill Ring',
    line: 'A ring strokes once all the way round the logo, like a refill coming full circle; the refill note fades in beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Ringwell', 'tagline': 'Refills on time, every time', 'mark': 'pill', 'sale': 'Refill ready', 'bg': '#f3f0fb', 'ink': '#211a3b', 'accent': '#6a4fd6', 'homeBg': '#faf9fd', 'homeInk': '#211a3b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 172, 172);
      final art = SizedBox(
        width: 172,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          // stroke-opacity .12; no linecap (a closed circle, never drawn on).
          Positioned.fill(
            child: Part('rr-track',
                child: SvgPaint(viewBox: vb, width: 172, height: 172, shapes: [
                  SvgShape.circle(86, 86, 78, stroke: c.ink, width: 6, opacity: .12, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          // `transform="rotate(-90 86 86)"`: it draws on from 12 o'clock.
          Positioned.fill(child: _drawn('rr-arc', 172, 172, SvgShape.circle(86, 86, 78, stroke: c.accent, width: 6, start: -90))),
          Positioned(left: 48, top: 48, child: Part('rr-mark', child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'rr', size: 48, gap: 28, after: _chip(c, 'rr-sale'));
    },
    intro: (c) => [
      // The logo is there first; then the ring strokes round once at an
      // even, unhurried pace, and the note follows as it closes.
      _in('rr-mark', const Tf(s: .92), 320, 0),
      _fadeIn('rr-track', 60, 240),
      _draw('rr-arc', 100, 760, _calm),
      ..._nameIn('rr', 420),
      _fadeUp('rr-sale', 640, 300, 6),
    ],
  ),

  // ===================== CLINICS & HOSPITALS ==================================

  // 5 — Door Part --------------------------------------------------------------
  SplashDef(
    id: 'med-door-part',
    cat: 'medical',
    sub: 'clinic',
    name: 'Door Part',
    line: 'Two frosted sliding-door panels glide apart and show the logo waiting inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Wellgate', 'tagline': 'Walk-in care, close to home', 'mark': 'monogram', 'bg': '#0f2b3d', 'ink': '#eaf5fa', 'accent': '#5cc8d8', 'homeBg': '#f4f9fb', 'homeInk': '#0f2b3d'},
    build: (c) {
      // A panel: 89 px wide, full height, its inset 1.5 px edge and handle.
      Widget panel(String cls, double x, double hx) => Positioned(
            left: x,
            top: 0,
            bottom: 0,
            width: 89,
            child: Part(cls,
                child: ColoredBox(
                  color: cmix(c.ink, .24, c.bg),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: InsetShadow(color: cmix(c.ink, .34, c.bg), spread: 1.5)),
                    Positioned(left: hx, top: 96, child: _box(4, 36, cmix(c.ink, .55, c.bg), BorderRadius.circular(2))),
                  ]),
                )),
          );
      const radii = BorderRadius.only(
        topLeft: Radius.circular(28),
        topRight: Radius.circular(28),
        bottomRight: Radius.circular(8),
        bottomLeft: Radius.circular(8),
      );
      // The frame's inset ring is painted over its background and under its
      // children (the mark and the panels), as CSS does.
      final frame = ClipRRect(
        borderRadius: radii,
        child: SizedBox(
          width: 184,
          height: 228,
          child: ColoredBox(
            color: cmix(c.accent, .18, c.bg),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: InsetShadow(color: cmix(c.accent, .55, c.bg), spread: 3, radii: radii)),
              Positioned(left: 52, top: 74, child: Part('dp-mark', child: c.mark(size: 80, color: c.accent))),
              panel('dp-l', 3, 76),
              panel('dp-r', 92, 9),
            ]),
          ),
        ),
      );
      final art = Part('dp-door',
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            frame,
            const SizedBox(height: 4),
            // border-radius 3 on a 5 px bar = 2.5 (CSS scales it down).
            _box(212, 5, cmix(c.accent, .45, c.bg), BorderRadius.circular(2.5)),
          ]));
      return _col(c, art, pre: 'dp', size: 48, gap: 24);
    },
    intro: (c) => [
      _in('dp-door', const Tf(s: .97), 260, 0),
      Tk('dp-l', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: -80))], dur: 540, ease: _calm, delay: 180),
      Tk('dp-r', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 80))], dur: 540, ease: _calm, delay: 180),
      _in('dp-mark', const Tf(s: .92), 420, 300),
      ..._nameIn('dp', 460),
    ],
  ),

  // 6 — Building Draw ----------------------------------------------------------
  SplashDef(
    id: 'med-building-draw',
    cat: 'medical',
    sub: 'clinic',
    name: 'Building Draw',
    line: 'A simple rounded clinic building draws in line by line, its windows appear, and the logo lights up in the entrance.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Elmcare', 'tagline': 'Your clinic, a tap away', 'mark': 'heart', 'bg': '#f1f6f3', 'ink': '#13302a', 'accent': '#2c8a6c', 'homeBg': '#f8fbf9', 'homeInk': '#13302a'},
    build: (c) {
      const wins = [(26, 84), (46, 84), (26, 112), (46, 112), (160, 84), (180, 84), (160, 112), (180, 112), (92, 40), (114, 40), (92, 70), (114, 70)];
      const vb = Rect.fromLTWH(0, 0, 220, 170);
      // `<rect width=14 height=14 rx=4 fill=ink fill-opacity=.16>`.
      final win = c.ink.withValues(alpha: .16);
      final art = SizedBox(
        width: 220,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < wins.length; i++)
            Positioned(left: wins[i].$1.toDouble(), top: wins[i].$2.toDouble(), child: Part('bd-win$i', child: _box(14, 14, win, BorderRadius.circular(4)))),
          Positioned.fill(
            child: Part('bd-glow', child: SvgPaint(viewBox: vb, width: 220, height: 170, shapes: [SvgShape.path('M88 160v-30a22 22 0 0 1 44 0v30z', fill: c.accent)])),
          ),
          Positioned.fill(
            child: _drawn('bd-body', 220, 170,
                SvgShape.path('M14 160V74a12 12 0 0 1 12-12h40V34a12 12 0 0 1 12-12h64a12 12 0 0 1 12 12v28h40a12 12 0 0 1 12 12v86', stroke: c.ink, width: 5)),
          ),
          Positioned.fill(child: _drawn('bd-door', 220, 170, SvgShape.path('M88 160v-30a22 22 0 0 1 44 0v30', stroke: c.ink, width: 5))),
          Positioned.fill(child: _drawn('bd-ground', 220, 170, SvgShape.path('M4 162H216', stroke: c.ink, width: 4, opacity: .3))),
          Positioned(left: 95, top: 123, child: Part('bd-mark', child: c.mark(size: 30, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'bd', size: 48, gap: 30);
    },
    intro: (c) => [
      // Drawn on and faded in together (engine.js: dash '1 2' from 1.02).
      Tk('bd-ground', const [Kf(draw: -.02, o: 0), Kf(draw: 1, o: 1)], dur: 360, ease: Ease.out),
      _draw('bd-body', 40, 560, Ease.inOut),
      _draw('bd-door', 220, 320, Ease.out),
      for (var i = 0; i < 12; i++) _fadeIn('bd-win$i', 300 + i * 24, 220),
      // The entrance lights up with the logo.
      _fadeIn('bd-glow', 500, 320),
      _in('bd-mark', const Tf(s: .8), 320, 540),
      ..._nameIn('bd', 480),
    ],
  ),

  // 7 — Portal Key -------------------------------------------------------------
  SplashDef(
    id: 'med-portal-key',
    cat: 'medical',
    sub: 'clinic',
    name: 'Portal Key',
    line: 'A key’s ring and blade draw on, the key turns a quarter as if in a lock, then gives way to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Carekey', 'tagline': 'Your health records, in one place', 'mark': 'monogram', 'bg': '#14213d', 'ink': '#eef2fb', 'accent': '#f2b84b', 'homeBg': '#f5f7fc', 'homeInk': '#14213d'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin 100px 60px = the box's centre.
          Positioned.fill(
            child: Part('pk-key',
                child: Stack(clipBehavior: Clip.none, children: [
                  // No linecap (SVG's butt); `rotate(180 48 60)`: it starts at 9 o'clock.
                  Positioned.fill(
                    child: _drawn('pk-ring', 200, 120,
                        SvgShape.circle(48, 60, 24, stroke: c.accent, width: 8, start: 180, cap: StrokeCap.butt, join: StrokeJoin.miter)),
                  ),
                  Positioned.fill(child: _drawn('pk-blade', 200, 120, SvgShape.path('M72 60H172M152 60v18M134 60v12', stroke: c.accent, width: 8))),
                ])),
          ),
          Positioned(left: 58, top: 18, child: Part('pk-mark', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pk', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) => [
      _draw('pk-ring', 0, 320, Ease.out),
      _draw('pk-blade', 120, 300, Ease.out),
      // A quarter turn, then the key steps aside (one opacity track: in, hold, out).
      Tk('pk-key', const [Kf(t: Tf(rot: 0, s: 1)), Kf(t: Tf(rot: 90, s: .86))], dur: 300, ease: _calm, delay: 400),
      Tk('pk-key', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .12),
        Kf(o: 1, off: .72, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 720, ease: Ease.linear),
      _in('pk-mark', const Tf(s: .9, rot: -12), 320, 560),
      ..._nameIn('pk', 500),
    ],
  ),

  // 8 — Sheet Rise -------------------------------------------------------------
  SplashDef(
    id: 'med-sheet-rise',
    cat: 'medical',
    sub: 'clinic',
    name: 'Sheet Rise',
    line: 'A clipboard sheet slides up onto its board and settles; the name and the tagline appear as its heading.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Intakely', 'tagline': 'Check in before you arrive', 'mark': 'check', 'bg': '#e9eff7', 'ink': '#132339', 'accent': '#3b6fd6', 'homeBg': '#f6f9fc', 'homeInk': '#132339'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      final lineColor = cmix(c.ink, .11, white);
      // The sheet is the `data-fit-box`: 282 − 2 × 16 = 250 wide, padding 22
      // a side, so the name and the nowrap tagline keep to 206 px. `Line`
      // sets the app's (longer) name smaller to the room it is given, as
      // engine.js fitName sets the font size.
      final sheet = DecoratedBox(
        decoration: BoxDecoration(
          color: cmix(c.bg, .18, white),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [cssShadow(0, 2, 10, cmix(c.ink, .10, transparent))],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 34, 22, 0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 38))),
            const SizedBox(height: 10),
            Part('sr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.ink))),
            const SizedBox(height: 30),
            // align-self: stretch; lines of 100 / 84 / 92 / 58 % (left), gap 14.
            SizedBox(
              width: double.infinity,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (i, w) in const [100, 84, 92, 58].indexed) ...[
                  if (i > 0) const SizedBox(height: 14),
                  FractionallySizedBox(
                    widthFactor: w / 100,
                    child: Part('sr-line$i', child: SizedBox(height: 8, child: DecoratedBox(decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(4))))),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      );
      return Center(
        child: Part('sr-board',
            child: SizedBox(
              width: 282,
              height: 336,
              child: DecoratedBox(
                decoration: BoxDecoration(color: cmix(c.accent, .24, c.bg), borderRadius: BorderRadius.circular(24)),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 16, top: 32, right: 16, bottom: 16, child: Part('sr-sheet', child: sheet)),
                  Positioned(left: 93, top: -10, child: Part('sr-clip', child: _box(96, 28, c.accent, BorderRadius.circular(10)))),
                ]),
              ),
            )),
      );
    },
    intro: (c) => [
      _in('sr-board', const Tf(s: .97), 300, 0),
      Tk('sr-sheet', const [
        Kf(o: 0, t: Tf(y: 64), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 26), off: .3, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 80),
      _in('sr-clip', const Tf(y: -8), 300, 360),
      for (var i = 0; i < 4; i++)
        Tk('sr-line$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 4)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 4))], dur: 320, ease: Ease.out, delay: 420 + i * 50),
      ..._nameIn('sr', 440),
    ],
  ),

  // 9 — Plus Bloom -------------------------------------------------------------
  SplashDef(
    id: 'med-plus-bloom',
    cat: 'medical',
    sub: 'clinic',
    name: 'Plus Bloom',
    line: 'A rounded plus in the app’s own colour grows gently from a tinted disc while one soft ring opens behind it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Kindwell', 'tagline': 'Gentle care for every age', 'mark': 'cross', 'bg': '#e8f4f1', 'ink': '#0f2e2b', 'accent': '#12907e', 'homeBg': '#f6fbfa', 'homeInk': '#0f2e2b'},
    build: (c) {
      final art = SizedBox(
        width: 190,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            left: 14,
            top: 14,
            right: 14,
            bottom: 14,
            child: Part('pb-halo', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .16, c.bg), shape: BoxShape.circle))),
          ),
          // `box-shadow: inset 0 0 0 2px …` on a transparent round box.
          Positioned.fill(child: Part('pb-ring', child: InsetShadow(color: cmix(c.accent, .40, c.bg), spread: 2, oval: true))),
          Center(
            child: Part('pb-plus',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 96, 96), width: 96, height: 96, shapes: [
                  SvgShape.rect(31, 0, 34, 96, rx: 13, fill: c.accent),
                  SvgShape.rect(0, 31, 96, 34, rx: 13, fill: c.accent),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'pb', size: 50, gap: 26);
    },
    intro: (c) => [
      _in('pb-halo', const Tf(s: .82), 540, 0),
      _in('pb-ring', const Tf(s: .84), 680, 80),
      _pop('pb-plus', 100, 480),
      ..._nameIn('pb', 420),
    ],
  ),

  // 10 — Lens Tighten ----------------------------------------------------------
  SplashDef(
    id: 'med-lens-tighten',
    cat: 'medical',
    sub: 'clinic',
    name: 'Lens Tighten',
    line: 'The logo and the name come into focus from a soft blur while a thin ring closes in around them, like a lens finding focus.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lumenward', 'tagline': 'Specialist care, clearly explained', 'mark': 'spark', 'bg': '#0e1f2e', 'ink': '#eaf3fa', 'accent': '#7cc4e8', 'homeBg': '#f4f8fb', 'homeInk': '#0e1f2e'},
    build: (c) => Center(
      // The ring is the `data-fit-box`: 324 wide, padding 0 36, so the name
      // and the nowrap tagline keep to 252 px (`Line` sets a longer app name
      // smaller to that room, as engine.js fitName does).
      child: SizedBox(
        width: 324,
        height: 324,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('lt-ring', child: InsetShadow(color: cmix(c.accent, .70, c.bg), spread: 1.5, oval: true))),
          Center(
            child: SizedBox(
              width: 252,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part('lt-mark', child: c.mark(size: 64, color: c.accent)),
                const SizedBox(height: 20),
                Part('lt-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
                const SizedBox(height: 12),
                Part('lt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ]),
            ),
          ),
        ]),
      ),
    ),
    intro: (c) {
      Tk focus(String part, num delay, int dur, [double from = .96]) =>
          Tk(part, [Kf(o: 0, t: Tf(s: from), blur: 10), const Kf(o: 1, t: Tf(), blur: 0)], dur: dur, ease: Ease.out, delay: delay);
      return [
        _in('lt-ring', const Tf(s: 1.2), 760, 0),
        focus('lt-mark', 60, 520, .94),
        focus('lt-word', 280, 540, .98),
        _fadeUp('lt-tag', 480, 340, 6),
      ];
    },
  ),
];
