// Learning splashes A (variants/lrn-a.js) — languages and kids.
// Languages: calm, adult; greetings are real and never change faster than
// ~180 ms; no national flags (colour swatches instead). Kids: bouncy, large
// readable shapes, nothing flashes, at most one celebratory beat.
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

// ---- Local helpers (the lrn-a.js helpers) --------------------------------------

const _white = Color(0xFFFFFFFF);

/// lrn-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// `lockup(c, {cls, size, style, gap, tagStyle})`: the name ([word]) over
/// the tagline, [gap] apart.
Widget _lockup(SplashCtx c, TextStyle word, {double gap = 10, Color? tag}) => _col(gap, [
      Part('lr-word', child: Line(c.a.brand, word)),
      Part('lr-tag', child: Line(c.a.tagline, SplashFonts.tag(tag ?? c.muted))),
    ]);

/// `nameIn(c, delay, dur)`.
List<Tk> _nameIn(num delay, [int dur = 320]) => [
      _fadeUp('lr-word', delay, dur, 10),
      _fadeUp('lr-tag', delay + 60, math.min(300, 1000 - delay.toInt() - 60), 6),
    ];

double _outCubic(double t) => 1 - math.pow(1 - t, 3).toDouble();
double _io(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// A 0 × 0 box whose children paint around its origin (absolutely placed
/// with negative offsets, nothing clipped).
Widget _point(List<Widget> kids) => SizedBox(width: 0, height: 0, child: Stack(clipBehavior: Clip.none, children: kids));

// ---- Crayon Scribble geometry (computed as build() does) ----------------------

/// The hand-drawn star: 10 points, each edge bent a little at its middle,
/// closing a touch past the start (unrounded, as `c._csPoly`).
final List<(double, double)> _csPoly = () {
  const cx = 80.0, cy = 84.0;
  const jit = [1.5, -2, 2.5, -1, -2.5, 1.5, 2, -1.5, 1, -2];
  final pts = <(double, double)>[];
  for (var i = 0; i <= 10; i++) {
    final k = i % 10, ang = -math.pi / 2 + k * math.pi / 5, r = (k.isOdd ? 28 : 66) + jit[k];
    pts.add((cx + math.cos(ang) * r, cy + math.sin(ang) * r));
  }
  final poly = <(double, double)>[];
  for (var i = 0; i < 10; i++) {
    final (x0, y0) = pts[i];
    final (x1, y1) = pts[i + 1];
    final nx = -(y1 - y0), ny = x1 - x0, l = math.sqrt(nx * nx + ny * ny), w = i.isOdd ? 2.2 : -2.6;
    poly.add((x0, y0));
    poly.add(((x0 + x1) / 2 + nx / l * w, (y0 + y1) / 2 + ny / l * w));
  }
  final (sx, sy) = pts[0];
  final (tx, ty) = pts[1];
  poly.add((sx, sy));
  poly.add((sx + (tx - sx) * .12, sy + (ty - sy) * .12));
  return poly;
}();

/// Its `d` (every number toFixed(1)).
final String _csD = 'M${_csPoly.map((p) => '${p.$1.toStringAsFixed(1)} ${p.$2.toStringAsFixed(1)}').join('L')}';

// ---- Mascot / peekaboo / star art ----------------------------------------------

const _starD = 'M32 6l7.6 15.4 17 2.5-12.3 12 2.9 16.9L32 44.8l-15.2 8 2.9-16.9-12.3-12 17-2.5z';

Widget _star(Color accent, double s) => SvgPaint(width: s, height: s, shapes: [
      SvgShape.path(_starD, fill: accent, stroke: const Color(0xFFF2A516), width: 3.5, cap: StrokeCap.butt),
      const SvgShape.path('M24 24l5-1.5', stroke: Color(0xFFFFF6CF), width: 3.5),
    ]);

/// A toy block (`blk()`): 68 × 68, radius 14, an inset bottom shade.
Widget _block(Color bg, Widget inner) => SizedBox(
      width: 68,
      height: 68,
      child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)))),
        const Positioned.fill(child: InsetShadow(y: -6, color: Color.fromRGBO(0, 0, 0, .18), radius: 14)),
        // display:grid; place-items:center; padding-bottom:4px
        Positioned.fill(child: Padding(padding: const EdgeInsets.only(bottom: 4), child: Center(child: inner))),
      ]),
    );

final List<SplashDef> learningA = [
  // 1 — Hello Carousel --------------------------------------------------------
  SplashDef(
    id: 'lrn-hello-carousel',
    cat: 'learning',
    sub: 'languages',
    name: 'Hello Carousel',
    line: 'Hello, Hola, Bonjour and Ciao roll up one after another in a single window and land on the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Parlo', 'tagline': 'Speak a little every day', 'mark': 'chat', 'bg': '#fff3e2', 'ink': '#24170c', 'accent': '#e8582c'},
    build: (c) {
      const greets = ['Hello', 'Hola', 'Bonjour', 'Ciao'];
      final g = SplashFonts.word(c.accent, size: 50, weight: FontWeight.w400);
      return Center(
        child: _col(10, [
          SizedBox(
            width: 300,
            height: 76,
            child: ClipRect(
              child: Stack(children: [
                for (var i = 0; i < greets.length; i++) Positioned.fill(child: Part('hc-g$i', child: Center(child: Line(greets[i], g)))),
                Positioned.fill(child: Center(child: Part('hc-name', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))))),
              ]),
            ),
          ),
          Part('hc-bar',
              child: SizedBox(width: 44, height: 4, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2))))),
          Part('hc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const p = 180, d = 20, m = 120, h = 76.0;
      return [
        Tk('hc-bar', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out),
        for (var i = 0; i < 4; i++)
          Tk('hc-g$i', const [
            Kf(o: 0, t: Tf(y: h), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(), off: m / (p + m)),
            Kf(o: 1, t: Tf(), off: p / (p + m), ease: Ease.inOut),
            Kf(o: 0, t: Tf(y: -h), off: 1),
          ], dur: p + m, ease: Ease.linear, delay: d + i * p),
        Tk('hc-name', const [Kf(o: 0, t: Tf(y: h)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: d + 4 * p),
        _fadeUp('hc-tag', 700, 280, 6),
      ];
    },
  ),

  // 2 — Bubble Duet -----------------------------------------------------------
  SplashDef(
    id: 'lrn-bubble-duet',
    cat: 'learning',
    sub: 'languages',
    name: 'Bubble Duet',
    line: 'A “Hola” bubble and a “Hello” bubble pop in from either side, glide together and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Converso', 'tagline': 'Two languages, one conversation', 'mark': 'chat', 'bg': '#23246b', 'ink': '#ffffff', 'accent': '#ffb199'},
    build: (c) {
      Widget bub(String text, Color bg, bool left) => DecoratedBox(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: left
                  ? const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24), bottomRight: Radius.circular(24), bottomLeft: Radius.circular(6))
                  : const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(24)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              child: Line(text, SplashFonts.sans(size: 24, weight: FontWeight.w700, height: 1, ls: -.01, color: const Color(0xFF1C1D55))),
            ),
          );
      return Center(
        child: _col(26, [
          SizedBox(
            width: 300,
            height: 124,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 14, child: Part('bd-l', child: bub('Hola', c.accent, true))),
              Positioned(right: 0, top: 50, child: Part('bd-r', child: bub('Hello', const Color(0xFF9FE3D2), false))),
              Positioned(left: 112, top: 24, child: Part('bd-mark', child: c.mark(size: 76))),
            ]),
          ),
          _lockup(c, SplashFonts.word(c.ink, size: 46)),
        ]),
      );
    },
    intro: (c) {
      // Each bubble's centre travels to the mark's centre (150, 62). The
      // HTML measures the bubbles (getBoundingClientRect): width = text +
      // 2 × 24 padding, height 24 + 2 × 14; left one at (0, 14), right one
      // flush right at top 50.
      double w(String t) => SplashFonts.measure(t, face: SplashFace.sans, size: 24, weight: FontWeight.w700, ls: -.01) + 48;
      final wl = w('Hola'), wr = w('Hello');
      Tk go(String part, double sx, double cx, double cy, num delay) {
        final dx = toFixed(150 - cx), dy = toFixed(62 - cy);
        return Tk(part, [
          Kf(o: 0, t: Tf(x: sx, s: .8), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(), off: .42),
          const Kf(o: 1, t: Tf(), off: .6, ease: Ease.inOut),
          Kf(o: 0, t: Tf(x: dx, y: dy, s: .5), off: 1),
        ], dur: 720, ease: Ease.linear, delay: delay);
      }

      return [
        go('bd-l', -60, wl / 2, 14 + 26, 0),
        go('bd-r', 60, 300 - wr / 2, 50 + 26, 90),
        Moves.scaleIn('bd-mark', 560, from: .8, spring: Spring.snappy),
        ..._nameIn(640),
      ];
    },
  ),

  // 3 — Mascot Hop ------------------------------------------------------------
  SplashDef(
    id: 'lrn-mascot-hop',
    cat: 'learning',
    sub: 'languages',
    name: 'Mascot Hop',
    line: 'A round, two-eyed mascot drops in, squashes once on landing, blinks, and the name rises below it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hopla', 'tagline': 'Little lessons, every day', 'mark': 'chat', 'bg': '#eaf0ff', 'ink': '#14224a', 'accent': '#3d63f2'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      return Center(
        child: _col(22, [
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 35,
                top: 136,
                width: 80,
                height: 12,
                child: Part('mh-shadow',
                    child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .14, c.bg), borderRadius: const BorderRadius.all(Radius.elliptical(40, 6))))),
              ),
              Positioned.fill(
                child: Part('mh-drop',
                    // transform-origin: 75px 142px
                    child: Part('mh-body',
                        origin: const Alignment(0, 142 / 75 - 1),
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned.fill(
                            child: SvgPaint(viewBox: vb, shapes: [
                              SvgShape.path('M44 34c-4-12 2-20 10-20 5 6 6 14 4 20M106 34c4-12-2-20-10-20-5 6-6 14-4 20', fill: c.accent),
                              SvgShape.circle(75, 84, 58, fill: c.accent),
                              const SvgShape.ellipse(75, 104, 34, 28, fill: _white, opacity: .22),
                            ]),
                          ),
                          // <g class="mh-eyes" style="transform-origin:75px 70px">
                          Positioned.fill(
                            child: Part('mh-eyes',
                                origin: const Alignment(0, 70 / 75 - 1),
                                child: SvgPaint(viewBox: vb, shapes: [
                                  const SvgShape.circle(54, 70, 15, fill: _white),
                                  const SvgShape.circle(96, 70, 15, fill: _white),
                                  SvgShape.circle(57, 72, 7, fill: c.ink),
                                  SvgShape.circle(99, 72, 7, fill: c.ink),
                                  const SvgShape.circle(59.5, 69, 2.4, fill: _white),
                                  const SvgShape.circle(101.5, 69, 2.4, fill: _white),
                                ])),
                          ),
                          const Positioned.fill(
                            child: SvgPaint(viewBox: vb, shapes: [
                              SvgShape.path('M66 92h18l-9 9z', fill: Color(0xFFFFB53B), stroke: Color(0xFFFFB53B), width: 3, cap: StrokeCap.butt),
                            ]),
                          ),
                        ]))),
              ),
            ]),
          ),
          _lockup(c, SplashFonts.wordSans(c.ink, size: 46)),
        ]),
      );
    },
    intro: (c) {
      const n = 10, t = 340, d = 20;
      // Gravity: y = −220·(1 − t²), linear timing sampled into keyframes.
      final fall = [
        for (var i = 0; i <= n; i++) Kf(off: i / n, o: math.min(1.0, i / n * 4), t: Tf(y: i == n ? 0 : toFixed(-220 * (1 - (i / n) * (i / n))))),
      ];
      return [
        Tk('mh-shadow', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: 1, t: Tf(sx: 1))], dur: t, ease: Ease.cb(.5, 0, .9, .6), delay: d),
        Tk('mh-drop', fall, dur: t, ease: Ease.linear, delay: d),
        Tk('mh-body', const [
          Kf(t: Tf(sx: 1, sy: 1), ease: Ease.out),
          Kf(t: Tf(sx: 1.14, sy: .84), off: .28, ease: Ease.out),
          Kf(t: Tf(sx: .96, sy: 1.05), off: .64, ease: Ease.out),
          Kf(t: Tf(sx: 1, sy: 1)),
        ], dur: 320, ease: Ease.linear, delay: d + t),
        Tk('mh-eyes', const [
          Kf(t: Tf(sy: 1), ease: Ease.inOut),
          Kf(t: Tf(sy: .1), off: .45, ease: Ease.inOut),
          Kf(t: Tf(sy: 1)),
        ], dur: 180, ease: Ease.linear, delay: 700),
        ..._nameIn(600),
      ];
    },
  ),

  // 4 — Accent Drop -----------------------------------------------------------
  SplashDef(
    id: 'lrn-accent-drop',
    cat: 'learning',
    sub: 'languages',
    name: 'Accent Drop',
    line: 'The wordmark appears; an acute accent falls onto its last vowel and settles with a soft touch.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Parle', 'tagline': 'Say it the way it sounds', 'mark': 'chat', 'bg': '#f6f1ea', 'ink': '#1d1b2e', 'accent': '#d8402f'},
    build: (c) {
      final b = c.a.brand;
      var idx = 0;
      for (var i = 0; i < b.length; i++) {
        if ('aeiouAEIOU'.contains(b[i])) idx = i;
      }
      final st = SplashFonts.word(c.ink, size: 64);
      final pre = b.isEmpty ? '' : b.substring(0, idx), ch = b.isEmpty ? '' : b[idx], post = b.isEmpty ? '' : b.substring(idx + 1);
      // The vowel is an inline-block span; the accent sits at left 50 %
      // − 9 px (its 20 px box centred 1 px right of the span's centre), 3 px
      // above the span's top.
      final word = FitWidth(child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (pre.isNotEmpty) Line(pre, st),
        Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          Line(ch, st),
          Positioned(
            top: -3,
            child: Transform.translate(
              offset: const Offset(1, 0),
              child: Part('ad-acc',
                  child: SvgPaint(width: 20, height: 24, viewBox: const Rect.fromLTWH(0, 0, 20, 24), shapes: [
                    SvgShape.path('M4 21 15 4', stroke: c.accent, width: 5.5),
                  ])),
            ),
          ),
        ]),
        if (post.isNotEmpty) Line(post, st),
      ]));
      return Center(
        child: _col(14, [
          Part('ad-word', child: Padding(padding: const EdgeInsets.only(top: 10), child: word)),
          Part('ad-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('ad-word', const [Kf(o: 0, t: Tf(y: 10), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 480, ease: Ease.out),
      Tk('ad-acc', [
        Kf(o: 0, t: const Tf(y: -150, rot: -40), off: 0, ease: Ease.cb(.5, 0, .85, .5)),
        Kf(o: 1, t: const Tf(y: -90, rot: -22), off: .22, ease: Ease.cb(.4, .1, .85, .6)),
        const Kf(o: 1, t: Tf(), off: .62, ease: Ease.out),
        const Kf(o: 1, t: Tf(y: -5), off: .8, ease: Ease.inOut),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 380),
      _fadeUp('ad-tag', 620, 320, 6),
    ],
  ),

  // 5 — Script Morph ----------------------------------------------------------
  SplashDef(
    id: 'lrn-script-morph',
    cat: 'learning',
    sub: 'languages',
    name: 'Script Morph',
    line: 'Inside a fine ring one letter dissolves from Latin D to Greek Δ to Cyrillic Д, then settles as the monogram.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Dialekta', 'tagline': 'Read every alphabet', 'mark': 'monogram', 'bg': '#15161d', 'ink': '#f1ece3', 'accent': '#c9a46a'},
    build: (c) {
      const glyphs = ['D', 'Δ', 'Д'];
      final g = SplashFonts.sans(size: 66, weight: FontWeight.w400, color: c.ink, height: 1);
      final b = c.a.brand;
      return Center(
        child: _col(30, [
          SizedBox(
            width: 140,
            height: 140,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('sm-ring',
                    builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 140), draw: v.draw, shapes: [
                          SvgShape.circle(70, 70, 67, stroke: c.accent, width: 1.5, start: -90),
                        ])),
              ),
              for (var i = 0; i < glyphs.length; i++) Positioned.fill(child: Part('sm-g$i', child: Center(child: Line(glyphs[i], g)))),
              Positioned.fill(
                child: Part('sm-logo',
                    child: Center(
                        child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Line(b.isEmpty ? '' : b[0], SplashFonts.display(size: 70, weight: FontWeight.w600, color: c.accent, height: 1))))),
              ),
            ]),
          ),
          _lockup(c, SplashFonts.word(c.ink, size: 44, weight: FontWeight.w400, ls: .01)),
        ]),
      );
    },
    intro: (c) {
      const p = 200, d = 30, x = 130;
      Tk glyph(int i) => Tk('sm-g$i', const [
            Kf(o: 0, blur: 5, off: 0, ease: Ease.out),
            Kf(o: 1, blur: 0, off: x / (p + x)),
            Kf(o: 1, blur: 0, off: p / (p + x), ease: Ease.inOut),
            Kf(o: 0, blur: 5, off: 1),
          ], dur: p + x, ease: Ease.linear, delay: d + i * p);
      return [
        Tk.draw('sm-ring', dur: 760, ease: Ease.inOut),
        for (var i = 0; i < 3; i++) glyph(i),
        Tk('sm-logo', const [Kf(o: 0, blur: 5), Kf(o: 1, blur: 0)], dur: 200, ease: Ease.out, delay: d + 3 * p),
        ..._nameIn(640),
      ];
    },
  ),

  // 6 — Swatch Ribbon ---------------------------------------------------------
  SplashDef(
    id: 'lrn-swatch-ribbon',
    cat: 'learning',
    sub: 'languages',
    name: 'Swatch Ribbon',
    line: 'A ribbon of colour swatches slides in; the saffron one in the middle opens into the whole background.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tinta', 'tagline': 'Every language has a colour', 'mark': 'globe', 'bg': '#f5f0e8', 'ink': '#1c1a2e', 'accent': '#ffc24b'},
    build: (c) {
      final cols = [const Color(0xFF2F5D8A), const Color(0xFFE2574C), const Color(0xFF3C9A6E), c.accent, const Color(0xFF8A5CC7), const Color(0xFFF08BB0), const Color(0xFF1F7F86)];
      return Stack(fit: StackFit.expand, children: [
        // left: 50 %; top: 50 %; margin: −44px 0 0 −260px; width 520.
        StageBox(children: [
          Positioned(
            left: 195 - 260,
            top: 422 - 44,
            width: 520,
            height: 88,
            child: Part('sr-rib',
                child: Row(children: [
                  for (var i = 0; i < cols.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    SizedBox(width: 64, height: 88, child: DecoratedBox(decoration: BoxDecoration(color: cols[i], borderRadius: BorderRadius.circular(14)))),
                  ],
                ])),
          ),
        ]),
        Part('sr-fill', child: ColoredBox(color: c.accent)),
        Center(child: _lockup(c, SplashFonts.wordSans(c.ink, size: 50), tag: cmix(c.ink, .84, c.accent))),
      ]);
    },
    intro: (c) {
      // inset(378px 163px 378px 163px round 14px) on the 390 × 844 phone =
      // the middle swatch: 50 % − 44 px top / bottom, 50 % − 32 px sides.
      const rect = ClipInset(Len(-44, .5), Len(-32, .5), Len(-44, .5), Len(-32, .5), radius: 14);
      return [
        Tk('sr-rib', const [
          Kf(o: 0, t: Tf(x: 300), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(x: 219), off: .16, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 520, ease: Ease.linear),
        Tk('sr-fill', const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: 500),
        Tk('sr-fill', const [Kf(clip: rect), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0)))], dur: 340, ease: Ease.inOut, delay: 500),
        ..._nameIn(680, 300),
      ];
    },
  ),

  // 7 — Alphabet Blocks (kids) ------------------------------------------------
  SplashDef(
    id: 'lrn-alphabet-blocks',
    cat: 'learning',
    sub: 'kids',
    name: 'Alphabet Blocks',
    line: 'A, B and C toy blocks tumble in and land in a row; a fourth block with the logo stacks on top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stackaroo', 'tagline': 'Letters you can play with', 'mark': 'star', 'bg': '#fff4d9', 'ink': '#2b1a40', 'accent': '#e8503d'},
    build: (c) {
      final letter = SplashFonts.sans(size: 40, weight: FontWeight.w800, color: _white, height: 1);
      Widget blk(String part, double x, double y, Color bg, Widget inner) => Positioned(left: x, top: y, child: Part(part, child: _block(bg, inner)));
      return Center(
        child: _col(30, [
          SizedBox(
            width: 216,
            height: 140,
            child: Stack(clipBehavior: Clip.none, children: [
              blk('ab-a', 0, 72, c.accent, Line('A', letter)),
              blk('ab-bb', 74, 72, const Color(0xFF168A74), Line('B', letter)),
              blk('ab-c', 148, 72, const Color(0xFF3A66D8), Line('C', letter)),
              blk('ab-top', 74, 0, const Color(0xFFFFC53D), c.mark(size: 42, color: const Color(0xFF2B1A40))),
            ]),
          ),
          _lockup(c, SplashFonts.wordSans(c.ink, size: 46, weight: FontWeight.w800)),
        ]),
      );
    },
    intro: (c) {
      Tk tumble(String part, double rot, num delay) => Tk(part, [
            Kf(o: 0, t: Tf(y: -240, rot: rot), off: 0, ease: Ease.linear),
            Kf(o: 1, t: Tf(y: -200, rot: rot * .9), off: .1, ease: Ease.cb(.45, 0, .9, .55)),
            const Kf(o: 1, t: Tf(), off: .6, ease: Ease.out),
            Kf(o: 1, t: Tf(y: -12, rot: rot > 0 ? -2 : 2), off: .8, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 480, ease: Ease.linear, delay: delay);
      return [
        tumble('ab-a', -34, 0),
        tumble('ab-bb', 28, 110),
        tumble('ab-c', -24, 220),
        tumble('ab-top', 30, 380),
        ..._nameIn(640),
      ];
    },
  ),

  // 8 — Crayon Scribble (kids) ------------------------------------------------
  SplashDef(
    id: 'lrn-crayon-scribble',
    cat: 'learning',
    sub: 'kids',
    name: 'Crayon Scribble',
    line: 'A crayon draws a hand-wobbly star in one stroke, lifts away, and the name rises under the drawing.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Doodlebug', 'tagline': 'Draw, trace, learn', 'mark': 'star', 'bg': '#fdf6ea', 'ink': '#24304d', 'accent': '#ff7a3d'},
    build: (c) {
      const shade = Color(0xFFC94F1C);
      final line = svgPath(_csD);
      return Center(
        child: _col(24, [
          SizedBox(
            width: 160,
            height: 160,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('cs-line',
                    builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 160), draw: v.draw, shapes: [
                          SvgShape.fromPath(line, stroke: c.accent, width: 9),
                          // transform="translate(1.6 1.2)"
                          SvgShape.fromPath(line.shift(const Offset(1.6, 1.2)), stroke: shade, width: 2.5, opacity: .45),
                        ])),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: 0,
                height: 0,
                child: Part('cs-pos',
                    child: Part('cs-lift',
                        child: Transform(
                          // rotate(32deg) scale(1.3), transform-origin 0 0
                          transform: Matrix4.rotationZ(32 * math.pi / 180)..scaleByDouble(1.3, 1.3, 1, 1),
                          child: _point([
                            Positioned(
                              left: -13,
                              top: -94,
                              width: 26,
                              height: 96,
                              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 26, 96), shapes: [
                                SvgShape.rect(4, 6, 18, 74, rx: 4, fill: c.accent),
                                const SvgShape.rect(4, 24, 18, 38, fill: _white),
                                SvgShape.path('M4 32h18M4 54h18', stroke: c.accent, width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                                const SvgShape.path('M4 78h18l-7 14q-2 3-4 0z', fill: shade),
                              ]),
                            ),
                          ]),
                        ))),
              ),
            ]),
          ),
          _lockup(c, SplashFonts.wordSans(c.ink, size: 46, weight: FontWeight.w800)),
        ]),
      );
    },
    intro: (c) {
      final poly = _csPoly, segs = <double>[];
      var total = 0.0;
      for (var i = 1; i < poly.length; i++) {
        final dx = poly[i].$1 - poly[i - 1].$1, dy = poly[i].$2 - poly[i - 1].$2;
        final l = math.sqrt(dx * dx + dy * dy);
        segs.add(l);
        total += l;
      }
      (double, double) at(double f) {
        var d = f * total;
        for (var i = 0; i < segs.length; i++) {
          if (d <= segs[i] || i == segs.length - 1) {
            final t = math.min(1.0, d / segs[i]);
            return (poly[i].$1 + (poly[i + 1].$1 - poly[i].$1) * t, poly[i].$2 + (poly[i + 1].$2 - poly[i].$2) * t);
          }
          d -= segs[i];
        }
        return poly.last;
      }

      const n = 40, t = 660, d = 40;
      final ks = [for (var i = 0; i <= n; i++) _io(i / n)];
      return [
        // strokeDashoffset 1 − q ('1 1' → engine.js '1 2', the first at 1.02).
        Tk('cs-line', [for (var i = 0; i <= n; i++) Kf(off: i / n, draw: i == 0 ? -.02 : ks[i])], dur: t, ease: Ease.linear, delay: d),
        Tk('cs-pos', [
          for (var i = 0; i <= n; i++)
            () {
              final (x, y) = at(ks[i]);
              return Kf(off: i / n, t: Tf(x: toFixed(x), y: toFixed(y)));
            }(),
        ], dur: t, ease: Ease.linear, delay: d),
        Tk('cs-lift', const [
          Kf(o: 0, t: Tf(x: 10, y: -10), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .12),
          Kf(o: 1, t: Tf(), off: .78, ease: Ease.out),
          Kf(o: 0, t: Tf(x: 28, y: -36), off: 1),
        ], dur: 880, ease: Ease.linear),
        ..._nameIn(620),
      ];
    },
  ),

  // 9 — Star Shower (kids) ----------------------------------------------------
  SplashDef(
    id: 'lrn-star-shower',
    cat: 'learning',
    sub: 'kids',
    name: 'Star Shower',
    line: 'Three reward stars arc up from below and settle in a row above the name; the big middle one gives one happy pop.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Twinkle', 'tagline': 'Learning that feels like play', 'mark': 'star', 'bg': '#3b2b8f', 'ink': '#ffffff', 'accent': '#ffcf3f'},
    build: (c) {
      Widget star(String part, double x, double y, double s) => Positioned(left: x - s / 2, top: y - s / 2, child: Part(part, child: _star(c.accent, s)));
      return Center(
        child: _col(22, [
          SizedBox(
            width: 250,
            height: 110,
            child: Stack(clipBehavior: Clip.none, children: [
              star('ss-l', 50, 66, 64),
              star('ss-r', 200, 66, 64),
              star('ss-m', 125, 50, 92),
            ]),
          ),
          _lockup(c, SplashFonts.wordSans(c.ink, size: 48, weight: FontWeight.w800)),
        ]),
      );
    },
    intro: (c) {
      // Each star rides a quadratic arc from below the screen to its seat,
      // spinning once on the way (ease-out sampled into keyframes).
      Tk arc(String part, double sx, double sy, double cx, double cy, double spin, num delay, [int dur = 560]) {
        const n = 16;
        return Tk(part, [
          for (var i = 0; i <= n; i++)
            () {
              final p = _outCubic(i / n), u = 1 - p;
              final x = u * u * sx + 2 * u * p * cx, y = u * u * sy + 2 * u * p * cy;
              return Kf(off: i / n, o: math.min(1.0, i / n * 5), t: i == n ? const Tf() : Tf(x: toFixed(x), y: toFixed(y), rot: toFixed(spin * u)));
            }(),
        ], dur: dur, ease: Ease.linear, delay: delay);
      }

      return [
        arc('ss-l', -150, 360, -170, -60, -216, 0),
        arc('ss-r', 150, 360, 170, -60, 216, 100),
        arc('ss-m', 0, 420, -60, -140, 144, 160, 570),
        Tk('ss-m', const [
          Kf(t: Tf(s: 1), ease: Ease.out),
          Kf(t: Tf(s: 1.14), off: .4, ease: Ease.inOut),
          Kf(t: Tf(s: 1)),
        ], dur: 260, ease: Ease.linear, delay: 730, add: true),
        ..._nameIn(640),
      ];
    },
  ),

  // 10 — Peekaboo (kids) ------------------------------------------------------
  SplashDef(
    id: 'lrn-peekaboo',
    cat: 'learning',
    sub: 'kids',
    name: 'Peekaboo',
    line: 'A friendly round character peeks up over a little hill — eyes first, then all of it — and waves hello.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pipkin', 'tagline': 'Hello, little learner', 'mark': 'star', 'bg': '#ffe9ef', 'ink': '#3a1330', 'accent': '#ff5c8a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 170);
      const dark = Color(0xFF1D1430), cheek = Color(0xFFFF8FB0);
      return Center(
        child: _col(22, [
          const SizedBox(
            width: 260,
            height: 170,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 22,
                child: ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 60,
                      top: 18,
                      width: 140,
                      height: 170,
                      child: Part('pk-char',
                          child: Stack(clipBehavior: Clip.none, children: [
                            // <g class="pk-arm" style="transform-origin:112px 96px">
                            Positioned.fill(
                              child: Part('pk-arm',
                                  origin: Alignment(112 / 70 - 1, 96 / 85 - 1),
                                  child: SvgPaint(viewBox: vb, shapes: [
                                    SvgShape.path('M108 98 126 56', stroke: Color(0xFF1F9E90), width: 16),
                                    SvgShape.circle(127, 52, 11, fill: Color(0xFF25B3A3)),
                                  ])),
                            ),
                            Positioned.fill(
                              child: SvgPaint(viewBox: vb, shapes: [
                                SvgShape.path('M18 170V76a52 52 0 0 1 104 0v94z', fill: Color(0xFF25B3A3)),
                                SvgShape.circle(50, 72, 13, fill: _white),
                                SvgShape.circle(90, 72, 13, fill: _white),
                                SvgShape.circle(52, 75, 6.5, fill: dark),
                                SvgShape.circle(92, 75, 6.5, fill: dark),
                                SvgShape.circle(54, 72, 2.2, fill: _white),
                                SvgShape.circle(94, 72, 2.2, fill: _white),
                                SvgShape.ellipse(36, 96, 8, 5, fill: cheek, opacity: .85),
                                SvgShape.ellipse(104, 96, 8, 5, fill: cheek, opacity: .85),
                                SvgShape.path('M58 98q12 12 24 0', stroke: dark, width: 4.5),
                              ]),
                            ),
                          ])),
                    ),
                  ]),
                ),
              ),
              Positioned(
                left: 0,
                top: 170 - 46,
                width: 260,
                height: 46,
                child: Part('pk-hill',
                    child: SvgPaint(viewBox: Rect.fromLTWH(0, 0, 260, 46), shapes: [
                      SvgShape.path('M8 40C40 10 90 4 130 4s90 6 122 36a6 6 0 0 1-4 6H12a6 6 0 0 1-4-6z', fill: Color(0xFFFFC2D3)),
                    ])),
              ),
            ]),
          ),
          _lockup(c, SplashFonts.wordSans(c.ink, size: 48, weight: FontWeight.w800)),
        ]),
      );
    },
    intro: (c) => [
      Tk('pk-hill', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out),
      Tk('pk-char', [
        const Kf(t: Tf(y: 150), off: 0, ease: Ease.out),
        const Kf(t: Tf(y: 40), off: .34),
        Kf(t: const Tf(y: 40), off: .52, ease: Ease.cb(.34, 1.3, .64, 1)),
        const Kf(t: Tf(), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 120),
      Tk('pk-arm', const [
        Kf(t: Tf(), ease: Ease.inOut),
        Kf(t: Tf(rot: -22), ease: Ease.inOut),
        Kf(t: Tf(rot: 14), ease: Ease.inOut),
        Kf(t: Tf(rot: -14), ease: Ease.inOut),
        Kf(t: Tf()),
      ], dur: 380, ease: Ease.linear, delay: 580),
      ..._nameIn(640),
    ],
  ),
];
