// Jobs & work splashes B (variants/job-b.js) — freelance (5) and shift work (5).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Jobs is calm, steady and respectful: objects and abstract shapes only (no
// people, no hands), no outcomes or pressure, no racing clocks; overshoot
// ≤ 1.06, no shakes, no loops. The only number is the app's own `sale`.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the job-b.js helpers) -------------------------------------

/// job-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// job-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// job-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// job-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// job-b.js `pop`: a gentle pop, from → 1.04 → 1 (overshoot under the 1.06
/// cap), one linear track with keyframe easings.
Tk _pop(String part, num delay, [int dur = 320, double from = .9]) => Tk(
      part,
      [
        Kf(o: 0, t: Tf(s: from), off: 0, ease: Ease.out),
        const Kf(o: 1, t: Tf(s: 1.04), off: .6, ease: Ease.inOut),
        const Kf(o: 1, t: Tf(s: 1), off: 1),
      ],
      dur: dur,
      ease: Ease.linear,
      delay: delay,
    );

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, after, between, tagGap})`: an object,
/// the name (margin-top [gap]), [between], the tagline (margin-top [tagGap])
/// and [after] — centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? between, double tagGap = 12, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        ?between,
        SizedBox(height: tagGap),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `chip(c, cls)`: the app's short value (`sale`) as a soft chip in the
/// accent tint (margin-top 18, padding 9 16, 600 15/1.1 sans).
Widget _chip(SplashCtx c, String part) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Part(
        part,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
          decoration: BoxDecoration(color: cmix(c.accent, .18, c.bg), borderRadius: BorderRadius.circular(999)),
          child: Line(c.a.sale ?? '', SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.ink, height: 1.1)),
        ),
      ),
    );

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, [double radius = 0]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// A drawn-on stroke in a [w] × [h] SVG (viewBox = the box).
Widget _drawn(String part, double w, double h, List<SvgShape> shapes) =>
    Part.builder(part, builder: (_, v) => SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: v.draw));

/// `transform-origin: x y` (px) of a [w] × [h] box.
Alignment _at(double x, double y, double w, double h) => Alignment(x / w * 2 - 1, y / h * 2 - 1);

/// Clock Hand's three ticks at 3, 6 and 9 o'clock, `toFixed(1)` as the HTML
/// writes them.
String _chTicks() {
  final out = StringBuffer();
  for (final d in const [90, 180, 270]) {
    final a = d * math.pi / 180;
    String f(double v) => v.toStringAsFixed(1);
    out.write('M${f(80 + math.sin(a) * 56)} ${f(124 - math.cos(a) * 56)}L${f(80 + math.sin(a) * 64)} ${f(124 - math.cos(a) * 64)}');
  }
  return out.toString();
}

final List<SplashDef> jobsB = [
  // ===================== FREELANCE ============================================

  // 1 — Cursor Tap -------------------------------------------------------------
  SplashDef(
    id: 'job-cursor-tap',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Cursor Tap',
    line: 'A pointer glides up to a soft pill button and taps it once; colour ripples out from the tap, fills the button and the logo appears on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pitchloom', 'tagline': 'Your next project, one tap in', 'mark': 'case', 'bg': '#191629', 'ink': '#f3f0ff', 'accent': '#9d8cff', 'homeBg': '#f7f6ff', 'homeInk': '#191629'},
    build: (c) {
      // The tap lands at (128, 56) in the art = (112, 36) in the button; the
      // ripple (r 120) covers the button's farthest corner from there.
      final art = SizedBox(
        width: 200,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 16,
            top: 20,
            width: 168,
            height: 56,
            child: Part(
              'ct-btn',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: _box(168, 56, cmix(c.accent, .22, c.bg), 28)),
                  Positioned(left: -8, top: -84, width: 240, height: 240, child: Part('ct-ripple', child: _box(240, 240, c.accent, 120))),
                  Positioned(left: 68, top: 12, child: Part('ct-mark', child: c.mark(size: 32, color: c.bg))),
                ]),
              ),
            ),
          ),
          Positioned(
            left: 128,
            top: 56,
            width: 30,
            height: 36,
            child: Part(
              'ct-ptr',
              origin: _at(2, 2, 30, 36),
              // No stroke-linecap: SVG's butt (the path is closed).
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 30, 36), width: 30, height: 36, shapes: [
                SvgShape.path('M2 2v28l7.5-7 5 11 5-2.4-5-10.6H25z', fill: c.ink, stroke: c.bg, width: 2, cap: StrokeCap.butt, join: StrokeJoin.round),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ct', size: 48, gap: 30);
    },
    intro: (c) => [
      // The soft button: in, then pressed once as the pointer taps (one track).
      Tk('ct-btn', const [
        Kf(o: 0, t: Tf(s: .94), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .4),
        Kf(o: 1, t: Tf(s: 1), off: .6, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .95), off: .68, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 680, ease: Ease.linear),
      // The pointer glides in on a curve, taps, and stays resting on the button.
      Tk('ct-ptr', const [
        Kf(t: Tf(x: 70, y: 60), off: 0, ease: Ease.out),
        Kf(t: Tf(x: 10, y: 26), off: .4, ease: Ease.inOut),
        Kf(t: Tf(x: 0, y: 0), off: .72, ease: Ease.out),
        Kf(t: Tf(x: 0, y: 0, s: .86), off: .84, ease: Ease.out),
        Kf(t: Tf(x: 0, y: 0, s: 1), off: 1),
      ], dur: 560, ease: Ease.linear),
      _fadeIn('ct-ptr', 0, 200),
      // The colour ripples out from the tap and fills the button.
      Tk('ct-ripple', const [Kf(o: 0, t: Tf(s: .08)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: 440),
      Tk('ct-mark', const [Kf(o: 0, t: Tf(s: .88)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 620),
      ..._nameIn('ct', 560),
    ],
  ),

  // 2 — Orbit Snap -------------------------------------------------------------
  SplashDef(
    id: 'job-orbit-snap',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Orbit Snap',
    line: 'Three dots circle the centre once, then draw in and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tandemry', 'tagline': 'Freelancers and clients, in sync', 'mark': 'spark', 'bg': '#0f2027', 'ink': '#eaf6f6', 'accent': '#5fd1c1', 'homeBg': '#f3fafa', 'homeInk': '#0f2027'},
    build: (c) {
      // Each dot's own `opacity: 1 - i * .2` is replaced by its opacity
      // track (fill both), so the dot itself is painted opaque.
      Widget orb(int i) => Positioned(
            left: 0,
            top: 0,
            width: 150,
            height: 150,
            child: Part(
              'os-orb$i',
              child: Stack(children: [
                Positioned(
                  left: 66,
                  top: 66,
                  width: 18,
                  height: 18,
                  child: Part('os-dot$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                ),
              ]),
            ),
          );
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'os-ring',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 150), width: 150, height: 150, shapes: [
                SvgShape.circle(75, 75, 62, stroke: c.ink.withValues(alpha: .14), width: 2),
              ]),
            ),
          ),
          for (var i = 0; i < 3; i++) orb(i),
          Positioned(left: 37, top: 37, child: Part('os-mark', child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'os', size: 48, gap: 28);
    },
    intro: (c) => [
      // The faint orbit fades in, then out as the dots come home.
      Tk('os-ring', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3), Kf(o: 1, off: .65, ease: Ease.out), Kf(o: 0, off: 1)], dur: 760, ease: Ease.linear),
      // One turn each, 120° apart, easing in and out (no spin loop).
      for (var i = 0; i < 3; i++) Tk('os-orb$i', [Kf(t: Tf(rot: i * 120.0)), Kf(t: Tf(rot: i * 120.0 + 360))], dur: 620, ease: Ease.inOut),
      // Out on the orbit, then pulled in to the centre and gone.
      for (var i = 0; i < 3; i++)
        Tk('os-dot$i', const [
          Kf(t: Tf(y: -62, s: .7), off: 0, ease: Ease.out),
          Kf(t: Tf(y: -62, s: 1), off: .25),
          Kf(t: Tf(y: -62, s: 1), off: .7, ease: Ease.inOut),
          Kf(t: Tf(y: 0, s: .5), off: 1),
        ], dur: 660, ease: Ease.linear),
      for (var i = 0; i < 3; i++)
        Tk('os-dot$i', [
          const Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1 - i * .2, off: .2),
          Kf(o: 1 - i * .2, off: .86, ease: Ease.out),
          const Kf(o: 0, off: 1),
        ], dur: 700, ease: Ease.linear),
      _pop('os-mark', 600, 320, .9),
      ..._nameIn('os', 560),
    ],
  ),

  // 3 — Ribbon Out -------------------------------------------------------------
  SplashDef(
    id: 'job-ribbon-out',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Ribbon Out',
    line: 'A soft ribbon sweeps out from left to right and the name rises up under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Loopwright', 'tagline': 'Projects, wrapped up neatly', 'mark': 'case', 'bg': '#fdf4ee', 'ink': '#2a1a14', 'accent': '#d8604a', 'homeBg': '#fffaf6', 'homeInk': '#2a1a14'},
    build: (c) {
      final art = SizedBox(
        width: 280,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: _drawn('ro-back', 280, 96, [SvgShape.path('M18 70C70 72 92 22 140 30S214 74 262 36', stroke: c.accent.withValues(alpha: .28), width: 22)])),
          Positioned.fill(child: _drawn('ro-front', 280, 96, [SvgShape.path('M18 58C70 60 92 14 140 22S214 62 262 26', stroke: c.accent, width: 14)])),
        ]),
      );
      return _col(c, art, pre: 'ro', size: 50, gap: 22);
    },
    intro: (c) => [
      _draw('ro-back', 0, 560),
      _draw('ro-front', 70, 560),
      // The name rises 16 px through a 4 px blur.
      Moves.blurIn('ro-word', 420, 420, 16, 4),
      _fadeUp('ro-tag', 520, 300, 6),
    ],
  ),

  // 4 — Sketch to Clean --------------------------------------------------------
  SplashDef(
    id: 'job-sketch-clean',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Sketch to Clean',
    line: 'A loose pencil sketch of the logo draws itself, then fades as the clean logo settles in its place.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Draftory', 'tagline': 'From brief to finished work', 'mark': 'case', 'bg': '#f4f1ea', 'ink': '#1f2430', 'accent': '#3b5bdb', 'homeBg': '#fbfaf6', 'homeInk': '#1f2430'},
    build: (c) {
      final slots = Mark.isImageLogo(c.a.mark) ? const <int?>[] : Mark.drawSlots(c.a.mark);
      // One loose copy: `translate(x, y) rotate(r)` about its centre; its
      // `[pathLength]` strokes are parts `sc-s<k>-<slot>`.
      Widget sketch(int k, double x, double y, double rot) => Positioned.fill(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.translationValues(x, y, 0)..rotateZ(rot * math.pi / 180),
              child: Builder(builder: (ctx) {
                if (slots.isEmpty) return c.mark(size: 104, color: c.ink);
                final each = [for (final s in slots) s == null ? 1.0 : Part.valuesOf(ctx, 'sc-s$k-$s').draw];
                return c.mark(size: 104, color: c.ink, drawEach: each);
              }),
            ),
          );
      final art = SizedBox(
        width: 104,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          // The wrapper's `opacity: .5` is replaced by its opacity track.
          Positioned.fill(
            child: Part('sc-sketch', child: Stack(clipBehavior: Clip.none, children: [sketch(0, -3, 2, -3), sketch(1, 3, -2, 2)])),
          ),
          Positioned.fill(child: Part('sc-clean', child: c.mark(size: 104, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sc', size: 48, gap: 28);
    },
    intro: (c) {
      final slots = Mark.isImageLogo(c.a.mark) ? const <int?>[] : Mark.drawSlots(c.a.mark);
      final n = slots.where((s) => s != null).length;
      return [
        // The sketch: one wrapper fade in → hold → out; its lines draw.
        Tk('sc-sketch', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: .5, off: .12), Kf(o: .5, off: .6, ease: Ease.out), Kf(o: 0, off: 1)], dur: 780, ease: Ease.linear),
        // `$$('.sc-s [pathLength]')`: both copies in DOM order, (i % 3) * 60.
        for (var k = 0; k < 2; k++)
          for (var s = 0; s < n; s++) _draw('sc-s$k-$s', ((k * n + s) % 3) * 60, 420, Ease.out),
        Moves.scaleIn('sc-clean', 440, from: .96, dur: 380),
        ..._nameIn('sc', 520),
      ];
    },
  ),

  // 5 — Meeting Line -----------------------------------------------------------
  SplashDef(
    id: 'job-meeting-line',
    cat: 'jobs',
    sub: 'freelance',
    name: 'Meeting Line',
    line: 'One line draws in from each side; they meet in the middle and the logo appears where they join.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Joinwell', 'tagline': 'Where clients meet makers', 'mark': 'knot', 'bg': '#14181f', 'ink': '#eef1f6', 'accent': '#f2b84b', 'homeBg': '#f6f7f9', 'homeInk': '#14181f'},
    build: (c) {
      final art = SizedBox(
        width: 300,
        height: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: _drawn('ml-l', 300, 88, [SvgShape.path('M6 44H104', stroke: c.accent, width: 4)])),
          Positioned.fill(child: _drawn('ml-r', 300, 88, [SvgShape.path('M294 44H196', stroke: c.accent, width: 4)])),
          Positioned(
            left: 106,
            top: 0,
            width: 88,
            height: 88,
            child: Part(
              'ml-mark',
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3)),
                child: Center(child: c.mark(size: 52, color: c.accent)),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ml', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('ml-l', 0, 460, Ease.inOut),
      _draw('ml-r', 0, 460, Ease.inOut),
      _pop('ml-mark', 400, 340, .9),
      ..._nameIn('ml', 520),
    ],
  ),

  // ===================== SHIFT WORK ===========================================

  // 6 — Clock Hand -------------------------------------------------------------
  SplashDef(
    id: 'job-clock-hand',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Clock Hand',
    line: 'A clock face fades in and its one hand sweeps a quarter turn up to the logo at twelve.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tidehour', 'tagline': 'Shifts that fit your week', 'mark': 'check', 'bg': '#fff6ee', 'ink': '#2b1a0e', 'accent': '#c4531c', 'homeBg': '#fffaf5', 'homeInk': '#2b1a0e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 200);
      final art = SizedBox(
        width: 160,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          // The dial: `rotate(-90 80 124)` starts it at twelve; no
          // stroke-linecap → butt.
          Positioned.fill(
            child: Part.builder('ch-dial',
                builder: (_, v) => SvgPaint(viewBox: vb, width: 160, height: 200, draw: v.draw, shapes: [
                      SvgShape.circle(80, 124, 72, stroke: c.ink.withValues(alpha: .22), width: 5, start: -90, cap: StrokeCap.butt),
                    ])),
          ),
          Positioned.fill(
            child: Part('ch-ticks', child: SvgPaint(viewBox: vb, width: 160, height: 200, shapes: [SvgShape.path(_chTicks(), stroke: c.ink.withValues(alpha: .4), width: 4)])),
          ),
          Positioned.fill(
            child: Part(
              'ch-hand',
              origin: _at(80, 124, 160, 200),
              child: SvgPaint(viewBox: vb, width: 160, height: 200, shapes: [
                SvgShape.path('M80 124V70', stroke: c.accent, width: 6),
                SvgShape.circle(80, 124, 8, fill: c.accent),
              ]),
            ),
          ),
          Positioned(
            left: 52,
            top: 0,
            width: 56,
            height: 56,
            child: Part(
              'ch-badge',
              child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: Center(child: c.mark(size: 34, color: c.bg))),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ch', font: 'grotesk', size: 46, gap: 24);
    },
    intro: (c) => [
      _draw('ch-dial', 0, 380, Ease.out),
      _fadeIn('ch-ticks', 60, 260),
      _fadeIn('ch-hand', 60, 220),
      // One calm quarter turn, from nine to twelve.
      Tk('ch-hand', const [Kf(t: Tf(rot: -90)), Kf(t: Tf(rot: 0))], dur: 520, ease: Ease.inOut, delay: 100),
      _pop('ch-badge', 540, 320, .9),
      ..._nameIn('ch', 560),
    ],
  ),

  // 7 — Toggle On --------------------------------------------------------------
  SplashDef(
    id: 'job-toggle-on',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Toggle On',
    line: 'A switch slides on and fills with the accent colour; the logo grows out of its knob.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Flipshift', 'tagline': 'Switch on, pick up a shift', 'mark': 'check', 'bg': '#10231c', 'ink': '#e9f7ef', 'accent': '#4cc38a', 'homeBg': '#f3faf6', 'homeInk': '#10231c'},
    build: (c) {
      // `mix(bg, ink, .16)`: the hex mix, a literal colour WAAPI tweens.
      final off = hexMix(c.bg, c.ink, .16);
      final art = Part.builder(
        'tg-track',
        builder: (_, v) => Container(
          width: 156,
          height: 84,
          decoration: BoxDecoration(color: v.color ?? off, borderRadius: BorderRadius.circular(42)),
          child: Stack(children: [
            Positioned(
              left: 8,
              top: 8,
              width: 68,
              height: 68,
              child: Part(
                'tg-knob',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
                  child: Center(child: Part('tg-mark', child: c.mark(size: 42, color: c.accent))),
                ),
              ),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'tg', size: 48, gap: 30);
    },
    intro: (c) {
      final off = hexMix(c.bg, c.ink, .16);
      return [
        Moves.scaleIn('tg-track', 0, from: .94, dur: 300),
        Tk('tg-track', [Kf(color: off), Kf(color: c.accent)], dur: 380, ease: Ease.out, delay: 240),
        Tk('tg-knob', const [Kf(o: 0, t: Tf(x: 0)), Kf(o: 1, t: Tf(x: 0), off: .25, ease: Ease.inOut), Kf(o: 1, t: Tf(x: 72))], dur: 600, ease: Ease.linear, delay: 40),
        Moves.scaleIn('tg-mark', 520, from: .6, dur: 340),
        ..._nameIn('tg', 560),
      ];
    },
  ),

  // 8 — Hour Ticks -------------------------------------------------------------
  SplashDef(
    id: 'job-hour-ticks',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Hour Ticks',
    line: 'Under the logo a row of hour ticks wipes in left to right, one span of it fills with the accent, and the name settles below it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tickrota', 'tagline': 'Your hours, laid out', 'mark': 'monogram', 'bg': '#f6f3ff', 'ink': '#221a3d', 'accent': '#6a4fd8', 'homeBg': '#fbfaff', 'homeInk': '#221a3d'},
    build: (c) {
      const n = 13, w = 240.0;
      final ticks = StringBuffer();
      for (var i = 0; i < n; i++) {
        final x = (i * w / (n - 1)).toStringAsFixed(1), tall = i % 4 == 0;
        ticks.write('M$x ${tall ? 2 : 7}L$x 16');
      }
      // viewBox="-3 0 246 18" at 246 × 18: user x = px − 3.
      const vb = Rect.fromLTWH(-3, 0, 246, 18);
      // The ruler sits between the logo and the name, clear of the tagline.
      final ruler = Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Part(
          'ht-ruler',
          child: SizedBox(
            width: 246,
            height: 18,
            child: Stack(clipBehavior: Clip.none, children: [
              // The span: `transform-box: fill-box; transform-origin: left`
              // — scaled from its own left edge (x 80 → 83 px).
              Positioned(left: 83, top: 12, width: 80, height: 6, child: Part('ht-span', origin: Alignment.centerLeft, child: _box(80, 6, c.accent, 3))),
              Positioned.fill(child: SvgPaint(viewBox: vb, width: 246, height: 18, shapes: [SvgShape.path(ticks.toString(), stroke: c.ink.withValues(alpha: .45), width: 2.5)])),
            ]),
          ),
        ),
      );
      final art = Column(mainAxisSize: MainAxisSize.min, children: [Part('ht-mark', child: c.mark(size: 64, color: c.accent)), ruler]);
      return _col(c, art, pre: 'ht', size: 48, gap: 22);
    },
    intro: (c) => [
      Tk('ht-ruler', const [Kf(clip: ClipInset(Len(-4), Len.pct(1), Len(-4), Len(-4))), Kf(clip: ClipInset(Len(-4), Len(-4), Len(-4), Len(-4)))], dur: 520, ease: Ease.inOut),
      Tk('ht-span', const [Kf(o: 0, t: Tf(sx: .2)), Kf(o: 1, t: Tf(sx: 1))], dur: 360, ease: Ease.out, delay: 380),
      _fadeUp('ht-mark', 80, 360, 8),
      ..._nameIn('ht', 500),
    ],
  ),

  // 9 — Shift Card -------------------------------------------------------------
  SplashDef(
    id: 'job-shift-card',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Shift Card',
    line: 'A shift card showing the open slot slides in from the right and settles; the name follows below.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Coverslot', 'tagline': 'Open shifts near you', 'mark': 'case', 'bg': '#fff1e6', 'ink': '#2a1608', 'accent': '#c2491a', 'homeBg': '#fffaf5', 'homeInk': '#2a1608', 'sale': 'Sat 9–5 open'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      final card = Part(
        'sh-card',
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [cssShadow(0, 10, 30, hexMix(c.ink, c.bg, .3), spread: -14)],
            ),
            child: Stack(children: [
              // The accent bar is a background layer: 4 px wide at 9 px 18 px,
              // `calc(100% - 36px)` tall.
              Positioned(left: 9, top: 18, bottom: 18, width: 4, child: ColoredBox(color: c.accent)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Part(
                    'sh-icon',
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: cmix(c.accent, .14, white), borderRadius: BorderRadius.circular(14)),
                      alignment: Alignment.center,
                      child: c.mark(size: 30, color: c.accent),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Line(c.a.sale ?? '', SplashFonts.sans(size: 18, weight: FontWeight.w600, color: c.ink, height: 1.1)),
                      const SizedBox(height: 8),
                      Part('sh-bar', origin: Alignment.centerLeft, child: Opacity(opacity: .18, child: _box(92, 6, c.ink, 3))),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
      return _col(c, card, pre: 'sh', size: 48, gap: 32);
    },
    intro: (c) => [
      Tk('sh-card', const [Kf(o: 0, t: Tf(x: 72)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Moves.growX('sh-bar', 300, 360),
      _fadeIn('sh-icon', 160, 280),
      ..._nameIn('sh', 480),
    ],
  ),

  // 10 — Sunrise Arc -----------------------------------------------------------
  SplashDef(
    id: 'job-sunrise-arc',
    cat: 'jobs',
    sub: 'shifts',
    name: 'Sunrise Arc',
    line: 'A warm arc rises over a horizon behind the name, like an early start; the open shift sits underneath.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Earlybell', 'tagline': 'Morning shifts, sorted', 'mark': 'sun', 'bg': '#1c1530', 'ink': '#fbf3e8', 'accent': '#ffb26b', 'homeBg': '#fdf8f2', 'homeInk': '#1c1530', 'sale': 'Mon 7–3 open'},
    build: (c) {
      final fill = cmix(c.accent, .26, c.bg);
      final art = SizedBox(
        width: 260,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 30,
                  top: 20,
                  width: 200,
                  height: 200,
                  child: Part(
                    'sa-sun',
                    // radial-gradient(circle at 50% 50%, fill 0 58%,
                    // transparent 59%) + inset 0 0 0 5px accent ring.
                    child: Stack(children: [
                      Positioned.fill(child: RadialGlow.circleAt(colors: [fill, fill, fill.withValues(alpha: 0)], stops: const [0, .58, .59])),
                      Positioned.fill(child: InsetShadow(color: c.accent, spread: 5, oval: true)),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(left: 0, right: 0, bottom: 0, height: 3, child: Part('sa-line', child: Opacity(opacity: .7, child: _box(260, 3, c.accent, 2)))),
        ]),
      );
      return _col(c, art, pre: 'sa', size: 48, gap: 22, after: _chip(c, 'sa-chip'));
    },
    intro: (c) => [
      Moves.growX('sa-line', 0, 420, Ease.inOut),
      Moves.fadeUp('sa-sun', 80, 640, 96),
      ..._nameIn('sa', 460),
      _fadeUp('sa-chip', 640, 300, 6),
    ],
  ),
];
