// Food splashes D (variants/food-d.js) — healthy (bowls, leaves, noodles,
// blobs) and bakery (dough, icing, pancakes, sprinkles, sauce). Dish photos
// keep their true colours: only the background is tinted; photos are clipped
// to a plate circle or a rounded card.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/dish.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- The food-d.js helpers ------------------------------------------------------

/// `rise(c, el, delay, dur = 300, dy = 8)`.
Tk _rise(String p, int delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(p, delay, dur, dy);

/// `word(c, el, delay, dur = 320)`: up 10 px out of a 5 px blur.
Tk _word(String p, int delay, [int dur = 320]) => Moves.blurIn(p, delay, dur, 10, 5);


Color _rgba(int r, int g, int b, double a) => Color.fromRGBO(r, g, b, a);
const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// The brand's initial.
String _letter(SplashCtx c) {
  final b = c.a.brand.trim();
  return b.isEmpty ? '' : b[0].toUpperCase();
}

/// A colour list arg (`chips`, `leaves`, `sprinkles`).
List<Color> _colors(SplashCtx c, String k) => [for (final s in ((c.a[k] as List?) ?? const []).cast<String>()) SplashArgs.parseHex(s) ?? _black];

/// The brand name / tagline under a design: `.sp-col` at [top] with [gap].
Widget _col(SplashCtx c, String pre, double top, double size, {double gap = 10}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        SizedBox(height: gap),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
      ]),
    );

/// The plate circles in the source photos (food-d.js `CROP`).
const _salad = PlateCrop.px(900, 900, 460, 452, 326);
const _dumplings = PlateCrop.px(900, 600, 470, 350, 138);
const _noodles = PlateCrop.px(900, 600, 335, 300, 288);
const _donut = PlateCrop.px(600, 900, 295, 438, 180);

/// A path drawn from a list of numbers: M x y, then cubic segments (6 each),
/// closed — the blob morph's `path()` shapes.
Path _numPath(List<double> n) {
  final p = Path()..moveTo(n[0], n[1]);
  for (var i = 2; i + 5 < n.length; i += 6) {
    p.cubicTo(n[i], n[i + 1], n[i + 2], n[i + 3], n[i + 4], n[i + 5]);
  }
  return p..close();
}

/// `blob(cx, cy, rx, ry, {wob, sq, rot})`: a closed smooth blob through 12
/// points (Catmull-Rom → cubic), every number to 0.1 as in the HTML. Every
/// shape has the same commands, so they morph number by number (as CSS
/// interpolates `path()`).
List<double> _blob(double cx, double cy, double rx, double ry, {List<double> wob = const [], double sq = 2, double rot = 0}) {
  const n = 12;
  final pts = <(double, double)>[];
  for (var i = 0; i < n; i++) {
    final t = (i / n) * math.pi * 2 + rot, w = 1 + (wob.isEmpty ? 0 : wob[i % wob.length]);
    final co = math.cos(t), si = math.sin(t);
    final e = 2 / sq; // superellipse: sq 2 = ellipse, 4 = squircle
    pts.add((cx + rx * w * co.sign * math.pow(co.abs(), e), cy + ry * w * si.sign * math.pow(si.abs(), e)));
  }
  final out = <double>[toFixed(pts[0].$1), toFixed(pts[0].$2)];
  for (var i = 0; i < n; i++) {
    final p0 = pts[(i - 1 + n) % n], p1 = pts[i], p2 = pts[(i + 1) % n], p3 = pts[(i + 2) % n];
    out.addAll([
      toFixed(p1.$1 + (p2.$1 - p0.$1) / 6),
      toFixed(p1.$2 + (p2.$2 - p0.$2) / 6),
      toFixed(p2.$1 - (p3.$1 - p1.$1) / 6),
      toFixed(p2.$2 - (p3.$2 - p1.$2) / 6),
      toFixed(p2.$1),
      toFixed(p2.$2),
    ]);
  }
  return out;
}

// ---- Ingredient drop ------------------------------------------------------------

/// Landing spots (x, y, rotation): heaped just above the rim line (y 430).
const _idLand = [(146.0, 400.0, -20.0), (196.0, 392.0, 8.0), (242.0, 406.0, 16.0), (172.0, 418.0, -6.0), (222.0, 422.0, 0.0)];
const _idSize = [56.0, 56.0, 52.0, 48.0, 40.0];

/// The five flat ingredients (leaf, avocado, tomato, cucumber, chickpea).
List<SvgShape> _idChip(int i, List<Color> k) {
  switch (i) {
    case 0:
      return [
        SvgShape.path('M6 44C8 22 24 8 50 6c-2 26-16 42-44 38z', fill: k[0]),
        SvgShape.path('M10 40 40 14', stroke: _rgba(255, 255, 255, .55), width: 2.4),
      ];
    case 1:
      return [
        const SvgShape.path('M28 4c12 0 20 14 22 28 2 13-8 20-22 20S4 45 6 32C8 18 16 4 28 4z', fill: Color(0xFF3F6B25)),
        SvgShape.path('M28 9c9 0 15 12 17 23 2 10-6 15-17 15S9 42 11 32C13 21 19 9 28 9z', fill: k[1]),
        const SvgShape.circle(28, 33, 9, fill: Color(0xFF8A5A2B)),
      ];
    case 2:
      return [
        SvgShape.circle(26, 26, 24, fill: k[2]),
        const SvgShape.circle(26, 26, 17, fill: Color(0xFFF2765C)),
        // Six seeds: ellipses rx 2.2 / ry 3.4 rotated (i·60 + 90)° about their centres.
        for (var s = 0; s < 6; s++)
          SvgShape.ellipse(toFixed(26 + math.cos(s / 6 * math.pi * 2) * 10), toFixed(26 + math.sin(s / 6 * math.pi * 2) * 10), 2.2, 3.4,
              rot: s * 60 + 90, fill: const Color(0xFFFBE3A6)),
      ];
    case 3:
      return [
        const SvgShape.circle(24, 24, 22, fill: Color(0xFF3D7A2C)),
        const SvgShape.circle(24, 24, 18, fill: Color(0xFFD6EBB0)),
        SvgShape.circle(24, 24, 8, fill: k[3], opacity: .55),
      ];
    default:
      return [
        SvgShape.circle(20, 20, 17, fill: k[4]),
        const SvgShape.path('M12 14c6 2 8 8 6 14', stroke: Color(0xFFB98B45), width: 2.4),
      ];
  }
}

// ---- Toss ----------------------------------------------------------------------------

/// Final leaf spots around the word (x, y, rotation, size); word centre ≈ 195, 556.
const _tzSpots = [(50.0, 550.0, -24.0, 54.0), (62.0, 614.0, 28.0, 40.0), (340.0, 546.0, 30.0, 56.0), (328.0, 616.0, -26.0, 42.0), (286.0, 432.0, -38.0, 44.0)];

// ---- Chopsticks -----------------------------------------------------------------------

/// One chopstick: its pivot (fx, fy) at the far end, its length and its
/// open / closed angles (deg). Sticks pivot at their far ends (upper right)
/// and meet over the dish.
({double fx, double fy, double len, double a0, double a1}) _stick(int side) {
  const t = (196.0, 432.0), dir = (-0.664, 0.748), perp = (0.748, 0.664);
  final f = (t.$1 - dir.$1 * 250, t.$2 - dir.$2 * 250);
  final fx = f.$1 + perp.$1 * 11 * side, fy = f.$2 + perp.$2 * 11 * side;
  (double, double) tip(double s) => (t.$1 + perp.$1 * s * side, t.$2 + perp.$2 * s * side);
  double ang((double, double) p) => math.atan2(p.$2 - fy, p.$1 - fx) * 180 / math.pi;
  final closed = tip(5), open = tip(30);
  final len = math.sqrt(math.pow(closed.$1 - fx, 2) + math.pow(closed.$2 - fy, 2));
  return (fx: fx, fy: fy, len: len, a0: ang(open), a1: ang(closed));
}

// ---- Noodle lift -------------------------------------------------------------------

/// The three strands: up out of the bowl, then a full circle round the
/// initial (centre y 250).
List<String> _nlStrands() {
  const cy = 250;
  return [
    for (final (o, r, sw) in const [(-12, 60, 1), (2, 68, 0), (14, 76, 1)])
      () {
        final x = 195 + o;
        final end = 195 + (sw == 1 ? -.1 : .1);
        return 'M$x 548C${x - 34} 470 ${x + 36} 404 195 ${cy + r}A$r $r 0 1 $sw 195 ${cy - r}A$r $r 0 1 $sw $end ${cy + r}';
      }(),
  ];
}

// ---- Proof rise ---------------------------------------------------------------------------

// ---- Sauce drizzle -------------------------------------------------------------------------

/// The knot's loop alone (its faint ring is not part of the drizzle), stroked
/// 4.2 in a 64 box at [size], drawn on to [draw] (the drop-shadow is put
/// round it).
class _Drizzle extends CustomPainter {
  _Drizzle(this.color, this.draw);
  final Color color;
  final double draw;
  static const d = 'M32 32C24 22 8 20 8 32s16 10 24 0 24-10 24 0-16 10-24 0z';

  @override
  void paint(Canvas canvas, Size size) {
    if (draw <= 0) return;
    final s = size.width / 64;
    final path = drawnPath(parseSvgPath(d).transform((Matrix4.identity()..scaleByDouble(s, s, 1, 1)).storage), draw);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2 * s
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color);
  }

  @override
  bool shouldRepaint(_Drizzle o) => o.draw != draw || o.color != color;
}

// ---- Sprinkle burst -------------------------------------------------------------------------

/// Sixteen sprinkles spread round the donut, leaving a gap at the bottom for
/// the name: (x, y, rotation) from the centre.
List<(double, double, double)> _sprinkles() => [
      for (var i = 0; i < 16; i++)
        () {
          final a = (-150 + (i / 15) * 300 - 90) * math.pi / 180, r = 150 + ((i * 37) % 5) * 9.0;
          return (math.cos(a) * r, math.sin(a) * r, ((i * 67) % 180).toDouble());
        }(),
    ];

final List<SplashDef> foodD = [
  // ===================== HEALTHY ==========================================

  // 1 — Ingredient drop
  SplashDef(
    id: 'food-ingredient-drop',
    cat: 'food',
    sub: 'healthy',
    name: 'Ingredient drop',
    line: 'Five flat ingredients — leaf, avocado, tomato, cucumber, chickpea — arc into a bowl; the bowl sinks away and its rim opens into the logo ring.',
    uses: const ['brand', 'tagline', 'colours', 'chips'],
    args: const {
      'brand': 'Verdant',
      'tagline': 'Bowls built from scratch',
      'bg': '#f4efe4',
      'ink': '#1f3a24',
      'accent': '#2f6b3c',
      'muted': '#5f7360',
      'chips': ['#4f9a3c', '#a9c95a', '#e5492f', '#7fae4e', '#e7c27d'],
    },
    build: (c) {
      final k = _colors(c, 'chips');
      return StageBox(children: [
        Positioned.fill(
          child: Part(
            'id-grp',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 95,
                top: 414,
                width: 200,
                height: 32,
                child: Part(
                  'id-inner',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: cmix(c.accent, .72, _black), borderRadius: const BorderRadius.all(Radius.elliptical(100, 16))),
                  ),
                ),
              ),
              // Each chip: a 0 × 0 anchor at its landing spot; the inline SVG
              // sits in a block one line-strut taller (Inter 14 / 1.45: +5.3
              // px below it, measured), centred on the spot by
              // translate(-50%, -50%) — so the spot is that box's centre and
              // the chip sits 2.65 px above it.
              for (var i = 0; i < 5; i++)
                Positioned(
                  left: _idLand[i].$1 - _idSize[i] / 2,
                  top: _idLand[i].$2 - (_idSize[i] + 5.3) / 2,
                  width: _idSize[i],
                  height: _idSize[i] + 5.3,
                  child: Part(
                    'id-x$i',
                    child: Part(
                      'id-y$i',
                      child: Part(
                        'id-r$i',
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.rotationZ(_idLand[i].$3 * math.pi / 180)..scaleByDouble(1.28, 1.28, 1, 1),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SvgPaint(shapes: _idChip(i, k), viewBox: Rect.fromLTWH(0, 0, _idSize[i], _idSize[i]), width: _idSize[i], height: _idSize[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 95,
                top: 430,
                width: 200,
                height: 104,
                child: Part(
                  'id-body',
                  child: SvgPaint(shapes: [
                    SvgShape.path('M0 0H200C200 58 156 100 100 100S0 58 0 0z', fill: c.accent),
                    SvgShape.path('M14 22C24 62 58 84 100 86', stroke: _rgba(255, 255, 255, .14), width: 6),
                  ], viewBox: const Rect.fromLTWH(0, 0, 200, 104), width: 200, height: 104),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 95,
          top: 330,
          width: 200,
          height: 200,
          child: Part(
            'id-ring',
            child: Container(
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 7)),
              alignment: Alignment.center,
              child: Part('id-letter', child: Line(_letter(c), SplashFonts.display(size: 104, color: c.ink, height: 1, ls: -.03))),
            ),
          ),
        ),
        _col(c, 'id', 522, 50),
      ]);
    },
    intro: (c) {
      const from = [(-150.0, -330.0), (130.0, -380.0), (170.0, -300.0), (-120.0, -360.0), (60.0, -420.0)];
      final drops = [
        for (var i = 0; i < 5; i++) ...() {
          final d = 30 + i * 52;
          final (dx, dy) = from[i];
          return [
            Tk('id-x$i', [Kf(t: Tf(x: dx)), const Kf(t: Tf())], dur: 380, ease: Ease.cb(.2, .6, .4, 1), delay: d),
            Tk('id-y$i', [
              Kf(o: 0, t: Tf(y: dy), off: 0, ease: Ease.linear),
              Kf(o: 1, off: .25, ease: Ease.fall, t: Tf(y: dy * .56)),
              const Kf(o: 1, t: Tf(), off: 1),
            ], dur: 380, ease: Ease.linear, delay: d),
            Tk('id-r$i', [Kf(t: Tf(rot: dx > 0 ? 70 : -70)), const Kf(t: Tf())], dur: 380, ease: Ease.out, delay: d),
          ];
        }(),
      ];
      // The bowl (with what fell in) sinks away; its rim lifts and opens into the ring.
      return [
        Tk('id-body', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        Tk('id-inner', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
        ...drops,
        Tk('id-grp', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: 46))], dur: 260, ease: Ease.exit, delay: 600),
        Tk('id-ring', [
          const Kf(o: 0, t: Tf(sy: .16), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(sy: .16), off: .4, ease: Ease.out),
          Kf(o: 1, t: const Tf(sy: .16), off: .62, ease: Ease.cb(.3, 1.25, .5, 1)),
          const Kf(o: 1, t: Tf(y: -40), off: 1),
        ], dur: 920, ease: Ease.linear),
        Tk('id-letter', const [Kf(o: 0, t: Tf(y: 6, s: .88)), Kf(o: 1, t: Tf(y: -4))], dur: 280, ease: Ease.cb(.3, 1.25, .5, 1), delay: 680),
        _rise('id-tag', 740, 240, 6),
        _word('id-word', 680, 300),
      ];
    },
  ),

  // 2 — Toss
  SplashDef(
    id: 'food-toss',
    cat: 'food',
    sub: 'healthy',
    name: 'Toss',
    line: 'The salad bowl dips and tosses; five leaves jump out and come down arranged around the name.',
    uses: const ['brand', 'tagline', 'products[0]', 'colours', 'leaves'],
    args: const {
      'brand': 'Leafline',
      'tagline': 'Salads, tossed to order',
      'bg': '#1d3a26',
      'ink': '#f1f5e6',
      'accent': '#a8d26b',
      'muted': '#a9bca3',
      'leaves': ['#a8d26b', '#6fb24a', '#d6ee9c', '#87c159', '#b9df7a'],
      'products': ['food/salad', 'food/poke_bowl', 'food/avocado_toast', 'food/smoothie', 'food/noodles', 'food/curry', 'food/salad'],
    },
    build: (c) {
      final l = _colors(c, 'leaves');
      Widget leaf(Color col, double s) => SvgPaint(shapes: [
            SvgShape.path('M3 20C10 7 28 5 38 20 28 35 10 33 3 20z', fill: col),
            SvgShape.path('M7 20H31', stroke: c.bg.withValues(alpha: .45), width: 1.8),
          ], viewBox: const Rect.fromLTWH(0, 0, 40, 40), width: s, height: s);
      return StageBox(children: [
        Positioned(left: 77, top: 206, child: Part('tz-bowl', child: c.plate(0, 236, crop: _salad, shadow: cssShadow(0, 22, 40, _rgba(0, 0, 0, .32))))),
        for (var i = 0; i < 5; i++)
          Positioned(
            left: _tzSpots[i].$1 - _tzSpots[i].$4 / 2,
            top: _tzSpots[i].$2 - _tzSpots[i].$4 / 2,
            width: _tzSpots[i].$4,
            height: _tzSpots[i].$4,
            child: Part('tz-x$i', child: Part('tz-y$i', child: Transform.rotate(angle: _tzSpots[i].$3 * math.pi / 180, child: leaf(l[i % l.length], _tzSpots[i].$4)))),
          ),
        _col(c, 'tz', 526, 58, gap: 12),
      ]);
    },
    intro: (c) {
      const bowl = (195.0, 324.0);
      final leaves = [
        for (var i = 0; i < 5; i++) ...() {
          final (fx, fy, _, _) = _tzSpots[i];
          final dx = bowl.$1 - fx, dy = bowl.$2 - fy, peak = 118 - fy + (i % 2) * 30, d = 290 + i * 30;
          final odd = i.isOdd;
          return [
            Tk('tz-x$i', [Kf(t: Tf(x: dx)), const Kf(t: Tf())], dur: 540, ease: Ease.cb(.3, .1, .5, 1), delay: d),
            Tk('tz-y$i', [
              Kf(o: 0, t: Tf(y: dy, rot: odd ? 60 : -60, s: .6), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(y: dy - 40, rot: odd ? 20 : -20, s: .9), off: .14, ease: Ease.out),
              Kf(o: 1, t: Tf(y: peak, rot: odd ? -40 : 40, s: 1), off: .48, ease: Ease.fall),
              const Kf(o: 1, t: Tf(y: 4), off: .9, ease: Ease.out),
              const Kf(o: 1, t: Tf(), off: 1),
            ], dur: 540, ease: Ease.linear, delay: d),
          ];
        }(),
      ];
      return [
        Tk('tz-bowl', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy),
        // The toss: a quick dip, then a flick up that launches the leaves.
        Tk('tz-bowl', const [
          Kf(t: Tf(), off: 0, ease: Ease.out),
          Kf(t: Tf(y: 10, rot: -3), off: .35, ease: Ease.out),
          Kf(t: Tf(y: -8, rot: 2), off: .62, ease: Ease.out),
          Kf(t: Tf(), off: 1),
        ], dur: 360, ease: Ease.linear, delay: 160, add: true),
        ...leaves,
        _rise('tz-tag', 700, 260, 6),
        _word('tz-word', 640, 320),
      ];
    },
  ),

  // 3 — Chopsticks pinch
  SplashDef(
    id: 'food-chopsticks',
    cat: 'food',
    sub: 'healthy',
    name: 'Chopsticks pinch',
    line: 'Chopsticks reach in, close on the dumplings and lift them; the logo was waiting underneath.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours'],
    args: const {
      'brand': 'Lotus Table',
      'tagline': 'Steamed fresh, every order',
      'mark': 'bowl',
      'bg': '#f3ede3',
      'ink': '#2c2a24',
      'accent': '#b5523b',
      'muted': '#7c7468',
      'products': ['food/dumplings', 'food/noodles', 'food/salad', 'food/poke_bowl', 'food/curry', 'food/ramen', 'food/sushi'],
    },
    build: (c) {
      final sticks = [_stick(1), _stick(-1)];
      final tipC = cmix(c.accent, .7, _white);
      return StageBox(children: [
        Positioned(left: 0, right: 0, top: 392, child: Column(mainAxisSize: MainAxisSize.min, children: [Part('cp-mark', child: c.mark(size: 104))])),
        _col(c, 'cp', 534, 48),
        Positioned.fill(
          child: Part(
            'cp-lift',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 93, top: 338, child: Part('cp-dish', child: c.plate(0, 204, crop: _dumplings, shadow: cssShadow(0, 18, 34, _rgba(60, 40, 20, .22))))),
              Positioned.fill(
                child: Part(
                  'cp-sticks',
                  child: Stack(clipBehavior: Clip.none, children: [
                    for (var i = 0; i < 2; i++)
                      Positioned(
                        left: toFixed(sticks[i].fx),
                        top: toFixed(sticks[i].fy - 4),
                        width: toFixed(sticks[i].len),
                        height: 8,
                        child: Part(
                          'cp-s$i',
                          origin: Alignment.centerLeft,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(2), bottomRight: Radius.circular(2), bottomLeft: Radius.circular(4)),
                              gradient: LinearGradient(colors: [c.accent, c.accent, tipC, tipC], stops: const [0, .62, .62, 1]),
                              boxShadow: [cssShadow(0, 6.0 + i * 2, 10, _rgba(0, 0, 0, .14))],
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) {
      final sticks = [_stick(1), _stick(-1)];
      return [
        Tk('cp-dish', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy),
        Tk('cp-sticks', const [Kf(o: 0, t: Tf(x: 110, y: -130)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.drawer, delay: 110),
        for (var i = 0; i < 2; i++)
          Tk('cp-s$i', [
            Kf(t: Tf(rot: sticks[i].a0), off: 0, ease: Ease.linear),
            Kf(t: Tf(rot: sticks[i].a0), off: .62, ease: Ease.out),
            Kf(t: Tf(rot: sticks[i].a1), off: 1),
          ], dur: 520, ease: Ease.linear),
        // The pinch holds for a beat, then the lift.
        Tk('cp-lift', const [
          Kf(t: Tf(), off: 0, ease: Ease.out),
          Kf(t: Tf(y: 4), off: .14, ease: Ease.drawer),
          Kf(t: Tf(y: -186, rot: -2), off: 1),
        ], dur: 400, ease: Ease.linear, delay: 520),
        Tk('cp-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 600),
        _rise('cp-tag', 720, 260, 6),
        _word('cp-word', 660, 320),
      ];
    },
  ),

  // 4 — Noodle lift
  SplashDef(
    id: 'food-noodle-lift',
    cat: 'food',
    sub: 'healthy',
    name: 'Noodle lift',
    line: 'Three noodle strands rise out of the bowl and curl into a nest around the brand initial.',
    uses: const ['brand', 'tagline', 'products[0]', 'colours'],
    args: const {
      'brand': 'Nudo',
      'tagline': 'Fresh noodles, light broths',
      'mark': 'bowl',
      'bg': '#1a1511',
      'ink': '#f7ecd8',
      'accent': '#e9be6e',
      'muted': '#b9a88e',
      'products': ['food/noodles', 'food/ramen', 'food/salad', 'food/poke_bowl', 'food/curry', 'food/dumplings', 'food/noodles'],
    },
    build: (c) {
      final strands = _nlStrands();
      const widths = [5.0, 6.0, 4.5], ops = [.85, 1.0, .7];
      return StageBox(children: [
        Positioned(left: 95, top: 468, child: Part('nl-bowl', child: c.plate(0, 200, crop: _noodles, shadow: cssShadow(0, 20, 40, _rgba(0, 0, 0, .45))))),
        for (var i = 0; i < 3; i++)
          Positioned.fill(
            child: Part.builder('nl-s$i',
                builder: (_, v) => SvgPaint(
                      shapes: [SvgShape.path(strands[i], stroke: c.accent, width: widths[i], opacity: ops[i])],
                      viewBox: const Rect.fromLTWH(0, 0, 390, 844),
                      width: 390,
                      height: 844,
                      draw: v.draw,
                    )),
          ),
        Positioned(left: 0, right: 0, top: 250 - 46, child: Part('nl-letter', child: Line(_letter(c), SplashFonts.display(size: 84, color: c.ink, height: 1, ls: -.03)))),
        _col(c, 'nl', 700, 46),
      ]);
    },
    intro: (c) => [
      Tk('nl-bowl', const [Kf(o: 0, t: Tf(y: 16, s: .94)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      for (var i = 0; i < 3; i++) Tk.draw('nl-s$i', dur: 600, ease: Ease.cb(.45, .05, .3, 1), delay: 150 + i * 45),
      Tk('nl-letter', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.cb(.3, 1.25, .5, 1), delay: 600),
      _rise('nl-tag', 720, 260, 6),
      _word('nl-word', 660, 320),
    ],
  ),

  // 5 — Blob morph
  SplashDef(
    id: 'food-blob-morph',
    cat: 'food',
    sub: 'healthy',
    name: 'Blob morph',
    line: 'A small organic blob wobbles and swells into a soft squircle plate; the name pops onto it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Goodmatter', 'tagline': 'Smoothies & bowls, no fuss', 'bg': '#f6efe2', 'ink': '#24402f', 'accent': '#3e8a5c', 'muted': '#6b7c6c'},
    build: (c) {
      const cx = 195.0, cy = 100.0;
      final shapes = [
        _blob(cx, cy, 34, 32, wob: const [.12, -.06, .1, -.1, .04, .14, -.08, .06, -.12, .1, -.04, .08]),
        _blob(cx, cy, 52, 48, wob: const [-.1, .12, -.04, .1, -.12, .06, .12, -.08, .04, -.1, .12, -.06], rot: .3),
        _blob(cx, cy, 86, 64, wob: const [.08, -.1, .12, -.04, .1, -.12, .06, .1, -.08, .12, -.06, .04], rot: .1, sq: 2.6),
        _blob(cx, cy, 158, 80, wob: const [-.02, .03, -.03, .02, -.03, .02, .03, -.02, .02, -.03, .02, -.02], sq: 4),
        _blob(cx, cy, 146, 86, wob: const [.01, -.01, .01, -.01, .01, -.01, .01, -.01, .01, -.01, .01, -.01], sq: 4),
        _blob(cx, cy, 150, 82, sq: 4),
      ];
      return StageBox(children: [
        Positioned(
          left: 0,
          top: 322,
          width: 390,
          height: 200,
          child: Part(
            'bm-plate',
            child: Builder(builder: (context) {
              // The clip-path morph: one track per keyframe segment
              // (bm-s0…4, each 0 → 1 on that segment's easing); the latest
              // one that has started picks the two shapes and the mix.
              var k = 0;
              var t = 0.0;
              for (var s = 4; s >= 0; s--) {
                final v = Part.valuesOf(context, 'bm-s$s').v ?? 0;
                if (v != 0 || s == 0) {
                  k = s;
                  t = v;
                  break;
                }
              }
              final a = shapes[k], b = shapes[k + 1];
              final n = [for (var i = 0; i < a.length; i++) a[i] + (b[i] - a[i]) * t];
              return ShapeClip(ClipSvg(_numPath(n)), child: ColoredBox(color: c.accent));
            }),
          ),
        ),
        Positioned(left: 0, right: 0, top: 322, height: 200, child: Center(child: Part('bm-word', child: Line(c.a.brand, SplashFonts.word(c.bg, size: 46))))),
        Positioned(left: 0, right: 0, top: 552, child: Part('bm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16)))),
      ]);
    },
    intro: (c) {
      // clipPath keyframes at offsets 0 .2 .42 .7 .86 1 over 900 ms (linear),
      // each segment on its own easing.
      const offs = [0, .2, .42, .7, .86, 1];
      final eases = [Ease.out, Ease.inOut, Ease.cb(.3, .7, .3, 1.15), Ease.inOut, Ease.out];
      return [
        for (var s = 0; s < 5; s++)
          Tk('bm-s$s', const [Kf(v: 0), Kf(v: 1)], dur: ((offs[s + 1] - offs[s]) * 900).round(), ease: eases[s], delay: (offs[s] * 900).round()),
        Tk('bm-plate', const [
          Kf(o: 0, t: Tf(rot: -8), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(rot: 6), off: .2, ease: Ease.inOut),
          Kf(o: 1, t: Tf(rot: -3), off: .5, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 760, ease: Ease.linear),
        Tk('bm-word', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 560),
        _rise('bm-tag', 680, 280, 6),
      ];
    },
  ),

  // ===================== BAKERY ==========================================

  // 6 — Proof rise
  SplashDef(
    id: 'food-proof-rise',
    cat: 'food',
    sub: 'bakery',
    name: 'Proof rise',
    line: 'A pale dough ball proofs in two breaths, puffs into a golden bun and the brand initial is stamped on its crust.',
    uses: const ['brand', 'tagline', 'colours', 'dough', 'crust'],
    args: const {'brand': 'Proof', 'tagline': 'Bread, risen overnight', 'bg': '#33211a', 'ink': '#f8ead6', 'accent': '#e0a15a', 'muted': '#c4ab90', 'dough': '#f0dcbc', 'crust': '#cf873f'},
    build: (c) {
      final dough = c.a.color('dough') ?? c.accent;
      // border-radius: 50% 50% 44% 44% / 66% 66% 34% 34% of 230 × 156.
      const br = BorderRadius.only(
        topLeft: Radius.elliptical(115, 102.96),
        topRight: Radius.elliptical(115, 102.96),
        bottomRight: Radius.elliptical(101.2, 53.04),
        bottomLeft: Radius.elliptical(101.2, 53.04),
      );
      return StageBox(children: [
        Positioned(left: 85, top: 452, width: 220, height: 26, child: Part('pr-shadow', child: RadialGlow(colors: [_rgba(0, 0, 0, .45), _rgba(0, 0, 0, 0)]))),
        Positioned(
          left: 80,
          top: 312,
          width: 230,
          height: 156,
          child: Part.builder(
            'pr-bun',
            origin: Alignment.bottomCenter,
            builder: (_, v) => ClipRRect(
              borderRadius: br,
              child: Stack(fit: StackFit.expand, children: [
                ColoredBox(color: v.color ?? dough),
                // radial-gradient(60% 50% at 40% 26%, rgba(255,255,255,.42), transparent 70%),
                // linear-gradient(to bottom, transparent 58%, rgba(70,30,10,.28))
                CssBackground([
                  CssRadialLayer([_rgba(255, 255, 255, .42), _rgba(255, 255, 255, 0)], const [0, .7], at: const Offset(.4, .26), size: const Size(.6, .5)),
                  CssLinearLayer(180, [_rgba(70, 30, 10, 0), _rgba(70, 30, 10, 0), _rgba(70, 30, 10, .28)], const [0, .58, 1]),
                ]),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 34,
                  child: Part('pr-letter', child: Line(_letter(c), SplashFonts.display(size: 76, color: const Color(0xFF6D3612), height: 1))),
                ),
              ]),
            ),
          ),
        ),
        _col(c, 'pr', 512, 52),
      ]);
    },
    intro: (c) {
      final dough = c.a.color('dough') ?? c.accent, crust = c.a.color('crust') ?? c.accent;
      Kf k(double o, double sx, double sy, [double op = 1, Curve ease = Ease.inOut]) => Kf(off: o, o: op, t: Tf(sx: sx, sy: sy), ease: ease);
      return [
        Tk('pr-bun', [k(0, .44, .62, 0), k(.12, .48, .66), k(.36, .62, .78), k(.46, .6, .75), k(.74, .92, .96), k(.87, 1.03, .97, 1, Ease.out), const Kf(off: 1, o: 1, t: Tf())],
            dur: 820, ease: Ease.linear),
        Tk('pr-bun', [Kf(color: dough), Kf(color: crust)], dur: 520, ease: Ease.inOut, delay: 300),
        Tk('pr-shadow', const [Kf(o: 0, t: Tf(sx: .45)), Kf(o: 1, t: Tf(sx: 1))], dur: 820, ease: Ease.out),
        Tk('pr-letter', const [Kf(o: 0, t: Tf(s: 1.12)), Kf(o: .62, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 680),
        _rise('pr-tag', 740, 240, 6),
        _word('pr-word', 660, 320),
      ];
    },
  ),

  // 7 — Icing pipe (the wordmark is the hero)
  SplashDef(
    id: 'food-icing-pipe',
    cat: 'food',
    sub: 'bakery',
    name: 'Icing pipe',
    line: 'A piping bag glides across and pipes the name in slanted icing; the icing settles into the brand font.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Frosted', 'tagline': 'Cakes, iced by hand', 'bg': '#fbe4e6', 'ink': '#5b2333', 'accent': '#e0658a', 'muted': '#9a6a74'},
    build: (c) {
      const bagW = Color(0xFFFFFAF7);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeJoin = StrokeJoin.miter
        ..color = c.accent;
      return StageBox(children: [
        Positioned(left: 0, right: 0, top: 470, child: Part('ip-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16)))),
        Positioned(
          left: 0,
          right: 0,
          top: 350,
          height: 96,
          child: Center(
            child: Stack(clipBehavior: Clip.none, children: [
              Part('ip-piped', child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Line(c.a.brand, SplashFonts.display(size: 74, height: 96 / 74, ls: -.01, italic: true).copyWith(foreground: stroke)))),
              Positioned.fill(child: Part('ip-solid', child: Center(child: Line(c.a.brand, SplashFonts.display(size: 74, color: c.ink, height: 96 / 74, ls: -.02))))),
              // The bag's anchor: the piped word's box (its top-left is the
              // origin; the intro moves it in px plus a share of the box
              // width, which is what the HTML measured).
              Positioned.fill(
                child: Part(
                  'ip-bag',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: -40,
                      top: -126,
                      width: 80,
                      height: 130,
                      child: Transform(
                        origin: const Offset(40, 126),
                        transform: Matrix4.rotationZ(22 * math.pi / 180),
                        child: SvgPaint(shapes: [
                          const SvgShape.path('M40 126 33 112h14z', fill: Color(0xFFC9C1BD)),
                          const SvgShape.path('M34 113 8 34C6 26 14 22 40 22S74 26 72 34L46 113z', fill: bagW),
                          SvgShape.path('M33 110 19 68C30 72 50 72 61 68L47 110z', fill: c.accent, opacity: .9),
                          SvgShape.path('M14 30C26 36 54 36 66 30', stroke: c.accent, width: 5),
                          const SvgShape.path('M32 22C30 12 36 4 40 2 44 4 50 12 48 22', fill: bagW),
                          SvgShape.path('M24 44 32 92', stroke: _rgba(255, 255, 255, .9), width: 3),
                        ], viewBox: const Rect.fromLTWH(0, 0, 80, 130), width: 80, height: 130),
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) {
      // The HTML measures the piped word: x0 = its left + 10, x1 = its right
      // − 10, yMid = its top + 58. Here the bag is anchored at the word box's
      // top-left, so x − left = 10 + (W − 20)·p = (10 − 20p) px + p·W (Tf.xp
      // is a share of the box width W) and y − top = 58 + the wave.
      double ease(double t) => (t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2) * .9 + t * .1;
      const n = 28, dur = 560, delay = 90, out = 220, total = delay + dur + out;
      double at(double ms) => toFixed(ms / total, 4);
      final bag = <Kf>[const Kf(t: Tf(x: -30, y: 58 - 80), o: 0, off: 0, ease: Ease.out)];
      final pipe = <Kf>[const Kf(clip: ClipInset(Len(-10), Len.pct(1), Len(-10), Len(0)), o: 0, blur: 0, off: 0, ease: Ease.linear)];
      var endX = 0.0, endP = 0.0, endY = 0.0;
      for (var i = 0; i <= n; i++) {
        final t = i / n, p = ease(t), y = 58 - 22 * math.sin(p * math.pi * 7) * (1 - p * .3) - 10;
        endX = 10 - 20 * p;
        endP = p;
        endY = y;
        bag.add(Kf(t: Tf(x: endX, xp: p, y: y), o: 1, off: at(delay + t * dur), ease: i == n ? Ease.exit : Ease.linear));
        pipe.add(Kf(
          clip: ClipInset(const Len(-10), Len.pct(toFixed(100 - p * 100, 2) / 100), const Len(-10), const Len(0)),
          o: 1,
          blur: 0,
          off: toFixed((delay + t * dur) / 980, 4),
          ease: i == n ? Ease.out : Ease.linear,
        ));
      }
      bag.add(Kf(t: Tf(x: endX + 60, xp: endP, y: endY - 90), o: 0, off: 1));
      pipe.add(const Kf(clip: ClipInset(Len(-10), Len.pct(0), Len(-10), Len(0)), o: 1, blur: 0, off: .694, ease: Ease.out));
      pipe.add(const Kf(clip: ClipInset(Len(-10), Len.pct(0), Len(-10), Len(0)), o: 0, blur: 3, off: 1));
      return [
        Tk('ip-bag', bag, dur: total, ease: Ease.linear),
        Tk('ip-piped', pipe, dur: 980, ease: Ease.linear),
        Tk('ip-solid', const [Kf(o: 0, t: Tf(y: 4, skewX: -8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 660),
        _rise('ip-tag', 740, 240, 6),
      ];
    },
  ),

  // 8 — Pancake flip
  SplashDef(
    id: 'food-pancake-flip',
    cat: 'food',
    sub: 'bakery',
    name: 'Pancake flip',
    line: 'A pancake flips up off the plate, lands with a small squash, and syrup runs round its rim and drips off the edge, clear of the initial.',
    uses: const ['brand', 'tagline', 'colours', 'syrup'],
    args: const {'brand': 'Flipjack', 'tagline': 'Breakfast, all day', 'bg': '#1f2a44', 'ink': '#fff3e0', 'accent': '#e8a64c', 'muted': '#a9b0c4', 'syrup': '#9a4413'},
    build: (c) {
      final syrup = c.a.color('syrup') ?? c.accent;
      const vb = Rect.fromLTWH(0, 0, 220, 220);
      Widget path(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(shapes: [s], viewBox: vb, draw: v.draw)));
      // radial-gradient(circle at 46% 42%, …) is farthest-corner: from
      // (101.2, 92.4) to (220, 220) = 174.34 px, as a share of the 220 box.
      final cake = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-.08, -.16),
            radius: 174.34 / 220,
            colors: [cmix(c.accent, .55, const Color(0xFFFFF3CF)), cmix(c.accent, .55, const Color(0xFFFFF3CF)), c.accent, cmix(c.accent, .7, const Color(0xFF5A2A0A))],
            stops: const [0, .28, .62, .92],
          ),
          boxShadow: [BoxShadow(offset: const Offset(0, 6), color: cmix(c.accent, .55, const Color(0xFF3A1A06)))],
        ),
        child: Center(
          child: Transform.translate(
            offset: const Offset(0, -4),
            child: Line(_letter(c), SplashFonts.display(size: 100, color: const Color(0xFF7A3C12).withValues(alpha: .55), height: 1)),
          ),
        ),
      );
      return StageBox(children: [
        Positioned(
          left: 55,
          top: 240,
          width: 280,
          height: 280,
          child: Part(
            'pf-plate',
            child: Container(
              // background ink 92 % + inset 0 0 0 16px ink 84 %: an outer ring.
              decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.ink, .84, c.bg), boxShadow: [cssShadow(0, 24, 40, _rgba(0, 0, 0, .35))]),
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.ink, .92, c.bg))),
            ),
          ),
        ),
        Positioned(
          left: 85,
          top: 270,
          width: 220,
          height: 220,
          child: Part(
            'pf-jump',
            child: Part(
              'pf-sq',
              origin: const Alignment(0, .6),
              child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                Part('pf-cake', child: cake),
                path('pf-syrup', SvgShape.path('M32.9 82C47 43.3 87.6 21 127.7 29.9C167.9 38.9 195.3 76.2 191.7 117.1', stroke: syrup, width: 6)),
                path('pf-shine', SvgShape.path('M46.4 56.6C68.8 29.9 105.6 20.1 138.4 32', stroke: _rgba(255, 255, 255, .45), width: 1.6)),
                path('pf-drip', SvgShape.path('M191.7 117.1C192.6 130 193.2 142 193.4 156', stroke: syrup, width: 6)),
              ]),
            ),
          ),
        ),
        _col(c, 'pf', 568, 52),
      ]);
    },
    intro: (c) => [
      Tk('pf-plate', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out),
      Tk('pf-jump', const [
        Kf(o: 0, t: Tf(), off: 0, ease: Ease.linear),
        Kf(o: 1, t: Tf(y: -6), off: .08, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -150), off: .5, ease: Ease.fall),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 60),
      Tk('pf-cake', const [Kf(t: Tf(persp: 700)), Kf(t: Tf(persp: 700, rotX: 360))], dur: 460, ease: Ease.inOut, delay: 100),
      Tk('pf-sq', const [Kf(t: Tf(), off: 0, ease: Ease.out), Kf(t: Tf(sx: 1.05, sy: .9), off: .3, ease: Ease.out), Kf(t: Tf(), off: 1)], dur: 240, ease: Ease.linear, delay: 580),
      Tk.draw('pf-syrup', dur: 320, ease: Ease.inOut, delay: 600),
      Tk.draw('pf-shine', dur: 260, ease: Ease.inOut, delay: 680),
      Tk.draw('pf-drip', dur: 200, ease: Ease.cb(.5, 0, .6, 1), delay: 780),
      _rise('pf-tag', 740, 240, 6),
      _word('pf-word', 660, 320),
    ],
  ),

  // 9 — Sprinkle burst
  SplashDef(
    id: 'food-sprinkle-burst',
    cat: 'food',
    sub: 'bakery',
    name: 'Sprinkle burst',
    line: 'The donut pops onto a matching yellow; one ring of sprinkles scatters out from it and settles; the name follows.',
    uses: const ['brand', 'tagline', 'products[0]', 'colours', 'sprinkles'],
    args: const {
      'brand': 'Glaze',
      'tagline': 'Donuts, glazed at dawn',
      'bg': '#f4c24f',
      'ink': '#4a1d2c',
      'accent': '#ff5fa2',
      'muted': '#7a4a3a',
      'sprinkles': ['#ff5fa2', '#2f6fe0', '#ff8a1f', '#ffffff', '#e8364c'],
      'products': ['food/donut', 'food/croissant', 'food/cake', 'food/cupcake', 'food/cookies', 'food/pancakes', 'food/donut'],
    },
    build: (c) {
      final sp = _colors(c, 'sprinkles');
      return StageBox(children: [
        for (var i = 0; i < 16; i++)
          Positioned(
            left: 195 - 3.5,
            top: 372 - 9.5,
            width: 7,
            height: 19,
            child: Part('sb-s$i', child: DecoratedBox(decoration: BoxDecoration(color: sp[i % sp.length], borderRadius: BorderRadius.circular(3.5)))),
          ),
        Positioned(
          left: 66,
          top: 243,
          child: Part(
            'sb-donut',
            child: ShaderMask(
              // mask: radial-gradient(closest-side, #000 90%, transparent)
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const RadialGradient(colors: [_black, _black, Color(0x00000000)], stops: [0, .9, 1]).createShader(r),
              child: c.plate(0, 258, crop: _donut),
            ),
          ),
        ),
        _col(c, 'sb', 572, 56),
      ]);
    },
    intro: (c) {
      final items = _sprinkles();
      return [
        Tk('sb-donut', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop),
        for (var i = 0; i < 16; i++)
          () {
            final (x, y, rot) = items[i];
            const k = .4;
            return Tk('sb-s$i', [
              Kf(o: 0, t: Tf(x: toFixed(x * k), y: toFixed(y * k), rot: rot - 120, s: .6), off: 0, ease: Ease.linear),
              Kf(o: 1, t: Tf(x: toFixed(x * .55), y: toFixed(y * .55), rot: rot - 90, s: 1), off: .1, ease: Ease.cb(.15, .8, .3, 1)),
              Kf(o: 1, t: Tf(x: toFixed(x), y: toFixed(y), rot: rot, s: 1), off: 1),
            ], dur: 560, ease: Ease.linear, delay: 220 + (i % 4) * 18);
          }(),
        _rise('sb-tag', 740, 240, 6),
        _word('sb-word', 640, 320),
      ];
    },
  ),

  // 10 — Sauce drizzle
  SplashDef(
    id: 'food-sauce-drizzle',
    cat: 'food',
    sub: 'bakery',
    name: 'Sauce drizzle',
    line: 'A cake photo settles in its card; one caramel line draws the logo across it in a single stroke; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours', 'sauce'],
    args: const {
      'brand': 'Ganache',
      'tagline': 'Cakes worth the wait',
      'mark': 'knot',
      'bg': '#efe6da',
      'ink': '#3a2219',
      'accent': '#c98a3c',
      'muted': '#86705f',
      'sauce': '#d79a45',
      'products': ['food/cake', 'food/croissant', 'food/cupcake', 'food/donut', 'food/cookies', 'food/pancakes', 'food/cake'],
    },
    build: (c) {
      final sauce = c.a.color('sauce') ?? c.accent;
      return StageBox(children: [
        Positioned(
          left: 40,
          top: 150,
          width: 310,
          height: 400,
          child: Part(
            'sd-card',
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: [cssShadow(0, 24, 50, _rgba(58, 34, 25, .22))]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                // object-fit: cover; object-position: 50% 34%.
                child: c.img(0, fit: BoxFit.cover, alignment: objectPosition(.5, .34), width: 310, height: 400),
              ),
            ),
          ),
        ),
        // The knot mark's loop alone (one stroke: its faint ring is not part
        // of the drizzle), stroke width 4.2.
        Positioned(
          left: 85,
          top: 204,
          width: 220,
          height: 220,
          child: Part('sd-mark',
              // filter: drop-shadow(0 3px 2px rgba(60,25,5,.35))
              child: DropShadow(
                  y: 3, blur: 2, color: _rgba(60, 25, 5, .35), child: Part.builder('sd-path', builder: (_, v) => CustomPaint(painter: _Drizzle(sauce, v.draw))))),
        ),
        _col(c, 'sd', 590, 54),
      ]);
    },
    intro: (c) => [
      Tk('sd-card', const [Kf(o: 0, t: Tf(y: 24, s: .97)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.drawer),
      Tk.draw('sd-path', dur: 560, ease: Ease.cb(.4, .1, .3, 1), delay: 240),
      Tk('sd-mark', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.linear, delay: 240),
      _rise('sd-tag', 740, 240, 6),
      _word('sd-word', 660, 320),
    ],
  ),
];

/// `x.toFixed(2)`.
