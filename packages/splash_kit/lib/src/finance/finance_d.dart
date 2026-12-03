// Finance splashes D (variants/fin-d.js) — self-custody crypto, budgeting,
// insurance. Never a balance on screen; insurance stays calm (slow
// ease-outs, no bounce). Everything is drawn (no photos).
import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the fin-d.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// `col(c, p, obj, {size, font, gap})`: an object, then the name and the
/// tagline, centred (`.sp-col` with gap 0; the object's margin-bottom is
/// [gap], the tagline's margin-top 12).
Widget _col(SplashCtx c, String p, Widget obj, {double size = 46, String font = '', double gap = 26}) {
  final style = switch (font) {
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      obj,
      SizedBox(height: gap),
      Part('$p-word', child: Line(c.a.brand, style)),
      const SizedBox(height: 12),
      Part('$p-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, p, at)`: the name blurs in, the tagline follows 80 ms later.
List<Tk> _nameIn(String p, [num at = 600]) => [Moves.blurIn('$p-word', at, 340, 10), Moves.fadeUp('$p-tag', at + 80, 280, 6)];

/// One drawn SVG element filling its box (`pathLength="1"` + `draw()`).
Widget _drawn(String part, SvgShape s, Rect vb) => Positioned.fill(
      child: Part.builder(part, builder: (_, v) => SvgPaint(shapes: [s], viewBox: vb, draw: v.draw)),
    );

Widget _svg(Rect vb, List<SvgShape> shapes) => SvgPaint(shapes: shapes, viewBox: vb, width: vb.width, height: vb.height);

const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

/// Canopy dome: centre (100, 98), rx 88, ry 80 → surface y at x, less 12
/// (`c.drops` in fin-d.js, computed once: 29.23, 10.79, 6, 10.79, 29.23).
const _dropX = [38.0, 70.0, 100.0, 130.0, 162.0];
const _dropY = [29.227290923650926, 10.792298618376606, 6.0, 10.792298618376606, 29.227290923650926];

final List<SplashDef> financeD = [
  // ===================== CRYPTO ===============================================

  // 1 — Key turn: a key glyph turns a quarter turn inside its lock ring; the
  // ring opens outward and the name rises beneath.
  SplashDef(
    id: 'fin-key-turn',
    cat: 'finance',
    sub: 'crypto',
    name: 'Key turn',
    line: 'A key glyph turns a quarter turn inside its lock ring; the ring opens outward and the name rises beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Keystead', 'tagline': 'Your keys, your coins', 'mark': 'monogram', 'bg': '#0c1022', 'ink': '#ffffff', 'accent': '#7cf0c5', 'muted': '#aab3d4', 'categories': ['Buy', 'Send', 'Receive', 'Vault'], 'homeBg': '#f6f7fb', 'homeInk': '#0c1022'},
    build: (c) {
      final ring = cmix(c.ink, .34, c.bg);
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      Widget half(String cls, String d) => Positioned.fill(
            child: Part(cls, child: Stack(clipBehavior: Clip.none, children: [_drawn('$cls-p', SvgShape.path(d, stroke: ring, width: 5), vb)])),
          );
      return _col(
        c,
        'kt',
        SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            half('kt-l', 'M74 12.7A72 72 0 0 0 74 155.3'),
            half('kt-r', 'M94 12.7A72 72 0 0 1 94 155.3'),
            Positioned.fill(
              child: Part('kt-key',
                  child: Part('kt-rot',
                      child: SvgPaint(viewBox: vb, shapes: [
                        SvgShape.circle(58, 84, 19, stroke: c.accent, width: 9),
                        SvgShape.path('M77 84H126M106 84v15M122 84v11', stroke: c.ink, width: 9),
                      ]))),
            ),
          ]),
        ),
        font: 'grotesk',
        size: 48,
      );
    },
    intro: (c) => [
      Moves.draw('kt-l-p', 0, 440, Ease.out),
      Moves.draw('kt-r-p', 0, 440, Ease.out),
      Tk('kt-key', const [Kf(o: 0, t: Tf(x: -14)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 60),
      // The quarter turn, then the lock ring parts outward.
      Tk('kt-rot', const [Kf(t: Tf()), Kf(t: Tf(rot: 90))], dur: 420, ease: Ease.inOut, delay: 280),
      Tk('kt-l', const [Kf(t: Tf()), Kf(t: Tf(x: -18))], dur: 340, ease: Ease.out, delay: 660),
      Tk('kt-r', const [Kf(t: Tf()), Kf(t: Tf(x: 18))], dur: 340, ease: Ease.out, delay: 660),
      ..._nameIn('kt', 620),
    ],
  ),

  // ===================== BUDGET ===============================================

  // 2 — Piggy drop: a coin arcs over and drops edge-first into the piggy
  // bank, which gives one small jiggle.
  SplashDef(
    id: 'fin-piggy-drop',
    cat: 'finance',
    sub: 'budget',
    name: 'Piggy drop',
    line: 'A coin arcs over and drops edge-first into the piggy bank, which gives one small jiggle.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nestegg', 'tagline': 'Little by little, it adds up', 'mark': 'monogram', 'bg': '#ffe9ec', 'ink': '#3d1622', 'accent': '#ee7894', 'muted': '#7d4a57', 'categories': ['Save', 'Goals', 'Bills', 'Spend'], 'homeBg': '#fffafb', 'homeInk': '#3d1622'},
    build: (c) {
      final deep = cmix(c.accent, .7, const Color(0xFF5A1426));
      return _col(
        c,
        'pd',
        SizedBox(
          width: 200,
          height: 156,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('pd-pig',
                  child: Part('pd-jig',
                      // transform-origin: 50% 92%
                      origin: const Alignment(0, .84),
                      child: _svg(const Rect.fromLTWH(0, 0, 200, 156), [
                        SvgShape.path('M30 80c-14-2-16 14-4 12', stroke: deep, width: 5),
                        SvgShape.rect(56, 118, 18, 30, rx: 7, fill: deep),
                        SvgShape.rect(118, 118, 18, 30, rx: 7, fill: deep),
                        SvgShape.ellipse(97, 88, 68, 52, fill: c.accent),
                        SvgShape.path('M64 46 72 20 92 40Z', fill: deep),
                        SvgShape.ellipse(166, 92, 15, 13, fill: deep),
                        SvgShape.circle(162, 92, 2.6, fill: c.bg),
                        SvgShape.circle(171, 92, 2.6, fill: c.bg),
                        SvgShape.circle(138, 72, 4.5, fill: c.ink),
                        SvgShape.rect(80, 36, 36, 7, rx: 3.5, fill: c.ink),
                        const SvgShape.path('M62 82a36 30 0 0 1 22-24', stroke: _white, width: 6, opacity: .35),
                      ]))),
            ),
            // The coin's window: left/right −60, top −150, height 189, overflow hidden.
            Positioned(
              left: -60,
              top: -150,
              width: 320,
              height: 189,
              child: ClipRect(
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 140,
                    top: 147,
                    width: 36,
                    height: 36,
                    child: Part('pd-cx',
                        child: Part('pd-cy',
                            child: Part('pd-cs',
                                child: _svg(const Rect.fromLTWH(0, 0, 36, 36), const [
                                  SvgShape.circle(18, 18, 17, fill: Color(0xFFF2B632)),
                                  SvgShape.circle(18, 18, 11.5, stroke: Color(0xFFC98A12), width: 2.5),
                                ])))),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        font: 'sans',
        size: 46,
      );
    },
    intro: (c) {
      const d = 150;
      return [
        Moves.fadeUp('pd-pig', 0, 340, 14),
        // Coin: a sideways glide plus a separate rise-and-fall makes the arc.
        Tk('pd-cx', [
          const Kf(o: 0, t: Tf(x: -120), off: 0, ease: Ease.linear),
          Kf(o: 1, t: const Tf(x: -104), off: .12, ease: Ease.cb(.3, .5, .5, 1)),
          const Kf(o: 1, t: Tf(), off: .8),
          const Kf(o: 1, t: Tf(), off: 1),
        ], dur: 500, ease: Ease.linear, delay: d),
        Tk('pd-cy', [
          Kf(t: const Tf(y: 20), off: 0, ease: Ease.cb(.2, .6, .4, 1)),
          Kf(t: const Tf(y: -58), off: .42, ease: Ease.cb(.5, 0, .8, .4)),
          const Kf(t: Tf(y: 46), off: 1),
        ], dur: 500, ease: Ease.linear, delay: d),
        Tk('pd-cs', const [Kf(t: Tf(sx: 1), off: 0), Kf(t: Tf(sx: 1), off: .6, ease: Ease.inOut), Kf(t: Tf(sx: .32), off: 1)], dur: 500, ease: Ease.linear, delay: d),
        // One small jiggle as it lands.
        Tk('pd-jig', const [
          Kf(t: Tf(), off: 0, ease: Ease.out),
          Kf(t: Tf(rot: -3.5), off: .25, ease: Ease.inOut),
          Kf(t: Tf(rot: 2.2), off: .55, ease: Ease.inOut),
          Kf(t: Tf(rot: -.8), off: .8, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: 320, ease: Ease.linear, delay: 620),
        ..._nameIn('pd', 580),
      ];
    },
  ),

  // 3 — Jar fill: a jar outline draws, fills to about 70 % with liquid, and
  // the level wobbles once before the name rises.
  SplashDef(
    id: 'fin-jar-fill',
    cat: 'finance',
    sub: 'budget',
    name: 'Jar fill',
    line: 'A jar outline draws, fills to about 70 % with liquid, and the level wobbles once before the name rises.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Jarwise', 'tagline': 'A jar for every goal', 'mark': 'monogram', 'bg': '#edf5ea', 'ink': '#163222', 'accent': '#36a174', 'muted': '#4f6b5a', 'categories': ['Jars', 'Goals', 'Bills', 'Insights'], 'homeBg': '#f8fbf6', 'homeInk': '#163222'},
    build: (c) {
      const w = 128.0, h = 150.0;
      const vb = Rect.fromLTWH(0, 0, w + 8, h + 30);
      return _col(
        c,
        'jf',
        SizedBox(
          width: w + 8,
          height: h + 30,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: (w + 8) / 2 - 46,
              top: 0,
              width: 92,
              height: 18,
              child: Part('jf-lid', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(7)))),
            ),
            Positioned(
              left: 4,
              top: 26,
              width: w,
              height: h,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -30,
                    top: 0,
                    width: w + 60,
                    height: h * 2,
                    // transform-origin: 50% (H × .3)px
                    child: Part('jf-wob',
                        origin: const Alignment(0, h * .3 / (h * 2) * 2 - 1),
                        child: Part('jf-liq',
                            child: Stack(clipBehavior: Clip.none, children: [
                              Positioned(
                                left: 0,
                                top: -13,
                                width: w + 60,
                                height: 14,
                                child: SvgPaint(
                                  viewBox: const Rect.fromLTWH(0, 0, 188, 14),
                                  shapes: [SvgShape.path('M0 14V8C16 2 31 2 47 8S78 14 94 8 125 2 141 8 172 14 188 8V14Z', fill: c.accent)],
                                ),
                              ),
                              Positioned.fill(child: ColoredBox(color: c.accent)),
                            ]))),
                  ),
                ]),
              ),
            ),
            _drawn('jf-jar', SvgShape.rect(4, 26, w, h, rx: 32, stroke: c.ink, width: 5), vb),
            const Positioned.fill(
              child: Part('jf-shine', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M24 62v46', stroke: _white, width: 7, opacity: .55)])),
            ),
          ]),
        ),
        font: 'sans',
        size: 46,
      );
    },
    intro: (c) {
      const h = 150.0;
      return [
        Moves.draw('jf-jar', 0, 460, Ease.out),
        Moves.fadeUp('jf-lid', 60, 300, -8),
        Tk('jf-liq', const [Kf(t: Tf(y: h + 16)), Kf(t: Tf(y: h * .3))], dur: 480, ease: Ease.out, delay: 160),
        // The level tips once and settles flat.
        Tk('jf-wob', const [
          Kf(t: Tf(), off: 0, ease: Ease.out),
          Kf(t: Tf(rot: -5), off: .3, ease: Ease.inOut),
          Kf(t: Tf(rot: 2.5), off: .65, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: 380, ease: Ease.linear, delay: 540),
        Moves.fadeIn('jf-shine', 420, 300),
        ..._nameIn('jf', 580),
      ];
    },
  ),

  // 4 — Envelope sort: three envelopes slide down into three labelled
  // pockets, one after another.
  SplashDef(
    id: 'fin-envelope-sort',
    cat: 'finance',
    sub: 'budget',
    name: 'Envelope sort',
    line: 'Three envelopes slide down into three labelled pockets, one after another.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {'brand': 'Envelo', 'tagline': 'Every paycheck, sorted', 'mark': 'monogram', 'bg': '#f5eee4', 'ink': '#2a2018', 'accent': '#c9612f', 'muted': '#6e5d4f', 'categories': ['Rent', 'Groceries', 'Fun', 'Savings'], 'homeBg': '#fffbf6', 'homeInk': '#2a2018'},
    build: (c) {
      final cats = c.a.categories.take(3).toList();
      const mix = [100.0, 72.0, 46.0];
      final line = cmix(c.ink, .3, transparent);
      final paper = cmix(_white, .8, c.bg);
      Widget pocket(int i) => SizedBox(
            width: 92,
            height: 124,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                right: 0,
                top: 34,
                height: 62,
                child: Part('es-back$i',
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      color: cmix(c.accent, mix[i] * .45 / 100, c.bg),
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomRight: Radius.circular(14), bottomLeft: Radius.circular(14)),
                    ))),
              ),
              Positioned(
                left: -6,
                top: -120,
                width: 104,
                height: 190,
                child: ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 16,
                      top: 130,
                      width: 72,
                      height: 52,
                      child: Part('es-env$i',
                          child: _svg(const Rect.fromLTWH(0, 0, 72, 52), [
                            SvgShape.rect(1.5, 1.5, 69, 49, rx: 6, fill: paper, stroke: line, width: 2),
                            SvgShape.path('M4 6l32 22L68 6', stroke: line, width: 2, cap: StrokeCap.butt),
                          ])),
                    ),
                  ]),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 56,
                height: 42,
                child: Part('es-front$i',
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      color: cmix(c.accent, mix[i] / 100, c.bg),
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6), bottomRight: Radius.circular(14), bottomLeft: Radius.circular(14)),
                    ))),
              ),
              Positioned(
                left: -8,
                right: -8,
                top: 106,
                child: Center(child: Part('es-label$i', child: Line(cats[i], SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1)))),
              ),
            ]),
          );
      return _col(
        c,
        'es',
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < cats.length; i++) ...[if (i > 0) const SizedBox(width: 14), pocket(i)],
        ]),
        size: 46,
        gap: 30,
      );
    },
    intro: (c) {
      final n = c.a.categories.take(3).length;
      return [
        for (var i = 0; i < n; i++) Moves.fadeUp('es-back$i', i * 40, 300, 8),
        for (var i = 0; i < n; i++) Moves.fadeUp('es-front$i', i * 40, 300, 8),
        for (var i = 0; i < n; i++) Moves.fadeIn('es-label$i', 120 + i * 40, 280),
        for (var i = 0; i < n; i++)
          Tk('es-env$i', [
            const Kf(o: 0, t: Tf(y: -96), off: 0, ease: Ease.linear),
            Kf(o: 1, t: const Tf(y: -80), off: .15, ease: Ease.cb(.3, .6, .35, 1)),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 420, ease: Ease.linear, delay: 200 + i * 120),
        ..._nameIn('es', 600),
      ];
    },
  ),

  // 5 — Round-up seed: three spare coins drop into a small stack and a sprout
  // grows up out of it.
  SplashDef(
    id: 'fin-roundup-seed',
    cat: 'finance',
    sub: 'budget',
    name: 'Round-up seed',
    line: 'Three spare coins drop into a small stack and a sprout grows up out of it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Spareroot', 'tagline': 'Spare change that grows', 'mark': 'leaf', 'bg': '#0f3a2d', 'ink': '#f2f8ee', 'accent': '#f3c450', 'muted': '#b6ccbe', 'categories': ['Round-ups', 'Grow', 'Goals', 'Activity'], 'homeBg': '#f5faf4', 'homeInk': '#0f3a2d'},
    build: (c) {
      const leaf = Color(0xFF8FDC7A);
      const vb = Rect.fromLTWH(0, 0, 160, 176);
      final rim = cmix(c.accent, .7, const Color(0xFF6B4A00));
      Widget coin(double y, double dx, int i) => Positioned(
            left: 48 + dx,
            top: y,
            width: 64,
            height: 22,
            child: Part('rs-c$i',
                child: _svg(const Rect.fromLTWH(0, 0, 64, 22), [
                  SvgShape.path('M2 8v6c0 4 13 7 30 7s30-3 30-7V8Z', fill: rim),
                  SvgShape.ellipse(32, 8, 30, 7, fill: c.accent),
                  SvgShape.ellipse(32, 8, 19, 4, stroke: rim, width: 2),
                ])),
          );
      // transform-box: fill-box — the leaves' tight boxes (cubic extrema):
      // leaf 1 x 46…79, y 55.75…82.25 (origin 100% 100% = 79, 82.25);
      // leaf 2 x 81…118, y 42…72.22 (origin 0% 100% = 81, 72.22).
      return _col(
        c,
        'rs',
        SizedBox(
          width: 160,
          height: 176,
          child: Stack(clipBehavior: Clip.none, children: [
            _drawn('rs-stem', const SvgShape.path('M80 132C80 112 78 96 80 70', stroke: leaf, width: 5), vb),
            const Positioned.fill(
              child: Part('rs-lf1',
                  origin: Alignment(79 / 160 * 2 - 1, 82.2523644045 / 176 * 2 - 1),
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M79 82C64 84 50 74 46 56 63 54 77 64 79 82Z', fill: leaf)])),
            ),
            const Positioned.fill(
              child: Part('rs-lf2',
                  origin: Alignment(81 / 160 * 2 - 1, 72.21652396875 / 176 * 2 - 1),
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M81 72C84 54 98 42 118 42 116 62 100 74 81 72Z', fill: leaf)])),
            ),
            coin(150, 0, 0),
            coin(139, -4, 1),
            coin(128, 3, 2),
          ]),
        ),
        font: 'sans',
        size: 46,
        gap: 22,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++)
        Tk('rs-c$i', [
          const Kf(o: 0, t: Tf(y: -130), off: 0, ease: Ease.linear),
          Kf(o: 1, t: const Tf(y: -110), off: .12, ease: Ease.cb(.45, 0, .85, .45)),
          const Kf(o: 1, t: Tf(), off: .8, ease: Ease.out),
          const Kf(o: 1, t: Tf(y: -3), off: .9, ease: Ease.inOut),
          const Kf(o: 1, t: Tf(), off: 1),
        ], dur: 380, ease: Ease.linear, delay: i * 100),
      Moves.draw('rs-stem', 480, 260, Ease.out),
      Tk('rs-lf1', const [Kf(o: 0, t: Tf(s: .6, rot: 18)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 600),
      Tk('rs-lf2', const [Kf(o: 0, t: Tf(s: .6, rot: -18)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 650),
      ..._nameIn('rs', 600),
    ],
  ),

  // 6 — Goal ring: a progress ring sweeps round to about 80 % and the logo
  // settles inside it.
  SplashDef(
    id: 'fin-goal-ring',
    cat: 'finance',
    sub: 'budget',
    name: 'Goal ring',
    line: 'A progress ring sweeps round to about 80 % and the logo settles inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Milestone', 'tagline': 'Goals, kept in view', 'mark': 'star', 'bg': '#17142f', 'ink': '#ffffff', 'accent': '#ffb547', 'muted': '#bab5d9', 'categories': ['Goals', 'Plan', 'Bills', 'Insights'], 'homeBg': '#f7f6fc', 'homeInk': '#17142f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      return _col(
        c,
        'gr',
        SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('gr-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(84, 84, 72, stroke: cmix(c.ink, .14, transparent), width: 12)])),
            ),
            // The circle turned −90° about its centre: it starts at 12 o'clock
            // and runs clockwise.
            _drawn('gr-arc', SvgShape.path('M84 12A72 72 0 1 1 84 156A72 72 0 1 1 84 12', stroke: c.accent, width: 12), vb),
            Positioned.fill(child: Part('gr-logo', child: Center(child: c.mark(size: 60, color: c.ink)))),
          ]),
        ),
        size: 46,
      );
    },
    intro: (c) => [
      Moves.fadeIn('gr-track', 0, 300),
      // dash offset 1 → .2 (engine.js: 1.02 → .2), i.e. draw −.02 → .8.
      Tk('gr-arc', const [Kf(draw: -.02), Kf(draw: .8)], dur: 680, ease: Ease.inOut, delay: 90),
      Tk('gr-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 520),
      ..._nameIn('gr', 600),
    ],
  ),

  // 7 — Calendar flip: month pages of a desk calendar flip forward one by
  // one and land on a page with the logo.
  SplashDef(
    id: 'fin-calendar-flip',
    cat: 'finance',
    sub: 'budget',
    name: 'Calendar flip',
    line: 'Month pages of a desk calendar flip forward one by one and land on a page with the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Billday', 'tagline': 'Never miss a due date', 'mark': 'monogram', 'bg': '#e8edf8', 'ink': '#14203d', 'accent': '#4361e8', 'muted': '#4e5a78', 'categories': ['Bills', 'Calendar', 'Budget', 'Reports'], 'homeBg': '#f7f9fd', 'homeInk': '#14203d'},
    build: (c) {
      final now = DateTime.now();
      String mo(int k) => _months[DateTime(now.year, now.month - 3 + k, 1).month - 1];
      Widget page(Widget inner, String? part) {
        Widget box = DecoratedBox(
          decoration: BoxDecoration(
            color: _white,
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18)),
            boxShadow: [cssShadow(0, 1, 0, cmix(c.ink, .08, transparent))],
          ),
          child: Center(child: inner),
        );
        if (part != null) box = Part(part, origin: Alignment.topCenter, child: box);
        return Positioned(left: 0, right: 0, top: 34, bottom: 0, child: box);
      }

      Widget month(int k) => Line(mo(k), SplashFonts.grotesk(size: 40, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.02));
      Widget dot({double? left, double? right}) => Positioned(
            left: left,
            right: right,
            top: 13,
            width: 9,
            height: 9,
            child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle)),
          );
      return _col(
        c,
        'cf',
        Part('cf-card',
            child: Container(
              width: 156,
              height: 164,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: [cssShadow(0, 14, 30, cmix(c.ink, .16, transparent))]),
              child: Stack(clipBehavior: Clip.none, children: [
                page(c.mark(size: 66, color: c.accent), null),
                for (final k in const [2, 1, 0]) page(month(k), 'cf-p$k'),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 34,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18))),
                    child: Stack(children: [dot(left: 44), dot(right: 44)]),
                  ),
                ),
              ]),
            )),
        font: 'sans',
        size: 46,
      );
    },
    intro: (c) => [
      Moves.fadeUp('cf-card', 0, 300, 14),
      for (var k = 0; k < 3; k++)
        Tk('cf-p$k', [
          Kf(t: const Tf(persp: 520), o: 1, off: 0, ease: Ease.cb(.5, 0, .6, 1)),
          const Kf(t: Tf(persp: 520, rotX: -70), o: 1, off: .75, ease: Ease.linear),
          const Kf(t: Tf(persp: 520, rotX: -88), o: 0, off: 1),
        ], dur: 260, ease: Ease.linear, delay: 240 + k * 130),
      ..._nameIn('cf', 620),
    ],
  ),

  // ===================== INSURANCE ============================================

  // 8 — Umbrella open: an umbrella opens calmly; a few light rain dots touch
  // the canopy and slide off its sides.
  SplashDef(
    id: 'fin-umbrella-open',
    cat: 'finance',
    sub: 'insurance',
    name: 'Umbrella open',
    line: 'An umbrella opens calmly; a few light rain dots touch the canopy and slide off its sides.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Canopy', 'tagline': 'Cover for the rainy days', 'mark': 'shield', 'bg': '#e6eff5', 'ink': '#11304a', 'accent': '#2a74b2', 'muted': '#4b6278', 'categories': ['Home', 'Car', 'Travel', 'Claims'], 'homeBg': '#f6f9fb', 'homeInk': '#11304a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 184);
      final drop = cmix(c.accent, .55, c.bg);
      return _col(
        c,
        'uo',
        SizedBox(
          width: 200,
          height: 184,
          child: Stack(clipBehavior: Clip.none, children: [
            _drawn('uo-shaft', SvgShape.path('M100 96V160a13 13 0 0 1-26 0', stroke: c.ink, width: 6), vb),
            Positioned.fill(
              child: Part('uo-can',
                  // transform-origin: 50% 10%
                  origin: const Alignment(0, -.8),
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M100 18V8', stroke: c.ink, width: 5),
                    SvgShape.path('M12 98A88 80 0 0 1 188 98Q166 84 144 98Q122 84 100 98Q78 84 56 98Q34 84 12 98Z', fill: c.accent),
                    const SvgShape.path('M100 18Q78 50 78 92M100 18Q122 50 122 92', stroke: _white, width: 3, opacity: .28, cap: StrokeCap.butt),
                  ])),
            ),
            for (var i = 0; i < 5; i++)
              Positioned(
                left: _dropX[i] - 2.5,
                top: _dropY[i] - 6,
                width: 5,
                height: 12,
                child: Part('uo-drop$i', child: DecoratedBox(decoration: BoxDecoration(color: drop, borderRadius: BorderRadius.circular(3)))),
              ),
          ]),
        ),
        size: 48,
      );
    },
    intro: (c) => [
      Moves.draw('uo-shaft', 0, 360, Ease.out),
      // A calm opening: the canopy unfolds sideways from its tip, no bounce.
      Tk('uo-can', [
        Kf(o: 0, t: const Tf(sx: .8, sy: .92), clip: ClipInset.pct(0, .34, 0, .34)),
        Kf(o: 1, t: const Tf(), clip: ClipInset.pct(-.1, -.1, -.1, -.1)),
      ], dur: 560, ease: Ease.out, delay: 110),
      for (var i = 0; i < 5; i++) _dropTrack(i),
      ..._nameIn('uo', 620),
    ],
  ),

  // 9 — House hug: a broad roof line draws over a small house like two arms,
  // and a heart appears in its window.
  SplashDef(
    id: 'fin-house-hug',
    cat: 'finance',
    sub: 'insurance',
    name: 'House hug',
    line: 'A broad roof line draws over a small house like two arms, and a heart appears in its window.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hearthly', 'tagline': 'Home cover that has your back', 'mark': 'shield', 'bg': '#fdf1e8', 'ink': '#3a1d12', 'accent': '#c4532e', 'muted': '#75523f', 'categories': ['Home', 'Contents', 'Claims', 'Help'], 'homeBg': '#fffaf6', 'homeInk': '#3a1d12'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 160);
      return _col(
        c,
        'hh',
        SizedBox(
          width: 200,
          height: 160,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('hh-house',
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.rect(58, 74, 84, 80, rx: 8, fill: cmix(_white, .7, c.bg), stroke: cmix(c.ink, .22, transparent), width: 2),
                    SvgShape.rect(88, 116, 24, 38, rx: 5, fill: cmix(c.accent, .3, c.bg)),
                  ])),
            ),
            // transform-box: fill-box — the heart's box is x 83.86…116.14,
            // y 78.36…106 (its arcs grow to r 8.14 to span the chord): centre
            // (100, 92.18).
            Positioned.fill(
              child: Part('hh-heart',
                  origin: const Alignment(0, 92.18029485104873 / 160 * 2 - 1),
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M100 106C90 99 84 94 84 88A7.5 7.5 0 0 1 100 85A7.5 7.5 0 0 1 116 88C116 94 110 99 100 106Z', fill: c.accent),
                  ])),
            ),
            _drawn('hh-rl', SvgShape.path('M100 26L28 88Q22 94 26 100', stroke: c.accent, width: 11), vb),
            _drawn('hh-rr', SvgShape.path('M100 26L172 88Q178 94 174 100', stroke: c.accent, width: 11), vb),
          ]),
        ),
        size: 46,
      );
    },
    intro: (c) => [
      Moves.fadeUp('hh-house', 0, 340, 10),
      Moves.draw('hh-rl', 160, 480, Ease.inOut),
      Moves.draw('hh-rr', 160, 480, Ease.inOut),
      Tk('hh-heart', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 560),
      ..._nameIn('hh', 600),
    ],
  ),

  // 10 — Shield ripple: two soft rings close in on a shield and are absorbed
  // by it; a check draws inside.
  SplashDef(
    id: 'fin-shield-ripple',
    cat: 'finance',
    sub: 'insurance',
    name: 'Shield ripple',
    line: 'Two soft rings close in on a shield and are absorbed by it; a check draws inside.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stillguard', 'tagline': 'Protection that stays quiet', 'mark': 'shield', 'bg': '#0e2c2a', 'ink': '#effaf6', 'accent': '#6fd3b8', 'muted': '#a9cac2', 'categories': ['Policies', 'Claims', 'Cover', 'Help'], 'homeBg': '#f4faf8', 'homeInk': '#0e2c2a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 112, 128);
      const shield = 'M56 6L102 22V60C102 90 82 110 56 122C30 110 10 90 10 60V22Z';
      Widget ring(int i) => Positioned(
            left: 84 - 150,
            top: 84 - 150,
            width: 300,
            height: 300,
            child: Part('sr-r$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          );
      return _col(
        c,
        'sr',
        SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            ring(0),
            ring(1),
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  width: 112,
                  height: 128,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: Part('sr-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(shield, fill: c.accent)]))),
                    _drawn('sr-edge', SvgShape.path(shield, stroke: c.accent, width: 5, cap: StrokeCap.butt), vb),
                    _drawn('sr-check', SvgShape.path('M36 64l14 14 28-30', stroke: c.ink, width: 7), vb),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        size: 46,
      );
    },
    intro: (c) => [
      Moves.draw('sr-edge', 0, 460, Ease.out),
      // The shield takes in each ring: its fill brightens softly, once.
      Tk('sr-fill', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: .16, off: .45, ease: Ease.inOut),
        Kf(o: .34, off: .7, ease: Ease.out),
        Kf(o: .18, off: 1),
      ], dur: 760, ease: Ease.linear, delay: 80),
      for (var i = 0; i < 2; i++)
        Tk('sr-r$i', [
          const Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.linear),
          Kf(o: .55, t: const Tf(s: .9), off: .2, ease: Ease.cb(.4, 0, .6, 1)),
          const Kf(o: .5, t: Tf(s: .46), off: .82, ease: Ease.out),
          const Kf(o: 0, t: Tf(s: .4), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 60 + i * 150),
      Moves.draw('sr-check', 640, 300, Ease.out),
      ..._nameIn('sr', 620),
    ],
  ),
];

/// A rain drop lands on the canopy, then slides off its side.
Tk _dropTrack(int i) {
  final dx = _dropX[i] - 100;
  final side = dx == 0 ? (i.isOdd ? 1.0 : -1.0) : dx.sign;
  final off = 26 + dx.abs() * .18;
  return Tk('uo-drop$i', [
    const Kf(o: 0, t: Tf(y: -96), off: 0, ease: Ease.linear),
    Kf(o: 1, t: const Tf(y: -80), off: .12, ease: Ease.cb(.4, 0, .8, .6)),
    const Kf(o: 1, t: Tf(), off: .55, ease: Ease.out),
    Kf(o: 0, t: Tf(x: side * off, y: 8 + dx.abs() * .12, rot: side * -50), off: 1),
  ], dur: 400, ease: Ease.linear, delay: 440 + const [60, 0, 110, 30, 80][i]);
}
