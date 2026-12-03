// Design and art splashes E (variants/dsn-e.js) — interior design and 3D &
// modelling. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Design is craft over gimmick: precise curves, even stagger, one gesture per
// splash, no confetti. Every colour is the app's accent, ink or background (or
// a mix of them); blur stays small and is gone before the name lands; nothing
// keeps moving behind the name.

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

// ---- Local helpers (the dsn-e.js helpers) -------------------------------------

/// dsn-e.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// dsn-e.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// dsn-e.js `blurIn` (default 340 ms, dy 8, blur 5 px).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy, 5);

/// dsn-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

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

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 340), _fadeUp('$pre-tag', d + 90, 280, 6)];

/// A round `radial-gradient(closest-side, colour, transparent)` patch.
Widget _glow(Color col) => ClipOval(child: RadialGlow(colors: [col, col.withValues(alpha: 0)]));

// ---- Axis Gizmo geometry --------------------------------------------------------

const double _agOx = 90, _agOy = 108, _agLen = 82;
final double _agCs = math.cos(math.pi / 6), _agSn = math.sin(math.pi / 6);

/// One axis: its direction, the line `d`, the head's place and angle (as the
/// HTML writes them, `toFixed(1)`), and the head's `transform-origin: 30% 50%`
/// (fill-box of `6,0 -12,-9 -12,9`: x −6.6) in viewBox units.
({String d, double ex, double ey, double ang, Offset origin}) _agAxis(double dx, double dy) {
  final ex = _agOx + dx * _agLen, ey = _agOy + dy * _agLen, ang = math.atan2(dy, dx) * 180 / math.pi;
  final d = 'M${_agOx + dx * 10} ${_agOy + dy * 10}L${toFixed(ex - dx * 8)} ${toFixed(ey - dy * 8)}';
  final fx = toFixed(ex), fy = toFixed(ey), fa = toFixed(ang);
  final r = fa * math.pi / 180;
  return (d: d, ex: fx, ey: fy, ang: fa, origin: Offset(fx - 6.6 * math.cos(r), fy - 6.6 * math.sin(r)));
}

// ---- Shading Pass geometry ------------------------------------------------------

/// The lamp's eight rays, r 10.5 → 15 round (17, 17), `toFixed(1)` as the HTML.
final String _shRays = [
  for (var i = 0; i < 8; i++)
    'M${toFixed(17 + math.cos(i * math.pi / 4) * 10.5)} ${toFixed(17 + math.sin(i * math.pi / 4) * 10.5)}'
        'L${toFixed(17 + math.cos(i * math.pi / 4) * 15)} ${toFixed(17 + math.sin(i * math.pi / 4) * 15)}',
].join();

// ---- Iso Build geometry ---------------------------------------------------------

const double _ibA = 34;
final double _ibCw = _ibA * math.cos(math.pi / 6), _ibCh = _ibA * math.sin(math.pi / 6);
final double _ibW = _ibCw * 2, _ibH = _ibA * 2;

/// The eight cells in the HTML's order (layer k, diagonal s, i; j = s − i).
final List<(int, int, int)> _ibCells = [
  for (var k = 0; k < 2; k++)
    for (var s = 0; s <= 2; s++)
      for (var i = 0; i < 2; i++)
        if (s - i >= 0 && s - i < 2) (i, s - i, k),
];

final List<SplashDef> designE = [
  // ===================== INTERIOR DESIGN ======================================

  // 1 — Window Light -----------------------------------------------------------
  SplashDef(
    id: 'dsn-window-light',
    cat: 'design',
    sub: 'interior',
    name: 'Window Light',
    line: 'A window frame draws itself on a wall, then a slanted patch of light falls from it across the floor.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Casement',
      'tagline': 'Rooms planned around the light',
      'mark': 'arch',
      'bg': '#efe7da',
      'ink': '#2b2620',
      'accent': '#e3a246',
      'homeBg': '#f8f4ee',
      'homeInk': '#2b2620',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 196);
      final pane = cmix(c.accent, .3, c.bg);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 220,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('wl-panes',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.rect(64, 8, 43, 55, fill: pane),
                  SvgShape.rect(113, 8, 43, 55, fill: pane),
                  SvgShape.rect(64, 69, 43, 55, fill: pane),
                  SvgShape.rect(113, 69, 43, 55, fill: pane),
                ])),
          ),
          // No stroke-linecap on the rect: butt ends while it draws on.
          drawn('wl-frame', SvgShape.rect(60, 4, 100, 124, rx: 3, stroke: c.ink, width: 6, cap: StrokeCap.butt)),
          drawn('wl-bars', SvgShape.path('M110 6V126M62 66H158', stroke: c.ink, width: 5)),
          drawn('wl-sill', SvgShape.path('M52 134H168', stroke: c.ink, width: 6)),
          drawn('wl-floor', SvgShape.path('M8 192H212', stroke: c.ink.withValues(alpha: .22), width: 3)),
          Positioned(
            left: 0,
            top: 140,
            width: 220,
            height: 50,
            child: Part('wl-light',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 50), width: 220, height: 50, shapes: [
                  SvgShape.path('M58 0L162 0L214 50L98 50Z', fill: cmix(c.accent, .72, c.bg)),
                  SvgShape.path('M110 0 156 50M60 25H188', stroke: c.bg, width: 5, opacity: .55, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'wl', size: 46, gap: 30);
    },
    intro: (c) => [
      _draw('wl-frame', 0, 420),
      _draw('wl-bars', 160, 320),
      _draw('wl-sill', 220, 300, Ease.out),
      _draw('wl-floor', 60, 420, Ease.out),
      _fadeIn('wl-panes', 320, 320),
      // The light falls from the sill down and across the floor.
      Tk('wl-light', [
        Kf(o: 0, clip: ClipInset.pct(0, 0, 1, 0), t: const Tf(skewX: -8)),
        Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0), t: const Tf(skewX: 0)),
      ], dur: 460, ease: Ease.out, delay: 380),
      ..._nameIn('wl', 520),
    ],
  ),

  // 2 — Tape Measure -----------------------------------------------------------
  SplashDef(
    id: 'dsn-tape-measure',
    cat: 'design',
    sub: 'interior',
    name: 'Tape Measure',
    line: 'A tape slides out of its case with tick marks along it, a dimension reads off above it, then the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Roomrule',
      'tagline': 'Measure once, plan it all',
      'mark': 'arch',
      'sale': '3.40 m',
      'bg': '#21303a',
      'ink': '#f3efe6',
      'accent': '#f2c440',
      'homeBg': '#f5f6f4',
      'homeInk': '#21303a',
    },
    build: (c) {
      const l = 186.0;
      final sale = (c.a.sale == null || c.a.sale!.isEmpty) ? '3.40 m' : c.a.sale!;
      final ticks = [
        for (var i = 0; i < 19; i++) SvgShape.path('M${4 + i * 10} 0L${4 + i * 10} ${i % 5 != 0 ? 6 : 11}', stroke: c.bg, width: 1.6, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ];
      final art = SizedBox(
        width: 271,
        height: 118,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 66,
            top: 0,
            width: l,
            height: 40,
            child: Part('tm-dim',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: Part.builder('tm-ext',
                        builder: (_, v) => SvgPaint(
                            viewBox: const Rect.fromLTWH(0, 0, l, 40),
                            draw: v.draw,
                            shapes: [SvgShape.path('M1 30H${l - 1}M1 22V38M${l - 1} 22V38', stroke: c.ink.withValues(alpha: .55), width: 2)])),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Part('tm-lab',
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          ColoredBox(
                            color: c.bg,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Line(sale, SplashFonts.grotesk(size: 16, weight: FontWeight.w600, color: c.ink, height: 1, ls: .02)),
                            ),
                          ),
                        ])),
                  ),
                ])),
          ),
          // The slot: overflow hidden over the tape.
          Positioned(
            left: 62,
            top: 64,
            width: l + 4,
            height: 24,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 2,
                  width: l + 4,
                  height: 20,
                  child: Part('tm-tape',
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .7, c.ink), borderRadius: BorderRadius.circular(2)))),
                        Positioned.fill(
                          child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, l + 4, 20), shapes: [
                            ...ticks,
                            SvgShape.rect(l - 2, 0, 6, 20, fill: c.ink),
                          ]),
                        ),
                      ])),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            top: 44,
            width: 68,
            height: 68,
            child: Part('tm-case',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                  child: Center(
                    // 30 × 30 border-box, a 6 px ring.
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.bg, .7, c.accent), width: 6)),
                    ),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'tm', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('tm-case', const [Kf(o: 0, t: Tf(x: -14, s: .92)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      // The tape pays out of the case: it slides right inside its slot.
      Tk('tm-tape', const [
        Kf(o: 0, t: Tf(xp: -1), off: 0),
        Kf(o: 1, t: Tf(xp: -.88), off: .12),
        Kf(o: 1, t: Tf()),
      ], dur: 520, ease: Ease.drawer, delay: 140),
      _draw('tm-ext', 380, 360, Ease.out),
      Tk('tm-lab', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 520),
      ..._nameIn('tm', 580),
    ],
  ),

  // ===================== 3D & MODELLING =======================================

  // 3 — Wire Cube --------------------------------------------------------------
  SplashDef(
    id: 'dsn-wire-cube',
    cat: 'design',
    sub: 'model3d',
    name: 'Wire Cube',
    line: 'A cube’s edges draw one face after another, then the whole wireframe turns 30° and settles.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Edgeloop',
      'tagline': 'Model it from the first vertex',
      'mark': 'globe',
      'bg': '#0f1320',
      'ink': '#e6ebf5',
      'accent': '#7ea4ff',
      'homeBg': '#f3f5fa',
      'homeInk': '#0f1320',
    },
    build: (c) {
      const s = 104.0, z = s / 2;
      // (part, its own rotateY, stroke colour). The cube is a nested
      // preserve-3d box of see-through faces; each face's screen matrix is
      // perspective(720px) (origin the cube's centre) · the cube's turn ·
      // rotateY(face) translateZ(52px), all about the face's centre. Painted
      // far → near (back, right, left, front): at rotateY 14…44° that is the
      // depth order Chrome sorts them into, and it never changes.
      final faces = [
        ('wc-back', 180.0, c.ink.withValues(alpha: .4)),
        ('wc-right', 90.0, c.ink.withValues(alpha: .55)),
        ('wc-left', -90.0, c.ink.withValues(alpha: .55)),
        ('wc-front', 0.0, c.accent),
      ];
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Builder(builder: (ctx) {
          final cube = Part.valuesOf(ctx, 'wc-cube').t;
          // No track (outside a timeline): the inline transform.
          final rx = cube == Tf.none ? -24.0 : cube.rotX, ry = cube == Tf.none ? 14.0 : cube.rotY;
          return Stack(clipBehavior: Clip.none, children: [
            for (final (part, fy, col) in faces)
              Positioned(
                left: 88 - z,
                top: 88 - z,
                width: s,
                height: s,
                child: Transform(
                  transform: Matrix4.translationValues(z, z, 0)
                    ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / 720))
                    ..rotateX(rx * math.pi / 180)
                    ..rotateY(ry * math.pi / 180)
                    ..rotateY(fy * math.pi / 180)
                    ..translateByDouble(0, 0, z, 1)
                    ..translateByDouble(-z, -z, 0, 1),
                  child: Part.builder(part,
                      builder: (_, v) => SvgPaint(
                          viewBox: const Rect.fromLTWH(0, 0, s, s),
                          width: s,
                          height: s,
                          draw: v.draw,
                          // No stroke-linecap: butt ends while it draws on.
                          shapes: [SvgShape.rect(0, 0, s, s, stroke: col, width: 3.5, cap: StrokeCap.butt)])),
                ),
              ),
          ]);
        }),
      );
      return _col(c, art, pre: 'wc', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) {
      const order = ['wc-front', 'wc-right', 'wc-left', 'wc-back'];
      return [
        for (var i = 0; i < order.length; i++) _draw(order[i], i * 70, 380),
        // The turn: 30° about the vertical axis, settling on a soft spring.
        Tk('wc-cube', const [Kf(t: Tf(rotX: -24, rotY: 14)), Kf(t: Tf(rotX: -24, rotY: 44))], spring: Spring.soft, delay: 420),
        ..._nameIn('wc', 540),
      ];
    },
  ),

  // 4 — Clay Squash ------------------------------------------------------------
  SplashDef(
    id: 'dsn-clay-squash',
    cat: 'design',
    sub: 'model3d',
    name: 'Clay Squash',
    line: 'A ball of clay drops, squashes flat on landing, springs back up once and settles as the logo’s backdrop.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Kneadle',
      'tagline': 'Sculpt it like clay',
      'mark': 'spark',
      'bg': '#f4ebe2',
      'ink': '#3a2a23',
      'accent': '#cf7650',
      'homeBg': '#faf6f1',
      'homeInk': '#3a2a23',
    },
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 23, top: 132, width: 104, height: 16, child: Part('cs-shadow', child: _glow(cmix(c.ink, .26, c.bg)))),
          Positioned(
            left: 11,
            top: 6,
            width: 128,
            height: 128,
            child: Part('cs-drop',
                child: Part('cs-ball',
                    origin: Alignment.bottomCenter,
                    child: Stack(children: [
                      Positioned.fill(
                        child: ClipOval(
                          child: RadialGlow.circleAt(
                            colors: [cmix(c.accent, .62, c.bg), c.accent, cmix(c.accent, .74, c.ink)],
                            stops: const [0, .46, 1],
                            at: const Offset(.36, .3),
                          ),
                        ),
                      ),
                      Center(child: Part('cs-mark', child: c.mark(size: 62, color: c.bg))),
                    ]))),
          ),
        ]),
      );
      return _col(c, art, pre: 'cs', size: 48, gap: 22);
    },
    intro: (c) {
      const fall = Cubic(.5, 0, .85, .55), rise = Cubic(.2, .6, .4, 1);
      return [
        Tk('cs-drop', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out),
        // Drop (gravity), land, one small rebound, land again and rest.
        Tk('cs-drop', const [
          Kf(t: Tf(y: -190), off: 0, ease: fall),
          Kf(t: Tf(y: 0), off: .36, ease: rise),
          Kf(t: Tf(y: -18), off: .56, ease: fall),
          Kf(t: Tf(y: 0), off: .72, ease: Ease.out),
          Kf(t: Tf(y: 0), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 20),
        Tk('cs-ball', const [
          Kf(t: Tf(sx: .94, sy: 1.08), off: 0, ease: Ease.linear),
          Kf(t: Tf(sx: .94, sy: 1.08), off: .33, ease: Ease.out),
          Kf(t: Tf(sx: 1.2, sy: .8), off: .42, ease: Ease.inOut),
          Kf(t: Tf(sx: .95, sy: 1.06), off: .58, ease: Ease.inOut),
          Kf(t: Tf(sx: 1.06, sy: .95), off: .76, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 20),
        Tk('cs-shadow', const [
          Kf(o: 0, t: Tf(sx: .4), off: 0, ease: fall),
          Kf(o: 1, t: Tf(sx: 1.15), off: .38, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 20),
        Tk('cs-mark', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 500),
        ..._nameIn('cs', 560),
      ];
    },
  ),

  // 5 — Axis Gizmo -------------------------------------------------------------
  SplashDef(
    id: 'dsn-axis-gizmo',
    cat: 'design',
    sub: 'model3d',
    name: 'Axis Gizmo',
    line: 'An origin point appears and three axis arrows draw out of it, up, left and right, each in one of the app’s colours.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Tripoint',
      'tagline': 'Every angle, in your hands',
      'mark': 'globe',
      'bg': '#17161e',
      'ink': '#eceaf2',
      'accent': '#ff8d5c',
      'homeBg': '#f6f5f9',
      'homeInk': '#17161e',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 168);
      const box = Size(180, 168);
      final axes = [
        ('y', c.ink, 0.0, -1.0),
        ('x', c.accent, _agCs, _agSn),
        ('z', cmix(c.ink, .5, c.bg), -_agCs, _agSn),
      ];
      Widget layer(List<SvgShape> s, [double draw = 1]) => SvgPaint(viewBox: vb, width: 180, height: 168, draw: draw, shapes: s);
      final art = SizedBox(
        width: 180,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('ag-ring',
                builder: (_, v) => layer([SvgShape.ellipse(_agOx, _agOy, 44, 25, rot: 180, stroke: c.ink.withValues(alpha: .22), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter)], v.draw)),
          ),
          for (final (k, col, dx, dy) in axes) ...() {
            final a = _agAxis(dx, dy);
            return [
              Positioned.fill(child: Part.builder('ag-line-$k', builder: (_, v) => layer([SvgShape.path(a.d, stroke: col, width: 5)], v.draw))),
              // transform-box: fill-box; transform-origin: 30% 50% — a
              // uniform scale, so about the same point on screen.
              Positioned.fill(
                child: Part('ag-head-$k',
                    origin: svgOrigin(box, vb, a.origin.dx, a.origin.dy),
                    child: layer([SvgShape.path('M6 0L-12 -9L-12 9Z', fill: col, stroke: col, width: 3, xf: SvgXf(x: a.ex, y: a.ey, rot: a.ang))])),
              ),
            ];
          }(),
          Positioned.fill(child: Part('ag-o', origin: svgOrigin(box, vb, _agOx, _agOy), child: layer([SvgShape.circle(_agOx, _agOy, 7, fill: c.ink)]))),
        ]),
      );
      return _col(c, art, pre: 'ag', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) {
      const ks = ['y', 'x', 'z'];
      return [
        Moves.scaleIn('ag-o', 0, from: .4, spring: Spring.snappy),
        _draw('ag-ring', 120, 520, Ease.inOut),
        for (var i = 0; i < 3; i++) _draw('ag-line-${ks[i]}', 100 + i * 70, 340, Ease.out),
        for (var i = 0; i < 3; i++) Tk('ag-head-${ks[i]}', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 360 + i * 70),
        ..._nameIn('ag', 540),
      ];
    },
  ),

  // 6 — Mesh Floor -------------------------------------------------------------
  SplashDef(
    id: 'dsn-mesh-floor',
    cat: 'design',
    sub: 'model3d',
    name: 'Mesh Floor',
    line: 'A perspective floor grid fades up from the near edge to the horizon, and the logo rises out of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Gridspan',
      'tagline': 'Build worlds on a grid',
      'mark': 'globe',
      'bg': '#0c1a1a',
      'ink': '#e2f2ee',
      'accent': '#3fd6ad',
      'homeBg': '#f2f8f6',
      'homeInk': '#0c1a1a',
    },
    build: (c) {
      const w = 300.0, h = 104.0, f0 = 96.0, f1 = 204.0, n = 10, rows = 6;
      final st = c.accent.withValues(alpha: .5);
      SvgShape line(double x1, double y1, double x2, double y2) => SvgShape.path('M$x1 ${y1}L$x2 $y2', stroke: st, width: 1.5);
      final shapes = [
        for (var i = 0; i <= n; i++) line(toFixed(f0 + (f1 - f0) * i / n), 0, toFixed(w * i / n), h),
        for (var k = 0; k <= rows; k++) ...() {
          final t = math.pow(k / rows, 1.7).toDouble(), y = toFixed(h * t);
          return [line(toFixed(f0 * (1 - t)), y, toFixed(f1 + (w - f1) * t), y)];
        }(),
      ];
      final art = SizedBox(
        width: w,
        height: h + 104,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 90, top: 84, width: 120, height: 40, child: Part('mf-glow', child: _glow(cmix(c.accent, .45, c.bg)))),
          Positioned(
            left: 0,
            top: 104,
            width: w,
            height: h,
            child: Part('mf-grid', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, h), width: w, height: h, shapes: shapes)),
          ),
          Positioned(
            left: 100,
            top: 0,
            width: 100,
            height: 106,
            // clip-path: inset(-20px -20px 0 -20px) — only the floor line cuts it.
            child: ShapeClip(
              const ClipInset(Len(-20), Len(-20), Len(0), Len(-20)),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 8, top: 12, child: Part('mf-mark', child: c.mark(size: 84, color: c.ink))),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'mf', font: 'grotesk', size: 46, gap: 22);
    },
    intro: (c) => [
      // The floor fades up from the near edge toward the horizon.
      Tk('mf-grid', [Kf(o: 0, clip: ClipInset.pct(1, 0, 0, 0)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 480, ease: Ease.out),
      Tk('mf-glow', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: 260),
      // The mark rises out of the floor.
      Tk('mf-mark', const [Kf(o: 0, t: Tf(y: 96), off: 0), Kf(o: 1, off: .3), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 280),
      ..._nameIn('mf', 560),
    ],
  ),

  // 7 — Extrude ----------------------------------------------------------------
  SplashDef(
    id: 'dsn-extrude',
    cat: 'design',
    sub: 'model3d',
    name: 'Extrude',
    line: 'A flat logo tile gains depth: four darker copies slide out behind it one after another, like an extrusion.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Depthwise',
      'tagline': 'From flat to form',
      'mark': 'star',
      'bg': '#f1eee8',
      'ink': '#1d1b26',
      'accent': '#5b4bd4',
      'homeBg': '#faf9f6',
      'homeInk': '#1d1b26',
    },
    build: (c) {
      const t = 116.0, step = 5.0, n = 4;
      final r30 = BorderRadius.circular(30);
      final art = SizedBox(
        width: t + n * step,
        height: t + n * step,
        child: Stack(clipBehavior: Clip.none, children: [
          // Farthest first (k = 4 … 1).
          for (var k = n; k >= 1; k--)
            Positioned(
              left: k * step,
              top: k * step,
              width: t,
              height: t,
              child: Part('ex-copy$k', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, (100 - k * 14) / 100, c.ink), borderRadius: r30))),
            ),
          Positioned(
            left: 0,
            top: 0,
            width: t,
            height: t,
            child: Part('ex-front',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: r30),
                  child: Center(child: c.mark(size: 66, color: c.bg)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ex', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('ex-front', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
      // Each layer starts hidden right under the front tile and slides out
      // (sorted nearest first: k = 1 … 4).
      for (var i = 0; i < 4; i++)
        Tk('ex-copy${i + 1}', [
          Kf(o: 0, t: Tf(x: -(i + 1) * 5.0, y: -(i + 1) * 5.0), off: 0),
          const Kf(o: 1, off: .2),
          const Kf(o: 1, t: Tf()),
        ], dur: 360, ease: Ease.out, delay: 240 + i * 60),
      ..._nameIn('ex', 540),
    ],
  ),

  // 8 — Turntable --------------------------------------------------------------
  SplashDef(
    id: 'dsn-turntable',
    cat: 'design',
    sub: 'model3d',
    name: 'Turntable',
    line: 'The logo turns on its vertical axis from 60° to face front over a soft shadow on a turntable, then stops.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Plinth',
      'tagline': 'Present every model in the round',
      'mark': 'globe',
      'bg': '#1a1714',
      'ink': '#f4efe7',
      'accent': '#cda66b',
      'homeBg': '#f8f5f0',
      'homeInk': '#1a1714',
    },
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('tt-disc',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 200, 168),
                    draw: v.draw,
                    shapes: [SvgShape.ellipse(100, 146, 86, 16, rot: 180, stroke: c.ink.withValues(alpha: .28), width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned(left: 46, top: 136, width: 108, height: 20, child: Part('tt-shadow', child: _glow(cmix(c.ink, .3, c.bg)))),
          Positioned(left: 44, top: 22, child: Part('tt-spin', child: c.mark(size: 112, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'tt', size: 50, gap: 24);
    },
    intro: (c) => [
      _draw('tt-disc', 0, 480, Ease.inOut),
      Tk('tt-spin', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 80),
      Tk('tt-spin', const [Kf(t: Tf(persp: 600, rotY: 60)), Kf(t: Tf(persp: 600, rotY: 0))], dur: 760, ease: Ease.drawer, delay: 80),
      Tk('tt-shadow', const [Kf(o: 0, t: Tf(sx: .55)), Kf(o: 1, t: Tf(sx: 1))], dur: 720, ease: Ease.out, delay: 80),
      ..._nameIn('tt', 520),
    ],
  ),

  // 9 — Iso Build --------------------------------------------------------------
  SplashDef(
    id: 'dsn-iso-build',
    cat: 'design',
    sub: 'model3d',
    name: 'Iso Build',
    line: 'Eight small isometric cubes drop into place one by one, 50 ms apart, and stack into one neat block.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Cubewright',
      'tagline': 'Block out your idea in minutes',
      'mark': 'monogram',
      'bg': '#fbf6ee',
      'ink': '#272320',
      'accent': '#de6a40',
      'homeBg': '#fffcf7',
      'homeInk': '#272320',
    },
    build: (c) {
      final cw = _ibCw, ch = _ibCh, w = _ibW, h = _ibH;
      final top = cmix(c.accent, .52, c.bg);
      // viewBox and width are written `toFixed(2)`.
      final vw = toFixed(w, 2);
      final cube = SvgPaint(viewBox: Rect.fromLTWH(0, 0, vw, h), width: vw, height: h, shapes: [
        SvgShape.path('M$cw 0L$w ${ch}L$cw ${ch * 2}L0 ${ch}Z', fill: top),
        SvgShape.path('M0 ${ch}L$cw ${ch * 2}L$cw ${h}L0 ${h - ch}Z', fill: c.accent),
        SvgShape.path('M$cw ${ch * 2}L$w ${ch}L$w ${h - ch}L$cw ${h}Z', fill: cmix(c.accent, .7, c.ink)),
        SvgShape.path('M$cw ${ch * 2}V$h', stroke: top.withValues(alpha: top.a * .5), width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ]);
      final pos = [for (final (i, j, k) in _ibCells) ((i - j) * cw, (i + j) * ch - k * _ibA)];
      final minX = pos.map((p) => p.$1).reduce(math.min), minY = pos.map((p) => p.$2).reduce(math.min);
      final bw = w + (pos.map((p) => p.$1).reduce(math.max) - minX), bh = h + (pos.map((p) => p.$2).reduce(math.max) - minY);
      final art = SizedBox(
        width: toFixed(bw),
        height: toFixed(bh),
        child: Stack(clipBehavior: Clip.none, children: [
          for (var n = 0; n < pos.length; n++)
            Positioned(left: toFixed(pos[n].$1 - minX, 2), top: toFixed(pos[n].$2 - minY, 2), child: Part('ib-c$n', child: cube)),
        ]),
      );
      return _col(c, art, pre: 'ib', font: 'grotesk', size: 44, gap: 28);
    },
    intro: (c) => [
      for (var n = 0; n < _ibCells.length; n++)
        Tk('ib-c$n', const [Kf(o: 0, t: Tf(y: -26), off: 0), Kf(o: 1, off: .3), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: n * 50),
      ..._nameIn('ib', 560),
    ],
  ),

  // 10 — Shading Pass ----------------------------------------------------------
  SplashDef(
    id: 'dsn-shading-pass',
    cat: 'design',
    sub: 'model3d',
    name: 'Shading Pass',
    line: 'A small lamp travels over a flat disc and the shading follows it, turning the disc into a lit sphere that rests.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Shadeworks',
      'tagline': 'Light every surface right',
      'mark': 'globe',
      'bg': '#11151d',
      'ink': '#eef1f6',
      'accent': '#6c9cf0',
      'homeBg': '#f4f6fa',
      'homeInk': '#11151d',
    },
    build: (c) {
      const r = 138.0, l = 400.0;
      final art = SizedBox(
        width: 220,
        height: 186,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 58, top: 160, width: 120, height: 22, child: Part('sh-cast', child: _glow(const Color(0x6B000000)))),
          Positioned(
            left: 41,
            top: 18,
            width: r,
            height: r,
            // border-radius: 50%; overflow: hidden.
            child: Part('sh-ball',
                child: ClipOval(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: ColoredBox(color: cmix(c.accent, .82, c.bg))),
                    Positioned(
                      left: r / 2 - l / 2,
                      top: r / 2 - l / 2,
                      width: l,
                      height: l,
                      child: Part('sh-light',
                          child: ClipOval(
                            child: RadialGlow.circleAt(
                              colors: [cmix(c.accent, .4, c.ink), c.accent, cmix(c.accent, .48, c.bg), cmix(c.accent, .22, c.bg)],
                              stops: const [0, .17, .40, .54],
                            ),
                          )),
                    ),
                  ]),
                )),
          ),
          // The light: a lamp glyph (a disc with eight short rays).
          Positioned(
            left: 14,
            top: -8,
            width: 34,
            height: 34,
            child: Part('sh-dot',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 34, 34), width: 34, height: 34, shapes: [
                  SvgShape.circle(17, 17, 6, fill: c.ink),
                  SvgShape.path(_shRays, stroke: c.ink, width: 2.2),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sh', size: 46, gap: 20);
    },
    intro: (c) {
      const path = Cubic(.45, 0, .2, 1), dur = 640, d0 = 140;
      return [
        Tk('sh-ball', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out),
        // The light travels in an arc from the right to the upper left…
        Tk('sh-dot', const [
          Kf(o: 0, t: Tf(x: 176, y: 70, s: .6), off: 0, ease: path),
          Kf(o: 1, t: Tf(x: 120, y: -2, s: 1), off: .35, ease: path),
          Kf(o: 1, t: Tf(x: 0, y: 0, s: 1), off: 1),
        ], dur: dur, ease: Ease.linear, delay: d0),
        // …and the highlight on the sphere follows it.
        Tk('sh-light', const [
          Kf(o: 0, t: Tf(x: 64, y: 10), off: 0, ease: path),
          Kf(o: 1, t: Tf(x: 36, y: -26), off: .35, ease: path),
          Kf(o: 1, t: Tf(x: -30, y: -34), off: 1),
        ], dur: dur, ease: Ease.linear, delay: d0),
        Tk('sh-cast', const [Kf(o: 0, t: Tf(x: -30, sx: .7)), Kf(o: 1, t: Tf())], dur: dur, ease: path, delay: d0),
        ..._nameIn('sh', 560),
      ];
    },
  ),
];
