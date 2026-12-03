// Food splashes C (variants/food-c.js) — coffee, drinks and late night.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- The food-c.js helpers ---------------------------------------------------

const _coffee = ['food/latte', 'food/croissant', 'food/donut', 'food/cookies', 'food/cake', 'food/latte', 'food/croissant'];
const _drinks = ['food/bubble_tea', 'food/smoothie', 'food/latte', 'food/ice_cream', 'food/cupcake', 'food/bubble_tea', 'food/smoothie'];
const _white = Color(0xFFFFFFFF);

/// `rise(c, el, delay, dur, dy)`.
Tk _rise(String p, int delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(p, delay, dur, dy);

/// The name: opacity 0 → 1, translateY(12px) → none.
Tk _word(String p, int delay, int dur) => Moves.fadeUp(p, delay, dur, 12);

/// The latte photo (900 × 600, cup centred at 336,303, rim Ø 372) cropped to
/// its cup: fills a [d] × [d] box with the rim at the edge (`cupPhoto`).
Widget _cupPhoto(SplashCtx c, double d) {
  final s = d / 372;
  return SizedBox(
    width: d,
    height: d,
    child: Stack(clipBehavior: Clip.none, children: [
      Positioned(left: d / 2 - 336 * s, top: d / 2 - 303 * s, width: 900 * s, height: 600 * s, child: c.img(0, width: 900 * s, height: 600 * s, fit: BoxFit.fill)),
    ]),
  );
}

/// The `.sp-col` under a design: the name, a [gap], the tagline.
Widget _nameCol(double top, Widget word, Widget tag, {double gap = 12}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [word, SizedBox(height: gap), tag]),
    );

Path _p(String d) => parseSvgPath(d);

/// [path] moved by an SVG `transform` built from [m].
Path _tx(Path path, Matrix4 m) => path.transform(m.storage);

/// `rotate(deg) translate(0 -r)` (SVG attribute order).
Matrix4 _rotOut(double deg, double r) => Matrix4.rotationZ(deg * math.pi / 180)..translateByDouble(0, -r, 0, 1);

/// One shape to paint, in the painter's own units.
class _Sh {
  const _Sh(this.path, {this.fill, this.stroke, this.width = 0, this.cap = StrokeCap.butt, this.join = StrokeJoin.miter, this.draw = 1, this.dash});
  final Path path;
  final Color? fill, stroke;
  final double width;
  final StrokeCap cap;
  final StrokeJoin join;

  /// `pathLength="1"` draw-on (0..1).
  final double draw;

  /// `stroke-dasharray: on off` (starts at the path's start).
  final (double, double)? dash;
}

/// Paints [shapes], scaled by [scale] and moved by [offset] (an SVG's
/// viewBox and a `translate` group).
class _Shapes extends CustomPainter {
  _Shapes(this.shapes, {this.scale = 1, this.offset = Offset.zero});
  final List<_Sh> shapes;
  final double scale;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(scale);
    canvas.translate(offset.dx, offset.dy);
    for (final s in shapes) {
      if (s.fill != null) canvas.drawPath(s.path, Paint()..color = s.fill!);
      final st = s.stroke;
      if (st == null || s.width <= 0 || s.draw <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width
        ..strokeCap = s.cap
        ..strokeJoin = s.join
        ..color = st;
      var path = s.draw < 1 ? drawnPath(s.path, s.draw) : s.path;
      final dash = s.dash;
      if (dash != null) {
        final out = Path();
        for (final m in path.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += dash.$1 + dash.$2) {
            out.addPath(m.extractPath(d, math.min(d + dash.$1, m.length)), Offset.zero);
          }
        }
        path = out;
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Shapes o) => true;
}

Widget _paint(List<_Sh> shapes, {double scale = 1, Offset offset = Offset.zero}) => CustomPaint(painter: _Shapes(shapes, scale: scale, offset: offset), size: Size.infinite);

/// A logo mark whose two strokes are drawn on by parts [p0] and [p1].
Widget _drawnMark(SplashCtx c, String p0, String p1, {required double size, Color? color}) =>
    Builder(builder: (ctx) => c.mark(size: size, color: color, drawEach: [Part.valuesOf(ctx, p0).draw, Part.valuesOf(ctx, p1).draw]));

final List<SplashDef> foodC = [
  // 1 — Pour fill [coffee] ---------------------------------------------------
  SplashDef(
    id: 'food-pour-fill',
    cat: 'food',
    sub: 'coffee',
    name: 'Pour fill',
    line: 'Coffee pours into a glass, the line rises to the brim, the view tips to the latte from above; the name follows.',
    uses: const ['brand', 'tagline', 'products[1]', 'colours'],
    args: const {'brand': 'Ristra', 'tagline': 'Poured to order', 'mark': 'cup', 'bg': '#efe2cf', 'ink': '#2e1c12', 'accent': '#b06a35', 'muted': '#7a5a44', 'products': _coffee, 'homeBg': '#fbf6ef', 'homeInk': '#2e1c12'},
    build: (c) {
      const body = 'M34 30H186L176 158Q173 186 146 186H74Q47 186 44 158Z', outline = 'M34 30 44 158Q47 186 74 186H146Q173 186 176 158L186 30';
      const coffee = Color(0xFF5B341E);
      return StageBox(children: [
        Positioned(
          left: 85,
          top: 256,
          width: 220,
          height: 200,
          child: Part(
            'pf-glass',
            origin: const Alignment(0, .2),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 104,
                top: -150,
                width: 12,
                height: 330,
                child: Part(
                  'pf-stream',
                  origin: Alignment.topCenter,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x005B341E), coffee], stops: [0, .22]),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ShapeClip(
                  ClipSvg(_p(body)),
                  child: const Part(
                    'pf-liquid',
                    child: Stack(children: [
                      Positioned(left: 20, top: 40, width: 180, height: 160, child: ColoredBox(color: coffee)),
                      Positioned(left: 20, top: 40, width: 180, height: 12, child: ColoredBox(color: Color(0xFFC58A52))),
                    ]),
                  ),
                ),
              ),
              Positioned.fill(
                child: Part.builder('pf-body',
                    builder: (_, v) => _paint([_Sh(_p(outline), stroke: c.ink, width: 5, cap: StrokeCap.round, join: StrokeJoin.round, draw: v.draw)])),
              ),
              Positioned.fill(
                child: Part.builder('pf-shine',
                    builder: (_, v) => _paint([_Sh(_p('M56 52 64 150'), stroke: const Color.fromRGBO(255, 255, 255, .7), width: 5, cap: StrokeCap.round, join: StrokeJoin.round, draw: v.draw)])),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 75,
          top: 236,
          width: 240,
          height: 240,
          child: Part(
            'pf-photo',
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [cssShadow(0, 18, 34, const Color.fromRGBO(46, 28, 18, .22))]),
              child: ClipOval(child: _cupPhoto(c, 240)),
            ),
          ),
        ),
        _nameCol(
          520,
          Part('pf-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          Part('pf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) => [
      Tk.draw('pf-body', dur: 320, ease: Ease.inOut),
      Tk('pf-stream', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 200, ease: Ease.out, delay: 150),
      Tk('pf-stream', [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(1, 0, 0, 0))], dur: 150, ease: Ease.inOut, delay: 440),
      Tk('pf-liquid', const [Kf(t: Tf(y: 150)), Kf(t: Tf(y: 4))], dur: 420, ease: Ease.cb(.35, .1, .3, 1), delay: 200),
      Tk.draw('pf-shine', dur: 220, ease: Ease.out, delay: 260),
      // The view tips: the glass flattens away as the cup from above opens up.
      Tk('pf-glass', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(sx: .92, sy: .55))], dur: 240, ease: Ease.exit, delay: 600),
      Tk('pf-photo', const [Kf(o: 0, t: Tf(sx: .94, sy: .5)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 610),
      _rise('pf-tag', 700, 280, 6),
      _word('pf-word', 660, 320),
    ],
  ),

  // 2 — Botanical reveal [coffee] ---------------------------------------------
  SplashDef(
    id: 'food-botanical',
    cat: 'food',
    sub: 'coffee',
    name: 'Botanical reveal',
    line: 'The round badge swells in, a wreath of leaves and small stars blooms around it, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Verde Café', 'tagline': 'Grown slow, poured warm', 'mark': 'cup', 'bg': '#0e3b2c', 'ink': '#f4efe2', 'accent': '#d8b26e', 'muted': '#a9c1b2', 'products': _coffee, 'homeBg': '#f6f8f3', 'homeInk': '#0e3b2c'},
    build: (c) {
      // Two branches curling round the badge from the bottom, leaves alternate
      // tones. Each leaf sits at rotate(a) translateY(-r) rotate(±62) from the
      // centre (180, 180): its centre and its total angle.
      const angles = [160.0, -160.0, 132.0, -132.0, 104.0, -104.0, 76.0, -76.0, 50.0, -50.0];
      Widget at(double a, double r, double w, double h, double turn, Widget child) {
        final rad = a * math.pi / 180;
        return Positioned(
          left: 180 + r * math.sin(rad) - w / 2,
          top: 180 - r * math.cos(rad) - h / 2,
          width: w,
          height: h,
          child: Transform.rotate(angle: turn * math.pi / 180, child: child),
        );
      }

      const leafVb = Rect.fromLTWH(-20, -9, 40, 18), starVb = Rect.fromLTWH(-10, -10, 20, 20);
      const stars = [(-20.0, 172.0), (20.0, 172.0), (0.0, 192.0), (-40.0, 156.0), (40.0, 156.0)];
      return StageBox(children: [
        Positioned(
          left: 15,
          top: 200,
          width: 360,
          height: 360,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < angles.length; i++)
              at(
                angles[i],
                i < 2 ? 116 : 124,
                i < 4 ? 56 : 46,
                i < 4 ? 25 : 21,
                angles[i] + (angles[i] > 0 ? 62 : -62),
                Part('bt-leaf$i',
                    child: SvgPaint(viewBox: leafVb, shapes: [
                      SvgShape.path('M-20 0C-10-11 10-11 20 0 10 11-10 11-20 0Z', fill: i % 4 < 2 ? const Color(0xFF7FB08C) : c.accent),
                      SvgShape.path('M-16 0H14', stroke: c.bg, width: 1.6, opacity: .55),
                    ])),
              ),
            for (var i = 0; i < stars.length; i++)
              at(
                stars[i].$1,
                stars[i].$2,
                i == 2 ? 22 : 14,
                i == 2 ? 22 : 14,
                stars[i].$1,
                Part('bt-star$i',
                    child: SvgPaint(viewBox: starVb, shapes: [SvgShape.path('M0-10C1 -2 2 -1 10 0 2 1 1 2 0 10-1 2-2 1-10 0-2-1-1-2 0-10Z', fill: c.accent)])),
              ),
            Positioned(
              left: 102,
              top: 102,
              width: 156,
              height: 156,
              child: Part(
                'bt-badge',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink, boxShadow: [BoxShadow(spreadRadius: 6, color: cmix(c.ink, .18, transparent))]),
                  child: Stack(alignment: Alignment.center, children: [
                    Positioned(
                      left: 9,
                      top: 9,
                      right: 9,
                      bottom: 9,
                      child: Opacity(opacity: .85, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.bg, width: 2)))),
                    ),
                    c.mark(size: 76, color: c.bg),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        _nameCol(
          572,
          Part('bt-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          Part('bt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16, ls: .02))),
        ),
      ]);
    },
    intro: (c) => [
      Tk('bt-badge', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft),
      for (var i = 0; i < 10; i++)
        Tk('bt-leaf$i', [Kf(o: 0, t: Tf(rot: i.isOdd ? 24 : -24, s: .8)), const Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 200 + (i ~/ 2) * 60),
      for (var i = 0; i < 5; i++)
        Tk('bt-star$i', const [Kf(o: 0, t: Tf(s: .5, rot: -45)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 420 + const [1, 1, 0, 2, 2][i] * 70),
      _rise('bt-tag', 700, 280, 6),
      Tk('bt-word', const [Kf(o: 0, t: Tf(y: 12), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 340, ease: Ease.out, delay: 620),
    ],
  ),

  // 3 — Origin pattern [coffee] -----------------------------------------------
  SplashDef(
    id: 'food-origin-pattern',
    cat: 'food',
    sub: 'coffee',
    name: 'Origin pattern',
    line: 'A mandala of leaves and seeds spins out from the centre ring by ring; the logo lands in its heart and the name below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kaffa', 'tagline': 'Single origin, roasted weekly', 'mark': 'cup', 'bg': '#6e2a1b', 'ink': '#fdf0e1', 'accent': '#f2b04a', 'muted': '#e9c4a7', 'products': _coffee, 'homeBg': '#fdf7f1', 'homeInk': '#3a170e'},
    build: (c) {
      String petal(double len, double w) => 'M0 0C$w ${-len * .3} $w ${-len * .75} 0 ${-len}C${-w} ${-len * .75} ${-w} ${-len * .3} 0 0Z';
      List<_Sh> ring(int n, double r, String d, Color fill, [double off = 0]) {
        final base = _p(d);
        return [for (var i = 0; i < n; i++) _Sh(_tx(base, _rotOut(i * 360 / n + off, r)), fill: fill)];
      }

      const cream = Color(0xFFF7D7A8);
      final seeds = [
        for (var i = 0; i < 24; i++)
          _Sh(_tx(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: i.isOdd ? 4 : 6)), _rotOut(i * 15.0, 152)),
              fill: i.isOdd ? c.ink.withValues(alpha: .55) : cream),
      ];
      // The rings (in the svg's centred group): outer, middle, inner, core.
      final rings = [
        [
          _Sh(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 166), 0, math.pi * 2 - 1e-6), stroke: c.accent.withValues(alpha: .7), width: 1.5, dash: (2, 7)),
          ...seeds,
        ],
        ring(12, 92, petal(46, 15), const Color(0xFFE3763F), 15),
        [...ring(12, 64, petal(40, 13), c.accent), ...ring(12, 112, 'M0 0l5-8 5 8-5 8z', cream.withValues(alpha: .9), 15)],
      ];
      return StageBox(children: [
        Positioned(
          left: 15,
          top: 196,
          width: 360,
          height: 360,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++) Positioned.fill(child: Part('op-ring$i', child: _paint(rings[i], offset: const Offset(180, 180)))),
            Positioned.fill(
              child: Part(
                'op-core',
                child: _paint([
                  _Sh(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 66)), fill: c.bg),
                  _Sh(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 58)), stroke: c.ink.withValues(alpha: .8), width: 2),
                ], offset: const Offset(180, 180)),
              ),
            ),
          ]),
        ),
        Positioned(left: 155, top: 336, child: Part('op-mark', child: _drawnMark(c, 'op-m0', 'op-m1', size: 80))),
        _nameCol(
          616,
          Part('op-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56))),
          Part('op-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) => [
      // Inner ring first: ring 2 (i 0), ring 1 (i 1), ring 0 (i 2).
      for (var i = 0; i < 3; i++)
        Tk('op-ring${2 - i}', [Kf(o: 0, t: Tf(rot: i.isOdd ? 70 : -70, s: .6)), const Kf(o: 1, t: Tf())], dur: 640, ease: Ease.emphasized, delay: i * 90),
      Tk('op-core', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 300),
      Tk.draw('op-m0', dur: 380, ease: Ease.inOut, delay: 400),
      Tk.draw('op-m1', dur: 300, ease: Ease.inOut, delay: 480),
      Tk('op-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 400),
      _rise('op-tag', 700, 280, 6),
      _word('op-word', 620, 340),
    ],
  ),

  // 4 — Bean crack [coffee] -----------------------------------------------------
  SplashDef(
    id: 'food-bean-crack',
    cat: 'food',
    sub: 'coffee',
    name: 'Bean crack',
    line: 'A coffee bean turns in, cracks along its seam and its halves part to reveal the logo; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crackle', 'tagline': 'Fresh roast, cracked open', 'mark': 'cup', 'bg': '#f2e6d6', 'ink': '#2f1c12', 'accent': '#6b3d22', 'muted': '#86695a', 'products': _coffee, 'homeBg': '#fcf7f0', 'homeInk': '#2f1c12'},
    build: (c) {
      const seam = 'M80 12C48 62 112 158 80 208';
      Widget half(bool left) => _paint([
            _Sh(_p('${seam}A72 98 0 0 ${left ? 1 : 0} 80 12Z'), fill: c.accent),
            _Sh(_p(left ? 'M40 44C24 74 22 128 38 166' : 'M122 58C136 92 134 140 118 174'),
                stroke: const Color.fromRGBO(255, 255, 255, .16), width: 9, cap: StrokeCap.round),
          ]);
      return StageBox(children: [
        Positioned(left: 0, right: 0, top: 333, child: Center(child: Part('bc-mark', child: c.mark(size: 104)))),
        Positioned(
          left: 115,
          top: 275,
          width: 160,
          height: 220,
          child: Part(
            'bc-bean',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('bc-l', origin: const Alignment(-.4, 0), child: half(true))),
              Positioned.fill(child: Part('bc-r', origin: const Alignment(.4, 0), child: half(false))),
              Positioned.fill(
                child: Part.builder('bc-seam',
                    builder: (_, v) => _paint([_Sh(_p(seam), stroke: const Color(0xFF2A150B), width: 7, cap: StrokeCap.round, draw: v.draw)])),
              ),
            ]),
          ),
        ),
        _nameCol(
          540,
          Part('bc-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          Part('bc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) {
      Tk split(String p, double x, double r) => Tk(p, [const Kf(t: Tf()), Kf(t: Tf(x: x, y: 6, rot: r))], dur: 440, ease: Ease.emphasized, delay: 470);
      return [
        Tk('bc-bean', const [Kf(o: 0, t: Tf(s: .85, rot: -24)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
        Tk.draw('bc-seam', dur: 200, ease: Ease.inOut, delay: 260),
        Tk('bc-seam', const [Kf(o: 1), Kf(o: 0)], dur: 120, ease: Ease.out, delay: 470),
        // A tiny tense: the bean tightens before it gives.
        Tk('bc-bean', const [Kf(t: Tf(s: 1), ease: Ease.out), Kf(t: Tf(s: .96), off: .6, ease: Ease.out), Kf(t: Tf(s: 1))], dur: 200, ease: Ease.linear, delay: 380, add: true),
        split('bc-l', -98, -12),
        split('bc-r', 98, 12),
        Tk('bc-mark', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 520),
        _rise('bc-tag', 700, 280, 6),
        _word('bc-word', 640, 320),
      ];
    },
  ),

  // 5 — Sleeve wrap [coffee] ----------------------------------------------------
  SplashDef(
    id: 'food-sleeve-wrap',
    cat: 'food',
    sub: 'coffee',
    name: 'Sleeve wrap',
    line: 'A take-away cup slides up, a kraft sleeve wraps around it and the brand stamps onto the sleeve.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Steamwell', 'tagline': 'Coffee to go, done properly', 'mark': 'cup', 'bg': '#c4432a', 'ink': '#fff6ea', 'accent': '#c49563', 'muted': '#ffd9c7', 'products': _coffee, 'homeBg': '#fff8f2', 'homeInk': '#2a140c'},
    build: (c) {
      // linear-gradient(to right, rgba(0,0,0,.16), transparent 22%, transparent 70%, rgba(0,0,0,.2))
      const shade = CssLinearLayer(90, [Color(0x29000000), Color(0x00000000), Color(0x00000000), Color(0x33000000)], [0, .22, .7, 1]);
      const dark = Color(0xFF2A170F);
      Widget layered(Color base, List<CssLayer> layers) => Stack(fit: StackFit.expand, children: [ColoredBox(color: base), CssBackground(layers)]);
      // The sleeve is a data-fit-box padded 18 px a side: in stage px (the
      // cup is scaled 1.18 about x 195) its inner edges are 124.5 … 265.5,
      // and an app's longer name is set smaller to keep inside them.
      final nameSize = c.a.brand == 'Steamwell'
          ? 24.0
          : fitNameRounds(24, (f) {
              final w = SplashFonts.measure(c.a.brand, size: f, ls: -.02) * 1.18;
              return (195 - w / 2, 195 + w / 2);
            }, lo: 124.5, hi: 265.5);
      return StageBox(children: [
        Positioned(
          left: 95,
          top: 196,
          width: 200,
          height: 320,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.translationValues(0, 26, 0)..scaleByDouble(1.18, 1.18, 1, 1),
            child: Part(
              'sw-cup',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 30,
                  width: 140,
                  top: 320 + 14 - 22,
                  height: 22,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
                    child: const DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(40, 8, 0, .28), borderRadius: BorderRadius.all(Radius.elliptical(70, 11)))),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: 44,
                  width: 160,
                  height: 270,
                  child: ShapeClip(ClipPoly.pct(const [(0, 0), (1, 0), (.88, 1), (.12, 1)]), child: layered(const Color(0xFFFFFAF3), const [shade])),
                ),
                const Positioned(
                  left: 24,
                  top: 8,
                  width: 152,
                  height: 24,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFF3A2219),
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4)),
                    ),
                  ),
                ),
                Positioned(left: 12, top: 28, width: 176, height: 18, child: ClipRRect(borderRadius: BorderRadius.circular(6), child: layered(dark, const [shade]))),
                Positioned(
                  left: 25,
                  top: 120,
                  width: 150,
                  height: 104,
                  child: Part(
                    'sw-wrap',
                    origin: Alignment.centerLeft,
                    child: ShapeClip(
                      ClipPoly.pct(const [(0, 0), (1, 0), (.97, 1), (.03, 1)]),
                      child: Stack(fit: StackFit.expand, children: [
                        layered(c.accent, const [
                          shade,
                          // repeating-linear-gradient(to bottom, rgba(0,0,0,.05) 0 2px, transparent 2px 6px)
                          CssLinearLayer(180, [Color(0x0D000000), Color(0x0D000000), Color(0x00000000), Color(0x00000000)], [0, 2, 2, 6], period: 6),
                        ]),
                        Center(
                          child: OverflowBox(
                            maxWidth: double.infinity,
                            child: Part(
                              'sw-print',
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                c.mark(size: 24, color: dark),
                                const SizedBox(height: 6),
                                Line(c.a.brand, SplashFonts.display(size: nameSize, weight: FontWeight.w600, color: dark, height: 1, ls: -.02)),
                              ]),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: 612, child: Part('sw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 17)))),
      ]);
    },
    intro: (c) {
      // perspective(380px) rotateY(-40deg) scaleX(.85) → none: the browser
      // interpolates the perspective's inverse (1/380 → 0), so the segment is
      // written out in steps with the perspective at 380 / (1 − k).
      const n = 7;
      return [
        Tk('sw-cup', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.drawer),
        // The sleeve comes round the cup: it unfolds from the left edge in depth.
        Tk('sw-wrap', [
          const Kf(o: 0, t: Tf(persp: 380, rotY: -84, sx: .6)),
          const Kf(o: 1, t: Tf(persp: 380, rotY: -40, sx: .85), off: .3),
          for (var k = 1; k < n; k++) Kf(o: 1, t: Tf(persp: 380 / (1 - k / n), rotY: -40 * (1 - k / n), sx: .85 + .15 * k / n), off: .3 + .7 * k / n),
          const Kf(o: 1, t: Tf()),
        ], dur: 420, ease: Ease.out, delay: 280),
        // Stamp: the print presses on, crisp.
        Tk('sw-print', const [Kf(o: 0, t: Tf(s: 1.18), blur: 3), Kf(o: 1, t: Tf(), blur: 0)], dur: 240, ease: Ease.out, delay: 640),
        _rise('sw-tag', 700, 280, 6),
      ];
    },
  ),

  // 6 — Pour-over drip [coffee] -------------------------------------------------
  SplashDef(
    id: 'food-pour-over',
    cat: 'food',
    sub: 'coffee',
    name: 'Pour-over drip',
    line: 'Three drops fall in rhythm, each fills a ring; the three rings gather into one and the logo draws inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Three Drops', 'tagline': 'Slow coffee, brewed fast', 'mark': 'cup', 'bg': '#17120e', 'ink': '#f5e9d6', 'accent': '#d9964f', 'muted': '#a89580', 'products': _coffee, 'homeBg': '#faf5ee', 'homeInk': '#17120e'},
    build: (c) {
      const xs = [117.0, 195.0, 273.0];
      // The ring: r 31 at (34, 34), rotate(-90 34 34) — drawn from 12 o'clock.
      final ring = Path()..addArc(Rect.fromCircle(center: const Offset(34, 34), radius: 31), -math.pi / 2, math.pi * 2 - 1e-6);
      return StageBox(children: [
        for (var i = 0; i < 3; i++) ...[
          Positioned(
            left: xs[i] - 34,
            top: 346,
            width: 68,
            height: 68,
            child: Part(
              'po-w$i',
              child: Stack(children: [
                Positioned(
                  left: 4,
                  top: 4,
                  right: 4,
                  bottom: 4,
                  child: Part('po-disc$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
                ),
                Positioned.fill(child: Part.builder('po-ring$i', builder: (_, v) => _paint([_Sh(ring, stroke: c.accent, width: 2.5, draw: v.draw)]))),
              ]),
            ),
          ),
          Positioned(
            left: xs[i] - 10,
            top: 366,
            width: 20,
            height: 28,
            child: Part('po-drop$i', child: _paint([_Sh(_p('M10 1C10 1 2 12 2 18a8 8 0 0 0 16 0C18 12 10 1 10 1z'), fill: c.accent)])),
          ),
        ],
        Positioned(left: 157, top: 342, child: Part('po-mark', child: _drawnMark(c, 'po-m0', 'po-m1', size: 76, color: c.bg))),
        _nameCol(
          500,
          Part('po-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          Part('po-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) ...[
        Tk('po-drop$i', const [
          Kf(o: 0, t: Tf(y: -210), off: 0, ease: Ease.fall),
          Kf(o: 1, t: Tf(y: -150), off: .25, ease: Ease.fall),
          Kf(o: 1, t: Tf(y: -8, sy: 1.1), off: .9, ease: Ease.out),
          Kf(o: 0, t: Tf(y: 2, sx: 1.3, sy: .5), off: 1),
        ], dur: 230, ease: Ease.linear, delay: i * 130),
        Tk.draw('po-ring$i', dur: 240, ease: Ease.out, delay: i * 130 + 200),
        Tk('po-disc$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: i * 130 + 210),
      ],
      // The rings gather: the outer two slide into the middle one, which grows to hold the logo.
      Tk('po-w0', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: 78, s: .9))], dur: 260, ease: Ease.inOut, delay: 580),
      Tk('po-w2', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: -78, s: .9))], dur: 260, ease: Ease.inOut, delay: 580),
      Tk('po-w1', const [Kf(t: Tf()), Kf(t: Tf(s: 1.75))], dur: 340, ease: Ease.emphasized, delay: 600),
      Tk.draw('po-m0', dur: 280, ease: Ease.inOut, delay: 640),
      Tk.draw('po-m1', dur: 280, ease: Ease.inOut, delay: 690),
      Tk('po-mark', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 640),
      _rise('po-tag', 720, 260, 6),
      _word('po-word', 680, 300),
    ],
  ),

  // 7 — Pearl drop [drinks] -------------------------------------------------------
  SplashDef(
    id: 'food-pearl-drop',
    cat: 'food',
    sub: 'drinks',
    name: 'Pearl drop',
    line: 'Tapioca pearls drop into a glass of milk tea and bounce to the bottom, a straw stabs in; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pearlie', 'tagline': 'Milk tea, pearls first', 'mark': 'cup', 'bg': '#f9dcc8', 'ink': '#4a2416', 'accent': '#e2587a', 'muted': '#94604a', 'products': _drinks, 'homeBg': '#fffaf6', 'homeInk': '#4a2416'},
    build: (c) {
      const glass = 'M10 12H170L154 262Q153 272 143 272H37Q27 272 26 262Z';
      const rest = [(58.0, 254.0), (80.0, 257.0), (103.0, 256.0), (125.0, 253.0), (69.0, 237.0), (114.0, 238.0)];
      final tilt = Matrix4.translationValues(112, 140, 0)
        ..rotateZ(14 * math.pi / 180)
        ..translateByDouble(-112, -140, 0, 1);
      Path circle(double x, double y, double r) => Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r));
      return StageBox(children: [
        Positioned(
          left: 105,
          top: 236,
          width: 180,
          height: 280,
          child: Part(
            'pd-glass',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 20,
                width: 140,
                top: 280 + 16 - 20,
                height: 20,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5, tileMode: TileMode.decal),
                  child: const DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(74, 36, 22, .18), borderRadius: BorderRadius.all(Radius.elliptical(70, 10)))),
                ),
              ),
              Positioned.fill(
                child: Part(
                  'pd-straw',
                  child: _paint([
                    _Sh(_tx(Path()..addRRect(RRect.fromLTRBR(103, -96, 121, 260, const Radius.circular(9))), tilt), fill: c.accent),
                    _Sh(_tx(Path()..addRect(const Rect.fromLTWH(107, -96, 4, 356)), tilt), fill: const Color.fromRGBO(255, 255, 255, .25)),
                  ]),
                ),
              ),
              Positioned.fill(
                child: ShapeClip(
                  ClipSvg(_p(glass)),
                  child: _paint([
                    _Sh(Path()..addRect(const Rect.fromLTWH(0, 44, 180, 240)), fill: const Color(0xFFE2B48A).withValues(alpha: .9)),
                    _Sh(Path()..addRect(const Rect.fromLTWH(0, 44, 180, 20)), fill: const Color(0xFFF6E5CF)),
                  ]),
                ),
              ),
              for (var i = 0; i < rest.length; i++)
                Positioned.fill(
                  child: Part(
                    'pd-pearl$i',
                    child: _paint([
                      _Sh(circle(rest[i].$1, rest[i].$2, 10.5), fill: const Color(0xFF2B1610)),
                      _Sh(circle(rest[i].$1 - 3.5, rest[i].$2 - 3.5, 3), fill: const Color.fromRGBO(255, 255, 255, .35)),
                    ]),
                  ),
                ),
              Positioned.fill(
                child: _paint([
                  _Sh(_p(glass), fill: const Color.fromRGBO(255, 255, 255, .14), stroke: c.ink, width: 4, cap: StrokeCap.round, join: StrokeJoin.round),
                  _Sh(_p('M32 30 46 236'), stroke: const Color.fromRGBO(255, 255, 255, .6), width: 5, cap: StrokeCap.round, join: StrokeJoin.round),
                ]),
              ),
            ]),
          ),
        ),
        _nameCol(
          560,
          Part('pd-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          Part('pd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) {
      const order = [4, 1, 5, 0, 3, 2];
      return [
        Tk('pd-glass', const [Kf(o: 0, t: Tf(y: 26)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.drawer),
        for (var i = 0; i < 6; i++)
          Tk('pd-pearl$i', const [
            Kf(o: 0, t: Tf(y: -300), off: 0, ease: Ease.fall),
            Kf(o: 1, t: Tf(y: -250), off: .12, ease: Ease.fall),
            Kf(o: 1, t: Tf(), off: .6, ease: Ease.out),
            Kf(o: 1, t: Tf(y: -14), off: .78, ease: Ease.fall),
            Kf(o: 1, t: Tf(), off: 1),
          ], dur: 360, ease: Ease.linear, delay: 120 + order.indexOf(i) * 55),
        // The straw stabs in along its own angle and settles with a tiny give.
        Tk('pd-straw', const [
          Kf(o: 0, t: Tf(x: -44, y: -180), off: 0, ease: Ease.emphasized),
          Kf(o: 1, t: Tf(x: -34, y: -140), off: .15, ease: Ease.emphasized),
          Kf(o: 1, t: Tf(x: 1, y: 4), off: .7, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 560),
        _rise('pd-tag', 720, 260, 6),
        _word('pd-word', 680, 300),
      ];
    },
  ),

  // 8 — Shake pour [drinks] -------------------------------------------------------
  SplashDef(
    id: 'food-shake-pour',
    cat: 'food',
    sub: 'drinks',
    name: 'Shake pour',
    line: 'A mango layer pours in from one side and berry from the other; they swirl together into a gradient behind the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Blendhaus',
      'tagline': 'Shakes & smoothies, blended fresh',
      'mark': 'cup',
      'bg': '#fff1e4',
      'ink': '#ffffff',
      'accent': '#f5731f',
      'muted': '#fff1e8',
      'mix': '#d93a72',
      'products': ['food/smoothie', 'food/bubble_tea', 'food/ice_cream', 'food/latte', 'food/cupcake', 'food/smoothie', 'food/bubble_tea'],
      'homeBg': '#fff9f4',
      'homeInk': '#3a1420',
    },
    build: (c) {
      final a = c.accent, b = c.a.color('mix') ?? const Color(0xFFD93A72);
      // radial-gradient(closest-side, col solid%, color-mix(in srgb, col 0%, transparent))
      Widget blob(String? part, Color col, double x, double y, double d, [double solid = 70]) {
        final glow = RadialGlow(colors: [col, col, col.withValues(alpha: 0)], stops: [0, solid / 100, 1]);
        return Positioned(left: x, top: y, width: d, height: d, child: part == null ? glow : Part(part, child: glow));
      }

      return StageBox(children: [
        Positioned.fill(
          child: ClipRect(
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part('sh-base', child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(160, SplashCtx.stage, [a, cmix(a, .5, b), b], [.12, .5, .88])))),
              ),
              blob('sh-a', a, -470, -160, 860),
              blob('sh-b', b, 0, 150, 860),
              Positioned(
                left: -105,
                top: 122,
                width: 600,
                height: 600,
                child: Part(
                  'sh-swirl',
                  child: Stack(clipBehavior: Clip.none, children: [
                    blob(null, cmix(a, .7, const Color(0xFFFFD27A)), 40, 60, 330, 20),
                    blob(null, cmix(b, .8, const Color(0xFF7A0D3C)), 230, 210, 330, 20),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 300,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sh-mark', child: c.mark(size: 108)),
            const SizedBox(height: 16),
            Part(
              'sh-word',
              child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 52).copyWith(shadows: cssTextShadows(const [(0, 2, 16, Color.fromRGBO(90, 10, 40, .22))]))),
            ),
            const SizedBox(height: 16),
            Part(
              'sh-tag',
              child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16).copyWith(shadows: cssTextShadows(const [(0, 1, 8, Color.fromRGBO(90, 10, 40, .25))]))),
            ),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('sh-a', const [Kf(o: 0, t: Tf(x: -260, y: -60, rot: -30)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('sh-b', const [Kf(o: 0, t: Tf(x: 260, y: 60, rot: 30)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 70),
      Tk('sh-base', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: 280),
      // The two colours stir round each other once and settle as a soft gradient.
      Tk('sh-swirl', const [Kf(o: 0, t: Tf(rot: -200, s: .8)), Kf(o: 1, t: Tf())], dur: 700, ease: Ease.out, delay: 220),
      Tk('sh-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 500),
      _rise('sh-tag', 720, 260, 6),
      _word('sh-word', 640, 300),
    ],
  ),

  // 9 — Neon sign [latenight] ---------------------------------------------------
  SplashDef(
    id: 'food-neon-sign',
    cat: 'food',
    sub: 'latenight',
    name: 'Neon sign',
    line: 'On a dark wall the bowl sign traces on in neon, the name hums to life with two soft dips, and the hours light below.',
    uses: const ['brand', 'sale', 'mark', 'colours'],
    args: const {'brand': 'Nightowl', 'tagline': 'Late food, hot and fast', 'mark': 'bowl', 'bg': '#0d0b1c', 'ink': '#ffe9f7', 'accent': '#ff4fb8', 'muted': '#8d86b5', 'second': '#5cefff'},
    build: (c) {
      final a = c.accent, b = c.a.color('second') ?? const Color(0xFF5CEFFF);
      TextStyle word(Color col, [List<Shadow>? shadows]) => SplashFonts.display(size: 66, weight: FontWeight.w600, color: col, height: 1, ls: -.01).copyWith(shadows: shadows);
      return StageBox(children: [
        Positioned(
          left: -155,
          top: 196,
          width: 700,
          height: 520,
          child: Part('ns-wall', child: RadialGlow(colors: [a.withValues(alpha: .26), a.withValues(alpha: 0)])),
        ),
        Positioned(
          left: 140,
          top: 272,
          child: Part(
            'ns-mark',
            child: Builder(builder: (ctx) {
              final mark = c.mark(size: 110, color: const Color(0xFFFFD6EF), drawEach: [Part.valuesOf(ctx, 'ns-m0').draw, Part.valuesOf(ctx, 'ns-m1').draw]);
              // filter: drop-shadow(0 0 4px a) drop-shadow(0 0 14px a)
              return DropShadow(blur: 14, color: a, child: DropShadow(blur: 4, color: a, child: mark));
            }),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 414,
          height: 80,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, top: 0, child: Part('ns-off', child: Line(c.a.brand, word(cmix(a, .28, c.bg))))),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Part(
                'ns-on',
                child: Line(c.a.brand, word(const Color(0xFFFFE4F5), cssTextShadows([(0, 0, 3, _white), (0, 0, 10, a), (0, 0, 24, a), (0, 0, 48, a)]))),
              ),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 534,
          child: Center(
            child: Part(
              'ns-sale',
              // `box-shadow: 0 0 10px B, 0 0 26px B 60%, inset 0 0 10px B 70%`:
              // the outer glows outside the border box, the inset inside the
              // padding box (inside the 2.5 px border).
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: OuterShadow(radius: BorderRadius.circular(999), shadows: [cssShadow(0, 0, 26, b.withValues(alpha: .6)), cssShadow(0, 0, 10, b)])),
                Positioned.fill(child: Padding(padding: const EdgeInsets.all(2.5), child: InsetShadow(color: b.withValues(alpha: .7), blur: 10, radius: 999))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDFFCFF), width: 2.5), borderRadius: BorderRadius.circular(999)),
                  child: Line(
                    c.a.sale ?? c.a.tagline,
                    SplashFonts.grotesk(size: 22, weight: FontWeight.w600, color: const Color(0xFFE6FDFF), height: 1, ls: .08).copyWith(shadows: cssTextShadows([(0, 0, 6, b), (0, 0, 18, b)])),
                    upper: true,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ]);
    },
    intro: (c) => [
      Tk('ns-mark', const [Kf(o: 0), Kf(o: 1)], dur: 80, ease: Ease.out),
      Tk.draw('ns-m0', dur: 380, ease: Ease.inOut, delay: 20),
      Tk.draw('ns-m1', dur: 260, ease: Ease.inOut, delay: 220),
      Tk('ns-off', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 100),
      // The tube strikes, dips twice (never fully off), then holds.
      Tk('ns-on', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2, ease: Ease.out),
        Kf(o: .45, off: .32, ease: Ease.out),
        Kf(o: 1, off: .46, ease: Ease.out),
        Kf(o: 1, off: .64, ease: Ease.out),
        Kf(o: .6, off: .74, ease: Ease.out),
        Kf(o: 1, off: .86),
        Kf(o: 1, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 300),
      Tk('ns-wall', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 340),
      Tk('ns-sale', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 600),
    ],
  ),

  // 10 — Latte art [coffee] -----------------------------------------------------
  SplashDef(
    id: 'food-latte-art',
    cat: 'food',
    sub: 'coffee',
    name: 'Latte art',
    line: 'A cup on its saucer slides in and turns its handle round; a heart of milk blooms on the crema and the pour pulls a line through it; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rosetta', 'tagline': 'Poured by hand, every cup', 'mark': 'cup', 'bg': '#e9ddcc', 'ink': '#2c1a10', 'accent': '#a8693a', 'muted': '#7d6352', 'products': _coffee, 'homeBg': '#fbf7f1', 'homeInk': '#2c1a10'},
    build: (c) {
      // Drawn from above: saucer, handle, cup, crema (from the accent), and a
      // milk heart with a fainter inner heart; the pull line is crema-coloured.
      final crema = cmix(c.accent, .72, _white);
      const cup = Color(0xFFFFFDF9);
      Widget disc(double l, double t, double s, Decoration d) => Positioned(left: l, top: t, width: s, height: s, child: DecoratedBox(decoration: d));
      const heart = 'M0 40C-26 20 -46 4 -46 -18C-46 -36 -32 -46 -18 -46C-8 -46 -2 -40 0 -32C2 -40 8 -46 18 -46C32 -46 46 -36 46 -18C46 4 26 20 0 40Z';
      const vb = Rect.fromLTWH(-50, -46, 100, 92);
      return StageBox(children: [
        Positioned(
          left: 35,
          top: 220,
          width: 320,
          height: 320,
          child: Part(
            'la-cup',
            child: Stack(clipBehavior: Clip.none, children: [
              disc(0, 0, 320, BoxDecoration(color: const Color(0xFFF6EFE5), shape: BoxShape.circle, boxShadow: [cssShadow(0, 22, 40, const Color.fromRGBO(44, 26, 16, .22))])),
              // box-shadow: inset 0 0 0 2px — a 2 px ring inside the edge.
              disc(34, 34, 252, BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color.fromRGBO(44, 26, 16, .07), width: 2))),
              Positioned(
                left: 236,
                top: 146,
                width: 66,
                height: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cup, borderRadius: BorderRadius.circular(14), boxShadow: [cssShadow(0, 3, 6, const Color.fromRGBO(44, 26, 16, .14))]),
                ),
              ),
              disc(52, 52, 216, BoxDecoration(color: cup, shape: BoxShape.circle, boxShadow: [cssShadow(0, 6, 14, const Color.fromRGBO(44, 26, 16, .18))])),
              // radial-gradient(circle, crema 0, accent 72%, mix 100%): a circle
              // to the farthest corner of the 180 px box.
              Positioned(
                left: 70,
                top: 70,
                width: 180,
                height: 180,
                child: ClipOval(
                  child: CssBackground([
                    CssRadialLayer([crema, c.accent, cmix(c.accent, .7, const Color(0xFF000000))], const [0, .72, 1], size: cssCircleFarthestSize(const Size(180, 180), const Offset(.5, .5))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 145,
          top: 342,
          width: 100,
          height: 92,
          child: Part(
            'la-heart',
            // transform-origin: 50% 20%.
            origin: const Alignment(0, -.6),
            child: Stack(clipBehavior: Clip.none, children: [
              SvgPaint(viewBox: vb, width: 100, height: 92, shapes: [
                const SvgShape.path(heart, fill: Color(0xFFFFFAF2)),
                SvgShape.path(heart, stroke: crema, width: 4, opacity: .55, xf: const SvgXf(y: 4, s: .6)),
              ]),
              Part.builder('la-pull', builder: (_, v) => SvgPaint(viewBox: vb, width: 100, height: 92, draw: v.draw, shapes: [SvgShape.path('M0 -32C0 -20 0 -8 0 6', stroke: crema, width: 4)])),
            ]),
          ),
        ),
        _nameCol(
          566,
          Part('la-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56))),
          Part('la-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
        ),
      ]);
    },
    intro: (c) => [
      // The saucer slides in from the right, turning its handle round to 3 o'clock.
      Tk('la-cup', const [Kf(o: 0, t: Tf(x: 90, rot: 70)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.cb(.2, .8, .2, 1)),
      // The milk blooms from where it lands, near the top of the heart.
      Tk('la-heart', const [Kf(o: 0, t: Tf(s: .25)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 340),
      Tk.draw('la-pull', dur: 240, ease: Ease.inOut, delay: 600),
      Tk('la-word', const [Kf(o: 0, blur: 5), Kf(o: 1, blur: 0)], dur: 300, ease: Ease.out, delay: 680),
      _rise('la-tag', 740, 240, 6),
    ],
  ),
];
