// Social splashes B (variants/soc-b.js) — short video and messaging.
// Social rules: no fake counts, no notification badges, at most one subtle
// snap (never a strobe), privacy only as the app's own args-driven claim,
// every mark drawn here (no real platform glyphs).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the soc-b.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// soc-b.js `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// soc-b.js `fadeIn(c, el, delay, dur = 300)`.
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// soc-b.js `blurIn(c, el, delay, dur = 360, dy = 10)`.
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);

/// soc-b.js `stack(obj, c, cls, {gap = 18, word = 'sans', size = 44})`: an
/// object, the name, the tagline — centred (`.sp-col` gap 0, margins).
Widget _stack(SplashCtx c, String pre, Widget obj, {double gap = 18, double size = 44}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        obj,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: size))),
        const SizedBox(height: 10),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _box(Color color, {double r = 0, BorderRadius? radius, BoxShape shape = BoxShape.rectangle}) => DecoratedBox(
      decoration: BoxDecoration(color: color, shape: shape, borderRadius: shape == BoxShape.circle ? null : (radius ?? BorderRadius.circular(r))),
    );

// ---- Paper plane: the flight path (measured with Skia, as getPointAtLength) -----

const _ppD = 'M62 650 C 62 450, 230 210, 318 268 C 372 304, 300 372, 195 360';
const int _ppN = 18, _ppK = 24, _ppT0 = 40, _ppDur = 620;

final ui.PathMetric _ppMetric = parseSvgPath(_ppD).computeMetrics().first;

Offset _ppAt(double d) => _ppMetric.getTangentForOffset(d.clamp(0, _ppMetric.length))!.position;

/// soc-b.js `ease`: a quadratic in-out blended with linear.
double _ppEase(double t) => (t < .5 ? 2 * t * t : 1 - math.pow(-2 * t + 2, 2) / 2) * .55 + t * .45;

/// soc-b.js `inv`: bisection, 20 steps, returns `lo`.
double _ppInv(double s) {
  double lo = 0, hi = 1;
  for (var k = 0; k < 20; k++) {
    final m = (lo + hi) / 2;
    if (_ppEase(m) < s) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return lo;
}

/// The trail dots: `getPointAtLength((i + .5) / N * L * .86)`, toFixed(1).
final List<Offset> _ppDots = [
  for (var i = 0; i < _ppN; i++)
    () {
      final p = _ppAt((i + .5) / _ppN * _ppMetric.length * .86);
      return Offset(toFixed(p.dx), toFixed(p.dy));
    }(),
];

/// The plane's keyframes: position and heading at `ease(i / K)` of the path.
final List<Kf> _ppFrames = [
  for (var i = 0; i <= _ppK; i++)
    () {
      final L = _ppMetric.length, u = _ppEase(i / _ppK), d = u * L;
      final p = _ppAt(d), q = _ppAt(math.min(L, d + 2)), r = _ppAt(math.max(0, d - 2));
      final ang = math.atan2(q.dy - r.dy, q.dx - r.dx) * 180 / math.pi;
      return Kf(t: Tf(x: toFixed(p.dx), y: toFixed(p.dy), rot: toFixed(ang)), off: i / _ppK, ease: Ease.linear);
    }(),
];

Widget _plane(Color col, double w) => SvgPaint(
      viewBox: const Rect.fromLTWH(-24, -24, 48, 48),
      width: w,
      height: w,
      shapes: [
        SvgShape.path('M-18 -14 L20 0 L-18 14 L-11 0 Z', fill: col, stroke: col, width: 3),
        const SvgShape.path('M-11 0 L4 0', stroke: Color.fromRGBO(0, 0, 0, .28), width: 2.5),
      ],
    );

// ---- Swipe reel panels ----------------------------------------------------------

Widget _srBars(double w1, double w2) => Stack(children: [
      _at(18, 300 - 22 - 8, w1, 8, _box(const Color.fromRGBO(255, 255, 255, .75), r: 4)),
      _at(18, 300 - 38 - 8, w2, 8, _box(const Color.fromRGBO(255, 255, 255, .5), r: 4)),
    ]);

Widget _srPanel(List<Color> grad, List<Widget> kids) => SizedBox(
      width: 180,
      height: 300,
      child: ClipRect(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: cssLinear(180, const Size(180, 300), grad)),
          child: Stack(clipBehavior: Clip.none, children: kids),
        ),
      ),
    );

final List<SplashDef> socialB = [
  // ===================== SHORT VIDEO ==========================================

  // 1 — RGB split
  SplashDef(
    id: 'soc-rgb-split',
    cat: 'social',
    sub: 'shortvideo',
    name: 'RGB Split',
    line: 'Cyan and pink copies of the mark slide in apart and snap together once into the white logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Shimmo', 'tagline': 'Short clips, big feelings', 'mark': 'wave', 'bg': '#08080d', 'ink': '#ffffff', 'accent': '#ff3d8b', 'cyan': '#2ee6ff', 'homeBg': '#0f0f14', 'homeInk': '#f5f5f7'},
    build: (c) {
      // Each copy: `position:absolute; inset:0; mix-blend-mode:screen`.
      Widget m(Color col, String part) => Positioned.fill(
            child: Builder(builder: (ctx) {
              return BlendLayer(mode: BlendMode.screen, values: Part.valuesOf(ctx, part), child: c.mark(size: 112, color: col));
            }),
          );
      return _stack(
        c,
        'rg',
        SizedBox(
          width: 112,
          height: 112,
          child: Stack(clipBehavior: Clip.none, children: [
            m(c.a.color('cyan') ?? const Color(0xFF2EE6FF), 'rg-c'),
            m(c.accent, 'rg-p'),
            m(c.ink, 'rg-w'),
          ]),
        ),
        size: 48,
      );
    },
    intro: (c) {
      // Copies arrive apart, drift a touch, then snap together in 120 ms — one snap, no strobe.
      Tk split(String part, double dx, double dy) => Tk(
          part,
          [
            Kf(o: 0, t: Tf(x: dx * 2, y: dy * 2), off: 0, ease: Ease.out),
            Kf(o: .9, t: Tf(x: dx, y: dy), off: .62, ease: Ease.cb(.5, 0, .2, 1)),
            const Kf(o: .9, t: Tf(), off: 1),
          ],
          dur: 480,
          ease: Ease.linear);
      return [
        split('rg-c', -9, 2),
        split('rg-p', 9, -2),
        _fadeIn('rg-w', 450, 140),
        _blurIn('rg-word', 540, 360, 8),
        _fadeUp('rg-tag', 640, 300, 6),
      ];
    },
  ),

  // 2 — Swipe reel
  SplashDef(
    id: 'soc-swipe-reel',
    cat: 'social',
    sub: 'shortvideo',
    name: 'Swipe Reel',
    line: 'A vertical reel flicks up through two clips; the third panel holds the logo, then the name lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scrollo', 'tagline': 'Your feed, your rhythm', 'mark': 'spark', 'bg': '#16131d', 'ink': '#ffffff', 'accent': '#ffc533', 'homeBg': '#faf8f4', 'homeInk': '#16131d'},
    build: (c) {
      const w = 180.0, h = 300.0;
      final p1 = _srPanel(const [Color(0xFFFF8A5C), Color(0xFFD9466F)], [
        _at(52, 58, 76, 76, _box(const Color(0xFFFFD8A8), shape: BoxShape.circle)),
        // left/right −40 px, height 180, border-radius 50 %: an ellipse.
        _at(-40, 178, 260, 180, _box(const Color(0xFF8D2A55), radius: const BorderRadius.all(Radius.elliptical(130, 90)))),
        Positioned.fill(child: _srBars(96, 62)),
      ]);
      final p2 = _srPanel(const [Color(0xFF3F6BFF), Color(0xFF2B2F8F)], [
        _at(34, 70, 112, 112, Transform.rotate(angle: 14 * math.pi / 180, child: _box(const Color(0xFF7FD6FF), r: 30))),
        _at(70, 120, 70, 70, Opacity(opacity: .9, child: _box(_white, shape: BoxShape.circle))),
        Positioned.fill(child: _srBars(110, 70)),
      ]);
      final p3 = SizedBox(
        width: w,
        height: h,
        child: ColoredBox(color: c.accent, child: Center(child: Part('sr-mark', child: c.mark(size: 84, color: const Color(0xFF1B1406))))),
      );
      return _stack(
        c,
        'sr',
        Part(
          'sr-card',
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), boxShadow: [cssShadow(0, 20, 50, const Color.fromRGBO(0, 0, 0, .45))]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 0, width: w, height: h * 3, child: Part('sr-strip', child: Column(children: [p1, p2, p3]))),
              ]),
            ),
          ),
        ),
        gap: 26,
        size: 44,
      );
    },
    intro: (c) {
      const h = 300.0;
      return [
        Tk('sr-card', const [Kf(o: 0, t: Tf(y: 24, s: .94)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        // Two flicks: hold, swipe, hold, swipe — each flick on the drawer curve.
        Tk(
            'sr-strip',
            const [
              Kf(t: Tf(y: 0), off: 0),
              Kf(t: Tf(y: 0), off: .22, ease: Ease.drawer),
              Kf(t: Tf(y: -h), off: .5),
              Kf(t: Tf(y: -h), off: .6, ease: Ease.drawer),
              Kf(t: Tf(y: -2 * h), off: 1),
            ],
            dur: 720,
            ease: Ease.linear,
            delay: 60),
        Tk('sr-mark', const [Kf(t: Tf(s: .8, rot: -20)), Kf(t: Tf())], spring: Spring.soft, delay: 500),
        _fadeUp('sr-word', 600, 320),
        _fadeUp('sr-tag', 680, 300, 6),
      ];
    },
  ),

  // 3 — Play morph
  SplashDef(
    id: 'soc-play-morph',
    cat: 'social',
    sub: 'shortvideo',
    name: 'Play Morph',
    line: 'A play triangle turns a third of a turn and shrinks into the centre as the monogram draws around it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Playbit', 'tagline': 'Press play on something new', 'mark': 'monogram', 'bg': '#24135c', 'ink': '#ffffff', 'accent': '#ff7a45', 'homeBg': '#f7f5fc', 'homeInk': '#24135c'},
    build: (c) {
      // Equilateral triangle with its centroid on the box centre, so a 120° turn lands on itself
      // (`translate(-6.5 0)` folded into the points).
      final tri = SvgPaint(
        viewBox: const Rect.fromLTWH(0, 0, 120, 120),
        width: 120,
        height: 120,
        shapes: [SvgShape.path('M36.5 28 L36.5 92 L91.9 60 Z', fill: c.accent, stroke: c.accent, width: 10)],
      );
      final mono = Mark.isMonogram(c.a.mark);
      final mark = mono
          ? Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('pm-rect', builder: (_, v) => SvgPaint(shapes: Mark.shapes('monogram', c.ink), draw: v.draw, width: 120, height: 120)),
              ),
              // An SVG <text> scales about the SVG's origin (transform-origin 0 0).
              Positioned.fill(child: Part('pm-text', origin: Alignment.topLeft, child: c.mark(size: 120, color: c.ink, paths: false))),
            ])
          // Any other mark draws its own lines on in the rect's place.
          : Part.builder('pm-rect', builder: (_, v) => c.mark(size: 120, color: c.ink, draw: v.draw));
      return _stack(
        c,
        'pm',
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('pm-tri', child: tri)),
            Positioned.fill(child: mark),
          ]),
        ),
        size: 46,
      );
    },
    intro: (c) => [
      Tk(
          'pm-tri',
          const [
            Kf(o: 0, t: Tf(s: .8, rot: 0), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1, rot: 0), off: .3, ease: Ease.inOut),
            Kf(o: 1, t: Tf(s: .62, rot: 120), off: .78, ease: Ease.out),
            Kf(o: 0, t: Tf(s: .4, rot: 140), off: 1),
          ],
          dur: 720,
          ease: Ease.linear),
      // A monogram's rect draws on (any other mark's lines do, in its place);
      // only a monogram has the <text>.
      Moves.draw('pm-rect', 380, 420, Ease.out),
      if (Mark.isMonogram(c.a.mark)) ...[
        Tk('pm-text', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: 560),
      ],
      _blurIn('pm-word', 600, 340, 8),
      _fadeUp('pm-tag', 680, 300, 6),
    ],
  ),

  // 4 — Beat pulse
  SplashDef(
    id: 'soc-beat-pulse',
    cat: 'social',
    sub: 'shortvideo',
    name: 'Beat Pulse',
    line: 'The logo pulses on two soft beats, half a second apart (120 BPM); a ripple leaves each beat.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Thumpa', 'tagline': 'Sounds that start trends', 'mark': 'wave', 'bg': '#0f0f10', 'ink': '#ffffff', 'accent': '#c6ff3d', 'homeBg': '#f6f7f2', 'homeInk': '#0f0f10'},
    build: (c) {
      Widget ring(String part) => Positioned.fill(
            child: Part(part, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          );
      return _stack(
        c,
        'bp',
        SizedBox(
          width: 132,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            ring('bp-r1'),
            ring('bp-r2'),
            Positioned.fill(
              child: Part(
                'bp-in',
                child: Part(
                  'bp-beat',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    child: Center(child: c.mark(size: 78, color: const Color(0xFF141A05))),
                  ),
                ),
              ),
            ),
          ]),
        ),
        gap: 24,
        size: 46,
      );
    },
    intro: (c) {
      Tk beat(num delay) => Tk(
          'bp-beat',
          [
            Kf(t: const Tf(s: 1), off: 0, ease: Ease.cb(.2, .8, .3, 1)),
            const Kf(t: Tf(s: 1.09), off: .28, ease: Ease.out),
            const Kf(t: Tf(s: 1), off: 1),
          ],
          dur: 280,
          ease: Ease.linear,
          delay: delay,
          add: true);
      Tk ripple(String part, num delay, int dur) => Tk(
          part,
          const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.linear),
            Kf(o: .55, t: Tf(s: 1.02), off: .06, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.45), off: 1),
          ],
          dur: dur,
          ease: Ease.linear,
          delay: delay);
      return [
        Tk('bp-in', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out),
        beat(180),
        ripple('bp-r1', 180, 520),
        beat(680),
        ripple('bp-r2', 680, 320),
        _fadeUp('bp-word', 600, 340),
        _fadeUp('bp-tag', 680, 300, 6),
      ];
    },
  ),

  // 5 — Progress segments
  SplashDef(
    id: 'soc-progress-segments',
    cat: 'social',
    sub: 'shortvideo',
    name: 'Progress Segments',
    line: 'Story progress bars fill one by one along the top of a story card while the logo ring draws and the name fades in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Storilo', 'tagline': 'Little moments, shared', 'mark': 'spark', 'bg': '#2a1038', 'ink': '#ffffff', 'accent': '#ffb03b', 'pink': '#ff5c8a', 'homeBg': '#fbf7fa', 'homeInk': '#2a1038'},
    build: (c) {
      Widget seg(int i) => Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                child: ColoredBox(
                  color: const Color.fromRGBO(255, 255, 255, .26),
                  child: Part('ps-f$i', origin: Alignment.centerLeft, child: SizedBox.expand(child: ColoredBox(color: c.ink))),
                ),
              ),
            ),
          );
      final pink = c.a.color('pink') ?? const Color(0xFFFF5C8A);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part(
            'ps-bars',
            child: SizedBox(
              width: 230,
              child: Row(children: [for (var i = 0; i < 4; i++) ...[if (i > 0) const SizedBox(width: 5), seg(i)]]),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: 128,
            height: 128,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              Positioned.fill(child: Part.builder(
                  'ps-ring',
                  // <circle r=60 stroke-width=5> in an SVG turned −90°, its gradient
                  // (0,0 → 1,1 of the circle's box) turned with it: on screen
                  // bottom-left (accent) → top-right (pink).
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 128, 128), draw: v.draw, shapes: [
                    SvgShape.circle(64, 64, 60, start: -90, stroke: c.accent, width: 5, strokeGradient: SvgGradient([c.accent, pink], x1: 0, y1: 1, x2: 1, y2: 0)),
                  ]),
                )),
              Part(
                'ps-mark',
                child: Container(
                  width: 104,
                  height: 104,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color.fromRGBO(255, 255, 255, .1)),
                  child: c.mark(size: 60),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          Part('ps-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
          const SizedBox(height: 10),
          Part('ps-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 44),
        ]),
      );
    },
    intro: (c) => [
      _fadeIn('ps-bars', 0, 200),
      for (var i = 0; i < 4; i++) Tk('ps-f$i', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 190, ease: Ease.linear, delay: 120 + i * 200),
      Moves.draw('ps-ring', 160, 640, Ease.out),
      Tk('ps-mark', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 220),
      _blurIn('ps-word', 560, 380, 8),
      _fadeUp('ps-tag', 660, 300, 6),
    ],
  ),

  // ===================== MESSAGING =============================================

  // 6 — Bubble pop-in
  SplashDef(
    id: 'soc-bubble-pop',
    cat: 'social',
    sub: 'messaging',
    name: 'Bubble Pop-In',
    line: 'Chat bubbles pop in left, right, left, right, then gather into the centre and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Chatsy', 'tagline': 'Talk like you’re in the room', 'mark': 'chat', 'bg': '#0d4a63', 'ink': '#ffffff', 'accent': '#9ef0d6', 'homeBg': '#f4f9fb', 'homeInk': '#0d2e3c'},
    build: (c) {
      // Bubbles placed around the logo's centre (0,0): [x of left edge, y of centre, width, side].
      const b = [(-150.0, -86.0, 150.0, 'l'), (10.0, -38.0, 140.0, 'r'), (-150.0, 10.0, 120.0, 'l'), (-6.0, 58.0, 156.0, 'r')];
      Widget bub(int i) {
        final (x, y, w, s) = b[i];
        final l = s == 'l';
        return _at(
          60 + x,
          60 + y - 20,
          w,
          40,
          Part(
            'bb-b$i',
            child: Part(
              'bb-i$i',
              origin: l ? Alignment.bottomLeft : Alignment.bottomRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: l ? const Color.fromRGBO(255, 255, 255, .16) : c.accent,
                  borderRadius: l
                      ? const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20), bottomRight: Radius.circular(20), bottomLeft: Radius.circular(6))
                      : const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(20)),
                ),
                child: SizedBox(width: w - 50, height: 7, child: _box(l ? const Color.fromRGBO(255, 255, 255, .55) : const Color.fromRGBO(6, 40, 30, .45), r: 4)),
              ),
            ),
          ),
        );
      }

      return _stack(
        c,
        'bb',
        SizedBox(
          width: 120,
          height: 120,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < b.length; i++) bub(i),
            Positioned.fill(
              child: Part(
                'bb-mark',
                child: Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(36)),
                    child: c.mark(size: 70, color: const Color(0xFF08392C)),
                  ),
                ),
              ),
            ),
          ]),
        ),
        gap: 26,
        size: 46,
      );
    },
    intro: (c) {
      // data-dx = x + w / 2, data-dy = y (the bubble's centre from the logo's).
      const d = [(-75.0, -86.0), (80.0, -38.0), (-90.0, 10.0), (72.0, 58.0)];
      return [
        for (var i = 0; i < d.length; i++) ...[
          Tk('bb-i$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: i * 100),
          Tk('bb-b$i', [const Kf(t: Tf(), o: 1), Kf(t: Tf(x: -d[i].$1, y: -d[i].$2, s: .3), o: 0)], dur: 260, ease: Ease.inOut, delay: 500 + i * 20),
        ],
        Tk('bb-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 600),
        _fadeUp('bb-word', 660, 300),
        _fadeUp('bb-tag', 720, 280, 6),
      ];
    },
  ),

  // 7 — Typing dots
  SplashDef(
    id: 'soc-typing-dots',
    cat: 'social',
    sub: 'messaging',
    name: 'Typing Dots',
    line: 'A typing indicator bounces its three dots twice, then opens up into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Chirrup', 'tagline': 'Say it now, say it simply', 'mark': 'chat', 'bg': '#f4f1ea', 'ink': '#18181d', 'accent': '#4c5cff', 'homeBg': '#fbfaf7', 'homeInk': '#18181d'},
    build: (c) {
      // The logo is the typing bubble itself: it starts clipped to a small pill and opens out (tail and all).
      return _stack(
        c,
        'td',
        Part(
          'td-in',
          child: SizedBox(
            width: 140,
            height: 100,
            child: Stack(children: [
              Positioned.fill(
                child: Part(
                  'td-pill',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(36), topRight: Radius.circular(36), bottomRight: Radius.circular(36), bottomLeft: Radius.circular(10)),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 13),
                      Part('td-d$i', child: SizedBox(width: 15, height: 15, child: _box(_white, shape: BoxShape.circle))),
                    ],
                  ]),
                ),
              ),
            ]),
          ),
        ),
        gap: 26,
        size: 46,
      );
    },
    intro: (c) {
      Tk bounce(int i, num delay) => Tk(
          'td-d$i',
          const [
            Kf(t: Tf(y: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(y: -9), off: .4, ease: Ease.inOut),
            Kf(t: Tf(y: 0), off: 1),
          ],
          dur: 300,
          ease: Ease.linear,
          delay: delay,
          iterations: 2);
      return [
        Tk('td-in', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out),
        for (var i = 0; i < 3; i++) bounce(i, 120 + i * 90),
        // clip-path inset(18 16 18 16 round 32) → inset(0 round 36 36 36 10), as progress v.
        Tk('td-pill', const [Kf(clip: ClipInset(Len(18), Len(16), Len(18), Len(16), radius: 32)), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radii: [36, 36, 36, 10]))],
            dur: 380, ease: Ease.out, delay: 560),
        _fadeUp('td-word', 640, 320),
        _fadeUp('td-tag', 700, 290, 6),
      ];
    },
  ),

  // 8 — Paper plane
  SplashDef(
    id: 'soc-paper-plane',
    cat: 'social',
    sub: 'messaging',
    name: 'Paper Plane',
    line: 'A paper plane loops up from the corner leaving a dotted trail and lands in the centre as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Airnote', 'tagline': 'Messages that arrive gently', 'mark': 'chat', 'bg': '#1f2a6b', 'ink': '#ffffff', 'accent': '#ff8a5c', 'homeBg': '#f6f7fc', 'homeInk': '#1f2a6b'},
    build: (c) {
      // Logo centre sits at (195, 360); name and tagline below it.
      return StageBox(children: [
        Positioned.fill(
          child: Part(
            'pp-trail',
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < _ppN; i++)
                _at(_ppDots[i].dx - 3, _ppDots[i].dy - 3, 6, 6, Part('pp-dot$i', child: _box(c.ink, shape: BoxShape.circle))),
            ]),
          ),
        ),
        _at(
          147,
          312,
          96,
          96,
          Part(
            'pp-logo',
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30)),
              child: Center(child: Part('pp-glyph', child: _plane(_white, 58))),
            ),
          ),
        ),
        _at(-21, -21, 42, 42, Part('pp-fly', child: _plane(c.ink, 42))),
        Positioned(
          left: 0,
          right: 0,
          top: 434,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('pp-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
            const SizedBox(height: 10),
            Part('pp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('pp-fly', _ppFrames, dur: _ppDur, ease: Ease.linear, delay: _ppT0),
      Tk('pp-fly', const [Kf(o: 0, off: 0), Kf(o: 1, off: .08), Kf(o: 1, off: .9), Kf(o: 0, off: 1)], dur: _ppDur, ease: Ease.linear, delay: _ppT0),
      for (var i = 0; i < _ppN; i++)
        Tk('pp-dot$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: .7, t: Tf())], dur: 160, ease: Ease.out, delay: _ppT0 + _ppInv(((i + .5) / _ppN) * .86) * _ppDur),
      Tk('pp-trail', const [Kf(o: 1), Kf(o: 0)], dur: 280, ease: Ease.out, delay: 640),
      Tk('pp-logo', const [Kf(o: 0, t: Tf(rot: -8, s: .8)), Kf(o: 1, t: Tf(rot: 0, s: 1))], spring: Spring.soft, delay: 540),
      Tk('pp-glyph', const [Kf(t: Tf(rot: -24, s: .8)), Kf(t: Tf(rot: -24, s: 1))], dur: 300, ease: Ease.out, delay: 600),
      _fadeUp('pp-word', 640, 320),
      _fadeUp('pp-tag', 700, 290, 6),
    ],
  ),

  // 9 — Double tick
  SplashDef(
    id: 'soc-double-tick',
    cat: 'social',
    sub: 'messaging',
    name: 'Double Tick',
    line: 'One check mark draws, then a second beside it; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Duly', 'tagline': 'Sent, delivered, understood', 'mark': 'check', 'bg': '#0c3b2e', 'ink': '#ffffff', 'accent': '#6ee7b7', 'homeBg': '#f3faf7', 'homeInk': '#0c3b2e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 100);
      Widget tick(String part, String d) => Positioned.fill(
            child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 11)])),
          );
      return _stack(
        c,
        'dt',
        SizedBox(
          width: 150,
          height: 100,
          child: Stack(clipBehavior: Clip.none, children: [
            tick('dt-1', 'M10 54 L38 82 L92 22'),
            tick('dt-2', 'M66 74 L74 82 L140 22'),
          ]),
        ),
        gap: 30,
        size: 52,
      );
    },
    intro: (c) => [
      Moves.draw('dt-1', 40, 380, Ease.out),
      Moves.draw('dt-2', 360, 340, Ease.out),
      _blurIn('dt-word', 600, 360, 8),
      _fadeUp('dt-tag', 680, 300, 6),
    ],
  ),

  // 10 — Lock seal
  SplashDef(
    id: 'soc-lock-seal',
    cat: 'social',
    sub: 'messaging',
    name: 'Lock Seal',
    line: 'A padlock’s shackle drops and clicks shut; a chat bubble appears in its body as the logo, then the name and the app’s own privacy claim.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lockwell', 'tagline': 'Private by default', 'mark': 'chat', 'bg': '#10161c', 'ink': '#f2f5f7', 'accent': '#5ce0a6', 'homeBg': '#f4f7f8', 'homeInk': '#10161c'},
    build: (c) => _stack(
      c,
      'ls',
      Part(
        'ls-lock',
        child: SizedBox(
          width: 112,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
              0,
              0,
              112,
              70,
              Part(
                'ls-sh',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 112, 70), shapes: [SvgShape.path('M30 70 V40 a26 26 0 0 1 52 0 V70', stroke: c.ink, width: 11)]),
              ),
            ),
            _at(
              6,
              56,
              100,
              76,
              Part(
                'ls-body',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(22)),
                  child: Center(child: Part('ls-mark', child: c.mark(size: 42, color: const Color(0xFF0B2A1E)))),
                ),
              ),
            ),
          ]),
        ),
      ),
      gap: 26,
      size: 46,
    ),
    intro: (c) => [
      Tk('ls-body', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      Tk(
          'ls-sh',
          [
            const Kf(o: 0, t: Tf(y: -20), off: 0, ease: Ease.out),
            Kf(o: 1, t: const Tf(y: -20), off: .4, ease: Ease.cb(.6, 0, .9, .6)),
            const Kf(o: 1, t: Tf(y: 0), off: 1),
          ],
          dur: 460,
          ease: Ease.linear,
          delay: 60),
      // The click: the lock gives once under the shackle.
      Tk(
          'ls-lock',
          const [
            Kf(t: Tf(y: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(y: 3), off: .3, ease: Ease.out),
            Kf(t: Tf(y: 0), off: 1),
          ],
          dur: 260,
          ease: Ease.linear,
          delay: 520),
      Tk('ls-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 500),
      _fadeUp('ls-word', 620, 320),
      _fadeUp('ls-tag', 700, 290, 6),
    ],
  ),
];
