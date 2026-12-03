// Travel splashes E (variants/trv-e.js) — maps, guides, eSIM, parking.
// Frame 0 is background only, intro ≤ 1000 ms, one idea each, the name lands
// last and holds still.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the trv-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// trv-e.js `fadeUp` (default 320 ms, dy 10), `fadeIn` (300), `blurIn` (360, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);

/// `lockup(c, obj, {gap})`: the object, then the name (`.sp-word` 44), then
/// the tagline (12 below) — one centred column (`.sp-col` gap 0).
Widget _lockup(SplashCtx c, Widget obj, {double gap = 28, double size = 44}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        obj,
        SizedBox(height: gap),
        Part('tv-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('tv-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, delay)`.
List<Tk> _nameIn(num delay) => [_fadeUp('tv-word', delay, 320, 10), _fadeUp('tv-tag', delay + 80, 260, 6)];

const _star = 'M32 8l6.5 15.5L55 25l-12.5 11 4 17L32 44l-14.5 9 4-17L9 25l16.5-1.5z';

/// A full-box drawn SVG part (`pathLength="1"` stroke drawn on).
Widget _drawn(String part, Rect vb, SvgShape shape) =>
    Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [shape])));

/// `ring(r, k)`: a wobbly topographic ring of 73 points (toFixed(1)).
String _ring(double r, double k) {
  final pts = List.generate(73, (i) {
    final t = (i / 72) * math.pi * 2;
    final rr = r * (1 + .07 * math.sin(3 * t + k) + .04 * math.cos(5 * t - k * .7));
    return '${(160 + rr * math.cos(t)).toStringAsFixed(1)} ${(160 + rr * math.sin(t) * .86).toStringAsFixed(1)}';
  });
  return 'M${pts.join('L')}Z';
}

/// `ticket(fill, ink, label)`: a 112 × 156 activity ticket.
Widget _ticket(Color fill, Color ink, String label) => Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 112, 156), shapes: [
          SvgShape.path('M12 0h88a12 12 0 0 1 12 12v84a10 10 0 0 0 0 20v28a12 12 0 0 1-12 12H12A12 12 0 0 1 0 144v-28a10 10 0 0 0 0-20V12A12 12 0 0 1 12 0z', fill: fill),
          SvgShape.path('M14 106h84', stroke: ink.withValues(alpha: .35), width: 2, dash: const [2, 6]),
          SvgShape.circle(56, 50, 18, stroke: ink.withValues(alpha: .5), width: 2),
        ]),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 122,
        child: Line(label, SplashFonts.grotesk(size: 12, weight: FontWeight.w700, color: ink, height: 1, ls: .08), upper: true),
      ),
    ]);

/// `star(size)`: the filled accent star.
Widget _starFill(Color accent, double size) => SvgPaint(
    width: size, height: size, shapes: [SvgShape.path(_star, fill: accent, stroke: accent, width: 4.5)]);

final List<SplashDef> travelE = [
  // 1 — Turn arrow: a manoeuvre arrow turns right, the pin takes its place --
  SplashDef(
    id: 'trv-turn-arrow',
    cat: 'travel',
    sub: 'maps',
    name: 'Turn Arrow',
    line: 'A navigation arrow draws up and turns right inside a disc, then hands the disc over to the pin.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Veerway', 'tagline': 'Every turn, called early', 'mark': 'pin', 'bg': '#0f1d3a', 'ink': '#ffffff', 'accent': '#3ddc97'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 136, 136);
      return _lockup(
        c,
        SizedBox(
          width: 136,
          height: 136,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Positioned.fill(child: Part('ta-disc', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
            Positioned.fill(
              child: Part('ta-arrow',
                  child: Stack(clipBehavior: Clip.none, children: [
                    _drawn('ta-route', vb, SvgShape.path('M52 106V74q0-20 20-20h22', stroke: c.bg, width: 12)),
                    _drawn('ta-head', vb, SvgShape.path('M82 38l18 16-18 16', stroke: c.bg, width: 12)),
                  ])),
            ),
            Part('ta-logo', child: c.mark(size: 72, color: c.bg)),
          ]),
        ),
      );
    },
    intro: (c) => [
      Tk('ta-disc', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      Moves.draw('ta-route', 80, 360, Ease.inOut),
      Moves.draw('ta-head', 360, 180, Ease.out),
      Tk('ta-arrow', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: 10, y: -6))], dur: 200, ease: Ease.exit, delay: 560),
      Tk('ta-logo', const [Kf(o: 0, t: Tf(y: 8, s: .86)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 600),
      ..._nameIn(640),
    ],
  ),

  // 2 — Contour lines: topographic rings open out, the logo surfaces --------
  SplashDef(
    id: 'trv-contour-lines',
    cat: 'travel',
    sub: 'maps',
    name: 'Contour Lines',
    line: 'Topographic rings expand outward from the centre and the logo surfaces on the summit.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Contoura', 'tagline': 'Trails, mapped to the metre', 'mark': 'leaf', 'bg': '#14281f', 'ink': '#f1f5ec', 'accent': '#c9e27a'},
    build: (c) {
      // viewBox 0 35 320 250: the rings' centre (160, 160) is the box centre,
      // so each ring scales about its part's centre (transform-origin 160px 160px).
      const vb = Rect.fromLTWH(0, 35, 320, 250);
      const radii = [62.0, 86.0, 110.0, 134.0];
      return _lockup(
        c,
        SizedBox(
          width: 320,
          height: 250,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            for (var i = 0; i < 4; i++)
              Positioned.fill(
                child: Part('cl-r$i',
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path(_ring(radii[i], i * 1.3),
                          stroke: c.accent.withValues(alpha: double.parse((.85 - i * .17).toStringAsFixed(2))), width: i > 0 ? 1.5 : 2),
                    ])),
              ),
            Part('cl-logo', child: c.mark(size: 64)),
          ]),
        ),
        gap: 18,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('cl-r$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 640, ease: Ease.out, delay: i * 70),
      _blurIn('cl-logo', 360, 420, 6),
      ..._nameIn(560),
    ],
  ),

  // 3 — Ticket fan: three activity tickets fan out, close, become the logo --
  SplashDef(
    id: 'trv-ticket-fan',
    cat: 'travel',
    sub: 'guides',
    name: 'Ticket Fan',
    line: 'Three activity tickets fan out like a hand of cards, close back together and fold into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'categories[3]', 'colours'],
    args: const {
      'brand': 'Daytrip',
      'tagline': 'The best things to do, booked',
      'mark': 'arch',
      'bg': '#2a1f4a',
      'ink': '#ffffff',
      'accent': '#ffb547',
      'categories': ['Tours', 'Museums', 'Food'],
    },
    build: (c) {
      final cats = c.a.categories;
      final fills = [const Color(0xFFFF8A7A), c.accent, const Color(0xFF9FD8FF)];
      const ink = Color(0xFF1E1636);
      return _lockup(
        c,
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(clipBehavior: Clip.none, children: [
            // DOM order 0, 2, 1 (the middle ticket on top); left/top 50 %
            // with margins −78 / −56; transform-origin 50 % 135 %.
            for (final i in const [0, 2, 1])
              Positioned(
                left: -8,
                top: -30,
                width: 112,
                height: 156,
                child: Part('tf-t$i', origin: const Alignment(0, 1.7), child: _ticket(fills[i], ink, i < cats.length ? cats[i] : '')),
              ),
            Positioned.fill(
              child: Part('tf-logo',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(28)),
                    child: Center(child: c.mark(size: 60, color: c.bg)),
                  )),
            ),
          ]),
        ),
        gap: 26,
      );
    },
    intro: (c) => [
      for (final i in const [0, 2, 1])
        Tk('tf-t$i', [
          const Kf(o: 0, t: Tf(y: 26, rot: 0, s: .94), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(y: 0, rot: 0, s: 1), off: .22, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0, rot: const [-22.0, 0.0, 22.0][i], s: 1), off: .56, ease: Ease.inOut),
          const Kf(o: 1, t: Tf(y: 0, rot: 0, s: .86), off: .84, ease: Ease.out),
          const Kf(o: 0, t: Tf(y: 0, rot: 0, s: .8), off: 1),
        ], dur: 780, ease: Ease.linear, delay: i == 1 ? 0 : 30),
      Tk('tf-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 600),
      ..._nameIn(640),
    ],
  ),

  // 4 — Binoculars: two lenses open like eyes and focus on the logo --------
  SplashDef(
    id: 'trv-binoculars',
    cat: 'travel',
    sub: 'guides',
    name: 'Binoculars',
    line: 'Two round lenses open like eyelids and the logo pulls into focus between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lookout', 'tagline': 'See what is worth seeing', 'mark': 'globe', 'bg': '#0e2a2a', 'ink': '#f4f1e8', 'accent': '#e9b44c'},
    build: (c) {
      final tint = cmix(c.ink, .09, c.bg);
      const vb = Rect.fromLTWH(0, 0, 268, 160);
      Widget lens(String part, SvgShape s) => Positioned.fill(child: Part(part, child: SvgPaint(viewBox: vb, shapes: [s])));
      return _lockup(
        c,
        Part('bn-view',
            child: SizedBox(
              width: 268,
              height: 160,
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                // SVG order: both rims, then both tinted fills over them.
                lens('bn-l', SvgShape.circle(84, 80, 74, stroke: c.accent, width: 6)),
                lens('bn-r', SvgShape.circle(184, 80, 74, stroke: c.accent, width: 6)),
                lens('bn-fl', SvgShape.circle(84, 80, 74, fill: tint)),
                lens('bn-fr', SvgShape.circle(184, 80, 74, fill: tint)),
                Part('bn-logo', child: c.mark(size: 72)),
              ]),
            )),
        gap: 30,
      );
    },
    intro: (c) {
      Tk lens(String part, double dx) => Tk(part, [Kf(t: Tf(x: dx)), const Kf(t: Tf(x: 0))], dur: 560, ease: Ease.out);
      return [
        Tk('bn-view', const [
          Kf(clip: ClipEllipse(Len.pct(.62), Len.pct(0))),
          Kf(clip: ClipEllipse(Len.pct(.8), Len.pct(.9))),
        ], dur: 540, ease: Ease.inOut, delay: 20),
        lens('bn-l', 12),
        lens('bn-fl', 12),
        lens('bn-r', -12),
        lens('bn-fr', -12),
        Tk('bn-logo', const [Kf(o: 0, t: Tf(s: 1.1), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 460, ease: Ease.out, delay: 320),
        ..._nameIn(600),
      ];
    },
  ),

  // 5 — Skyline stroke: one line draws a generic city above the name -------
  SplashDef(
    id: 'trv-skyline-stroke',
    cat: 'travel',
    sub: 'guides',
    name: 'Skyline Stroke',
    line: 'A generic city skyline draws in one continuous stroke, a low sun warms behind it, the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Citywise', 'tagline': 'The city, by people who live there', 'mark': 'pin', 'bg': '#f6efe4', 'ink': '#1d2633', 'accent': '#e2603a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 130);
      return _lockup(
        c,
        SizedBox(
          width: 300,
          height: 130,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('sk-sun', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(196, 28, 19, fill: c.accent)]))),
            _drawn(
                'sk-line',
                vb,
                SvgShape.path(
                    'M4 124H20V90H38V70H52V96H62V48H70V30H73V16H77V30H80V48H88V100H100V78A16 16 0 0 1 132 78V108H142V58H164V44H172V58H180V112H192V82H210V70H226V88H236V36L246 26L256 36V104H268V86H284V124H296',
                    stroke: c.ink,
                    width: 3)),
          ]),
        ),
        gap: 26,
      );
    },
    intro: (c) => [
      Moves.draw('sk-line', 0, 720, Ease.inOut),
      Tk('sk-sun', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 260),
      ..._nameIn(600),
    ],
  ),

  // 6 — Star fill: four stars fill, the fifth grows into the logo ----------
  SplashDef(
    id: 'trv-star-fill',
    cat: 'travel',
    sub: 'guides',
    name: 'Star Fill',
    line: 'Five stars fill one by one; the fifth slides to the centre and grows into the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Starling', 'tagline': 'Only the places worth the trip', 'mark': 'star', 'bg': '#1b1a3a', 'ink': '#ffffff', 'accent': '#ffc94d'},
    build: (c) {
      // Five 44 px slots, space-between in 268: 12 px apart (left 0, 56, … 224),
      // the fifth slot's centre 112 px right of the row centre.
      final outline = c.ink.withValues(alpha: .42);
      return _lockup(
        c,
        SizedBox(
          width: 268,
          height: 88,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 5; i++)
              Positioned(
                left: i * 56.0,
                top: 22,
                width: 44,
                height: 44,
                child: Part('sf-s$i',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: SvgPaint(shapes: [SvgShape.path(_star, stroke: outline, width: 3.5)])),
                      if (i < 4) Positioned.fill(child: Part('sf-f$i', child: _starFill(c.accent, 44))),
                    ])),
              ),
            Positioned(left: 90, top: 0, width: 88, height: 88, child: Part('sf-big', child: _starFill(c.accent, 88))),
          ]),
        ),
        gap: 24,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++)
        Tk('sf-s$i', const [
          Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .25),
          Kf(o: 1, t: Tf(s: 1), off: .72, ease: Ease.exit),
          Kf(o: 0, t: Tf(s: .9), off: 1),
        ], dur: 760, ease: Ease.linear, delay: i * 25),
      for (var i = 0; i < 4; i++) Tk('sf-f$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.pop, delay: 130 + i * 65),
      Tk('sf-big', const [
        Kf(o: 0, t: Tf(x: 112, s: .3), off: 0, ease: Ease.pop),
        Kf(o: 1, t: Tf(x: 112, s: .5), off: .3),
        Kf(o: 1, t: Tf(x: 112, s: .5), off: .38, ease: Ease.inOut),
        Kf(o: 1, t: Tf(x: 0, s: 1), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 370),
      ..._nameIn(640),
    ],
  ),

  // 7 — Signal globe: the globe draws, its signal bars rise to full --------
  SplashDef(
    id: 'trv-signal-globe',
    cat: 'travel',
    sub: 'esim',
    name: 'Signal Globe',
    line: 'A globe outline draws and a signal badge on it fills bar by bar to full strength.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Airlink', 'tagline': 'Online the moment you land', 'mark': 'globe', 'bg': '#14123d', 'ink': '#ffffff', 'accent': '#5ef0c8'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 64, 64);
      const bars = [9.0, 14.0, 19.0, 24.0];
      return _lockup(
        c,
        SizedBox(
          width: 128,
          height: 128,
          child: Stack(clipBehavior: Clip.none, children: [
            // The globe mark at 128 with finer lines (circle 3, paths 2.4);
            // drawn in document order: the circle, then the paths.
            _drawn('sg-p0', vb, SvgShape.circle(32, 32, 25, stroke: c.ink, width: 3)),
            _drawn('sg-p1', vb, SvgShape.path('M7 32h50M32 7c-9 8-9 42 0 50M32 7c9 8 9 42 0 50', stroke: c.ink, width: 2.4)),
            // right/bottom −2, 50 × 50; bars flex-end, centred, gap 3,
            // padding-bottom 13: row 29 wide from x 10.5, bottoms at y 37.
            Positioned(
              left: 80,
              top: 80,
              width: 50,
              height: 50,
              child: Part('sg-badge',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 5)]),
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (var i = 0; i < 4; i++)
                        Positioned(
                          left: 10.5 + i * 8,
                          top: 37 - bars[i],
                          width: 5,
                          height: bars[i],
                          child: Part('sg-b$i',
                              origin: Alignment.bottomCenter,
                              child: DecoratedBox(decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(2)))),
                        ),
                    ]),
                  )),
            ),
          ]),
        ),
        gap: 28,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) Moves.draw('sg-p$i', i * 90, 520, Ease.inOut),
      Tk('sg-badge', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.pop, delay: 300),
      for (var i = 0; i < 4; i++) Tk('sg-b$i', const [Kf(o: 0, t: Tf(sy: .3)), Kf(o: 1, t: Tf(sy: 1))], dur: 220, ease: Ease.out, delay: 420 + i * 70),
      ..._nameIn(620),
    ],
  ),

  // 8 — SIM chip: the card draws, the contacts light, the logo takes over --
  SplashDef(
    id: 'trv-sim-chip',
    cat: 'travel',
    sub: 'esim',
    name: 'SIM Chip',
    line: 'A SIM outline draws, its chip contacts light up in turn, then it shrinks away into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Simbly', 'tagline': 'Your eSIM, ready before take-off', 'mark': 'spark', 'bg': '#f3f0ff', 'ink': '#221a4d', 'accent': '#6a4bff'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 156);
      return _lockup(
        c,
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(clipBehavior: Clip.none, children: [
            // left/top 50 % with margins −90 / −69: (−21, −42), 138 × 179.
            Positioned(
              left: -21,
              top: -42,
              width: 138,
              height: 179,
              child: Part('sc-sim',
                  child: Stack(clipBehavior: Clip.none, children: [
                    _drawn('sc-o', vb, SvgShape.path('M14 4H82L116 38V142A10 10 0 0 1 106 152H14A10 10 0 0 1 4 142V14A10 10 0 0 1 14 4z', stroke: c.ink, width: 4)),
                    _drawn('sc-c', vb, SvgShape.rect(30, 58, 60, 54, rx: 9, stroke: c.ink, width: 3)),
                    for (var r = 0; r < 3; r++)
                      for (var k = 0; k < 2; k++)
                        Positioned.fill(
                          child: Part('sc-p${r * 2 + k}',
                              child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(36 + k * 28.0, 64 + r * 15.0, 20, 10, rx: 3, fill: c.accent)])),
                        ),
                  ])),
            ),
            Positioned.fill(
              child: Part('sc-logo',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
                    child: Center(child: c.mark(size: 58, color: _white)),
                  )),
            ),
          ]),
        ),
        gap: 30,
      );
    },
    intro: (c) => [
      Moves.draw('sc-o', 0, 380, Ease.inOut),
      Moves.draw('sc-c', 160, 260, Ease.out),
      for (var i = 0; i < 6; i++) _fadeIn('sc-p$i', 300 + i * 40, 140),
      Tk('sc-sim', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: .6))], dur: 240, ease: Ease.exit, delay: 580),
      Tk('sc-logo', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 620),
      ..._nameIn(640),
    ],
  ),

  // 9 — Stamp: a plan document slides in, a stamp from args lands on it ----
  SplashDef(
    id: 'trv-approved-stamp',
    cat: 'travel',
    sub: 'esim',
    name: 'Approved Stamp',
    line: 'A data-plan document slides up and a rubber stamp (its word from args) lands on it with one firm press.',
    uses: const ['brand', 'tagline', 'stamp', 'sale', 'categories[0]', 'mark', 'colours'],
    args: const {
      'brand': 'Passly',
      'tagline': 'Your travel data, sorted',
      'mark': 'globe',
      'stamp': 'Activated',
      'bg': '#f5efe2',
      'ink': '#1f2a44',
      'accent': '#c9372c',
      'sale': '5G · 10 GB',
      'categories': ['Europe', 'Asia', 'Americas', 'Global'],
    },
    build: (c) {
      Widget bar(double w, [double o = .14]) =>
          SizedBox(width: w, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: c.ink.withValues(alpha: o), borderRadius: BorderRadius.circular(4))));
      final cats = c.a.categories;
      final stamp = (c.a['stamp'] as String?) ?? c.a.sale ?? '';
      const shadowInk = Color(0xFF1F2A44);
      return _lockup(
        c,
        Part('as-doc',
            child: SizedBox(
              width: 232,
              height: 150,
              child: DecoratedBox(
                decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(16), boxShadow: [
                  cssShadow(0, 0, 0, shadowInk.withValues(alpha: .06), spread: 1),
                  cssShadow(0, 14, 30, shadowInk.withValues(alpha: .45), spread: -18),
                ]),
                child: Stack(clipBehavior: Clip.none, children: [
                  // padding 18 20; grid rows gap 10: header (20), then three 8 px bars.
                  Positioned(
                    left: 20,
                    right: 20,
                    top: 18,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      SizedBox(
                        height: 20,
                        // A long category or value shrinks to its share of the card.
                        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          c.mark(size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Align(alignment: Alignment.centerLeft, child: FitWidth(child: Line(cats.isEmpty ? '' : cats[0], SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1), align: TextAlign.left)))),
                          const SizedBox(width: 8),
                          Flexible(child: FitWidth(child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 12, weight: FontWeight.w600, color: c.ink.withValues(alpha: .7), height: 1), align: TextAlign.left))),
                        ]),
                      ),
                      const SizedBox(height: 10),
                      bar(150),
                      const SizedBox(height: 10),
                      bar(112),
                      const SizedBox(height: 10),
                      bar(132, .1),
                    ]),
                  ),
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Part('as-stamp',
                        child: DecoratedBox(
                          decoration: BoxDecoration(border: Border.all(color: c.accent, width: 3), borderRadius: BorderRadius.circular(9)),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Stack(children: [
                              // inset 0 0 0 2px #fff, inset 0 0 0 3.5px accent (the first on top).
                              Positioned.fill(child: InsetShadow(color: c.accent, spread: 3.5, radius: 6)),
                              const Positioned.fill(child: InsetShadow(color: _white, spread: 2, radius: 6)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Line(stamp, SplashFonts.grotesk(size: 17, weight: FontWeight.w700, color: c.accent, height: 1, ls: .1), upper: true),
                              ),
                            ]),
                          ),
                        )),
                  ),
                ]),
              ),
            )),
        gap: 32,
      );
    },
    intro: (c) => [
      Tk('as-doc', const [
        Kf(o: 0, t: Tf(y: 40, rot: -4), off: 0, ease: Ease.drawer),
        Kf(o: 1, t: Tf(y: 0, rot: -2), off: .62, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 2, rot: -2), off: .78, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, rot: -2), off: 1),
      ], dur: 720, ease: Ease.linear),
      Tk('as-stamp', const [
        Kf(o: 0, t: Tf(rot: -10, s: 1.5), off: 0, ease: Ease.exit),
        Kf(o: 1, t: Tf(rot: -10, s: .96), off: .55, ease: Ease.out),
        Kf(o: 1, t: Tf(rot: -10, s: 1), off: 1),
      ], dur: 300, ease: Ease.linear, delay: 380),
      ..._nameIn(620),
    ],
  ),

  // 10 — Charge fill: the battery fills from the left, one bolt appears ----
  SplashDef(
    id: 'trv-charge-fill',
    cat: 'travel',
    sub: 'parking',
    name: 'Charge Fill',
    line: 'A battery outline draws, fills from the left in one smooth sweep, and a single bolt appears on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Voltbay', 'tagline': 'Park and charge, easily', 'mark': 'pin', 'bg': '#062a22', 'ink': '#ffffff', 'accent': '#36e39a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 196, 100);
      return _lockup(
        c,
        SizedBox(
          width: 196,
          height: 100,
          child: Stack(clipBehavior: Clip.none, children: [
            // transform-box: fill-box; origin 0 50 % = (16, 50) in the 196 × 100 box.
            Positioned.fill(
              child: Part('cf-fill',
                  origin: const Alignment(16 / 98 - 1, 0),
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(16, 20, 152, 60, rx: 10, fill: c.accent)])),
            ),
            _drawn('cf-body', vb, SvgShape.rect(5, 9, 174, 82, rx: 20, stroke: c.ink, width: 5)),
            _drawn('cf-nub', vb, SvgShape.path('M189 38v24', stroke: c.ink, width: 7)),
            // The bolt's fill box is x 77…113, y 21…81: centre (95, 51).
            Positioned.fill(
              child: Part('cf-bolt',
                  origin: const Alignment(95 / 98 - 1, 51 / 50 - 1),
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M101 21 77 56h17l-6 25 25-37H97l7-23z', fill: c.bg, stroke: c.bg, width: 2)])),
            ),
          ]),
        ),
        gap: 30,
      );
    },
    intro: (c) => [
      Moves.draw('cf-body', 0, 380, Ease.inOut),
      Moves.draw('cf-nub', 260, 160, Ease.out),
      Tk('cf-fill', const [
        Kf(o: 0, t: Tf(sx: .04), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: .06), off: .1, ease: Ease.inOut),
        Kf(o: 1, t: Tf(sx: 1), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 200),
      Tk('cf-bolt', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 620),
      ..._nameIn(640),
    ],
  ),
];
