// Real estate splashes D (variants/est-d.js) — property management and mortgages.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Real estate is calm and plain: property management and mortgages stay
// sober (no confetti, no hype, no loops); the only figure is the app's
// `sale`, shown as decoration, and gauges stay abstract (no numbers, no axis).

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the est-d.js helpers) -------------------------------------

/// est-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// est-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// est-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// est-d.js `blurIn` (default 360 ms, dy 8, blur 6 px).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// `stroke-opacity` [a] on [col].
Color _alpha(Color col, double a) => col.withValues(alpha: col.a * a);

final List<SplashDef> realestateD = [
  // ===================== PROPERTY MANAGEMENT ==================================

  // 1 — Key Tag ----------------------------------------------------------------
  SplashDef(
    id: 'est-key-tag',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Key Tag',
    line: 'A key tag on a small hook swings once and comes to rest; the name fades in under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hookwell', 'tagline': 'Every unit, every key', 'mark': 'key', 'bg': '#eef2ec', 'ink': '#18261e', 'accent': '#2f7a55', 'homeBg': '#f8faf7', 'homeInk': '#18261e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 176);
      final art = SizedBox(
        width: 140,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('kt-hook',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M70 4v12a8 8 0 0 1-8 8', stroke: c.ink, width: 5)])),
          ),
          // transform-origin: 70px 22px of the 140 × 176 box.
          Positioned.fill(
            child: Part('kt-swing',
                origin: const Alignment(70 / 140 * 2 - 1, 22 / 176 * 2 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.circle(70, 30, 10, stroke: c.ink, width: 4),
                      SvgShape.path('M46 52a10 10 0 0 1 10-10h28a10 10 0 0 1 10 10v104a14 14 0 0 1-14 14H60a14 14 0 0 1-14-14z', fill: c.accent),
                      SvgShape.circle(70, 56, 5, fill: c.bg),
                    ]),
                  ),
                  Positioned(left: 46, top: 84, child: c.mark(size: 48, color: c.bg)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'kt', size: 46, gap: 24);
    },
    intro: (c) => [
      _draw('kt-hook', 0, 260, Ease.out),
      _fadeIn('kt-swing', 60, 260),
      // One gentle swing that dies out — a pendulum, eased into rest.
      Tk('kt-swing', const [
        Kf(t: Tf(rot: 16), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: -7), off: .42, ease: Ease.inOut),
        Kf(t: Tf(rot: 2.5), off: .74, ease: Ease.out),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 720, ease: Ease.linear, delay: 60),
      ..._nameIn('kt', 420),
    ],
  ),

  // 2 — Tenant Tiles -----------------------------------------------------------
  SplashDef(
    id: 'est-tenant-tiles',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Tenant Tiles',
    line: 'Four rounded tiles pop in one after another, each with one word of the app; the name follows.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Leasegrid',
      'tagline': 'Rent, repairs and leases, sorted',
      'categories': ['Rent', 'Repairs', 'Tenants', 'Leases'],
      'bg': '#f3f4f8',
      'ink': '#1a1f33',
      'accent': '#4a5bd4',
      'homeBg': '#ffffff',
      'homeInk': '#1a1f33',
    },
    build: (c) {
      // `(c.a.categories || []).slice(0, 4)`, padded with '' to four.
      final cats = c.a.wordsOr(4, const ['', '', '', '']);
      Widget tile(int i) => Part(
            'tt-tile$i',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 128,
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                color: i == 0 ? c.accent : cmix(c.accent, .12, c.bg),
                alignment: Alignment.center,
                child: Text(cats[i],
                    textAlign: TextAlign.center,
                    style: SplashFonts.sans(size: 15, weight: FontWeight.w600, height: 1.15, color: i == 0 ? const Color(0xFFFFFFFF) : c.ink)),
              ),
            ),
          );
      // grid-template-columns: 128px 128px; gap: 10px.
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [tile(0), const SizedBox(width: 10), tile(1)]),
        const SizedBox(height: 10),
        Row(mainAxisSize: MainAxisSize.min, children: [tile(2), const SizedBox(width: 10), tile(3)]),
      ]);
      return _col(c, art, pre: 'tt', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Moves.scaleIn('tt-tile$i', i * 80, from: .9, spring: Spring.snappy),
      ..._nameIn('tt', 430),
    ],
  ),

  // 3 — Cycle Ring -------------------------------------------------------------
  SplashDef(
    id: 'est-cycle-ring',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Cycle Ring',
    line: 'A ring strokes round once, like a month coming full circle, and closes around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rentloop', 'tagline': 'Your rentals, month after month', 'mark': 'house', 'bg': '#14262e', 'ink': '#eef5f4', 'accent': '#5cc7b2', 'homeBg': '#f3f8f7', 'homeInk': '#14262e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('cr-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(84, 84, 76, stroke: _alpha(c.ink, .12), width: 5)]))),
          // rotate(-90 84 84): the arc starts at 12 o'clock.
          Positioned.fill(
            child: Part.builder('cr-arc',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(84, 84, 76, stroke: c.accent, width: 5, start: -90)])),
          ),
          Positioned(left: 52, top: 52, child: Part('cr-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cr', size: 46);
    },
    intro: (c) => [
      _fadeIn('cr-track', 0, 260),
      _draw('cr-arc', 40, 620, Ease.inOut),
      Moves.scaleIn('cr-mark', 300, from: .92, dur: 380, ease: Ease.out),
      ..._nameIn('cr', 440),
    ],
  ),

  // 4 — Wrench Roof ------------------------------------------------------------
  SplashDef(
    id: 'est-wrench-roof',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Wrench Roof',
    line: 'A roofline draws with a gap at its peak; a wrench turns down into the gap and the house settles as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Roofmend', 'tagline': 'Repairs reported, fixed, done', 'bg': '#f6efe6', 'ink': '#2a1e14', 'accent': '#c4622d', 'homeBg': '#fffaf4', 'homeInk': '#2a1e14'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 132);
      final art = Part(
        'wr-art',
        child: SizedBox(
          width: 160,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part.builder('wr-roof',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M14 76 62 34M146 76 98 34', stroke: c.ink, width: 7)])),
            ),
            Positioned.fill(
              child: Part.builder('wr-walls',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M34 64v58h92V64', stroke: c.ink, width: 7)])),
            ),
            Positioned(
              left: 48,
              top: 6,
              child: Part('wr-w',
                  child: SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 64, 64),
                    width: 64,
                    height: 64,
                    transform: const SvgXf.rotate(-45, 32, 32),
                    shapes: [
                      SvgShape.path('M44 8a13 13 0 0 0-12 17L10 47a5 5 0 0 0 7 7l22-22a13 13 0 0 0 17-12l-8 6-7-2-2-7z', stroke: c.accent, width: 5.5),
                    ],
                  )),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'wr', size: 46, gap: 30);
    },
    intro: (c) => [
      _draw('wr-roof', 0, 380, Ease.out),
      _draw('wr-walls', 110, 380, Ease.out),
      // The wrench turns down into the notch: one transform track, one opacity track.
      Tk('wr-w', const [Kf(t: Tf(y: -26, rot: -150)), Kf(t: Tf(y: 0, rot: 0))], dur: 520, ease: Ease.out, delay: 180),
      _fadeIn('wr-w', 180, 240),
      // Both settle together into the logo's spot.
      Tk('wr-art', const [Kf(t: Tf(s: 1.04)), Kf(t: Tf(s: 1.04), off: .45, ease: Ease.out), Kf(t: Tf(s: 1))], dur: 700, ease: Ease.linear, delay: 0),
      ..._nameIn('wr', 430),
    ],
  ),

  // 5 — Panel Wipe -------------------------------------------------------------
  SplashDef(
    id: 'est-panel-wipe',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Panel Wipe',
    line: 'Three dashboard panels slide open from the left, one after another; the app’s figure sits in the first.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Unitdeck', 'tagline': 'All your units on one screen', 'sale': '12 units · all paid', 'bg': '#101826', 'ink': '#e9eef7', 'accent': '#6ea8ff', 'homeBg': '#f4f7fb', 'homeInk': '#101826'},
    build: (c) {
      final panelBg = cmix(c.ink, .08, c.bg);
      Widget panel(int i, double? w, double h, EdgeInsets pad, Widget child) => Part(
            'pw-p$i',
            child: Container(
              width: w,
              height: h,
              padding: pad,
              decoration: BoxDecoration(color: panelBg, borderRadius: BorderRadius.circular(16)),
              child: child,
            ),
          );
      Widget bar(double w, double o) => Opacity(opacity: o, child: _box(w, 8, c.accent, BorderRadius.circular(4)));
      final sale = (c.a.sale ?? '');
      // Panel 2 / 3 width: (248 − 10) / 2 = 119.
      final art = SizedBox(
        width: 248,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          panel(
            0,
            248,
            64,
            const EdgeInsets.symmetric(horizontal: 18),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _box(10, 10, c.accent, BorderRadius.circular(5)),
              const SizedBox(width: 12),
              Flexible(
                child: ClipRect(
                  child: Text(sale,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: SplashFonts.sans(size: 16, weight: FontWeight.w600, height: 1, color: c.ink)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Row(children: [
            panel(
              1,
              119,
              76,
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              // Three 8 px bars 10 apart (44 px) in a 40 px content box: the
              // last one runs 4 px into the bottom padding, as in CSS.
              Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 0, child: bar(70, 1)),
                Positioned(left: 0, top: 18, child: bar(48, .45)),
                Positioned(left: 0, top: 36, child: bar(58, .45)),
              ]),
            ),
            const SizedBox(width: 10),
            panel(
              2,
              119,
              76,
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              Row(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (final (i, hh) in const [22.0, 36.0, 28.0, 40.0].indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Opacity(opacity: i == 3 ? 1 : .45, child: _box(14, hh, c.accent, BorderRadius.circular(4))),
                ],
              ]),
            ),
          ]),
        ]),
      );
      return _col(c, art, pre: 'pw', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++)
        Tk('pw-p$i', [
          Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 16), t: const Tf(x: -14)),
          Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 16), t: const Tf()),
        ], dur: 460, ease: Ease.drawer, delay: i * 90),
      ..._nameIn('pw', 420),
    ],
  ),

  // 6 — Bell Rings -------------------------------------------------------------
  SplashDef(
    id: 'est-bell-rings',
    cat: 'realestate',
    sub: 'propmgmt',
    name: 'Bell Rings',
    line: 'A doorbell plate appears; its button sends out two soft rings, once, and the name appears.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Doorchime', 'tagline': 'Tenants and landlords, in touch', 'bg': '#f5f0ea', 'ink': '#262019', 'accent': '#b8741c', 'homeBg': '#fffbf6', 'homeInk': '#262019'},
    build: (c) {
      // 120 × 120 at 50 % / 50 % less 60: centred on the 170 × 100 box.
      Widget ring(String name) => Positioned(
            left: 25,
            top: -10,
            child: Part(name,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)),
                )),
          );
      final art = SizedBox(
        width: 170,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          ring('br-r1'),
          ring('br-r2'),
          // The 62 × 96 plate centred (grid place-items: center).
          Positioned(
            left: 54,
            top: 2,
            child: Part('br-plate',
                child: Container(
                  width: 62,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.ink, width: 4)),
                  child: Part('br-dot', child: _box(26, 26, c.accent, BorderRadius.circular(13))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'br', size: 46, gap: 28);
    },
    intro: (c) {
      List<Tk> ring(String el, int delay) => [
            Tk(el, const [Kf(t: Tf(s: .3)), Kf(t: Tf(s: 1.35))], dur: 560, ease: Ease.out, delay: delay),
            Tk(el, const [Kf(o: 0, off: 0), Kf(o: .5, off: .2), Kf(o: 0, off: 1)], dur: 560, ease: Ease.linear, delay: delay),
          ];
      return [
        Tk('br-plate', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        // The button presses once (in, out), then the rings leave it.
        Tk('br-dot', const [Kf(t: Tf(s: .6), o: 0), Kf(t: Tf(s: .86), o: 1, off: .5, ease: Ease.out), Kf(t: Tf(s: 1), o: 1)], dur: 360, ease: Ease.out, delay: 100),
        ...ring('br-r1', 170),
        ...ring('br-r2', 290),
        ..._nameIn('br', 440),
      ];
    },
  ),

  // ===================== MORTGAGES ============================================

  // 7 — Slider Settle ----------------------------------------------------------
  SplashDef(
    id: 'est-slider-settle',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Slider Settle',
    line: 'A track draws across; its thumb springs along it and settles, the app’s value resting above.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Sliderate', 'tagline': 'See your mortgage, plainly', 'sale': '25 years', 'bg': '#f4f1ea', 'ink': '#1b2433', 'accent': '#2f5d8a', 'homeBg': '#fbfaf6', 'homeInk': '#1b2433'},
    build: (c) {
      final art = SizedBox(
        width: 240,
        height: 86,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Part('ss-val', child: Line((c.a.sale ?? ''), SplashFonts.grotesk(size: 22, weight: FontWeight.w600, height: 1, color: c.accent))),
          ),
          Positioned(
            left: 0,
            top: 50,
            child: Part.builder('ss-track',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 240, 30),
                    width: 240,
                    height: 30,
                    draw: v.draw,
                    shapes: [SvgShape.path('M8 15H232', stroke: _alpha(c.ink, .18), width: 6)])),
          ),
          Positioned(
            left: 8,
            top: 62,
            child: Part('ss-fill', origin: Alignment.centerLeft, child: _box(142, 6, c.accent, BorderRadius.circular(3))),
          ),
          Positioned(
            left: -3,
            top: 52,
            child: Part('ss-thumb',
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle, border: Border.all(color: c.accent, width: 5)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', size: 46, gap: 34);
    },
    intro: (c) => [
      _draw('ss-track', 0, 360, Ease.out),
      _fadeIn('ss-thumb', 80, 200),
      Tk('ss-thumb', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 142))], spring: Spring.soft, delay: 160),
      Tk('ss-fill', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], spring: Spring.soft, delay: 160),
      _fadeUp('ss-val', 360, 320, 6),
      ..._nameIn('ss', 440),
    ],
  ),

  // 8 — Coin Stack -------------------------------------------------------------
  SplashDef(
    id: 'est-coin-stack',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Coin Stack',
    line: 'Four coin outlines drop softly onto each other into a short stack, the top one in the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pennyroof', 'tagline': 'Saving up for a home', 'bg': '#1d2a24', 'ink': '#f1efe6', 'accent': '#d9b25a', 'homeBg': '#f7f5ee', 'homeInk': '#1d2a24'},
    build: (c) {
      Widget coin(int i, double top) {
        final s = i == 3 ? c.accent : c.ink;
        return Positioned(
          left: 0,
          top: top,
          child: Part('cs-coin$i',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 120, 40), width: 120, height: 40, shapes: [
                SvgShape.path('M6 14v12c0 7 24 12 54 12s54-5 54-12V14', fill: c.bg, stroke: s, width: 4),
                SvgShape.ellipse(60, 14, 54, 12, fill: c.bg, stroke: s, width: 4),
              ])),
        );
      }

      const tops = [78.0, 52.0, 26.0, 0.0];
      final art = SizedBox(width: 120, height: 118, child: Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < 4; i++) coin(i, tops[i])]));
      return _col(c, art, pre: 'cs', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('cs-coin$i', const [Kf(o: 0, t: Tf(y: -22)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: i * 90),
      ..._nameIn('cs', 440),
    ],
  ),

  // 9 — House Fill -------------------------------------------------------------
  SplashDef(
    id: 'est-house-fill',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'House Fill',
    line: 'A house outline draws, then fills from the bottom with the accent, most of the way up.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Brickfund', 'tagline': 'Watch your home become yours', 'bg': '#f1f4f7', 'ink': '#14263a', 'accent': '#3d7fb8', 'homeBg': '#fbfcfd', 'homeInk': '#14263a'},
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // The fill lives in a house-shaped clip (polygon).
          Positioned(
            left: 11,
            top: 9,
            width: 128,
            height: 124,
            child: ShapeClip(
              ClipPoly.pct(const [(.5, 0), (1, .44), (1, 1), (0, 1), (0, .44)]),
              child: Part('hf-fill', child: SizedBox.expand(child: ColoredBox(color: c.accent))),
            ),
          ),
          Positioned.fill(
            child: Part.builder('hf-line',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 150, 140), draw: v.draw, shapes: [SvgShape.path('M75 9 139 63.5V133H11V63.5z', stroke: c.ink, width: 6)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'hf', size: 46, gap: 30);
    },
    intro: (c) => [
      _draw('hf-line', 0, 460, Ease.inOut),
      Tk('hf-fill', const [Kf(t: Tf(yp: 1)), Kf(t: Tf(yp: .3))], dur: 520, ease: Ease.out, delay: 240),
      ..._nameIn('hf', 440),
    ],
  ),

  // 10 — Key Grid --------------------------------------------------------------
  SplashDef(
    id: 'est-key-grid',
    cat: 'realestate',
    sub: 'mortgage',
    name: 'Key Grid',
    line: 'A 3 × 3 grid of calculator keys pops in corner to corner; one key is lit in the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sumhouse', 'tagline': 'Work out what you can borrow', 'bg': '#22213a', 'ink': '#f2f0fb', 'accent': '#9d8cff', 'homeBg': '#f6f5fc', 'homeInk': '#22213a'},
    build: (c) {
      Widget key(int i) {
        final lit = i == 8;
        return Part(
          'kg-k$i',
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: lit ? c.accent : cmix(c.ink, .12, c.bg), borderRadius: BorderRadius.circular(12)),
            child: lit
                ? SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 24, 24), width: 22, height: 22, shapes: [SvgShape.path('M5 9h14M5 15h14', stroke: c.bg, width: 3)])
                : null,
          ),
        );
      }

      // grid-template-columns: repeat(3, 44px); gap: 10px.
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        for (var r = 0; r < 3; r++) ...[
          if (r > 0) const SizedBox(height: 10),
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var k = 0; k < 3; k++) ...[if (k > 0) const SizedBox(width: 10), key(r * 3 + k)],
          ]),
        ],
      ]);
      return _col(c, art, pre: 'kg', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) => [
      // data-d = column + row: corner to corner.
      for (var i = 0; i < 9; i++) Moves.scaleIn('kg-k$i', ((i % 3) + i ~/ 3) * 60, from: .9, spring: Spring.snappy),
      ..._nameIn('kg', 420),
    ],
  ),
];
