// Learning splashes D (variants/lrn-d.js) — coding, music and flashcards.
// Calm, for adults: no bounce on the name, no strobing (the equaliser and the
// piano run move smoothly, every key presses once). Everything is drawn in
// the args colours — no photos, no emoji, no real marks.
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

// ---- Local helpers (the lrn-d.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// lrn-d.js `fadeUp` (default 320 ms, dy 10), `fadeIn` (240) and `fadeOut` (200).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 240]) => Moves.fadeIn(part, delay, dur);
Tk _fadeOut(String part, num delay, [int dur = 200]) => Moves.fadeOut(part, delay, dur);

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// lrn-d.js `lockup(c, {cls, size, gap: 10, style})`: the name over the tagline.
Widget _lockup(SplashCtx c, {String cls = '', double size = 46, FontWeight? weight}) {
  final style = switch (cls) {
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size, weight: weight ?? FontWeight.w600),
  };
  return _col(10, [
    Part('ld-word', child: Line(c.a.brand, style)),
    Part('ld-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// lrn-d.js `nameIn(c, delay, dur = 320)`.
List<Tk> _nameIn(num delay, [int dur = 320]) => [
      _fadeUp('ld-word', delay, dur, 10),
      _fadeUp('ld-tag', delay + 60, math.min(300, 1000 - delay.toInt() - 60), 6),
    ];

/// A box placed at (x, y) with size (w, h) in a [Stack].
Widget _at(double x, double y, double w, double h, Widget child) => Positioned(left: x, top: y, width: w, height: h, child: child);

/// lrn-block-snap: one puzzle-shaped code block of width [w] (viewBox w × 46).
String _blockPath(double w) {
  String n(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
  return 'M0 6Q0 0 6 0H14L19 5H33L38 0H${n(w - 6)}Q${n(w)} 0 ${n(w)} 6V34Q${n(w)} 40 ${n(w - 6)} 40H38L33 45H19L14 40H6Q0 40 0 34Z';
}

/// lrn-memory-match's face-down tile: `radial-gradient(circle, rgba(255,255,
/// 255,.2) 1.6px, transparent 2px)` tiled 16 × 16 from 4px 4px — a dot of
/// radius 2 at every tile centre (12 + 16k), solid to 1.6 px.
class _DotGrid extends CustomPainter {
  const _DotGrid();
  @override
  void paint(Canvas canvas, Size size) {
    const c0 = Color.fromRGBO(255, 255, 255, .2), c1 = Color.fromRGBO(255, 255, 255, 0);
    for (var y = -4.0; y < size.height + 8; y += 16) {
      for (var x = -4.0; x < size.width + 8; x += 16) {
        final o = Offset(x, y);
        final p = Paint()..shader = const RadialGradient(colors: [c0, c0, c1], stops: [0, .8, 1]).createShader(Rect.fromCircle(center: o, radius: 2));
        canvas.drawCircle(o, 2, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGrid old) => false;
}

final List<SplashDef> learningD = [
  // ===================== CODING ===============================================

  // 1 — Block Snap -----------------------------------------------------------
  SplashDef(
    id: 'lrn-block-snap',
    cat: 'learning',
    sub: 'coding',
    name: 'Block Snap',
    line: 'Three code blocks slide in from alternate sides and click into one stack; the name settles under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stackwise', 'tagline': 'Code that clicks together', 'mark': 'monogram', 'bg': '#10213a', 'ink': '#f3f6fb', 'accent': '#f4b350'},
    build: (c) {
      const ws = [204.0, 168.0, 188.0];
      final col = [c.accent, const Color(0xFF3CC6A8), const Color(0xFF9A86F7)];
      const dark = Color(0xFF0D1A2E), pill = _white;
      const parts = [
        [SvgShape.rect(54, 13, 40, 7, rx: 3.5, fill: dark, opacity: .55), SvgShape.rect(104, 10, 62, 20, rx: 10, fill: pill, opacity: .92)],
        [SvgShape.rect(54, 13, 28, 7, rx: 3.5, fill: dark, opacity: .5), SvgShape.rect(92, 10, 44, 20, rx: 10, fill: pill, opacity: .92)],
        [
          SvgShape.rect(54, 13, 52, 7, rx: 3.5, fill: dark, opacity: .5),
          SvgShape.circle(132, 20, 10, fill: pill, opacity: .92),
          SvgShape.rect(148, 16, 22, 7, rx: 3.5, fill: dark, opacity: .5),
        ],
      ];
      Widget block(int i) => _at(
            0,
            i * 40.0,
            ws[i],
            46,
            Part('bs-b$i',
                child: SvgPaint(viewBox: Rect.fromLTWH(0, 0, ws[i], 46), shapes: [
                  // SVG's own caps / joins (butt / miter) on the notched outline.
                  SvgShape.path(_blockPath(ws[i]), fill: col[i], stroke: cmix(col[i], .7, _black), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  const SvgShape.rect(14, 13, 28, 7, rx: 3.5, fill: dark, opacity: .55),
                  ...parts[i],
                ])),
          );
      return Center(
        child: _col(34, [
          // z-index 3 − i: the first block is on top.
          SizedBox(width: 204, height: 125, child: Stack(clipBehavior: Clip.none, children: [block(2), block(1), block(0)])),
          _lockup(c, cls: 'grotesk', size: 46),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++)
        Tk('bs-b$i', [
          Kf(o: 0, t: Tf(x: i.isOdd ? 64 : -64, y: -10), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(y: -6), off: .72, ease: Ease.out),
          const Kf(o: 1, t: Tf(), off: 1),
        ], dur: 380, ease: Ease.linear, delay: 20 + i * 140),
      ..._nameIn(600),
    ],
  ),

  // 2 — Compile Tick ---------------------------------------------------------
  SplashDef(
    id: 'lrn-compile-tick',
    cat: 'learning',
    sub: 'coding',
    name: 'Compile Tick',
    line: 'A build bar fills, gives way to a check that draws itself, and the name lands under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Buildpass', 'tagline': 'Every lesson runs green', 'mark': 'check', 'bg': '#0c1512', 'ink': '#e8f1ec', 'accent': '#4ade80'},
    build: (c) => Center(
      child: _col(30, [
        SizedBox(
          width: 224,
          height: 88,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              right: 0,
              top: 39,
              height: 10,
              child: Part('ct-track',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.ink, .14, transparent), borderRadius: BorderRadius.circular(5)),
                      child: Part('ct-fill',
                          origin: Alignment.centerLeft,
                          child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(5)), child: const SizedBox.expand())),
                    ),
                  )),
            ),
            // The mark is centred in the 224 × 88 grid: left 68.
            _at(
                68,
                0,
                88,
                88,
                Builder(
                    builder: (ctx) => c.mark(size: 88, color: c.accent, drawEach: [Part.valuesOf(ctx, 'ct-ring').draw, Part.valuesOf(ctx, 'ct-tick').draw]))),
          ]),
        ),
        _lockup(c, cls: 'grotesk', size: 46),
      ]),
    ),
    intro: (c) => [
      // The track: in at once, out when the build is done (one animation, so frame 0 stays clear).
      Tk('ct-track', const [
        Kf(o: 0, t: Tf(sx: 1), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1), off: .23),
        Kf(o: 1, t: Tf(sx: 1), off: .725, ease: Ease.exit),
        Kf(o: 0, t: Tf(sx: .4), off: 1),
      ], dur: 800, ease: Ease.linear),
      // Fills in two pushes, like a real build: quick, a beat, then done.
      Tk('ct-fill', const [
        Kf(t: Tf(sx: 0), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: .62), off: .5, ease: Ease.inOut),
        Kf(t: Tf(sx: 1), off: 1),
      ], dur: 500, ease: Ease.linear, delay: 60),
      Moves.draw('ct-ring', 600, 320, Ease.out),
      Moves.draw('ct-tick', 720, 240, Ease.out),
      ..._nameIn(640),
    ],
  ),

  // ===================== MUSIC ================================================

  // 3 — Stave Notes ----------------------------------------------------------
  SplashDef(
    id: 'lrn-stave-notes',
    cat: 'learning',
    sub: 'music',
    name: 'Stave Notes',
    line: 'Five lines draw, notes drop onto them in rhythm; the stave falls away and the last note, ringed, is the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Staveline', 'tagline': 'Sight-reading, note by note', 'mark': 'wave', 'bg': '#f6f1e7', 'ink': '#1d1a2e', 'accent': '#6b4bd8'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 84);
      const ys = [24.0, 38.0, 52.0, 66.0, 80.0];
      const notes = [(56.0, 73.0), (244.0, 45.0), (102.0, 59.0), (198.0, 66.0)];
      // <g transform="translate(x y)">: an ellipse turned −22° and its stem.
      Widget note(double x, double y, Color fill) => SvgPaint(viewBox: vb, shapes: [
            SvgShape.ellipse(x, y, 9.5, 6.6, rot: -22, fill: fill),
            SvgShape.rect(x + 7.2, y - 38, 2.6, 37, rx: 1.3, fill: fill),
          ]);
      return Center(
        child: _col(22, [
          SizedBox(
            width: 300,
            height: 84,
            child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
              Part('sn-staff',
                  child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                    for (var i = 0; i < ys.length; i++)
                      Part.builder('sn-l$i',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M18 ${ys[i].toInt()}H282', stroke: c.ink, width: 1.5, opacity: .38)])),
                    for (var i = 0; i < notes.length; i++) Part('sn-n$i', child: note(notes[i].$1, notes[i].$2, c.ink)),
                  ])),
              Part.builder('sn-ring', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(151, 34, 34, stroke: c.accent, width: 2.5, start: -90)])),
              Part('sn-last', child: note(150, 52, c.accent)),
            ]),
          ),
          _lockup(c, size: 48),
        ]),
      );
    },
    intro: (c) {
      Tk drop(String part, num delay) => Tk(part, const [Kf(o: 0, t: Tf(y: -26)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: delay);
      return [
        for (var i = 0; i < 5; i++) Moves.draw('sn-l$i', i * 26, 300, Ease.out),
        for (var i = 0; i < 4; i++) drop('sn-n$i', 150 + i * 90),
        drop('sn-last', 510),
        _fadeOut('sn-staff', 660, 240),
        Moves.draw('sn-ring', 640, 320, Ease.out),
        ..._nameIn(640),
      ];
    },
  ),

  // 4 — Piano Run ------------------------------------------------------------
  SplashDef(
    id: 'lrn-piano-run',
    cat: 'learning',
    sub: 'music',
    name: 'Piano Run',
    line: 'Ten ivory keys press once each in a quick run left to right, then the name settles beneath the keyboard.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Ivorie', 'tagline': 'Piano, at your own pace', 'mark': 'wave', 'bg': '#16130f', 'ink': '#f5efe3', 'accent': '#d4a24a'},
    build: (c) {
      const n = 10, kw = 26.0, g = 3.0, bw = 16.0;
      const keyR = BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(2), bottomLeft: Radius.circular(7), bottomRight: Radius.circular(7));
      const blackR = BorderRadius.only(bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4));
      return Center(
        child: _col(20, [
          Part('pr-board',
              child: SizedBox(
                width: n * kw + (n - 1) * g,
                height: 124,
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < n; i++)
                    _at(
                      i * (kw + g),
                      0,
                      kw,
                      124,
                      Part('pr-k$i',
                          origin: Alignment.topCenter,
                          child: ClipRRect(
                            borderRadius: keyR,
                            child: ColoredBox(
                              color: const Color(0xFFF3EDE1),
                              child: Part('pr-hi$i', child: ColoredBox(color: c.accent, child: const SizedBox.expand())),
                            ),
                          )),
                    ),
                  for (final i in const [0, 1, 3, 4, 5, 7, 8])
                    _at(
                      (i + 1) * (kw + g) - g / 2 - bw / 2,
                      0,
                      bw,
                      74,
                      const DecoratedBox(
                        decoration: BoxDecoration(
                            color: Color(0xFF0B0907), borderRadius: blackR, boxShadow: [BoxShadow(color: Color(0xFF16130F), spreadRadius: 1.5)]),
                      ),
                    ),
                  Positioned(
                    left: -6,
                    right: -6,
                    top: -6,
                    height: 5,
                    child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3))),
                  ),
                ]),
              )),
          _lockup(c, size: 50, weight: FontWeight.w500),
        ]),
      );
    },
    intro: (c) {
      const step = 42, start = 230;
      return [
        _fadeUp('pr-board', 0, 320, 14),
        // Each key presses once: a soft dip and a gold wash that fades back.
        for (var i = 0; i < 10; i++)
          Tk('pr-k$i', const [
            Kf(t: Tf(sy: 1), off: 0, ease: Ease.out),
            Kf(t: Tf(sy: .97), off: .3, ease: Ease.out),
            Kf(t: Tf(sy: 1), off: 1),
          ], dur: 260, ease: Ease.linear, delay: start + i * step),
        for (var i = 0; i < 10; i++)
          Tk('pr-hi$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: .8, off: .3, ease: Ease.out),
            Kf(o: 0, off: 1),
          ], dur: 300, ease: Ease.linear, delay: start + i * step),
        ..._nameIn(630),
      ];
    },
  ),

  // 5 — String Pluck ---------------------------------------------------------
  SplashDef(
    id: 'lrn-string-pluck',
    cat: 'learning',
    sub: 'music',
    name: 'String Pluck',
    line: 'A string draws taut, is plucked, rings out with a damped wobble and settles as the underline the name rises from.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fretwell', 'tagline': 'Guitar lessons that stick', 'mark': 'wave', 'bg': '#2a1a12', 'ink': '#f7ead9', 'accent': '#e0954a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 16);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // overflow: hidden over padding 4 12 2: the name rises out of it.
          ClipRect(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
              child: Part('sp-pl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52, weight: FontWeight.w500))),
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: 260,
            height: 16,
            child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
              Part.builder('sp-pl-line', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M10 8H250', stroke: c.accent, width: 3)])),
              // scaleY(s) about (130, 8) with vector-effect: non-scaling-stroke:
              // the geometry scales (the control point's y), the 3 px stroke
              // does not — so the path is transformed (`tfPath`), not the paint.
              Builder(builder: (ctx) {
                final v = Part.valuesOf(ctx, 'sp-pl-curve');
                final path = tfPath(svgPath('M10 8Q130 38 250 8'), v.t, origin: const Offset(130, 8), size: vb.size);
                return Opacity(opacity: v.o, child: SvgPaint(viewBox: vb, shapes: [SvgShape.fromPath(path, stroke: c.accent, width: 3)]));
              }),
              Part('sp-pl-peg', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(10, 8, 4.5, fill: c.ink), SvgShape.circle(250, 8, 4.5, fill: c.ink)])),
            ]),
          ),
          const SizedBox(height: 2 + 12),
          Part('sp-pl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const t0 = 300, dur = 600, n = 36;
      // Pull down (first 16 %), then a damped ring: e^(−kτ)·cos(2πfτ).
      final frames = List.generate(n + 1, (i) {
        final u = i / n;
        const pull = .16;
        double s;
        if (u <= pull) {
          s = 1 - math.pow(1 - u / pull, 2).toDouble();
        } else {
          final tau = (u - pull) * dur / 1000;
          s = math.exp(-6.4 * tau) * math.cos(2 * math.pi * 7.5 * tau);
        }
        return Kf(off: u, t: Tf(sy: i == n ? 0.001 : toFixed(s, 4)));
      });
      return [
        _fadeIn('sp-pl-peg', 0, 200),
        Moves.draw('sp-pl-line', 20, 280, Ease.out),
        Tk('sp-pl-curve', const [Kf(o: 0, off: 0), Kf(o: 1, off: .002), Kf(o: 1, off: .998), Kf(o: 0, off: 1)], dur: dur, ease: Ease.linear, delay: t0),
        Tk('sp-pl-line', const [Kf(o: 1, off: 0), Kf(o: 0, off: .002), Kf(o: 0, off: .998), Kf(o: 1, off: 1)], dur: dur, ease: Ease.linear, delay: t0),
        Tk('sp-pl-curve', frames, dur: dur, ease: Ease.linear, delay: t0),
        Tk('sp-pl-word', const [Kf(t: Tf(yp: 1.1)), Kf(t: Tf())], dur: 440, ease: Ease.drawer, delay: 480),
        _fadeUp('sp-pl-tag', 660, 300, 6),
      ];
    },
  ),

  // 6 — Equaliser ------------------------------------------------------------
  SplashDef(
    id: 'lrn-equaliser',
    cat: 'learning',
    sub: 'music',
    name: 'Equaliser',
    line: 'Five rounded bars rise and sway in an easy decaying rhythm, then settle into the logo’s profile above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Amplo', 'tagline': 'Train your ear, daily', 'mark': 'wave', 'bg': '#110f26', 'ink': '#ffffff', 'accent': '#ff7a8f'},
    build: (c) => Center(
      child: _col(26, [
        SizedBox(
          height: 88,
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              Part('eq-b$i',
                  origin: Alignment.bottomCenter,
                  child: Container(
                    width: 14,
                    height: 88,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [c.accent, const Color(0xFFFFB47A)]),
                    ),
                  )),
            ],
          ]),
        ),
        _lockup(c, cls: 'sans', size: 48),
      ]),
    ),
    intro: (c) {
      const rest = [.42, .7, 1.0, .7, .42];
      // Smooth sway (≈ 3 beats a second, never a flicker), amplitude decays to the rest profile.
      const seq = [
        [.9, .3, .75, .35, .52],
        [.5, 1.0, .45, .85, .66],
        [1.0, .55, .92, .8, 1.0],
        [.62, .95, .4, .78, .55],
        [.35, .62, .85, .3, .5],
      ];
      return [
        for (var i = 0; i < 5; i++)
          () {
            final v = [.06, ...seq[i], rest[i]];
            return Tk('eq-b$i', [
              for (var k = 0; k < v.length; k++) Kf(off: k / (v.length - 1), o: k == 0 ? 0 : 1, t: Tf(sy: v[k]), ease: k == 0 ? Ease.out : Ease.inOut),
            ], dur: 760, ease: Ease.linear, delay: i * 30);
          }(),
        ..._nameIn(640),
      ];
    },
  ),

  // ===================== FLASHCARDS ===========================================

  // 7 — Card Flip ------------------------------------------------------------
  SplashDef(
    id: 'lrn-card-flip',
    cat: 'learning',
    sub: 'flashcards',
    name: 'Card Flip',
    line: 'A flashcard shows a term, turns over on its vertical axis and reveals the logo on the back.',
    uses: const ['brand', 'tagline', 'mark', 'categories[0]', 'colours'],
    args: const {
      'brand': 'Cuecard',
      'tagline': 'Learn it once, keep it',
      'mark': 'spark',
      'bg': '#e8eefc',
      'ink': '#13204a',
      'accent': '#3550e6',
      'categories': ['Photosynthesis', 'New', 'Decks', 'Stats'],
    },
    build: (c) {
      final cats = c.a.values['categories'] as List?;
      final term = cats == null || cats.isEmpty ? 'Term' : '${cats.first}';
      final r20 = BorderRadius.circular(20);
      Widget dot(Color col) => SizedBox(width: 6, height: 6, child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(3))));
      const grey = Color(0xFFCFD6EA);
      final front = DecoratedBox(
        decoration: BoxDecoration(color: _white, borderRadius: r20, boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(19, 32, 74, .14))]),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 28, height: 4, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Line(term, SplashFonts.display(size: 26, weight: FontWeight.w500, color: c.ink, height: 1, ls: -.01)),
            const SizedBox(height: 14),
            Row(mainAxisSize: MainAxisSize.min, children: [dot(c.accent), const SizedBox(width: 6), dot(grey), const SizedBox(width: 6), dot(grey)]),
          ]),
        ),
      );
      final backFace = DecoratedBox(
        decoration: BoxDecoration(color: c.accent, borderRadius: r20, boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(19, 32, 74, .18))]),
        child: Center(child: c.mark(size: 72, color: _white)),
      );
      final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: backFace);
      return Center(
        child: _col(28, [
          Part('cf-card',
              child: Perspective(
                depth: 900,
                child: SizedBox(width: 240, height: 152, child: Part.builder('cf-in', builder: (_, v) => Backface(t: v.t, back: back, child: front))),
              )),
          _lockup(c, size: 48),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('cf-card', 0, 320, 14),
      // rotateY(a) translateY(b): the two commute (the axis is y).
      Tk('cf-in', const [
        Kf(t: Tf(), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rotY: 90, y: -8), off: .5, ease: Ease.inOut),
        Kf(t: Tf(rotY: 180), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 330),
      ..._nameIn(640),
    ],
  ),

  // 8 — Deck Fan -------------------------------------------------------------
  SplashDef(
    id: 'lrn-deck-fan',
    cat: 'learning',
    sub: 'flashcards',
    name: 'Deck Fan',
    line: 'Three cards fan out like a hand, then gather back into one card carrying the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Deckhand', 'tagline': 'Small decks, big memory', 'mark': 'star', 'bg': '#173b33', 'ink': '#fbf5e9', 'accent': '#f2b84b'},
    build: (c) {
      // transform-origin: 50% 118%.
      const origin = Alignment(0, 1.36);
      Widget card(int i, Color bg, Color frame, [Widget? inner]) => Positioned.fill(
            child: Part('df-c$i',
                origin: origin,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(0, 0, 0, .22))]),
                  child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      left: 10,
                      top: 10,
                      right: 10,
                      bottom: 10,
                      child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), border: Border.all(color: frame, width: 1.5))),
                    ),
                    if (inner != null) Center(child: inner),
                  ]),
                )),
          );
      return Center(
        child: _col(34, [
          SizedBox(
            width: 128,
            height: 176,
            child: Stack(clipBehavior: Clip.none, children: [
              card(0, const Color(0xFF2F7A68), const Color.fromRGBO(255, 255, 255, .28)),
              card(1, c.accent, const Color.fromRGBO(23, 59, 51, .3)),
              card(2, const Color(0xFFFBF5E9), const Color.fromRGBO(23, 59, 51, .2), c.mark(size: 64, color: const Color(0xFF173B33))),
            ]),
          ),
          _lockup(c, size: 48),
        ]),
      );
    },
    intro: (c) {
      const ang = [-15.0, 15.0, 0.0], dx = [-30.0, 30.0, 0.0];
      return [
        for (var i = 0; i < 3; i++)
          Tk('df-c$i', [
            const Kf(o: 0, t: Tf(y: 16), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .26, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx[i], rot: ang[i]), off: .56),
            Kf(o: 1, t: Tf(x: dx[i], rot: ang[i]), off: .64, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 880, ease: Ease.linear, delay: i * 20),
        ..._nameIn(650),
      ];
    },
  ),

  // 9 — Spaced Dots ----------------------------------------------------------
  SplashDef(
    id: 'lrn-spaced-dots',
    cat: 'learning',
    sub: 'flashcards',
    name: 'Spaced Dots',
    line: 'Review dots appear along a line at ever-wider gaps, in time and in space, ending on the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Retain', 'tagline': 'Review right before you forget', 'mark': 'spark', 'bg': '#f4efe8', 'ink': '#1f1b16', 'accent': '#d9502b'},
    build: (c) {
      const xs = [8.0, 32.0, 64.0, 106.0, 162.0], lx = 240.0, y = 26.0;
      final ends = [...xs.skip(1), lx - 26];
      return Center(
        child: _col(30, [
          SizedBox(
            width: 268,
            height: 52,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < ends.length; i++)
                _at(xs[i], y - 1, ends[i] - xs[i], 2, Part('sd-s$i', origin: Alignment.centerLeft, child: ColoredBox(color: cmix(c.ink, .26, transparent)))),
              for (var i = 0; i < xs.length; i++)
                _at(xs[i] - 6, y - 6, 12, 12, Part('sd-d$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle)))),
              _at(
                lx - 26,
                0,
                52,
                52,
                Part('sd-logo',
                    child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: Center(child: c.mark(size: 30, color: _white)))),
              ),
            ]),
          ),
          _lockup(c, size: 48),
        ]),
      );
    },
    intro: (c) {
      const t = [20, 90, 190, 330, 520], tl = 760;
      final ends = [...t.skip(1), tl];
      return [
        for (var i = 0; i < 5; i++) Tk('sd-d$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: t[i]),
        for (var i = 0; i < 5; i++) Tk('sd-s$i', const [Kf(t: Tf(sx: 0)), Kf(t: Tf())], dur: ends[i] - t[i], ease: Ease.inOut, delay: t[i] + 40),
        Tk('sd-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: tl),
        ..._nameIn(640),
      ];
    },
  ),

  // 10 — Memory Match --------------------------------------------------------
  SplashDef(
    id: 'lrn-memory-match',
    cat: 'learning',
    sub: 'flashcards',
    name: 'Memory Match',
    line: 'Two face-down tiles turn over one after the other, show the same symbol, and slide together into one logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pairwise', 'tagline': 'Match it, remember it', 'mark': 'knot', 'bg': '#2b1640', 'ink': '#ffffff', 'accent': '#ffc857'},
    build: (c) {
      final r22 = BorderRadius.circular(22);
      final front = ClipRRect(
        borderRadius: r22,
        child: const ColoredBox(
          color: Color(0xFF53357A),
          child: Stack(fit: StackFit.expand, children: [
            CustomPaint(painter: _DotGrid()),
            // box-shadow: inset 0 0 0 1.5px rgba(255,255,255,.14).
            InsetShadow(color: Color.fromRGBO(255, 255, 255, .14), spread: 1.5, radius: 22),
          ]),
        ),
      );
      final back = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r22), child: Center(child: c.mark(size: 74, color: const Color(0xFF2B1640)))),
      );
      Widget tile(String k) => Positioned.fill(
            child: Part('mm-$k',
                child: Perspective(depth: 700, child: Part.builder('mm-in-$k', builder: (_, v) => Backface(t: v.t, back: back, child: front)))),
          );
      return Center(
        child: _col(34, [
          SizedBox(width: 108, height: 108, child: Stack(clipBehavior: Clip.none, children: [tile('a'), tile('b')])),
          _lockup(c, size: 48),
        ]),
      );
    },
    intro: (c) {
      const off = 64.0;
      Tk slide(String part, double x, num delay) => Tk(part, [
            Kf(o: 0, t: Tf(x: x, y: 12), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: x), off: .3),
            Kf(o: 1, t: Tf(x: x), off: .66, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 880, ease: Ease.linear, delay: delay);
      Tk flip(String part, num delay) => Tk(part, const [Kf(t: Tf()), Kf(t: Tf(rotY: 180))], dur: 300, ease: Ease.inOut, delay: delay);
      return [
        slide('mm-a', -off, 0),
        slide('mm-b', off, 20),
        flip('mm-in-a', 220),
        flip('mm-in-b', 380),
        ..._nameIn(650),
      ];
    },
  ),
];
