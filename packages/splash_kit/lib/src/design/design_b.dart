// Design & art splashes B (variants/dsn-b.js) — graphic design and AI image.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Design is craft over gimmick: precise curves, even stagger, one gesture per
// splash, no confetti, no loop behind the name. Every colour is the app's
// (accent, bg, ink or a mix); blur stays ≤ 8 px and is gone before the name.
// Marks traced by dots or pixels are sampled from the app's own mark
// (`Mark.samplePoints`), so any mark an app passes is drawn the same way.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the dsn-b.js helpers) ---------------------------------------

/// dsn-b.js `fadeUp` (default 320 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// dsn-b.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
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

/// `nameIn(c, pre, d)`: the name rises 8 px into place (no blur), the
/// tagline 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_fadeUp('$pre-word', d, 340, 8), _fadeUp('$pre-tag', d + 90, 280, 6)];

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// dsn-b.js `seeded(s)`: a fixed pseudo-random sequence (same every run).
double Function() _seeded(int s) => () {
      s = (s * 16807) % 2147483647;
      return s / 2147483647;
    };

// ---- Noise to Form geometry -------------------------------------------------------

const double _nfZ = 132;

/// One noise dot: its place on the mark (left / top of the 7 px dot,
/// `toFixed(1)`), where it starts (dx, dy, scale) and its delay.
typedef _Dot = ({double l, double t, double dx, double dy, double s, int d});

/// The 46 dots of Noise to Form: points on the mark, scattered by
/// `seeded(41)` (r() in the HTML's order: dx, dy, s, d).
List<_Dot> _noise(SplashArgs a) {
  final r = _seeded(41);
  const h = _nfZ / 2;
  return [
    for (final p in Mark.samplePoints(a.mark, _nfZ, 46))
      () {
        final dx = toFixed(r() * 300 - 150 + (h - p.dx) * .2, 1);
        final dy = toFixed(r() * 320 - 170 + (h - p.dy) * .2, 1);
        final s = toFixed(.5 + r() * .9, 2);
        final d = jsRound(r() * 140);
        return (l: toFixed(p.dx - 3.5, 1), t: toFixed(p.dy - 3.5, 1), dx: dx, dy: dy, s: s, d: d);
      }(),
  ];
}

// ---- Pixel Resolve geometry -------------------------------------------------------

const double _pxT = 160, _pxM = 120;

/// One block level of Pixel Resolve ([n] blocks a side): the coverage of
/// the mark per block, from 900 points along its strokes (each block
/// widened by about half the stroke width), as filled rects.
List<SvgShape> _pxLayer(SplashCtx c, List<Offset> pts, int n) {
  const r = (_pxM / 64) * 2.4; // about half the stroke width
  final tileBg = cmix(c.ink, .05, c.bg);
  final s = _pxT / n;
  final cnt = <int>[];
  for (var j = 0; j < n; j++) {
    for (var i = 0; i < n; i++) {
      final x0 = i * s - r, x1 = (i + 1) * s + r, y0 = j * s - r, y1 = (j + 1) * s + r;
      cnt.add(pts.where((p) => p.dx >= x0 && p.dx < x1 && p.dy >= y0 && p.dy < y1).length);
    }
  }
  final mx = math.max(1, cnt.fold<int>(0, math.max));
  return [
    for (var idx = 0; idx < cnt.length; idx++)
      if (jsRound(math.min(1, math.sqrt(cnt[idx] / mx) * 1.05) * 100) case final p when p >= 6)
        SvgShape.rect((idx % n) * s, (idx ~/ n) * s, s + .4, s + .4, fill: cmix(c.accent, p / 100, tileBg)),
  ];
}

final List<SplashDef> designB = [
  // ===================== GRAPHIC DESIGN =======================================

  // 1 — Shape Primitives -------------------------------------------------------
  SplashDef(
    id: 'dsn-shape-primitives',
    cat: 'design',
    sub: 'graphics',
    name: 'Shape Primitives',
    line: 'A circle, a square and a triangle drop into a row one after another, then slide together and nest into one compact badge.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Shapeyard',
      'tagline': 'Shapes into brands',
      'mark': 'monogram',
      'bg': '#15171f',
      'ink': '#f5f1e8',
      'accent': '#ff7a59',
      'homeBg': '#f7f5f0',
      'homeInk': '#15171f',
    },
    build: (c) {
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('sh-sq', child: _box(112, 112, c.accent, BorderRadius.circular(28)))),
          Positioned(
            left: 20,
            top: 20,
            width: 72,
            height: 72,
            child: Part('sh-ci', child: Part('sh-cx', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle)))),
          ),
          Positioned(
            left: 36,
            top: 34,
            width: 40,
            height: 40,
            child: Part('sh-tr',
                child: Part('sh-tx',
                    child: SvgPaint(
                      shapes: [SvgShape.path('M20 6.5 35 32.5H5Z', fill: c.accent, stroke: c.accent, width: 3)],
                      viewBox: const Rect.fromLTWH(0, 0, 40, 40),
                      width: 40,
                      height: 40,
                    ))),
          ),
        ]),
      );
      return _col(c, art, pre: 'sh', font: 'grotesk', size: 46, gap: 34);
    },
    intro: (c) {
      Tk drop(String p, int delay) => Tk(p, const [Kf(o: 0, t: Tf(y: -48)), Kf(o: 1, off: .35), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: delay);
      return [
        // Beat 1: the three primitives drop into a row, evenly staggered.
        drop('sh-ci', 0), drop('sh-sq', 90), drop('sh-tr', 180),
        // Beat 2: they slide together and nest (circle in square, triangle in circle).
        Tk('sh-cx', const [Kf(t: Tf(x: -124)), Kf(t: Tf())], dur: 400, ease: Ease.out, delay: 380),
        Tk('sh-tx', const [Kf(t: Tf(x: 118)), Kf(t: Tf())], dur: 400, ease: Ease.out, delay: 440),
        ..._nameIn('sh', 600),
      ];
    },
  ),

  // 2 — Selection Box ----------------------------------------------------------
  SplashDef(
    id: 'dsn-selection-box',
    cat: 'design',
    sub: 'graphics',
    name: 'Selection Box',
    line: 'A dashed selection marquee is dragged open from one corner, square handles snap onto its corners, and the logo fills the box.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Boundbox',
      'tagline': 'Select, shape, ship',
      'mark': 'brush',
      'bg': '#f5f6fa',
      'ink': '#161a2c',
      'accent': '#4058e0',
      'homeBg': '#ffffff',
      'homeInk': '#161a2c',
    },
    build: (c) {
      const w = 164.0;
      // `<line>`: SVG's own butt caps, dashes 6 / 5.
      Widget edge(String cls, double x1, double y1, double x2, double y2) => Positioned(
            left: 0,
            top: 0,
            width: w,
            height: w,
            child: Part(cls,
                child: SvgPaint(
                  shapes: [SvgShape.path('M$x1 ${y1}L$x2 $y2', stroke: c.accent, width: 1.6, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: const [6, 5])],
                  viewBox: const Rect.fromLTWH(0, 0, w, w),
                  width: w,
                  height: w,
                )),
          );
      var hi = 0;
      Widget handle(double x, double y) => Positioned(
            left: x - 5,
            top: y - 5,
            width: 10,
            height: 10,
            child: Part('sb-h${hi++}',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(2), border: Border.all(color: c.accent, width: 1.6)),
                )),
          );
      final art = SizedBox(
        width: w,
        height: w,
        child: Stack(clipBehavior: Clip.none, children: [
          edge('sb-t', 1, 1, w - 1, 1),
          edge('sb-l', 1, 1, 1, w - 1),
          edge('sb-r', w - 1, 1, w - 1, w - 1),
          edge('sb-b', 1, w - 1, w - 1, w - 1),
          Positioned(left: (w - 88) / 2, top: (w - 88) / 2, child: Part('sb-mark', child: c.mark(size: 88, color: c.ink))),
          handle(1, 1),
          handle(w - 1, 1),
          handle(w - 1, w - 1),
          handle(1, w - 1),
        ]),
      );
      return _col(c, art, pre: 'sb', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) {
      const d = 163.0;
      Tk edge(String p, ClipInset from, [Tf t0 = Tf.none]) =>
          Tk(p, [Kf(clip: from, t: t0), Kf(clip: ClipInset.pct(0, 0, 0, 0), t: Tf.none)], dur: 440, ease: Ease.inOut, delay: 40);
      return [
        // Beat 1: the marquee is dragged from the top-left corner to the bottom-right.
        edge('sb-t', ClipInset.pct(0, 1, 0, 0)),
        edge('sb-l', ClipInset.pct(0, 0, 1, 0)),
        edge('sb-r', ClipInset.pct(0, 0, 1, 0), const Tf(x: -d)),
        edge('sb-b', ClipInset.pct(0, 1, 0, 0), const Tf(y: -d)),
        // Beat 2: handles snap on, one corner after another.
        for (var i = 0; i < 4; i++) Tk('sb-h$i', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.pop, delay: 440 + i * 40),
        // Beat 3: the logo fills the selection.
        Tk('sb-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 500),
        ..._nameIn('sb', 600),
      ];
    },
  ),

  // 3 — Align Guides -----------------------------------------------------------
  SplashDef(
    id: 'dsn-align-guides',
    cat: 'design',
    sub: 'graphics',
    name: 'Align Guides',
    line: 'A baseline guide draws across; a circle, a square and a triangle drop onto it from above and below and bounce flush, then two equal-spacing markers pop between them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Snapline',
      'tagline': 'Every edge in line',
      'mark': 'arch',
      'bg': '#0f1a24',
      'ink': '#eef3f7',
      'accent': '#ff5a9e',
      'homeBg': '#f5f8fa',
      'homeInk': '#0f1a24',
    },
    build: (c) {
      // Three 52 px shapes 30 px apart, sitting on a guide that overhangs them by 20 px.
      const z = 52.0, g = 30.0;
      Widget shape(int i, Widget inner) => Positioned(left: i * (z + g), top: 0, width: z, height: z, child: Part('ag-s$i', child: inner));
      Widget gap(int i) => Positioned(
            left: z + i * (z + g),
            top: z / 2 - 8,
            width: g,
            height: 16,
            child: Part('ag-g$i',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, g, 16), width: g, height: 16, shapes: [
                  SvgShape.path('M4 8H26M4 4V12M26 4V12', stroke: c.accent, width: 1.5),
                ])),
          );
      final art = SizedBox(
        width: 3 * z + 2 * g,
        height: z + 2,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -20, top: z, width: 3 * z + 2 * g + 40, height: 1.5, child: Part('ag-line', origin: Alignment.centerLeft, child: ColoredBox(color: c.accent))),
          shape(0, DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
          shape(1, DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(8)))),
          shape(2, SvgPaint(viewBox: const Rect.fromLTWH(0, 0, z, z), width: z, height: z, shapes: [SvgShape.path('M26 0L52 52H0Z', fill: cmix(c.ink, .55, c.bg))])),
          gap(0),
          gap(1),
        ]),
      );
      return _col(c, art, pre: 'ag', font: 'sans', size: 46, gap: 40);
    },
    intro: (c) {
      const from = [-46.0, 40.0, -30.0];
      return [
        // Beat 1: the baseline guide draws from the left.
        Tk('ag-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 340, ease: Ease.inOut, delay: 0),
        // Beat 2: the shapes drop onto it from above and below and bounce flush.
        for (var i = 0; i < 3; i++) ...[
          _fadeIn('ag-s$i', 120 + i * 80, 160),
          Tk('ag-s$i', [Kf(t: Tf(y: from[i])), const Kf(t: Tf())], spring: Spring.pop, delay: 120 + i * 80),
        ],
        // Beat 3: equal-spacing markers pop open between them.
        for (var i = 0; i < 2; i++) Tk('ag-g$i', const [Kf(o: 0, t: Tf(sx: .2)), Kf(o: 1, t: Tf(sx: 1))], dur: 240, ease: Ease.out, delay: 460 + i * 50),
        ..._nameIn('ag', 600),
      ];
    },
  ),

  // 4 — Pen Points -------------------------------------------------------------
  SplashDef(
    id: 'dsn-pen-points',
    cat: 'design',
    sub: 'graphics',
    name: 'Pen Points',
    line: 'Square anchor points appear one by one around an empty outline, and a pen stroke joins them into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Nodework',
      'tagline': 'Point by point, perfect',
      'mark': 'star',
      'bg': '#fbf7ef',
      'ink': '#1f1b16',
      'accent': '#c2491f',
      'homeBg': '#fffdf8',
      'homeInk': '#1f1b16',
    },
    build: (c) {
      const z = 128.0;
      // Ten anchors on the outline, the first where the draw begins
      // (`sample(svg, 10, {first, start})`, left / top `toFixed(1)`).
      final pts = Mark.samplePoints(c.a.mark, z, 10, first: true, start: true);
      final art = SizedBox(
        width: z,
        height: z,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: c.markPieces('pp-m', size: z, color: c.accent)),
          for (var i = 0; i < pts.length; i++)
            Positioned(
              left: toFixed(pts[i].dx - 4.5, 1),
              top: toFixed(pts[i].dy - 4.5, 1),
              width: 9,
              height: 9,
              child: Part('pp-a$i',
                  child: DecoratedBox(decoration: BoxDecoration(color: c.bg, border: Border.all(color: c.ink, width: 1.6)))),
            ),
        ]),
      );
      return _col(c, art, pre: 'pp', size: 48, gap: 30);
    },
    intro: (c) {
      final k = c.a.mark;
      // `shapes`: every path / circle / rect … in DOM order (= Mark.shapes);
      // the first is drawn by the pen, the rest after it. Filled pieces
      // (dots) and a monogram's letter are the `rest`: they fade in.
      final pieces = Mark.isImageLogo(k) ? const <SvgShape>[] : Mark.shapes(k, const Color(0xFF000000));
      return [
        // Beat 1: the anchors land one by one (each ahead of the stroke).
        for (var i = 0; i < 10; i++)
          Tk('pp-a$i', const [
            Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1), off: .22),
            Kf(o: 1, t: Tf(s: 1), off: .8, ease: Ease.exit),
            Kf(o: 0, t: Tf(s: .6), off: 1),
          ], dur: 800 - i * 45, ease: Ease.linear, delay: i * 45),
        // Beat 2: the pen stroke joins them at an even pace, then any inner lines.
        if (Mark.isImageLogo(k)) Moves.draw('pp-m0', 140, 520, Ease.linear),
        for (var i = 0; i < pieces.length; i++)
          if (!Mark.drawsOn(pieces[i]))
            _fadeIn('pp-m$i', 600, 240)
          else if (i == 0)
            Moves.draw('pp-m0', 140, 520, Ease.linear)
          else
            Moves.draw('pp-m$i', 560 + (i - 1) * 60, 260, Ease.out),
        if (Mark.isMonogram(k)) _fadeIn('pp-mL', 600, 240),
        ..._nameIn('pp', 600),
      ];
    },
  ),

  // ===================== AI IMAGE =============================================

  // 5 — Noise to Form ----------------------------------------------------------
  SplashDef(
    id: 'dsn-noise-to-form',
    cat: 'design',
    sub: 'aiart',
    name: 'Noise to Form',
    line: 'A scattered field of dots drifts together into the shape of the logo, which then resolves into a clean line.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Seedform',
      'tagline': 'From noise to picture',
      'mark': 'leaf',
      'bg': '#0e0f1d',
      'ink': '#eef0ff',
      'accent': '#8f7bff',
      'homeBg': '#f6f6fc',
      'homeInk': '#0e0f1d',
    },
    build: (c) {
      final dots = _noise(c.a);
      final art = SizedBox(
        width: _nfZ,
        height: _nfZ,
        child: Stack(clipBehavior: Clip.none, children: [
          // The dots come first (under the clean mark).
          for (var i = 0; i < dots.length; i++)
            Positioned(
              left: dots[i].l,
              top: dots[i].t,
              width: 7,
              height: 7,
              child: Part('nf-d$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
            ),
          Positioned.fill(child: Part('nf-mark', child: c.mark(size: _nfZ, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'nf', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) {
      final dots = _noise(c.a);
      return [
        // Beat 1: the noise appears where it lies and drifts into the shape.
        for (var i = 0; i < dots.length; i++) ...[
          Tk('nf-d$i', [Kf(t: Tf(x: dots[i].dx, y: dots[i].dy, s: dots[i].s)), const Kf(t: Tf())], dur: 560, ease: Ease.inOut, delay: 40 + dots[i].d),
          // One opacity track: in, hold, out under the clean line.
          Tk('nf-d$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: .9, off: .2),
            Kf(o: .9, off: .74, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 900 - dots[i].d, ease: Ease.linear, delay: dots[i].d * .3),
        ],
        // Beat 2: the clean mark resolves over the cluster.
        Tk('nf-mark', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 600),
        ..._nameIn('nf', 620),
      ];
    },
  ),

  // 6 — Denoise ----------------------------------------------------------------
  SplashDef(
    id: 'dsn-denoise',
    cat: 'design',
    sub: 'aiart',
    name: 'Denoise',
    line: 'The logo starts as a faint blur on a canvas and sharpens in four quick steps, each lighting one progress tick, like an image resolving.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Clearmuse',
      'tagline': 'Clearer with every pass',
      'mark': 'sun',
      'bg': '#1b1325',
      'ink': '#f8eefc',
      'accent': '#ff9ad5',
      'homeBg': '#faf5fc',
      'homeInk': '#1b1325',
    },
    build: (c) {
      final off = cmix(c.ink, .18, c.bg);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('dn-tile',
            child: SizedBox(
              width: 156,
              height: 156,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Stack(fit: StackFit.expand, children: [
                  RadialGlow.circleAt(colors: [cmix(c.accent, .22, c.bg), cmix(c.accent, .08, c.bg)], stops: const [0, 1], at: const Offset(.5, .42)),
                  Center(child: Part('dn-mark', child: c.mark(size: 92, color: c.accent))),
                ]),
              ),
            )),
        const SizedBox(height: 16),
        Part('dn-ticks',
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Part.builder('dn-t$i', builder: (_, v) => _box(22, 4, v.color ?? off, BorderRadius.circular(2))),
              ],
            ])),
      ]);
      return _col(c, art, pre: 'dn', size: 46, gap: 26);
    },
    intro: (c) {
      // Four sharpening steps: a quick ease, then a short hold (8 → 5 → 2.5 → 1 → 0 px).
      const b = [8.0, 5.0, 2.5, 1.0, 0.0], o = [.3, .52, .72, .88, 1.0], tt = 680, at = [0, 150, 290, 430, 560];
      final kf = <Kf>[
        const Kf(blur: 8, o: 0, off: 0, ease: Ease.out),
        Kf(blur: 8, o: o[0], off: toFixed(110 / tt, 4), ease: Ease.linear),
      ];
      for (var i = 1; i < at.length; i++) {
        kf.add(Kf(blur: b[i - 1], o: o[i - 1], off: toFixed(at[i] / tt, 4), ease: Ease.out));
        kf.add(Kf(blur: b[i], o: o[i], off: math.min(1, toFixed((at[i] + 110) / tt, 4)), ease: Ease.linear));
      }
      if (kf.last.off! < 1) kf.add(const Kf(blur: 0, o: 1, off: 1));
      final off = cmix(c.ink, .18, c.bg);
      return [
        Tk('dn-tile', const [Kf(o: 0, t: Tf(s: .97)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        _fadeIn('dn-ticks', 60, 220),
        Tk('dn-mark', kf, dur: tt, ease: Ease.linear),
        // Each step lights one tick.
        for (var i = 0; i < 4; i++) Tk('dn-t$i', [Kf(color: off), Kf(color: c.accent)], dur: 140, ease: Ease.out, delay: at[i + 1], oklab: true),
        ..._nameIn('dn', 600),
      ];
    },
  ),

  // 7 — Prompt Caret -----------------------------------------------------------
  SplashDef(
    id: 'dsn-prompt-caret',
    cat: 'design',
    sub: 'aiart',
    name: 'Prompt Caret',
    line: 'A caret blinks in an empty prompt field, three dots type in after it, then the dots gather and turn into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Wordbloom',
      'tagline': 'Type it, see it',
      'mark': 'spark',
      'bg': '#f4f1fb',
      'ink': '#1c1630',
      'accent': '#7a3cf0',
      'homeBg': '#fbfaff',
      'homeInk': '#1c1630',
    },
    build: (c) {
      // Children are placed from the padding box: inside the 1.5 px border.
      const bw = 1.5;
      final art = Part('pc-field',
          child: SizedBox(
            width: 224,
            height: 60,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.ink, .03, c.bg),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: cmix(c.ink, .22, c.bg), width: bw),
                  ),
                ),
              ),
              Positioned(left: bw + 24, top: bw + 17, child: Part('pc-caret', child: _box(2, 26, c.accent, BorderRadius.circular(1)))),
              for (var i = 0; i < 3; i++)
                Positioned(
                  left: bw + 32 + i * 20,
                  top: bw + 25,
                  width: 10,
                  height: 10,
                  child: Part('pc-g$i', child: Part('pc-d$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle)))),
                ),
              Positioned(left: bw + 90, top: bw + 8, child: Part('pc-mark', child: c.mark(size: 44, color: c.accent))),
            ]),
          ));
      return _col(c, art, pre: 'pc', font: 'sans', size: 46, gap: 34);
    },
    intro: (c) {
      const tt = 640;
      double o(num t) => toFixed(t / tt, 4);
      const typed = [330, 400, 470];
      return [
        _fadeIn('pc-field', 0, 220),
        // The caret blinks once, then follows each typed dot, then rests out.
        Tk('pc-caret', [
          const Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: o(70)),
          Kf(o: 1, off: o(170), ease: Ease.out),
          Kf(o: 0, off: o(200)),
          Kf(o: 0, off: o(260), ease: Ease.out),
          Kf(o: 1, off: o(290)),
          Kf(o: 1, off: o(560), ease: Ease.exit),
          const Kf(o: 0, off: 1),
        ], dur: tt, ease: Ease.linear),
        Tk('pc-caret', [
          const Kf(t: Tf(), off: 0),
          for (var i = 0; i < typed.length; i++) ...[
            Kf(t: i > 0 ? Tf(x: 2.0 + i * 20) : const Tf(), off: o(typed[i]), ease: Ease.out),
            Kf(t: Tf(x: 22.0 + i * 20), off: o(typed[i] + 40)),
          ],
          const Kf(t: Tf(x: 62), off: 1),
        ], dur: tt, ease: Ease.linear),
        for (var i = 0; i < 3; i++) Tk('pc-d$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 140, ease: Ease.out, delay: typed[i]),
        // The dots gather to the centre and hand over to the logo.
        for (var i = 0; i < 3; i++)
          Tk('pc-g$i', [
            const Kf(o: 1, t: Tf(), off: 0, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: 75.0 - i * 20, s: .5), off: .75, ease: Ease.exit),
            Kf(o: 0, t: Tf(x: 75.0 - i * 20, s: .3), off: 1),
          ], dur: 300, ease: Ease.linear, delay: 560),
        Tk('pc-mark', const [Kf(o: 0, t: Tf(s: .6, rot: -30)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 620),
        ..._nameIn('pc', 610),
      ];
    },
  ),

  // 8 — Four Up ----------------------------------------------------------------
  SplashDef(
    id: 'dsn-four-up',
    cat: 'design',
    sub: 'aiart',
    name: 'Four Up',
    line: 'Four abstract image tiles fade in as a two-by-two grid; one is picked, the rest fade, and it grows to the centre carrying the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Pickfour',
      'tagline': 'Four takes, one favourite',
      'mark': 'knot',
      'bg': '#10181a',
      'ink': '#ecf6f3',
      'accent': '#5fe0b8',
      'homeBg': '#f4f9f7',
      'homeInk': '#10181a',
    },
    build: (c) {
      final a = c.accent, ink = c.ink, b = c.bg;
      const sz = Size(76, 76);
      Widget look(int i) => switch (i) {
            0 => DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(150, sz, [cmix(a, .8, ink), cmix(a, .35, b)]))),
            1 => RadialGlow.circleAt(colors: [cmix(a, .55, ink), a, cmix(a, .45, b)], stops: const [0, .45, 1], at: const Offset(.32, .30)),
            2 => DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(200, sz, [cmix(ink, .28, b), cmix(a, .6, b)]))),
            _ => RadialGlow.circleAt(colors: [a, cmix(ink, .18, b)], stops: const [0, .72], at: const Offset(.7, .72)),
          };
      const suns = [
        [54.0, 22.0, 16.0],
        [0.0, 0.0, 0.0],
        [18.0, 48.0, 20.0],
        [24.0, 20.0, 12.0],
      ];
      final sun = cmix(ink, .7, a);
      Widget tile(int part, int i, double x, double y) => Positioned(
            left: x,
            top: y,
            width: 76,
            height: 76,
            child: Part('fu-t$part',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(fit: StackFit.expand, children: [
                    look(i),
                    Positioned(
                      left: suns[i][0],
                      top: suns[i][1],
                      width: suns[i][2],
                      height: suns[i][2],
                      child: DecoratedBox(decoration: BoxDecoration(color: sun.withValues(alpha: sun.a * .7), shape: BoxShape.circle)),
                    ),
                    Positioned(left: 0, right: 0, top: 50.0 + i * 4, height: 1, child: ColoredBox(color: cmix(ink, .4, transparent))),
                  ]),
                )),
          );
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          tile(0, 0, 0, 0),
          tile(1, 2, 0, 84),
          tile(2, 3, 84, 84),
          Positioned(
            left: 16,
            top: 16,
            width: 128,
            height: 128,
            child: Part('fu-pick',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -6,
                    top: -6,
                    right: -6,
                    bottom: -6,
                    child: Part('fu-ring',
                        child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), border: Border.all(color: ink, width: 2)))),
                  ),
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(26),
                      child: Stack(fit: StackFit.expand, children: [
                        look(1),
                        Center(child: Part('fu-mark', child: c.mark(size: 68, color: b))),
                      ]),
                    ),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'fu', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      const at = [0, 120, 180];
      return [
        // Beat 1: the four take their places, evenly staggered.
        for (var i = 0; i < 3; i++)
          Tk('fu-t$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .38),
            Kf(o: 1, off: .7, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 640 - at[i], ease: Ease.linear, delay: at[i]),
        for (var i = 0; i < 3; i++) Tk('fu-t$i', const [Kf(t: Tf(s: .9)), Kf(t: Tf())], dur: 300, ease: Ease.out, delay: at[i]),
        Tk('fu-pick', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 60),
        // Beat 2: one is picked (a ring), then it grows to the centre.
        Tk('fu-ring', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 320),
        Tk('fu-pick', const [Kf(t: Tf(x: 42, y: -42, s: .594)), Kf(t: Tf())], dur: 420, ease: Ease.out, delay: 420),
        Tk('fu-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 560),
        ..._nameIn('fu', 620),
      ];
    },
  ),

  // 9 — Scan Render ------------------------------------------------------------
  SplashDef(
    id: 'dsn-scan-render',
    cat: 'design',
    sub: 'aiart',
    name: 'Scan Render',
    line: 'A soft band of light passes down a canvas; above it the logo is rendered in full colour, below it is still a faint draft.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Linecast',
      'tagline': 'Rendered in seconds',
      'mark': 'globe',
      'bg': '#08121f',
      'ink': '#e8f1ff',
      'accent': '#49b6ff',
      'homeBg': '#f3f7fc',
      'homeInk': '#08121f',
    },
    build: (c) {
      const z = 176.0;
      final rule = c.ink.withValues(alpha: c.ink.a * .07); // stroke-opacity .07
      final band = cmix(c.accent, .55, transparent);
      final art = Part('sr-tile',
          child: SizedBox(
            width: z,
            height: z,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
                ColoredBox(color: cmix(c.ink, .06, c.bg)),
                SvgPaint(
                  shapes: [for (var i = 0; i < 21; i++) SvgShape.path('M0 ${8 + i * 8}H$z', stroke: rule, width: 1, cap: StrokeCap.butt)],
                  viewBox: const Rect.fromLTWH(0, 0, z, z),
                  width: z,
                  height: z,
                ),
                Center(child: Opacity(opacity: .22, child: c.mark(size: 96, color: c.ink))),
                Part('sr-done',
                    child: Stack(fit: StackFit.expand, children: [
                      RadialGlow.circleAt(colors: [cmix(c.accent, .42, c.bg), cmix(c.accent, .14, c.bg)], stops: const [0, 1], at: const Offset(.5, .4)),
                      Center(child: c.mark(size: 96, color: c.ink)),
                    ])),
                Positioned(
                  left: 0,
                  right: 0,
                  top: -20,
                  height: 40,
                  child: Part('sr-band',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            // `transparent → c 50% → transparent`, mixed premultiplied.
                            colors: [band.withValues(alpha: 0), band, band.withValues(alpha: 0)],
                            stops: const [0, .5, 1],
                          ),
                        ),
                      )),
                ),
              ]),
            ),
          ));
      return _col(c, art, pre: 'sr', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('sr-tile', const [Kf(o: 0, t: Tf(s: .97)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      // The band and the rendered edge travel together, top to bottom.
      Tk('sr-done', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 600, ease: Ease.inOut, delay: 140),
      Tk('sr-band', const [Kf(t: Tf()), Kf(t: Tf(y: 176))], dur: 600, ease: Ease.inOut, delay: 140),
      Tk('sr-band', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .15),
        Kf(o: 1, off: .8, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 600, ease: Ease.linear, delay: 140),
      ..._nameIn('sr', 600),
    ],
  ),

  // 10 — Pixel Resolve ---------------------------------------------------------
  SplashDef(
    id: 'dsn-pixel-resolve',
    cat: 'design',
    sub: 'aiart',
    name: 'Pixel Resolve',
    line: 'The logo appears as a few big blocks, then finer and finer ones (4, 8, 16 a side), and cross-fades into the crisp line.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Pixelmoor',
      'tagline': 'Ideas in high resolution',
      'mark': 'cloud',
      'bg': '#fff7ee',
      'ink': '#22170f',
      'accent': '#e85d1f',
      'homeBg': '#fffbf6',
      'homeInk': '#22170f',
    },
    build: (c) {
      const off = (_pxT - _pxM) / 2;
      // Coverage of the mark per block, from points along its strokes.
      final pts = [for (final p in Mark.samplePoints(c.a.mark, _pxM, 900)) p + const Offset(off, off)];
      final art = Part('px-tile',
          child: SizedBox(
            width: _pxT,
            height: _pxT,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(clipBehavior: Clip.none, fit: StackFit.expand, children: [
                ColoredBox(color: cmix(c.ink, .05, c.bg)),
                for (final (i, n) in const [4, 8, 16].indexed)
                  Part('px-l$i', child: SvgPaint(shapes: _pxLayer(c, pts, n), viewBox: const Rect.fromLTWH(0, 0, _pxT, _pxT), width: _pxT, height: _pxT)),
                // The crisp mark is moved after the layers (on top).
                Positioned(left: off, top: off, width: _pxM, height: _pxM, child: Part('px-mark', child: c.mark(size: _pxM, color: c.accent))),
              ]),
            ),
          ));
      return _col(c, art, pre: 'px', size: 46, gap: 30);
    },
    intro: (c) {
      // Each level holds a beat, the next lands over it, then it goes.
      const at = [60, 240, 420];
      return [
        Tk('px-tile', const [Kf(o: 0, t: Tf(s: .97)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        for (var i = 0; i < 3; i++)
          () {
            final start = at[i], end = i < 2 ? at[i + 1] + 140 : 760, tt = end - start;
            double o(num t) => toFixed((t - start) / tt, 4);
            return Tk('px-l$i', [
              const Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: o(start + 110)),
              Kf(o: 1, off: o(end - 80), ease: Ease.exit),
              const Kf(o: 0, off: 1),
            ], dur: tt, ease: Ease.linear, delay: start);
          }(),
        Tk('px-mark', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 600),
        ..._nameIn('px', 620),
      ];
    },
  ),
];
