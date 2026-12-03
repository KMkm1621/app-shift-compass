// Dating splashes D (variants/dat-d.js) — voice dating (6) and friend finder
// (4). Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still. Voice apps
// are calm (no bounce, 600–850 ms); friend finders upbeat and platonic
// (springs allowed, no hearts at all). No faces, photos, bodies, gendered
// pairs or promised outcomes.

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

// ---- Local helpers (the dat-d.js helpers) -------------------------------------

/// dat-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dat-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dat-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// dat-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The name's face: `.sp-word` (''), `.sp-word.sans`, `.sp-word.grotesk`.
TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later.
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A round dot.
Widget _dot(double size, Color color) => SizedBox.square(dimension: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// A `linearGradient x1=0 y1=0 x2=1 y2=1` (objectBoundingBox) on [d], as
/// the same line in user space over the path's exact SVG bounding box.
/// (`SvgGradient`'s objectBoundingBox linear form uses `Path.getBounds`,
/// which counts the Béziers' control points — wider than SVG's bbox for
/// Blur to Clear's blob.) In the unit box t = (u + v) / 2, so in user space
/// t = g · (p − topLeft) with g = (1 / 2w, 1 / 2h): the line runs from the
/// box's top-left to topLeft + g / |g|².
SvgGradient _diagonal(String d, List<Color> colors) {
  final b = svgExactBounds(svgPath(d));
  final gx = 1 / (2 * b.width), gy = 1 / (2 * b.height), g2 = gx * gx + gy * gy;
  return SvgGradient(colors, stops: const [0, 1], x1: b.left, y1: b.top, x2: b.left + gx / g2, y2: b.top + gy / g2, userSpace: true);
}

/// Shape Pop's shapes: [angle°, radius, kind, accent?, turn°].
const List<(double, double, String, bool, double)> _shapes = [
  (-90, 86, 'c', true, 0),
  (-30, 92, 's', false, 20),
  (30, 84, 't', true, -14),
  (90, 88, 'c', false, 0),
  (150, 90, 's', true, -18),
  (210, 84, 't', false, 12),
];

/// A shape's centre in the 200 box: (100 + r cos a, 100 + r sin a).
(double, double) _shapeAt(int i) {
  final (a, r, _, _, _) = _shapes[i];
  return (100 + r * math.cos(a * math.pi / 180), 100 + r * math.sin(a * math.pi / 180));
}

/// Group Circle's scattered spots each dot comes from.
const List<(double, double)> _gcFrom = [(-70, -90), (120, -40), (90, 110), (-110, 80), (-130, -30)];

final List<SplashDef> datingD = [
  // ===================== VOICE DATING =========================================

  // 1 — Letter Ink -------------------------------------------------------------
  SplashDef(
    id: 'dat-letter-ink',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Letter Ink',
    line: 'The name sets softly, then a handwritten underline draws itself beneath it like the end of a letter.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Penwhile', 'tagline': 'Words before faces', 'mark': 'wave', 'bg': '#f4efe6', 'ink': '#2a2233', 'accent': '#6c4fd1', 'homeBg': '#fbf8f3', 'homeInk': '#2a2233'},
    build: (c) {
      // The underline: 200 × 22, centred under the name, 4 px below its box
      // (top: 100 %, margin-top 4). The `data-name-outer` box has no padding.
      final line = Part.builder('li-line',
          builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 22), width: 200, height: 22, draw: v.draw, shapes: [
                SvgShape.path('M6 13c26-7 46 3 74-1s50-9 76-3c14 3 26 3 38-3', stroke: c.accent, width: 3.5),
              ]));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('li-mark', child: c.mark(size: 56, color: c.accent)),
          const SizedBox(height: 22),
          Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, right: 0, top: 52 + 4, height: 22, child: OverflowBox(minWidth: 200, maxWidth: 200, child: line)),
            Part('li-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          ]),
          const SizedBox(height: 28),
          Part('li-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('li-mark', 0, 320, 8),
      _blurIn('li-word', 120, 400),
      // The pen stroke: an easy start and a slow finish, like a hand.
      _draw('li-line', 400, 400, Ease.out),
      _fadeUp('li-tag', 560, 280, 6),
    ],
  ),

  // 2 — Voice Ripple -----------------------------------------------------------
  SplashDef(
    id: 'dat-voice-ripple',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Voice Ripple',
    line: 'Three soft rings spread out from the logo one after another and fade, like a voice carrying; the logo stays.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lullwave', 'tagline': 'Talk first, then meet', 'mark': 'wave', 'bg': '#1c1d3a', 'ink': '#f2f1ff', 'accent': '#8f9bff', 'homeBg': '#f5f5ff', 'homeInk': '#1c1d3a'},
    build: (c) {
      // A 2 px ring inside its 88 box (border-box).
      Widget ring(int i) => Positioned.fill(
            child: Part('vr-ring$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          );
      final art = SizedBox.square(
        dimension: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) ring(i),
          Positioned.fill(
            child: Part(
              'vr-disc',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: Part('vr-mark', child: c.mark(size: 52, color: c.bg))),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'vr', font: 'sans', size: 46, gap: 40);
    },
    intro: (c) => [
      Tk('vr-disc', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      _fadeIn('vr-mark', 160, 280),
      // Each ring: one track out and away (it ends invisible).
      for (var i = 0; i < 3; i++)
        Tk('vr-ring$i', const [
          Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(o: .6, t: Tf(s: 1.18), off: .2, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.9), off: 1),
        ], dur: 540, ease: Ease.linear, delay: 80 + i * 110),
      ..._nameIn('vr', 440, 360),
    ],
  ),

  // 3 — Letter Rise ------------------------------------------------------------
  SplashDef(
    id: 'dat-letter-rise',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Letter Rise',
    line: 'A letter slides part-way up out of an open envelope, the logo printed at its top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lettermoon', 'tagline': 'Slow letters, real replies', 'mark': 'heart', 'bg': '#eef1ff', 'ink': '#1b1f3a', 'accent': '#4d5bd8', 'homeBg': '#f7f8ff', 'homeInk': '#1b1f3a'},
    build: (c) {
      final paper = cmix(const Color(0xFFFFFFFF), .78, c.bg);
      final back = cmix(c.accent, .3, c.bg);
      final bar = cmix(c.ink, .18, transparent);
      final r10 = BorderRadius.circular(10);
      // The letter: 120 × 118, padding-top 12, the mark and two lines 8 apart.
      final letter = SizedBox(
        width: 120,
        height: 118,
        child: DecoratedBox(
          decoration: BoxDecoration(color: paper, borderRadius: r10, boxShadow: [cssShadow(0, 4, 14, const Color.fromRGBO(20, 20, 60, .12))]),
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
              c.mark(size: 46, color: c.accent),
              const SizedBox(height: 8),
              _box(64, 4, bar, BorderRadius.circular(2)),
              const SizedBox(height: 8),
              _box(44, 4, bar, BorderRadius.circular(2)),
            ]),
          ),
        ),
      );
      final art = Part(
        'lr-env',
        child: SizedBox(
          width: 170,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            // The back of the envelope (bottom 0: top 150 − 92).
            Positioned(left: 10, top: 58, child: _box(150, 92, back, BorderRadius.circular(12))),
            Positioned(left: 25, top: 0, child: Part('lr-letter', child: letter)),
            // The front pocket.
            Positioned(
              left: 10,
              top: 58,
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 92), width: 150, height: 92, shapes: [
                SvgShape.path('M0 26 75 58 150 26V80a12 12 0 0 1-12 12H12A12 12 0 0 1 0 80z', fill: c.accent),
              ]),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'lr', size: 48, gap: 26);
    },
    intro: (c) => [
      _fadeUp('lr-env', 0, 300, 10),
      // The letter rises out of the pocket and comes to rest half out.
      Tk('lr-letter', const [
        Kf(o: 0, t: Tf(y: 48), off: 0),
        Kf(o: 1, off: .3),
        Kf(o: 1, t: Tf(y: 0), off: 1),
      ], dur: 520, ease: Ease.out, delay: 120),
      ..._nameIn('lr', 460, 360),
    ],
  ),

  // 4 — Blur to Clear ----------------------------------------------------------
  SplashDef(
    id: 'dat-blur-clear',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Blur to Clear',
    line: 'A soft abstract shape comes slowly from blurred to clear, the way someone becomes clearer as you talk; the logo appears on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Softfocus', 'tagline': 'Get to know them first', 'mark': 'spark', 'bg': '#241a2e', 'ink': '#fbf3ff', 'accent': '#c99bff', 'homeBg': '#faf6ff', 'homeInk': '#241a2e'},
    build: (c) {
      const blob = 'M80 6c30 0 62 18 70 48s-8 66-40 82-74 8-94-18S-2 60 18 34 50 6 80 6z';
      final art = SizedBox(
        width: 156,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'bc-blob',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 156, 150), width: 156, height: 150, shapes: [
                SvgShape.path(blob, gradient: _diagonal(blob, [c.accent, cmix(c.accent, .55, c.bg)])),
              ]),
            ),
          ),
          Center(child: Part('bc-mark', child: c.mark(size: 64, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'bc', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('bc-blob', const [
        Kf(o: 0, blur: 14, t: Tf(s: 1.1, rot: -8)),
        Kf(o: 1, blur: 0, t: Tf(s: 1, rot: 0)),
      ], dur: 640, ease: Ease.out),
      Moves.scaleIn('bc-mark', 340, from: .9, dur: 340),
      ..._nameIn('bc', 460, 360),
    ],
  ),

  // 5 — Mic Breath -------------------------------------------------------------
  SplashDef(
    id: 'dat-mic-breath',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Mic Breath',
    line: 'A microphone outline draws itself, then swells and settles once like a slow breath before speaking.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Vocally', 'tagline': 'Say hello out loud', 'bg': '#e9f3ef', 'ink': '#13302a', 'accent': '#2f8f72', 'homeBg': '#f6fbf9', 'homeInk': '#13302a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 96, 120);
      Widget piece(String name, SvgShape shape) =>
          Positioned.fill(child: Part.builder(name, builder: (_, v) => SvgPaint(viewBox: vb, width: 80, height: 100, draw: v.draw, shapes: [shape])));
      final art = SizedBox.square(
        dimension: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('mb-halo', child: _dot(132, cmix(c.accent, .16, c.bg)))),
          // The 80 × 100 mic, centred in the 132 square.
          Positioned(
            left: 26,
            top: 16,
            child: Part(
              'mb-mic',
              child: SizedBox(
                width: 80,
                height: 100,
                child: Stack(clipBehavior: Clip.none, children: [
                  piece('mb-body', SvgShape.rect(30, 6, 36, 62, rx: 18, stroke: c.accent, width: 5)),
                  piece('mb-arc', SvgShape.path('M16 50a32 32 0 0 0 64 0', stroke: c.accent, width: 5)),
                  piece('mb-stand', SvgShape.path('M48 82v18M34 106h28', stroke: c.accent, width: 5)),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'mb', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Moves.scaleIn('mb-halo', 0, from: .88, dur: 520),
      _draw('mb-body', 40, 380),
      _draw('mb-arc', 160, 320),
      _draw('mb-stand', 280, 260),
      // One breath: in, and back to rest.
      Tk('mb-mic', const [
        Kf(t: Tf(s: 1), off: 0, ease: Ease.inOut),
        Kf(t: Tf(s: 1.07), off: .45, ease: Ease.inOut),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 440, ease: Ease.linear, delay: 360),
      ..._nameIn('mb', 460, 360),
    ],
  ),

  // 6 — Typing Dots ------------------------------------------------------------
  SplashDef(
    id: 'dat-typing-dots',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Typing Dots',
    line: 'Three typing dots lift once each in turn, then fade to make room for the name in the same spot.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Quietline', 'tagline': 'Talk it through first', 'mark': 'chat', 'bg': '#fff7ef', 'ink': '#2d1c14', 'accent': '#3a6fc4', 'homeBg': '#fffbf6', 'homeInk': '#2d1c14'},
    build: (c) {
      // Each dot: 11 px, ink at opacity .55 (one flat fill: the same as
      // the colour at alpha .55).
      final dotColor = cmix(c.ink, .55, transparent);
      final pill = SizedBox(
        width: 84,
        height: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.ink, .09, c.bg), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 9),
              Part('td-dot$i', child: _dot(11, dotColor)),
            ],
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('td-mark', child: c.mark(size: 72, color: c.accent)),
          const SizedBox(height: 26),
          // The pill centred on the name's box (left/top 50 %, margins −half),
          // under it. The `data-name-outer` box has no padding.
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: OverflowBox(minWidth: 84, maxWidth: 84, minHeight: 40, maxHeight: 40, child: Part('td-pill', child: pill))),
            Part('td-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          ]),
          const SizedBox(height: 12),
          Part('td-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('td-mark', 0, 320, 8),
      // The pill: one track in, hold, and out as the name arrives.
      Tk('td-pill', const [
        Kf(o: 0, t: Tf(s: .92), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .2),
        Kf(o: 1, t: Tf(s: 1), off: .74, ease: Ease.exit),
        Kf(o: 0, t: Tf(s: .94), off: 1),
      ], dur: 540, ease: Ease.linear, delay: 40),
      // Each dot lifts once and comes back down.
      for (var i = 0; i < 3; i++)
        Tk('td-dot$i', const [
          Kf(t: Tf(y: 0), off: 0, ease: Ease.out),
          Kf(t: Tf(y: -7), off: .45, ease: Ease.inOut),
          Kf(t: Tf(y: 0), off: 1),
        ], dur: 240, ease: Ease.linear, delay: 110 + i * 85),
      _blurIn('td-word', 480, 360),
      _fadeUp('td-tag', 560, 260, 6),
    ],
  ),

  // ===================== FRIEND FINDER ========================================

  // 7 — Pin Trail --------------------------------------------------------------
  SplashDef(
    id: 'dat-pin-trail',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Pin Trail',
    line: 'Three map pins drop in one after another, and a dotted trail runs through them like a plan for the afternoon.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Wayfriend', 'tagline': 'Plans with people nearby', 'bg': '#e8f6ff', 'ink': '#0f2a3d', 'accent': '#f07a2a', 'homeBg': '#f5fbff', 'homeInk': '#0f2a3d'},
    build: (c) {
      final side = cmix(c.ink, .62, c.bg);
      // A pin whose tip sits at (x, y); w is its width, h = w · 40 / 28.
      Widget pin(int i, double x, double y, double w, Color fill) {
        final h = w * 40 / 28;
        return Positioned(
          left: x - w / 2,
          top: y - h,
          child: Part(
            'pt-pin$i',
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 28, 40), width: w, height: h, shapes: [
              SvgShape.path('M14 40S0 24 0 14a14 14 0 0 1 28 0c0 10-14 26-14 26z', fill: fill),
              SvgShape.circle(14, 14, 5.5, fill: c.bg),
            ]),
          ),
        );
      }

      final art = SizedBox(
        width: 220,
        height: 116,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'pt-trail',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 116), width: 220, height: 116, shapes: [
                SvgShape.path('M30 104C62 104 78 78 110 78S158 100 190 100', stroke: c.ink, opacity: .45, width: 3.5, dash: const [1, 9]),
              ]),
            ),
          ),
          pin(0, 30, 104, 28, side),
          pin(1, 110, 78, 40, c.accent),
          pin(2, 190, 100, 28, side),
        ]),
      );
      return _col(c, art, pre: 'pt', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('pt-pin$i', const [Kf(t: Tf(y: -40)), Kf(t: Tf(y: 0))], spring: Spring.pop, delay: i * 110),
      for (var i = 0; i < 3; i++) _fadeIn('pt-pin$i', i * 110, 160),
      // The trail wipes on from the first pin to the last.
      Tk('pt-trail', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 440, ease: Ease.inOut, delay: 240),
      ..._nameIn('pt', 540),
    ],
  ),

  // 8 — Shape Pop --------------------------------------------------------------
  SplashDef(
    id: 'dat-shape-pop',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Shape Pop',
    line: 'Little circles, squares and triangles pop out from the logo in every direction and settle around it like a party of new friends.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Buddyloop', 'tagline': 'Find your people', 'mark': 'globe', 'bg': '#2a1f5c', 'ink': '#ffffff', 'accent': '#ffd23f', 'homeBg': '#f7f5ff', 'homeInk': '#2a1f5c'},
    build: (c) {
      final soft = cmix(c.ink, .7, c.bg);
      Widget shape(int i) {
        final (_, _, k, acc, _) = _shapes[i];
        final col = acc ? c.accent : soft;
        final (x, y) = _shapeAt(i);
        final inner = switch (k) {
          'c' => _dot(20, col),
          's' => _box(18, 18, col, BorderRadius.circular(4)),
          _ => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 22, 20), width: 22, height: 20, shapes: [
              SvgShape.path('M11 1.5 21 18.5H1z', fill: col, stroke: col, width: 2),
            ]),
        };
        // left / top as the HTML writes them: toFixed(1).
        return Positioned(
          left: toFixed(x - 11),
          top: toFixed(y - 10),
          child: Part('sh-shape$i', child: SizedBox(width: 22, height: 20, child: Center(child: inner))),
        );
      }

      final art = SizedBox.square(
        dimension: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _shapes.length; i++) shape(i),
          Positioned(
            left: 56,
            top: 56,
            child: Part(
              'sh-disc',
              child: SizedBox.square(
                dimension: 88,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  child: Center(child: c.mark(size: 54, color: c.bg)),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'sh', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) => [
      Moves.scaleIn('sh-disc', 0, from: .7, spring: Spring.pop),
      // Each shape flies out from behind the logo on a spring and turns as it
      // lands (data-dx / data-dy: toFixed(1) of the way back to the centre).
      for (var i = 0; i < _shapes.length; i++)
        Tk('sh-shape$i', [
          Kf(t: Tf(x: toFixed(100 - _shapeAt(i).$1), y: toFixed(100 - _shapeAt(i).$2), s: .5, rot: 0)),
          Kf(t: Tf(x: 0, y: 0, s: 1, rot: _shapes[i].$5)),
        ], spring: Spring.pop, delay: 120 + i * 40),
      for (var i = 0; i < _shapes.length; i++) _fadeIn('sh-shape$i', 120 + i * 40, 160),
      ..._nameIn('sh', 520),
    ],
  ),

  // 9 — Wave Hello -------------------------------------------------------------
  SplashDef(
    id: 'dat-wave-hello',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Wave Hello',
    line: 'A friendly open hand pops up and waves twice from the wrist, two little motion arcs drawing beside it, then it rests.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hellowyn', 'tagline': 'Friends for the weekend', 'bg': '#e6f7ec', 'ink': '#12301d', 'accent': '#22a35a', 'homeBg': '#f5fcf7', 'homeInk': '#12301d'},
    build: (c) {
      // An open palm built from rounded bars: four fingers, a thumb, the palm.
      SvgShape f(double x, double y, double h) => SvgShape.rect(x, y, 11, h, rx: 5.5, fill: c.accent);
      final hand = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 96, 120), width: 96, height: 120, shapes: [
        f(22, 20, 52),
        f(35, 8, 62),
        f(48, 10, 60),
        f(61, 22, 50),
        SvgShape.path('M30 86 13 62', stroke: c.accent, width: 11),
        SvgShape.path('M22 56h50v24c0 18-11 32-25 32S22 98 22 80z', fill: c.accent),
      ]);
      const arcs = ['M128 22c8 6 12 14 12 24', 'M22 22c-8 6-12 14-12 24'];
      final art = SizedBox(
        width: 150,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin 50 % 100 %: the wrist.
          Positioned(left: 28, top: 6, child: Part('wh-pop', child: Part('wh-hand', origin: Alignment.bottomCenter, child: hand))),
          for (var i = 0; i < 2; i++)
            Positioned.fill(
              child: Part.builder('wh-arc$i',
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 130), width: 150, height: 130, draw: v.draw, shapes: [
                        SvgShape.path(arcs[i], stroke: c.ink, opacity: .5, width: 4),
                      ])),
            ),
        ]),
      );
      return _col(c, art, pre: 'wh', font: 'grotesk', size: 46, gap: 22);
    },
    intro: (c) => [
      // Opacity rides the spring with the transform (one track).
      Tk('wh-pop', const [Kf(o: 0, t: Tf(y: 16, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft),
      // Two waves from the wrist, then rest upright.
      Tk('wh-hand', const [
        Kf(t: Tf(rot: 0), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: 14), off: .2, ease: Ease.inOut),
        Kf(t: Tf(rot: -10), off: .45, ease: Ease.inOut),
        Kf(t: Tf(rot: 12), off: .7, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 620, ease: Ease.linear, delay: 120),
      for (var i = 0; i < 2; i++) _draw('wh-arc$i', 220 + i * 120, 280, Ease.out),
      ..._nameIn('wh', 560),
    ],
  ),

  // 10 — Group Circle ----------------------------------------------------------
  SplashDef(
    id: 'dat-group-circle',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Group Circle',
    line: 'Five dots drift in from all around and gather into a ring round the logo, a group coming together.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Circlemore', 'tagline': 'Your crew, a tap away', 'mark': 'pin', 'bg': '#fdf1e7', 'ink': '#33200f', 'accent': '#d9622a', 'homeBg': '#fffaf5', 'homeInk': '#33200f'},
    build: (c) {
      // Final ring positions: 74 px round (90, 90), from 12 o'clock every 72°.
      Widget dot(int i) {
        final a = (-90 + i * 72) * math.pi / 180;
        final x = 90 + 74 * math.cos(a), y = 90 + 74 * math.sin(a);
        final fill = i.isOdd ? cmix(c.ink, .7, c.bg) : c.accent;
        return Positioned(left: toFixed(x - 11), top: toFixed(y - 11), child: Part('gc-dot$i', child: _dot(22, fill)));
      }

      final art = SizedBox.square(
        dimension: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          // The 2 px ring at opacity .14 (its track ends there).
          Positioned(
            left: 16,
            top: 16,
            child: Part(
              'gc-ring',
              child: SizedBox.square(dimension: 148, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 2)))),
            ),
          ),
          for (var i = 0; i < _gcFrom.length; i++) dot(i),
          Positioned(left: 54, top: 54, child: Part('gc-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'gc', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) => [
      for (var i = 0; i < _gcFrom.length; i++)
        Tk('gc-dot$i', [
          Kf(t: Tf(x: _gcFrom[i].$1, y: _gcFrom[i].$2, s: .7)),
          const Kf(t: Tf(x: 0, y: 0, s: 1)),
        ], spring: Spring.soft, delay: i * 55),
      for (var i = 0; i < _gcFrom.length; i++) _fadeIn('gc-dot$i', i * 55, 180),
      Tk('gc-ring', const [Kf(o: 0, t: Tf(s: 1.12)), Kf(o: .14, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 240),
      Moves.scaleIn('gc-mark', 340, from: .8, spring: Spring.pop),
      ..._nameIn('gc', 540),
    ],
  ),
];
