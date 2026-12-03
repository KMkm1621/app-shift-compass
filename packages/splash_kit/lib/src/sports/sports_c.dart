// Sports splashes C (variants/spt-c.js) — club & team, court booking, golf.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Clubs and court booking are calm and friendly (600–850 ms, a soft spring at
// most); golf is premium and quiet. No balls of one sport, no scores, no
// betting cues, no flashing — the floodlight rises once, slowly.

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

// ---- Local helpers (the spt-c.js helpers) --------------------------------------

/// spt-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// spt-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// spt-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// spt-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap], which may be negative — spt-slot-grid's −8) and the tagline (12 px
/// under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 46, double gap = 28}) {
  final word = Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size)));
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      // A negative gap is the name's own `margin-top`: its row is its height
      // + gap tall and it sits over the art's bottom (spt-slot-grid).
      if (gap >= 0) ...[SizedBox(height: gap), word] else CssMargin(margin: EdgeInsets.only(top: gap), child: word),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, pre, d)`: the name blurs in, the tagline rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, [BorderRadius radius = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A filled ellipse (`border-radius: 50%` on a [w] × [h] box).
Widget _oval(double w, double h, Color color) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.all(Radius.elliptical(w / 2, h / 2)))));

/// An SVG of a [w] × [h] viewBox at its own size.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// The four-key opacity track `0 →(out) 1 @a, 1 @b →(exit) 0`.
List<Kf> _inHoldOut(double a, double b) => [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: 1, off: a),
      Kf(o: 1, off: b, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ];

final List<SplashDef> sportsC = [
  // ===================== CLUB & TEAM ==========================================

  // 1 — Huddle -----------------------------------------------------------------
  SplashDef(
    id: 'spt-huddle',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Huddle',
    line: 'Five dots come in from all sides and gather into the club logo, like a team in a huddle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gatherfield', 'tagline': 'Every member, one huddle', 'mark': 'knot', 'bg': '#eef2f9', 'ink': '#14213a', 'accent': '#d6402f', 'homeBg': '#f8fafd', 'homeInk': '#14213a'},
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 5; i++)
            Positioned(left: 68, top: 68, child: Part('hd-dot$i', child: SizedBox(width: 14, height: 14, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))))),
          Positioned(left: 27, top: 27, child: Part('hd-mark', child: c.mark(size: 96, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'hd', font: 'sans', size: 44);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...() {
        final a = (i * 72 - 90) * math.pi / 180;
        return [
          Tk('hd-dot$i', [
            Kf(t: Tf(x: toFixed(math.cos(a) * 150), y: toFixed(math.sin(a) * 150))),
            Kf(t: Tf(x: toFixed(math.cos(a) * 16), y: toFixed(math.sin(a) * 16), s: .7)),
          ], dur: 520, ease: Ease.out, delay: i * 35),
          // One opacity track: in, hold, out as the logo takes their place.
          Tk('hd-dot$i', _inHoldOut(.22, .72), dur: 640, ease: Ease.linear, delay: i * 35),
        ];
      }(),
      Moves.scaleIn('hd-mark', 420, from: .9, spring: Spring.soft),
      ..._nameIn('hd', 460),
    ],
  ),

  // 2 — Kit Colours -------------------------------------------------------------
  SplashDef(
    id: 'spt-kit-colours',
    cat: 'sports',
    sub: 'clubteam',
    name: 'Kit Colours',
    line: 'Two bands in the club colours slide into a rounded badge, and the logo sharpens on top of them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bandmoor', 'tagline': 'Your colours, all season', 'mark': 'shield', 'bg': '#151c3a', 'ink': '#f5f6fb', 'accent': '#f0b429', 'homeBg': '#f6f7fb', 'homeInk': '#151c3a'},
    build: (c) {
      final art = ClipRRect(
        borderRadius: BorderRadius.circular(46),
        child: SizedBox(
          width: 168,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 0, top: 0, child: Part('kc-b1', child: _box(84, 168, c.accent))),
            Positioned(left: 84, top: 0, child: Part('kc-b2', child: _box(84, 168, cmix(c.accent, .45, c.ink)))),
            Positioned(left: 38, top: 38, child: Part('kc-mark', child: c.mark(size: 92, color: c.bg))),
          ]),
        ),
      );
      return _col(c, art, pre: 'kc', font: 'sans', size: 46);
    },
    intro: (c) => [
      Tk('kc-b1', const [Kf(o: 0, t: Tf(y: -48)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('kc-b2', const [Kf(o: 0, t: Tf(y: 48)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 70),
      Tk('kc-mark', const [Kf(o: 0, t: Tf(s: 1.06), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 480, ease: Ease.out, delay: 260),
      ..._nameIn('kc', 460),
    ],
  ),

  // ===================== COURT BOOKING ========================================

  // 3 — Court Lines -------------------------------------------------------------
  SplashDef(
    id: 'spt-court-lines',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Court Lines',
    line: 'A plain court outline draws on with its centre line, and the logo fades in the middle of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rallyhouse', 'tagline': 'Courts near you, ready to book', 'mark': 'monogram', 'bg': '#edf6e4', 'ink': '#18290d', 'accent': '#4c9517', 'homeBg': '#f7fbf2', 'homeInk': '#18290d'},
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('cl-out',
                builder: (_, v) => _svg(150, 220, [SvgShape.rect(6, 6, 138, 208, rx: 6, stroke: c.ink.withValues(alpha: .55), width: 3)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part('cl-in', child: _svg(150, 220, [SvgShape.path('M26 6V214M124 6V214M26 58H124M26 162H124M75 58V162', stroke: c.ink.withValues(alpha: .3), width: 2.5)])),
          ),
          Positioned.fill(
            child: Part.builder('cl-mid', builder: (_, v) => _svg(150, 220, [SvgShape.path('M75 110H6M75 110H144', stroke: c.accent, width: 4)], draw: v.draw)),
          ),
          Positioned(
            left: 35,
            top: 70,
            child: Part('cl-mark',
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle), child: Center(child: c.mark(size: 58, color: c.accent))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'cl', font: 'sans', size: 44);
    },
    intro: (c) => [
      // engine.js turns the `'1 1'` dash from offset 1 into `'1 2'` from 1.02.
      Tk('cl-out', const [Kf(o: 0, draw: -.02), Kf(o: 1, draw: 1)], dur: 480, ease: Ease.inOut),
      _fadeIn('cl-in', 260, 320),
      _draw('cl-mid', 200, 360, Ease.out),
      Tk('cl-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 400),
      ..._nameIn('cl', 460),
    ],
  ),

  // 4 — Slot Grid ---------------------------------------------------------------
  SplashDef(
    id: 'spt-slot-grid',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Slot Grid',
    line: 'A grid of time slots fills in; the others fade and the middle one grows into the logo — your booked slot.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Courtnest', 'tagline': 'Pick a slot, then play', 'mark': 'check', 'bg': '#f4f7ee', 'ink': '#1d2614', 'accent': '#2f7d4a', 'homeBg': '#fafcf6', 'homeInk': '#1d2614'},
    build: (c) {
      final tint = hexMix(c.bg, c.ink, .12);
      const order = [0, 1, 2, 3, 5, 6, 7, 8];
      final art = SizedBox(
        width: 164,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var k = 0; k < order.length; k++)
            Positioned(
              left: (order[k] % 3) * 58.0,
              top: (order[k] ~/ 3) * 58.0,
              child: Part('sg-cell$k', child: _box(48, 48, tint, BorderRadius.circular(12))),
            ),
          Positioned(
            left: 58,
            top: 58,
            width: 48,
            height: 48,
            child: Part('sg-pick',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -16,
                    top: -16,
                    child: Part.builder('sg-tile',
                        builder: (_, v) => SizedBox(
                              width: 80,
                              height: 80,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: v.color ?? c.accent, borderRadius: BorderRadius.circular(20)),
                                child: Center(child: Part('sg-mark', child: c.mark(size: 52, color: c.bg))),
                              ),
                            )),
                  ),
                ])),
          ),
        ]),
      );
      // margin-top −8: the name's line box overlaps the bottom row of slots.
      return _col(c, art, pre: 'sg', font: 'sans', size: 46, gap: -8);
    },
    intro: (c) {
      final tint = hexMix(c.bg, c.ink, .12);
      const order = [0, 1, 2, 3, 5, 6, 7, 8];
      return [
        for (var k = 0; k < order.length; k++) ...[
          Tk('sg-cell$k', const [Kf(t: Tf(s: .9)), Kf(t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: order[k] * 26),
          Tk('sg-cell$k', _inHoldOut(.3, .6), dur: 620, ease: Ease.linear, delay: order[k] * 26),
        ],
        Tk('sg-pick', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 104),
        Tk('sg-tile', [Kf(t: const Tf(s: .6), color: tint), Kf(t: const Tf(s: 1), color: c.accent)], dur: 420, ease: Ease.out, delay: 380),
        Tk('sg-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 480),
        ..._nameIn('sg', 460),
      ];
    },
  ),

  // 5 — Net Drop ----------------------------------------------------------------
  SplashDef(
    id: 'spt-net-drop',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Net Drop',
    line: 'A thin court net drops in from above and the logo settles just under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Netwick', 'tagline': 'Book the net, bring a friend', 'mark': 'star', 'bg': '#e9f3f4', 'ink': '#0f2a2e', 'accent': '#14808a', 'homeBg': '#f6fafb', 'homeInk': '#0f2a2e'},
    build: (c) {
      final mesh = [for (var i = 0; i < 13; i++) 'M${24 + i * 16} 8V52'].join();
      final art = SizedBox(
        width: 240,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            child: Part('nd-net',
                child: _svg(240, 64, [
                  SvgShape.path('${mesh}M8 22H232M8 37H232', stroke: c.ink.withValues(alpha: .2), width: 1.5),
                  SvgShape.path('M8 52H232', stroke: c.ink.withValues(alpha: .38), width: 2),
                  SvgShape.path('M8 7H232', stroke: c.ink, width: 4),
                  SvgShape.path('M8 4V62M232 4V62', stroke: c.ink, width: 5),
                ])),
          ),
          Positioned(left: 78, top: 84, child: Part('nd-mark', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'nd', font: 'grotesk', size: 46, gap: 22);
    },
    intro: (c) => [
      Tk('nd-net', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out),
      Tk('nd-net', const [Kf(t: Tf(y: -56)), Kf(t: Tf())], spring: Spring.soft),
      Tk('nd-mark', const [Kf(o: 0, t: Tf(y: -12, s: .94)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 300),
      ..._nameIn('nd', 460),
    ],
  ),

  // 6 — Court Pin ---------------------------------------------------------------
  SplashDef(
    id: 'spt-court-pin',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Court Pin',
    line: 'A map pin drops onto the spot, bounces once, and the logo appears in its head — a court found nearby.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kerbcourt', 'tagline': 'Find the nearest free court', 'mark': 'monogram', 'bg': '#fbf6ea', 'ink': '#2a2110', 'accent': '#e0632a', 'homeBg': '#fffcf5', 'homeInk': '#2a2110'},
    build: (c) {
      final art = SizedBox(
        width: 104,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 28, top: 126, child: Part('cp-shadow', child: _oval(48, 12, cmix(c.ink, .16, transparent)))),
          Positioned(
            left: 4,
            top: 0,
            width: 96,
            height: 124,
            child: Part('cp-pin',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: _svg(96, 124, [
                      SvgShape.path('M48 122S8 80 8 48a40 40 0 0 1 80 0c0 32-40 74-40 74z', fill: c.accent),
                      SvgShape.circle(48, 47, 30, fill: c.bg),
                    ]),
                  ),
                  Positioned(left: 23, top: 22, child: Part('cp-mark', child: c.mark(size: 50, color: c.accent))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'cp', font: 'sans', size: 46, gap: 24);
    },
    intro: (c) => [
      Tk('cp-pin', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out),
      // Down, one small bounce, settle.
      Tk('cp-pin', const [
        Kf(t: Tf(y: -90), off: 0, ease: Ease.inOut),
        Kf(t: Tf(y: 0), off: .5, ease: Ease.out),
        Kf(t: Tf(y: -12), off: .72, ease: Ease.inOut),
        Kf(t: Tf(y: 0), off: 1),
      ], dur: 640, ease: Ease.linear),
      Tk('cp-shadow', const [
        Kf(o: 0, t: Tf(sx: .4), off: 0, ease: Ease.inOut),
        Kf(o: 1, t: Tf(sx: 1), off: .5, ease: Ease.out),
        Kf(o: .7, t: Tf(sx: .86), off: .72, ease: Ease.inOut),
        Kf(o: 1, t: Tf(sx: 1), off: 1),
      ], dur: 640, ease: Ease.linear),
      Moves.scaleIn('cp-mark', 380, from: .8, spring: Spring.soft),
      ..._nameIn('cp', 470),
    ],
  ),

  // 7 — Slot Dial ---------------------------------------------------------------
  SplashDef(
    id: 'spt-slot-dial',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Slot Dial',
    line: 'A clock face draws on, its hand sweeps round to an hour, and that hour lights up as your booked slot.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hourcourt', 'tagline': 'Your hour on court, booked', 'mark': 'monogram', 'bg': '#f1f4fb', 'ink': '#172038', 'accent': '#3d63dd', 'homeBg': '#f9fafd', 'homeInk': '#172038'},
    build: (c) {
      final ticks = [
        for (var i = 0; i < 12; i++)
          () {
            final a = (i / 12) * math.pi * 2;
            final r0 = i % 3 != 0 ? 62 : 58;
            const r1 = 68;
            String f(double v) => toFixed(v).toString();
            return 'M${f(90 + math.sin(a) * r0)} ${f(90 - math.cos(a) * r0)}L${f(90 + math.sin(a) * r1)} ${f(90 - math.cos(a) * r1)}';
          }(),
      ].join();
      // The slot: a 30° arc from 195° to 225° (half past six to half past seven).
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('sd-face', builder: (_, v) => _svg(180, 180, [SvgShape.circle(90, 90, 82, stroke: c.ink, width: 5, start: -90)], draw: v.draw)),
          ),
          Positioned.fill(child: Part('sd-ticks', child: _svg(180, 180, [SvgShape.path(ticks, stroke: c.ink.withValues(alpha: .38), width: 3)]))),
          Positioned.fill(
            child: Part.builder('sd-slot',
                builder: (_, v) => _svg(180, 180, [SvgShape.circle(90, 90, 82, stroke: c.accent, width: 10, start: 105, dash: [v.v ?? 0, 1], pathLength: 1)])),
          ),
          Positioned.fill(
            child: Part('sd-hand',
                child: _svg(180, 180, [
                  SvgShape.path('M90 98V36', stroke: c.accent, width: 5),
                  SvgShape.circle(90, 90, 8, fill: c.ink),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sd', font: 'sans', size: 44);
    },
    intro: (c) {
      const seg = 30 / 360;
      return [
        _draw('sd-face', 0, 440, Ease.out),
        _fadeIn('sd-ticks', 120, 300),
        _fadeIn('sd-hand', 120, 200),
        Tk('sd-hand', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 210))], dur: 560, ease: Ease.inOut, delay: 160),
        // strokeDasharray `0 1` → `seg 1` (pathLength 1).
        Tk('sd-slot', const [Kf(o: 0, v: 0), Kf(o: 1, v: seg)], dur: 260, ease: Ease.out, delay: 560),
        ..._nameIn('sd', 460),
      ];
    },
  ),

  // 8 — Floodlight --------------------------------------------------------------
  SplashDef(
    id: 'spt-floodlight',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Floodlight',
    line: 'A soft cone of light opens slowly from a lamp above and shows the logo on the court below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nightrally', 'tagline': 'Courts lit until late', 'mark': 'star', 'bg': '#0c1712', 'ink': '#eef7f0', 'accent': '#d9f27a', 'homeBg': '#f6faf3', 'homeInk': '#0c1712'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: 8px 0 0 → 220 × 212 from y 8.
          Positioned(
            left: 0,
            top: 8,
            right: 0,
            bottom: 0,
            child: Part('fl-cone',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [cmix(c.accent, .42, transparent), cmix(c.accent, .04, transparent)],
                    ),
                  ),
                )),
          ),
          Positioned(
            left: 10,
            top: 186,
            width: 200,
            height: 30,
            child: Part('fl-pool', child: RadialGlow(colors: [cmix(c.accent, .34, transparent), transparent], premul: true)),
          ),
          Positioned(left: 88, top: 0, child: Part('fl-lamp', child: _box(44, 12, c.accent, BorderRadius.circular(6)))),
          Positioned(left: 70, top: 110, child: Part('fl-mark', child: c.mark(size: 80, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'fl', font: 'grotesk', size: 46, gap: 22);
    },
    intro: (c) => [
      _fadeIn('fl-lamp', 0, 260),
      // The cone opens once, slowly — no flash, no flicker.
      Tk('fl-cone', [
        Kf(o: 0, clip: ClipPoly.pct(const [(.46, 0), (.54, 0), (.54, .06), (.46, .06)])),
        Kf(o: 1, clip: ClipPoly.pct(const [(.40, 0), (.60, 0), (1, 1), (0, 1)])),
      ], dur: 700, ease: Ease.inOut, delay: 80),
      Tk('fl-pool', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: 1, t: Tf(sx: 1))], dur: 520, ease: Ease.out, delay: 300),
      Tk('fl-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 320),
      ..._nameIn('fl', 460),
    ],
  ),

  // 9 — Ball Settle -------------------------------------------------------------
  SplashDef(
    id: 'spt-ball-settle',
    cat: 'sports',
    sub: 'courtbook',
    name: 'Ball Settle',
    line: 'A plain circle drops, bounces twice, each smaller, then grows into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bouncebay', 'tagline': 'Book it, play it', 'mark': 'check', 'bg': '#fff7ef', 'ink': '#2b1a0e', 'accent': '#ef7d2d', 'homeBg': '#fffcf8', 'homeInk': '#2b1a0e'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 178,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 30, top: 166, child: Part('bs-shadow', child: _oval(60, 12, cmix(c.ink, .14, transparent)))),
          Positioned(
            left: 12,
            top: 68,
            width: 96,
            height: 96,
            child: Part('bs-ball',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: Part('bs-disc',
                        origin: Alignment.bottomCenter, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                  ),
                  Positioned(left: 16, top: 16, child: Part('bs-mark', child: c.mark(size: 64, color: c.bg))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'bs', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) => [
      Tk('bs-ball', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      // Two bounces, each lower (46 px, then 14 px).
      Tk('bs-ball', const [
        Kf(t: Tf(y: -130), off: 0, ease: Ease.inOut),
        Kf(t: Tf(y: 0), off: .36, ease: Ease.out),
        Kf(t: Tf(y: -46), off: .56, ease: Ease.inOut),
        Kf(t: Tf(y: 0), off: .74, ease: Ease.out),
        Kf(t: Tf(y: -14), off: .87, ease: Ease.inOut),
        Kf(t: Tf(y: 0), off: 1),
      ], dur: 580, ease: Ease.linear),
      Tk('bs-shadow', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: 120),
      Tk('bs-disc', const [Kf(t: Tf(s: .46)), Kf(t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 520),
      Tk('bs-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 580),
      ..._nameIn('bs', 470),
    ],
  ),

  // ===================== GOLF =================================================

  // 10 — Fairway Path -----------------------------------------------------------
  SplashDef(
    id: 'spt-fairway-path',
    cat: 'sports',
    sub: 'golf',
    name: 'Fairway Path',
    line: 'A curving fairway draws up the screen and a small flag rises at its end, on the green.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Linksmere', 'tagline': 'Quiet rounds, kept well', 'mark': 'pin', 'bg': '#10301f', 'ink': '#f2f8f1', 'accent': '#d7e98c', 'homeBg': '#f5faf3', 'homeInk': '#10301f'},
    build: (c) {
      const d = 'M26 186C80 178 46 128 98 116S160 104 168 94';
      final art = SizedBox(
        width: 220,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('fw-band', builder: (_, v) => _svg(220, 200, [SvgShape.path(d, stroke: c.accent.withValues(alpha: .18), width: 26)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part.builder('fw-line', builder: (_, v) => _svg(220, 200, [SvgShape.path(d, stroke: c.accent, width: 5)], draw: v.draw)),
          ),
          Positioned(left: 144, top: 84, child: Part('fw-green', child: _oval(48, 20, cmix(c.accent, .30, transparent)))),
          Positioned(
            left: 166,
            top: 20,
            child: Part('fw-pole', origin: Alignment.bottomCenter, child: _box(4, 74, c.ink, BorderRadius.circular(2))),
          ),
          Positioned(
            left: 170,
            top: 20,
            child: Part('fw-flag', child: _svg(34, 24, [SvgShape.path('M0 0L34 12L0 24Z', fill: c.accent)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'fw', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('fw-band', 0, 560),
      _draw('fw-line', 40, 560),
      Tk('fw-green', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 420),
      Tk('fw-pole', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: 1))], dur: 320, ease: Ease.out, delay: 480),
      Tk('fw-flag', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 260, ease: Ease.out, delay: 620),
      ..._nameIn('fw', 460),
    ],
  ),
];
