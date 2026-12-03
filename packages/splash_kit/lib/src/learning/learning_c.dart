// Learning splashes C (variants/lrn-c.js) — courses and coding, for adults.
// Calm and confident: ease-out and ease-in-out only, no mascot, no bounce,
// no overshoot; a caret blinks once. One idea each, the name lands last and
// holds still.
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

// ---- Local helpers (the lrn-c.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _tnum = [ui.FontFeature.tabularFigures()];

/// `CALM`: a calm ease-out, gentler at the start than [Ease.out].
const Curve _calm = Cubic(.25, .6, .3, 1);

/// `steps(1, end)`: holds the segment's start value until its end.
const Curve _step = StepsCurve(1);

/// `box(cls, top, w, h, inner)`: a box centred left–right at [top].
Widget _box(double top, double w, double h, Widget child) => Positioned(left: 195 - w / 2, top: top, width: w, height: h, child: child);

/// `title(c, top, size, cls, gap)`: the name over the tagline in a
/// full-width `.sp-col` whose top is [top]. [word] replaces the name's
/// child (e.g. a colour read from its part).
Widget _title(SplashCtx c, double top, double size, {SplashFace face = SplashFace.display, double gap = 14, Widget Function(TextStyle style)? word, FontWeight? weight, double? ls}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size, weight: weight ?? FontWeight.w600, ls: ls ?? -.02),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return Positioned(
    left: 0,
    right: 0,
    top: top,
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      word != null ? word(style) : Part('t-word', child: Line(c.a.brand, style)),
      SizedBox(height: gap),
      Part('t-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `name(c, delay)`: the name blurs in, the tagline rises 100 ms after.
List<Tk> _name(num delay) => [Moves.blurIn('t-word', delay, 380, 8, 6), Moves.fadeUp('t-tag', delay + 100, 280, 6)];

/// A monogram mark split in two parts: its rounded square drawn on by
/// [rect] and its letter as [text] (`.x rect`, `.x text`).
Widget _monogram(SplashCtx c, String rect, String text, double size) => SizedBox.square(
      dimension: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: Part.builder(rect, builder: (_, v) => c.mark(size: size, draw: v.draw, letter: false))),
        Positioned.fill(child: Part(text, child: c.mark(size: size, paths: false))),
      ]),
    );

Widget _fill(Widget child) => Positioned.fill(child: child);

final List<SplashDef> learningC = [
  // ===================== COURSES ============================================

  // 1 — Cap toss.
  SplashDef(
    id: 'lrn-cap-toss',
    cat: 'learning',
    sub: 'courses',
    name: 'Cap Toss',
    line: 'A graduation cap flips up, turns once in the air and lands on the monogram; the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Laurel', 'tagline': 'Courses that end in a certificate', 'mark': 'monogram', 'bg': '#14213d', 'ink': '#f4efe4', 'accent': '#e3b448', 'muted': '#b8bfcc', 'homeBg': '#f6f4ef', 'homeInk': '#14213d'},
    build: (c) {
      final deep = cmix(c.accent, .7, _black);
      final cap = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 124, 72), width: 124, height: 72, shapes: [
        SvgShape.path('M30 30v15c0 6 14 12 32 12s32-6 32-12V30', fill: deep),
        SvgShape.path('M62 6 120 26 62 46 4 26Z', fill: c.accent),
        SvgShape.path('M62 26 98 34v20', stroke: c.ink, width: 2.5),
        SvgShape.rect(94, 52, 8, 12, rx: 3, fill: c.ink),
        SvgShape.circle(62, 26, 3.5, fill: deep),
      ]);
      return StageBox(children: [
        _box(304, 100, 100, _monogram(c, 'ct-rect', 'ct-text', 100)),
        _box(250, 124, 72, Transform.rotate(angle: -7 * 3.141592653589793 / 180, child: Part('ct-cap', child: cap))),
        _title(c, 448, 50),
      ]);
    },
    intro: (c) {
      const up = Cubic(.2, .7, .35, 1), down = Cubic(.55, 0, .3, 1);
      return [
        Moves.draw('ct-rect', 120, 440, Ease.out),
        Moves.fadeIn('ct-text', 300, 300),
        // Up and over: rises turning, then falls onto the tile — no bounce.
        Tk('ct-cap', const [
          Kf(o: 0, t: Tf(y: 70), off: 0, ease: up),
          Kf(o: 1, t: Tf(y: -36, rot: -120), off: .18, ease: up),
          Kf(o: 1, t: Tf(y: -150, rot: -220), off: .5, ease: down),
          Kf(o: 1, t: Tf(rot: -360), off: 1),
        ], dur: 820, ease: Ease.linear),
        ..._name(600),
      ];
    },
  ),

  // 2 — Lecture play.
  SplashDef(
    id: 'lrn-lecture-play',
    cat: 'learning',
    sub: 'courses',
    name: 'Lecture Play',
    line: 'A rounded video frame with a play button appears; the triangle turns a third and the frame folds into the square app mark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lectio', 'tagline': 'Lessons from working experts', 'mark': 'monogram', 'bg': '#f4f0ea', 'ink': '#1f1c26', 'accent': '#5a46d6', 'muted': '#6b6573', 'homeBg': '#faf8f5', 'homeInk': '#1f1c26'},
    build: (c) {
      final glow = cmix(c.accent, .7, transparent);
      Widget bar(double? w, Color col) => Positioned(
            left: 18,
            right: w == null ? 18 : null,
            width: w,
            bottom: 16,
            height: 3,
            child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(2))),
          );
      // An equilateral triangle centred on its centroid (24,24): a 120° turn
      // lands on the same shape, so the hand-over is seamless.
      const tri = SvgPaint(viewBox: Rect.fromLTWH(0, 0, 48, 48), width: 48, height: 48, shapes: [
        SvgShape.path('M40 24 16 37.9V10.1Z', fill: _white, stroke: _white, width: 5),
      ]);
      return StageBox(children: [
        _box(
            276,
            216,
            136,
            Part('lp-frame',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26), boxShadow: [cssShadow(0, 18, 40, glow, spread: -18)]),
                  child: Stack(children: [bar(null, const Color.fromRGBO(255, 255, 255, .28)), bar(66, _white)]),
                ))),
        _box(
            292,
            104,
            104,
            Part('lp-tile',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30), boxShadow: [cssShadow(0, 14, 30, glow, spread: -14)]),
                ))),
        _box(320, 48, 48, const Part('lp-tri', child: Part('lp-tri-r', child: tri))),
        _title(c, 440, 48),
      ]);
    },
    intro: (c) => [
      Tk('lp-frame', const [
        Kf(o: 0, t: Tf(y: 14, s: .96), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: .42),
        Kf(o: 1, t: Tf(), off: .55, ease: Ease.inOut),
        Kf(o: 0, t: Tf(sx: .48, sy: .76), off: 1),
      ], dur: 820, ease: Ease.linear),
      Tk('lp-tile', const [Kf(o: 0, t: Tf(sx: 2.08, sy: 1.31)), Kf(o: 1, t: Tf())], dur: 370, ease: Ease.inOut, delay: 450),
      Tk('lp-tri', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 120),
      Tk('lp-tri-r', const [Kf(t: Tf(s: 1.12)), Kf(t: Tf(rot: 120))], dur: 440, ease: Ease.inOut, delay: 450),
      ..._name(600),
    ],
  ),

  // 3 — Progress ring.
  SplashDef(
    id: 'lrn-progress-ring',
    cat: 'learning',
    sub: 'courses',
    name: 'Progress Ring',
    line: 'A course-progress ring sweeps round to 100 %; the book mark softly appears inside it and the name settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cohort', 'tagline': 'Finish every course you start', 'mark': 'book', 'bg': '#0f2b25', 'ink': '#eef6f0', 'accent': '#7fdc9f', 'muted': '#a7c4b8', 'homeBg': '#f5f8f5', 'homeInk': '#0f2b25'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 148, 148);
      // The svg is turned rotate(-90deg): both circles start at 12 o'clock.
      return StageBox(children: [
        _box(
            270,
            148,
            148,
            Stack(clipBehavior: Clip.none, children: [
              _fill(Part('pr-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(74, 74, 66, stroke: cmix(c.accent, .2, transparent), width: 8, start: -90)]))),
              _fill(Part.builder('pr-arc', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(74, 74, 66, stroke: c.accent, width: 8, start: -90)]))),
              Positioned(left: 44, top: 44, width: 60, height: 60, child: Part('pr-mark', child: c.mark(size: 60))),
            ])),
        _title(c, 456, 48),
      ]);
    },
    intro: (c) => [
      Moves.fadeIn('pr-track', 0, 260),
      Moves.draw('pr-arc', 80, 640, Ease.inOut),
      Tk('pr-mark', const [Kf(o: 0, t: Tf(s: .88)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 620),
      ..._name(600),
    ],
  ),

  // 4 — Lightbulb.
  SplashDef(
    id: 'lrn-lightbulb',
    cat: 'learning',
    sub: 'courses',
    name: 'Lightbulb',
    line: 'A bulb draws in fine line; its filament warms once and a soft amber light spreads behind the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lumora', 'tagline': 'Ideas that stay with you', 'mark': 'spark', 'bg': '#16130e', 'ink': '#f8f0de', 'accent': '#f4b860', 'muted': '#b9ad96', 'homeBg': '#faf6ee', 'homeInk': '#16130e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 152);
      const glass = 'M60 8a44 44 0 0 1 27 78.6c-6 4.7-9 10.4-9 17.4v4H42v-4c0-7-3-12.7-9-17.4A44 44 0 0 1 60 8Z';
      const fil = 'M50 104V82l5-9 5 9 5-9 5 9v22';
      Widget drawn(String part, SvgShape s) => _fill(Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      Widget still(String part, SvgShape s) => _fill(Part(part, child: SvgPaint(viewBox: vb, shapes: [s])));
      return StageBox(children: [
        _box(
            186,
            300,
            300,
            Part('lb-light',
                child: ClipOval(
                  child: RadialGlow(
                    colors: [cmix(c.accent, .34, transparent), cmix(c.accent, .1, transparent), c.accent.withValues(alpha: 0)],
                    stops: const [0, .55, 1],
                    premul: true,
                  ),
                ))),
        _box(
            262,
            120,
            152,
            Stack(clipBehavior: Clip.none, children: [
              still('lb-fill', SvgShape.path(glass, fill: cmix(c.accent, .16, transparent))),
              drawn('lb-glass', SvgShape.path(glass, stroke: c.ink, width: 3.5)),
              drawn('lb-base', SvgShape.path('M44 120h32M47 131h26M53 142h14', stroke: c.ink, width: 3.5)),
              drawn('lb-fil', SvgShape.path(fil, stroke: cmix(c.ink, .45, c.bg), width: 2.5)),
              _fill(Part('lb-warm-b',
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3, tileMode: TileMode.decal),
                    child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(fil, stroke: c.accent, width: 5)]),
                  ))),
              still('lb-warm', SvgShape.path(fil, stroke: c.accent, width: 2.8)),
            ])),
        _title(c, 454, 50),
      ]);
    },
    intro: (c) => [
      Moves.draw('lb-glass', 0, 520),
      Moves.draw('lb-base', 140, 380),
      Moves.draw('lb-fil', 220, 300, Ease.out),
      // One warm glow, rising only — never a flash.
      Moves.fadeIn('lb-warm', 480, 260),
      Moves.fadeIn('lb-warm-b', 500, 340),
      Moves.fadeIn('lb-fill', 520, 360),
      Tk('lb-light', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: _calm, delay: 500),
      ..._name(600),
    ],
  ),

  // 5 — Shape builder.
  SplashDef(
    id: 'lrn-shape-builder',
    cat: 'learning',
    sub: 'courses',
    name: 'Shape Builder',
    line: 'Three flat faces glide in from three sides and lock into one isometric cube; then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Primer', 'tagline': 'Design from first principles', 'mark': 'monogram', 'bg': '#f1eee7', 'ink': '#1c1d22', 'accent': '#e0502b', 'muted': '#6c6860', 'homeBg': '#faf8f4', 'homeInk': '#1c1d22'},
    build: (c) {
      // Faces of a cube with edge 66, centred on (70,80) in a 140×160 box.
      Widget face(String part, String pts, Color fill) => _fill(Part(part,
          child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 160), shapes: [SvgShape.path('M${pts}Z', fill: fill, stroke: fill, width: 1)])));
      return StageBox(children: [
        _box(
            262,
            140,
            160,
            Stack(clipBehavior: Clip.none, children: [
              face('sb-top', '70,14 127.2,47 70,80 12.8,47', const Color(0xFFF0B63C)),
              face('sb-left', '12.8,47 70,80 70,146 12.8,113', c.accent),
              face('sb-right', '70,80 127.2,47 127.2,113 70,146', const Color(0xFF2B5BD0)),
            ])),
        _title(c, 454, 50),
      ]);
    },
    intro: (c) {
      // The middle keyframe has no transform: it runs 0 → 1 on E.out alone.
      Tk piece(String part, Tf from, num delay) => Tk(part, [Kf(o: 0, t: from, off: 0, ease: Ease.out), const Kf(o: 1, off: .35), const Kf(o: 1, t: Tf(), off: 1)], dur: 580, ease: Ease.linear, delay: delay);
      return [
        piece('sb-left', const Tf(x: -74, y: 38, rot: -14), 0),
        piece('sb-right', const Tf(x: 74, y: 38, rot: 14), 90),
        piece('sb-top', const Tf(y: -78, rot: 10), 180),
        ..._name(600),
      ];
    },
  ),

  // 6 — Stage light.
  SplashDef(
    id: 'lrn-stage-light',
    cat: 'learning',
    sub: 'courses',
    name: 'Stage Light',
    line: 'A dark stage; a soft cone of warm light fades up from above and the wordmark is lit inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Virtuo', 'tagline': 'Learn the craft from its masters', 'mark': 'star', 'bg': '#0c0b0e', 'ink': '#f3ede2', 'accent': '#e7c07c', 'muted': '#a49d92', 'homeBg': '#f7f4ee', 'homeInk': '#0c0b0e'},
    build: (c) {
      final a = c.accent;
      // The polygon's box is x 54…336, y −20…528; the filter region is
      // x −20 % / w 140 %, y −5 % / h 110 % of it: (−2.4, −47.4) to (392.4, 555.4).
      final cone = ClipRect(
        clipper: const _RectClip(Rect.fromLTRB(-2.4, -47.4, 392.4, 555.4)),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10, tileMode: TileMode.decal),
          child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 390, 844), width: 390, height: 844, shapes: [
            SvgShape.path('M172,-20 218,-20 336,528 54,528Z',
                gradient: SvgGradient([a.withValues(alpha: .02), a.withValues(alpha: .11), a.withValues(alpha: .16)], stops: const [0, .7, 1], x1: 0, y1: 0, x2: 0, y2: 1)),
          ]),
        ),
      );
      return StageBox(children: [
        _fill(Part('sl-cone', child: cone)),
        _fill(Part('sl-pool',
            child: Stack(children: [
              // <ellipse cx 195 cy 528 rx 170 ry 34> with a default radialGradient.
              Positioned(left: 25, top: 494, width: 340, height: 68, child: RadialGlow(colors: [a.withValues(alpha: .26), a.withValues(alpha: 0)])),
            ]))),
        _title(c, 404, 58,
            gap: 16,
            weight: FontWeight.w400,
            ls: .01,
            word: (style) => Part.builder('t-word', builder: (_, v) => Line(c.a.brand, style.copyWith(color: v.color ?? c.ink)))),
      ]);
    },
    intro: (c) => [
      Tk('sl-cone', const [Kf(o: 0), Kf(o: 1)], dur: 760, ease: _calm),
      Tk('sl-pool', const [Kf(o: 0, t: Tf(sx: .7)), Kf(o: 1, t: Tf())], dur: 600, ease: _calm, delay: 180),
      // The name comes up out of the dark, as the light reaches it.
      Tk('t-word', [const Kf(o: 0, color: Color(0xFF3D372D), blur: 4), Kf(o: 1, color: c.ink, blur: 0)], dur: 620, ease: _calm, delay: 300),
      Moves.fadeUp('t-tag', 660, 300, 6),
    ],
  ),

  // 7 — Module stack.
  SplashDef(
    id: 'lrn-module-stack',
    cat: 'learning',
    sub: 'courses',
    name: 'Module Stack',
    line: 'Module cards stack up like a syllabus, each title peeking above the next; the top card carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'categories', 'colours'],
    args: const {
      'brand': 'Modulo',
      'tagline': 'Your course, one module at a time',
      'mark': 'book',
      'bg': '#eef1f6',
      'ink': '#16203a',
      'accent': '#2f54d1',
      'muted': '#5b6478',
      'homeBg': '#f7f8fb',
      'homeInk': '#16203a',
      'categories': ['Foundations', 'Research', 'Systems', 'Portfolio'],
    },
    build: (c) {
      // A syllabus: each earlier module peeks 26 px above the next, its title showing.
      const w = 232.0, h = 118.0, top = 304.0, p = 26.0;
      final cats = c.a.categories;
      TextStyle t(Color col, FontWeight wt) => SplashFonts.sans(size: 12, weight: wt, color: col, height: 1);
      Widget back(int d, int k) => _box(
          top - p * d,
          w - 12 * d,
          h,
          Part('ms-c$k',
              child: DecoratedBox(
                decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(18), boxShadow: [
                  cssShadow(0, 0, 0, cmix(c.ink, .09, transparent), spread: 1),
                  cssShadow(0, -6, 18, const Color.fromRGBO(22, 32, 58, .35), spread: -14),
                ]),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 16,
                    top: 7,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('0${k + 1}', style: t(c.accent, FontWeight.w700), softWrap: false),
                      const SizedBox(width: 8),
                      Text(k < cats.length ? cats[k] : 'Module', style: t(c.ink, FontWeight.w600), softWrap: false),
                    ]),
                  ),
                  Positioned(right: 16, top: 7, child: Text('${const ['4', '6', '5'][k]} lessons', style: t(c.muted, FontWeight.w500), softWrap: false)),
                ]),
              )));
      return StageBox(children: [
        for (final (k, d) in const [(0, 3), (1, 2), (2, 1)]) back(d, k),
        _box(
            top,
            w,
            h,
            Part('ms-c3',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18), boxShadow: [cssShadow(0, 18, 36, cmix(c.accent, .8, transparent), spread: -18)]),
                  child: Center(child: c.mark(size: 60, color: _white)),
                ))),
        _title(c, 450, 48),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('ms-c$i', const [Kf(o: 0, t: Tf(y: 22)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: i * 130),
      ..._name(600),
    ],
  ),

  // ===================== CODING =============================================

  // 8 — Bracket close.
  SplashDef(
    id: 'lrn-bracket-close',
    cat: 'learning',
    sub: 'coding',
    name: 'Bracket Close',
    line: 'Curly braces slide in from both edges and close around the monogram; the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Braceway', 'tagline': 'Learn to code, properly', 'mark': 'monogram', 'bg': '#11151c', 'ink': '#e9eef5', 'accent': '#ff9157', 'muted': '#9aa6b5', 'homeBg': '#f5f7fa', 'homeInk': '#11151c'},
    build: (c) {
      // A 140 px flex row centred at top 282, gap 16: brace 56 × 124 (112 +
      // 12 padding), mark 84, brace — 228 wide from x 81, items centred.
      Widget br(String part, String ch, double left) => Positioned(
            left: left,
            top: 282 + (140 - 124) / 2,
            width: 56,
            height: 112,
            child: Part(part, child: Line(ch, SplashFonts.grotesk(size: 112, weight: FontWeight.w500, color: c.accent, height: 1))),
          );
      return StageBox(children: [
        br('bc-l', '{', 81),
        Positioned(left: 153, top: 282 + (140 - 84) / 2, child: _monogram(c, 'bc-rect', 'bc-text', 84)),
        br('bc-r', '}', 253),
        _title(c, 452, 46, face: SplashFace.grotesk),
      ]);
    },
    intro: (c) {
      List<Tk> slide(String part, double dx) => [
            Tk(part, [Kf(t: Tf(x: dx)), const Kf(t: Tf())], dur: 560, ease: Ease.drawer, delay: 40),
            Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 40),
          ];
      return [
        ...slide('bc-l', -64),
        ...slide('bc-r', 64),
        Moves.draw('bc-rect', 380, 420, Ease.out),
        Tk('bc-text', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 480),
        ..._name(600),
      ];
    },
  ),

  // 9 — Terminal type.
  SplashDef(
    id: 'lrn-terminal-type',
    cat: 'learning',
    sub: 'coding',
    name: 'Terminal Type',
    line: '"> learn" types out in a quiet terminal pill, the caret blinks once, and the name rises beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Kernel', 'tagline': 'Code a little every day', 'mark': 'monogram', 'bg': '#0b1311', 'ink': '#dff5e8', 'accent': '#3ddc97', 'muted': '#93b3a5', 'homeBg': '#f4f8f6', 'homeInk': '#0b1311'},
    build: (c) {
      final chars = _ttChars();
      final ws = _ttWidths();
      final style = SplashFonts.grotesk(size: 26, weight: FontWeight.w500, height: 1, ls: .01).copyWith(fontFeatures: _tnum);
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 318,
          child: Center(
            child: Part('tt-pill',
                child: Container(
                  padding: const EdgeInsets.fromLTRB(26, 14, 24, 14),
                  decoration: BoxDecoration(color: cmix(c.accent, .07, transparent), borderRadius: BorderRadius.circular(16)),
                  foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: cmix(c.accent, .26, transparent), width: 1)),
                  child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (var i = 0; i < chars.length; i++)
                      SizedBox(
                        width: ws[i],
                        height: 26,
                        child: Part('tt-ch$i', child: Line(chars[i], style.copyWith(color: i == 0 ? c.accent : c.ink), align: TextAlign.left)),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(left: 3, bottom: 1),
                      child: Part('tt-caret', child: SizedBox(width: 15, height: 4, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1))))),
                    ),
                  ]),
                )),
          ),
        ),
        _title(c, 404, 50, face: SplashFace.grotesk),
      ]);
    },
    intro: (c) {
      const t0 = 140.0, step = 52.0, total = 900.0;
      // The HTML measures the caret's place after k characters (offsetLeft):
      // the sum of the spans' widths before it, relative to its rest (after
      // all of them), so xs[k] = prefix(k) − total width, and xs[n] = 0.
      final ws = _ttWidths();
      final sum = ws.fold<double>(0, (s, w) => s + w);
      final xs = <double>[];
      var pre = 0.0;
      for (final w in ws) {
        xs.add(pre - sum);
        pre += w;
      }
      xs.add(0);
      final frames = <Kf>[Kf(o: 0, t: Tf(x: xs[0]), off: 0, ease: _step)];
      for (var k = 0; k < xs.length; k++) {
        frames.add(Kf(o: 1, t: Tf(x: xs[k]), off: (k > 0 ? t0 + (k - 1) * step : t0 - 40) / total, ease: _step));
      }
      // One blink after typing, then the caret holds, on.
      frames.addAll(const [
        Kf(o: 0, t: Tf(), off: 600 / total, ease: _step),
        Kf(o: 1, t: Tf(), off: 780 / total, ease: _step),
        Kf(o: 1, t: Tf(), off: 1),
      ]);
      return [
        Tk('tt-pill', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        for (var i = 0; i < ws.length; i++) Moves.show('tt-ch$i', t0 + i * step),
        Tk('tt-caret', frames, dur: total.toInt(), ease: Ease.linear),
        ..._name(600),
      ];
    },
  ),

  // 10 — Syntax colour.
  SplashDef(
    id: 'lrn-syntax-colour',
    cat: 'learning',
    sub: 'coding',
    name: 'Syntax Colour',
    line: 'Grey lines of code appear, then take on syntax colours one line after another; the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lexer', 'tagline': 'Read code like a sentence', 'mark': 'monogram', 'bg': '#14161b', 'ink': '#eef0f4', 'accent': '#c49bff', 'muted': '#9da3b0', 'homeBg': '#f6f6f9', 'homeInk': '#14161b'},
    build: (c) => StageBox(children: [
      Positioned(
        left: 0,
        right: 0,
        top: 268,
        child: Center(
          child: Part('sc-code',
              child: Container(
                width: 270,
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 11),
                decoration: BoxDecoration(color: cmix(c.ink, .04, c.bg), borderRadius: BorderRadius.circular(20)),
                foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: cmix(c.ink, .08, transparent), width: 1)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < _scLines.length; i++) ...[
                    if (i > 0) const SizedBox(height: 13),
                    Part('sc-l$i',
                        child: Padding(
                          padding: EdgeInsets.only(left: _scLines[i].$1),
                          child: SizedBox(
                            height: 10,
                            child: Row(children: [
                              for (var j = 0; j < _scLines[i].$2.length; j++) ...[
                                if (j > 0) const SizedBox(width: 7),
                                SizedBox(
                                  width: _scLines[i].$2[j].$1,
                                  height: 10,
                                  child: Part.builder('sc-t$i-$j',
                                      builder: (_, v) => DecoratedBox(decoration: BoxDecoration(color: v.color ?? _scGrey, borderRadius: BorderRadius.circular(5)))),
                                ),
                              ],
                            ]),
                          ),
                        )),
                  ],
                ]),
              )),
        ),
      ),
      _title(c, 460, 48, face: SplashFace.grotesk),
    ]),
    intro: (c) => [
      Tk('sc-code', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      for (var i = 0; i < _scLines.length; i++) ...[
        Tk('sc-l$i', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 60 + i * 35),
        for (var j = 0; j < _scLines[i].$2.length; j++)
          Tk('sc-t$i-$j', [const Kf(color: _scGrey), Kf(color: _scLines[i].$2[j].$2)], dur: 200, ease: Ease.out, delay: 300 + i * 62 + j * 24),
      ],
      ..._name(600),
    ],
  ),
];

// ---- Terminal type: the typed characters ---------------------------------------

/// `[...'> learn']`, a space as a no-break space.
List<String> _ttChars() => [for (final ch in '> learn'.split('')) ch == ' ' ? ' ' : ch];

/// Each span's width (a flex item each, so no kerning across them): the
/// glyph's advance plus .01em letter-spacing — what the HTML's offsetLeft
/// adds up.
List<double> _ttWidths() => [for (final ch in _ttChars()) SplashFonts.measure(ch, face: SplashFace.grotesk, size: 26, weight: FontWeight.w500, ls: .01)];

// ---- Syntax colour: the code lines ----------------------------------------------

const _scGrey = Color(0xFF3A3F4B);
const _scK = Color(0xFFC49BFF), _scF = Color(0xFF6CB6FF), _scS = Color(0xFF8FD18A), _scN = Color(0xFFF2A86B), _scI = Color(0xFFD4D8E1), _scP = Color(0xFF7D8494), _scC = Color(0xFF596070);

/// `[indent, [width, colour]…]` — the longest line spans the full 248 px.
const List<(double, List<(double, Color)>)> _scLines = [
  (0, [(34, _scC), (96, _scC), (58, _scC)]),
  (0, [(40, _scK), (78, _scF), (10, _scP), (44, _scI), (10, _scP)]),
  (24, [(30, _scI), (12, _scP), (56, _scF), (10, _scP), (88, _scS)]),
  (24, [(26, _scK), (22, _scI), (14, _scP), (28, _scN), (10, _scP)]),
  (48, [(52, _scK), (36, _scI), (14, _scP), (24, _scN)]),
  (24, [(52, _scK), (64, _scI)]),
];

class _RectClip extends CustomClipper<Rect> {
  const _RectClip(this.rect);
  final Rect rect;
  @override
  Rect getClip(Size size) => rect;
  @override
  bool shouldReclip(_RectClip old) => old.rect != rect;
}
