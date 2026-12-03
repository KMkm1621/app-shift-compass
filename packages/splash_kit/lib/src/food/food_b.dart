// Food splashes B — fast food and pizza (variants/food-b.js).
import 'dart:math' as math;
import 'dart:ui' as ui;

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

// ---- Helpers (the top of food-b.js) ------------------------------------------

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// JS `toFixed(1)` / `toFixed(2)` / `toFixed(4)` as numbers.
double _rad(double deg) => deg * math.pi / 180;

/// The file's `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String p, int delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(p, delay, dur, dy);

/// The file's `show(c, el, delay = 0, dur = 120)` (opacity on E.out).
Tk _show(String p, int delay, [int dur = 120]) => Moves.show(p, delay, dur, Ease.out);

// Pizza photo geometry: the pie's centre and radius as a share of the photo.
const double _pieCx = .482, _pieCy = .502, _pieR = .422;

/// `pieBg(src, R)`: the pizza photo (product 0) sized and placed so its pie
/// fills a circle of radius [r] centred in a 2r box (CSS background, so it is
/// clipped to the box).
Widget _pie(SplashCtx c, double r) {
  final s = r / _pieR;
  return SizedBox(
    width: 2 * r,
    height: 2 * r,
    child: Stack(clipBehavior: Clip.hardEdge, children: [
      Positioned(
        left: toFixed(r - _pieCx * s),
        top: toFixed(r - _pieCy * s),
        width: toFixed(s),
        height: toFixed(s),
        child: c.img(0, width: toFixed(s), height: toFixed(s), fit: BoxFit.fill),
      ),
    ]),
  );
}

/// `wedge(cx, cy, r, a0, a1, n)`: the centre plus n + 1 arc points (each
/// rounded to 0.1 px as in the HTML), angles in degrees, clockwise from 3 o'clock.
List<(double, double)> _wedge(double cx, double cy, double r, double a0, double a1, [int n = 10]) => [
      (cx, cy),
      for (var i = 0; i <= n; i++) (toFixed(cx + r * math.cos(_rad(a0 + (a1 - a0) * i / n))), toFixed(cy + r * math.sin(_rad(a0 + (a1 - a0) * i / n)))),
    ];

/// The dough disc: flour specks over a faint repeating conic weave over a
/// warm radial gradient, with a 9 px inset ring (the 300 px circle of
/// `.ds-dough`).
class _Dough extends CustomPainter {
  static const _specks = [(30.0, 28.0), (62.0, 40.0), (44.0, 70.0), (72.0, 64.0), (24.0, 56.0), (58.0, 22.0), (80.0, 44.0), (36.0, 82.0), (66.0, 80.0)];

  @override
  void paint(Canvas canvas, Size s) {
    final r = s.width / 2, centre = Offset(r, r);
    canvas.save();
    canvas.clipPath(Path()..addOval(Offset.zero & s));
    // radial-gradient(circle at 42% 38%, …) — circle to the farthest corner.
    final g = Offset(.42 * s.width, .38 * s.height);
    final far = math.sqrt(math.pow(s.width - g.dx, 2) + math.pow(s.height - g.dy, 2));
    canvas.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.radial(g, far, const [Color(0xFFFBF1DC), Color(0xFFEFDCB4), Color(0xFFE0C08A), Color(0xFFD2AD72)], const [0, .62, .92, 1]));
    // repeating-conic-gradient(from 10deg, brown .10 0 5deg, transparent 5deg 34deg):
    // turn the canvas so its +x is the CSS start direction (10° from up).
    canvas.save();
    canvas.translate(r, r);
    canvas.rotate(_rad(10 - 90));
    const brown = Color.fromRGBO(150, 100, 40, .10);
    canvas.drawCircle(
        Offset.zero,
        r * 1.5,
        Paint()
          ..shader = ui.Gradient.sweep(Offset.zero, const [brown, brown, Color(0x00966428), Color(0x00966428)], const [0, 5 / 34, 5 / 34, 1], TileMode.repeated, 0,
              _rad(34)));
    canvas.restore();
    // Specks: radial-gradient(circle at x% y%, white .85 0 2px, transparent 3px).
    for (final (x, y) in _specks) {
      final p = Offset(x / 100 * s.width, y / 100 * s.height);
      canvas.drawCircle(
          p,
          3,
          Paint()
            ..shader = ui.Gradient.radial(p, 3, const [Color.fromRGBO(255, 255, 255, .85), Color.fromRGBO(255, 255, 255, .85), Color(0x00FFFFFF)], const [0, 2 / 3, 1]));
    }
    // box-shadow: inset 0 0 0 9px rgba(214,178,118,.55).
    canvas.drawCircle(
        centre,
        r - 4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..color = const Color.fromRGBO(214, 178, 118, .55));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Dough o) => false;
}

final List<SplashDef> foodB = [
  // ===================== FAST FOOD ==========================================

  // 1 — Burger stack: bun, patty, cheese, lettuce and the top bun drop in and
  // stack with a snappy settle; the logo is toasted on the top bun.
  SplashDef(
    id: 'food-burger-stack',
    cat: 'food',
    sub: 'fastfood',
    name: 'Burger stack',
    line: 'Bun, patty, cheese, lettuce and the top bun drop in and stack with a snappy settle; the logo is toasted on the top bun.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    build: (c) {
      const w = 260.0;
      const seeds = [(78.0, 34.0, -20.0), (104.0, 22.0, 10.0), (134.0, 18.0, -6.0), (164.0, 24.0, 18.0), (190.0, 38.0, -14.0), (62.0, 54.0, 12.0), (204.0, 58.0, -8.0), (96.0, 46.0, 30.0)];
      var wave = 'M8 10';
      for (var x = 8; x < 252; x += 16) {
        wave += ' Q${x + 8} ${x % 32 != 0 ? 2 : 0} ${x + 16} 10';
      }
      Widget layer(String part, double top, double h, List<SvgShape> shapes, [List<Widget> over = const []]) => Positioned(
            left: 0,
            top: top,
            width: w,
            height: h,
            child: Part(part,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h))),
                  ...over,
                ])),
          );
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('bs-stack',
                child: SizedBox(
                  width: w,
                  height: 192,
                  child: Stack(clipBehavior: Clip.none, children: [
                    layer('bs-bottom', 140, 50, const [
                      SvgShape.path('M12 4H248Q253 4 253 9V16C253 38 236 48 214 48H46C24 48 7 38 7 16V9Q7 4 12 4Z', fill: Color(0xFFE2973F)),
                      SvgShape.path('M12 4H248Q253 4 253 9V13H7V9Q7 4 12 4Z', fill: Color(0xFFF3C78A)),
                    ]),
                    layer('bs-patty', 104, 42, const [
                      SvgShape.rect(5, 2, 250, 38, rx: 19, fill: Color(0xFF5A2C19)),
                      SvgShape.path('M24 9H236', stroke: Color(0xFF7B4126), width: 4),
                      SvgShape.path('M30 30H90M120 31H170M196 29H230', stroke: Color(0xFF43200F), width: 3),
                    ]),
                    layer('bs-cheese', 96, 34, const [
                      SvgShape.path('M6 0H254V10H232L224 28Q221 32 218 28L208 10H150L143 22Q140 26 137 22L128 10H72L62 30Q59 34 56 30L46 10H6Z', fill: Color(0xFFFFC531)),
                    ]),
                    layer('bs-lettuce', 80, 24, [
                      SvgShape.path('${wave}V20Q130 26 8 20Z', fill: const Color(0xFF69B83C)),
                      // SVG defaults: butt caps, miter joins.
                      SvgShape.path(wave, stroke: const Color(0xFF86CF55), width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    ]),
                    layer('bs-top', 0, 96, [
                      const SvgShape.path('M10 90C10 36 60 4 130 4S250 36 250 90Q250 96 244 96H16Q10 96 10 90Z', fill: Color(0xFFE8A14C)),
                      const SvgShape.path('M40 40C62 20 92 12 122 12', stroke: Color(0xFFF6C47E), width: 7),
                      for (final (x, y, r) in seeds) SvgShape.ellipse(x, y, 5, 2.6, rot: r, fill: const Color(0xFFFFF0CF)),
                    ], [
                      Positioned(left: 108, top: 44, child: c.mark(size: 44, color: const Color(0xFF8A3F12))),
                    ]),
                  ]),
                )),
            const SizedBox(height: 30),
            Part('bs-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46, weight: FontWeight.w800))),
            const SizedBox(height: 10),
            // The inline opacity .8 is overridden by the fade-up (fill both), so it ends at 1.
            Part('bs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.ink))),
          ]),
        ),
      );
    },
    intro: (c) {
      const order = ['bs-bottom', 'bs-patty', 'bs-cheese', 'bs-lettuce', 'bs-top'];
      final fall = Ease.cb(.5, 0, .9, .5);
      return [
        for (var i = 0; i < order.length; i++) ...[
          _show(order[i], i * 105, 90),
          Tk(
              order[i],
              [
                Kf(t: Tf(y: -(230.0 + i * 20)), off: 0, ease: fall),
                const Kf(t: Tf(), off: .6, ease: Ease.out),
                Kf(t: Tf(y: i == 4 ? -9 : -5), off: .8, ease: Ease.inOut),
                const Kf(t: Tf(), off: 1),
              ],
              dur: 330,
              ease: Ease.linear,
              delay: i * 105),
        ],
        // The stack takes the top bun's weight: one short dip of the whole burger.
        Tk('bs-stack', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(y: 3), off: .4, ease: Ease.out), Kf(t: Tf())], dur: 240, ease: Ease.linear, delay: 620),
        _fadeUp('bs-word', 620, 300, 12),
        _fadeUp('bs-tag', 700, 280, 6),
      ];
    },
  ),

  // 2 — Fry fan: a carton lands and fries shoot up out of it in a fan,
  // crowning the brand initial printed on the carton.
  SplashDef(
    id: 'food-fry-fan',
    cat: 'food',
    sub: 'fastfood',
    name: 'Fry fan',
    line: 'A carton lands and fries shoot up out of it in a fan, crowning the brand initial printed on the carton.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Fryday',
      'tagline': 'Hot fries, every day',
      'mark': 'monogram',
      'bg': '#ffc72c',
      'ink': '#2b0f08',
      'accent': '#d7261b',
      'muted': '#7a4a12',
      'products': ['food/fries', 'food/burger', 'food/tacos', 'food/burrito', 'food/ice_cream', 'food/donut', 'food/cookies'],
      'homeBg': '#fffaf0',
      'homeInk': '#2b0f08',
    },
    build: (c) {
      const angles = [-40.0, -30.0, -20.0, -10.0, 0.0, 10.0, 20.0, 30.0, 40.0];
      const lens = [150.0, 178.0, 196.0, 206.0, 214.0, 204.0, 192.0, 176.0, 152.0];
      const wid = [17.0, 18.0, 19.0, 18.0, 20.0, 18.0, 19.0, 18.0, 17.0];
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -6),
          child: SizedBox(
            width: 340,
            height: 500,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 80,
                top: 226,
                width: 180,
                height: 40,
                child: Part('ff-back',
                    child: SvgPaint(shapes: [SvgShape.path('M14 8H166L172 34H8Z', fill: cmix(c.accent, .7, _black))], viewBox: const Rect.fromLTWH(0, 0, 180, 40))),
              ),
              for (var i = 0; i < 9; i++)
                Positioned(
                  left: 170 - wid[i] / 2,
                  top: 272 - lens[i],
                  width: wid[i],
                  height: lens[i],
                  child: Transform.rotate(
                    angle: _rad(angles[i]),
                    alignment: Alignment.bottomCenter,
                    child: ClipRect(
                      child: Part('ff-f$i',
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(topLeft: Radius.circular(5), topRight: Radius.circular(5), bottomLeft: Radius.circular(2), bottomRight: Radius.circular(2)),
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFFD58F22), Color(0xFFF3C24E), Color(0xFFFFE28F), Color(0xFFF1BD48), Color(0xFFCF8A21)],
                                stops: [0, .28, .5, .74, 1],
                              ),
                            ),
                          )),
                    ),
                  ),
                ),
              Positioned(
                left: 80,
                top: 236,
                width: 180,
                height: 160,
                child: Part('ff-front',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(
                        child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 160), shapes: [
                          SvgShape.path('M6 22Q28 6 51 20Q74 6 90 20Q106 6 129 20Q152 6 174 22L154 154Q153 160 147 160H33Q27 160 26 154Z', fill: c.accent),
                          SvgShape.path('M6 22Q28 6 51 20Q74 6 90 20Q106 6 129 20Q152 6 174 22', stroke: cmix(c.accent, .75, _white), width: 3),
                        ]),
                      ),
                      Positioned(left: 59, top: 62, child: c.mark(size: 62, color: c.bg)),
                    ])),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 420,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('ff-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44, weight: FontWeight.w800))),
                  const SizedBox(height: 8),
                  Part('ff-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ]),
              ),
            ]),
          ),
        ),
      );
    },
    intro: (c) => [
      Tk('ff-front', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Tk('ff-back', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      for (var i = 0; i < 9; i++) ...[
        _show('ff-f$i', 170 + (i - 4).abs() * 45, 60),
        Tk('ff-f$i', const [Kf(t: Tf(yp: 1.01)), Kf(t: Tf())], spring: Spring.pop, delay: 170 + (i - 4).abs() * 45),
      ],
      _fadeUp('ff-word', 600, 300, 12),
      _fadeUp('ff-tag', 680, 280, 6),
    ],
  ),

  // 3 — Wrapper unfold: a folded paper wrapper opens flap by flap toward
  // you, revealing the burger; the name settles below.
  SplashDef(
    id: 'food-wrapper-unfold',
    cat: 'food',
    sub: 'fastfood',
    name: 'Wrapper unfold',
    line: 'A folded paper wrapper opens flap by flap toward you, revealing the burger; the printed paper frames it and the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours'],
    args: const {
      'brand': 'Hatch',
      'tagline': 'Smash burgers, wrapped hot',
      'mark': 'monogram',
      'bg': '#0b0a09',
      'ink': '#f6efe3',
      'accent': '#e8492c',
      'muted': '#a89c8c',
      'products': ['food/burger', 'food/fries', 'food/tacos', 'food/burrito', 'food/donut', 'food/ice_cream', 'food/cookies'],
      'homeBg': '#fbf7f1',
      'homeInk': '#1a1310',
    },
    build: (c) {
      final a = c.accent;
      const p = Color(0xFFF1E5CB), d = Color(0xFFD9C6A1);
      // linear-gradient(dir, A 0 5px, P 5px 9px, A 9px 11px, P 11px, D 100%) over 88 px.
      LinearGradient strip(Alignment begin, Alignment end) =>
          LinearGradient(begin: begin, end: end, colors: [a, a, p, p, a, a, p, d], stops: const [0, 5 / 88, 5 / 88, 9 / 88, 9 / 88, 11 / 88, 11 / 88, 1]);
      Widget flap(String part, Rect box, List<(double, double)> poly, Alignment origin, LinearGradient g) => Positioned.fromRect(
            rect: box,
            child: Part(part, origin: origin, child: ShapeClip(ClipPoly.pct(poly), child: DecoratedBox(decoration: BoxDecoration(gradient: g)))),
          );
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -36),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.all(88),
              child: Part('wu-wrap',
                  child: SizedBox(
                    width: 176,
                    height: 176,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: ClipRect(child: Part('wu-img', child: c.img(0, width: 176, height: 176, fit: BoxFit.cover)))),
                      flap('wu-left', const Rect.fromLTWH(0, 0, 88, 176), const [(0, 0), (1, .5), (0, 1)], Alignment.centerLeft, strip(Alignment.centerLeft, Alignment.centerRight)),
                      flap('wu-right', const Rect.fromLTWH(88, 0, 88, 176), const [(1, 0), (0, .5), (1, 1)], Alignment.centerRight, strip(Alignment.centerRight, Alignment.centerLeft)),
                      flap('wu-bottom', const Rect.fromLTWH(0, 88, 176, 88), const [(0, 1), (.5, 0), (1, 1)], Alignment.bottomCenter, strip(Alignment.bottomCenter, Alignment.topCenter)),
                      flap('wu-top', const Rect.fromLTWH(0, 0, 176, 88), const [(0, 0), (1, 0), (.5, 1)], Alignment.topCenter, strip(Alignment.topCenter, Alignment.bottomCenter)),
                    ]),
                  )),
            ),
            const SizedBox(height: 28),
            Part('wu-name',
                child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
                  c.mark(size: 40),
                  const SizedBox(width: 12),
                  Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44, weight: FontWeight.w800)),
                ])),
            const SizedBox(height: 10),
            Part('wu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) {
      Tk open(String p, Tf from, Tf to, int d) => Tk(p, [Kf(t: from), Kf(t: to)], dur: 440, ease: Ease.inOut, delay: d);
      return [
        Tk('wu-wrap', const [Kf(o: 0, t: Tf(s: .86, rot: -6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        open('wu-top', const Tf(persp: 700, rotX: 0), const Tf(persp: 700, rotX: 180), 180),
        open('wu-bottom', const Tf(persp: 700, rotX: 0), const Tf(persp: 700, rotX: -180), 260),
        open('wu-left', const Tf(persp: 700, rotY: 0), const Tf(persp: 700, rotY: -180), 320),
        open('wu-right', const Tf(persp: 700, rotY: 0), const Tf(persp: 700, rotY: 180), 370),
        Tk('wu-img', const [Kf(t: Tf(s: 1.3)), Kf(t: Tf(s: 1.18))], dur: 700, ease: Ease.out, delay: 180),
        _fadeUp('wu-name', 640, 320, 12),
        _fadeUp('wu-tag', 720, 260, 6),
      ];
    },
  ),

  // 4 — Tray slide: a tray slides across the counter, three dishes land on
  // its liner one after another, and the logo prints on the liner.
  SplashDef(
    id: 'food-tray-slide',
    cat: 'food',
    sub: 'fastfood',
    name: 'Tray slide',
    line: 'A tray slides across the counter, three dishes land on its liner one after another, and the logo prints on the liner.',
    uses: const ['brand', 'tagline', 'mark', 'products[3]', 'colours'],
    args: const {
      'brand': 'Dinerly',
      'tagline': 'Fast food, made fresh',
      'mark': 'monogram',
      'bg': '#12474a',
      'ink': '#fff6e6',
      'accent': '#e2402a',
      'muted': '#9cc3bf',
      'products': ['food/burger', 'food/fries', 'food/tacos', 'food/burrito', 'food/donut', 'food/ice_cream', 'food/cookies'],
      'homeBg': '#fbf8f2',
      'homeInk': '#14292a',
    },
    build: (c) {
      final a = c.accent;
      const l = Color(0xFFFFF4DE);
      // border-box: d includes the 5 px padding.
      Widget plate(int i, double x, double y, double d) => Positioned(
            left: x,
            top: y,
            width: d,
            height: d,
            child: Part('ts-p$i',
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: _white, shape: BoxShape.circle, boxShadow: [cssShadow(0, 10, 18, const Color.fromRGBO(60, 20, 10, .22))]),
                  child: ClipOval(child: c.img(i, width: d - 10, height: d - 10, fit: BoxFit.cover)),
                )),
          );
      return Center(
        child: Part('ts-tray',
            child: SizedBox(
              width: 322,
              height: 430,
              child: Stack(children: [
                Positioned.fill(
                    child: DecoratedBox(
                        decoration: BoxDecoration(color: a, borderRadius: BorderRadius.circular(30), boxShadow: [cssShadow(0, 24, 40, const Color.fromRGBO(0, 0, 0, .25))]))),
                Positioned.fill(child: InsetShadow(color: cmix(a, .8, _white), spread: 6, radius: 30)),
                Positioned(
                  left: 20,
                  top: 20,
                  right: 20,
                  bottom: 20,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ColoredBox(
                      color: l,
                      child: Stack(children: [
                        Positioned(left: 9, top: 9, right: 9, bottom: 9, child: DashedBorder(color: cmix(a, .45, transparent), width: 2, radius: 6)),
                        plate(0, 12, 20, 164),
                        plate(1, 164, 14, 106),
                        plate(2, 146, 124, 128),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 30,
                          child: Part('ts-print',
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  c.mark(size: 36, color: a),
                                  const SizedBox(width: 10),
                                  Line(c.a.brand, SplashFonts.sans(size: 38, weight: FontWeight.w800, color: a, height: 1, ls: -.03)),
                                ]),
                                const SizedBox(height: 6),
                                Line(
                                    c.a.tagline,
                                    SplashFonts.grotesk(
                                        size: 12, weight: FontWeight.w600, color: cmix(a, .72, _black), height: SplashFonts.normalHeight(SplashFace.grotesk, 12), ls: .14),
                                    upper: true),
                              ])),
                        ),
                      ]),
                    ),
                  ),
                ),
              ]),
            )),
      );
    },
    intro: (c) => [
      _show('ts-tray', 0, 80),
      Tk(
          'ts-tray',
          const [
            Kf(t: Tf(x: 400, rot: 5), off: 0, ease: Ease.drawer),
            Kf(t: Tf(x: -8, rot: -.6), off: .78, ease: Ease.inOut),
            Kf(t: Tf(), off: 1),
          ],
          dur: 480,
          ease: Ease.linear),
      for (var i = 0; i < 3; i++) Tk('ts-p$i', const [Kf(o: 0, t: Tf(y: -14, s: 1.14)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 330 + i * 95),
      Tk('ts-print', const [Kf(o: 0, t: Tf(s: 1.04), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 300, ease: Ease.out, delay: 640),
    ],
  ),

  // 5 — Order bell: a counter bell is struck — the plunger dips, a ring of
  // sound spreads, the bell shivers, "order up" pops, then the name.
  SplashDef(
    id: 'food-order-bell',
    cat: 'food',
    sub: 'fastfood',
    name: 'Order bell',
    line: 'A counter bell is struck: the plunger dips, a ring of sound spreads, the bell shivers, "order up" pops, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Ringside Grill',
      'tagline': 'Order up!',
      'mark': 'monogram',
      'bg': '#0f2f4a',
      'ink': '#fff4e2',
      'accent': '#f4b740',
      'muted': '#8fa9bf',
      'products': ['food/burger', 'food/fries', 'food/tacos', 'food/burrito', 'food/ice_cream', 'food/donut', 'food/cookies'],
      'homeBg': '#f8f7f3',
      'homeInk': '#0f2234',
    },
    build: (c) {
      final a = c.accent;
      const vb = Rect.fromLTWH(0, 0, 220, 176);
      final ticks = [200.0, 225.0, 250.0, -20.0, -45.0, -70.0].map((deg) {
        final r = _rad(deg);
        String p(double rr) => '${(110 + math.cos(r) * rr).toStringAsFixed(1)} ${(112 + math.sin(r) * rr).toStringAsFixed(1)}';
        return 'M${p(104)}L${p(128)}';
      }).toList();
      Widget ring(String part, double w) => Positioned(
            left: 50,
            top: 4,
            width: 120,
            height: 120,
            child: Part(part, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: a, width: w)))),
          );
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('ob-pill',
                child: Stack(clipBehavior: Clip.none, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(color: a, borderRadius: BorderRadius.circular(999)),
                    child: Line(c.a.tagline, SplashFonts.sans(size: 20, weight: FontWeight.w800, color: const Color(0xFF1B1205), height: 1, ls: -.01)),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -6,
                    height: 14,
                    child: Center(
                      child: Transform.rotate(
                        angle: math.pi / 4,
                        child: SizedBox(width: 14, height: 14, child: DecoratedBox(decoration: BoxDecoration(color: a, borderRadius: BorderRadius.circular(2)))),
                      ),
                    ),
                  ),
                ])),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Transform.scale(
                scale: 1.25,
                child: Part('ob-bell',
                    child: SizedBox(
                      width: 220,
                      height: 176,
                      child: Stack(clipBehavior: Clip.none, children: [
                        ring('ob-ring', 3),
                        ring('ob-ring2', 2),
                        for (var i = 0; i < ticks.length; i++)
                          Positioned.fill(
                            child: Part.builder('ob-t$i', builder: (_, v) => SvgPaint(shapes: [SvgShape.path(ticks[i], stroke: a, width: 5)], viewBox: vb, draw: v.draw)),
                          ),
                        const Positioned.fill(
                          child: Part('ob-plunger',
                              child: SvgPaint(viewBox: vb, shapes: [
                                SvgShape.rect(105, 44, 10, 26, rx: 3, fill: Color(0xFF8D6222)),
                                SvgShape.ellipse(110, 44, 17, 6.5, fill: Color(0xFFF1C463)),
                                SvgShape.ellipse(110, 42.5, 12, 3.5, fill: Color(0xFFFFE7A8)),
                              ])),
                        ),
                        const Positioned.fill(
                          // transform-box: view-box; transform-origin: 110px 152px.
                          child: Part('ob-dome',
                              origin: Alignment(0, 152 / 88 - 1),
                              child: Stack(children: [
                                Positioned.fill(
                                  // fill="url(#g)": a horizontal gradient over the dome's own box.
                                  child: SvgPaint(viewBox: vb, shapes: [
                                    SvgShape.path('M26 152A84 84 0 0 1 194 152Z',
                                        gradient: SvgGradient([Color(0xFFB9862C), Color(0xFFFFE29A), Color(0xFFF1BF55), Color(0xFF9C6C1F)], stops: [0, .35, .6, 1])),
                                  ]),
                                ),
                                Positioned.fill(
                                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M50 128A64 64 0 0 1 92 80', stroke: Color(0xFFFFF3CC), width: 6, opacity: .75)]),
                                ),
                              ])),
                        ),
                        const Positioned.fill(
                          child: SvgPaint(viewBox: vb, shapes: [
                            SvgShape.rect(12, 148, 196, 20, rx: 10, fill: Color(0xFF3A2516)),
                            SvgShape.rect(12, 148, 196, 6, rx: 3, fill: Color(0xFF5C3C24)),
                          ]),
                        ),
                      ]),
                    )),
              ),
            ),
            const SizedBox(height: 40),
            Part('ob-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42, weight: FontWeight.w800))),
          ]),
        ),
      );
    },
    intro: (c) {
      const hit = 260;
      final shake = List.generate(13, (i) {
        final t = i / 12 * .42;
        final th = 4 * math.exp(-7 * t) * math.sin(34 * t);
        return Kf(t: Tf(rot: i == 12 ? 0 : toFixed(th, 2)));
      });
      // dasharray '1 1' 1 → 0 (engine.js: 1.02), held drawn, then fades.
      Tk draw(String p, int d) => Tk(p, const [Kf(draw: -.02, o: 1), Kf(draw: 1, o: 1, off: .55), Kf(draw: 1, o: 0)], dur: 420, ease: Ease.out, delay: d);
      return [
        Tk('ob-bell', const [Kf(o: 0, t: Tf(y: 18)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        Tk('ob-plunger', [Kf(t: const Tf(), ease: Ease.cb(.6, 0, 1, .6)), const Kf(t: Tf(y: 9), off: .3, ease: Ease.out), const Kf(t: Tf())],
            dur: 300, ease: Ease.linear, delay: hit - 90),
        Tk('ob-dome', shake, dur: 420, ease: Ease.linear, delay: hit),
        Tk('ob-ring', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: .9, t: Tf(s: .7), off: .06), Kf(o: 0, t: Tf(s: 1.9))], dur: 520, ease: Ease.out, delay: hit),
        Tk('ob-ring2', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: .6, t: Tf(s: .68), off: .06), Kf(o: 0, t: Tf(s: 1.5))], dur: 460, ease: Ease.out, delay: hit + 90),
        for (var i = 0; i < 6; i++) draw('ob-t$i', hit + (i % 3) * 25),
        Tk('ob-pill', const [Kf(o: 0, t: Tf(y: 14, s: .85)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: hit + 80),
        _fadeUp('ob-word', 620, 320, 12),
      ];
    },
  ),

  // 6 — Grill marks: char lines sear across a bun-gold field one by one,
  // glowing then darkening; the logo is branded into the gap between them.
  SplashDef(
    id: 'food-grill-marks',
    cat: 'food',
    sub: 'fastfood',
    name: 'Grill marks',
    line: 'Char lines sear across a bun-gold field one by one, glowing then darkening; the logo is branded into the gap between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Searhouse',
      'tagline': 'Flame-grilled burgers',
      'mark': 'monogram',
      'bg': '#e6a458',
      'ink': '#3a1a0c',
      'accent': '#ff7a2a',
      'muted': '#7d4a22',
      'products': ['food/burger', 'food/fries', 'food/burrito', 'food/tacos', 'food/ice_cream', 'food/donut', 'food/cookies'],
      'homeBg': '#fff9f1',
      'homeInk': '#2a140a',
    },
    build: (c) {
      final tan = math.tan(_rad(12));
      const offs = [-410.0, -250.0, -90.0, 90.0, 250.0, 410.0];
      final lines = [for (final o in offs) 'M-40 ${(422 + o + 235 * tan).toStringAsFixed(1)}L430 ${(422 + o - 235 * tan).toStringAsFixed(1)}'];
      const vb = Rect.fromLTWH(0, 0, 390, 844);
      Widget line(String part, String d, Color col, double w, double op) => Positioned(
            left: 0,
            top: 0,
            width: 390,
            height: 844,
            child: Part.builder(part, builder: (_, v) => SvgPaint(shapes: [SvgShape.path(d, stroke: col, width: w, opacity: op)], viewBox: vb, draw: v.draw)),
          );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: Part('gm-toast', child: () {
          // radial-gradient(120% 80% at 50% 45%, a 0, transparent 55%, b 100%)
          final a = cmix(c.bg, .8, _white), b = cmix(c.bg, .78, const Color(0xFF6B2E0C));
          return RadialGlow(colors: [a, a.withValues(alpha: 0), b.withValues(alpha: 0), b], stops: const [0, .55, .55, 1], at: const Offset(.5, .45), size: const Size(1.2, .8));
        }())),
        StageBox(children: [
          for (var i = 0; i < lines.length; i++) line('gm-glow$i', lines[i], c.accent, 30, 1),
          for (var i = 0; i < lines.length; i++) line('gm-char$i', lines[i], c.ink, 24, .9),
        ]),
        Center(
          child: Transform.rotate(
            angle: _rad(-12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part.builder('gm-burn', builder: (_, v) {
                final col = v.color ?? c.ink;
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  c.mark(size: 40, color: col),
                  const SizedBox(height: 6),
                  Line(c.a.brand, SplashFonts.wordSans(col, size: 50, weight: FontWeight.w900, ls: -.01), upper: true),
                ]);
              }),
              const SizedBox(height: 8),
              // The inline opacity .75 is overridden by the fade-up (fill both).
              Part('gm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.ink, size: 12, weight: FontWeight.w600, ls: .12), upper: true)),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) {
      const order = [2, 3, 1, 4, 0, 5];
      return [
        Tk('gm-toast', const [Kf(o: 0), Kf(o: 1)], dur: 600, ease: Ease.out),
        for (var k = 0; k < order.length; k++) ...[
          Tk.draw('gm-glow${order[k]}', dur: 260, ease: Ease.inOut, delay: 40 + k * 70),
          Tk('gm-glow${order[k]}', const [Kf(o: 1), Kf(o: 0)], dur: 300, ease: Ease.out, delay: 40 + k * 70 + 240),
          Tk.draw('gm-char${order[k]}', dur: 260, ease: Ease.inOut, delay: 40 + k * 70 + 70),
        ],
        Tk('gm-burn', [Kf(o: 0, t: const Tf(s: 1.05), blur: 6, color: c.accent), Kf(o: 1, t: const Tf(), blur: 0, color: c.ink)], dur: 360, ease: Ease.out, delay: 600),
        _fadeUp('gm-tag', 720, 260, 6),
      ];
    },
  ),

  // ===================== PIZZA ===============================================

  // 7 — Slice assemble: eight slices cut from the pie fly in from the edges
  // and click into a whole pizza; the logo sits in the centre.
  SplashDef(
    id: 'food-slice-assemble',
    cat: 'food',
    sub: 'pizza',
    name: 'Slice assemble',
    line: 'Eight slices cut from the pie fly in from the edges and click into a whole pizza; the logo sits in the centre.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours'],
    build: (c) {
      const r = 158.0;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sa-pie',
                child: SizedBox(
                  width: 2 * r,
                  height: 2 * r,
                  child: Stack(clipBehavior: Clip.none, children: [
                    for (var i = 0; i < 8; i++)
                      Positioned.fill(
                        child: Part('sa-s$i', child: ShapeClip(ClipPoly.px(_wedge(r, r, r, -90 + i * 45 - .4, -90 + i * 45 - .4 + 45.8, 8)), child: _pie(c, r))),
                      ),
                    Center(
                      child: Part('sa-hub',
                          child: Container(
                            width: 104,
                            height: 104,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.bg,
                              shape: BoxShape.circle,
                              boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(0, 0, 0, .35)), BoxShadow(spreadRadius: 4, color: c.ink)],
                            ),
                            child: c.mark(size: 56),
                          )),
                    ),
                  ]),
                )),
            const SizedBox(height: 34),
            Part('sa-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
            const SizedBox(height: 10),
            Part('sa-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 8; i++) ...[
        _show('sa-s$i', i * 38, 100),
        Tk(
            'sa-s$i',
            [
              // Flies in along the slice's bisector from 330 px out.
              Kf(t: Tf(x: toFixed(math.cos(_rad(-90 + i * 45 - .4 + 22.9)) * 330), y: toFixed(math.sin(_rad(-90 + i * 45 - .4 + 22.9)) * 330), rot: i.isOdd ? 24 : -24)),
              const Kf(t: Tf()),
            ],
            dur: 440,
            ease: Ease.drawer,
            delay: i * 38),
      ],
      // The click: the pie gives once as the last slice seats.
      Tk('sa-pie', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(s: .975), off: .35, ease: Ease.out), Kf(t: Tf())], dur: 260, ease: Ease.linear, delay: 560),
      Tk('sa-hub', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 600),
      _fadeUp('sa-word', 650, 300, 12),
      _fadeUp('sa-tag', 720, 260, 6),
    ],
  ),

  // 8 — Slice pull: one slice slides out of the pie trailing strings of
  // cheese that stretch and snap, uncovering the logo underneath.
  SplashDef(
    id: 'food-slice-pull',
    cat: 'food',
    sub: 'pizza',
    name: 'Slice pull',
    line: 'One slice slides out of the pie trailing short strings of cheese that stretch and snap, uncovering the logo underneath.',
    uses: const ['brand', 'tagline', 'mark', 'products[0]', 'colours'],
    args: const {
      'brand': 'Filo',
      'tagline': 'Pizza with the pull',
      'mark': 'monogram',
      'bg': '#b3311f',
      'ink': '#fff4e0',
      'accent': '#ffd27a',
      'muted': '#f2b9a6',
      'products': ['food/pizza', 'food/pasta', 'food/fries', 'food/cookies', 'food/pizza', 'food/pasta', 'food/burger'],
      'homeBg': '#fdf8ef',
      'homeInk': '#2a120c',
    },
    build: (c) {
      const r = 142.0, a0 = 45.0, a1 = 105.0, bis = 75.0, v = 124.0;
      final mx = r + 60 * math.cos(_rad(bis)), my = r + 60 * math.sin(_rad(bis));
      const strands = [(-1.0, 30.0, 4.0), (1.0, 46.0, 3.5), (-1.0, 76.0, 3.0), (1.0, 96.0, 3.0)];
      final slice = _wedge(r, r, r, a0, a1, 12);
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -50),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sl-pie',
                child: SizedBox(
                  width: 2 * r,
                  height: 2 * r,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                        left: -12,
                        top: -12,
                        right: -12,
                        bottom: -12,
                        child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.bg, .78, _black)))),
                    Positioned(left: toFixed(mx - 21), top: toFixed(my - 21), child: Part('sl-mark', child: c.mark(size: 42))),
                    Positioned.fill(child: ShapeClip(ClipPoly.px(_wedge(r, r, r, a1, a0 + 360, 48)), child: _pie(c, r))),
                    Positioned(
                      left: r,
                      top: r,
                      width: 0,
                      height: 0,
                      child: Transform.rotate(
                        angle: _rad(bis - 90),
                        child: Stack(clipBehavior: Clip.none, children: [
                          for (var i = 0; i < strands.length; i++)
                            Positioned(
                              left: toFixed(strands[i].$1 * strands[i].$2 * math.sin(math.pi / 6) - strands[i].$3 / 2),
                              top: toFixed(strands[i].$2 * math.cos(math.pi / 6)),
                              width: strands[i].$3,
                              height: v,
                              child: Part('sl-str$i',
                                  origin: Alignment.topCenter,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(strands[i].$3 / 2),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [Color(0xFFFBE3A4), Color(0xFFF7D27C), Color(0xFFFBE3A4)],
                                        stops: [0, .5, 1],
                                      ),
                                    ),
                                  )),
                            ),
                        ]),
                      ),
                    ),
                    Positioned.fill(
                      child: Part('sl-move',
                          // filter: drop-shadow(0 12px 14px rgba(0,0,0,.35))
                          child: DropShadow(y: 12, blur: 14, color: const Color.fromRGBO(0, 0, 0, .35), child: ShapeClip(ClipPoly.px(slice), child: _pie(c, r)))),
                    ),
                  ]),
                )),
            const SizedBox(height: 150),
            Part('sl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
            const SizedBox(height: 10),
            Part('sl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) {
      const v = 124.0, pull = 220, dur = 420;
      final b = _rad(75), vx = v * math.cos(b), vy = v * math.sin(b);
      Tf t(double k) => Tf(x: toFixed(vx * k), y: toFixed(vy * k));
      final drag = Ease.cb(.45, 0, .4, 1);
      return [
        Tk('sl-pie', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        // Pull with drag (the cheese holds), then a tiny recoil when it lets go.
        Tk('sl-move', [Kf(t: t(0), off: 0, ease: drag), Kf(t: t(1.04), off: .78, ease: Ease.out), Kf(t: t(1), off: 1)], dur: dur + 120, ease: Ease.linear, delay: pull),
        for (var i = 0; i < 4; i++)
          Tk(
              'sl-str$i',
              [
                Kf(o: 1, t: const Tf(sy: 0), off: 0, ease: drag),
                Kf(o: 1, t: Tf(sy: toFixed(1.04 - i * .02, 2)), off: .78, ease: Ease.out),
                const Kf(o: 0, t: Tf(sy: .2), off: 1),
              ],
              dur: (dur / .78).round(),
              ease: Ease.linear,
              delay: pull + i * 12),
        Tk('sl-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 460),
        _fadeUp('sl-word', 640, 300, 12),
        _fadeUp('sl-tag', 710, 260, 6),
      ];
    },
  ),

  // 9 — Tracker stages: a four-stage order bar fills in quick steps (Prep,
  // Bake, Box, Out); the last stage lights up as the logo.
  SplashDef(
    id: 'food-tracker-stages',
    cat: 'food',
    sub: 'pizza',
    name: 'Tracker stages',
    line: 'A four-stage order bar fills in quick steps (Prep, Bake, Box, Out); the last stage lights up as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'stages', 'colours'],
    args: const {
      'brand': 'Doughrun',
      'tagline': 'Hot pizza, tracked to your door',
      'mark': 'pin',
      'stages': ['Prep', 'Bake', 'Box', 'Out'],
      'bg': '#fff3e0',
      'ink': '#33190f',
      'accent': '#e2432a',
      'muted': '#9b7b68',
      'sale': '30 min',
      'products': ['food/pizza', 'food/pasta', 'food/fries', 'food/cookies', 'food/pizza', 'food/pasta', 'food/burger'],
      'homeBg': '#fffaf3',
      'homeInk': '#33190f',
    },
    build: (c) {
      final st = _stages(c);
      final n = st.length;
      const w = 268.0;
      double x(int i) => i * w / (n - 1);
      final ring = cmix(c.ink, .18, transparent);
      // The labels' colour animation starts from the raw `muted` arg (fill both).
      final lab0 = c.a.color('muted') ?? c.muted;
      Widget dot(String part, Color fill, {bool inset = false}) => Part(part,
          child: Stack(children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: fill))),
            if (inset) Positioned.fill(child: InsetShadow(color: ring, spread: 3, oval: true)),
          ]));
      // The rail sits at y 30 of the 80 px track.
      const y0 = 30.0;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('tk-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 48, weight: FontWeight.w800))),
            const SizedBox(height: 10),
            Part('tk-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            const SizedBox(height: 56),
            Transform.translate(
              offset: const Offset(-12, 0),
              child: SizedBox(
                width: w,
                height: 80,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                      left: 0,
                      top: y0 - 2,
                      width: w,
                      height: 4,
                      child: Part('tk-rail',
                          origin: Alignment.centerLeft,
                          child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: cmix(c.ink, .14, transparent))))),
                  Positioned(
                      left: 0,
                      top: y0 - 2,
                      width: w,
                      height: 4,
                      child: Part('tk-fill',
                          origin: Alignment.centerLeft, child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(2), color: c.accent)))),
                  for (var i = 0; i < n; i++) ...[
                    if (i < n - 1) ...[
                      Positioned(left: x(i) - 9, top: y0 - 9, width: 18, height: 18, child: dot('tk-dot$i', c.bg, inset: true)),
                      Positioned(left: x(i) - 9, top: y0 - 9, width: 18, height: 18, child: dot('tk-on$i', c.accent)),
                    ] else ...[
                      Positioned(left: x(i) - 9, top: y0 - 9, width: 18, height: 18, child: dot('tk-ghost', c.bg, inset: true)),
                      Positioned(
                        left: x(i) - 34,
                        top: y0 - 34,
                        width: 68,
                        height: 68,
                        child: Part('tk-logo',
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 10, 22, cmix(c.accent, .4, transparent))]),
                              child: c.mark(size: 40, color: c.bg),
                            )),
                      ),
                    ],
                    Positioned(
                      left: x(i) - 40,
                      top: y0 + (i == n - 1 ? 46 : 24),
                      width: 80,
                      child: Part.builder('tk-lab$i',
                          builder: (_, v) => Line(
                              st[i],
                              SplashFonts.grotesk(
                                  size: 13, weight: FontWeight.w700, color: v.color ?? lab0, height: SplashFonts.normalHeight(SplashFace.grotesk, 13), ls: .12),
                              upper: true)),
                    ),
                  ],
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      final n = _stages(c).length, segs = n - 1;
      const start = 140, seg = 150;
      final fk = <Kf>[const Kf(t: Tf(sx: 0), off: 0, ease: Ease.out)];
      for (var i = 1; i <= segs; i++) {
        fk.add(Kf(t: Tf(sx: toFixed(i / segs, 4)), off: toFixed((i - .15) / segs, 4), ease: Ease.linear));
        fk.add(Kf(t: Tf(sx: toFixed(i / segs, 4)), off: toFixed(i / segs, 4), ease: Ease.out));
      }
      fk.removeLast();
      fk[fk.length - 1] = Kf(t: fk.last.t, off: 1, ease: fk.last.ease);
      // at(i) is a half-millisecond value (267.5 ms …), as in the HTML.
      double at(int i) => start + seg * (i - .15);
      final lab0 = c.a.color('muted') ?? c.muted;
      return [
        Tk('tk-rail', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        _show('tk-fill', start, 60),
        Tk('tk-fill', fk, dur: seg * segs, ease: Ease.linear, delay: start),
        Tk('tk-ghost', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 60),
        for (var i = 0; i < segs; i++) Tk('tk-dot$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 40 + i * 30),
        for (var i = 0; i < segs; i++) Tk('tk-on$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: i == 0 ? start : at(i)),
        for (var i = 0; i < n; i++) ...[
          _show('tk-lab$i', 60 + i * 30, 200),
          Tk('tk-lab$i', [Kf(color: lab0), Kf(color: c.ink)], dur: 200, ease: Ease.out, delay: i == 0 ? start : at(i)),
        ],
        Tk('tk-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: at(segs)),
        _fadeUp('tk-word', 640, 300, 12),
        _fadeUp('tk-tag', 700, 260, 6),
      ];
    },
  ),

  // 10 — Dough spin: a flat disc of dough spins up and grows, turning into
  // the finished pizza as it slows; the logo stamps down on top.
  SplashDef(
    id: 'food-dough-spin',
    cat: 'food',
    sub: 'pizza',
    name: 'Dough spin',
    line: 'A raw disc of dough is tossed up from below, spinning flat in the air and stretching wider, then floats; flour puffs off its rim.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Rotolo',
      'tagline': 'Hand-stretched, wood-fired',
      'mark': 'monogram',
      'bg': '#18120f',
      'ink': '#fbefdc',
      'accent': '#e8432f',
      'muted': '#a8968a',
      'products': ['food/pizza', 'food/pasta', 'food/fries', 'food/cookies', 'food/pizza', 'food/pasta', 'food/burger'],
      'homeBg': '#fdf8ef',
      'homeInk': '#22160f',
    },
    build: (c) {
      const r = 150.0;
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 320,
              height: 220,
              child: Stack(clipBehavior: Clip.none, children: [
                // The disc lies flat in the air (its transform comes from the
                // tracks: perspective 600, rotateX 62°); the darker copy under
                // it is the dough's thickness.
                Positioned(
                  left: 160 - r,
                  top: 110 - r,
                  width: 2 * r,
                  height: 2 * r,
                  child: Part('ds-toss',
                      child: Stack(children: [
                        const Positioned.fill(child: Part('ds-under', child: DecoratedBox(decoration: BoxDecoration(color: Color(0xFFB98A4E), shape: BoxShape.circle)))),
                        Positioned.fill(child: Part('ds-dough', child: CustomPaint(painter: _Dough()))),
                      ])),
                ),
                for (var i = 0; i < _dsDust.length; i++)
                  Positioned(
                    left: 160 + _dsDust[i].$1 - 3,
                    top: 110 + _dsDust[i].$2 - 3,
                    width: 6,
                    height: 6,
                    child: Part('ds-d$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle))),
                  ),
              ]),
            ),
            const SizedBox(height: 30),
            Part('ds-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
            const SizedBox(height: 10),
            Part('ds-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      );
    },
    intro: (c) => [
      _show('ds-toss', 0, 150),
      // Tossed: up from below and past its resting height, then back down onto it.
      Tk('ds-toss', const [Kf(t: Tf(y: 170), off: 0, ease: Ease.out), Kf(t: Tf(y: -44), off: .55, ease: Ease.inOut), Kf(t: Tf(y: 0), off: 1)], dur: 780, ease: Ease.linear),
      // Spinning flat (two full turns) and stretching from a small ball of dough.
      Tk('ds-dough', const [Kf(t: Tf(persp: 600, rotX: 62, rot: -720, s: .55)), Kf(t: Tf(persp: 600, rotX: 62))], dur: 880, ease: Ease.cb(.25, .6, .3, 1)),
      Tk('ds-under', const [Kf(t: Tf(y: 10, persp: 600, rotX: 62, s: .55)), Kf(t: Tf(y: 10, persp: 600, rotX: 62))], dur: 880, ease: Ease.cb(.25, .6, .3, 1)),
      // Flour puffs off the rim as it lands, drifting outwards.
      for (var i = 0; i < _dsDust.length; i++)
        Tk('ds-d$i', [Kf(o: 0, t: Tf(x: -_dsDust[i].$1 * .5, y: -_dsDust[i].$2 * .5, s: .4)), Kf(o: i.isOdd ? .5 : .7, t: const Tf())], dur: 380, ease: Ease.out, delay: 420 + i * 24),
      Tk('ds-word', const [Kf(o: 0, t: Tf(s: .94), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 320, ease: Ease.out, delay: 640),
      _fadeUp('ds-tag', 730, 260, 6),
    ],
  ),
];

/// Dough spin's flour specks: where each settles, from the disc's centre (px).
const _dsDust = [(-168.0, -34.0), (-120.0, -70.0), (168.0, -26.0), (124.0, -66.0), (-40.0, -96.0), (52.0, -92.0), (-6.0, 118.0)];

/// `(c.a.stages || ['Prep', 'Bake', 'Box', 'Out']).slice(0, 5)`.
List<String> _stages(SplashCtx c) => (((c.a['stages'] as List?) ?? const ['Prep', 'Bake', 'Box', 'Out']).cast<String>()).take(5).toList();
