// Photo & video splashes A (variants/pho-a.js) — camera and photo editing.
// Crafted and quiet, like a good camera: precise mechanics, ease-out
// settles, no bounce-heavy springs, no flash, no photos or faces — every
// object is drawn flat in the args colours. Frame 0 is background only, the
// name lands last and holds still.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the pho-a.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// pho-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pho-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pho-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// pho-a.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// pho-a.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28, Color? tag}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(tag ?? c.muted))),
      ]),
    );

/// pho-a.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// pho-a.js `corners`: four L-shaped corner brackets (static polygon clips)
/// for a [w] × [h] box, each in its own positioned box (`<cls><i>`) so its
/// move can be animated; the bracket itself (`<cls>-l<i>`) can change colour.
List<Widget> _corners(String cls, double w, double h, {double s = 26, double t = 3, required Color color}) {
  final q = s - t;
  final shapes = <(double, double, List<(double, double)>)>[
    (0, 0, [(0, 0), (s, 0), (s, t), (t, t), (t, s), (0, s)]),
    (w - s, 0, [(0, 0), (s, 0), (s, s), (q, s), (q, t), (0, t)]),
    (0, h - s, [(0, 0), (t, 0), (t, q), (s, q), (s, s), (0, s)]),
    (w - s, h - s, [(q, 0), (s, 0), (s, s), (0, s), (0, q), (q, q)]),
  ];
  return [
    for (var i = 0; i < shapes.length; i++)
      Positioned(
        left: shapes[i].$1,
        top: shapes[i].$2,
        width: s,
        height: s,
        child: Part('$cls$i',
            child: Part.builder('$cls-l$i',
                builder: (_, v) => ShapeClip(ClipPoly.px(shapes[i].$3), child: SizedBox(width: s, height: s, child: ColoredBox(color: v.color ?? color))))),
      ),
  ];
}

/// pho-a.js `out4`: outward offsets for the four corners (tl, tr, bl, br).
List<(double, double)> _out4(double d, [double? dy]) {
  final y = dy ?? d;
  return [(-d, -y), (d, -y), (-d, y), (d, y)];
}

/// A `<line>` as a path.
String _line(Object x1, Object y1, Object x2, Object y2) => 'M$x1 ${y1}L$x2 $y2';

final List<SplashDef> photoA = [
  // ===================== CAMERA ===============================================

  // 1 — Iris Open --------------------------------------------------------------
  SplashDef(
    id: 'pho-iris-open',
    cat: 'photo',
    sub: 'camera',
    name: 'Iris Open',
    line: 'Seven aperture blades swing open from closed as the iris turns a little; the name sits in the opening.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Irisway', 'tagline': 'Open up to the light', 'mark': 'lens', 'bg': '#14161a', 'ink': '#f3efe8', 'accent': '#e2b25a', 'homeBg': '#f6f4f0', 'homeInk': '#14161a'},
    build: (c) {
      const r = 150.0;
      final bg = c.bg, ink = c.ink;
      // Each blade is a large panel whose left edge pivots on the rim: closed,
      // the edge passes just past the centre; turned 50°, it sits 115 px out.
      // Seven copies leave a heptagon opening.
      final blade = Positioned(
        left: r,
        top: -2 * r,
        width: 2 * r + 20,
        height: 6 * r,
        // transform-origin: 0 300px of a 320 × 900 panel.
        child: Part('io-blade',
            origin: const Alignment(-1, 2 * r / (6 * r) * 2 - 1),
            child: Stack(fit: StackFit.expand, children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [hexMix(bg, ink, .2), hexMix(bg, ink, .09)], stops: const [0, .3]),
                ),
              ),
              // box-shadow: inset 2px 0 0 — a 2 px strip down the left edge.
              Positioned(left: 0, top: 0, bottom: 0, width: 2, child: ColoredBox(color: hexMix(bg, ink, .34))),
            ])),
      );
      // The name and tagline sit inside the opening (blades 115 px out): an
      // app's longer name shrinks to the opening, not to the screen margins.
      final wordSize = fitTo(SplashFonts.measure(c.a.brand, size: 42, weight: FontWeight.w600, ls: -.02), 42, 230);
      final tagSize = fitTo(SplashFonts.measure(c.a.tagline, face: SplashFace.sans, size: 15, weight: FontWeight.w400), 15, 200);
      return Center(
        child: SizedBox(
          width: 2 * r,
          height: 2 * r,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('io-turn',
                  child: ShapeClip(const ClipCircle(Len(r), cx: Len(r), cy: Len(r)),
                      child: Stack(clipBehavior: Clip.none, children: [
                        for (var i = 0; i < 7; i++)
                          Positioned.fill(
                            child: Transform.rotate(
                              angle: double.parse((i * 360 / 7).toStringAsFixed(3)) * math.pi / 180,
                              child: Stack(clipBehavior: Clip.none, children: [blade]),
                            ),
                          ),
                      ]))),
            ),
            Positioned(
              left: -4,
              top: -4,
              width: 2 * r + 8,
              height: 2 * r + 8,
              child: Part('io-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
            ),
            Positioned.fill(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('io-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: wordSize))),
                  const SizedBox(height: 10),
                  Part('io-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: tagSize))),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      _fadeIn('io-ring', 0, 300),
      _fadeIn('io-turn', 0, 220),
      // The iris turns a touch while its blades swing open (one shared curve).
      Tk('io-turn', const [Kf(t: Tf(rot: -24)), Kf(t: Tf(rot: 0))], dur: 720, ease: Ease.inOut, delay: 140),
      // All seven blades run the same track (the HTML animates each copy).
      Tk('io-blade', const [Kf(t: Tf(rot: 4)), Kf(t: Tf(rot: -50))], dur: 720, ease: Ease.inOut, delay: 140),
      _blurIn('io-word', 560, 380, 6),
      _fadeUp('io-tag', 650, 300, 6),
    ],
  ),

  // 2 — Shutter Blink ----------------------------------------------------------
  SplashDef(
    id: 'pho-shutter-blink',
    cat: 'photo',
    sub: 'camera',
    name: 'Shutter Blink',
    line: 'Two shutter curtains meet in the middle of a viewfinder and part again, once; then the name appears in the frame.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Blinkhaus', 'tagline': 'One frame at a time', 'mark': 'lens', 'bg': '#1d1b22', 'ink': '#f5f1ea', 'accent': '#8fb3ff', 'homeBg': '#f7f6f9', 'homeInk': '#1d1b22'},
    build: (c) {
      const w = 290.0, h = 200.0, ch = h / 2 + 1;
      final cur = hexMix(c.bg, c.ink, .16), rule = hexMix(c.bg, c.ink, .26);
      Widget curtain(String cls, bool top) => Positioned(
            left: 0,
            top: top ? 0 : null,
            bottom: top ? null : 0,
            width: w,
            height: ch,
            child: Part(cls,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: ColoredBox(color: cur)),
                  Positioned(left: 0, top: top ? null : 0, bottom: top ? 0 : null, width: w, height: 2, child: ColoredBox(color: c.accent)),
                  // top / bottom: 34 % and 67 % of the curtain's 101 px.
                  Positioned(left: 0, top: top ? ch * .34 : null, bottom: top ? null : ch * .34, width: w, height: 1, child: ColoredBox(color: rule)),
                  Positioned(left: 0, top: top ? ch * .67 : null, bottom: top ? null : ch * .67, width: w, height: 1, child: ColoredBox(color: rule)),
                ])),
          );
      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('sb-frame',
                  child: DecoratedBox(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: hexMix(c.bg, c.ink, .34), width: 2)))),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(clipBehavior: Clip.none, children: [curtain('sb-top', true), curtain('sb-bot', false)]),
              ),
            ),
            Positioned.fill(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('sb-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 42))),
                  const SizedBox(height: 12),
                  Part('sb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      // Close (in-out), a 40 ms hold, part again easing out to rest.
      List<Kf> blink(double from) => [
            Kf(t: Tf(yp: from), off: 0, ease: Ease.inOut),
            const Kf(t: Tf(yp: 0), off: .44, ease: Ease.linear),
            const Kf(t: Tf(yp: 0), off: .52, ease: Ease.out),
            Kf(t: Tf(yp: from), off: 1),
          ];
      const seen = [Kf(o: 0, off: 0), Kf(o: 1, off: .05), Kf(o: 1, off: 1)];
      return [
        _fadeIn('sb-frame', 0, 260),
        Tk('sb-top', blink(-1.04), dur: 560, ease: Ease.linear, delay: 80),
        Tk('sb-bot', blink(1.04), dur: 560, ease: Ease.linear, delay: 80),
        Tk('sb-top', seen, dur: 560, ease: Ease.linear, delay: 80),
        Tk('sb-bot', seen, dur: 560, ease: Ease.linear, delay: 80),
        _blurIn('sb-word', 520, 360, 6),
        _fadeUp('sb-tag', 610, 300, 6),
      ];
    },
  ),

  // 3 — Focus Pull -------------------------------------------------------------
  SplashDef(
    id: 'pho-focus-pull',
    cat: 'photo',
    sub: 'camera',
    name: 'Focus Pull',
    line: 'The name comes from a soft blur to sharp while four focus brackets close in around it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sharpwell', 'tagline': 'Find the focus', 'mark': 'lens', 'bg': '#0f1b1e', 'ink': '#eef5f2', 'accent': '#6fd1b0', 'homeBg': '#f3f8f6', 'homeInk': '#0f1b1e'},
    build: (c) {
      const w = 280.0, h = 150.0;
      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            ..._corners('fp-c', w, h, s: 28, t: 3, color: c.accent),
            Positioned.fill(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('fp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
                  const SizedBox(height: 12),
                  Part('fp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      final off = _out4(30, 22);
      return [
        for (var i = 0; i < 4; i++)
          Tk('fp-c$i', [Kf(o: 0, t: Tf(x: off[i].$1, y: off[i].$2)), const Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out, delay: i * 25),
        // The pull: soft (8 px) to sharp, the one blurred element.
        Tk('fp-word', const [
          Kf(o: 0, blur: 8, t: Tf(s: 1.03), off: 0, ease: Ease.out),
          Kf(o: .7, blur: 5, t: Tf(s: 1.02), off: .3, ease: Ease.out),
          Kf(o: 1, blur: 0, t: Tf(), off: 1),
        ], dur: 680, ease: Ease.linear, delay: 120),
        _fadeUp('fp-tag', 620, 300, 6),
      ];
    },
  ),

  // 4 — AF Lock ----------------------------------------------------------------
  SplashDef(
    id: 'pho-af-lock',
    cat: 'photo',
    sub: 'camera',
    name: 'AF Lock',
    line: 'Four corner brackets snap in on the logo, tint once in the accent as focus locks, and the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lockframe', 'tagline': 'Locked on the moment', 'mark': 'lens', 'bg': '#101418', 'ink': '#ffffff', 'accent': '#57d38c', 'homeBg': '#f4f7f5', 'homeInk': '#101418'},
    build: (c) {
      const b = 128.0;
      final art = SizedBox(
        width: b,
        height: b,
        child: Stack(clipBehavior: Clip.none, children: [
          ..._corners('af-c', b, b, s: 24, t: 4, color: c.ink),
          Positioned(left: (b - 68) / 2, top: (b - 68) / 2, width: 68, height: 68, child: Part('af-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'af', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) {
      final off = _out4(26);
      return [
        // Snap: quick, decisive, no bounce.
        for (var i = 0; i < 4; i++)
          Tk('af-c$i', [Kf(o: 0, t: Tf(x: off[i].$1, y: off[i].$2)), const Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: 30 + i * 30),
        // The lock: the brackets tint once, ink → accent.
        for (var i = 0; i < 4; i++) Tk('af-c-l$i', [Kf(color: c.ink), Kf(color: c.accent)], dur: 180, ease: Ease.out, delay: 400),
        Tk('af-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 260),
        ..._nameIn('af', 500),
      ];
    },
  ),

  // 5 — Level Line -------------------------------------------------------------
  SplashDef(
    id: 'pho-level-line',
    cat: 'photo',
    sub: 'camera',
    name: 'Level Line',
    line: 'A horizon line tilts from −8° to level between two guide marks and turns the accent; the name sits above it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Levelshot', 'tagline': 'Straight from the start', 'mark': 'lens', 'bg': '#f2ede4', 'ink': '#1f2a2e', 'accent': '#2f7d6d', 'homeBg': '#faf8f4', 'homeInk': '#1f2a2e'},
    build: (c) {
      const w = 260.0;
      final idle = hexMix(c.bg, c.ink, .42);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('ll-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 12),
          SizedBox(
            width: w + 40,
            height: 12,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 5, child: Part('ll-guide', child: _box(12, 2, idle, BorderRadius.circular(1)))),
              Positioned(right: 0, top: 5, child: Part('ll-guide', child: _box(12, 2, idle, BorderRadius.circular(1)))),
              Positioned(
                left: 20,
                top: 0,
                width: w,
                height: 12,
                child: Part('ll-tilt',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 0, top: 4.5, child: Part.builder('ll-line', builder: (_, v) => _box(w, 3, v.color ?? idle, BorderRadius.circular(2)))),
                      Positioned(left: w / 2 - 4, top: 2, child: Part.builder('ll-dot', builder: (_, v) => _dot(8, v.color ?? idle))),
                    ])),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Part('ll-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final idle = hexMix(c.bg, c.ink, .42);
      return [
        // Both guides run the same fade (the HTML animates each).
        _fadeIn('ll-guide', 0, 260),
        _fadeIn('ll-tilt', 20, 240),
        // Tilted, swings level, a hair past, settles.
        Tk('ll-tilt', const [
          Kf(t: Tf(rot: -8), off: 0, ease: Ease.inOut),
          Kf(t: Tf(rot: .7), off: .78, ease: Ease.out),
          Kf(t: Tf(rot: 0), off: 1),
        ], dur: 680, ease: Ease.linear, delay: 60),
        // Level: the line and its centre dot turn the accent.
        Tk('ll-line', [Kf(color: idle), Kf(color: c.accent)], dur: 200, ease: Ease.out, delay: 600),
        Tk('ll-dot', [Kf(color: idle), Kf(color: c.accent)], dur: 200, ease: Ease.out, delay: 600),
        _blurIn('ll-word', 500, 380, 8),
        _fadeUp('ll-tag', 590, 300, -6),
      ];
    },
  ),

  // 6 — Mode Dial --------------------------------------------------------------
  SplashDef(
    id: 'pho-mode-dial',
    cat: 'photo',
    sub: 'camera',
    name: 'Mode Dial',
    line: 'A knurled mode dial clicks round three detents through the app\'s modes; the tick under the name lights.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Modewheel',
      'tagline': 'Pick a mode, then shoot',
      'mark': 'lens',
      'bg': '#1a1714',
      'ink': '#f3ece2',
      'accent': '#d9894a',
      'homeBg': '#f8f5f0',
      'homeInk': '#1a1714',
      'categories': ['Photo', 'Video', 'Portrait', 'Night'],
    },
    build: (c) {
      const d = 196.0, r = d / 2;
      final bg = c.bg, ink = c.ink, dim = hexMix(bg, ink, .62);
      final words = c.a.wordsOr(4, const ['Photo', 'Video', 'Portrait', 'Night']);
      final knurl = StringBuffer();
      for (var i = 0; i < 48; i++) {
        final a = (i / 48) * math.pi * 2;
        String f(double v) => v.toStringAsFixed(1);
        knurl.write('M${f(r + math.sin(a) * (r - 8))} ${f(r - math.cos(a) * (r - 8))}L${f(r + math.sin(a) * (r - 1.5))} ${f(r - math.cos(a) * (r - 1.5))}');
      }
      Widget label(int i) {
        TextStyle st(Color col) => SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, ls: .1, color: col);
        return Positioned(
          left: 0,
          top: 22,
          width: d,
          child: i == 0 ? Part.builder('md-lab0', builder: (_, v) => Line(words[i], st(v.color ?? dim), upper: true)) : Line(words[i], st(dim), upper: true),
        );
      }

      final art = SizedBox(
        width: d,
        height: d + 14,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: r - 6,
            top: 0,
            width: 12,
            height: 9,
            child: Part('md-ptr', child: ShapeClip(ClipPoly.px(const [(0, 0), (12, 0), (6, 9)]), child: ColoredBox(color: c.accent))),
          ),
          Positioned(
            left: 0,
            top: 14,
            width: d,
            height: d,
            child: Part('md-disk',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: hexMix(bg, ink, .08)))),
                  Positioned.fill(child: InsetShadow(color: hexMix(bg, ink, .2), spread: 1.5, oval: true)),
                  Positioned.fill(
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, d, d), width: d, height: d, shapes: [
                      SvgShape.path(knurl.toString(), stroke: hexMix(bg, ink, .3), width: 1.5),
                      SvgShape.circle(r, r, r - 52, stroke: hexMix(bg, ink, .16), width: 1.5),
                    ]),
                  ),
                  for (var i = 0; i < words.length; i++)
                    Positioned.fill(
                      child: Transform.rotate(angle: i * math.pi / 2, child: Stack(clipBehavior: Clip.none, children: [label(i)])),
                    ),
                ])),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 30),
          Part('md-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42))),
          const SizedBox(height: 10),
          Part.builder('md-tick', builder: (_, v) => _box(22, 3, v.color ?? hexMix(bg, ink, .3), BorderRadius.circular(2))),
          const SizedBox(height: 10),
          Part('md-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      // Three detents (−90° each): a quick eased step, then a short hold.
      List<Kf> step(double o0, double o1, double deg) => [Kf(t: Tf(rot: deg + 90), off: o0, ease: Ease.out), Kf(t: Tf(rot: deg), off: o1)];
      final dim = hexMix(c.bg, c.ink, .62);
      return [
        _fadeIn('md-disk', 0, 260),
        Tk('md-ptr', const [Kf(o: 0, t: Tf(y: -6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 60),
        Tk('md-disk', [
          const Kf(t: Tf(rot: 270), off: 0, ease: Ease.linear),
          ...step(.08, .32, 180),
          ...step(.4, .64, 90),
          ...step(.72, .96, 0),
          const Kf(t: Tf(rot: 0), off: 1),
        ], dur: 680, ease: Ease.linear, delay: 60),
        // The mode that lands at the top takes the accent.
        Tk('md-lab0', [Kf(color: dim), Kf(color: c.accent)], dur: 200, ease: Ease.out, delay: 680),
        _blurIn('md-word', 520, 380, 8),
        Tk('md-tick', [Kf(o: 0, color: hexMix(c.bg, c.ink, .3)), Kf(o: 1, color: c.accent)], dur: 240, ease: Ease.out, delay: 700),
        _fadeUp('md-tag', 620, 300, 6),
      ];
    },
  ),

  // 7 — Exposure Meter ---------------------------------------------------------
  SplashDef(
    id: 'pho-exposure-meter',
    cat: 'photo',
    sub: 'camera',
    name: 'Exposure Meter',
    line: 'A light-meter scale draws, its needle swings across and settles at zero, with the aperture beside it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Meterlight', 'tagline': 'Light, read right', 'mark': 'lens', 'bg': '#222019', 'ink': '#f1eadb', 'accent': '#e6c069', 'homeBg': '#f8f6f0', 'homeInk': '#222019', 'sale': 'f/2.8'},
    build: (c) {
      const w = 240.0, px = 120.0, py = 132.0, rr = 104.0;
      const vb = Rect.fromLTWH(0, 0, w, 142);
      (double, double) pt(double deg, double r) => (toFixed(px + math.sin(deg * math.pi / 180) * r, 2), toFixed(py - math.cos(deg * math.pi / 180) * r, 2));
      final (ax, ay) = pt(-50, rr);
      final (bx, by) = pt(50, rr);
      final bg = c.bg, ink = c.ink;
      Widget layer(String part, SvgShape s, {bool drawn = false}) => Positioned.fill(
            child: drawn
                ? Part.builder(part, builder: (_, v) => SvgPaint(shapes: [s], viewBox: vb, width: w, height: 142, draw: v.draw))
                : Part(part, child: SvgPaint(shapes: [s], viewBox: vb, width: w, height: 142)),
          );
      final signStyle = SplashFonts.grotesk(size: 16, weight: FontWeight.w600, color: hexMix(bg, ink, .6));
      final (sx0, sy0) = pt(-50, 136);
      final (sx1, sy1) = pt(50, 136);
      final art = SizedBox(
        width: w,
        height: 142,
        child: Stack(clipBehavior: Clip.none, children: [
          layer('em-arc', SvgShape.path('M$ax ${ay}A$rr $rr 0 0 1 $bx $by', stroke: hexMix(bg, ink, .36), width: 2.5), drawn: true),
          for (var i = 0; i < 9; i++)
            () {
              final d = -50 + i * 12.5, mid = i == 4;
              final (x1, y1) = pt(d, mid ? 108 : 110);
              final (x2, y2) = pt(d, mid ? 126 : 119);
              return layer('em-tick$i', SvgShape.path(_line(x1, y1, x2, y2), stroke: mid ? c.accent : hexMix(bg, ink, .5), width: mid ? 3.5 : 2));
            }(),
          SvgText('−', x: sx0, y: sy0, style: signStyle, wrap: (t) => Part('em-sign', child: t)),
          SvgText('+', x: sx1, y: sy1, style: signStyle, wrap: (t) => Part('em-sign', child: t)),
          Positioned(
            left: px - 1.5,
            top: py - 98,
            width: 3,
            height: 98,
            child: Part('em-needle', origin: Alignment.bottomCenter, child: _box(3, 98, c.ink, BorderRadius.circular(2))),
          ),
          Positioned(left: px - 8, top: py - 8, child: Part('em-hub', child: _dot(16, c.accent))),
          Positioned(right: 0, top: py - 10, child: Part('em-val', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 18, weight: FontWeight.w600, height: 1, color: c.ink)))),
        ]),
      );
      return _col(c, art, pre: 'em', font: 'grotesk', size: 42, gap: 34);
    },
    intro: (c) => [
      _draw('em-arc', 0, 420, Ease.inOut),
      for (var i = 0; i < 9; i++) _fadeIn('em-tick$i', 60 + i * 30, 220),
      // Both signs run the same fade (the HTML animates each).
      _fadeIn('em-sign', 200, 260),
      Tk('em-hub', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 40),
      _fadeIn('em-needle', 100, 160),
      // A swing across from under-exposed, past zero, a small return, rest.
      Tk('em-needle', [
        Kf(t: const Tf(rot: -48), off: 0, ease: Ease.cb(.3, .6, .3, 1)),
        const Kf(t: Tf(rot: 9), off: .5, ease: Ease.inOut),
        const Kf(t: Tf(rot: -3), off: .78, ease: Ease.inOut),
        const Kf(t: Tf(rot: 0), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 120),
      _fadeUp('em-val', 560, 300, 6),
      ..._nameIn('em', 520),
    ],
  ),

  // 8 — Thirds Grid ------------------------------------------------------------
  SplashDef(
    id: 'pho-thirds-grid',
    cat: 'photo',
    sub: 'camera',
    name: 'Thirds Grid',
    line: 'A viewfinder frame draws, a rule-of-thirds grid draws across it, then the grid fades and leaves the name centred.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Thirdsight', 'tagline': 'Compose every shot', 'mark': 'lens', 'bg': '#0e1116', 'ink': '#f2f4f7', 'accent': '#ff8a5c', 'homeBg': '#f5f6f8', 'homeInk': '#0e1116'},
    build: (c) {
      const w = 300.0, h = 204.0;
      const vb = Rect.fromLTWH(0, 0, w, h);
      final g = hexMix(c.bg, c.ink, .34);
      final lines = [
        [w / 3, 0.0, w / 3, h],
        [w * 2 / 3, 0.0, w * 2 / 3, h],
        [0.0, h / 3, w, h / 3],
        [0.0, h * 2 / 3, w, h * 2 / 3],
      ];
      String f(double v) => v.toStringAsFixed(1);
      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part.builder('tg-frame',
                  builder: (_, v) => SvgPaint(
                      viewBox: vb, width: w, height: h, draw: v.draw, shapes: [SvgShape.rect(1, 1, w - 2, h - 2, rx: 14, stroke: hexMix(c.bg, c.ink, .3), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
            ),
            for (var i = 0; i < lines.length; i++)
              Positioned.fill(
                child: Part.builder('tg-line$i',
                    builder: (_, v) => SvgPaint(
                        viewBox: vb, width: w, height: h, draw: v.draw, shapes: [SvgShape.path(_line(f(lines[i][0]), f(lines[i][1]), f(lines[i][2]), f(lines[i][3])), stroke: g, width: 1.5, cap: StrokeCap.butt)])),
              ),
            ..._corners('tg-c', w, h, s: 22, t: 3, color: c.accent),
            Positioned.fill(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('tg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
                  const SizedBox(height: 12),
                  Part('tg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      _draw('tg-frame', 0, 460, Ease.inOut),
      for (var i = 0; i < 4; i++) _fadeIn('tg-c$i', 180, 300),
      // Each grid line: draws, holds a beat, fades (one track for both);
      // dasharray 1 2 from offset 1.02 = draw −.02 → 1.
      for (var i = 0; i < 4; i++)
        Tk('tg-line$i', const [
          Kf(draw: -.02, o: 1, off: 0, ease: Ease.inOut),
          Kf(draw: 1, o: 1, off: .5, ease: Ease.linear),
          Kf(draw: 1, o: 1, off: .66, ease: Ease.out),
          Kf(draw: 1, o: 0, off: 1),
        ], dur: 640, ease: Ease.linear, delay: 100 + i * 50),
      _blurIn('tg-word', 520, 380, 6),
      _fadeUp('tg-tag', 610, 300, 6),
    ],
  ),

  // ===================== PHOTO EDITING ========================================

  // 9 — Slider Drag ------------------------------------------------------------
  SplashDef(
    id: 'pho-slider-drag',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Slider Drag',
    line: 'An adjustment knob slides from the centre to a value and the whole background warms toward the accent.',
    uses: const ['brand', 'tagline', 'sale', 'categories', 'colours'],
    args: const {
      'brand': 'Glowedit',
      'tagline': 'Small moves, warm results',
      'mark': 'lens',
      'bg': '#f1ece6',
      'ink': '#2a1a12',
      'accent': '#e0763a',
      'homeBg': '#fbf8f5',
      'homeInk': '#2a1a12',
      'categories': ['Warmth', 'Light', 'Colour', 'Detail'],
      'sale': '+18',
    },
    build: (c) {
      const w = 250.0, half = w / 2, k = 78.0;
      final cats = c.a.ownCategories;
      final word = cats.isNotEmpty && cats.first.isNotEmpty ? cats.first : 'Warmth';
      final bg = c.bg, ink = c.ink;
      final art = SizedBox(
        width: w,
        height: 58,
        child: Stack(clipBehavior: Clip.none, children: [
          // The background warms behind the label and tagline, so they read
          // a step darker than the engine's muted grey.
          Positioned(
            left: 0,
            top: 0,
            child: Part('sd-lab', child: Line(word, SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, ls: .06, color: hexMix(bg, ink, .72)), upper: true)),
          ),
          Positioned(right: 0, top: -2, child: Part('sd-val', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 16, weight: FontWeight.w600, height: 1, color: c.ink)))),
          Positioned(left: 0, top: 40, child: Part('sd-track', child: _box(w, 4, hexMix(bg, ink, .16), BorderRadius.circular(2)))),
          Positioned(left: half - 1, top: 34, child: Part('sd-mid', child: _box(2, 16, hexMix(bg, ink, .4), BorderRadius.circular(1)))),
          Positioned(left: half, top: 40, child: Part('sd-fill', origin: Alignment.centerLeft, child: _box(k, 4, c.accent, BorderRadius.circular(2)))),
          Positioned(
            left: half - 12,
            top: 30,
            width: 24,
            height: 24,
            child: Part('sd-knob',
                child: Part('sd-dot',
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _white,
                          shape: BoxShape.circle,
                          // CSS: 0 0 0 2px accent (on top), 0 2px 6px rgba(0,0,0,.16).
                          boxShadow: [cssShadow(0, 2, 6, const Color.fromRGBO(0, 0, 0, .16)), BoxShadow(color: c.accent, spreadRadius: 2)],
                        ),
                      ),
                    ))),
          ),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: Part('sd-warm', child: ColoredBox(color: c.accent))),
        _col(c, art, pre: 'sd', font: 'sans', size: 44, gap: 34, tag: hexMix(bg, ink, .8)),
      ]);
    },
    intro: (c) {
      const k = 78.0;
      return [
        _fadeIn('sd-track', 0, 260),
        _fadeIn('sd-mid', 0, 260),
        _fadeIn('sd-lab', 60, 300),
        Tk('sd-dot', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 40),
        // The drag: from the centre to the value, a hair past, back.
        Tk('sd-knob', const [
          Kf(t: Tf(x: 0), off: 0, ease: Ease.inOut),
          Kf(t: Tf(x: k + 5), off: .8, ease: Ease.out),
          Kf(t: Tf(x: k), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 200),
        Tk('sd-fill', const [
          Kf(t: Tf(sx: 0), off: 0, ease: Ease.inOut),
          Kf(t: Tf(sx: (k + 5) / k), off: .8, ease: Ease.out),
          Kf(t: Tf(sx: 1), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 200),
        // The picture warms with it: the accent over the background, 12 %.
        Tk('sd-warm', const [Kf(o: 0), Kf(o: .12)], dur: 620, ease: Ease.inOut, delay: 200),
        _fadeUp('sd-val', 560, 280, 4),
        ..._nameIn('sd', 540),
      ];
    },
  ),

  // 10 — Before After ----------------------------------------------------------
  SplashDef(
    id: 'pho-before-after',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Before After',
    line: 'A split bar sweeps across a drawn landscape; behind it the grey shapes turn into the app\'s colours.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Twinframe', 'tagline': 'See the difference', 'mark': 'lens', 'bg': '#f4f1ec', 'ink': '#1e1c1a', 'accent': '#3b6fd8', 'homeBg': '#fbfaf8', 'homeInk': '#1e1c1a'},
    build: (c) {
      const w = 270.0, h = 172.0;
      final bg = c.bg, ink = c.ink, accent = c.accent;
      Widget scene(Color sky, Color sun, Color back, Color front) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, h), width: w, height: h, shapes: [
            SvgShape.rect(0, 0, w, h, fill: sky),
            SvgShape.circle(190, 62, 24, fill: sun),
            SvgShape.path('M0 122C40 92 76 84 116 102S196 92 270 70V172H0Z', fill: back),
            SvgShape.path('M0 146C52 124 104 120 152 136S226 140 270 124V172H0Z', fill: front),
          ]);
      final grey = scene(hexMix(bg, ink, .1), hexMix(bg, ink, .3), hexMix(bg, ink, .22), hexMix(bg, ink, .36));
      final colour = scene(hexMix(bg, accent, .2), hexMix(accent, const Color(0xFFFFD27A), .7), hexMix(accent, ink, .15), hexMix(accent, ink, .5));
      final art = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ba-card',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(fit: StackFit.expand, children: [grey, Part('ba-reveal', child: colour)]),
                )),
          ),
          Positioned(
            left: -1,
            top: -8,
            width: 2,
            height: h + 16,
            child: Part('ba-bar',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(1)))),
                  Positioned(
                    left: -12,
                    top: h / 2 - 4,
                    width: 26,
                    height: 26,
                    child: Stack(fit: StackFit.expand, children: [
                      DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle)),
                      InsetShadow(color: c.ink, spread: 2, oval: true),
                    ]),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ba', size: 46, gap: 32);
    },
    intro: (c) {
      const w = 270.0;
      return [
        Tk('ba-card', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        // The colour copy is revealed exactly behind the bar.
        Tk('ba-reveal', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 600, ease: Ease.inOut, delay: 200),
        Tk('ba-bar', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: w))], dur: 600, ease: Ease.inOut, delay: 200),
        Tk('ba-bar', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .2),
          Kf(o: 1, off: .74, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 760, ease: Ease.linear, delay: 120),
        ..._nameIn('ba', 540),
      ];
    },
  ),
];
