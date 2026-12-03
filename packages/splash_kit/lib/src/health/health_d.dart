// Health splashes D (variants/hlt-d.js) — nutrition, habits, women's health.
// Calm category: no bounce. Food is shown as food (true colours, circle-cropped).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/dish.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the hlt-d.js helpers) ------------------------------------

const _white = Color(0xFFFFFFFF);

/// `stack(c, p, obj, {size, font, gap})`: the object above the name and the
/// tagline, one centred column whose centre sits 18 px above the middle
/// (`.sp-center` with `padding-bottom: 36px`).
Widget _stack(SplashCtx c, String p, Widget obj, {double size = 48, SplashFace face = SplashFace.display, double gap = 28}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return Padding(
    padding: const EdgeInsets.only(bottom: 36),
    child: Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        obj,
        SizedBox(height: gap),
        Part('$p-word', child: Line(c.a.brand, style)),
        const SizedBox(height: 10),
        Part('$p-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
  );
}

/// `nameIn(c, p, d)`: the name blurs in, the tagline rises 60 ms after.
List<Tk> _nameIn(String p, [num d = 640]) => [
      Moves.blurIn('$p-word', d, 340, 10),
      Moves.fadeUp('$p-tag', d + 60, 280, 6),
    ];

/// `pol(cx, cy, r, deg)`: a point on a circle, clockwise from 12 o'clock
/// (toFixed(2), as the HTML).
(double, double) _pol(double cx, double cy, double r, double deg) {
  final t = deg * math.pi / 180;
  return (toFixed(cx + r * math.sin(t), 2), toFixed(cy - r * math.cos(t), 2));
}

/// A CSS `transform-origin` in an SVG's user units, as an [Alignment] on the
/// widget the SVG is painted in (viewBox [vb] meet-fitted into [box]).
Alignment _svgOrigin(Size box, Rect vb, double x, double y) => svgOrigin(box, vb, x, y);

Widget _circle(Color color, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow));

/// Cycle ring: today's day from `sale` (1–28, default 14).
int _cycleDay(SplashCtx c) {
  final dm = RegExp(r'(\d+)').firstMatch(c.a.sale ?? '');
  return (int.tryParse(dm?.group(1) ?? '') ?? 14).clamp(1, 28);
}

/// Cycle ring: a day's phase colour, label and burst group.
(Color, String, int) _cyclePhase(SplashCtx c, int d) => d <= 5
    ? (const Color(0xFFF0907F), 'Period', 0)
    : d <= 13
        ? (const Color(0xFF90D2AD), 'Follicular', 1)
        : d <= 16
            ? (c.accent, 'Ovulation', 2)
            : (const Color(0xFFB4A6F2), 'Luteal', 3);

/// Cycle ring: the 27 small beads (today is its own bead) on a 96 px ring in
/// a 232 box, today at 12 o'clock; dx/dy point back to the centre.
List<({int i, double x, double y, double dx, double dy, int g})> _cycleBeads(SplashCtx c) {
  final day = _cycleDay(c);
  const st = 360 / 28, cc = 116.0, r = 96.0;
  return [
    for (var i = 0; i < 28; i++)
      if (i != day - 1)
        () {
          final (x, y) = _pol(cc, cc, r, (i - (day - 1)) * st);
          return (i: i, x: x, y: y, dx: toFixed(cc - x, 2), dy: toFixed(cc - y, 2), g: _cyclePhase(c, i + 1).$3);
        }(),
  ];
}

/// hlt-d.js `POS`: food photo crops (dish centre, zoom) — differ from the
/// food set's table, so they are kept here.
const Map<String, PlateCropCover> _pos = {
  'salad': PlateCropCover(pos: Offset(.5, .5), zoom: 1.4),
  'poke_bowl': PlateCropCover(pos: Offset(.5, .51), zoom: 1.42),
  'smoothie': PlateCropCover(pos: Offset(.5, .5), zoom: 1.2),
  'avocado_toast': PlateCropCover(pos: Offset(.5, .5), zoom: 1.2),
};

/// `photo(src)` in a round box of [size]: cover at its object-position,
/// scaled by its zoom, clipped to the circle.
Widget _photo(SplashCtx c, int i, double size) {
  final id = c.a.hasAppImages ? null : RegExp(r'([a-z_]+)\.webp$').firstMatch(c.a.img(i))?.group(1);
  return c.plate(i, size, crop: _pos[id] ?? const PlateCropCover());
}

final List<SplashDef> healthD = [
  // ===================== NUTRITION ============================================

  // 1 — Macro plate
  SplashDef(
    id: 'hlt-macro-plate',
    cat: 'health',
    sub: 'nutrition',
    name: 'Macro plate',
    line: 'A plate sets down and three macro wedges fill it clockwise, each label ticking in; the name settles below.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {'brand': 'Platewise', 'tagline': 'Balanced meals, made simple', 'mark': 'leaf', 'bg': '#e9f0e8', 'ink': '#1c2a20', 'accent': '#d8613a', 'categories': ['Protein', 'Carbs', 'Fats', 'Fibre'], 'homeBg': '#f7faf6', 'homeInk': '#1c2a20'},
    build: (c) {
      const fr = [.34, .41, .25];
      final cols = [c.accent, const Color(0xFFE3AD3C), const Color(0xFF6C9D6A)];
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      final starts = <double>[];
      var s = 0.0;
      for (final f in fr) {
        starts.add(s);
        s += f;
      }
      final words = c.a.categories.take(3).toList();
      final obj = Column(mainAxisSize: MainAxisSize.min, children: [
        Part(
          'mp-plate',
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _circle(_white, shadow: [cssShadow(0, 14, 30, cmix(c.ink, .14, transparent))])),
              Positioned.fill(child: InsetShadow(color: cmix(c.ink, .04, _white), spread: 10, oval: true)),
              // Each wedge is a circle r 35 stroked 70 wide (a disc), turned
              // to start at its share; its dash grows from 0 to its fraction.
              for (var i = 0; i < 3; i++)
                Positioned.fill(
                  child: Part.builder('mp-seg$i',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                            SvgShape.ellipse(100, 100, 35, 35, rot: -90 + starts[i] * 360, stroke: cols[i], width: 70, cap: StrokeCap.butt),
                          ])),
                ),
              for (var i = 0; i < 3; i++)
                Positioned.fill(
                  child: Part('mp-sep$i', child: Builder(builder: (_) {
                    final (x, y) = _pol(100, 100, 71, starts[i] * 360);
                    return SvgPaint(viewBox: vb, shapes: [SvgShape.path('M100 100L$x $y', stroke: _white, width: 3)]);
                  })),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < words.length; i++) ...[
            if (i > 0) const SizedBox(width: 18),
            Part(
              'mp-lab$i',
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
                SizedBox.square(dimension: 9, child: _circle(cols[i])),
                const SizedBox(width: 6),
                Line(words[i], SplashFonts.sans(size: 13, weight: FontWeight.w500, color: c.ink, height: 1)),
              ]),
            ),
          ],
        ]),
      ]);
      return _stack(c, 'mp', obj, size: 48);
    },
    intro: (c) {
      const fr = [.34, .41, .25];
      final t = [(120, 170, Ease.linear), (290, 200, Ease.linear), (490, 170, Ease.out)];
      return [
        Tk('mp-plate', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        // strokeDashoffset f → 0 with dasharray "f 1": the shown arc grows 0 → f.
        for (var i = 0; i < 3; i++) Tk('mp-seg$i', [const Kf(draw: 0), Kf(draw: fr[i])], dur: t[i].$2, ease: t[i].$3, delay: t[i].$1),
        for (var i = 0; i < 3; i++) Moves.fadeIn('mp-sep$i', t[i].$1, 120),
        for (var i = 0; i < 3; i++) Moves.fadeUp('mp-lab$i', t[i].$1 + 40, 260, 6),
        ..._nameIn('mp', 640),
      ];
    },
  ),

  // 2 — Leaf sprout
  SplashDef(
    id: 'hlt-leaf-sprout',
    cat: 'health',
    sub: 'nutrition',
    name: 'Leaf sprout',
    line: 'A stem grows up from the soil line, two leaves unfold off it, and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sproutly', 'tagline': 'Eat a little greener', 'mark': 'leaf', 'bg': '#133b2b', 'ink': '#f0f6ea', 'accent': '#a6d86e', 'categories': ['Plants', 'Recipes', 'Plans', 'Pantry'], 'homeBg': '#f5faf1', 'homeInk': '#133b2b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 170), box = Size(196, 208);
      Widget layer(String name, List<SvgShape> shapes, {Alignment origin = Alignment.center}) =>
          Positioned.fill(child: Part(name, origin: origin, child: SvgPaint(viewBox: vb, shapes: shapes)));
      final vein = c.bg;
      final obj = SizedBox(
        width: box.width,
        height: box.height,
        child: Stack(clipBehavior: Clip.none, children: [
          layer('ls-soil', [SvgShape.path('M44 164H116', stroke: cmix(c.accent, .45, c.bg), width: 4)], origin: _svgOrigin(box, vb, 80, 164)),
          Positioned.fill(
            child: Part.builder('ls-stem',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M80 162C80 132 76 104 80 52', stroke: c.accent, width: 5)])),
          ),
          layer('ls-l', [
            SvgShape.path('M79 118C62 96 36 92 18 98C28 122 56 132 79 118Z', fill: c.accent),
            SvgShape.path('M76 116C60 108 44 104 30 103', stroke: vein, width: 2, opacity: .35),
          ], origin: _svgOrigin(box, vb, 79, 118)),
          layer('ls-r', [
            SvgShape.path('M79 86C96 64 122 60 142 66C132 90 104 100 79 86Z', fill: c.accent),
            SvgShape.path('M82 84C98 76 114 72 128 71', stroke: vein, width: 2, opacity: .35),
          ], origin: _svgOrigin(box, vb, 79, 86)),
        ]),
      );
      return _stack(c, 'ls', obj, size: 54, gap: 26);
    },
    intro: (c) => [
      Tk('ls-soil', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      Moves.draw('ls-stem', 80, 420, Ease.out),
      Tk('ls-l', const [Kf(o: 0, t: Tf(rot: 58, s: .8)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 260),
      Tk('ls-r', const [Kf(o: 0, t: Tf(rot: -58, s: .8)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 380),
      ..._nameIn('ls', 620),
    ],
  ),

  // 3 — Calorie ring
  SplashDef(
    id: 'hlt-calorie-ring',
    cat: 'health',
    sub: 'nutrition',
    name: 'Calorie ring',
    line: 'A ring sweeps most of the way round toward the day\'s goal while the logo draws inside it; the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Dayplate', 'tagline': 'Fuel your day, your way', 'mark': 'spark', 'sale': '1,950 kcal', 'bg': '#10263a', 'ink': '#f2f7fb', 'accent': '#ffb547', 'categories': ['Breakfast', 'Lunch', 'Dinner', 'Snacks'], 'homeBg': '#f6f9fc', 'homeInk': '#10263a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      final obj = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          // An SVG element's transform-origin is 0 0 (no CSS box): the track
          // scales toward the svg's top-left corner, as in Chrome.
          Positioned.fill(
            child: Part('cr-track',
                origin: Alignment.topLeft,
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(100, 100, 86, stroke: cmix(c.ink, .13, c.bg), width: 14)])),
          ),
          // opacity=".7" is overridden by its fade-in (ends at 1, as in Chrome).
          Positioned.fill(child: Part('cr-goal', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(100, 14, 3, fill: c.ink)]))),
          Positioned.fill(
            child: Part.builder('cr-prog',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.ellipse(100, 100, 86, 86, rot: -90, stroke: c.accent, width: 14)])),
          ),
          Positioned.fill(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part.builder('cr-mark', builder: (_, v) => c.mark(size: 52, color: c.ink, draw: v.draw)),
                const SizedBox(height: 8),
                Part('cr-sale', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 14, weight: FontWeight.w600, color: c.accent, height: 1, ls: .01))),
              ]),
            ),
          ),
        ]),
      );
      return _stack(c, 'cr', obj, size: 52);
    },
    intro: (c) => [
      Tk('cr-track', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Moves.fadeIn('cr-goal', 60, 240),
      // dash '1 1' offset 1 → .18 (engine.js: '1 2' from 1.02): drawn −.02 → .82.
      Tk('cr-prog', const [Kf(draw: -.02), Kf(draw: .82)], dur: 640, ease: Ease.inOut, delay: 100),
      Moves.draw('cr-mark', 220, 480, Ease.out),
      Moves.fadeUp('cr-sale', 460, 280, 6),
      ..._nameIn('cr', 640),
    ],
  ),

  // 4 — Bowl build
  SplashDef(
    id: 'hlt-bowl-build',
    cat: 'health',
    sub: 'nutrition',
    name: 'Bowl build',
    line: 'A poke bowl is assembled in three wedges that slide in from round the plate; the name follows.',
    uses: const ['brand', 'tagline', 'products[1]', 'colours'],
    args: const {'brand': 'Bowlful', 'tagline': 'Build a better bowl', 'mark': 'bowl', 'bg': '#fbe8da', 'ink': '#3b1f13', 'accent': '#e0663a', 'products': ['food/poke_bowl', 'food/salad', 'food/smoothie', 'food/avocado_toast'], 'categories': ['Bowls', 'Greens', 'Grains', 'Toppings'], 'homeBg': '#fffaf5', 'homeInk': '#3b1f13'},
    build: (c) {
      const d = 212.0;
      (double, double) pt(double deg) {
        final t = deg * math.pi / 180;
        return (toFixed(50 + 75 * math.sin(t), 2) / 100, toFixed(50 - 75 * math.cos(t), 2) / 100);
      }

      final obj = SizedBox.square(
        dimension: d + 24,
        child: Part(
          'bb-plate',
          child: DecoratedBox(
            decoration: BoxDecoration(color: _white, shape: BoxShape.circle, boxShadow: [cssShadow(0, 16, 34, cmix(c.ink, .16, transparent))]),
            child: Center(
              child: SizedBox.square(
                dimension: d,
                child: Stack(children: [
                  Positioned.fill(child: Part('bb-full', child: _photo(c, 0, d))),
                  for (var k = 0; k < 3; k++)
                    Positioned.fill(
                      child: Part('bb-w$k', child: Builder(builder: (_) {
                        final a = k * 120.0 - 30;
                        return ShapeClip(ClipPoly.pct([(.5, .5), pt(a), pt(a + 60), pt(a + 120)]), child: _photo(c, 0, d));
                      })),
                    ),
                ]),
              ),
            ),
          ),
        ),
      );
      return _stack(c, 'bb', obj, size: 50);
    },
    intro: (c) => [
      Tk('bb-plate', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      for (var i = 0; i < 3; i++)
        () {
          // data-m = a + 60: 30°, 150°, 270°; the offset is toFixed(1).
          final m = (i * 120 + 30) * math.pi / 180;
          return Tk('bb-w$i', [Kf(o: 0, t: Tf(x: toFixed(22 * math.sin(m)), y: toFixed(-22 * math.cos(m)))), const Kf(o: 1, t: Tf())],
              dur: 360, ease: Ease.out, delay: 90 + i * 130);
        }(),
      // A whole photo under the wedges closes their hairline seams.
      Moves.fadeIn('bb-full', 660, 100),
      ..._nameIn('bb', 640),
    ],
  ),

  // 5 — Scan line
  SplashDef(
    id: 'hlt-scan-line',
    cat: 'health',
    sub: 'nutrition',
    name: 'Scan line',
    line: 'Viewfinder corners draw, one scan line sweeps down revealing the mark, a tick confirms it, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Labelwise', 'tagline': 'Know what is on your plate', 'mark': 'bowl', 'bg': '#101a20', 'ink': '#eaf7f2', 'accent': '#6fe0a8', 'categories': ['Scan', 'Meals', 'Insights', 'Pantry'], 'homeBg': '#f4faf7', 'homeInk': '#101a20'},
    build: (c) {
      const b = 168.0, k = 26;
      const corners = [
        'M2 ${k}V10a8 8 0 0 1 8-8h${k - 8}',
        'M${b - k} 2h${k - 8}a8 8 0 0 1 8 8v${k - 8}',
        'M${b - 2} ${b - k}v${k - 8}a8 8 0 0 1-8 8h-${k - 8}',
        'M$k ${b - 2}h-${k - 8}a8 8 0 0 1-8-8v-${k - 8}',
      ];
      final obj = SizedBox.square(
        dimension: b,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('sl-c',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, b, b),
                      draw: v.draw,
                      shapes: [for (final d in corners) SvgShape.path(d, stroke: c.ink, width: 4, opacity: .6)],
                    )),
          ),
          Positioned.fill(child: Part('sl-mark', child: Center(child: c.mark(size: 84, color: c.ink)))),
          Positioned(
            left: 14,
            right: 14,
            top: 0,
            bottom: 0,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: -40,
                  height: 42,
                  child: Part(
                    'sl-scan',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 40,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [c.accent.withValues(alpha: 0), cmix(c.accent, .26, transparent)],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2), boxShadow: [cssShadow(0, 0, 10, c.accent)]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
          // left 66, bottom −18: a 36 px disc from y 150.
          Positioned(
            left: 66,
            top: b + 18 - 36,
            width: 36,
            height: 36,
            child: Part(
              'sl-tick',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 0, 0, c.bg, spread: 5)]),
                child: Center(
                  child: Part.builder('sl-chk',
                      builder: (_, v) => SvgPaint(
                            viewBox: const Rect.fromLTWH(0, 0, 24, 24),
                            width: 20,
                            height: 20,
                            draw: v.draw,
                            shapes: [SvgShape.path('M5 12.5l4.5 4.5L19 7.5', stroke: c.bg, width: 3)],
                          )),
                ),
              ),
            ),
          ),
        ]),
      );
      return _stack(c, 'sl', obj, size: 46, face: SplashFace.grotesk, gap: 42);
    },
    intro: (c) {
      const sweep = 480, t0 = 140;
      return [
        Moves.draw('sl-c', 0, 320, Ease.out),
        Tk('sl-scan', const [Kf(t: Tf()), Kf(t: Tf(y: 168))], dur: sweep, ease: Ease.inOut, delay: t0),
        Tk('sl-scan', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .2),
          Kf(o: 1, off: .78, ease: Ease.out),
          Kf(o: 0, off: 1),
        ], dur: sweep, ease: Ease.linear, delay: t0),
        Tk('sl-mark', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: sweep, ease: Ease.inOut, delay: t0),
        Tk('sl-tick', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 600),
        Moves.draw('sl-chk', 660, 220, Ease.out),
        ..._nameIn('sl', 640),
      ];
    },
  ),

  // ===================== HABITS ===============================================

  // 6 — Water fill
  SplashDef(
    id: 'hlt-water-fill',
    cat: 'health',
    sub: 'habits',
    name: 'Water fill',
    line: 'A glass draws itself and water rises inside it, its surface a gentle moving wave; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sipwell', 'tagline': 'One glass at a time', 'mark': 'wave', 'bg': '#0f3550', 'ink': '#eef8ff', 'accent': '#5ccbf2', 'categories': ['Water', 'Walk', 'Read', 'Stretch'], 'homeBg': '#f3f9fd', 'homeInk': '#0f3550'},
    build: (c) {
      var wave = 'M0 12';
      for (var x = 0; x < 240; x += 60) {
        wave += 'Q${x + 15} 4 ${x + 30} 12T${x + 60} 12';
      }
      wave += 'V220H0Z';
      const vb = Rect.fromLTWH(0, 0, 124, 164);
      final obj = SizedBox(
        width: 124,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: ShapeClip(
              ClipPoly.px(const [(9, 6), (115, 6), (102, 157), (22, 157)]),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 44,
                  width: 124,
                  height: 130,
                  child: Part(
                    'wf-rise',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        width: 240,
                        height: 220,
                        child: Part('wf-wave', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 220), shapes: [SvgShape.path(wave, fill: c.accent)])),
                      ),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('wf-glass',
                builder: (_, v) => SvgPaint(
                      viewBox: vb,
                      draw: v.draw,
                      shapes: [SvgShape.path('M6 4L20 152Q21 160 29 160H95Q103 160 104 152L118 4', stroke: c.ink, width: 4)],
                    )),
          ),
          const Positioned.fill(child: Part('wf-shine', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M22 22L30 128', stroke: _white, width: 5, opacity: .35)]))),
        ]),
      );
      return _stack(c, 'wf', obj, size: 52);
    },
    intro: (c) => [
      Moves.draw('wf-glass', 0, 420, Ease.out),
      Tk('wf-rise', const [Kf(t: Tf(y: 124)), Kf(t: Tf())], dur: 700, ease: Ease.out, delay: 120),
      Tk('wf-wave', const [Kf(t: Tf()), Kf(t: Tf(x: -60))], dur: 880, ease: Ease.linear, delay: 120),
      Moves.fadeIn('wf-shine', 420, 300),
      ..._nameIn('wf', 620),
    ],
    wait: (c) => [
      Tk('wf-wave', const [Kf(t: Tf()), Kf(t: Tf(x: -60))], dur: 1500, ease: Ease.linear, iterations: double.infinity),
    ],
  ),

  // 7 — Streak flame
  SplashDef(
    id: 'hlt-streak-flame',
    cat: 'health',
    sub: 'habits',
    name: 'Streak flame',
    line: 'A flame grows from its base, the streak count ticks over to today, and the name settles below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Emberly', 'tagline': 'Keep the streak going', 'mark': 'spark', 'sale': 'Day 21', 'bg': '#1c1311', 'ink': '#fff3e8', 'accent': '#ff8a3d', 'categories': ['Walk', 'Water', 'Journal', 'Sleep'], 'homeBg': '#fff9f4', 'homeInk': '#1c1311'},
    build: (c) {
      final m = RegExp(r'^(\D*?)\s*(\d+)(.*)$').firstMatch(c.a.sale ?? 'Day 1');
      final pre = m?.group(1) ?? 'Day', num = m?.group(2) ?? '1', post = m?.group(3) ?? '';
      final n = int.parse(num), prev = math.max(0, n - 1).toString().padLeft('$n'.length, '0');
      const vb = Rect.fromLTWH(0, 0, 112, 140), box = Size(112, 140);
      final style = SplashFonts.grotesk(size: 20, weight: FontWeight.w600, color: c.accent, height: 24 / 20);
      final obj = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 112,
          height: 140,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('sf-outer',
                  origin: _svgOrigin(box, vb, 56, 136),
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M56 4C64 32 98 52 98 92A42 42 0 0 1 14 92C14 66 30 54 34 36C40 50 44 56 51 60C48 40 50 22 56 4Z', fill: c.accent),
                  ])),
            ),
            Positioned.fill(
              child: Part('sf-inner',
                  origin: _svgOrigin(box, vb, 56, 134),
                  child: const SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M56 62C63 76 78 88 78 106A22 22 0 0 1 34 106C34 94 42 86 46 78C50 84 52 86 55 87C53 78 53 70 56 62Z', fill: Color(0xFFFFD36E)),
                  ])),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        Part(
          'sf-day',
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
            Line(pre, style),
            const SizedBox(width: 7),
            // The two 24 px lines in a 24 px window (overflow: hidden).
            RollWindow(
              height: 24,
              child: Part(
                'sf-col',
                child: Column(mainAxisSize: MainAxisSize.min, children: [Line(prev, style), Line('$n$post', style)]),
              ),
            ),
          ]),
        ),
      ]);
      return _stack(c, 'sf', obj, size: 50);
    },
    intro: (c) => [
      Tk('sf-outer', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out),
      Tk('sf-inner', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 150),
      Moves.fadeUp('sf-day', 340, 280, 8),
      Tk('sf-col', const [Kf(t: Tf()), Kf(t: Tf(y: -24))], dur: 320, ease: Ease.drawer, delay: 520),
      ..._nameIn('sf', 640),
    ],
    wait: (c) => [
      Tk('sf-inner', const [
        Kf(t: Tf(), off: 0, ease: Ease.inOut),
        Kf(t: Tf(sx: 1.03, sy: .97), off: .5, ease: Ease.inOut),
        Kf(t: Tf(), off: 1),
      ], dur: 1600, ease: Ease.linear, iterations: double.infinity),
    ],
  ),

  // 8 — Habit grid
  SplashDef(
    id: 'hlt-habit-grid',
    cat: 'health',
    sub: 'habits',
    name: 'Habit grid',
    line: 'A week of seven dots fills left to right, today gets a tick, and the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Steady', 'tagline': 'Show up, every day', 'mark': 'check', 'bg': '#f3f1ff', 'ink': '#20194a', 'accent': '#6a4cf5', 'categories': ['Water', 'Walk', 'Read', 'Stretch'], 'homeBg': '#fbfaff', 'homeInk': '#20194a'},
    build: (c) {
      const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      final obj = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Part(
              'hg-tr$i',
              child: SizedBox.square(
                dimension: 32,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: InsetShadow(color: cmix(c.accent, .26, c.bg), spread: 2, oval: true)),
                  Positioned.fill(child: Part('hg-dot$i', child: _circle(c.accent))),
                  if (i == 6)
                    Positioned.fill(
                      child: Part.builder('hg-chk',
                          builder: (_, v) => SvgPaint(
                                viewBox: const Rect.fromLTWH(0, 0, 32, 32),
                                draw: v.draw,
                                shapes: const [SvgShape.path('M10 16.5l4 4 8-9', stroke: _white, width: 3)],
                              )),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            Part('hg-d$i', child: Line(days[i], SplashFonts.sans(size: 12, weight: FontWeight.w500, color: c.muted, height: 1))),
          ]),
        ],
      ]);
      return _stack(c, 'hg', obj, size: 52, gap: 34);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) Tk('hg-tr$i', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: i * 16),
      for (var i = 0; i < 7; i++) Moves.fadeIn('hg-d$i', 40 + i * 16, 260),
      for (var i = 0; i < 7; i++) Tk('hg-dot$i', const [Kf(o: 0, t: Tf(s: .55)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 170 + i * 66),
      Moves.draw('hg-chk', 640, 220, Ease.out),
      ..._nameIn('hg', 640),
    ],
  ),

  // 9 — Check cascade
  SplashDef(
    id: 'hlt-check-cascade',
    cat: 'health',
    sub: 'habits',
    name: 'Check cascade',
    line: 'A small card of three habits ticks off one after another; the name settles below.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {'brand': 'Morrow', 'tagline': 'Three small things a day', 'mark': 'check', 'bg': '#fff7ea', 'ink': '#2a2015', 'accent': '#2a9466', 'categories': ['Drink water', 'Morning walk', 'Read 10 pages', 'Stretch'], 'homeBg': '#fffbf4', 'homeInk': '#2a2015'},
    build: (c) {
      final rows = c.a.categories.take(3).toList();
      final obj = Part(
        'cc-card',
        child: Container(
          width: 232,
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 24),
          decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 14, 34, cmix(c.ink, .10, transparent))]),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              Part(
                'cc-row$i',
                child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  SizedBox.square(
                    dimension: 26,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: InsetShadow(color: cmix(c.ink, .22, _white), spread: 2, radius: 8)),
                      Positioned.fill(
                        child: Part('cc-fill$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(8)))),
                      ),
                      Positioned.fill(
                        child: Part.builder('cc-chk$i',
                            builder: (_, v) => SvgPaint(
                                  viewBox: const Rect.fromLTWH(0, 0, 26, 26),
                                  draw: v.draw,
                                  shapes: const [SvgShape.path('M7.5 13.5l3.6 3.6 7.4-8', stroke: _white, width: 2.8)],
                                )),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Line(rows[i], SplashFonts.sans(size: 16, weight: FontWeight.w500, color: c.ink, height: 1), align: TextAlign.left),
                ]),
              ),
            ],
          ]),
        ),
      );
      return _stack(c, 'cc', obj, size: 52);
    },
    intro: (c) {
      const at = [200, 350, 500];
      return [
        Tk('cc-card', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        for (var i = 0; i < 3; i++) Moves.fadeIn('cc-row$i', 60 + i * 40, 260),
        for (var i = 0; i < 3; i++) Tk('cc-fill$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: at[i]),
        for (var i = 0; i < 3; i++) Moves.draw('cc-chk$i', at[i] + 60, 220, Ease.out),
        ..._nameIn('cc', 640),
      ];
    },
  ),

  // ===================== WOMEN'S HEALTH =======================================

  // 10 — Cycle ring
  SplashDef(
    id: 'hlt-cycle-ring',
    cat: 'health',
    sub: 'womens',
    name: 'Cycle ring',
    line: 'Twenty-eight beads spring out of the centre in four phase groups and close into a ring; today\'s bead swells at the top, then the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Wren', 'tagline': 'Your cycle, understood', 'mark': 'knot', 'sale': 'Day 14', 'bg': '#251d38', 'ink': '#f7f1fb', 'accent': '#f4b183', 'categories': ['Cycle', 'Symptoms', 'Mood', 'Insights'], 'homeBg': '#fbf8fd', 'homeInk': '#251d38'},
    build: (c) {
      final day = _cycleDay(c);
      final ph = _cyclePhase(c, day);
      final obj = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: 232,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final b in _cycleBeads(c))
              Positioned(
                left: b.x - 6,
                top: b.y - 6,
                width: 12,
                height: 12,
                child: Part('cy-b${b.i}', child: _circle(_cyclePhase(c, b.i + 1).$1)),
              ),
            Positioned(
              left: 104,
              top: 8,
              width: 24,
              height: 24,
              child: Part('cy-now', child: _circle(ph.$1, shadow: [BoxShadow(color: c.bg, spreadRadius: 3)])),
            ),
            Positioned(left: 112, top: -14, width: 8, height: 8, child: Part('cy-mark', child: _circle(c.ink))),
          ]),
        ),
        const SizedBox(height: 22),
        Part('cy-pill',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: c.muted, width: 1)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox.square(dimension: 8, child: _circle(ph.$1)),
                const SizedBox(width: 8),
                Line(c.a.sale ?? 'Day $day', SplashFonts.grotesk(size: 14, weight: FontWeight.w600, color: c.ink, height: 1)),
                const SizedBox(width: 8),
                Line(ph.$2, SplashFonts.sans(size: 13, color: c.muted, height: 1)),
              ]),
            )),
      ]);
      return _stack(c, 'cy', obj, size: 54, gap: 26);
    },
    intro: (c) => [
      // Each phase group springs out of the centre together, 110 ms apart.
      for (final b in _cycleBeads(c))
        Tk('cy-b${b.i}', [Kf(o: 0, t: Tf(x: b.dx * .8, y: b.dy * .8, s: .4)), const Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 30 + b.g * 110),
      Tk('cy-now', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 470),
      Tk('cy-mark', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 560),
      Moves.fadeUp('cy-pill', 500, 320, 8),
      ..._nameIn('cy', 640),
    ],
  ),
];
