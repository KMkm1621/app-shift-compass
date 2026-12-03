// Travel splashes B (variants/trv-b.js) — hotel stays, home rentals and trip
// planning. Travel tone: calm and short travel distances (no big sweeps), no
// prices, no real marks; everything is drawn flat.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the trv-b.js helpers) -------------------------------------

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// trv-b.js `draw(c, el, delay, dur, ease = E.inOut)`.
Tk _draw(String p, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(p, delay, dur, ease);

/// trv-b.js `fade(c, el, delay, dur = 300)`.
Tk _fade(String p, num delay, [int dur = 300]) => Moves.fadeIn(p, delay, dur);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _box(Color color, {BorderRadius? r, BoxShape shape = BoxShape.rectangle, List<BoxShadow>? shadow}) =>
    DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r, shape: shape, boxShadow: shadow), child: const SizedBox.expand());

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// `column(c, obj, {gap, size})`: the object above, then the name
/// (`tv-word`) and the tagline (`tv-tag`) as one centred column.
Widget _column(SplashCtx c, Widget obj, {double gap = 34, double size = 46}) => Center(
      child: _col(gap, [
        obj,
        _col(10, [
          Part('tv-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
          Part('tv-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ]),
    );

/// `nameIn(c, delay)`: the name rises out of a blur, the tagline 90 ms after.
List<Tk> _nameIn(num delay) => [
      Moves.blurIn('tv-word', delay, 340, 8, 4),
      Moves.fadeUp('tv-tag', delay + 90, 280, 6),
    ];

/// SVG `<text x y text-anchor="middle">` in a stage of the same box: centred
/// on [x], its baseline at [y].
Widget _svgText(String s, double x, double y, TextStyle st) => Positioned(
      left: x - 200,
      width: 400,
      top: 0,
      child: Center(
        child: Baseline(baseline: y, baselineType: TextBaseline.alphabetic, child: Text(s, style: st, maxLines: 1, softWrap: false)),
      ),
    );

String _letter(SplashCtx c) => c.a.brand.trim().isEmpty ? 'S' : c.a.brand.trim()[0].toUpperCase();

/// The marks engine.js draws with `<path>` / `<circle>`; anything else is
/// the monogram (a `<rect>` and the initial as `<text>`).
bool _mono(SplashCtx c) => Mark.isMonogram(c.a.mark);

/// Which of the mark's shapes a selector picks: `path` only, or `rect, path`.
List<int> _markSel(SplashCtx c, {bool rects = false}) {
  final s = Mark.shapes(c.a.mark, c.ink);
  return [
    for (var i = 0; i < s.length; i++)
      if (s[i].isPath || (rects && s[i].rect != null)) i,
  ];
}

/// The mark with each selected shape drawn on by its own part
/// ('$prefix$k', k = its place among [sel]); the others stay drawn.
Widget _drawnMark(SplashCtx c, String prefix, List<int> sel, {required double size, required Color color, bool letter = true}) => Builder(builder: (ctx) {
      final n = Mark.shapes(c.a.mark, color).length;
      final each = List<double>.filled(n, 1);
      for (var k = 0; k < sel.length; k++) {
        each[sel[k]] = Part.valuesOf(ctx, '$prefix$k').draw;
      }
      if (letter) return c.mark(size: size, color: color, drawEach: each);
      return SvgPaint(shapes: Mark.shapes(c.a.mark, color), drawEach: each, width: size, height: size);
    });

// ---- Window lights: the towers, built with the HTML's seeded generator --------

class _Win {
  const _Win(this.x, this.y, this.lit);
  final double x, y;

  /// Index in the lit list (null = stays dark).
  final int? lit;
}

class _Tower {
  const _Tower(this.x, this.w, this.h, this.wins);
  final double x, w, h;
  final List<_Win> wins;
}

/// `seed = 7; rnd = (seed * 9301 + 49297) % 233280 / 233280` as in the HTML:
/// the same windows light, and in the same order.
final (List<_Tower>, List<double>) _towers = () {
  const spec = [(0.0, 74.0, 170.0, 3), (84.0, 102.0, 236.0, 4), (196.0, 78.0, 196.0, 3)];
  var seed = 7;
  double rnd() => (seed = (seed * 9301 + 49297) % 233280) / 233280;
  final lit = <double>[];
  final towers = <_Tower>[];
  for (final (x, w, h, cols) in spec) {
    final rows = ((h - 30) / 26).floor();
    const cw = 12.0;
    final gx = (w - cols * cw) / (cols + 1);
    final wins = <_Win>[];
    for (var r = 0; r < rows; r++) {
      for (var k = 0; k < cols; k++) {
        final on = rnd() < .58;
        int? li;
        if (on) {
          lit.add(rnd());
          li = lit.length - 1;
        }
        wins.add(_Win(gx + k * (cw + gx), 24.0 + r * 26, li));
      }
    }
    towers.add(_Tower(x, w, h, wins));
  }
  return (towers, lit);
}();

/// Lit window [li]'s place in the light-up order (sorted by its random key).
final List<int> _litRank = () {
  final keys = _towers.$2;
  final order = List<int>.generate(keys.length, (i) => i)..sort((p, q) => keys[p].compareTo(keys[q]));
  final rank = List<int>.filled(keys.length, 0);
  for (var i = 0; i < order.length; i++) {
    rank[order[i]] = i;
  }
  return rank;
}();

// ---- Pin to home: the two clip polygons -------------------------------------

/// 12 points round a circle, `toFixed(1)` % as the HTML writes them.
final List<(double, double)> _phCircle = [
  for (var k = 0; k < 12; k++)
    () {
      final t = (k * 30 - 90) * math.pi / 180;
      return (toFixed(50 + 50 * math.cos(t)) / 100, toFixed(50 + 50 * math.sin(t)) / 100);
    }(),
];
const List<(double, double)> _phHouse = [(50, 4), (72, 23), (96, 44), (82, 44), (82, 68), (82, 94), (50, 94), (18, 94), (18, 68), (18, 44), (4, 44), (28, 23)];

// ---- Roof fold geometry -----------------------------------------------------

// Pivot (the apex) at 110, 24; each half is 92 px; the fold is 32°.
const double _rfL = 92;
final double _rfDx = _rfL * math.cos(32 * math.pi / 180), _rfDy = _rfL * math.sin(32 * math.pi / 180);

final List<SplashDef> travelB = [
  // ===================== STAYS ===============================================

  // 1 — Key card.
  SplashDef(
    id: 'trv-key-card',
    cat: 'travel',
    sub: 'stays',
    name: 'Key card',
    line: 'A room key card taps the door lock, its small light turns the accent colour and the logo appears on the lock.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ardent', 'tagline': 'Your room, one tap away', 'mark': 'arch', 'bg': '#13213a', 'ink': '#f5efe4', 'accent': '#7fe0b0', 'homeBg': '#f6f7fb', 'homeInk': '#13213a'},
    build: (c) {
      const cardC = Color(0xFFEBE1CF);
      final ledC = cmix(c.ink, .26, c.bg);
      final plate = SizedBox(
        width: 240,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(
            65,
            0,
            110,
            176,
            Part(
              'kc-plate',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: _box(cmix(c.ink, .09, c.bg), r: BorderRadius.circular(24))),
                Positioned.fill(child: InsetShadow(color: cmix(c.ink, .16, transparent), spread: 1.5, radius: 24)),
                // box-shadow: 0 0 0 2px accent round the 24 px circle.
                _at(41, 14, 28, 28,
                    Part('kc-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))))),
                _at(49, 22, 12, 12, Part.builder('kc-led', builder: (_, v) => _box(v.color ?? ledC, shape: BoxShape.circle))),
                _at(23, 78, 64, 64, _drawnMark(c, 'kc-mp', _markSel(c), size: 64, color: c.accent)),
              ]),
            ),
          ),
          _at(
            84,
            84,
            146,
            92,
            Part(
              'kc-card',
              child: Transform.rotate(
                angle: -10 * math.pi / 180,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cardC, borderRadius: BorderRadius.circular(12), boxShadow: [cssShadow(0, 14, 28, _black.withValues(alpha: .35))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(children: [
                      Positioned(left: 0, right: 0, top: 16, height: 14, child: ColoredBox(color: cmix(c.bg, .85, cardC))),
                      Positioned(right: 12, bottom: 10, child: c.mark(size: 26, color: c.bg)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
      return _column(c, plate, gap: 26, size: 48);
    },
    intro: (c) {
      final paths = _markSel(c);
      return [
        Tk('kc-plate', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
        // The card comes in, taps the lock once, and leaves.
        Tk('kc-card', const [
          Kf(o: 0, t: Tf(x: 34, y: 22), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .38, ease: Ease.inOut),
          Kf(o: 1, t: Tf(x: -4, y: -3, s: .97), off: .48, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .58, ease: Ease.exit),
          Kf(o: 0, t: Tf(x: 26, y: 18), off: 1),
        ], dur: 720, ease: Ease.linear, delay: 60),
        Tk('kc-led', [Kf(color: cmix(c.ink, .26, c.bg)), Kf(color: c.accent)], dur: 160, ease: Ease.out, delay: 410, oklab: true),
        _fade('kc-led', 80, 200),
        Tk('kc-ring', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: .7, t: Tf(s: 1), off: .3, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.5), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 410),
        for (var i = 0; i < paths.length; i++) _draw('kc-mp$i', 500 + i * 90, 380),
        ..._nameIn(600),
      ];
    },
  ),

  // 2 — Door hanger.
  SplashDef(
    id: 'trv-door-hanger',
    cat: 'travel',
    sub: 'stays',
    name: 'Door hanger',
    line: 'A quiet-night door hanger settles on its handle and turns over to show the brand side.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hushhouse', 'tagline': 'Rooms made for sleeping', 'mark': 'monogram', 'bg': '#efe6da', 'ink': '#2c2420', 'accent': '#a9472f', 'homeBg': '#fbf8f3', 'homeInk': '#2c2420'},
    build: (c) {
      // Hanger shape: rounded tag with a round hole near the top (evenodd).
      const shape = 'M14 0H106A14 14 0 0 1 120 14V216A14 14 0 0 1 106 230H14A14 14 0 0 1 0 216V14A14 14 0 0 1 14 0ZM60 18A20 20 0 1 0 60 58A20 20 0 1 0 60 18Z';
      const vb = Rect.fromLTWH(0, 0, 120, 230);
      Widget face(Color fill, List<SvgShape> inner, [List<Widget> extra = const []]) => DropShadow(
            y: 10,
            blur: 14,
            color: const Color.fromRGBO(44, 36, 32, .18),
            child: SizedBox(
              width: 120,
              height: 230,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(shape, fill: fill, evenOdd: true), ...inner])),
                ...extra,
              ]),
            ),
          );
      final moon = face(c.accent, [
        SvgShape.path('M70 104a26 26 0 1 0 14 40 21 21 0 1 1-14-40z', fill: c.bg),
        SvgShape.circle(82, 104, 2.5, fill: c.bg),
        SvgShape.circle(90, 118, 1.8, fill: c.bg),
        SvgShape.rect(30, 172, 60, 5, rx: 2.5, fill: c.bg, opacity: .7),
        SvgShape.rect(38, 186, 44, 5, rx: 2.5, fill: c.bg, opacity: .45),
      ]);
      final brandSide = face(const Color(0xFFFFFAF3), [
        SvgShape.circle(60, 130, 34, stroke: c.accent, width: 2.5),
        SvgShape.rect(42, 186, 36, 3, rx: 1.5, fill: c.accent, opacity: .6),
      ], [
        _svgText(_letter(c), 60, 144, SplashFonts.display(size: 40, weight: FontWeight.w600, color: c.accent, height: 1)),
      ]);
      // The far face is turned rotateY(180deg) in the HTML.
      final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: brandSide);
      final obj = SizedBox(
        width: 120,
        height: 250,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(
            46,
            24,
            28,
            28,
            Part(
              'dh-knob',
              child: Stack(children: [
                Positioned.fill(child: _box(cmix(c.ink, .55, c.bg), shape: BoxShape.circle)),
                Positioned.fill(child: InsetShadow(color: cmix(c.ink, .35, transparent), x: -3, y: -3, oval: true)),
              ]),
            ),
          ),
          // The outer box's `perspective: 700px` reaches only its child
          // (dh-drop), which is flat: the flip inside it renders flattened,
          // without perspective (as the browser does) — so none here.
          _at(0, 0, 120, 230, Part('dh-drop', child: Part.builder('dh-flip', builder: (_, v) => Backface(t: v.t, back: back, child: moon)))),
        ]),
      );
      return _column(c, obj, gap: 26, size: 46);
    },
    intro: (c) => [
      _fade('dh-knob', 0, 240),
      Tk('dh-drop', const [Kf(o: 0, t: Tf(y: -14)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 40),
      Tk('dh-flip', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: 180))], dur: 560, ease: Ease.inOut, delay: 300),
      ..._nameIn(600),
    ],
  ),

  // 3 — Window lights.
  SplashDef(
    id: 'trv-window-lights',
    cat: 'travel',
    sub: 'stays',
    name: 'Window lights',
    line: 'Three hotel towers rise softly at dusk and their windows light up one by one above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lamplit', 'tagline': 'City hotels, lights on', 'mark': 'monogram', 'bg': '#0f1a2e', 'ink': '#ffffff', 'accent': '#ffc865', 'homeBg': '#f5f6fa', 'homeInk': '#0f1a2e'},
    build: (c) {
      final towerC = cmix(c.ink, .11, c.bg), dim = cmix(c.ink, .07, transparent);
      const wr = BorderRadius.all(Radius.circular(2));
      final glow = [cssShadow(0, 0, 10, cmix(c.accent, .55, transparent))];
      final (towers, _) = _towers;
      final obj = SizedBox(
        width: 274,
        height: 254,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var ti = 0; ti < towers.length; ti++)
            Positioned(
              left: towers[ti].x,
              bottom: 0,
              width: towers[ti].w,
              height: towers[ti].h,
              child: Part(
                'wl-t$ti',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: _box(towerC, r: const BorderRadius.vertical(top: Radius.circular(6)))),
                  if (ti == 1) _at(46, -18, 10, 18, _box(towerC, r: const BorderRadius.vertical(top: Radius.circular(2)))),
                  for (final w in towers[ti].wins) ...[
                    _at(w.x, w.y, 12, 16, _box(dim, r: wr)),
                    if (w.lit != null) _at(w.x, w.y, 12, 16, Part('wl-on${w.lit}', child: _box(c.accent, r: wr, shadow: glow))),
                  ],
                ]),
              ),
            ),
          Positioned(
            left: -16,
            right: -16,
            bottom: -2,
            height: 2,
            child: Part('wl-ground', child: _box(cmix(c.ink, .3, transparent), r: const BorderRadius.all(Radius.circular(1)))),
          ),
        ]),
      );
      return _column(c, obj, gap: 30, size: 46);
    },
    intro: (c) {
      final n = _towers.$2.length;
      return [
        Tk('wl-ground', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out),
        for (var i = 0; i < 3; i++)
          Tk('wl-t$i', const [Kf(clip: ClipInset(Len(0, 1), Len(0), Len(-20), Len(0))), Kf(clip: ClipInset(Len(-20), Len(0), Len(-20), Len(0)))],
              dur: 460, ease: Ease.drawer, delay: 40 + i * 50),
        // One by one: a deterministic shuffle, spread over ~440 ms.
        for (var k = 0; k < n; k++) Tk('wl-on$k', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 300 + jsRound(_litRank[k] / n * 440)),
        ..._nameIn(600),
      ];
    },
  ),

  // 4 — Reception bell.
  SplashDef(
    id: 'trv-reception-bell',
    cat: 'travel',
    sub: 'stays',
    name: 'Reception bell',
    line: 'A brass reception bell is pressed once, two soft rings spread from it and the hotel\'s initial appears on the dome.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Belhaven', 'tagline': 'Grand hotels, booked simply', 'mark': 'monogram', 'bg': '#1d2f28', 'ink': '#f3ead8', 'accent': '#c9a46a', 'homeBg': '#f8f5ee', 'homeInk': '#1d2f28'},
    build: (c) {
      final brass = c.accent, deep = cmix(c.accent, .62, _black);
      // transform-box: fill-box; origin 50% 50% = the circle's centre (120, 70).
      const ringO = Alignment(0, 70 / 190 * 2 - 1);
      final obj = SizedBox(
        width: 240,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 2; i++)
            Positioned.fill(
              child: Part(
                'rb-ring$i',
                origin: ringO,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 190), shapes: [SvgShape.circle(120, 70, 70, stroke: brass, width: 2 - i * .5)]),
              ),
            ),
          _at(
            30,
            24,
            180,
            160,
            Part(
              'rb-bell',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 160), shapes: [
                    const SvgShape.ellipse(90, 152, 84, 7, fill: _black, opacity: .22),
                    SvgShape.rect(6, 128, 168, 20, rx: 10, fill: deep),
                    SvgShape.path('M18 128a72 72 0 0 1 144 0z', fill: brass),
                    const SvgShape.path('M36 112a56 56 0 0 1 30-46', stroke: _white, width: 5, opacity: .35),
                    SvgShape.rect(12, 124, 156, 8, rx: 4, fill: cmix(brass, .8, _white)),
                    SvgShape.rect(85, 44, 10, 16, rx: 3, fill: deep),
                  ]),
                ),
                Positioned.fill(
                  child: Part(
                    'rb-letter',
                    child: Stack(clipBehavior: Clip.none, children: [
                      _svgText(_letter(c), 90, 114, SplashFonts.display(size: 34, weight: FontWeight.w600, color: deep, height: 1)),
                    ]),
                  ),
                ),
                _at(
                  74,
                  26,
                  32,
                  22,
                  Part(
                    'rb-plunger',
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 32, 22), shapes: [
                      SvgShape.rect(0, 0, 32, 12, rx: 6, fill: brass),
                      SvgShape.rect(12, 10, 8, 12, rx: 2, fill: deep),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      );
      return _column(c, obj, gap: 32, size: 46);
    },
    intro: (c) => [
      Tk('rb-bell', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // One press: down and back up.
      Tk('rb-plunger', [
        Kf(t: Tf.none, off: 0, ease: Ease.cb(.55, 0, .9, .4)),
        const Kf(t: Tf(y: 7), off: .35, ease: Ease.out),
        const Kf(t: Tf.none, off: 1),
      ], dur: 360, ease: Ease.linear, delay: 260),
      for (var i = 0; i < 2; i++)
        Tk('rb-ring$i', [
          const Kf(o: 0, t: Tf(s: .55), off: 0, ease: Ease.out),
          Kf(o: .55 - i * .15, t: const Tf(s: .8), off: .2, ease: Ease.out),
          const Kf(o: 0, t: Tf(s: 1.45), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 360 + i * 110),
      _fade('rb-letter', 560, 380),
      ..._nameIn(600),
    ],
  ),

  // 5 — Pillow mint.
  SplashDef(
    id: 'trv-pillow-mint',
    cat: 'travel',
    sub: 'stays',
    name: 'Pillow mint',
    line: 'A pillow puffs up softly and a wrapped mint carrying the mark drops onto it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Turndown', 'tagline': 'Sleep well, wherever', 'mark': 'leaf', 'bg': '#e5eef0', 'ink': '#173236', 'accent': '#2f8f78', 'homeBg': '#f6fafa', 'homeInk': '#173236'},
    build: (c) {
      Widget end(List<(double, double)> poly) => Opacity(opacity: .75, child: ShapeClip(ClipPoly.pct(poly), child: ColoredBox(color: c.accent, child: const SizedBox.expand())));
      final obj = SizedBox(
        width: 250,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(
            0,
            50,
            250,
            140,
            Part(
              'pm-pillow',
              origin: Alignment.bottomCenter,
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 250, 140), shapes: [
                SvgShape.ellipse(125, 134, 104, 8, fill: c.ink, opacity: .08),
                const SvgShape.path('M26 22Q125 4 224 22Q240 70 224 118Q125 136 26 118Q10 70 26 22Z', fill: _white),
                SvgShape.path('M40 34Q125 22 210 34', stroke: c.ink, width: 3, opacity: .08),
                SvgShape.path('M40 106Q125 118 210 106', stroke: c.ink, width: 3, opacity: .07),
                SvgShape.path('M86 74Q125 86 164 74', stroke: c.ink, width: 4, opacity: .1),
              ]),
            ),
          ),
          _at(
            89,
            30,
            72,
            72,
            Part(
              'pm-mint',
              child: Transform.rotate(
                angle: -8 * math.pi / 180,
                child: Stack(clipBehavior: Clip.none, children: [
                  _at(-10, 24, 20, 24, end(const [(0, 0), (1, .3), (1, .7), (0, 1), (.3, .5)])),
                  _at(62, 24, 20, 24, end(const [(1, 0), (0, .3), (0, .7), (1, 1), (.7, .5)])),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: c.accent, borderRadius: BorderRadius.circular(16), boxShadow: [cssShadow(0, 10, 18, const Color.fromRGBO(23, 50, 54, .22))]),
                      child: Center(child: c.mark(size: 40, color: _white)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _column(c, obj, gap: 30, size: 48);
    },
    intro: (c) => [
      // The pillow puffs up (no bounce), then gives a little as the mint lands.
      Tk('pm-pillow', const [Kf(o: 0, t: Tf(sx: .9, sy: .7)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out),
      Tk('pm-pillow', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: 1.015, sy: .96), off: .35, ease: Ease.out),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 560, add: true),
      Tk('pm-mint', [
        Kf(o: 0, t: const Tf(y: -36, rot: -6), off: 0, ease: Ease.cb(.45, 0, .75, .5)),
        const Kf(o: 1, t: Tf(), off: .75, ease: Ease.out),
        const Kf(o: 1, t: Tf(y: -2), off: .88, ease: Ease.out),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 400, ease: Ease.linear, delay: 260),
      ..._nameIn(600),
    ],
  ),

  // ===================== RENTALS =============================================

  // 6 — One-line mark.
  SplashDef(
    id: 'trv-one-line',
    cat: 'travel',
    sub: 'rentals',
    name: 'One-line mark',
    line: 'The house mark draws as one continuous stroke — ground, walls, roof, door — then fills with colour from the ground up.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tidehome', 'tagline': 'Whole homes by the sea', 'mark': 'monogram', 'bg': '#0f3b3a', 'ink': '#f4efe6', 'accent': '#e9a86b', 'homeBg': '#f7f4ee', 'homeInk': '#0f3b3a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 150);
      final obj = SizedBox(
        width: 220,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // The clip's reference box is the fill path's own box (70,40 – 150,126).
          _at(
              70,
              40,
              80,
              86,
              Part('ol-fill',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(70, 40, 80, 86), shapes: [SvgShape.path('M70 126V74L110 40L150 74V126Z', fill: c.accent)]))),
          Positioned.fill(child: Part('ol-door', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M98 126V106a12 12 0 0 1 24 0V126Z', fill: c.bg)]))),
          Positioned.fill(
            child: Part.builder('ol-line',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M22 126H70V74L110 40L150 74V126H122V106a12 12 0 0 0-24 0V126', stroke: c.ink, width: 5)])),
          ),
          Positioned.fill(
            child: Part.builder('ol-tail', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M150 126H198', stroke: c.ink, width: 5, opacity: .45)])),
          ),
        ]),
      );
      return _column(c, obj, gap: 34, size: 48);
    },
    intro: (c) => [
      _draw('ol-line', 0, 640, Ease.cb(.45, .05, .35, 1)),
      _draw('ol-tail', 520, 240, Ease.out),
      Tk('ol-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 380, ease: Ease.drawer, delay: 500),
      _fade('ol-door', 520, 120),
      ..._nameIn(600),
    ],
  ),

  // 7 — Roof fold.
  SplashDef(
    id: 'trv-roof-fold',
    cat: 'travel',
    sub: 'rentals',
    name: 'Roof fold',
    line: 'A flat line draws, then folds up in the middle into a roof; walls drop from it and the door is the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gable', 'tagline': 'Whole homes, anywhere', 'mark': 'arch', 'bg': '#f3ebe1', 'ink': '#2b2118', 'accent': '#b85a28', 'homeBg': '#fbf8f3', 'homeInk': '#2b2118'},
    build: (c) {
      const r3 = BorderRadius.all(Radius.circular(3));
      Widget bar(String cls, double left, Alignment origin) => _at(left, 21, _rfL, 6, Part(cls, origin: origin, child: _box(c.ink, r: r3)));
      Widget wall(int i, double x) => _at(x - 3, 24 + _rfDy - 3, 6, 150 - 24 - _rfDy + 3, Part('rf-wall$i', origin: Alignment.topCenter, child: _box(c.ink, r: r3)));
      final obj = SizedBox(
        width: 220,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'rf-line',
              child: Stack(clipBehavior: Clip.none, children: [
                bar('rf-l', 110 - _rfL, Alignment.centerRight),
                bar('rf-r', 110, Alignment.centerLeft),
              ]),
            ),
          ),
          wall(0, 110 - _rfDx),
          wall(1, 110 + _rfDx),
          Positioned(left: 4, right: 4, top: 147, height: 6, child: Part('rf-ground', child: _box(c.ink, r: r3))),
          _at(78, 92, 64, 64, _drawnMark(c, 'rf-dp', _markSel(c), size: 64, color: c.accent)),
        ]),
      );
      return _column(c, obj, gap: 34, size: 48);
    },
    intro: (c) {
      final paths = _markSel(c);
      return [
        Tk('rf-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 340, ease: Ease.out),
        Tk('rf-l', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -32))], dur: 420, ease: Ease.inOut, delay: 300),
        Tk('rf-r', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 32))], dur: 420, ease: Ease.inOut, delay: 300),
        for (var i = 0; i < 2; i++) Tk('rf-wall$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: 640),
        Tk('rf-ground', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 340, ease: Ease.out, delay: 600),
        for (var i = 0; i < paths.length; i++) _draw('rf-dp$i', 620 + i * 60, 300, Ease.out),
        ..._nameIn(600),
      ];
    },
  ),

  // 8 — Door unlock.
  SplashDef(
    id: 'trv-door-unlock',
    cat: 'travel',
    sub: 'rentals',
    name: 'Door unlock',
    line: 'A key turns a quarter turn in a front door and the door\'s colour floods out from the lock.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Latchkey', 'tagline': 'Self check-in, every stay', 'mark': 'monogram', 'bg': '#f5efe6', 'ink': '#23201b', 'accent': '#2e5a4c', 'homeBg': '#fbf8f3', 'homeInk': '#23201b'},
    build: (c) {
      const kx = 112.0, ky = 128.0; // the keyhole, inside the 150 × 220 door
      const brass = Color(0xFFC89B4A);
      final panelLine = cmix(_white, .16, transparent);
      Widget panel(double l, double t, double w, double h) => _at(l, t, w, h, InsetShadow(color: panelLine, spread: 2, radius: 6));
      final obj = SizedBox(
        width: 150,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'du-flood',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: _box(c.accent, r: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(4)))),
                panel(20, 22, 110, 72),
                panel(20, 110, 72, 92),
                _at(
                  45,
                  28,
                  60,
                  60,
                  Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: _drawnMark(c, 'du-mp', _markSel(c, rects: true), size: 60, color: c.bg, letter: false)),
                    if (_mono(c)) Positioned.fill(child: Part('du-text', child: c.mark(size: 60, color: c.bg, draw: 0))),
                  ]),
                ),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder('du-frame',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 150, 220), draw: v.draw, shapes: [SvgShape.path('M2 220V14A12 12 0 0 1 14 2H136A12 12 0 0 1 148 14V220', stroke: c.ink, width: 4)])),
          ),
          _at(kx - 11, ky - 22, 22, 44, Part('du-plate', child: _box(cmix(c.ink, .8, c.bg), r: BorderRadius.circular(11)))),
          _at(
            kx - 20,
            ky - 36,
            40,
            40,
            Part(
              'du-key',
              origin: const Alignment(0, .8),
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 40), shapes: [
                const SvgShape.rect(17, 24, 6, 14, rx: 2, fill: brass),
                const SvgShape.ellipse(20, 15, 11, 14, fill: brass),
                SvgShape.ellipse(20, 13, 4, 5, fill: cmix(c.ink, .8, c.bg)),
              ]),
            ),
          ),
        ]),
      );
      return _column(c, obj, gap: 34, size: 46);
    },
    intro: (c) {
      const kx = 112.0, ky = 128.0;
      final marks = _markSel(c, rects: true);
      return [
        _draw('du-frame', 0, 420, Ease.out),
        _fade('du-plate', 120, 240),
        Tk('du-key', const [Kf(o: 0, t: Tf(y: -6, s: 1.08)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 200),
        // A quarter turn, firm and short.
        Tk('du-key', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -90))], dur: 300, ease: Ease.inOut, delay: 420, add: true),
        _fade('du-flood', 600, 60),
        Tk('du-flood', const [Kf(clip: ClipCircle(Len(0), cx: Len(kx), cy: Len(ky))), Kf(clip: ClipCircle(Len(240), cx: Len(kx), cy: Len(ky)))],
            dur: 380, ease: Ease.out, delay: 600),
        for (var i = 0; i < marks.length; i++) _draw('du-mp$i', 680, 280, Ease.out),
        if (_mono(c)) Tk('du-text', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 720),
        ..._nameIn(600),
      ];
    },
  ),

  // 9 — Pin to home.
  SplashDef(
    id: 'trv-pin-home',
    cat: 'travel',
    sub: 'rentals',
    name: 'Pin to home',
    line: 'A map pin drops into place and the round hole in its head reshapes into a little house.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Dwello', 'tagline': 'Homes to rent, near and far', 'mark': 'pin', 'bg': '#fff3ea', 'ink': '#2a1d16', 'accent': '#d9562f', 'homeBg': '#fffaf6', 'homeInk': '#2a1d16'},
    build: (c) {
      final obj = SizedBox(
        width: 120,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          // Its opacity .14 is the track's (fill both, 0 → .14).
          _at(40, 156, 40, 10, Part('ph-shadow', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(20, 5)))))),
          _at(
            0,
            0,
            120,
            160,
            Part(
              'ph-pin',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 120, 160), shapes: [SvgShape.path('M60 156C60 156 10 98 10 60a50 50 0 0 1 100 0c0 38-50 96-50 96z', fill: c.accent)]),
                ),
                _at(32, 32, 56, 56, Part('ph-hole', child: ColoredBox(color: c.bg, child: const SizedBox.expand()))),
              ]),
            ),
          ),
        ]),
      );
      return _column(c, obj, gap: 30, size: 48);
    },
    intro: (c) => [
      Tk('ph-pin', [
        Kf(o: 0, t: const Tf(y: -30), off: 0, ease: Ease.cb(.45, 0, .8, .5)),
        const Kf(o: 1, t: Tf(), off: .7, ease: Ease.out),
        const Kf(o: 1, t: Tf(y: -3), off: .85, ease: Ease.out),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 440, ease: Ease.linear),
      Tk('ph-shadow', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: .14, t: Tf())], dur: 320, ease: Ease.out, delay: 100),
      Tk('ph-hole', [
        Kf(clip: ClipPoly.pct(_phCircle), t: const Tf(s: 1)),
        Kf(clip: ClipPoly.pct([for (final p in _phHouse) (p.$1 / 100, p.$2 / 100)]), t: const Tf(s: 1.08)),
      ], dur: 420, ease: Ease.inOut, delay: 400),
      ..._nameIn(600),
    ],
  ),

  // ===================== TRIP PLANNING =======================================

  // 10 — Postcard flip.
  SplashDef(
    id: 'trv-postcard',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Postcard flip',
    line: 'A drawn landscape postcard turns over to its writing side, where the stamp is the logo and a postmark lands on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Waypost', 'tagline': 'Plan the whole trip', 'mark': 'pin', 'bg': '#203246', 'ink': '#fbf5ea', 'accent': '#e0703f', 'homeBg': '#fbf8f2', 'homeInk': '#203246'},
    build: (c) {
      const paper = Color(0xFFFBF5EA), navy = Color(0xFF203246);
      final line = cmix(navy, .16, transparent);
      const vb = Rect.fromLTWH(0, 0, 296, 192);
      Widget face(Color bg, Widget child) => DecoratedBox(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), boxShadow: [cssShadow(0, 16, 30, _black.withValues(alpha: .3))]),
            child: ClipRRect(borderRadius: BorderRadius.circular(10), child: ColoredBox(color: bg, child: SizedBox(width: 296, height: 192, child: child))),
          );
      final front = face(
        const Color(0xFFF6D9B8),
        Stack(children: [
          Positioned.fill(
            child: SvgPaint(viewBox: vb, shapes: [
              const SvgShape.rect(0, 0, 296, 192, fill: Color(0xFFF6D9B8)),
              SvgShape.circle(210, 78, 30, fill: c.accent),
              const SvgShape.path('M0 132 70 82l52 38 52-50 72 56 50-30V192H0z', fill: Color(0xFF3F6B6A)),
              const SvgShape.path('M0 150 90 120l70 24 80-26 56 16V192H0z', fill: Color(0xFF2A4A4E)),
              const SvgShape.rect(0, 164, 296, 28, fill: Color(0xFF5D8FA0)),
              const SvgShape.path('M30 176h40M120 182h56M210 174h44', stroke: Color(0xFFE8F1F2), width: 3, opacity: .6),
            ]),
          ),
          Positioned.fill(
            left: 8,
            top: 8,
            right: 8,
            bottom: 8,
            child: DecoratedBox(
                decoration: BoxDecoration(border: Border.all(color: const Color.fromRGBO(255, 255, 255, .65), width: 2), borderRadius: BorderRadius.circular(5))),
          ),
        ]),
      );
      final r3 = BorderRadius.circular(3);
      final backFace = face(
        paper,
        Stack(clipBehavior: Clip.none, children: [
          _at(150, 24, 2, 144, ColoredBox(color: line)),
          for (var i = 0; i < 4; i++) _at(22, 44.0 + i * 22, const [104.0, 92.0, 108.0, 60.0][i], 6, _box(line, r: r3)),
          for (var i = 0; i < 3; i++) _at(168, 110.0 + i * 24, 104, 2, ColoredBox(color: line)),
          // 66 × 78 with a 4 px border (dotted, paper on white) and 4 px padding.
          _at(
            206,
            18,
            66,
            78,
            DecoratedBox(
              decoration: BoxDecoration(color: _white, boxShadow: [cssShadow(0, 2, 6, const Color.fromRGBO(32, 50, 70, .18))]),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ColoredBox(color: c.accent, child: Center(child: c.mark(size: 38, color: paper))),
              ),
            ),
          ),
          Positioned.fill(
            child: Builder(builder: (ctx) {
              final d0 = Part.valuesOf(ctx, 'pc-post0').draw, d1 = Part.valuesOf(ctx, 'pc-post1').draw;
              return SvgPaint(viewBox: vb, drawEach: [
                d0,
                d1
              ], shapes: [
                const SvgShape.circle(206, 78, 24, stroke: navy, width: 2.5, opacity: .55, cap: StrokeCap.butt, join: StrokeJoin.miter),
                const SvgShape.path('M226 70c8-5 14 5 22 0s14 5 22 0M226 82c8-5 14 5 22 0s14 5 22 0', stroke: navy, width: 2.5, opacity: .45, join: StrokeJoin.miter),
              ]);
            }),
          ),
        ]),
      );
      final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: backFace);
      final obj = Part(
        'pc-in',
        child: Perspective(
          depth: 1000,
          child: SizedBox(
            width: 296,
            height: 192,
            child: Part.builder('pc-flip', builder: (_, v) => Backface(t: v.t, back: back, child: front)),
          ),
        ),
      );
      return _column(c, obj, gap: 36, size: 46);
    },
    intro: (c) => [
      Tk('pc-in', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('pc-flip', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: 180))], dur: 560, ease: Ease.inOut, delay: 200),
      for (var i = 0; i < 2; i++) _draw('pc-post$i', 660 + i * 50, 260, Ease.out),
      ..._nameIn(600),
    ],
  ),
];
