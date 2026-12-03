// Jobs & work splashes E (variants/job-e.js) — interview prep (3) and HR &
// teams (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Jobs is a calm, steady, respectful category: objects and abstract shapes
// only (no people, faces or hands), no outcomes, no pressure, no loops; the
// only number is the app's own `sale`. Overshoot ≤ 1.06.

import 'dart:math' as math;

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

// ---- Local helpers (the job-e.js helpers) -------------------------------------

/// job-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// job-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// job-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// job-e.js `settleIn`: opacity 0 → 1 and `scale(from)` → `scale(1)` in one
/// track (default 360 ms, from .92).
Tk _settleIn(String part, num delay, [int dur = 360, double from = .92]) => Moves.scaleIn(part, delay, from: from, dur: dur, ease: Ease.out);

/// `col(c, art, {pre, size, gap, after})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), then [after], centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name sharpens up 8 px (380 ms), the tagline
/// rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `position:absolute; left; top` (and an optional size).
Widget _at(double left, double top, Widget child, {double? w, double? h}) => Positioned(left: left, top: top, width: w, height: h, child: child);

/// A filled box [w] × [h] with [radius].
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

const Color _white = Color(0xFFFFFFFF);

final List<SplashDef> jobsE = [
  // ===================== INTERVIEW PREP ======================================

  // 1 — Focus Pull -------------------------------------------------------------
  SplashDef(
    id: 'job-focus-pull',
    cat: 'jobs',
    sub: 'interview',
    name: 'Focus Pull',
    line: 'A soft, blurred room of light pulls into focus as a gentle vignette settles at the edges; the logo and name sharpen last.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Steadyroom', 'tagline': 'Practise until it feels calm', 'mark': 'chat', 'bg': '#191427', 'ink': '#f4f0ff', 'accent': '#ffc95a', 'homeBg': '#f7f5fb', 'homeInk': '#191427'},
    build: (c) {
      // `radial-gradient(circle, color-mix(accent o%, transparent) 0%,
      // transparent 70%)` on an s × s square: a farthest-corner circle.
      Widget glow(double x, double y, double s, double o) => _at(
          x, y, RadialGlow.circleAt(colors: [cmix(c.accent, o / 100, transparent), transparent], stops: const [0, .7], premul: true),
          w: s, h: s);
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: Part('fp-back', child: StageBox(children: [glow(15, 70, 360, 22), glow(190, 520, 340, 20)])),
        ),
        const Positioned.fill(
          child: Part(
            'fp-vig',
            child: RadialGlow(
                size: Size(.75, .6), at: Offset(.5, .48), colors: [Color(0x00000000), Color.fromRGBO(0, 0, 0, .42)], stops: [.52, 1]),
          ),
        ),
        _col(c, Part('fp-mark', child: c.mark(size: 72, color: c.accent)), pre: 'fp', size: 50, gap: 24),
      ]);
    },
    intro: (c) => [
      Tk('fp-back', const [Kf(o: 0, t: Tf(s: 1.06), blur: 10), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 760, ease: Ease.out),
      _fadeIn('fp-vig', 120, 620),
      Tk('fp-mark', const [Kf(o: 0, t: Tf(s: 1.05), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 480, ease: Ease.out, delay: 200),
      ..._nameIn('fp', 420),
    ],
  ),

  // 2 — Question Turn ----------------------------------------------------------
  SplashDef(
    id: 'job-question-turn',
    cat: 'jobs',
    sub: 'interview',
    name: 'Question Turn',
    line: 'A tile with a question mark turns over, like a practice card, and shows the logo on its back.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Askwell', 'tagline': 'Every question, rehearsed', 'mark': 'chat', 'bg': '#14213a', 'ink': '#eef3ff', 'accent': '#7fc4ff', 'homeBg': '#f4f7fd', 'homeInk': '#14213a'},
    build: (c) {
      final front = SizedBox(
        width: 128,
        height: 128,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cmix(c.ink, .09, c.bg),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(width: 2, color: cmix(c.accent, .55, transparent)),
          ),
          child: Center(child: Line('?', SplashFonts.display(size: 70, weight: FontWeight.w600, color: c.accent, height: 1))),
        ),
      );
      final backFace = SizedBox(
        width: 128,
        height: 128,
        child: DecoratedBox(
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30)),
          child: Center(child: c.mark(size: 66, color: c.bg)),
        ),
      );
      // The far face is already turned `rotateY(180deg)` (backface-visibility: hidden).
      final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationY(math.pi), child: backFace);
      final art = Part(
        'qt-pop',
        child: SizedBox(width: 128, height: 128, child: Part.builder('qt-flip', builder: (_, v) => Backface(t: v.t, back: back, child: front))),
      );
      return _col(c, art, pre: 'qt', size: 50);
    },
    intro: (c) => [
      _settleIn('qt-pop', 0, 300),
      Tk('qt-flip', const [Kf(t: Tf(persp: 700, rotY: 0)), Kf(t: Tf(persp: 700, rotY: 180))], dur: 480, ease: Ease.inOut, delay: 180),
      ..._nameIn('qt', 460),
    ],
  ),

  // 3 — Steps Up ---------------------------------------------------------------
  SplashDef(
    id: 'job-steps-up',
    cat: 'jobs',
    sub: 'interview',
    name: 'Steps Up',
    line: 'Three steps wipe up one after another and the logo settles on the top one.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rehearsa', 'tagline': 'Prepare one step at a time', 'mark': 'spark', 'bg': '#2a1f17', 'ink': '#fbf3ea', 'accent': '#f2a65a', 'homeBg': '#fdf8f2', 'homeInk': '#2a1f17'},
    build: (c) {
      const r = BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9), bottomRight: Radius.circular(4), bottomLeft: Radius.circular(4));
      // `bottom: 0` in the 148 px box: top = 148 − h.
      Widget step(int i, double x, double h, Color fill) => _at(x, 148 - h, Part('su-s$i', child: _box(46, h, fill, r)));
      final art = SizedBox(
        width: 150,
        height: 148,
        child: Stack(clipBehavior: Clip.none, children: [
          step(1, 0, 36, cmix(c.ink, .22, c.bg)),
          step(2, 52, 66, cmix(c.ink, .38, c.bg)),
          step(3, 104, 96, c.accent),
          _at(104, 0, Part('su-mark', child: c.mark(size: 46, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'su', size: 48);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++)
        Tk('su-s${i + 1}', [Kf(clip: ClipInset.pct(1, 0, 0, 0, radii: const [9, 9, 4, 4])), Kf(clip: ClipInset.pct(0, 0, 0, 0, radii: const [9, 9, 4, 4]))],
            dur: 320, ease: Ease.out, delay: i * 100),
      Tk('su-mark', const [Kf(o: 0, t: Tf(y: -14)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 400),
      ..._nameIn('su', 460),
    ],
  ),

  // ===================== HR & TEAMS ===========================================

  // 4 — Calendar Flip ----------------------------------------------------------
  SplashDef(
    id: 'job-calendar-flip',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Calendar Flip',
    line: 'A blank calendar page flips up over its rings and the page beneath shows the logo — no dates.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Leavebook', 'tagline': 'Time off, planned together', 'mark': 'sun', 'bg': '#eef2f9', 'ink': '#17213a', 'accent': '#4a6cf7', 'homeBg': '#f7f9fd', 'homeInk': '#17213a'},
    build: (c) {
      // The page's grid: 4 columns of 22 px, gaps 10 (rows) / 9 (columns),
      // centred in 150 × 118 — 115 × 68, so it starts at (17.5, 25).
      final page = SizedBox(
        width: 150,
        height: 118,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: _white, borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 12; i++)
              _at(17.5 + (i % 4) * 31, 25 + (i ~/ 4) * 26.0, _box(22, 16, cmix(c.ink, i == 6 ? .18 : .08, _white), BorderRadius.circular(5))),
          ]),
        ),
      );
      final art = Part(
        'cf-card',
        child: SizedBox(
          width: 150,
          height: 158,
          child: DecoratedBox(
            decoration: BoxDecoration(
                color: _white, borderRadius: BorderRadius.circular(20), boxShadow: [cssShadow(0, 10, 30, const Color.fromRGBO(23, 33, 58, .12))]),
            child: Stack(clipBehavior: Clip.none, children: [
              _at(0, 0, _box(150, 40, c.accent, const BorderRadius.vertical(top: Radius.circular(20)))),
              _at(38, -8, _box(9, 22, c.ink, BorderRadius.circular(5))),
              _at(103, -8, _box(9, 22, c.ink, BorderRadius.circular(5))),
              _at(44, 68, Part('cf-mark', child: c.mark(size: 62, color: c.ink))),
              _at(0, 40, Part.builder('cf-page', origin: Alignment.topCenter, builder: (_, v) => Backface(t: v.t, child: page))),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'cf', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeUp('cf-card', 0, 320, 12),
      Tk('cf-page', const [Kf(t: Tf(persp: 600, rotX: 0)), Kf(t: Tf(persp: 600, rotX: 180))], dur: 460, ease: Ease.inOut, delay: 220),
      Tk('cf-mark', const [Kf(t: Tf(s: .9)), Kf(t: Tf(s: 1))], dur: 400, ease: Ease.out, delay: 380),
      ..._nameIn('cf', 460),
    ],
  ),

  // 5 — Leaf Line --------------------------------------------------------------
  SplashDef(
    id: 'job-leaf-line',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Leaf Line',
    line: 'One unbroken line draws along the ground and curls into a leaf, for time off; the logo and the leave balance follow.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Fernday',
      'tagline': 'Rest is part of the work',
      'mark': 'cup',
      'bg': '#eef4ea',
      'ink': '#1c2e1f',
      'accent': '#3f8a4f',
      'homeBg': '#f8fbf6',
      'homeInk': '#1c2e1f',
      'sale': '14 days left'
    },
    build: (c) {
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part.builder(
          'lf-line',
          builder: (_, v) => SvgPaint(
            shapes: [
              SvgShape.path('M14 96C52 95 92 92 120 80C138 44 168 26 204 16C198 50 174 76 120 80L174 38', stroke: c.accent, width: 5),
            ],
            viewBox: const Rect.fromLTWH(0, 0, 220, 104),
            width: 220,
            height: 104,
            draw: v.draw,
          ),
        ),
        const SizedBox(height: 22),
        Part('lf-mark', child: c.mark(size: 50, color: c.ink)),
      ]);
      final sale = c.a.sale;
      final after = (sale == null || sale.isEmpty)
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Part(
                'lf-sale',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .14, c.bg), borderRadius: BorderRadius.circular(999)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: Line(sale, SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1)),
                  ),
                ),
              ),
            );
      return _col(c, art, pre: 'lf', size: 48, gap: 22, after: after);
    },
    intro: (c) => [
      Moves.draw('lf-line', 0, 600),
      _settleIn('lf-mark', 340, 340),
      ..._nameIn('lf', 440),
      if (c.a.sale != null && c.a.sale!.isNotEmpty) _fadeUp('lf-sale', 590, 260, 6),
    ],
  ),

  // 6 — Envelope ---------------------------------------------------------------
  SplashDef(
    id: 'job-envelope',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Envelope',
    line: 'An envelope arrives, its flap swings open, and a plain card with the logo rises out — no amounts.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Paysleeve', 'tagline': 'Payslips, safely delivered', 'mark': 'case', 'bg': '#f6f1e9', 'ink': '#2a2118', 'accent': '#c0643a', 'homeBg': '#fcf9f4', 'homeInk': '#2a2118'},
    build: (c) {
      final flapC = cmix(c.accent, .78, c.ink);
      final art = Part(
        'ev-env',
        child: SizedBox(
          width: 170,
          height: 192,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
              10,
              30,
              Part(
                'ev-flap',
                origin: Alignment.bottomCenter,
                child: SvgPaint(
                  shapes: [SvgShape.path('M0 62 75 4 150 62z', fill: flapC, stroke: flapC, width: 6)],
                  viewBox: const Rect.fromLTWH(0, 0, 150, 62),
                  width: 150,
                  height: 62,
                ),
              ),
            ),
            _at(
              31,
              8,
              Part(
                'ev-card',
                child: SizedBox(
                  width: 108,
                  height: 80,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: _white, borderRadius: BorderRadius.circular(12), boxShadow: [cssShadow(0, 4, 14, const Color.fromRGBO(42, 33, 24, .12))]),
                    child: Center(child: c.mark(size: 44, color: c.ink)),
                  ),
                ),
              ),
            ),
            _at(
              10,
              92,
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 150,
                  height: 100,
                  child: ColoredBox(
                    color: c.accent,
                    child: Stack(children: [
                      SvgPaint(
                        shapes: [SvgShape.path('M0 100 62 52M150 100 88 52', stroke: cmix(_white, .22, transparent), width: 3)],
                        viewBox: const Rect.fromLTWH(0, 0, 150, 100),
                        width: 150,
                        height: 100,
                      ),
                      Part(
                        'ev-fold',
                        child: SvgPaint(
                          shapes: [SvgShape.path('M4 4 75 56 146 4', stroke: cmix(_white, .4, transparent), width: 3)],
                          viewBox: const Rect.fromLTWH(0, 0, 150, 100),
                          width: 150,
                          height: 100,
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ev', size: 48, gap: 26);
    },
    intro: (c) => [
      _fadeUp('ev-env', 0, 320, 12),
      // The closed flap's edge on the front fades as the flap swings up behind.
      Tk('ev-fold', const [Kf(o: 1), Kf(o: 0)], dur: 220, ease: Ease.out, delay: 210),
      Tk('ev-flap', const [Kf(t: Tf(persp: 500, rotX: 180)), Kf(t: Tf(persp: 500, rotX: 0))], dur: 400, ease: Ease.inOut, delay: 170),
      Tk('ev-card', const [Kf(t: Tf(y: 86)), Kf(t: Tf())], dur: 420, ease: Ease.out, delay: 390),
      ..._nameIn('ev', 460),
    ],
  ),

  // 7 — Team Dots --------------------------------------------------------------
  SplashDef(
    id: 'job-team-dots',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Team Dots',
    line: 'A thin ring draws round the centre while three dots take their places on it one by one; the logo settles in the middle of the circle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crewfold', 'tagline': 'Everyone on the same page', 'mark': 'knot', 'bg': '#13262a', 'ink': '#ecf7f6', 'accent': '#5fd1c1', 'homeBg': '#f3faf9', 'homeInk': '#13262a'},
    build: (c) {
      // A 124 px circle (r 54); three 16 px dots on it at 12, 4 and 8 o'clock.
      final art = SizedBox(
        width: 124,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            child: Part.builder('td-ring',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 124, 124),
                      width: 124,
                      height: 124,
                      draw: v.draw,
                      shapes: [SvgShape.circle(62, 62, 54, stroke: c.accent.withValues(alpha: c.accent.a * .4), width: 2.5, start: -90)],
                    )),
          ),
          _at(30, 30, Part('td-mark', child: c.mark(size: 64, color: c.accent))),
          for (var i = 0; i < 3; i++)
            _at(
                54,
                54,
                Part('td-dot$i',
                    child: SizedBox(width: 16, height: 16, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))))),
        ]),
      );
      return _col(c, art, pre: 'td', size: 48, gap: 26);
    },
    intro: (c) {
      const spots = [(0.0, -54.0), (46.8, 27.0), (-46.8, 27.0)];
      const delays = [40, 240, 380];
      return [
        Moves.draw('td-ring', 40, 560, Ease.inOut),
        // Each dot lands on its spot as the ring reaches it, and stays.
        for (var i = 0; i < 3; i++)
          Tk('td-dot$i', [
            Kf(o: 0, t: Tf(x: spots[i].$1, y: spots[i].$2, s: .3)),
            Kf(o: 1, t: Tf(x: spots[i].$1, y: spots[i].$2, s: 1)),
          ], dur: 260, ease: Ease.out, delay: delays[i]),
        _settleIn('td-mark', 440, 400, .9),
        ..._nameIn('td', 520),
      ];
    },
  ),

  // 8 — Rota Grid --------------------------------------------------------------
  SplashDef(
    id: 'job-rota-grid',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Rota Grid',
    line: 'An empty rota fades in and a few cells fill with colour, one shift after another; then the logo settles above it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rotawise', 'tagline': 'Shifts that fit the team', 'mark': 'monogram', 'bg': '#fbf8f1', 'ink': '#22201b', 'accent': '#d9951a', 'homeBg': '#fffdf8', 'homeInk': '#22201b'},
    build: (c) {
      final cells = <Widget>[];
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 5; k++) {
          final x = k * 34.0, y = r * 28.0, on = _rgFills.indexOf('$r,$k');
          cells.add(_at(x, y, _box(28, 22, cmix(c.ink, .08, c.bg), BorderRadius.circular(6))));
          if (on >= 0) cells.add(_at(x, y, Part('rg-fill$on', child: _box(28, 22, c.accent, BorderRadius.circular(6)))));
        }
      }
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('rg-mark', child: c.mark(size: 56, color: c.ink)),
        const SizedBox(height: 22),
        Part('rg-grid', child: SizedBox(width: 164, height: 78, child: Stack(clipBehavior: Clip.none, children: cells))),
      ]);
      return _col(c, art, pre: 'rg', size: 48, gap: 28);
    },
    intro: (c) => [
      _fadeIn('rg-grid', 0, 300),
      for (var n = 0; n < _rgFills.length; n++) Moves.scaleIn('rg-fill$n', 100 + n * 45, from: .86, dur: 260, ease: Ease.out),
      _settleIn('rg-mark', 400, 340),
      ..._nameIn('rg', 460),
    ],
  ),

  // 9 — Badge Clip -------------------------------------------------------------
  SplashDef(
    id: 'job-badge-clip',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Badge Clip',
    line: 'A plain staff badge with the logo slides down on its clip and sways to rest.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Staffclip', 'tagline': 'Your workplace, in your pocket', 'mark': 'case', 'bg': '#eaf0f7', 'ink': '#152238', 'accent': '#2f6fdb', 'homeBg': '#f6f9fc', 'homeInk': '#152238'},
    build: (c) {
      final line = cmix(c.ink, .14, _white);
      final art = Part(
        'bc-drop',
        child: SizedBox(
          width: 130,
          height: 190,
          child: Part(
            'bc-sway',
            // `transform-origin: 65px 8px` in the 130 × 190 box.
            origin: const Alignment(0, 8 / 190 * 2 - 1),
            child: Stack(clipBehavior: Clip.none, children: [
              _at(
                0,
                0,
                Part(
                  'bc-clip',
                  child: SvgPaint(
                    shapes: [
                      SvgShape.circle(65, 10, 8, stroke: cmix(c.ink, .55, transparent), width: 3.5),
                      SvgShape.rect(52, 18, 26, 20, rx: 5, fill: cmix(c.ink, .72, transparent)),
                    ],
                    viewBox: const Rect.fromLTWH(0, 0, 130, 44),
                    width: 130,
                    height: 44,
                  ),
                ),
              ),
              _at(
                10,
                34,
                DecoratedBox(
                  decoration: BoxDecoration(
                      color: _white, borderRadius: BorderRadius.circular(16), boxShadow: [cssShadow(0, 10, 28, const Color.fromRGBO(21, 34, 56, .14))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 110,
                      height: 152,
                      child: Stack(clipBehavior: Clip.none, children: [
                        _at(0, 0, ColoredBox(color: c.accent), w: 110, h: 12),
                        _at(42, 22, _box(26, 6, line, BorderRadius.circular(3))),
                        _at(27, 42, c.mark(size: 56, color: c.accent)),
                        _at(20, 112, _box(70, 8, line, BorderRadius.circular(4))),
                        _at(30, 128, _box(50, 8, cmix(c.ink, .09, _white), BorderRadius.circular(4))),
                      ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'bc', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('bc-drop', const [Kf(o: 0, t: Tf(y: -40)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out),
      Tk('bc-sway', const [Kf(t: Tf(rot: 4)), Kf(t: Tf(rot: 0))], spring: Spring.soft, delay: 200),
      Tk('bc-clip', const [Kf(t: Tf(y: -4)), Kf(t: Tf())], dur: 280, ease: Ease.out, delay: 320),
      ..._nameIn('bc', 460),
    ],
  ),

  // 10 — Ring Close ------------------------------------------------------------
  SplashDef(
    id: 'job-ring-close',
    cat: 'jobs',
    sub: 'hrapp',
    name: 'Ring Close',
    line: 'A thin ring draws once around the logo and closes, a quiet circle of the team — decorative, no percentage.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Teamhalo', 'tagline': 'People, pay and time off', 'mark': 'heart', 'bg': '#0f2a22', 'ink': '#eaf6ef', 'accent': '#7ad6a2', 'homeBg': '#f4faf6', 'homeInk': '#0f2a22'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 172, 172);
      final art = SizedBox(
        width: 172,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'rc-track',
              child: SvgPaint(shapes: [SvgShape.circle(86, 86, 80, stroke: cmix(c.ink, .12, transparent), width: 5)], viewBox: vb, width: 172, height: 172),
            ),
          ),
          Positioned.fill(
            child: Part.builder(
              'rc-arc',
              builder: (_, v) => SvgPaint(
                shapes: [SvgShape.circle(86, 86, 80, stroke: c.accent, width: 5, start: -90)],
                viewBox: vb,
                width: 172,
                height: 172,
                draw: v.draw,
              ),
            ),
          ),
          _at(50, 50, Part('rc-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rc', size: 48, gap: 26);
    },
    intro: (c) => [
      _fadeIn('rc-track', 0, 300),
      Moves.draw('rc-arc', 40, 640),
      _settleIn('rc-mark', 380, 340),
      ..._nameIn('rc', 460),
    ],
  ),
];

/// Rota Grid's filled cells (`row,column`), in the order they fill.
const List<String> _rgFills = ['0,0', '0,1', '1,1', '1,2', '1,3', '2,3', '2,4'];
