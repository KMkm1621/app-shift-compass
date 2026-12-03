// Auto & EV splashes B (variants/aut-b.js) — EV charging, car service.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Calm, trustworthy, a little premium; service is practical. No speed, no
// warnings, no claims: the only number is the app's `sale`. Pulses stay well
// under 3 a second; overshoot ≤ 1.08; no loops.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the aut-b.js helpers) -------------------------------------

/// aut-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// aut-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// aut-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// aut-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// aut-b.js `popIn` (default 380 ms, from .9): opacity and scale in one ease-out track.
Tk _popIn(String part, num delay, [int dur = 380, double from = .9]) => Moves.scaleIn(part, delay, from: from, dur: dur, ease: Ease.out);

/// aut-b.js `glide`: a gentle ease-out (calm, even arrival).
final Curve _glide = Ease.cb(.33, 1, .68, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]), the tagline (12 px under it) and [after], centred on
/// screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// Whether a piece of the mark is a `<path>` (what `.x-mark path` selects:
/// not the circles, nor the monogram's square).
bool _isPath(SvgShape s) => s.d != null || s.asPath;

/// How many `<path>`s the mark [kind] has.
int _paths(String kind) => Mark.shapes(kind, const Color(0xFF000000)).where(_isPath).length;

/// The app's mark with every `<path>` drawn to [d] (`$$('.x-mark path').map(draw)`,
/// all on one track's timing) and every other piece whole.
Widget _markDrawn(SplashCtx c, String part, {required double size, required Color color}) => Part.builder(part,
    builder: (_, v) => c.mark(size: size, color: color, drawEach: [for (final s in Mark.shapes(c.a.mark, color)) _isPath(s) ? v.draw : 1.0]));

/// A circle of [d] px with a [w] px border (`box-sizing: border-box`).
Widget _ring(double d, double w, Color color) => SizedBox(
    width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w))));

/// A filled disc of [d] px with [child] centred (`display:grid; place-items:center`).
Widget _disc(double d, Color color, Widget child) => SizedBox(
    width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: color), child: Center(child: child)));

/// aut-b.js `gearPath(n, ro, ri)`: a gear outline as one closed path,
/// centred on 0,0 (tooth 0 points +x); points written with `toFixed(2)`.
String _gearPath(int n, double ro, double ri) {
  final step = (math.pi * 2) / n, w1 = step * .3, w2 = step * .17;
  String pt(double r, double a) => '${(math.cos(a) * r).toStringAsFixed(2)} ${(math.sin(a) * r).toStringAsFixed(2)}';
  final p = <String>[];
  for (var i = 0; i < n; i++) {
    final a = i * step;
    p.addAll([pt(ri, a - w1), pt(ro, a - w2), pt(ro, a + w2), pt(ri, a + w1)]);
  }
  return 'M${p.join('L')}Z';
}

final List<SplashDef> autoB = [
  // ===================== EV CHARGING ==========================================

  // 1 — Plug In ----------------------------------------------------------------
  SplashDef(
    id: 'aut-plug-in',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Plug In',
    line: 'A plug and a socket glide toward each other and meet; one soft ring spreads from the contact, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Socketra', 'tagline': 'Plug in, power up', 'mark': 'bolt', 'bg': '#0b2233', 'ink': '#eaf6ff', 'accent': '#39d0ff', 'homeBg': '#f2f8fc', 'homeInk': '#0b2233'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 70, top: 6, child: Part('pi-ring', child: _ring(88, 2, c.accent))),
          Positioned(
            left: 0,
            top: 0,
            child: Part('pi-plug',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 124, 100), width: 124, height: 100, shapes: [
                  SvgShape.path('M-6 50H42', stroke: c.ink.withValues(alpha: .5), width: 7),
                  SvgShape.rect(92, 37, 28, 7, rx: 2.5, fill: c.ink),
                  SvgShape.rect(92, 56, 28, 7, rx: 2.5, fill: c.ink),
                  SvgShape.rect(38, 28, 56, 44, rx: 11, fill: c.accent),
                  SvgShape.path('M54 40v20M64 40v20', stroke: c.bg.withValues(alpha: .35), width: 3),
                ])),
          ),
          Positioned(
            left: 112,
            top: 0,
            child: Part('pi-socket',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 108, 100), width: 108, height: 100, shapes: [
                  SvgShape.rect(66, 6, 14, 88, rx: 5, fill: c.ink.withValues(alpha: .22)),
                  SvgShape.rect(4, 20, 62, 60, rx: 16, fill: c.bg, stroke: c.ink, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.circle(35, 50, 7, fill: c.accent),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'pi', font: 'sans', size: 46);
    },
    intro: (c) => [
      Tk('pi-plug', const [Kf(o: 0, t: Tf(x: -56), off: 0), Kf(o: 1, off: .35), Kf(o: 1, t: Tf())], dur: 600, ease: _glide),
      Tk('pi-socket', const [Kf(o: 0, t: Tf(x: 36), off: 0), Kf(o: 1, off: .35), Kf(o: 1, t: Tf())], dur: 560, ease: _glide, delay: 40),
      // One ring on contact (one track: in, out).
      Tk('pi-ring', const [
        Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
        Kf(o: .7, t: Tf(s: .85), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.5), off: 1),
      ], dur: 540, ease: Ease.linear, delay: 420),
      ..._nameIn('pi', 500),
    ],
  ),

  // 2 — Charge Rings -----------------------------------------------------------
  SplashDef(
    id: 'aut-charge-rings',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Charge Rings',
    line: 'The bolt draws on in a round badge and two slow rings widen out from it, one after the other.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Amperlane', 'tagline': 'Charging near you', 'mark': 'bolt', 'bg': '#0d1f17', 'ink': '#effbf3', 'accent': '#7cf29c', 'homeBg': '#f3faf5', 'homeInk': '#0d1f17'},
    build: (c) {
      Widget ring(int k) => Positioned(left: 48, top: 13, child: Part('cr-ring$k', child: _ring(84, 2, c.accent)));
      final art = SizedBox(
        width: 180,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          ring(1),
          ring(2),
          Positioned(left: 48, top: 13, child: Part('cr-disc', child: _disc(84, c.accent, _markDrawn(c, 'cr-path', size: 50, color: c.bg)))),
        ]),
      );
      return _col(c, art, pre: 'cr', font: 'grotesk', size: 48, gap: 24);
    },
    intro: (c) {
      Tk ring(String part, num delay) => Tk(part, const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
            Kf(o: .5, t: Tf(s: 1.18), off: .15, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.8), off: 1),
          ], dur: 640, ease: Ease.linear, delay: delay);
      return [
        _popIn('cr-disc', 0, 360),
        if (_paths(c.a.mark) > 0) _draw('cr-path', 100, 420, Ease.out),
        ring('cr-ring1', 120),
        ring('cr-ring2', 330),
        ..._nameIn('cr', 470),
      ];
    },
  ),

  // 3 — Cable Loop -------------------------------------------------------------
  SplashDef(
    id: 'aut-cable-loop',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Cable Loop',
    line: 'A charging cable draws in from the left, makes one loose loop and ends at the logo badge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Coilway', 'tagline': 'Your charge, untangled', 'mark': 'bolt', 'bg': '#f1f6f4', 'ink': '#0f2a26', 'accent': '#12a383', 'homeBg': '#ffffff', 'homeInk': '#0f2a26'},
    build: (c) {
      final art = SizedBox(
        width: 224,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('cl-cable',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 224, 150), draw: v.draw, shapes: [
                      SvgShape.path('M10 128C62 128 98 124 114 100C130 76 122 44 98 44C74 44 70 80 98 96C126 112 146 82 164 80', stroke: c.ink, width: 6),
                    ])),
          ),
          Positioned(left: 160, top: 48, child: Part('cl-badge', child: _disc(62, c.accent, c.mark(size: 38, color: const Color(0xFFFFFFFF))))),
        ]),
      );
      return _col(c, art, pre: 'cl', size: 48, gap: 22);
    },
    intro: (c) => [
      _draw('cl-cable', 0, 680, Ease.out),
      _popIn('cl-badge', 440, 380),
      ..._nameIn('cl', 520),
    ],
  ),

  // 4 — Current Wipe -----------------------------------------------------------
  SplashDef(
    id: 'aut-current-wipe',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Current Wipe',
    line: 'Behind the name a soft band fills from left to right like a charge bar, a bright line along its foot.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sweepvolt', 'tagline': 'Charge on your schedule', 'mark': 'bolt', 'bg': '#121630', 'ink': '#f1f3ff', 'accent': '#8d7bff', 'homeBg': '#f6f5ff', 'homeInk': '#121630'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('cw-mark', child: _markDrawn(c, 'cw-path', size: 56, color: c.accent)),
        const SizedBox(height: 22),
        // `data-name-outer`: the padded box is the name's own (padding 12 24).
        Stack(children: [
          Positioned.fill(
            child: Part('cw-band',
                child: Opacity(opacity: .22, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(16))))),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 4,
            child: Part('cw-foot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            // engine.js fitName measures the padded box (`data-name-outer`)
            // against the 358 px limit, so the name itself keeps to 358 − 48.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: SplashName.maxWidth - 48),
              child: Part('cw-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 46))),
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Part('cw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      _popIn('cw-mark', 0, 340),
      if (_paths(c.a.mark) > 0) _draw('cw-path', 60, 380, Ease.out),
      Tk('cw-band', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 16)), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 16))],
          dur: 620, ease: Ease.inOut, delay: 160),
      Tk('cw-foot', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0)))], dur: 620, ease: Ease.inOut, delay: 180),
      ..._nameIn('cw', 440),
    ],
  ),

  // 5 — Station Dots -----------------------------------------------------------
  SplashDef(
    id: 'aut-station-dots',
    cat: 'auto',
    sub: 'evcharge',
    name: 'Station Dots',
    line: 'Charger dots appear one by one on a faint street map; the nearest one grows into the logo badge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dotcharge', 'tagline': 'Find a free charger', 'mark': 'bolt', 'bg': '#10242b', 'ink': '#eef8fa', 'accent': '#f2c14e', 'homeBg': '#f6fafb', 'homeInk': '#10242b'},
    build: (c) {
      const dots = [(30.0, 36.0), (196.0, 24.0), (62.0, 140.0), (214.0, 116.0), (148.0, 18.0), (20.0, 104.0), (178.0, 154.0)];
      const vb = Rect.fromLTWH(0, 0, 240, 172);
      final road = c.ink.withValues(alpha: .12);
      final art = SizedBox(
        width: 240,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sd-roads',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path('M0 62C70 70 160 52 240 70', stroke: road, width: 4),
                  SvgShape.path('M84 0C96 60 92 120 108 172', stroke: road, width: 4),
                  SvgShape.path('M150 172C160 120 200 92 240 96', stroke: road, width: 4),
                ])),
          ),
          // An SVG element scales from the viewBox origin (transform-box:
          // view-box; transform-origin 0 0), not its own centre.
          for (var i = 0; i < dots.length; i++)
            Positioned.fill(
              child: Part('sd-dot$i',
                  origin: Alignment.topLeft, child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(dots[i].$1, dots[i].$2, 6, fill: c.ink.withValues(alpha: .45))])),
            ),
          Positioned(
            left: 82,
            top: 48,
            child: Part('sd-pin', child: Part('sd-disc', child: _disc(76, c.accent, Part('sd-mark', child: c.mark(size: 44, color: c.bg))))),
          ),
        ]),
      );
      return _col(c, art, pre: 'sd', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) => [
      _fadeIn('sd-roads', 0, 360),
      for (var i = 0; i < 7; i++) Tk('sd-dot$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 40 + i * 50),
      _fadeIn('sd-pin', 20, 200),
      // The nearest dot (a dot-sized disc) grows into the badge.
      Tk('sd-disc', const [Kf(t: Tf(s: .16)), Kf(t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: 400),
      _popIn('sd-mark', 600, 280),
      ..._nameIn('sd', 540),
    ],
  ),

  // ===================== CAR SERVICE ==========================================

  // 6 — Wrench Dock ------------------------------------------------------------
  SplashDef(
    id: 'aut-wrench-dock',
    cat: 'auto',
    sub: 'carservice',
    name: 'Wrench Dock',
    line: 'A wrench slides in, turns 45° with a small overshoot and settles beside the car badge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Spannerly', 'tagline': 'Service, sorted', 'mark': 'car', 'bg': '#f6f2ea', 'ink': '#1f2226', 'accent': '#c4521d', 'homeBg': '#fffdf9', 'homeInk': '#1f2226'},
    build: (c) {
      // `margin-left:-16px` on the 174 px row: its 158 px margin box is
      // centred, so the row sits 8 px left of the column's centre.
      final art = Transform.translate(
        offset: const Offset(-8, 0),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Part(
            'wd-badge',
            child: SizedBox(
              width: 88,
              height: 88,
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 3)),
                child: Center(child: c.mark(size: 56, color: c.ink)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Part('wd-wrench', child: c.mark(kind: 'wrench', size: 72, color: c.accent)),
        ]),
      );
      return _col(c, art, pre: 'wd', size: 48);
    },
    intro: (c) => [
      _popIn('wd-badge', 0, 360),
      Tk('wd-wrench', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 120),
      Tk('wd-wrench', const [Kf(t: Tf(x: 22, rot: -45)), Kf(t: Tf())], spring: Spring.soft, delay: 120),
      ..._nameIn('wd', 460),
    ],
  ),

  // 7 — Gear Mesh --------------------------------------------------------------
  SplashDef(
    id: 'aut-gear-mesh',
    cat: 'auto',
    sub: 'carservice',
    name: 'Gear Mesh',
    line: 'Two meshed gear outlines draw on and turn a quarter turn together, the logo resting in the big one.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cogwell', 'tagline': 'Your garage, in sync', 'mark': 'wrench', 'bg': '#1b1f24', 'ink': '#f3f1ec', 'accent': '#ff9f43', 'homeBg': '#faf9f6', 'homeInk': '#1b1f24'},
    build: (c) {
      final big = _gearPath(10, 50, 41), small = _gearPath(7, 36, 27.6);
      // stroke-linejoin round; no stroke-linecap (SVG's butt).
      final art = SizedBox(
        width: 196,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 3,
            top: 5,
            child: Part('gm-big',
                child: Part.builder('gm-p0',
                    builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(-55, -55, 110, 110), width: 110, height: 110, draw: v.draw, shapes: [
                          SvgShape.path(big, stroke: c.ink, width: 4, cap: StrokeCap.butt),
                        ]))),
          ),
          Positioned(
            left: 94,
            top: 19,
            child: Part('gm-small',
                child: Builder(builder: (ctx) {
                  final p1 = Part.valuesOf(ctx, 'gm-p1').draw, p2 = Part.valuesOf(ctx, 'gm-p2').draw;
                  return SvgPaint(viewBox: const Rect.fromLTWH(-41, -41, 82, 82), width: 82, height: 82, drawEach: [
                    p1,
                    p2
                  ], shapes: [
                    SvgShape.path(small, stroke: c.accent, width: 4, cap: StrokeCap.butt),
                    SvgShape.circle(0, 0, 8, stroke: c.accent, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  ]);
                })),
          ),
          Positioned(left: 36, top: 38, child: Part('gm-mark', child: c.mark(size: 44, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'gm', font: 'grotesk', size: 48);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _draw('gm-p$i', i * 60, 520, Ease.out),
      Tk('gm-big', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 90))], dur: 700, ease: Ease.inOut, delay: 180),
      Tk('gm-small', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -128.57))], dur: 700, ease: Ease.inOut, delay: 180),
      _popIn('gm-mark', 380, 360),
      ..._nameIn('gm', 520),
    ],
  ),

  // 8 — Check List -------------------------------------------------------------
  SplashDef(
    id: 'aut-check-list',
    cat: 'auto',
    sub: 'carservice',
    name: 'Check List',
    line: 'Under the logo three checklist rows slide in and tick on, one after another.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ticklist', 'tagline': 'Inspections, step by step', 'mark': 'car', 'bg': '#eef3f8', 'ink': '#14202c', 'accent': '#2367d1', 'homeBg': '#ffffff', 'homeInk': '#14202c'},
    build: (c) {
      // One svg per row (box, tick, bar) so every row is the same centred width.
      Widget row(int i, double w) => Part('ck-row$i',
          child: Part.builder('ck-tick$i',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 156, 24), width: 156, height: 24, drawEach: [
                    1,
                    v.draw,
                    1
                  ], shapes: [
                    SvgShape.rect(1.5, 1.5, 21, 21, rx: 6, stroke: c.ink.withValues(alpha: .3), width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    SvgShape.path('M6.5 12.5 10.5 16.5 18 8', stroke: c.accent, width: 3.5),
                    SvgShape.rect(36, 8, w, 8, rx: 4, fill: c.ink.withValues(alpha: .16)),
                  ])));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('ck-mark', child: c.mark(size: 60, color: c.ink)),
        const SizedBox(height: 16),
        row(0, 120),
        const SizedBox(height: 10),
        row(1, 92),
        const SizedBox(height: 10),
        row(2, 108),
      ]);
      return _col(c, art, pre: 'ck', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      _popIn('ck-mark', 0, 340),
      for (var i = 0; i < 3; i++) Tk('ck-row$i', const [Kf(o: 0, t: Tf(x: -12)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: 100 + i * 140),
      for (var i = 0; i < 3; i++) _draw('ck-tick$i', 200 + i * 140, 220, Ease.out),
      ..._nameIn('ck', 540),
    ],
  ),

  // 9 — Oil Level --------------------------------------------------------------
  SplashDef(
    id: 'aut-oil-level',
    cat: 'auto',
    sub: 'carservice',
    name: 'Oil Level',
    line: 'An oil-drop outline draws on and an accent level rises inside it to the full mark, settling with a tiny dip.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sumpline', 'tagline': 'Oil and service, on time', 'mark': 'wrench', 'bg': '#fbf6ee', 'ink': '#2a2118', 'accent': '#c98a12', 'homeBg': '#fffdf9', 'homeInk': '#2a2118'},
    build: (c) {
      const drop = 'M60 8C60 8 102 60 102 94A42 42 0 0 1 18 94C18 60 60 8 60 8Z';
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      const xf = SvgXf(x: 15);
      final tick = c.ink.withValues(alpha: .4);
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ol-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(drop, fill: c.accent, xf: xf)]))),
          Positioned.fill(
            child: Part.builder('ol-drop',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      // stroke-linejoin round; no stroke-linecap (SVG's butt).
                      SvgShape.path(drop, stroke: c.ink, width: 5, cap: StrokeCap.butt, xf: xf),
                    ])),
          ),
          Positioned.fill(child: Part('ol-ticks', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M128 66h12M128 112h8', stroke: tick, width: 3)]))),
        ]),
      );
      return _col(c, art, pre: 'ol', size: 48, gap: 24);
    },
    intro: (c) => [
      _draw('ol-drop', 0, 420, Ease.out),
      _fadeIn('ol-ticks', 160, 300),
      Tk('ol-fill', [
        Kf(clip: ClipInset.pct(1, 0, 0, 0), off: 0, ease: Ease.out),
        Kf(clip: ClipInset.pct(.42, 0, 0, 0), off: .82, ease: Ease.out),
        Kf(clip: ClipInset.pct(.44, 0, 0, 0), off: 1),
      ], dur: 680, ease: Ease.linear, delay: 160),
      ..._nameIn('ol', 500),
    ],
  ),

  // 10 — Booking Chip ----------------------------------------------------------
  SplashDef(
    id: 'aut-booking-chip',
    cat: 'auto',
    sub: 'carservice',
    name: 'Booking Chip',
    line: 'Under the name a slot chip with the next free time slides in from the left; the name settles above it.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Bayslot',
      'tagline': 'Book your service slot',
      'mark': 'wrench',
      'bg': '#e9eef0',
      'ink': '#172126',
      'accent': '#0f7f81',
      'homeBg': '#ffffff',
      'homeInk': '#172126',
      'sale': 'Tue 9:30 open',
    },
    build: (c) {
      final chip = Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Part(
          'bc-chip',
          child: Container(
            height: 40,
            padding: const EdgeInsets.only(left: 14, right: 18),
            decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 10, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle))),
              const SizedBox(width: 10),
              Text(c.a.sale ?? '', maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.bg, height: 1)),
            ]),
          ),
        ),
      );
      final art = Part('bc-mark', child: _markDrawn(c, 'bc-path', size: 64, color: c.accent));
      return _col(c, art, pre: 'bc', font: 'sans', size: 46, gap: 22, after: chip);
    },
    intro: (c) => [
      _popIn('bc-mark', 0, 340),
      if (_paths(c.a.mark) > 0) _draw('bc-path', 40, 420, Ease.out),
      Tk('bc-chip', const [Kf(o: 0, t: Tf(x: -24)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 220),
      ..._nameIn('bc', 420),
    ],
  ),
];
