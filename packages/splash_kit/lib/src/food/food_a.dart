// Food splashes A — delivery: maps, riders, routes, the promise
// (variants/food-a.js).
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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

// ---- Local helpers -----------------------------------------------------------

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// A colour at alpha 0 (a gradient toward "transparent" keeps its hue, like
/// CSS's premultiplied interpolation).
Color _clear(Color c) => c.withValues(alpha: 0);

/// `rise(c, el, delay, dur = 320, y = 10)` of this file.
Tk _rise(String part, int delay, [int dur = 320, double y = 10]) => Moves.fadeUp(part, delay, dur, y);

/// `fadeIn(c, el, delay, dur = 220)` of this file.
Tk _fadeIn(String part, int delay, [int dur = 220]) => Moves.fadeIn(part, delay, dur);

/// Reads a part's animated values without applying them.
Widget _raw(String name, Widget Function(PartValues v) b) => Builder(builder: (ctx) => b(Part.valuesOf(ctx, name)));

/// The app's mark with each stroke drawn by its own part (`<name>0`, `<name>1`, …).
Widget _drawnMark(SplashCtx c, String name, {required double size, Color? color}) => Builder(builder: (ctx) {
      final each = [for (var i = 0; i < 4; i++) Part.valuesOf(ctx, '$name$i').draw];
      return c.mark(size: size, color: color, drawEach: each);
    });

/// `draw(c, q('.x path'))` on the first path then `slice(1)` on the rest: the
/// tracks for [_drawnMark].
List<Tk> _drawMarkTracks(String name, int d0, int t0, int d1, int t1) => [
      Moves.draw('${name}0', d0, t0),
      for (var i = 1; i < 4; i++) Moves.draw('$name$i', d1, t1),
    ];

/// `.sp-word` / `.sp-word.sans` and `.sp-tag` in this file.
Widget _word(SplashCtx c, double size, {bool sans = false}) => Line(c.a.brand, sans ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size));
Widget _tagLine(SplashCtx c, {double size = 16, Color? color, double ls = 0}) => Line(c.a.tagline, SplashFonts.tag(color ?? c.muted, size: size, ls: ls));

/// `.sp-col` (word + tag) with [gap].
Widget _wordTag(SplashCtx c, String w, String t, double size, {bool sans = false, double gap = 10, Color? tagColor}) => Column(mainAxisSize: MainAxisSize.min, children: [
      Part(w, child: _word(c, size, sans: sans)),
      SizedBox(height: gap),
      Part(t, child: _tagLine(c, color: tagColor)),
    ]);

/// CSS `mask: radial-gradient(circle at x y, #000 s0, transparent s1)` (the
/// circle reaches the farthest corner).
Widget _circleMask({required Offset at, required double s0, required double s1, required Widget child}) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) {
        final cx = r.width * at.dx, cy = r.height * at.dy;
        final fx = math.max(cx, r.width - cx), fy = math.max(cy, r.height - cy);
        final radius = math.sqrt(fx * fx + fy * fy);
        return RadialGradient(
          center: Alignment(at.dx * 2 - 1, at.dy * 2 - 1),
          radius: radius / r.shortestSide,
          colors: const [_black, Color(0x00000000)],
          stops: [s0, s1],
        ).createShader(Offset.zero & r.size);
      },
      child: child,
    );

/// An oval ring (`border-radius: 50%; border: w solid c`).
Widget _ring(double w, double h, double bw, Color c) => SizedBox(
      width: w,
      height: h,
      child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h / 2)), border: Border.all(color: c, width: bw))),
    );

/// Paints its child as a mask: the second child (photo) shows only where
/// the first (text) is opaque — CSS `background-clip: text`.
class _ClipToText extends MultiChildRenderObjectWidget {
  _ClipToText({required Widget text, required Widget photo}) : super(children: [text, photo]);
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderClipToText();
}

class _ClipParent extends ContainerBoxParentData<RenderBox> {}

class _RenderClipToText extends RenderBox with ContainerRenderObjectMixin<RenderBox, _ClipParent>, RenderBoxContainerDefaultsMixin<RenderBox, _ClipParent> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ClipParent) child.parentData = _ClipParent();
  }

  @override
  void performLayout() {
    final text = firstChild!, photo = childAfter(text)!;
    text.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(text.size);
    photo.layout(BoxConstraints.tight(size));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final text = firstChild!, photo = childAfter(text)!;
    final canvas = context.canvas;
    final r = offset & size;
    canvas.saveLayer(r, Paint());
    context.paintChild(text, offset);
    context.canvas.saveLayer(r, Paint()..blendMode = BlendMode.srcIn);
    context.paintChild(photo, offset);
    context.canvas.restore();
    context.canvas.restore();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => false;
}

// 1 — Pin drop: the street map.
const _road = <(String, double, double)>[
  ('M-20 392C100 370 280 402 410 374', 16, .26),
  ('M206 -20 184 880', 14, .26),
  ('M-20 560 410 470', 9, .2),
  ('M-20 250 410 300', 8, .16),
  ('M70 -20 104 880', 7, .16),
  ('M318 -20 300 880', 8, .18),
  ('M-20 700C120 680 220 720 410 690', 7, .14),
  ('M-20 470 120 520 184 600', 5, .14),
  ('M206 200 300 160M184 640 104 700M300 600 410 620', 5, .14),
];

// 2 — Rider dash: the scooter (250 × 170 box, drawn 1.2×).
SvgShape _fillInk(String d, Color ink) => SvgShape.path(d, fill: ink);

Widget _wheel(String part, double x, SplashCtx c) => Positioned(
      left: x - 27,
      top: 109,
      width: 54,
      height: 54,
      child: Part(
        part,
        child: SvgPaint(viewBox: Rect.fromLTWH(x - 27, 109, 54, 54), width: 54, height: 54, shapes: [
          SvgShape.circle(x, 136, 27, fill: c.ink),
          SvgShape.circle(x, 136, 13, fill: c.bg),
          SvgShape.path('M${x - 13} 136h26M$x 123v26', stroke: c.ink, width: 4, cap: StrokeCap.butt),
          SvgShape.circle(x, 136, 4, fill: c.ink),
        ]),
      ),
    );

/// `promise("25 min")` → (25, "min"); null when the text has no number.
(int, String)? _promise(String? s) {
  final m = RegExp(r'(\d+)').firstMatch(s ?? '');
  if (m == null) return null;
  return (int.parse(m.group(1)!), s!.substring(m.end).trim());
}

/// The route (food-route-draw): dots every 13 px along [path] (a round-capped
/// `stroke-dasharray: 0 13`, 6 wide) shown only under the mask — the same
/// path stroked 16 wide with round caps, drawn on to [draw].
class _RoutePainter extends CustomPainter {
  _RoutePainter(this.path, this.draw, this.color);
  final Path path;
  final double draw;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (draw <= 0) return;
    final bounds = const Rect.fromLTWH(-20, -20, 430, 884);
    canvas.saveLayer(bounds, Paint());
    final dot = Paint()..color = color;
    for (final m in path.computeMetrics()) {
      for (double s = 0; s <= m.length; s += 13) {
        final t = m.getTangentForOffset(s);
        if (t != null) canvas.drawCircle(t.position, 3, dot);
      }
    }
    canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.dstIn);
    canvas.drawPath(
        drawnPath(path, draw),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = _white);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RoutePainter o) => o.draw != draw || o.color != color;
}

/// The dot grid behind the route: `radial-gradient(circle, c 1.4px,
/// transparent 1.8px) 0 0/22px 22px`, masked by `radial-gradient(circle at
/// 50% 42%, #000 20%, transparent 70%)`.
class _DotGridPainter extends CustomPainter {
  _DotGridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * .5, cy = size.height * .42;
    final fx = math.max(cx, size.width - cx), fy = math.max(cy, size.height - cy);
    final r = math.sqrt(fx * fx + fy * fy);
    for (double y = 11; y < size.height + 11; y += 22) {
      for (double x = 11; x < size.width + 11; x += 22) {
        final d = (Offset(x, y) - Offset(cx, cy)).distance / r;
        final m = d <= .2 ? 1.0 : (d >= .7 ? 0.0 : 1 - (d - .2) / .5);
        if (m <= 0) continue;
        canvas.drawCircle(Offset(x, y), 1.6, Paint()..color = color.withValues(alpha: color.a * m));
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter o) => o.color != color;
}

/// The city blocks of food-map-zoom: an 82 px grid of 56 px blocks around
/// the target block at (195, 380); the same pseudo-random hash as the HTML.
/// Each block is split into lots (one of four plans), an open square is a
/// park with three trees.
List<SvgShape> _blocks(SplashCtx c) {
  const p = 82.0, b = 56.0, cx = 195.0, cy = 380.0, g = 3.0, l = (b - g) / 2;
  const plans = [
    [(0.0, 0.0, l, b), (l + g, 0.0, l, b)],
    [(0.0, 0.0, b, l), (0.0, l + g, b, l)],
    [(0.0, 0.0, b, l), (0.0, l + g, l, l), (l + g, l + g, l, l)],
    [(0.0, 0.0, l, l), (l + g, 0.0, l, l), (0.0, l + g, l, l), (l + g, l + g, l, l)],
  ];
  final out = <SvgShape>[];
  for (var j = -6; j <= 6; j++) {
    for (var i = -3; i <= 3; i++) {
      if (i == 0 && j == 0) continue;
      final h = (math.sin(i * 12.9898 + j * 78.233) * 43758.5453).abs() % 1;
      final x = cx + i * p - b / 2, y = cy + j * p - b / 2;
      if (h < .1) {
        out.add(SvgShape.rect(x, y, b, b, rx: 9, fill: c.ink.withValues(alpha: .025)));
        for (final (tx, ty) in const [(17.0, 18.0), (38.0, 24.0), (24.0, 39.0)]) {
          out.add(SvgShape.circle(x + tx, y + ty, 7, fill: c.ink.withValues(alpha: .07)));
        }
        continue;
      }
      final hot = h > .86 && (i.abs() > 1 || j.abs() > 2);
      final plan = plans[(h * 97).floor() % 4];
      for (var k = 0; k < plan.length; k++) {
        final (lx, ly, lw, lh) = plan[k];
        final fill = hot ? c.accent.withValues(alpha: .22) : c.ink.withValues(alpha: double.parse((0.035 + h * 0.035 + (k % 2) * 0.012).toStringAsFixed(3)));
        out.add(SvgShape.rect(x + lx, y + ly, lw, lh, rx: 5, fill: fill));
      }
    }
  }
  return out;
}

/// The streets' centre dashes of food-map-zoom: a 32 px run beside each
/// block, stopping short of the crossings (dash 6, gap 7).
String _roads() {
  const p = 82.0, cx = 195.0, cy = 380.0;
  String n(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  final d = StringBuffer();
  for (var i = -4; i <= 3; i++) {
    for (var j = -7; j <= 7; j++) {
      d.write('M${n(cx + (i + .5) * p)} ${n(cy + j * p - 16)}v32');
    }
  }
  for (var j = -7; j <= 6; j++) {
    for (var i = -4; i <= 4; i++) {
      d.write('M${n(cx + i * p - 16)} ${n(cy + (j + .5) * p)}h32');
    }
  }
  return d.toString();
}

final List<SplashDef> foodA = [
  // 1 — Pin drop (Swiggy-style).
  SplashDef(
    id: 'food-pin-drop',
    cat: 'food',
    sub: 'delivery',
    name: 'Pin drop',
    line: 'A location pin drops onto a soft street map and pulses; the delivery address slides up and the name settles.',
    uses: const ['brand', 'city', 'sale', 'mark', 'colours'],
    args: const {'brand': 'Dashly', 'tagline': 'Food you love, delivered', 'mark': 'pin', 'bg': '#d9361b', 'ink': '#ffffff', 'accent': '#ffd23f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 390, 844);
      final city = (c.a['city'] as String?) ?? '';
      final sale = c.a.sale;
      return StageBox(children: [
        Positioned.fill(
          child: Part(
            'pd-map',
            child: _circleMask(
              at: const Offset(.5, .44),
              s0: .3,
              s1: .72,
              child: Stack(clipBehavior: Clip.none, children: [
                SvgPaint(viewBox: vb, width: 390, height: 844, shapes: [
                  SvgShape.path('M250 520c40-30 110-20 150 10v140c-60 10-120-10-150-60z', fill: c.ink, opacity: .08),
                  SvgShape.path('M-20 140c60 20 120 10 170-20s110-40 260-10', stroke: c.ink, width: 34, opacity: .1, join: StrokeJoin.miter),
                  for (final (d, w, o) in _road) SvgShape.path(d, stroke: c.ink, width: w, opacity: o, join: StrokeJoin.miter),
                ]),
                Positioned(
                  left: -10,
                  width: 410,
                  top: 410,
                  height: 150,
                  child: RadialGlow(colors: [c.bg, c.bg, _clear(c.bg)], stops: const [0, .62, 1]),
                ),
              ]),
            ),
          ),
        ),
        for (var i = 0; i < 2; i++) Positioned(left: 155, top: 356, child: Part('pd-ring$i', child: _ring(80, 40, 2.5, c.ink))),
        const Positioned(
          left: 173,
          top: 368,
          width: 44,
          height: 16,
          child: Part('pd-shadow', child: DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .22), borderRadius: BorderRadius.all(Radius.elliptical(22, 8))))),
        ),
        Positioned(
          left: 153,
          top: 270,
          width: 84,
          height: 108,
          child: Part(
            'pd-pin',
            origin: Alignment.bottomCenter,
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 84, 108), width: 84, height: 108, shapes: [
              SvgShape.path('M42 106S6 66 6 40a36 36 0 0 1 72 0c0 26-36 66-36 66z', fill: c.ink),
              SvgShape.circle(42, 40, 14, fill: c.accent),
            ]),
          ),
        ),
        Positioned(left: 0, right: 0, top: 432, child: _wordTag(c, 'pd-word', 'pd-tag', 54, sans: true, tagColor: c.ink)),
        Positioned(
          left: 28,
          right: 28,
          top: 642,
          child: Part(
            'pd-card',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 18, 40, const Color.fromRGBO(0, 0, 0, .18))]),
              child: Row(children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.bg, .14, _white)),
                  child: c.mark(size: 24, color: c.bg, kind: 'pin'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(city,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: SplashFonts.sans(size: 16, weight: FontWeight.w600, height: 1.2, color: const Color(0xFF1F1410))),
                ),
                if (sale != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(999)),
                    child: Line(sale, SplashFonts.grotesk(size: 14, weight: FontWeight.w700, color: c.ink, height: SplashFonts.normalHeight(SplashFace.grotesk, 14))),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ]);
    },
    intro: (c) => [
      Tk('pd-map', const [Kf(o: 0, t: Tf(s: 1.08)), Kf(o: 1, t: Tf(s: 1))], dur: 700, ease: Ease.out),
      Tk('pd-pin', const [
        Kf(o: 0, t: Tf(y: -300), off: 0, ease: Ease.linear),
        Kf(o: 1, t: Tf(y: -220), off: .12, ease: Ease.fall),
        Kf(o: 1, t: Tf(s: 1), off: .62, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.08, sy: .9), off: .76, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 480, ease: Ease.linear, delay: 40),
      Tk('pd-shadow', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.fall, delay: 40),
      for (var i = 0; i < 2; i++)
        Tk('pd-ring$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: .7, t: Tf(s: .6), off: .08), Kf(o: 0, t: Tf(s: 2.6))], dur: 480, ease: Ease.out, delay: 340 + i * 150),
      Tk('pd-card', const [Kf(o: 0, t: Tf(y: 90)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.drawer, delay: 400),
      _rise('pd-tag', 660, 300, 6),
      Tk('pd-word', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 560),
    ],
  ),

  // 2 — Rider dash.
  SplashDef(
    id: 'food-rider-dash',
    cat: 'food',
    sub: 'delivery',
    name: 'Rider dash',
    line: 'A delivery scooter races in on spinning wheels, brakes with a small dip, and pulls away leaving the logo where it stopped.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ridely', 'tagline': 'Hot food, fast', 'mark': 'bowl', 'bg': '#ffcc1f', 'ink': '#1c1813', 'accent': '#ff3b2f', 'muted': '#6e5a17'},
    build: (c) {
      Widget bar(double w, double ml, double o) => Padding(
            padding: EdgeInsets.only(left: ml),
            child: Opacity(opacity: o, child: Container(width: w, height: 6, decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3)))),
          );
      final scooter = Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: -96,
          top: 52,
          width: 100,
          height: 50,
          child: Part(
            'rd-lines',
            origin: Alignment.centerRight,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(78, 22, .5), const SizedBox(height: 16), bar(100, 0, .35), const SizedBox(height: 16), bar(64, 36, .5)]),
          ),
        ),
        const Positioned(
          left: 34,
          top: 156,
          width: 200,
          height: 12,
          child: DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .14), borderRadius: BorderRadius.all(Radius.elliptical(100, 6)))),
        ),
        Positioned.fill(
          child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 250, 170), shapes: [
            _fillInk('M28 84h80v8H28z', c.ink),
            _fillInk('M30 128c0-30 22-40 52-40h44l-8 40z', c.ink),
            _fillInk('M58 86h52a6 6 0 0 1-6 8H62z', c.ink),
            _fillInk('M112 118h56l10 12H106z', c.ink),
            _fillInk('M160 124 178 56h12l-16 70z', c.ink),
            SvgShape.path('M176 52h26', stroke: c.ink, width: 7),
            SvgShape.path('M180 62 202 136', stroke: c.ink, width: 7),
            SvgShape.path('M176 112a30 30 0 0 1 52 10', stroke: c.ink, width: 7),
            const SvgShape.circle(190, 68, 6, fill: _white),
          ]),
        ),
        _wheel('rd-wheel0', 62, c),
        _wheel('rd-wheel1', 202, c),
        Positioned(
          left: 22,
          top: 14,
          width: 88,
          height: 70,
          child: Part(
            'rd-box',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ColoredBox(
                color: c.accent,
                child: Stack(children: [
                  const Positioned(left: 0, right: 0, top: 16, height: 6, child: ColoredBox(color: Color.fromRGBO(0, 0, 0, .12))),
                  Positioned(left: 0, right: 0, top: 24, child: Center(child: c.mark(size: 40, color: _white))),
                ]),
              ),
            ),
          ),
        ),
      ]);
      return Stack(fit: StackFit.expand, children: [
        StageBox(children: [
          Positioned(
            left: 45,
            top: 296,
            width: 300,
            height: 204,
            child: Part(
              'rd-go',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: 250,
                  height: 170,
                  child: Transform.scale(
                    scale: 1.2,
                    alignment: Alignment.topLeft,
                    // transform-origin 202px 163px of the 250 × 170 box.
                    child: Part('rd-tilt', origin: const Alignment(202 / 250 * 2 - 1, 163 / 170 * 2 - 1), child: scooter),
                  ),
                ),
              ]),
            ),
          ),
        ]),
        Center(
          child: Transform.translate(
            offset: const Offset(0, -6),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part(
                'rd-mark',
                child: Container(
                  width: 116,
                  height: 116,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(32)),
                  child: c.mark(size: 72, color: _white),
                ),
              ),
              const SizedBox(height: 20),
              _wordTag(c, 'rd-word', 'rd-tag', 52, sans: true, gap: 8),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) {
      // One timeline (0–900 ms): race in and brake (0–450), stop (–600), pull away (–900).
      // The box's centre minus the logo's layout centre (measured in the HTML:
      // box at (45 + 66·1.2, 296 + 49·1.2) = (124.2, 354.8); the logo's centre
      // ignoring transforms is (195, 372)).
      const dx = 124.2 - 195, dy = 354.8 - 372;
      final burst = Ease.cb(.25, .55, .3, 1);
      return [
        Tk('rd-go', [
          const Kf(o: 0, t: Tf(x: -520), off: 0, ease: Ease.linear),
          Kf(o: 1, t: const Tf(x: -470), off: .03, ease: burst),
          const Kf(t: Tf(x: 0), off: .5, ease: Ease.linear),
          const Kf(t: Tf(x: 0), off: .6, ease: Ease.fall),
          const Kf(t: Tf(x: 560), off: 1),
        ], dur: 860, ease: Ease.linear),
        for (var i = 0; i < 2; i++)
          Tk('rd-wheel$i', [
            Kf(t: const Tf(rot: 0), off: 0, ease: burst),
            const Kf(t: Tf(rot: 1260), off: .5, ease: Ease.linear),
            const Kf(t: Tf(rot: 1260), off: .6, ease: Ease.fall),
            const Kf(t: Tf(rot: 2620), off: 1),
          ], dur: 860, ease: Ease.linear),
        Tk('rd-lines', const [
          Kf(o: 0, t: Tf(sx: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: .2, ease: Ease.linear),
          Kf(o: 1, t: Tf(sx: 1), off: .55, ease: Ease.out),
          Kf(o: 0, t: Tf(sx: .2), off: 1),
        ], dur: 480, ease: Ease.linear),
        // Brake: the nose dips on the front wheel, then rocks back.
        Tk('rd-tilt', const [Kf(t: Tf(rot: 0), ease: Ease.out), Kf(t: Tf(rot: 4), off: .4, ease: Ease.inOut), Kf(t: Tf(rot: -1), off: .75, ease: Ease.out), Kf(t: Tf(rot: 0))],
            dur: 300, ease: Ease.linear, delay: 380),
        // The box lifts off the rack and becomes the logo; the scooter leaves without it.
        Tk('rd-box', const [Kf(o: 1), Kf(o: 0)], dur: 20, ease: Ease.linear, delay: 500),
        Tk('rd-mark', const [Kf(o: 0), Kf(o: 1)], dur: 20, ease: Ease.linear, delay: 500),
        Tk('rd-mark', const [Kf(t: Tf(x: dx, y: dy, sx: .91, sy: .72)), Kf(t: Tf())], spring: Spring.soft, delay: 500),
        _rise('rd-tag', 790, 210, 6),
        Tk('rd-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 760),
      ];
    },
  ),

  // 3 — Route draw.
  SplashDef(
    id: 'food-route-draw',
    cat: 'food',
    sub: 'delivery',
    name: 'Route draw',
    line: 'A dotted route draws from the restaurant to your door; the end point blooms into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours'],
    args: const {
      'brand': 'Homeward',
      'tagline': 'From their kitchen to yours',
      'mark': 'bowl',
      'bg': '#13233f',
      'ink': '#ffffff',
      'accent': '#ff8a3d',
      'muted': '#9fb0cc',
      'products': ['food/ramen', 'food/pizza', 'food/sushi', 'food/poke_bowl', 'food/pasta', 'food/tacos', 'food/curry'],
    },
    build: (c) {
      final route = parseSvgPath('M104 232C104 330 300 286 296 376S195 404 195 452');
      return StageBox(children: [
        Positioned.fill(child: Part('ro-grid', child: CustomPaint(painter: _DotGridPainter(cmix(c.ink, .16, transparent))))),
        Positioned.fill(
          child: Transform.translate(
            offset: const Offset(0, 34),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _raw('ro-mp', (v) => CustomPaint(painter: _RoutePainter(route, v.draw, c.ink)))),
              Positioned(
                left: 56,
                top: 136,
                child: Part(
                  'ro-from',
                  child: Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink, boxShadow: [cssShadow(0, 14, 30, const Color.fromRGBO(0, 0, 0, .3))]),
                    child: c.plate(0, 86),
                  ),
                ),
              ),
              Positioned(left: 131, top: 446, child: Part('ro-ring', child: _ring(128, 128, 2, c.accent))),
              Positioned(
                left: 131,
                top: 446,
                child: Part(
                  'ro-bloom',
                  child: Container(
                    width: 128,
                    height: 128,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [cssShadow(0, 16, 40, cmix(c.accent, .4, transparent))]),
                    child: _drawnMark(c, 'ro-mk', size: 70, color: _white),
                  ),
                ),
              ),
              Positioned(
                left: 185,
                top: 442,
                child: Part(
                  'ro-dot',
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [BoxShadow(spreadRadius: 5, color: cmix(c.accent, .3, transparent))]),
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, top: 604, child: _wordTag(c, 'ro-word', 'ro-tag', 50)),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) => [
      _fadeIn('ro-grid', 0, 500),
      Tk('ro-from', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 20),
      Moves.draw('ro-mp', 170, 480),
      Tk('ro-dot', const [Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out), Kf(o: 1, t: Tf(s: 1), off: .4, ease: Ease.out), Kf(o: 0, t: Tf(y: 64, s: 1.4), off: 1)],
          dur: 300, ease: Ease.linear, delay: 600),
      Tk('ro-ring', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: .8, t: Tf(s: .9), off: .1), Kf(o: 0, t: Tf(s: 1.7))], dur: 380, ease: Ease.out, delay: 620),
      Tk('ro-bloom', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 600),
      ..._drawMarkTracks('ro-mk', 670, 300, 700, 260),
      _rise('ro-tag', 700, 280, 6),
      Tk('ro-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 660),
    ],
  ),

  // 4 — ETA ring.
  SplashDef(
    id: 'food-eta-ring',
    cat: 'food',
    sub: 'delivery',
    name: 'ETA ring',
    line: 'The promised minutes count down fast while a minutes ring closes around the logo.',
    uses: const ['brand', 'tagline', 'sale', 'mark', 'colours'],
    args: const {'brand': 'Minutely', 'tagline': 'Delivered while it’s hot', 'mark': 'bowl', 'bg': '#0f1513', 'ink': '#f2f6f0', 'accent': '#3ee08f', 'muted': '#8fa49a', 'sale': '20 min'},
    build: (c) {
      final p = _promise(c.a.sale);
      const r = 128.0, cc = 150.0;
      const vb = Rect.fromLTWH(0, 0, 300, 300);
      final ticks = [
        for (var i = 0; i < 12; i++)
          () {
            final a = i * 30 * math.pi / 180;
            return 'M${toFixed(cc + math.sin(a) * 108)} ${toFixed(cc - math.cos(a) * 108)}L${toFixed(cc + math.sin(a) * 100)} ${toFixed(cc - math.cos(a) * 100)}';
          }(),
      ];
      Widget num;
      if (p != null) {
        final vals = [for (var i = 0; i < 8; i++) p.$1 + (7 - i) * 5];
        final numStyle = SplashFonts.grotesk(size: 92, weight: FontWeight.w700, height: 96 / 92, ls: -.04, color: c.ink);
        num = Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 300,
            height: 104,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (b) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), _black, _black, Color(0x00000000)],
                stops: [0, .22, .78, 1],
              ).createShader(Offset.zero & b.size),
              child: ClipRect(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: Part(
                      'et-roll',
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        for (final v in vals) SizedBox(width: 300, height: 96, child: Line('$v', numStyle)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Line(p.$2, SplashFonts.grotesk(size: 17, weight: FontWeight.w600, ls: .08, color: c.muted, height: SplashFonts.normalHeight(SplashFace.grotesk, 17)), upper: true),
        ]);
      } else {
        num = Part('et-roll', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 34, weight: FontWeight.w700, color: c.ink, height: SplashFonts.normalHeight(SplashFace.grotesk, 34))));
      }
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 300,
              height: 300,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: Part('et-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(cc, cc, r, stroke: c.ink, width: 10, opacity: .1)]))),
                Positioned.fill(
                  child: Part('et-ticks', child: SvgPaint(viewBox: vb, shapes: [for (final d in ticks) SvgShape.path(d, stroke: c.ink, width: 3, opacity: .35)])),
                ),
                Positioned.fill(
                  child: Transform.rotate(
                    angle: -math.pi / 2,
                    child: Part.builder('et-arc', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(cc, cc, r, stroke: c.accent, width: 10)])),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Part('et-mark', child: c.mark(size: 40, color: c.accent)),
                      const SizedBox(height: 2 + 4),
                      Part('et-num', child: num),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 30),
            _wordTag(c, 'et-word', 'et-tag', 46, sans: true),
          ]),
        ),
      );
    },
    intro: (c) {
      final p = _promise(c.a.sale);
      final roll = Ease.cb(.3, .1, .2, 1);
      return [
        _fadeIn('et-track', 0, 300),
        _fadeIn('et-ticks', 60, 360),
        Moves.draw('et-arc', 60, 780, roll),
        Tk('et-num', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 40),
        if (p != null) Tk('et-roll', const [Kf(t: Tf(y: 0), blur: 2), Kf(t: Tf(y: -7 * 96), blur: 0)], dur: 780, ease: roll, delay: 60),
        Tk('et-mark', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 260),
        _rise('et-tag', 700, 280, 6),
        Tk('et-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 620),
      ];
    },
  ),

  // 5 — Map zoom-through.
  SplashDef(
    id: 'food-map-zoom',
    cat: 'food',
    sub: 'delivery',
    name: 'Map zoom-through',
    line: 'A city map of streets, lots and small parks zooms down to one block; the logo sits on it and the name runs along the street.',
    uses: const ['brand', 'mark', 'colours'],
    args: const {'brand': 'Kerbside', 'tagline': 'The best food on your street', 'mark': 'pin', 'bg': '#efe7da', 'ink': '#1f2430', 'accent': '#ff5b3a', 'muted': '#6b6457'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 390, 844);
      const cx = 195.0, cy = 380.0, b = 56.0;
      final home0 = cmix(c.ink, .12, c.bg);
      return StageBox(children: [
        Positioned.fill(
          child: Part(
            'mz-map',
            // transform-origin 195px 380px.
            origin: const Alignment(0, cy / 844 * 2 - 1),
            child: Stack(clipBehavior: Clip.none, children: [
              SvgPaint(viewBox: vb, width: 390, height: 844, shapes: [
                SvgShape.path('M-120 120C40 200 60 420 -40 560', stroke: c.ink, width: 40, opacity: .08, cap: StrokeCap.butt, join: StrokeJoin.miter),
                SvgShape.path(_roads(), stroke: c.ink, width: 1.5, opacity: .14, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: const [6, 7]),
                ..._blocks(c),
              ]),
              _raw('mz-home', (v) => SvgPaint(viewBox: vb, width: 390, height: 844, shapes: [SvgShape.rect(cx - b / 2, cy - b / 2, b, b, rx: 9, fill: v.color ?? home0)])),
            ]),
          ),
        ),
        Positioned(
          left: cx - 50,
          top: cy - 52,
          width: 100,
          height: 100,
          child: Part('mz-mark', child: Center(child: c.mark(size: 92, color: _white))),
        ),
        Positioned(left: 0, right: 0, top: cy + 106, child: Part('mz-word', child: _word(c, 44, sans: true))),
      ]);
    },
    intro: (c) => [
      Tk('mz-map', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3), Kf(o: 1, off: 1)], dur: 760, ease: Ease.linear),
      Tk('mz-map', const [Kf(t: Tf(s: .86, rot: -8)), Kf(t: Tf(s: 2.4, rot: 0))], dur: 800, ease: Ease.cb(.6, 0, .2, 1), delay: 20),
      // From a color-mix() value: the browser interpolates in Oklab.
      Tk('mz-home', [Kf(color: cmix(c.ink, .12, c.bg)), Kf(color: c.accent)], dur: 260, ease: Ease.out, delay: 520, oklab: true),
      Tk('mz-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 600),
      Tk('mz-word', const [Kf(o: 0, t: Tf(x: -14)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 680),
    ],
  ),

  // 6 — Bag zip.
  SplashDef(
    id: 'food-bag-zip',
    cat: 'food',
    sub: 'delivery',
    name: 'Bag zip',
    line: 'An insulated delivery bag zips shut — the pull runs along the seam, one wisp of steam escapes, the brand mark draws on the front.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hotbox', 'tagline': 'Arrives as hot as it left', 'mark': 'bowl', 'bg': '#17191f', 'ink': '#ffffff', 'accent': '#ff6a1a', 'muted': '#a2a6b1'},
    build: (c) {
      const w = 250.0, hb = 236.0, seam = 64.0;
      final lid = cmix(c.accent, .82, _black);
      const pullC = Color(0xFFD9DBE1);
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part(
              'bz-bag',
              child: SizedBox(
                width: w,
                height: hb + 34,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, 40), width: w, height: 40, shapes: [
                      SvgShape.path('M78 40V22a14 14 0 0 1 14-14h76a14 14 0 0 1 14 14v18', stroke: lid, width: 10),
                    ]),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 34,
                    height: hb,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 26, 50, const Color.fromRGBO(0, 0, 0, .4))]),
                      child: Stack(children: [
                        const Positioned(left: 0, right: 0, bottom: 30, height: 14, child: ColoredBox(color: Color.fromRGBO(255, 255, 255, .18))),
                        Positioned(left: 0, right: 0, top: seam + 26, child: Center(child: _drawnMark(c, 'bz-mk', size: 78, color: _white))),
                      ]),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 34,
                    height: seam,
                    child: Part(
                      'bz-lid',
                      origin: Alignment.bottomLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: lid,
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24), bottomLeft: Radius.circular(6), bottomRight: Radius.circular(6)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 34 + seam - 7,
                    height: 14,
                    child: Part(
                      'bz-gapclip',
                      child: ShapeClip(ClipPoly.pct(const [(0, .5), (1, 0), (1, 1)]), child: const ColoredBox(color: Color(0xFF0B0B0E))),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 34 + seam - 5,
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, 10), width: w, height: 10, shapes: [
                      // stroke-dasharray 2 3 along M14 5H236 (5 wide, butt).
                      for (var x = 14.0; x < w - 14; x += 5) SvgShape.rect(x, 2.5, math.min(2, w - 14 - x), 5, fill: const Color.fromRGBO(0, 0, 0, .35)),
                    ]),
                  ),
                  Positioned(
                    left: 176,
                    top: 34 + seam - 96,
                    width: 40,
                    height: 90,
                    child: Part(
                      'bz-steam',
                      child: Part.builder(
                        'bz-steam-p',
                        builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 90), width: 40, height: 90, draw: v.draw, shapes: [
                          SvgShape.path('M20 88c-12-14 12-24 0-40s10-28 2-44', stroke: c.ink, width: 5, opacity: .38),
                        ]),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 34 + seam - 8,
                    width: 16,
                    height: 34,
                    child: Part(
                      'bz-pull',
                      child: Stack(clipBehavior: Clip.none, children: [
                        const Positioned(left: 0, top: 0, width: 16, height: 16, child: DecoratedBox(decoration: BoxDecoration(color: pullC, borderRadius: BorderRadius.all(Radius.circular(5))))),
                        Positioned(
                          left: 4,
                          top: 12,
                          width: 8,
                          height: 22,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: pullC, borderRadius: BorderRadius.circular(4)),
                            child: const InsetShadow(y: -6, color: Color.fromRGBO(0, 0, 0, .12), radius: 4),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 34),
            _wordTag(c, 'bz-word', 'bz-tag', 52),
          ]),
        ),
      );
    },
    intro: (c) {
      Tk zip(String part, List<Kf> frames) => Tk(part, frames, dur: 480, ease: Ease.inOut, delay: 220);
      return [
        Tk('bz-bag', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.drawer),
        zip('bz-lid', const [Kf(t: Tf(y: -6, rot: -3)), Kf(t: Tf())]),
        zip('bz-gapclip', const [Kf(clip: ClipInset(Len(-2), Len(0), Len(-2), Len.pct(.02))), Kf(clip: ClipInset(Len(-2), Len(0), Len(-2), Len.pct(1)))]),
        zip('bz-pull', const [Kf(t: Tf(x: 14)), Kf(t: Tf(x: 230))]),
        Tk('bz-pull', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 80),
        Moves.draw('bz-steam-p', 200, 420, Ease.out),
        Tk('bz-steam', const [Kf(o: 0, t: Tf(y: 10), off: 0, ease: Ease.out), Kf(o: 1, off: .3, ease: Ease.out), Kf(o: 0, t: Tf(y: -26), off: 1)], dur: 560, ease: Ease.linear, delay: 200),
        ..._drawMarkTracks('bz-mk', 560, 360, 620, 280),
        _rise('bz-tag', 720, 260, 6),
        Tk('bz-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 640),
      ];
    },
  ),

  // 7 — Doorbell.
  SplashDef(
    id: 'food-doorbell',
    cat: 'food',
    sub: 'delivery',
    name: 'Doorbell',
    line: 'Beside the front door, the bell is pressed; a ripple rings out and the logo appears inside the ring.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Knock', 'tagline': 'Dinner’s at the door', 'mark': 'bowl', 'bg': '#f3e7d8', 'ink': '#2b1d15', 'accent': '#e2552d', 'muted': '#8a6e5c'},
    build: (c) {
      const cy = 372.0;
      const panelLine = Color.fromRGBO(0, 0, 0, .14);
      return StageBox(children: [
        Positioned(
          left: -90,
          top: 96,
          width: 170,
          height: 760,
          child: Part(
            'db-door',
            child: Container(
              padding: const EdgeInsets.only(top: 16, right: 16),
              decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.only(topRight: Radius.circular(85))),
              child: DecoratedBox(
                decoration: BoxDecoration(color: cmix(c.accent, .88, _black), borderRadius: const BorderRadius.only(topRight: Radius.circular(70))),
                child: Stack(clipBehavior: Clip.none, children: [
                  // 32 px wide: CSS scales the radii 0 40 8 8 by 32 / 40.
                  Positioned(
                    left: 100,
                    right: 22,
                    top: 110,
                    height: 230,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: panelLine, width: 3),
                        borderRadius: const BorderRadius.only(topRight: Radius.circular(32), bottomRight: Radius.circular(6.4), bottomLeft: Radius.circular(6.4)),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 100,
                    right: 22,
                    top: 370,
                    height: 250,
                    child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: panelLine, width: 3), borderRadius: BorderRadius.circular(8))),
                  ),
                  const Positioned(
                    left: 44,
                    top: 350,
                    width: 14,
                    height: 14,
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE9C36A), boxShadow: [BoxShadow(offset: Offset(0, 2), color: Color.fromRGBO(0, 0, 0, .25))]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        Positioned(left: 195 - 70, top: cy - 70, child: Part('db-ripple', child: _ring(140, 140, 3, c.accent))),
        Positioned(
          left: 85,
          top: cy - 110,
          width: 220,
          height: 220,
          child: Transform.rotate(
            angle: -math.pi / 2,
            child: Part.builder(
              'db-ring',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 220), width: 220, height: 220, draw: v.draw, shapes: [SvgShape.circle(110, 110, 106, stroke: c.accent, width: 3)]),
            ),
          ),
        ),
        Positioned(
          left: 195 - 70,
          top: cy - 70,
          width: 140,
          height: 140,
          child: Part(
            'db-plate',
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.ink, .07, c.bg), boxShadow: [cssShadow(0, 10, 26, const Color.fromRGBO(43, 29, 21, .12))]),
              child: Stack(alignment: Alignment.center, children: [
                const Positioned.fill(child: InsetShadow(y: 2, color: Color.fromRGBO(255, 255, 255, .6), oval: true)),
                Part(
                  'db-btn',
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [cssShadow(0, 8, 18, cmix(c.accent, .45, transparent))]),
                      child: Stack(alignment: Alignment.center, children: [
                        const Positioned.fill(child: InsetShadow(y: -5, color: Color.fromRGBO(0, 0, 0, .14), oval: true)),
                        Part('db-mark', child: c.mark(size: 58, color: _white)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: cy + 150, child: _wordTag(c, 'db-word', 'db-tag', 58)),
      ]);
    },
    intro: (c) => [
      Tk('db-door', const [Kf(o: 0, t: Tf(x: -40)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('db-plate', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 40),
      // The press: in, hold a beat, out.
      Tk('db-btn', const [Kf(t: Tf(s: 1), ease: Ease.out), Kf(t: Tf(s: .88), off: .35, ease: Ease.out), Kf(t: Tf(s: .88), off: .5, ease: Ease.pop), Kf(t: Tf(s: 1))],
          dur: 360, ease: Ease.linear, delay: 300),
      Tk('db-ripple', const [Kf(o: 0, t: Tf(s: .75)), Kf(o: .9, t: Tf(s: .8), off: .06), Kf(o: 0, t: Tf(s: 2.4))], dur: 560, ease: Ease.out, delay: 420),
      Moves.draw('db-ring', 460, 460),
      Tk('db-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 440),
      _rise('db-tag', 700, 280, 6),
      Tk('db-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 620),
    ],
  ),

  // 8 — Cuisine board (split-flap).
  SplashDef(
    id: 'food-flap-board',
    cat: 'food',
    sub: 'delivery',
    name: 'Cuisine board',
    line: 'An airport split-flap board flips through the cuisines and lands on the brand name.',
    uses: const ['brand', 'tagline', 'categories[4]', 'mark', 'colours'],
    args: const {'brand': 'Platter', 'tagline': 'Every kitchen in town', 'mark': 'star', 'bg': '#121212', 'ink': '#f6f1e7', 'accent': '#ffc23d', 'muted': '#8d877c'},
    build: (c) {
      final b = _Board.of(c);
      final tileC = cmix(c.ink, .09, c.bg);
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('fb-mark', child: c.mark(size: 44, color: c.accent)),
            const SizedBox(height: 26),
            Part(
              'fb-board',
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: cmix(c.ink, .04, c.bg), borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < b.n; i++) ...[
                    if (i > 0) const SizedBox(width: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        width: b.tw.toDouble(),
                        height: b.th.toDouble(),
                        child: ColoredBox(
                          color: tileC,
                          child: Stack(clipBehavior: Clip.none, children: [
                            const Positioned.fill(child: InsetShadow(y: -2, color: Color.fromRGBO(0, 0, 0, .4), radius: 6)),
                            Positioned(
                              left: 0,
                              top: 0,
                              width: b.tw.toDouble(),
                              child: Part(
                                'fb-col$i',
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  for (var k = 0; k < b.rows.length; k++)
                                    SizedBox(
                                      width: b.tw.toDouble(),
                                      height: b.th.toDouble(),
                                      child: Text(
                                        b.rows[k][i] == ' ' ? ' ' : b.rows[k][i],
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        softWrap: false,
                                        style: SplashFonts.grotesk(
                                            size: (b.th * .6).roundToDouble(), weight: FontWeight.w700, height: b.th / (b.th * .6).roundToDouble(), color: k == b.last ? c.accent : c.ink),
                                      ),
                                    ),
                                ]),
                              ),
                            ),
                            Positioned(left: 0, right: 0, top: b.th / 2 - 1, height: 2, child: ColoredBox(color: c.bg)),
                          ]),
                        ),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
            const SizedBox(height: 26),
            Part('fb-tag', child: _tagLine(c, ls: .02)),
          ]),
        ),
      );
    },
    intro: (c) {
      final b = _Board.of(c);
      const start = 200, every = 130, move = 80, stag = 22;
      final steps = b.last;
      final flipEase = Ease.cb(.5, 0, .3, 1);
      double r4(double v) => double.parse(v.toStringAsFixed(4));
      final flips = <Tk>[];
      if (steps > 0) {
        for (var i = 0; i < b.n; i++) {
          final t0 = start + i * stag, total = (steps - 1) * every + move;
          final kf = <Kf>[];
          for (var s = 0; s < steps; s++) {
            final a = (s * every) / total, e = (s * every + move) / total;
            kf.add(Kf(t: Tf(y: -s * b.th.toDouble()), off: r4(a), ease: flipEase));
            kf.add(Kf(t: Tf(y: -(s + 1) * b.th.toDouble()), off: r4(math.min(1, e)), ease: Ease.linear));
          }
          if (kf.last.off! < 1) kf.add(Kf(t: Tf(y: -steps * b.th.toDouble()), off: 1));
          flips.add(Tk('fb-col$i', kf, dur: total, ease: Ease.linear, delay: t0));
        }
      }
      return [
        Tk('fb-board', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        ...flips,
        Tk('fb-mark', const [Kf(o: 0, t: Tf(s: .8, rot: -20)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 560),
        _rise('fb-tag', 700, 280, 6),
      ];
    },
  ),

  // 9 — Wordmark wipe.
  SplashDef(
    id: 'food-wordmark-wipe',
    cat: 'food',
    sub: 'delivery',
    name: 'Wordmark wipe',
    line: 'A big lowercase wordmark wipes in left to right with a dish showing through its letters, then settles solid.',
    uses: const ['brand', 'tagline', 'products[0]', 'colours'],
    args: const {
      'brand': 'yumi',
      'tagline': 'Good food, close by',
      'mark': 'bowl',
      'bg': '#fff3e6',
      'ink': '#22160f',
      'accent': '#ff6a3d',
      'muted': '#8b6f5e',
      'products': ['food/pizza', 'food/salad', 'food/tacos', 'food/ramen', 'food/poke_bowl', 'food/burger', 'food/pasta'],
    },
    build: (c) {
      final word = c.a.brand.toLowerCase();
      final fs = _wwSize(word);
      Widget type(Color color) => Padding(
            padding: EdgeInsets.fromLTRB(fs * .06, 0, fs * .06, fs * .12),
            child: Line(word, SplashFonts.sans(size: fs, weight: FontWeight.w800, height: 1, ls: -.06, color: color)),
          );
      final h = fs * 1.18;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Part(
                'ww-photo',
                child: _ClipToText(
                  text: type(_black),
                  // background: url() center 40% / cover.
                  photo: c.img(0, fit: BoxFit.cover, alignment: objectPosition(.5, .4)),
                ),
              ),
              Positioned.fill(child: Part('ww-solid', child: type(c.ink))),
              Positioned(
                left: 0,
                top: h * .06,
                width: 5,
                height: h * .82,
                child: Part('ww-edge', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3)))),
              ),
            ]),
            const SizedBox(height: 4),
            Part('ww-tag', child: _tagLine(c, size: 17)),
          ]),
        ),
      );
    },
    intro: (c) {
      final word = c.a.brand.toLowerCase();
      final fs = _wwSize(word);
      // ph.offsetWidth: the word's width plus .06em padding each side, rounded
      // (281 for "yumi" in the HTML).
      final w = (SplashFonts.measure(word, face: SplashFace.sans, size: fs, weight: FontWeight.w800, ls: -.06) + fs * .12).roundToDouble();
      final wipe = Ease.cb(.65, 0, .25, 1);
      return [
        Tk('ww-photo', const [Kf(o: 0), Kf(o: 1)], dur: 40, ease: Ease.linear),
        Tk('ww-photo', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))], dur: 560, ease: wipe),
        Tk('ww-edge', [
          const Kf(o: 0, t: Tf(x: 0), off: 0),
          const Kf(o: 1, t: Tf(x: 4), off: .04),
          Kf(o: 1, t: Tf(x: w - 5), off: .96),
          Kf(o: 0, t: Tf(x: w - 5), off: 1),
        ], dur: 560, ease: wipe),
        // The photo shows in the letters for a beat, then the ink settles over it.
        Tk('ww-solid', const [Kf(o: 0), Kf(o: 1)], dur: 340, ease: Ease.inOut, delay: 600),
        _rise('ww-tag', 660, 300, 6),
      ];
    },
  ),

  // 10 — Dish orbit.
  SplashDef(
    id: 'food-dish-orbit',
    cat: 'food',
    sub: 'delivery',
    name: 'Dish orbit',
    line: 'Four round dishes orbit in and settle round the logo like plates on a table, then tuck in behind it.',
    uses: const ['brand', 'tagline', 'mark', 'products[4]', 'colours'],
    args: const {
      'brand': 'Feastly',
      'tagline': 'Four kitchens, one order',
      'mark': 'bowl',
      'bg': '#fde6d2',
      'ink': '#3a1a0e',
      'accent': '#e8502a',
      'muted': '#8f6450',
      'products': ['food/pizza', 'food/ramen', 'food/salad', 'food/pasta', 'food/poke_bowl', 'food/curry', 'food/noodles'],
    },
    build: (c) {
      const cx = 195.0, cy = 368.0, d = 122.0;
      return StageBox(children: [
        for (var i = 0; i < 4; i++)
          Positioned(
            left: cx - d / 2,
            top: cy - d / 2,
            width: d,
            height: d,
            // rotate(a) translateX(r) rotate(-a) scale(s), each function
            // interpolated on its own (the keyframes carry a, r, s as rot, x, s).
            child: _raw('do-d$i', (v) {
              final a = v.t.rot * math.pi / 180, r = v.t.x;
              Widget w = Transform(
                alignment: Alignment.center,
                transform: Matrix4.translationValues(r * math.cos(a), r * math.sin(a), 0)..scaleByDouble(v.t.sx, v.t.sy, 1, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                    cssShadow(0, 12, 26, const Color.fromRGBO(58, 26, 14, .22)),
                    const BoxShadow(spreadRadius: 4, color: _white),
                  ]),
                  child: c.plate(i, d, k: .98),
                ),
              );
              if (v.o < 1) w = Opacity(opacity: v.o, child: w);
              return w;
            }),
          ),
        Positioned(
          left: cx - 80,
          top: cy - 80,
          child: Part(
            'do-logo',
            child: Container(
              width: 160,
              height: 160,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [
                cssShadow(0, 18, 40, const Color.fromRGBO(232, 80, 42, .35)),
                BoxShadow(spreadRadius: 8, color: c.bg),
              ]),
              child: c.mark(size: 86, color: _white),
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: cy + 180, child: _wordTag(c, 'do-word', 'do-tag', 52)),
      ]);
    },
    intro: (c) {
      Tf at(double a, double r, [double s = 1]) => Tf(rot: a, x: r, s: s);
      final glide = Ease.cb(.2, .7, .3, 1);
      return [
        for (var i = 0; i < 4; i++)
          () {
            final a1 = -135.0 + i * 90, a0 = a1 - 160;
            return Tk('do-d$i', [
              Kf(o: 0, t: at(a0, 330, .9), off: 0, ease: Ease.linear),
              Kf(o: 1, t: at(a0 + 40, 290, .92), off: .14, ease: glide),
              Kf(o: 1, t: at(a1, 142, 1), off: .66, ease: Ease.inOut),
              Kf(o: 1, t: at(a1, 98, .86), off: 1),
            ], dur: 820, ease: Ease.linear, delay: i * 40);
          }(),
        Tk('do-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 420),
        _rise('do-tag', 700, 280, 6),
        Tk('do-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 640),
      ];
    },
  ),
];

/// `fs` of food-wordmark-wipe: min(150, round(360 / max(3, letters × .62))).
double _wwSize(String word) => math.min(150, (360 / math.max(3, word.length * .62)).round()).toDouble();

/// The split-flap board of food-flap-board: the cuisines then the brand,
/// upper case, each centred in [n] tiles of [tw] × [th].
class _Board {
  _Board(this.rows, this.n, this.tw, this.th);
  final List<String> rows;
  final int n, tw, th;
  int get last => rows.length - 1;

  static _Board of(SplashCtx c) {
    final words = [...c.a.categories.take(4), c.a.brand].map((w) => w.toUpperCase()).toList();
    final n = math.min(10, words.map((w) => w.length).reduce(math.max));
    String pad(String w) {
      w = w.length > n ? w.substring(0, n) : w;
      final l = (n - w.length) ~/ 2;
      return ' ' * l + w + ' ' * (n - w.length - l);
    }

    final tw = math.min(42, ((330 - (n - 1) * 5) / n).floor());
    return _Board(words.map(pad).toList(), n, tw, (tw * 1.42).round());
  }
}

