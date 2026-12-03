// Food splashes E (variants/food-e.js) — recipes, meal kits, dining, surplus.
// Food photos keep their true colours and are always shown cropped to a
// plate (circle) — never tinted.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/dish.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the food-e.js helpers) ------------------------------------

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// The 390 × 844 phone; [clip] = the HTML's `position:absolute;inset:0;overflow:hidden` wrapper.
Widget _stage(List<Widget> children, {bool clip = true}) => StageBox(children: [
      Positioned.fill(child: clip ? ClipRect(child: Stack(clipBehavior: Clip.none, children: children)) : Stack(clipBehavior: Clip.none, children: children)),
    ]);

/// A full-width row at [top] (`left:0;right:0`), its content centred.
Widget _row(double top, Widget child) => Positioned(left: 0, right: 0, top: top, child: Center(child: child));

/// `.sp-col` with [gap] at [top]: the name over the tagline.
Widget _col(double top, double gap, List<Widget> kids) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
      ]),
    );

Color _rgba(double a) => Color.fromRGBO(0, 0, 0, a);

/// The candle flame: one path filled with an objectBoundingBox radial
/// gradient (cx 50 %, cy 72 %, r 60 % of the path's 24 × 42 box).
class _FlamePaint extends CustomPainter {
  _FlamePaint(this.accent);
  final Color accent;
  static final Path _path = parseSvgPath('M12 0C16 12 24 20 24 30a12 12 0 0 1-24 0C0 20 8 12 12 0Z');
  @override
  void paint(Canvas canvas, Size size) {
    final m = Matrix4.diagonal3Values(24, 42, 1);
    final shader = ui.Gradient.radial(const Offset(.5, .72), .6, [const Color(0xFFFFFAF0), const Color(0xFFFFD98A), accent], const [0, .45, 1], TileMode.clamp, m.storage);
    canvas.drawPath(_path, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_FlamePaint o) => o.accent != accent;
}

/// The rescue paper bag (190 × 200 viewBox): a zig-zag top, the cuff line
/// and two folds (the drop-shadow is put round it).
class _BagPaint extends CustomPainter {
  _BagPaint(this.paper, this.cuff);
  final Color paper, cuff;
  static final Path _body = () {
    final b = StringBuffer('M6 14');
    for (var i = 0; i < 12; i++) {
      b.write('L${6 + (i + .5) * 14.83} ${i.isOdd ? 14 : 8}');
    }
    b.write('L184 14L178 192Q178 198 172 198H18Q12 198 12 192Z');
    return parseSvgPath(b.toString());
  }();
  static final Path _cuff = parseSvgPath('M8 34H182'), _folds = parseSvgPath('M34 36L38 194M156 36L152 194');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_body, Paint()..color = paper);
    Paint line(double w, double o) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = cuff.withValues(alpha: o);
    canvas.drawPath(_cuff, line(2, .7));
    canvas.drawPath(_folds, line(1.5, .45));
  }

  @override
  bool shouldRepaint(_BagPaint o) => o.paper != paper || o.cuff != cuff;
}

/// Knife chop's layout from the brand (`c.chop` in food-e.js).
({List<String> ls, int n, double t, double h, double left, double top, List<double> cuts}) _chop(String brand) {
  final ls = brand.toUpperCase().characters.take(7).toList();
  final n = ls.length;
  // The tiles end 14px apart, so the finished word (n tiles + n − 1 gaps)
  // stays inside the screen's 16px margins.
  final t = math.min(72, ((358 - (n - 1) * 14) / n).floor()).toDouble();
  const h = 92.0, top = 380.0;
  final left = 195 - (n * t) / 2;
  final cuts = n - 1 <= 3
      ? [for (var k = 0; k < n - 1; k++) (k + 1) * t]
      : [for (final j in const [1, 2, 3]) ((j * (n - 1)) / 4 + .5).round() * t];
  return (ls: ls, n: n, t: t, h: h, left: left, top: top, cuts: cuts);
}

const _rbFoodRot = [-6.0, 6.0];

final List<SplashDef> foodE = [
  // ===================== RECIPES ==============================================

  // 1 — Pot boil: a pot lid rattles twice and pops off; the name rises out of
  // the pot with one faint wisp of steam.
  SplashDef(
    id: 'food-pot-boil',
    cat: 'food',
    sub: 'recipes',
    name: 'Pot boil',
    line: 'A pot lid rattles twice and pops off; the name rises out of the pot with one faint wisp of steam.',
    uses: const ['brand', 'tagline', 'colours'],
    build: (c) {
      final rim = cmix(c.accent, .72, _black), lid = cmix(c.ink, .9, c.bg);
      return _stage([
        Positioned.fill(
          child: Part.builder('pb-wisp',
              builder: (_, v) => SvgPaint(
                    shapes: [SvgShape.path('M198 340c-12-14 10-24-2-38s10-26-2-40', stroke: c.ink, width: 3, opacity: .26)],
                    viewBox: const Rect.fromLTWH(0, 0, 390, 844),
                    draw: v.draw,
                  )),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 300,
          height: 124,
          child: ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Part('pb-word', child: Padding(padding: const EdgeInsets.only(bottom: 10), child: Line(c.a.brand, SplashFonts.word(c.ink, size: 64)))),
            ),
          ),
        ),
        _at(
          75,
          420,
          240,
          170,
          Part('pb-pot',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 30,
                  right: 30,
                  top: 146,
                  height: 22,
                  child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .1, transparent), borderRadius: const BorderRadius.all(Radius.elliptical(90, 11)))),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: SvgPaint(
                    width: 240,
                    height: 160,
                    viewBox: const Rect.fromLTWH(0, 0, 240, 160),
                    shapes: [
                      SvgShape.rect(0, 24, 30, 13, rx: 6.5, fill: rim),
                      SvgShape.rect(210, 24, 30, 13, rx: 6.5, fill: rim),
                      SvgShape.path('M24 14H216V108a42 42 0 0 1-42 42H66a42 42 0 0 1-42-42Z', fill: c.accent),
                      const SvgShape.rect(40, 36, 10, 72, rx: 5, fill: _white, opacity: .2),
                      SvgShape.rect(16, 4, 208, 16, rx: 8, fill: rim),
                    ],
                  ),
                ),
              ])),
        ),
        _at(
          75,
          376,
          240,
          52,
          Part('pb-lid',
              child: Part('pb-lid-r',
                  origin: Alignment.bottomCenter,
                  child: SvgPaint(width: 240, height: 52, viewBox: const Rect.fromLTWH(0, 0, 240, 52), shapes: [
                    SvgShape.rect(102, 6, 36, 13, rx: 6.5, fill: lid),
                    SvgShape.path('M24 46C44 14 196 14 216 46Z', fill: lid),
                    SvgShape.rect(12, 42, 216, 9, rx: 4.5, fill: lid),
                  ]))),
        ),
        _row(612, Part('pb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) => [
      Moves.fadeUp('pb-pot', 0, 340, 16),
      Moves.fadeUp('pb-lid', 30, 340, 16),
      // Two rattles, then the lid pops up and away.
      Tk('pb-lid-r', const [
        Kf(t: Tf(), off: 0, ease: Ease.out),
        Kf(t: Tf(y: -7, rot: -3), off: .14, ease: Ease.inOut),
        Kf(t: Tf(), off: .26, ease: Ease.out),
        Kf(t: Tf(y: -9, rot: 3.5), off: .40, ease: Ease.inOut),
        Kf(t: Tf(), off: .52, ease: Ease.out),
        Kf(t: Tf(x: 70, y: -210, rot: 22), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 260),
      Tk('pb-lid-r', const [Kf(o: 1), Kf(o: 0)], dur: 170, ease: Ease.out, delay: 650),
      Tk('pb-word', const [Kf(t: Tf(yp: 1.15)), Kf(t: Tf())], dur: 420, ease: Ease.drawer, delay: 560),
      Moves.draw('pb-wisp', 600, 380, Ease.out),
      Moves.fadeUp('pb-tag', 680, 280, 6),
    ],
  ),

  // 2 — Pan toss: a pan flicks; four dishes arc up out of it and land in a
  // row above the name as the pan drops away.
  SplashDef(
    id: 'food-pan-toss',
    cat: 'food',
    sub: 'recipes',
    name: 'Pan toss',
    line: 'A pan flicks; four dishes arc up out of it and land in a row above the name as the pan drops away.',
    uses: const ['brand', 'tagline', 'products[4]', 'colours'],
    args: const {
      'brand': 'Flipside',
      'tagline': 'Weeknight dinners, sorted',
      'mark': 'bowl',
      'bg': '#123c3a',
      'ink': '#fdf3e3',
      'accent': '#f2a541',
      'muted': '#a9c2bb',
      'products': ['food/salad', 'food/tacos', 'food/pasta', 'food/curry', 'food/noodles', 'food/ramen', 'food/pancakes'],
      'homeBg': '#fbfaf5',
      'homeInk': '#123c3a',
    },
    build: (c) {
      const xs = [78.0, 156.0, 234.0, 312.0];
      final pan = cmix(c.bg, .4, _black);
      return _stage([
        for (var i = 0; i < 4; i++)
          _at(xs[i] - 34, 332, 68, 68,
              Part('pt-x$i', child: Part('pt-y$i', child: Part('pt-r$i', child: c.plate(i, 68, crop: PlateCrop.zoomed, shadow: cssShadow(0, 8, 18, _rgba(.28))))))),
        _at(
          45,
          604,
          300,
          70,
          Part('pt-pan',
              child: Part('pt-pan-r',
                  origin: const Alignment(.92, -.4), // transform-origin 96% 30%
                  child: SvgPaint(width: 300, height: 70, viewBox: const Rect.fromLTWH(0, 0, 300, 70), shapes: [
                    SvgShape.rect(184, 14, 112, 13, rx: 6.5, fill: pan),
                    SvgShape.path('M24 10H196L182 48Q178 58 166 58H54Q42 58 38 48Z', fill: pan),
                    SvgShape.rect(18, 6, 184, 9, rx: 4.5, fill: c.accent),
                  ]))),
        ),
        _col(436, 12, [
          Part('pt-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
          Part('pt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]);
    },
    intro: (c) {
      const xs = [78.0, 156.0, 234.0, 312.0], fromX = 155.0, fromY = 636.0 - 366;
      return [
        // The pan comes in, flicks, then sinks away.
        Tk('pt-pan', const [
          Kf(o: 0, t: Tf(y: 14), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .28),
          Kf(o: 1, t: Tf(), off: .66, ease: Ease.exit),
          Kf(o: 0, t: Tf(y: 28), off: 1),
        ], dur: 860, ease: Ease.linear),
        // `rotate(8deg) translateY(-4px)`: the translate runs in the rotated
        // frame — (4·sin 8°, −4·cos 8°) in the engine's translate-first order.
        Tk('pt-pan-r', const [
          Kf(t: Tf(), off: 0, ease: Ease.out),
          Kf(t: Tf(rot: 8, x: .557, y: -3.961), off: .4, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 150),
        for (var i = 0; i < 4; i++) ...[
          Tk('pt-x$i', [Kf(t: Tf(x: fromX - xs[i])), const Kf(t: Tf())], dur: 480, ease: Ease.cb(.3, .5, .5, 1), delay: 290 + i * 45),
          Tk('pt-x$i', const [Kf(o: 0), Kf(o: 1)], dur: 70, ease: Ease.linear, delay: 290 + i * 45),
          Tk('pt-y$i', [
            Kf(t: const Tf(y: fromY, s: .8), off: 0, ease: Ease.cb(.2, .6, .4, 1)),
            const Kf(t: Tf(y: -34, s: 1), off: .62, ease: Ease.inOut),
            const Kf(t: Tf(), off: 1),
          ], dur: 480, ease: Ease.linear, delay: 290 + i * 45),
          Tk('pt-r$i', [Kf(t: Tf(rot: i.isOdd ? 160 : -160)), const Kf(t: Tf())], dur: 480, ease: Ease.out, delay: 290 + i * 45),
        ],
        Moves.blurIn('pt-word', 600, 360, 10),
        Moves.fadeUp('pt-tag', 680, 280, 6),
      ];
    },
  ),

  // 3 — Knife chop: a cleaver chops a block three times; the pieces spread
  // into letter tiles that spell the name.
  SplashDef(
    id: 'food-knife-chop',
    cat: 'food',
    sub: 'recipes',
    name: 'Knife chop',
    line: 'A cleaver chops a block three times; the pieces spread into letter tiles that spell the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mise', 'tagline': 'Prep less, cook more', 'mark': 'monogram', 'bg': '#f2ede4', 'ink': '#1d1b18', 'accent': '#d6452b', 'muted': '#7a736a', 'homeBg': '#fbf8f2', 'homeInk': '#1d1b18'},
    build: (c) {
      final k = _chop(c.a.brand);
      final steel = cmix(c.ink, .24, _white);
      return _stage([
        _at(195 - 175, k.top + k.h + 8, 350, 14,
            Part('kc-board', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .12, c.bg), borderRadius: BorderRadius.circular(7))))),
        _at(
          k.left,
          k.top,
          k.n * k.t,
          k.h,
          Part('kc-block',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(14)),
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var s = 0; s < k.cuts.length; s++)
                    Positioned(left: k.cuts[s] - 1.5, top: 0, bottom: 0, width: 3, child: Part('kc-s$s', child: ColoredBox(color: c.bg))),
                ]),
              )),
        ),
        _at(
          k.left,
          k.top,
          k.n * k.t,
          k.h,
          Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < k.n; i++)
              _at(
                i * k.t,
                0,
                k.t,
                k.h,
                Part('kc-t$i',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
                        child: Center(child: Part('kc-l$i', child: Line(k.ls[i], SplashFonts.display(size: math.min(50, (k.t * 1.1).floorToDouble()), weight: FontWeight.w600, color: c.bg, height: 1)))),
                      ),
                    )),
              ),
          ]),
        ),
        _at(
          k.left + k.cuts[0] - 35,
          k.top - 150,
          70,
          150,
          Part('kc-knife',
              child: SvgPaint(width: 70, height: 150, viewBox: const Rect.fromLTWH(0, 0, 70, 150), shapes: [
                SvgShape.rect(27, 0, 16, 56, rx: 6, fill: c.ink),
                SvgShape.path('M4 54H66V140Q66 148 58 148H12Q4 148 4 140Z', fill: steel),
                SvgShape.path('M4 142H66', stroke: cmix(c.ink, .3, _white), width: 3, cap: StrokeCap.butt),
                SvgShape.circle(52, 70, 5, fill: c.bg),
              ])),
        ),
        _row(k.top + k.h + 50, Part('kc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) {
      final k = _chop(c.a.brand);
      double cx(int i) => k.cuts[math.min(i, k.cuts.length - 1)] - k.cuts[0];
      const dur = 720, delay = 40;
      const chop = Cubic(.55, 0, .9, .4);
      Kf at(double x, double y, double o, double off, [Curve? ease]) => Kf(t: Tf(x: x, y: y), o: o, off: off, ease: ease);
      const hits = [.22, .46, .70];
      final mid = (k.n - 1) / 2;
      return [
        Moves.fadeIn('kc-board', 0, 260),
        // In, then hands over to the tiles at 600 ms (one animation: fill both).
        Tk('kc-block', const [
          Kf(o: 0, t: Tf(sx: .94), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .36, ease: Ease.linear),
          Kf(o: 1, t: Tf(), off: .91, ease: Ease.linear),
          Kf(o: 0, t: Tf(), off: 1),
        ], dur: 660, ease: Ease.linear),
        Tk('kc-knife', [
          at(cx(0), -90, 0, 0, Ease.out), at(cx(0), -60, 1, .12, chop), at(cx(0), 92, 1, .22, Ease.out),
          at(cx(1), -40, 1, .34, chop), at(cx(1), 92, 1, .46, Ease.out),
          at(cx(2), -40, 1, .58, chop), at(cx(2), 92, 1, .70, Ease.out),
          at(cx(2) + 60, -220, 0, 1),
        ], dur: dur, ease: Ease.linear, delay: delay),
        // Seam delays 192.4 / 365.2 / 538 ms, as in the HTML.
        for (var s = 0; s < k.cuts.length; s++)
          Tk('kc-s$s', const [Kf(o: 0, t: Tf(sy: .4)), Kf(o: 1, t: Tf())], dur: 90, ease: Ease.out, delay: delay + hits[math.min(s, 2)] * dur - 6),
        // The block hands over to the tiles, which spread into the word.
        for (var i = 0; i < k.n; i++) ...[
          Tk('kc-t$i', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.linear, delay: 600),
          Tk('kc-t$i', [const Kf(t: Tf()), Kf(t: Tf(x: (i - mid) * 14))], dur: 360, ease: Ease.out, delay: 600),
        ],
        for (var i = 0; i < k.n; i++) Tk('kc-l$i', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 640 + i * 30),
        Moves.fadeUp('kc-tag', 690, 270, 6),
      ];
    },
  ),

  // 4 — Recipe card: an index card flips over in 3D to show tonight's dish;
  // the logo settles beneath it.
  SplashDef(
    id: 'food-recipe-card',
    cat: 'food',
    sub: 'recipes',
    name: 'Recipe card',
    line: 'An index card flips over in 3D to show tonight\'s dish; the logo settles beneath it.',
    uses: const ['brand', 'mark', 'dish', 'kicker', 'sale', 'products[0]', 'colours'],
    args: const {
      'brand': 'Pantry',
      'tagline': 'Cook something good tonight',
      'mark': 'bowl',
      'bg': '#26344f',
      'ink': '#fff8ec',
      'accent': '#f1b04b',
      'muted': '#a9b3c7',
      'kicker': 'Tonight',
      'dish': 'Lemon garlic pasta',
      'products': ['food/pasta', 'food/curry', 'food/ramen', 'food/pancakes', 'food/salad', 'food/tacos', 'food/noodles'],
      'homeBg': '#fffbf4',
      'homeInk': '#26344f',
    },
    build: (c) {
      final paper = c.a.homeBg, ink = c.a.homeInk, rule = cmix(const Color(0xFF5B86C8), .3, transparent);
      Widget face(Widget child) => DecoratedBox(
            decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(14), boxShadow: [cssShadow(0, 22, 40, _rgba(.28))]),
            child: ClipRRect(borderRadius: BorderRadius.circular(14), child: child),
          );
      final front = face(Stack(children: [
        for (var i = 0; i < 6; i++) Positioned(left: 0, right: 0, top: 62.0 + i * 22, height: 1.5, child: ColoredBox(color: rule)),
        Positioned(left: 0, right: 0, top: 38, height: 2, child: ColoredBox(color: c.accent)),
      ]));
      final back = face(Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Row(children: [
          c.plate(0, 124, crop: PlateCrop.zoomed),
          const SizedBox(width: 18),
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Line((c.a['kicker'] as String?) ?? 'Tonight', SplashFonts.grotesk(size: 11, weight: FontWeight.w700, height: 1, ls: .14, color: cmix(c.accent, .7, _black)),
                  align: TextAlign.left, upper: true),
              const SizedBox(height: 8),
              Text((c.a['dish'] as String?) ?? c.a.categories[0], style: SplashFonts.display(size: 21, weight: FontWeight.w600, height: 1.14, ls: -.01, color: ink)),
              const SizedBox(height: 8),
              Text(c.a.sale ?? '',
                  style: SplashFonts.sans(size: 13, weight: FontWeight.w500, height: SplashFonts.normalHeight(SplashFace.sans, 13), color: ink.withValues(alpha: .6))),
            ]),
          ),
        ]),
      ));
      return _stage(clip: false, [
        _at(
          40,
          262,
          310,
          206,
          Part('rc-card',
              child: Part('rc-lift',
                  child: Part.builder('rc-flip', builder: (_, v) {
                    // backface-visibility: hidden — the face turned to the viewer shows.
                    return SizedBox(width: 310, height: 206, child: Backface(t: v.t, back: Transform.flip(flipX: true, child: back), child: front));
                  }))),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 540,
          child: Part('rc-logo',
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                c.mark(size: 40),
                const SizedBox(width: 12),
                Line(c.a.brand, SplashFonts.word(c.ink, size: 44)),
              ])),
        ),
      ]);
    },
    intro: (c) => [
      Tk('rc-card', const [Kf(o: 0, t: Tf(y: 40, rot: -5)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out),
      Tk('rc-flip', const [Kf(t: Tf(persp: 1100, rotY: 0)), Kf(t: Tf(persp: 1100, rotY: -180))], dur: 540, ease: Ease.inOut, delay: 240),
      Tk('rc-lift', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(s: 1.06), off: .5, ease: Ease.inOut),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 540, ease: Ease.linear, delay: 240),
      Moves.fadeUp('rc-logo', 640, 320, 10),
    ],
  ),

  // ===================== MEAL KITS ============================================

  // 5 — Box unpack: a meal-kit box opens its flaps and four dishes pop out in
  // a staggered arc; the name follows.
  SplashDef(
    id: 'food-box-unpack',
    cat: 'food',
    sub: 'mealkit',
    name: 'Box unpack',
    line: 'A meal-kit box opens its flaps and four dishes pop out in a staggered arc; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'products[4]', 'colours'],
    args: const {'kraft': '#d8a666'},
    build: (c) {
      final k = c.a.color('kraft') ?? const Color(0xFFD8A666), kIn = cmix(k, .76, _black);
      const by = 450.0;
      final pts = _boxPts();
      const flapR = BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6));
      return _stage([
        _at(87, by - 50, 106, 52, Part('bu-fl', origin: Alignment.bottomLeft, child: DecoratedBox(decoration: BoxDecoration(color: kIn, borderRadius: flapR)))),
        _at(197, by - 50, 106, 52, Part('bu-fr', origin: Alignment.bottomRight, child: DecoratedBox(decoration: BoxDecoration(color: kIn, borderRadius: flapR)))),
        for (var i = 0; i < 4; i++) _at(pts[i].$1 - 38, pts[i].$2 - 38, 76, 76, Part('bu-c$i', child: c.plate(i, 76, crop: PlateCrop.zoomed, shadow: cssShadow(0, 10, 22, _rgba(.3))))),
        _at(
          85,
          by,
          220,
          132,
          Part('bu-box',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: k,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                  boxShadow: [cssShadow(0, 18, 30, _rgba(.25))],
                ),
                child: Stack(children: [
                  Positioned(left: 0, right: 0, top: 0, height: 10, child: ColoredBox(color: kIn.withValues(alpha: .55))),
                  Center(child: c.mark(size: 46, color: c.bg)),
                ]),
              )),
        ),
        _col(by + 172, 10, [
          Part('bu-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
          Part('bu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]);
    },
    intro: (c) {
      const by = 450.0, order = [1, 2, 0, 3];
      final pts = _boxPts();
      List<Kf> flap(double rot) => [
            const Kf(o: 0, t: Tf(y: 18, sy: .08), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(sy: .08), off: .45, ease: Ease.pop),
            Kf(o: 1, t: Tf(rot: rot, sy: 1), off: 1),
          ];
      return [
        Moves.fadeUp('bu-box', 0, 320, 18),
        Tk('bu-fl', flap(-30), dur: 640, ease: Ease.linear),
        Tk('bu-fr', flap(30), dur: 640, ease: Ease.linear, delay: 30),
        for (var i = 0; i < 4; i++) ...[
          Tk('bu-c$i', [Kf(t: Tf(x: 195 - pts[i].$1, y: by + 40 - pts[i].$2, s: .8)), const Kf(t: Tf())], dur: 420, ease: Ease.pop, delay: 380 + order.indexOf(i) * 45),
          Tk('bu-c$i', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 380 + order.indexOf(i) * 45),
        ],
        Moves.fadeUp('bu-word', 620, 340, 12),
        Moves.fadeUp('bu-tag', 700, 260, 6),
      ];
    },
  ),

  // 6 — Week strip: seven day chips slide in and each fills with a dish, then
  // the name lands under the week.
  SplashDef(
    id: 'food-week-strip',
    cat: 'food',
    sub: 'mealkit',
    name: 'Week strip',
    line: 'Seven day chips slide in and each fills with a dish, then the name lands under the week.',
    uses: const ['brand', 'tagline', 'days', 'products[7]', 'colours'],
    args: const {
      'brand': 'Sundays',
      'tagline': 'Seven dinners, one box',
      'mark': 'monogram',
      'bg': '#fff1e2',
      'ink': '#2b1d14',
      'accent': '#ef6a3a',
      'muted': '#8a7363',
      'days': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      'sale': '7 meals',
      'products': ['food/curry', 'food/pasta', 'food/salad', 'food/tacos', 'food/noodles', 'food/poke_bowl', 'food/burrito'],
      'homeBg': '#fffaf4',
      'homeInk': '#2b1d14',
    },
    build: (c) {
      final days = _days(c);
      return _stage(clip: false, [
        Positioned(
          left: 0,
          right: 0,
          top: 318,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Part('ws-p$i',
                  child: Container(
                    width: 44,
                    height: 96,
                    padding: const EdgeInsets.fromLTRB(0, 15, 0, 3),
                    decoration: BoxDecoration(color: i == 4 ? c.accent : cmix(c.ink, .07, c.bg), borderRadius: BorderRadius.circular(22)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Line(days[i], SplashFonts.grotesk(size: 14, weight: FontWeight.w700, height: 1, color: i == 4 ? _white : c.muted)),
                      Part('ws-d$i', child: c.plate(i, 38, crop: PlateCrop.zoomed)),
                    ]),
                  )),
            ],
          ]),
        ),
        _col(478, 12, [
          Part('ws-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]);
    },
    intro: (c) {
      final n = _days(c).length;
      return [
        for (var i = 0; i < n; i++) Tk('ws-p$i', const [Kf(o: 0, t: Tf(x: 36)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: i * 35),
        for (var i = 0; i < n; i++) Tk('ws-d$i', const [Kf(o: 0, t: Tf(s: .6, rot: -40)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.pop, delay: 240 + i * 50),
        Moves.fadeUp('ws-word', 620, 340, 12),
        Moves.fadeUp('ws-tag', 700, 260, 6),
      ];
    },
  ),

  // ===================== DINING ===============================================

  // 7 — Logo portal: the logo disc settles and its star draws; on exit the
  // disc opens into a window that grows past the screen and reveals the app.
  SplashDef(
    id: 'food-logo-portal',
    cat: 'food',
    sub: 'dining',
    name: 'Logo portal',
    line: 'The logo disc settles and its star draws; on exit the disc opens into a window that grows past the screen and reveals the app.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'bg': '#8c1c2b', 'ink': '#fff5ec', 'accent': '#fff5ec', 'muted': '#e3b3b6', 'homeBg': '#fbf6f1', 'homeInk': '#2a1013'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      _stage(clip: false, [
        // The ring (`box-shadow: 0 0 0 1400px bg` on a 132 px circle) is
        // `opacity:0` until the exit.
        _at(129, 314, 132, 132,
            Part('lp-ring', hiddenUntilAnimated: true, child: OuterShadow(oval: true, shadows: [BoxShadow(color: c.bg, spreadRadius: 1400)]))),
        _at(
          129,
          314,
          132,
          132,
          Part('lp-disc',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
                child: Center(child: Part.builder('lp-m', builder: (_, v) => c.mark(size: 66, color: c.bg, draw: v.draw))),
              )),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 486,
          child: Part('lp-col',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part('lp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46, weight: FontWeight.w500))),
                const SizedBox(height: 12),
                Part('lp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ])),
        ),
      ]),
    ]),
    intro: (c) => [
      Tk('lp-disc', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Moves.draw('lp-m', 200, 560),
      Moves.blurIn('lp-word', 500, 380, 10),
      Moves.fadeUp('lp-tag', 640, 300, 6),
    ],
    exit: (c) => [
      Tk('__bg', const [Kf(o: 0), Kf(o: 0)], dur: 1, ease: Ease.linear),
      Tk('lp-ring', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 1, t: Tf(s: 15))], dur: 560, ease: Ease.cb(.6, 0, .2, 1)),
      Tk('lp-disc', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: 1.12))], dur: 160, ease: Ease.exit),
      Tk('lp-col', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: 8))], dur: 140, ease: Ease.exit),
      // The first screen underneath settles 1.08 → 1 (`c.home`).
      Tk('__home', const [Kf(t: Tf(s: 1.08)), Kf(t: Tf(s: 1))], dur: 560, ease: Ease.out),
    ],
  ),

  // 8 — Table set: a plate settles onto the table, fork and knife slide in
  // from either side, and the logo appears on the plate.
  SplashDef(
    id: 'food-table-set',
    cat: 'food',
    sub: 'dining',
    name: 'Table set',
    line: 'A plate settles onto the table, fork and knife slide in from either side, and the logo appears on the plate.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Couvert', 'tagline': 'Tables worth dressing for', 'mark': 'monogram', 'bg': '#22362b', 'ink': '#f6efe3', 'accent': '#d9b77a', 'muted': '#a9bba9', 'homeBg': '#faf6f0', 'homeInk': '#1b231e'},
    build: (c) {
      final silver = c.ink;
      const cy = 380.0;
      return _stage([
        _at(70, cy - 115 + 18, 250, 250, Part('ts-shadow', child: RadialGlow(colors: [_rgba(.42), _rgba(0)]))),
        _at(
          80,
          cy - 115,
          230,
          230,
          Part('ts-plate',
              child: DecoratedBox(
                decoration: const BoxDecoration(color: Color(0xFFFBF8F2), shape: BoxShape.circle),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned.fill(
                    left: 30,
                    top: 30,
                    right: 30,
                    bottom: 30,
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _rgba(.05), width: 1.5, strokeAlign: BorderSide.strokeAlignOutside)),
                      child: InsetShadow(color: _rgba(.10), y: 2, blur: 6, oval: true),
                    ),
                  ),
                  Part('ts-mark', child: c.mark(size: 78, color: c.bg)),
                ]),
              )),
        ),
        _at(
          31,
          cy - 105,
          28,
          210,
          Part('ts-fork',
              child: SvgPaint(width: 28, height: 210, viewBox: const Rect.fromLTWH(0, 0, 28, 210), shapes: [
                for (final x in const [2.0, 9.0, 15.6, 22.6]) SvgShape.rect(x, 0, 3.4, 46, rx: 1.7, fill: silver),
                SvgShape.path('M2 42H26V52Q26 66 17.5 71V200Q17.5 208 14 208Q10.5 208 10.5 200V71Q2 66 2 52Z', fill: silver),
              ])),
        ),
        _at(
          333,
          cy - 105,
          28,
          210,
          Part('ts-knife',
              child: SvgPaint(width: 28, height: 210, viewBox: const Rect.fromLTWH(0, 0, 28, 210), shapes: [
                SvgShape.path('M11 0Q25 14 25 64V98H7V10Q7 0 11 0Z', fill: silver),
                SvgShape.rect(8, 94, 13, 114, rx: 6.5, fill: silver),
              ])),
        ),
        _col(cy + 168, 12, [
          Part('ts-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46, weight: FontWeight.w500))),
          Part('ts-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]);
    },
    intro: (c) => [
      Tk('ts-plate', const [Kf(o: 0, t: Tf(y: -46, s: 1.16)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.cb(.2, .7, .2, 1)),
      Tk('ts-shadow', const [Kf(o: 0, t: Tf(s: .7)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 80),
      Tk('ts-fork', const [Kf(o: 0, t: Tf(x: -70)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 300),
      Tk('ts-knife', const [Kf(o: 0, t: Tf(x: 70)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 350),
      Tk('ts-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 470),
      Moves.blurIn('ts-word', 590, 370, 10),
      Moves.fadeUp('ts-tag', 680, 280, 6),
    ],
  ),

  // 9 — Candle light: in the dark a candle lights; its warm glow spreads and
  // reveals the name and tonight's booking time.
  SplashDef(
    id: 'food-candle-light',
    cat: 'food',
    sub: 'dining',
    name: 'Candle light',
    line: 'In the dark a candle lights; its warm glow spreads and reveals the name and tonight\'s booking time.',
    uses: const ['brand', 'categories[0]', 'sale', 'colours'],
    args: const {'brand': 'Vesper', 'tagline': 'Book a table for tonight', 'mark': 'star', 'bg': '#0c0a09', 'ink': '#f6e9d4', 'accent': '#f0a04b', 'muted': '#a8927a', 'homeBg': '#faf6f0', 'homeInk': '#1a1512'},
    build: (c) {
      const fx = 195.0, fy = 500.0; // the wick tip
      const bodyR = BorderRadius.only(topLeft: Radius.circular(5), topRight: Radius.circular(5), bottomLeft: Radius.circular(2), bottomRight: Radius.circular(2));
      final when = '${c.a.categories.isEmpty ? 'Tonight' : c.a.categories[0]} · ${c.a.sale ?? ''}';
      return _stage([
        _at(fx - 380, fy - 380, 760, 760,
            Part('cl-glow', child: RadialGlow(colors: [cmix(c.accent, .4, transparent), cmix(c.accent, .12, transparent), c.accent.withValues(alpha: 0)], stops: const [0, .5, 1]))),
        _at(fx - 17, fy + 10, 34, 150, Part('cl-dark', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .14, c.bg), borderRadius: bodyR)))),
        Positioned.fill(
          child: Part('cl-lit',
              child: Stack(clipBehavior: Clip.none, children: [
                _at(
                    fx - 17,
                    fy + 10,
                    34,
                    150,
                    DecoratedBox(
                        decoration: BoxDecoration(
                      borderRadius: bodyR,
                      gradient: LinearGradient(colors: [cmix(c.ink, .78, c.accent), c.ink, cmix(c.ink, .7, _black)], stops: const [0, .45, 1]),
                    ))),
                _at(fx - 58, fy + 156, 116, 14,
                    DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .55, const Color(0xFF2A1A0C)), borderRadius: BorderRadius.circular(7)))),
              ])),
        ),
        _at(fx - 1.5, fy, 3, 12,
            Part('cl-wick', child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF2A1D14), borderRadius: BorderRadius.circular(2))))),
        _at(fx - 12, fy - 42, 24, 44, Part('cl-flame', origin: Alignment.bottomCenter, child: CustomPaint(painter: _FlamePaint(c.accent), size: const Size(24, 44)))),
        _col(282, 16, [
          Part('cl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 58, weight: FontWeight.w400, ls: -.01))),
          Part('cl-when', child: Line(when, SplashFonts.grotesk(size: 12, weight: FontWeight.w600, height: 1, ls: .18, color: c.accent), upper: true)),
        ]),
      ]);
    },
    intro: (c) => [
      Moves.fadeIn('cl-dark', 0, 260),
      Moves.fadeIn('cl-wick', 40, 220),
      // Lights, one soft dip, settles (never fully off).
      Tk('cl-flame', const [
        Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.06, sy: 1.1), off: .35, ease: Ease.inOut),
        Kf(o: .82, t: Tf(sx: .94, sy: .9), off: .55, ease: Ease.inOut),
        Kf(o: 1, t: Tf(sx: 1.02, sy: 1.04), off: .78, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 680, ease: Ease.linear, delay: 160),
      Tk('cl-glow', const [Kf(o: 0, t: Tf(s: .35)), Kf(o: 1, t: Tf())], dur: 640, ease: Ease.out, delay: 230),
      Moves.fadeIn('cl-lit', 260, 420),
      Moves.blurIn('cl-word', 460, 440, 6, 8),
      Moves.fadeUp('cl-when', 620, 320, 6),
    ],
    wait: (c) => [
      Tk('cl-flame', const [Kf(t: Tf()), Kf(t: Tf(sx: .97, sy: .95)), Kf(t: Tf())], dur: 1600, ease: Ease.inOut, iterations: double.infinity),
    ],
  ),

  // ===================== SURPLUS ==============================================

  // 10 — Rescue bag: a paper bag of food gets a "saved" tick, the impact
  // figure ticks in and the leaf of the logo grows.
  SplashDef(
    id: 'food-rescue-bag',
    cat: 'food',
    sub: 'surplus',
    name: 'Rescue bag',
    line: 'A paper bag of food gets a "saved" tick, the pick-up time ticks in and the leaf of the logo grows.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'products[2]', 'colours'],
    args: const {'paper': '#ead7b8', 'sale': 'Today 18:30'},
    build: (c) {
      final p = c.a.color('paper') ?? const Color(0xFFEAD7B8), cuff = cmix(p, .84, _black);
      final chars = (c.a.sale ?? '').runes.map(String.fromCharCode).toList();
      final figStyle = SplashFonts.grotesk(size: 30, weight: FontWeight.w700, height: 1.1, ls: -.01, color: c.accent);
      final shadow = cssShadow(0, 8, 18, _rgba(.25));
      return _stage([
        _at(104, 244, 96, 96, Part('rb-f0', child: c.plate(0, 96, crop: PlateCrop.zoomed, shadow: shadow))),
        _at(192, 254, 88, 88, Part('rb-f1', child: c.plate(1, 88, crop: PlateCrop.zoomed, shadow: shadow))),
        _at(100, 310, 190, 200, Part('rb-bag', child: DropShadow(y: 16, blur: 22, color: _rgba(.25), child: CustomPaint(painter: _BagPaint(p, cuff), size: const Size(190, 200))))),
        _at(
          250,
          284,
          64,
          64,
          Part('rb-badge',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [shadow]),
                child: Center(
                  child: Part.builder('rb-tick',
                      builder: (_, v) => SvgPaint(
                            width: 32,
                            height: 32,
                            viewBox: const Rect.fromLTWH(0, 0, 32, 32),
                            draw: v.draw,
                            shapes: [SvgShape.path('M8 16.5l5.5 5.5L24.5 10', stroke: c.bg, width: 4)],
                          )),
                ),
              )),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 566,
          child: NameZoom(child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            Part('rb-mark', origin: const Alignment(-.7, .7), child: Part.builder('rb-mp', builder: (_, v) => c.mark(size: 46, draw: v.draw))),
            const SizedBox(width: 12),
            Part('rb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          ])),
        ),
        _col(646, 8, [
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < chars.length; i++) ClipRect(child: Part('rb-c$i', child: Text(chars[i] == ' ' ? ' ' : chars[i], style: figStyle))),
          ]),
          Part('rb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]);
    },
    intro: (c) {
      final n = (c.a.sale ?? '').runes.length;
      return [
        Moves.fadeUp('rb-bag', 0, 340, 18),
        for (var i = 0; i < 2; i++) ...[
          Tk('rb-f$i', [Kf(t: Tf(y: 74, rot: i == 0 ? -14 : 14)), Kf(t: Tf(rot: _rbFoodRot[i]))], dur: 440, ease: Ease.out, delay: 150 + i * 70),
          Moves.fadeIn('rb-f$i', 150 + i * 70, 160),
        ],
        Tk('rb-badge', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 400),
        Moves.draw('rb-tick', 500, 280, Ease.out),
        Moves.fadeUp('rb-word', 500, 340, 10),
        for (var i = 0; i < n; i++) Tk('rb-c$i', const [Kf(t: Tf(yp: 1.05)), Kf(t: Tf())], dur: 260, ease: Ease.out, delay: 560 + i * 16),
        Moves.fadeUp('rb-tag', 680, 260, 6),
        // The leaf grows out of the logo last.
        Tk('rb-mark', const [Kf(o: 0, t: Tf(s: .6, rot: -20)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 540),
        Moves.draw('rb-mp', 540, 440),
      ];
    },
  ),
];

/// Box unpack's four chip centres on an arc of radius 190 about (195, 470).
List<(double, double)> _boxPts() => [
      for (final a in const [-46.0, -16.0, 16.0, 46.0]) (195 + 190 * math.sin(a * math.pi / 180), 450 + 20 - 190 * math.cos(a * math.pi / 180)),
    ];

List<String> _days(SplashCtx c) => ((c.a['days'] as List?) ?? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']).cast<String>().take(7).toList();
