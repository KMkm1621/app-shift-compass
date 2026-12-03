// Shopping splashes E (variants/shopping-e.js) — home (calm, warm, crafted),
// resale (friendly, tidy) and retail (confident).
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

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

// ---- Local helpers (the shopping-e.js helpers) -------------------------------

Tk _rise(String p, int delay, [int dur = 300, double dy = 10]) =>
    Tk(p, [Kf(o: 0, t: Tf(y: dy)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

Tk _fadeIn(String p, int delay, [int dur = 200]) => Tk(p, const [Kf(o: 0), Kf(o: 1)], dur: dur, ease: Ease.out, delay: delay);


Color _rgba(int r, int g, int b, double a) => Color.fromRGBO(r, g, b, a);

/// A static CSS clip-path.
class _Clip extends CustomClipper<Path> {
  const _Clip(this.shape);
  final ClipShape shape;
  @override
  Path getClip(Size size) => shape.path(size);
  @override
  bool shouldReclip(_Clip old) => old.shape != shape;
}


// ---- Painters for repeating backgrounds --------------------------------------

/// Blueprint grid: 1 px lines every 26 px (offset 13, 9), masked by
/// `radial-gradient(closest-side, #000 40%, transparent)`.
class _GridPaint extends CustomPainter {
  _GridPaint(this.line);
  final Color line;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.saveLayer(box, Paint());
    final p = Paint()..color = line;
    for (var y = 9.0; y < size.height; y += 26) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
    }
    for (var x = 13.0; x < size.width; x += 26) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), p);
    }
    final rx = size.width / 2, ry = size.height / 2;
    canvas.save();
    canvas.translate(rx, ry);
    canvas.scale(1, ry / rx);
    final shader = const RadialGradient(colors: [Color(0xFF000000), Color(0xFF000000), Color(0x00000000)], stops: [0, .4, 1])
        .createShader(Rect.fromCircle(center: Offset.zero, radius: rx));
    canvas.drawRect(Rect.fromLTRB(-rx, -rx, rx, rx), Paint()
      ..shader = shader
      ..blendMode = BlendMode.dstIn);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GridPaint o) => o.line != line;
}

/// Shutter slats `repeating-linear-gradient(to bottom, #e6e9f2 0 15px,
/// #cdd3e2 15px 17px, #f1f3f8 17px 18px)` + `inset 0 -2px 0 #aab3c8`.
class _SlatPaint extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final a = Paint()..color = const Color(0xFFE6E9F2), b = Paint()..color = const Color(0xFFCDD3E2), c = Paint()..color = const Color(0xFFF1F3F8);
    for (var y = 0.0; y < size.height; y += 18) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 15), a);
      canvas.drawRect(Rect.fromLTWH(0, y + 15, size.width, 2), b);
      canvas.drawRect(Rect.fromLTWH(0, y + 17, size.width, 1), c);
    }
    canvas.drawRect(Rect.fromLTWH(0, size.height - 2, size.width, 2), Paint()..color = const Color(0xFFAAB3C8));
  }

  @override
  bool shouldRepaint(_SlatPaint o) => false;
}

/// Stripes `repeating-linear-gradient(to right, a 0 26px, b 26px 52px)`.
class _StripePaint extends CustomPainter {
  _StripePaint(this.a, this.b);
  final Color a, b;
  @override
  void paint(Canvas canvas, Size size) {
    for (var x = 0.0; x < size.width; x += 52) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 26, size.height), Paint()..color = a);
      canvas.drawRect(Rect.fromLTWH(x + 26, 0, 26, size.height), Paint()..color = b);
    }
  }

  @override
  bool shouldRepaint(_StripePaint o) => o.a != a || o.b != b;
}

/// Four 26 px scanner corners (3 px borders, outer radius 8).
class _CornerPaint extends CustomPainter {
  _CornerPaint(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    const s = 26.0, w = 3.0, r = Radius.circular(8), ri = Radius.circular(5);
    void corner(double x, double y, bool left, bool top) {
      final outer = Path()
        ..addRRect(RRect.fromLTRBAndCorners(x, y, x + s, y + s,
            topLeft: left && top ? r : Radius.zero, topRight: !left && top ? r : Radius.zero, bottomLeft: left && !top ? r : Radius.zero, bottomRight: !left && !top ? r : Radius.zero));
      final inner = Path()
        ..addRRect(RRect.fromLTRBAndCorners(x + (left ? w : 0), y + (top ? w : 0), x + s - (left ? 0 : w), y + s - (top ? 0 : w),
            topLeft: left && top ? ri : Radius.zero, topRight: !left && top ? ri : Radius.zero, bottomLeft: left && !top ? ri : Radius.zero, bottomRight: !left && !top ? ri : Radius.zero));
      canvas.drawPath(Path.combine(PathOperation.difference, outer, inner), p);
    }

    corner(0, 0, true, true);
    corner(size.width - s, 0, false, true);
    corner(0, size.height - s, true, false);
    corner(size.width - s, size.height - s, false, false);
  }

  @override
  bool shouldRepaint(_CornerPaint o) => o.color != color;
}

/// Barcode bars from the brand name (the HTML's seeded LCG): [(left, width)]
/// and the run's total width.
(List<(double, double)>, double) _bars(String brand) {
  var s = 7.0;
  for (final r in brand.runes) {
    s = s * 31 + String.fromCharCode(r).codeUnitAt(0);
  }
  var seed = (s % 4294967296).toInt();
  double rnd() {
    seed = (seed * 1664525 + 1013904223) % 4294967296;
    return seed / 4294967296;
  }

  final out = <(double, double)>[];
  var x = 0.0;
  while (x < 286) {
    final w = const [3.0, 3.0, 5.0, 7.0, 9.0][(rnd() * 5).floor()], g = const [3.0, 4.0, 6.0][(rnd() * 3).floor()];
    if (x + w > 292) break;
    out.add((x, w));
    x += w + g;
  }
  return (out, x);
}

const _white = Color(0xFFFFFFFF);

final List<SplashDef> shoppingE = [
  // 1 — Flat-pack: four flat panels of the logo slide in from four sides,
  // pause a hair apart, then click together with a tiny settle.
  SplashDef(
    id: 'shop-flat-pack',
    cat: 'shopping',
    sub: 'home',
    name: 'Flat-pack',
    line: 'Four flat panels of the logo slide in from four sides, pause a hair apart, then click together with a tiny settle.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Plank', 'tagline': 'Furniture, flat-packed with care', 'mark': 'monogram', 'accent': '#a5683e'},
    build: (c) {
      const t = 176.0;
      final tile = Container(
        width: t,
        height: t,
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(46)),
        alignment: Alignment.center,
        child: c.mark(size: 118, color: c.bg),
      );
      final q = [ClipInset.pct(0, .5, .5, 0), ClipInset.pct(0, 0, .5, .5), ClipInset.pct(.5, 0, 0, .5), ClipInset.pct(.5, .5, 0, 0)];
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('fp-box',
                child: SizedBox(
                  width: t,
                  height: t,
                  child: Stack(clipBehavior: Clip.none, children: [
                    for (var i = 0; i < 4; i++) Positioned.fill(child: Part('fp-p$i', child: ClipPath(clipper: _Clip(q[i]), child: tile))),
                  ]),
                )),
            const SizedBox(height: 30),
            Part('fp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
            const SizedBox(height: 10),
            Part('fp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) {
      // Each panel: far → 7 px gap (arrives by 470 ms) → hold → snap shut at 600–680 ms.
      const dirs = [(-150.0, -30.0), (30.0, -150.0), (150.0, 30.0), (-30.0, 150.0)];
      const gap = [(-7.0, -7.0), (7.0, -7.0), (7.0, 7.0), (-7.0, 7.0)];
      return [
        for (var i = 0; i < 4; i++) ...() {
          final d = i * 55, dur = 680 - d;
          double at(int ms) => toFixed((ms - d) / dur, 4);
          final g = Tf(x: gap[i].$1, y: gap[i].$2);
          return [
            Tk('fp-p$i', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out, delay: d),
            Tk('fp-p$i', [
              Kf(t: Tf(x: dirs[i].$1, y: dirs[i].$2, rot: i.isOdd ? 4 : -4), ease: Ease.drawer),
              Kf(t: g, off: at(470), ease: Ease.linear),
              Kf(t: g, off: at(600), ease: Ease.cb(.5, 0, .9, .4)),
              const Kf(t: Tf()),
            ], dur: dur, ease: Ease.linear, delay: d),
          ];
        }(),
        // The click: a 2 % squash as the panels lock, back to rest.
        Tk('fp-box', const [Kf(t: Tf(s: 1), ease: Ease.out), Kf(t: Tf(s: .975), off: .3, ease: Ease.out), Kf(t: Tf(s: 1))], dur: 260, ease: Ease.linear, delay: 680),
        _rise('fp-tag', 660, 300, 6),
        _rise('fp-word', 640, 360, 12),
      ];
    },
  ),

  // 2 — Lights on: a dark room, a floor lamp and an armchair in silhouette;
  // the lamp switches on, warm light spreads and shows the name.
  SplashDef(
    id: 'shop-lights-on',
    cat: 'shopping',
    sub: 'home',
    name: 'Lights on',
    line: 'A dark room: a floor lamp and an armchair in silhouette; the lamp switches on, warm light spreads and shows the name.',
    uses: const ['brand', 'tagline', 'products[2]', 'colours'],
    args: const {
      'brand': 'Hearth',
      'tagline': 'Lighting for slow evenings',
      'mark': 'arch',
      'bg': '#15120f',
      'ink': '#f4e8d4',
      'accent': '#eaa159',
      'muted': '#b9a68c',
      'products': ['floorLamp', 'chair', 'sideTable', 'lamp', 'cushion', 'throw'],
    },
    build: (c) {
      // The floor lamp's bulb sits at ~(227, 338) on the 390 × 844 stage.
      final sil = CssFilter.brightnessSaturate(.2, .4);
      Widget at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);
      return ClipRect(
        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            right: 0,
            top: 505,
            bottom: 0,
            child: Part('lo-floor',
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cmix(c.ink, .07, c.bg), c.bg], stops: const [0, .7])))),
          ),
          at(-113, -6, 680, 680,
              Part('lo-glow', child: RadialGlow(colors: [cmix(c.accent, .46, transparent), cmix(c.accent, .14, transparent), c.accent.withValues(alpha: 0)], stops: const [0, .55, 1]))),
          at(
              82,
              336,
              290,
              250,
              Part('lo-cone',
                  origin: Alignment.topCenter,
                  child: ClipPath(
                    clipper: _Clip(ClipPoly.pct(const [(.45, 0), (.55, 0), (1, 1), (0, 1)])),
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [cmix(const Color(0xFFFFF3DC), .34, transparent), const Color(0x00FFF3DC)],
                                stops: const [0, .85]))),
                  ))),
          at(118, 356, 250, 250, Part('lo-chair-d', child: ColorFiltered(colorFilter: sil, child: c.img(1, width: 250, height: 250)))),
          at(-4, 250, 340, 340, Part('lo-lamp-d', child: ColorFiltered(colorFilter: sil, child: c.img(0, width: 340, height: 340)))),
          at(118, 356, 250, 250, Part('lo-chair', child: c.img(1, width: 250, height: 250))),
          at(-4, 250, 340, 340, Part('lo-lamp', child: c.img(0, width: 340, height: 340))),
          at(
              217,
              333,
              20,
              10,
              Part('lo-bulb',
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFF4DC),
                          borderRadius: const BorderRadius.all(Radius.elliptical(10, 5)),
                          boxShadow: [cssShadow(0, 0, 18, cmix(c.accent, .7, transparent), spread: 6)])))),
          Positioned(
            left: 0,
            right: 0,
            top: 666,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('lo-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400))),
              const SizedBox(height: 10),
              Part('lo-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            ]),
          ),
        ]),
      );
    },
    intro: (c) => [
      _fadeIn('lo-floor', 0, 300),
      _fadeIn('lo-lamp-d', 20, 280),
      _fadeIn('lo-chair-d', 60, 280),
      // Switch on at 320 ms: the bulb, then the light reaches the room.
      Tk('lo-bulb', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 160, ease: Ease.out, delay: 320),
      Tk('lo-cone', const [Kf(o: 0, t: Tf(sy: .7)), Kf(o: 1, t: Tf(sy: 1))], dur: 420, ease: Ease.out, delay: 340),
      Tk('lo-glow', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], dur: 640, ease: Ease.out, delay: 330),
      _fadeIn('lo-lamp', 340, 300),
      _fadeIn('lo-chair', 420, 380),
      _rise('lo-tag', 660, 300, 6),
      Tk('lo-word', const [Kf(o: 0, t: Tf(y: 10), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 380, ease: Ease.out, delay: 600),
    ],
  ),

  // 3 — Blueprint: a pencil line drawing of a chair draws on a faint grid,
  // then the real chair fades in over it; the name follows.
  SplashDef(
    id: 'shop-blueprint',
    cat: 'shopping',
    sub: 'home',
    name: 'Blueprint',
    line: 'A pencil line drawing of a chair draws on a faint grid, then the real chair fades in over it; the name follows.',
    uses: const ['brand', 'tagline', 'products[1]', 'colours'],
    args: const {
      'brand': 'Draftwood',
      'tagline': 'Designed here, built to last',
      'mark': 'arch',
      'bg': '#efe8dc',
      'ink': '#26324a',
      'accent': '#a5683e',
      'products': ['chair', 'sideTable', 'floorLamp', 'stool', 'cushion', 'throw'],
    },
    build: (c) {
      // Outline traced from the chair render (720 px source space).
      const vb = Rect.fromLTWH(0, 0, 720, 720);
      const ps = [
        'M330 165C400 160 470 162 505 170Q542 180 540 225L535 300Q530 338 495 340L345 330Q305 325 300 285L298 205Q298 168 330 165Z',
        'M207 352Q215 340 260 333L330 326 490 338Q515 342 515 358L512 380Q505 400 470 415Q430 428 395 428L240 408Q205 404 203 385Z',
        'M207 356Q300 374 400 372Q480 368 514 354',
        'M224 410 236 528M326 420 330 495M396 430 396 556M494 405 484 520',
      ];
      const ds = ['M203 610H515M203 596V624M515 596V624', 'M580 165V556M566 165H594M566 556H594'];
      Widget path(String part, String d, Color col, double w, StrokeJoin join) => Positioned.fill(
            // pathLength="1" draw-on, each sub-path at once (as Chrome; SvgPaint's draw).
            child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: col, width: w, join: join)])),
          );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: Part('bp-grid', child: CustomPaint(painter: _GridPaint(cmix(c.ink, .11, transparent))))),
        Center(
          child: Transform.translate(
            offset: const Offset(0, -20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 390,
                height: 390,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: Part('bp-img', child: c.img(0, width: 390, height: 390))),
                  Positioned.fill(
                    child: Part('bp-line',
                        child: Stack(clipBehavior: Clip.none, children: [
                          for (var i = 0; i < ps.length; i++) path('bp-p$i', ps[i], c.ink, 5, StrokeJoin.round),
                          for (var i = 0; i < ds.length; i++) path('bp-d$i', ds[i], c.accent, 3, StrokeJoin.miter),
                        ])),
                  ),
                ]),
              ),
              const SizedBox(height: 4),
              Part('bp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
              const SizedBox(height: 10),
              Part('bp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) => [
      _fadeIn('bp-grid', 0, 420),
      Moves.draw('bp-p0', 30, 420),
      Moves.draw('bp-p1', 140, 400),
      Moves.draw('bp-p2', 260, 300),
      Moves.draw('bp-p3', 300, 300, Ease.out),
      Moves.draw('bp-d0', 220, 340, Ease.out),
      Moves.draw('bp-d1', 280, 340, Ease.out),
      Tk('bp-img', const [Kf(o: 0, blur: 4), Kf(o: 1, blur: 0)], dur: 340, ease: Ease.out, delay: 520),
      Tk('bp-line', const [Kf(o: 1), Kf(o: 0)], dur: 300, ease: Ease.out, delay: 600),
      _rise('bp-tag', 680, 280, 6),
      _rise('bp-word', 640, 340, 12),
    ],
  ),

  // 4 — Rail hangers: three tees on hangers glide along a rail, swinging; the
  // first two flick past, the last stops in the middle wearing the logo.
  SplashDef(
    id: 'shop-rail-hangers',
    cat: 'shopping',
    sub: 'resale',
    name: 'Rail hangers',
    line: 'Three tees on hangers glide along a rail, swinging; the first two flick past, the last stops in the middle wearing the logo.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Rerack', 'tagline': 'Pre-loved clothes, re-loved', 'mark': 'knot'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 300);
      Widget tee(int i, Color fill, [Widget? inner]) => Positioned(
            left: 85,
            top: 0,
            width: 220,
            height: 300,
            // transform-origin: 110px 14px
            child: Part('rh-h$i',
                origin: const Alignment(0, 14 / 150 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M100 20A10 10 0 1 1 110 30V46', stroke: c.ink, width: 4),
                      SvgShape.path('M110 46 26 84H194Z', stroke: c.ink, width: 4),
                      SvgShape.path('M84 80Q110 100 136 80L176 88 208 130 180 152 164 140V290H56V140L40 152 12 130 44 88Z', fill: fill),
                    ]),
                  ),
                  if (inner != null) Positioned(left: 79, top: 150, child: inner),
                ])),
          );
      return ClipRect(
        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
          Positioned(
            left: 22,
            right: 22,
            top: 208,
            height: 5,
            child: Part('rh-rail', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(5)))),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 196,
            height: 320,
            child: Stack(clipBehavior: Clip.none, children: [
              tee(0, c.accent),
              tee(1, cmix(c.accent, .32, _white)),
              tee(2, c.ink, c.mark(size: 62, color: c.bg)),
            ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 556,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('rh-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42))),
              const SizedBox(height: 10),
              Part('rh-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            ]),
          ),
        ]),
      );
    },
    intro: (c) {
      List<Tk> pass(int i, int d) => [
            Tk('rh-h$i', const [Kf(o: 0), Kf(o: 1)], dur: 80, ease: Ease.linear, delay: d),
            Tk('rh-h$i', const [Kf(t: Tf(x: 330)), Kf(t: Tf(x: -340))], dur: 520, ease: Ease.cb(.3, .15, .6, .95), delay: d),
            Tk('rh-h$i', const [Kf(t: Tf(rot: -9), ease: Ease.out), Kf(t: Tf(rot: -5))], dur: 520, ease: Ease.linear, delay: d, add: true),
          ];
      // Swing: lags while gliding (−8°), swings forward as it stops, settles.
      const t0 = .34;
      final pend = Moves.pendulum(-8, .46, k: 3.4, w: 12.5, n: 20);
      final swing = [
        const Kf(t: Tf(rot: -8), off: 0, ease: Ease.linear),
        for (var i = 0; i <= 20; i++) Kf(t: Tf(rot: pend[i]), off: toFixed(t0 + (1 - t0) * i / 20, 4), ease: Ease.linear),
      ];
      return [
        _fadeIn('rh-rail', 0, 160),
        Tk('rh-rail', const [Kf(t: Tf(sx: .6)), Kf(t: Tf(sx: 1))], dur: 360, ease: Ease.out, delay: 0, add: true),
        ...pass(0, 0),
        ...pass(1, 110),
        Tk('rh-h2', const [Kf(o: 0), Kf(o: 1)], dur: 80, ease: Ease.linear, delay: 220),
        Tk('rh-h2', const [Kf(t: Tf(x: 330)), Kf(t: Tf())], dur: 460, ease: Ease.out, delay: 220),
        Tk('rh-h2', swing, dur: 700, ease: Ease.linear, delay: 220, add: true),
        _rise('rh-tag', 660, 300, 6),
        _rise('rh-word', 620, 360, 12),
      ];
    },
  ),

  // 5 — Polaroid drop: three polaroids of pre-loved finds drop onto the table
  // and stack; the name is written on the top one.
  SplashDef(
    id: 'shop-polaroid-drop',
    cat: 'shopping',
    sub: 'resale',
    name: 'Polaroid drop',
    line: 'Three polaroids of pre-loved finds drop onto the table and stack; the name is written on the top one.',
    uses: const ['brand', 'mark', 'tagline', 'products[3]', 'colours'],
    args: const {
      'brand': 'Kept',
      'tagline': 'Second-hand, first choice',
      'mark': 'knot',
      'products': ['radioCream', 'lampClay', 'chairSage', 'clockSand', 'mugSage', 'kettleSage'],
    },
    build: (c) {
      final grad = cssLinear(160, const Size(200, 200), [cmix(c.accent, .16, const Color(0xFFF4F1EA)), cmix(c.accent, .30, const Color(0xFFE9E4F2))]);
      Widget pol(int i, double x, double y, [Widget? cap]) => Positioned(
            left: x,
            top: y,
            width: 228,
            height: 276,
            child: Part('pd-p$i',
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF8),
                    borderRadius: BorderRadius.circular(4),
                    // CSS lists the top shadow first; Flutter paints in order.
                    boxShadow: [cssShadow(0, 14, 34, _rgba(30, 20, 60, .28), spread: -8), cssShadow(0, 1, 2, _rgba(30, 20, 60, .12))],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      height: 200,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), gradient: grad),
                      alignment: Alignment.center,
                      child: c.img(i, width: 180, height: 180),
                    ),
                    ?cap,
                  ]),
                )),
          );
      final cap = Part('pd-cap',
          child: SizedBox(
            height: 62,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              c.mark(size: 26),
              const SizedBox(width: 10),
              Line(c.a.brand, SplashFonts.word(c.ink, size: 32)),
            ]),
          ));
      return Stack(fit: StackFit.expand, children: [
        Positioned(
          left: 0,
          right: 0,
          top: 250,
          height: 320,
          child: Stack(clipBehavior: Clip.none, children: [pol(0, 58, 6), pol(1, 104, 18), pol(2, 81, 2, cap)]),
        ),
        Positioned(left: 0, right: 0, top: 622, child: Part('pd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) {
      const rots = [-6.0, 5.0, -2.0];
      return [
        for (var i = 0; i < 3; i++) ...() {
          // rotate(r) translateY(y) scale(s): the translation turns with the print.
          final r = rots[i], rad = r * math.pi / 180;
          Tf rr(double s, [double y = 0]) => Tf(x: -y * math.sin(rad), y: y * math.cos(rad), rot: r, s: s);
          return [
            Tk('pd-p$i', [
              Kf(o: 0, t: rr(1.16, -36), ease: Ease.out),
              const Kf(o: 1, off: .14, ease: Ease.out),
              Kf(o: 1, t: rr(.985), off: .72, ease: Ease.out),
              Kf(o: 1, t: rr(1)),
            ], dur: 400, ease: Ease.linear, delay: i * 140),
          ];
        }(),
        // The lower prints nudge as the next one lands.
        Tk('pd-p0', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(x: -3, y: 2), off: .4, ease: Ease.out), Kf(t: Tf())], dur: 260, ease: Ease.linear, delay: 400, add: true),
        Tk('pd-p1', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(x: 3, y: 2), off: .4, ease: Ease.out), Kf(t: Tf())], dur: 260, ease: Ease.linear, delay: 540, add: true),
        _rise('pd-tag', 660, 300, 6),
        // The caption is written left to right.
        Tk('pd-cap', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 400, ease: Ease.inOut, delay: 580),
      ];
    },
  ),

  // 6 — Swap loop: two products trade places around a circle that draws
  // behind them; the circle shrinks into the ring of the logo.
  SplashDef(
    id: 'shop-swap-loop',
    cat: 'shopping',
    sub: 'resale',
    name: 'Swap loop',
    line: 'Two products trade places around a circle that draws behind them; the circle shrinks into the ring of the logo.',
    uses: const ['brand', 'mark', 'tagline', 'products[2]', 'colours'],
    args: const {'brand': 'Swapsy', 'tagline': 'Trade what you have for what you want', 'mark': 'knot'},
    build: (c) {
      const r = 106.0;
      // The rotor turns about the stage point (195, 392): a 390 × 784 box centred there.
      Widget item(int i, double x) => Positioned(
            left: 195 + x - 68,
            top: 392 - 68,
            width: 136,
            height: 136,
            child: Part('sw-arm$i',
                child: Part('sw-out$i',
                    child: Part('sw-it$i',
                        child: Container(
                          decoration: BoxDecoration(shape: BoxShape.circle, color: _white, boxShadow: [cssShadow(0, 10, 30, _rgba(43, 31, 107, .35), spread: -10)]),
                          alignment: Alignment.center,
                          child: c.img(i, width: 110, height: 110),
                        )))),
          );
      const arcs = ['M${-r} 0A$r $r 0 0 1 $r 0', 'M$r 0A$r $r 0 0 1 ${-r} 0'];
      return Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
        Positioned(
          left: 45,
          top: 242,
          width: 300,
          height: 300,
          child: Part('sw-ring',
              child: Stack(clipBehavior: Clip.none, children: [
                for (var j = 0; j < 2; j++)
                  Positioned.fill(
                    child: Part.builder('sw-arc$j',
                        builder: (_, v) =>
                            SvgPaint(shapes: [SvgShape.path(arcs[j], stroke: c.accent, width: 7)], viewBox: const Rect.fromLTWH(-150, -150, 300, 300), draw: v.draw)),
                  ),
              ])),
        ),
        Positioned(
          left: 0,
          top: 0,
          width: 390,
          height: 784,
          child: Part('sw-rotor', child: Stack(clipBehavior: Clip.none, children: [item(0, -r), item(1, r)])),
        ),
        Positioned(left: 159, top: 356, child: Part('sw-mark', child: c.mark(size: 72))),
        Positioned(
          left: 0,
          right: 0,
          top: 486,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sw-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
            const SizedBox(height: 10),
            Part('sw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      const delay = 120, dur = 520;
      return [
        for (var i = 0; i < 2; i++) Tk('sw-it$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: i * 50),
        // The rotor turns half a circle; each card counter-turns to stay upright.
        Tk('sw-rotor', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 180))], dur: dur, ease: Ease.inOut, delay: delay),
        for (var i = 0; i < 2; i++) Tk('sw-arm$i', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -180))], dur: dur, ease: Ease.inOut, delay: delay),
        for (var j = 0; j < 2; j++) Moves.draw('sw-arc$j', delay, dur),
        // Cards tuck in, the ring closes down to the logo ring.
        for (var i = 0; i < 2; i++) Tk('sw-out$i', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: .8))], dur: 200, ease: Ease.exit, delay: 620),
        Tk('sw-ring', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: .6))], dur: 340, ease: Ease.drawer, delay: 620),
        Tk('sw-mark', const [Kf(o: 0, t: Tf(s: .8, rot: -30)), Kf(o: 1, t: Tf(s: 1, rot: 0))], spring: Spring.pop, delay: 560),
        _rise('sw-tag', 680, 280, 6),
        _rise('sw-word', 640, 340, 10),
      ];
    },
  ),

  // 7 — Sticker peel: an old price sticker sits on the logo; its corner lifts,
  // it peels away with a shadow, and the brand is underneath.
  SplashDef(
    id: 'shop-sticker-peel',
    cat: 'shopping',
    sub: 'resale',
    name: 'Sticker peel',
    line: 'An old price sticker sits on the logo; its corner lifts, it peels away with a shadow, and the brand is underneath.',
    uses: const ['brand', 'mark', 'tagline', 'currency', 'colours'],
    args: const {
      'brand': 'Twice',
      'tagline': 'Good things, second time round',
      'mark': 'tag',
      'bg': '#f2eee5',
      'ink': '#1f2a24',
      'accent': '#e8693a',
      'muted': '#6d7570',
      'currency': '€',
    },
    build: (c) {
      const w = 236.0, h = 150.0;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                Part('pe-mark', child: c.mark(size: 140)),
                Positioned(
                  left: 75 - w / 2,
                  top: 75 - h / 2,
                  width: w,
                  height: h,
                  // transform-origin: 20% 90%
                  child: Part('pe-fly',
                      origin: const Alignment(-.6, .8),
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned(
                          left: 6,
                          top: 6,
                          right: 6,
                          bottom: 6,
                          child: Transform.translate(
                            offset: const Offset(10, 16),
                            child: Part('pe-shadow',
                                child: ImageFiltered(
                                  imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12, tileMode: TileMode.decal),
                                  child: DecoratedBox(decoration: BoxDecoration(color: _rgba(20, 24, 20, .55), borderRadius: BorderRadius.circular(18))),
                                )),
                          ),
                        ),
                        Positioned.fill(
                          child: Part('pe-label',
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                                child: Stack(clipBehavior: Clip.none, children: [
                                  Positioned(left: 18, top: 68, width: 14, height: 14, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle))),
                                  Center(
                                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                                      Line('WAS', SplashFonts.grotesk(size: 13, weight: FontWeight.w600, ls: .14, color: _white.withValues(alpha: .8))),
                                      const SizedBox(height: 2),
                                      Line('${c.a.currency}24', SplashFonts.grotesk(size: 56, weight: FontWeight.w700, height: 1, ls: -.03, color: _white)),
                                    ]),
                                  ),
                                ]),
                              )),
                        ),
                        // (Its drop-shadow is clipped away by its own clip-path, as in CSS.)
                        Positioned.fill(
                          child: Part('pe-flap',
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                                      gradient: cssLinear(225, const Size(w, h), const [_white, Color(0xFFECE6DA), Color(0xFFD9D2C4)], const [0, .6, 1])))),
                        ),
                      ])),
                ),
              ]),
            ),
            const SizedBox(height: 30),
            Part('pe-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
            const SizedBox(height: 10),
            Part('pe-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) {
      const w = 236.0, f = 118.0; // fold distance along the top and right edges
      return [
        Tk('pe-label', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out),
        Tk('pe-fly', const [Kf(t: Tf(rot: -7, s: .86)), Kf(t: Tf(rot: -7, s: 1))], spring: Spring.pop, delay: 0),
        Tk('pe-mark', const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: 260),
        // The corner curls over (cut on the label, mirrored flap on top).
        Tk('pe-label', [
          Kf(clip: ClipPoly.px(const [(0, 0), (w, 0), (w, 0), (w, 150), (0, 150)])),
          Kf(clip: ClipPoly.px(const [(0, 0), (w - f, 0), (w, f), (w, 150), (0, 150)])),
        ], dur: 220, ease: Ease.out, delay: 340),
        Tk('pe-flap', [
          Kf(clip: ClipPoly.px(const [(w, 0), (w, 0), (w, 0)])),
          Kf(clip: ClipPoly.px(const [(w - f, 0), (w, f), (w - f, f)])),
        ], dur: 220, ease: Ease.out, delay: 340),
        Tk('pe-flap', const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: 340),
        Tk('pe-shadow', const [Kf(o: 0), Kf(o: .35)], dur: 240, ease: Ease.out, delay: 400),
        // Then the whole sticker lifts and is pulled away up and right.
        Tk('pe-fly', [
          const Kf(t: Tf(), ease: Ease.out),
          Kf(t: const Tf(x: 4, y: -8, rot: -3, s: 1.04), off: .3, ease: Ease.cb(.55, 0, .8, .45)),
          const Kf(t: Tf(x: 250, y: -460, rot: 22, s: 1.08)),
        ], dur: 440, ease: Ease.linear, delay: 500, add: true),
        Tk('pe-fly', const [Kf(o: 1, off: 0), Kf(o: 1, off: .6), Kf(o: 0)], dur: 440, ease: Ease.linear, delay: 500),
        // Underneath, the logo settles as it is uncovered.
        Tk('pe-mark', const [Kf(t: Tf(s: .97)), Kf(t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 600),
        _rise('pe-tag', 680, 280, 6),
        _rise('pe-word', 640, 340, 12),
      ];
    },
  ),

  // 8 — Shutter up: a shopfront with its roller shutter down; the shutter
  // jolts and rolls up, revealing the lit shop sign with the logo.
  SplashDef(
    id: 'shop-shutter-up',
    cat: 'shopping',
    sub: 'retail',
    name: 'Shutter up',
    line: 'A shopfront with its roller shutter down; the shutter jolts and rolls up, revealing the lit shop sign with the logo.',
    uses: const ['brand', 'mark', 'tagline', 'products[3]', 'colours'],
    args: const {'brand': 'Marlow', 'tagline': 'Open every day', 'mark': 'bag'},
    build: (c) {
      const navy = Color(0xFF13224F);
      const prods = [0, 3, 4];
      return Center(
        child: Part('su-shop',
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 332,
                height: 30,
                decoration: BoxDecoration(
                    color: cmix(c.ink, .88, c.bg),
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(10), topRight: Radius.circular(10), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4))),
              ),
              ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(6), bottomRight: Radius.circular(6)),
                child: SizedBox(
                  width: 308,
                  height: 410,
                  child: ColoredBox(
                    color: const Color(0xFFFFFAF0),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 150,
                        child: ColoredBox(
                          color: c.accent,
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Part('su-mark', child: c.mark(size: 58, color: navy)),
                            const SizedBox(width: 14),
                            Part('su-word', child: Line(c.a.brand, SplashFonts.wordSans(navy, size: 46))),
                          ]),
                        ),
                      ),
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 150,
                        height: 14,
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x1F000000), Color(0x00000000)]))),
                      ),
                      // justify-content: space-between overflows (3 × 92 > 272): packed from the start.
                      for (var i = 0; i < 3; i++) Positioned(left: 18 + i * 92.0, top: 226, width: 92, height: 92, child: c.img(prods[i], width: 92, height: 92)),
                      Positioned(
                        left: 12,
                        right: 12,
                        top: 318,
                        height: 6,
                        child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFFE2D9C6), borderRadius: BorderRadius.circular(3))),
                      ),
                      Positioned.fill(
                        child: Part('su-shut',
                            child: CustomPaint(
                              painter: _SlatPaint(),
                              child: Stack(children: [
                                Positioned(
                                  left: 154 - 32,
                                  bottom: 14,
                                  width: 64,
                                  height: 8,
                                  child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF9AA3BA), borderRadius: BorderRadius.circular(4))),
                                ),
                              ]),
                            )),
                      ),
                    ]),
                  ),
                ),
              ),
              Container(width: 360, height: 6, decoration: BoxDecoration(color: cmix(c.ink, .30, c.bg), borderRadius: BorderRadius.circular(3))),
              const SizedBox(height: 28),
              Part('su-tag', child: Line(c.a.tagline, SplashFonts.tag(cmix(c.ink, .72, c.bg), size: 16))),
            ])),
      );
    },
    intro: (c) => [
      Tk('su-shop', const [Kf(o: 0, t: Tf(y: -14)), Kf(o: 1, t: Tf(y: -30))], dur: 300, ease: Ease.out),
      // A jolt (it catches), then it rolls up into the box.
      Tk('su-shut', const [
        Kf(t: Tf(), ease: Ease.out),
        Kf(t: Tf(yp: -.05), off: .16, ease: Ease.out),
        Kf(t: Tf(yp: -.035), off: .26, ease: Ease.inOut),
        Kf(t: Tf(yp: -1.01)),
      ], dur: 560, ease: Ease.linear, delay: 240),
      Tk('su-mark', const [Kf(t: Tf(s: .9)), Kf(t: Tf(s: 1))], spring: Spring.soft, delay: 520),
      _rise('su-tag', 660, 320, 6),
      Tk('su-word', const [Kf(t: Tf(y: 8)), Kf(t: Tf())], dur: 420, ease: Ease.out, delay: 560),
    ],
  ),

  // 9 — Street parallax: a shopping street slides by in three depths and
  // stops on one storefront; its sign lights up with the logo.
  SplashDef(
    id: 'shop-street-parallax',
    cat: 'shopping',
    sub: 'retail',
    name: 'Street parallax',
    line: 'A shopping street slides by in three depths and stops on one storefront; its sign lights up with the logo.',
    uses: const ['brand', 'mark', 'tagline', 'products[6]', 'colours'],
    args: const {'brand': 'Halden', 'tagline': 'Good things for home', 'mark': 'arch'},
    build: (c) {
      Color mix(double p, [Color? a, Color? b]) => cmix(a ?? c.ink, p / 100, b ?? c.bg);
      const navy = Color(0xFF0D1B45), black = Color(0xFF000000);
      BorderRadius top(double r) => BorderRadius.only(topLeft: Radius.circular(r), topRight: Radius.circular(r));
      // Far skyline blocks.
      const far = [(-120.0, 240.0, 110.0), (0.0, 300.0, 80.0), (90.0, 200.0, 120.0), (220.0, 270.0, 90.0), (320.0, 230.0, 110.0), (440.0, 290.0, 90.0), (540.0, 210.0, 100.0)];
      Widget shop(double x, double w, double t, Color fascia, Color wall, int prodI) => Positioned(
            left: x,
            top: t,
            width: w,
            bottom: 204,
            child: DecoratedBox(
              decoration: BoxDecoration(color: wall, borderRadius: top(8)),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 14, right: 14, top: 16, height: 34, child: DecoratedBox(decoration: BoxDecoration(color: fascia, borderRadius: BorderRadius.circular(5)))),
                Positioned(
                  left: 14,
                  right: 58,
                  top: 72,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(color: mix(14, c.ink, navy), borderRadius: top(6)),
                    alignment: Alignment.center,
                    child: c.img(prodI, width: w - 90, height: w - 90),
                  ),
                ),
                Positioned(right: 14, width: 34, top: 118, bottom: 0, child: DecoratedBox(decoration: BoxDecoration(color: mix(22, navy, wall), borderRadius: top(5)))),
              ]),
            ),
          );
      final mid = [
        shop(-655, 210, 360, mix(40, c.accent, _white), mix(78, _white, c.bg), 5),
        shop(-425, 210, 330, mix(55, c.bg, _white), mix(30, _white, c.bg), 1),
        shop(-195, 240, 348, mix(70, c.accent, c.bg), mix(62, _white, c.bg), 4),
        shop(345, 210, 336, mix(55, c.bg, _white), mix(30, _white, c.bg), 2),
      ];
      Widget window(int i) => DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFFE9EEF9), borderRadius: top(6)),
            child: Stack(children: [Positioned(left: 0, bottom: 22, width: 96, height: 96, child: c.img(i, width: 96, height: 96))]),
          );
      final brand = Positioned(
        left: 62,
        top: 286,
        width: 266,
        bottom: 204,
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFFBF8F1), borderRadius: top(10)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 12,
              right: 12,
              top: 14,
              height: 70,
              child: Container(
                decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(8)),
                alignment: Alignment.center,
                child: Part('st-sign',
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      c.mark(size: 34),
                      const SizedBox(width: 10),
                      Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 32)),
                    ])),
              ),
            ),
            Positioned(
              left: 4,
              right: 4,
              top: 96,
              height: 30,
              child: ClipPath(
                clipper: _Clip(ClipPoly.pct(const [(0, 0), (1, 0), (.97, 1), (.03, 1)])),
                child: ClipRRect(borderRadius: BorderRadius.circular(2), child: CustomPaint(painter: _StripePaint(c.accent, _white))),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 138,
              bottom: 0,
              // grid 1fr 54px 1fr, gap 8: each 1fr grows to its 96 px photo, so
              // the row (262) overhangs the 234 px box on the right.
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 0, bottom: 0, width: 96, child: window(0)),
                Positioned(left: 104, top: 0, bottom: 0, width: 54, child: DecoratedBox(decoration: BoxDecoration(color: mix(70, c.bg, black), borderRadius: top(6)))),
                Positioned(left: 166, top: 0, bottom: 0, width: 96, child: window(1)),
              ]),
            ),
          ]),
        ),
      );
      Widget post(double x) => Positioned(
            left: x,
            bottom: 198,
            width: 8,
            height: 290,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF0C1735), borderRadius: BorderRadius.circular(4)))),
              const Positioned(
                left: -14,
                top: -6,
                width: 36,
                height: 16,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: Color(0xFF0C1735),
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8), bottomLeft: Radius.circular(3), bottomRight: Radius.circular(3)))),
              ),
            ]),
          );
      return ClipRect(
        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('st-far',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (final (x, y, w) in far)
                    Positioned(left: x, top: y, width: w, bottom: 204, child: DecoratedBox(decoration: BoxDecoration(color: mix(9), borderRadius: top(6)))),
                ])),
          ),
          Positioned.fill(child: Part('st-mid', child: Stack(clipBehavior: Clip.none, children: [...mid, brand]))),
          Positioned.fill(
            child: Part('st-front',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: -900, right: -200, bottom: 0, height: 204, child: ColoredBox(color: mix(26, black, c.bg))),
                  Positioned(left: -900, right: -200, bottom: 192, height: 12, child: ColoredBox(color: mix(30, _white, c.bg))),
                  for (final x in const [-760.0, -420.0, -90.0, 18.0, 364.0]) post(x),
                ])),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 704,
            child: Part('st-tag', child: Line(c.a.tagline, SplashFonts.tag(cmix(_white, .78, c.bg), size: 16))),
          ),
        ]),
      );
    },
    intro: (c) {
      final glide = Ease.cb(.16, .84, .3, 1);
      return [
        for (final s in const ['st-far', 'st-mid', 'st-front']) _fadeIn(s, 0, 160),
        Tk('st-far', const [Kf(t: Tf(x: 90)), Kf(t: Tf())], dur: 760, ease: glide, add: true),
        Tk('st-mid', const [Kf(t: Tf(x: 560)), Kf(t: Tf())], dur: 760, ease: glide, add: true),
        Tk('st-front', const [Kf(t: Tf(x: 980)), Kf(t: Tf())], dur: 760, ease: glide, add: true),
        // The sign lights as the street comes to rest.
        Tk('st-sign', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 600),
        _rise('st-tag', 700, 280, 6),
      ];
    },
  ),

  // 10 — Colour swipe: brand-colour blocks swipe down three tall panels to
  // reveal products, then the panels close down into the logo tile.
  SplashDef(
    id: 'shop-colour-swipe',
    cat: 'shopping',
    sub: 'retail',
    name: 'Colour swipe',
    line: 'Brand-colour blocks swipe down three tall panels to reveal products, then the panels close down into the logo tile.',
    uses: const ['brand', 'mark', 'tagline', 'products[3]', 'colours'],
    args: const {
      'brand': 'Arlo',
      'tagline': 'Design for every day',
      'mark': 'bag',
      'bg': '#f3f0ea',
      'ink': '#141414',
      'accent': '#ff5a2e',
      'muted': '#6e6a63',
      'products': ['vase', 'lamp', 'kettle', 'chair', 'phones', 'candle'],
    },
    build: (c) {
      final surf = [const Color(0xFFE7E1D6), c.accent, const Color(0xFFDFE3E6)], block = [c.accent, c.ink, c.accent];
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: Part('cs-win',
              child: Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: i * 130.0,
                    top: 0,
                    bottom: 0,
                    width: 130,
                    child: ClipRect(
                      child: Stack(fit: StackFit.expand, children: [
                        Part('cs-in$i',
                            child: ColoredBox(
                              color: surf[i],
                              child: OverflowBox(minWidth: 0, minHeight: 0, maxWidth: 150, maxHeight: 150, child: Part('cs-img$i', child: c.img(i, width: 150, height: 150))),
                            )),
                        Part('cs-b$i', child: ColoredBox(color: block[i])),
                      ]),
                    ),
                  ),
                Positioned(left: 155, top: 362, child: Part('cs-mark', child: c.mark(size: 80, color: _white))),
              ])),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 510,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('cs-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
            const SizedBox(height: 10),
            Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('cs-b$i', const [
          Kf(t: Tf(yp: -1.01), ease: Ease.inOut),
          Kf(t: Tf(), off: .45, ease: Ease.inOut),
          Kf(t: Tf(), off: .5, ease: Ease.inOut),
          Kf(t: Tf(yp: 1.01)),
        ], dur: 440, ease: Ease.linear, delay: i * 70),
        // The product is placed while the block covers the panel.
        Tk('cs-in$i', const [
          Kf(o: 0, t: Tf(s: 1.08), off: 0),
          Kf(o: 0, t: Tf(s: 1.08), off: .47, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.08), off: .48, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1)),
        ], dur: 600, ease: Ease.linear, delay: i * 70),
      ],
      // Collapse: the window closes from full screen to the 120 px logo tile.
      Tk('cs-win', const [
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
        Kf(clip: ClipInset(Len(342), Len(135), Len(382), Len(135), radius: 32)),
      ], dur: 380, ease: Ease.inOut, delay: 560),
      Tk('cs-img1', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: .85))], dur: 220, ease: Ease.exit, delay: 600),
      Tk('cs-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 600),
      _rise('cs-tag', 700, 280, 6),
      _rise('cs-word', 660, 320, 10),
    ],
  ),

  // 11 — Barcode: a barcode prints in, a red scan line sweeps down it, and the
  // bars resolve into the wordmark behind the line.
  SplashDef(
    id: 'shop-barcode',
    cat: 'shopping',
    sub: 'retail',
    name: 'Barcode',
    line: 'A barcode prints in, a red scan line sweeps down it, and the bars resolve into the wordmark behind the line.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tillo', 'tagline': 'Scan, tap, done', 'mark': 'tag', 'bg': '#f4f1ea', 'ink': '#141414', 'accent': '#ff3b30', 'muted': '#6e6a63'},
    build: (c) {
      // Bar widths from the brand name, so every brand gets its own code.
      final (bars, x) = _bars(c.a.brand);
      final off = (300 - x) / 2;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 340,
              height: 200,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: Part('bc-frame', child: CustomPaint(painter: _CornerPaint(cmix(c.ink, .30, transparent))))),
                Positioned(
                  left: 20 + off,
                  top: 30,
                  width: x,
                  height: 140,
                  child: Part('bc-bars',
                      child: Stack(clipBehavior: Clip.none, children: [
                        for (var i = 0; i < bars.length; i++)
                          Positioned(left: bars[i].$1, top: 0, bottom: 0, width: bars[i].$2, child: Part('bc-bar$i', origin: Alignment.bottomCenter, child: ColoredBox(color: c.ink))),
                      ])),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  top: 30,
                  height: 140,
                  child: Part('bc-wm', child: Center(child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 88, ls: -.04)))),
                ),
                Positioned(
                  left: 4,
                  right: 4,
                  top: 29,
                  height: 3,
                  child: Part('bc-line',
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: c.accent, borderRadius: BorderRadius.circular(2), boxShadow: [cssShadow(0, 0, 14, cmix(c.accent, .55, transparent), spread: 2)]))),
                ),
              ]),
            ),
            const SizedBox(height: 26),
            Part('bc-tag', child: Line(c.a.tagline, SplashFonts.grotesk(size: 13, weight: FontWeight.w500, ls: .32, color: c.muted), upper: true)),
          ]),
        ),
      );
    },
    intro: (c) {
      final n = _bars(c.a.brand).$1.length;
      return [
        _fadeIn('bc-frame', 0, 240),
        Tk('bc-frame', const [Kf(t: Tf(s: 1.06)), Kf(t: Tf(s: 1))], dur: 360, ease: Ease.out, add: true),
        for (var i = 0; i < n; i++) Tk('bc-bar$i', const [Kf(o: 0, t: Tf(sy: .5)), Kf(o: 1, t: Tf(sy: 1))], dur: 200, ease: Ease.out, delay: 30 + (i / n * 200).round()),
        // The scan: the line, the bars and the wordmark share one clock.
        Tk('bc-line', const [
          Kf(o: 0, t: Tf(), ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .15, ease: Ease.inOut),
          Kf(o: 1, t: Tf(y: 140), off: .82, ease: Ease.out),
          Kf(o: 0, t: Tf(y: 140)),
        ], dur: 660, ease: Ease.linear, delay: 240),
        Tk('bc-bars', [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(1, 0, 0, 0))], dur: 442, ease: Ease.inOut, delay: 339),
        Tk('bc-wm', const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: 330),
        Tk('bc-wm', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 442, ease: Ease.inOut, delay: 339),
        _rise('bc-tag', 660, 300, 6),
      ];
    },
  ),
];
