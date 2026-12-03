// Events & tickets splashes B (variants/evt-b.js) — festivals (5) and
// conferences (5).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Events are welcoming and a little festive: festivals warm with a soft
// spring (overshoot well under 1.08), conferences quiet and even. No strobe,
// no flicker, no loops; every object is drawn flat in the args colours.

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

// ---- Local helpers (the evt-b.js helpers) ------------------------------------

/// evt-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// evt-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// evt-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// evt-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// evt-b.js `popIn`: opacity 0 → 1 and scale [from] → 1, 380 ms ease out.
Tk _popIn(String part, num delay, [double from = .9]) =>
    Tk(part, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: delay);

/// evt-b.js `tint(pct)`: the accent mixed into the background.
Color _tint(SplashCtx c, double pct) => cmix(c.accent, pct / 100, c.bg);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) {
  final style = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, style)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

final List<SplashDef> eventsB = [
  // ===================== FESTIVALS ============================================

  // 1 — Bunting ----------------------------------------------------------------
  SplashDef(
    id: 'evt-bunting',
    cat: 'events',
    sub: 'festivals',
    name: 'Bunting',
    line: 'A string of bunting draws across the top in a gentle dip and seven little flags pop on along it, one after another.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pennantry', 'tagline': 'Flags up, the fair is on', 'mark': 'sun', 'bg': '#fff4e2', 'ink': '#3a1a0c', 'accent': '#e2553a', 'homeBg': '#fffaf2', 'homeInk': '#3a1a0c'},
    build: (c) {
      // A quadratic dip from (8,12) through (130,~44) to (252,12).
      (double, double) q(double t) {
        final u = 1 - t;
        return (u * u * 8 + 2 * u * t * 130 + t * t * 252, u * u * 12 + 2 * u * t * 76 + t * t * 12);
      }

      final fills = [c.accent, c.ink, _tint(c, 45)];
      // Each flag `M x−12 y H x+12 L x y+30 Z` (toFixed(1)), its own box
      // (transform-box: fill-box; transform-origin 50% 0).
      Widget flag(int i) {
        final (x, y) = q((i + .5) / 7);
        final l = toFixed(x - 12), r = toFixed(x + 12), cx = toFixed(x), t = toFixed(y), b = toFixed(y + 30);
        return svgFillBox(Rect.fromLTRB(l, t, r, b), [SvgShape.path('M$l ${t}H${r}L$cx ${b}Z', fill: fills[i % 3])], part: 'bt-flag$i', origin: Alignment.topCenter);
      }

      final art = SizedBox(
        width: 260,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('bt-string',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 260, 96), draw: v.draw, shapes: [
                      SvgShape.path('M8 12Q130 76 252 12', stroke: c.ink.withValues(alpha: .55), width: 2.5),
                    ])),
          ),
          for (var i = 0; i < 7; i++) flag(i),
        ]),
      );
      return _col(c, art, pre: 'bt', size: 50, gap: 30);
    },
    intro: (c) => [
      _draw('bt-string', 0, 420, Ease.inOut),
      // Flags pop on as the string passes them: a small swing and a soft spring.
      for (var i = 0; i < 7; i++)
        Tk('bt-flag$i', const [Kf(o: 0, t: Tf(s: .6, rot: -10)), Kf(o: 1, t: Tf(s: 1, rot: 0))], spring: Spring.soft, delay: 90 + i * 55),
      ..._nameIn('bt', 500),
    ],
  ),

  // 2 — Trail Pin --------------------------------------------------------------
  SplashDef(
    id: 'evt-trail-pin',
    cat: 'events',
    sub: 'festivals',
    name: 'Trail Pin',
    line: 'A dotted trail runs across the festival map, a pin drops onto it and the logo blooms open inside the pin.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Trailfair', 'tagline': 'Find your way round the grounds', 'mark': 'star', 'bg': '#eaf3e4', 'ink': '#1d3318', 'accent': '#d8661f', 'homeBg': '#f7faf4', 'homeInk': '#1d3318'},
    build: (c) {
      final art = SizedBox(
        width: 240,
        height: 166,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('tp-trail',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 166), shapes: [
                  SvgShape.path('M10 150C56 158 80 140 120 146S192 134 230 140', stroke: c.ink.withValues(alpha: .42), width: 5, dash: const [0, 11]),
                ])),
          ),
          Positioned(
            left: 90,
            top: 136,
            child: Part('tp-ring',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 60, 20), width: 60, height: 20, shapes: [
                  SvgShape.ellipse(30, 10, 26, 7, stroke: c.accent, width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          Positioned(
            left: 92,
            top: 76,
            child: Part('tp-pin',
                child: SizedBox(
                  width: 56,
                  height: 72,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 56, 72), shapes: [
                        SvgShape.path('M28 70C28 70 4 44 4 27a24 24 0 0 1 48 0c0 17-24 43-24 43z', fill: c.accent),
                      ]),
                    ),
                    Positioned(left: 13, top: 12, child: Part('tp-mark', child: c.mark(size: 30, color: c.bg))),
                  ]),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'tp', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      // The trail is revealed left to right (dots stay dots).
      Tk('tp-trail', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.inOut),
      // The pin drops in from above and lands with a soft spring.
      Tk('tp-pin', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 180),
      Tk('tp-pin', const [Kf(t: Tf(y: -48)), Kf(t: Tf(y: 0))], spring: Spring.soft, delay: 180),
      // One soft ring spreads on the ground where it lands (in, out: one track).
      Tk('tp-ring', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: .6, off: .3, ease: Ease.out), Kf(o: 0, off: 1)], dur: 520, ease: Ease.linear, delay: 330),
      Tk('tp-ring', const [Kf(t: Tf(s: .4)), Kf(t: Tf(s: 1.3))], dur: 520, ease: Ease.out, delay: 330),
      // The logo blooms inside the pin's head.
      Tk('tp-mark', const [Kf(o: 0, t: Tf(s: .4, rot: -30)), Kf(o: 1, t: Tf(s: 1, rot: 0))], spring: Spring.soft, delay: 420),
      ..._nameIn('tp', 520),
    ],
  ),

  // 3 — Tent Peak --------------------------------------------------------------
  SplashDef(
    id: 'evt-tent-peak',
    cat: 'events',
    sub: 'festivals',
    name: 'Tent Peak',
    line: 'A tent outline sketches on against the dusk, fills with warm colour from the ground up and its flag lifts at the top.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Canvasfield', 'tagline': 'Pitch up for the weekend', 'mark': 'sun', 'bg': '#1d2b3a', 'ink': '#fdf1e2', 'accent': '#f2a541', 'homeBg': '#fbf6ee', 'homeInk': '#1d2b3a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 150);
      Widget drawn(String part, SvgShape shape) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [shape])));
      // The flag `M101 8 124 14.5 101 21Z` in its own box (transform-box:
      // fill-box; transform-origin 0 50%).
      const flagBox = Rect.fromLTRB(101, 8, 124, 21);
      final art = SizedBox(
        width: 200,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('tn-fill',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path('M20 140 100 30 180 140Z', fill: c.accent),
                  SvgShape.path('M100 140H84L100 78 116 140Z', fill: c.bg),
                ])),
          ),
          drawn('tn-ground', SvgShape.path('M4 140H196', stroke: c.ink.withValues(alpha: .45), width: 3)),
          drawn('tn-line', SvgShape.path('M20 140 100 30 180 140Z', stroke: c.ink, width: 4.5, cap: StrokeCap.butt)),
          drawn('tn-pole', SvgShape.path('M100 30V8', stroke: c.ink, width: 3.5)),
          svgFillBox(flagBox, [SvgShape.path('M101 8 124 14.5 101 21Z', fill: c.accent)], part: 'tn-flag', origin: Alignment.centerLeft),
        ]),
      );
      return _col(c, art, pre: 'tn', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('tn-ground', 0, 340, Ease.out),
      _draw('tn-line', 60, 480, Ease.inOut),
      // The canvas fills from the ground up.
      Tk('tn-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.out, delay: 380),
      _draw('tn-pole', 460, 160, Ease.out),
      Tk('tn-flag', const [Kf(o: 0, t: Tf(sx: .2)), Kf(o: 1, t: Tf(sx: 1))], spring: Spring.soft, delay: 500),
      ..._nameIn('tn', 540),
    ],
  ),

  // 4 — Petal Drift ------------------------------------------------------------
  SplashDef(
    id: 'evt-petal-drift',
    cat: 'events',
    sub: 'festivals',
    name: 'Petal Drift',
    line: 'The logo appears and eight petals open out of it, drifting upward into a loose crown around it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Blossomgate', 'tagline': 'A festival in full bloom', 'mark': 'spark', 'bg': '#fdf0f3', 'ink': '#3b1424', 'accent': '#c93f70', 'homeBg': '#fffafb', 'homeInk': '#3b1424'},
    build: (c) {
      // 16 × 22, border-radius 50% 50% 50% 50% / 64% 64% 36% 36%.
      final radii = cssEllipticalRadii(16, 22, const [8, 8, 8, 8], const [22 * .64, 22 * .64, 22 * .36, 22 * .36]);
      final art = SizedBox(
        width: 200,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 8; i++)
            Positioned(left: 92, top: 108, child: Part('pd-petal$i', child: _box(16, 22, i.isOdd ? _tint(c, 50) : c.accent, radii))),
          Positioned(left: 62, top: 81, child: Part('pd-mark', child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pd', size: 48, gap: 22);
    },
    intro: (c) {
      // data-dx / data-dy (toFixed(1)) and data-rot (toFixed(0)), as the HTML writes them.
      const rs = [92, 74, 86, 70, 70, 86, 74, 92];
      final petals = [
        for (var i = 0; i < 8; i++)
          () {
            final ang = -168 + i * (156 / 7), rad = ang * math.pi / 180;
            return (toFixed(math.cos(rad) * rs[i]), toFixed(math.sin(rad) * rs[i] - 10), toFixed(ang + 90, 0));
          }(),
      ];
      return [
        _popIn('pd-mark', 0, .88),
        // Each petal leaves the logo's centre and drifts up to its place.
        for (var i = 0; i < 8; i++)
          Tk('pd-petal$i', [
            const Kf(t: Tf(x: 0, y: 0, rot: 0, s: .3)),
            Kf(t: Tf(x: petals[i].$1, y: petals[i].$2, rot: petals[i].$3, s: 1)),
          ], dur: 540, ease: Ease.out, delay: 180 + i * 28),
        for (var i = 0; i < 8; i++)
          Tk('pd-petal$i', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3, ease: Ease.out), Kf(o: .75, off: 1)],
              dur: 540, ease: Ease.linear, delay: 180 + i * 28),
        ..._nameIn('pd', 500),
      ];
    },
  ),

  // 5 — Poster Bands -----------------------------------------------------------
  SplashDef(
    id: 'evt-poster-bands',
    cat: 'events',
    sub: 'festivals',
    name: 'Poster Bands',
    line: 'Three bold colour bands sweep across like a festival poster and, as the last one passes, the logo is left behind.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bandbill', 'tagline': 'The whole bill on one page', 'mark': 'note', 'bg': '#f7efe1', 'ink': '#1f1b3a', 'accent': '#ef5a2f', 'homeBg': '#fcf8f1', 'homeInk': '#1f1b3a'},
    build: (c) {
      final fills = [c.accent, c.ink, cmix(c.accent, .55, c.ink)];
      final art = SizedBox(
        width: 260,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 82, top: 27, child: Part('pb-mark', child: c.mark(size: 96, color: c.ink))),
          for (var i = 0; i < 3; i++)
            Positioned(left: 0, top: i * 50.0, width: 260, height: 50, child: Part('pb-band$i', child: ColoredBox(color: fills[i]))),
        ]),
      );
      return _col(c, art, pre: 'pb', font: 'grotesk', size: 50, gap: 24);
    },
    intro: (c) {
      // Each band wipes on from the left, then off to the right (one clip track).
      final sweep = [
        Kf(clip: ClipInset.pct(0, 1, 0, 0), off: 0, ease: Ease.inOut),
        Kf(clip: ClipInset.pct(0, 0, 0, 0), off: .5, ease: Ease.inOut),
        Kf(clip: ClipInset.pct(0, 0, 0, 1), off: 1),
      ];
      const last = 2 * 90;
      return [
        for (var i = 0; i < 3; i++) Tk('pb-band$i', sweep, dur: 640, ease: Ease.linear, delay: i * 90),
        // The logo follows the last band's trailing edge, so it is uncovered, never shown ahead.
        Tk('pb-mark', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 320, ease: Ease.inOut, delay: last + 320),
        ..._nameIn('pb', 560),
      ];
    },
  ),

  // ===================== CONFERENCES ==========================================

  // 6 — Lanyard ----------------------------------------------------------------
  SplashDef(
    id: 'evt-lanyard',
    cat: 'events',
    sub: 'conference',
    name: 'Lanyard',
    line: 'A lanyard strap draws down to its clip and a badge carrying the logo swings in beneath it and settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Badgeway', 'tagline': 'Your pass to every session', 'mark': 'chat', 'bg': '#eef2f8', 'ink': '#15223a', 'accent': '#3463d4', 'homeBg': '#f8fafd', 'homeInk': '#15223a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 224);
      Widget strap(int i, String d) => Positioned.fill(
          child: Part.builder('ly-strap$i', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 7)])));
      // 116 × 140, transform-origin 58px −6px (the clip, above the badge).
      final badge = Container(
        width: 116,
        height: 140,
        decoration: BoxDecoration(
          color: cmix(c.bg, .25, const Color(0xFFFFFFFF)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [cssShadow(0, 6, 18, cmix(c.ink, .14, transparent))],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 44, top: 10, child: _box(28, 7, cmix(c.ink, .18, transparent), BorderRadius.circular(4))),
          Positioned(left: 32, top: 30, child: c.mark(size: 52, color: c.accent)),
          Positioned(left: 24, top: 98, child: _box(68, 7, cmix(c.ink, .30, transparent), BorderRadius.circular(4))),
          Positioned(left: 36, top: 113, child: _box(44, 6, cmix(c.ink, .16, transparent), BorderRadius.circular(3))),
        ]),
      );
      final art = SizedBox(
        width: 160,
        height: 224,
        child: Stack(clipBehavior: Clip.none, children: [
          strap(0, 'M34 0 76 72'),
          strap(1, 'M126 0 84 72'),
          Positioned.fill(
            child: Part('ly-clip', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(70, 68, 20, 14, rx: 3, fill: c.ink)])),
          ),
          Positioned(left: 22, top: 84, child: Part('ly-badge', origin: const Alignment(0, -6 / 70 - 1), child: badge)),
        ]),
      );
      return _col(c, art, pre: 'ly', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) _draw('ly-strap$i', 0, 340, Ease.out),
      _fadeIn('ly-clip', 260, 200),
      // The badge swings in from one side about the clip and settles level.
      Tk('ly-badge', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 300),
      Tk('ly-badge', const [Kf(t: Tf(rot: 16)), Kf(t: Tf(rot: 0))], spring: Spring.soft, delay: 300),
      ..._nameIn('ly', 450),
    ],
  ),

  // 7 — Agenda Rows ------------------------------------------------------------
  SplashDef(
    id: 'evt-agenda-rows',
    cat: 'events',
    sub: 'conference',
    name: 'Agenda Rows',
    line: 'Four thin timetable rows draw in one after another, one session marked in the accent, then the logo sits above them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Timeslate', 'tagline': 'The whole day, row by row', 'mark': 'globe', 'bg': '#0e1a2b', 'ink': '#e6eefb', 'accent': '#46c2a8', 'homeBg': '#f4f8fb', 'homeInk': '#0e1a2b'},
    build: (c) {
      const rows = [(false, 196.0), (true, 132.0), (false, 172.0), (false, 112.0)];
      // The time chips' inline opacity .35 is the end of their track (0 → .35),
      // so it is not applied a second time here.
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('ar-mark', child: c.mark(size: 54, color: c.accent)),
        const SizedBox(height: 22),
        SizedBox(
          width: 230,
          height: 102,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < rows.length; i++)
              Positioned(
                left: 0,
                top: i * 30.0,
                width: 230,
                height: 12,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 0, top: 3, child: Part('ar-time$i', child: _box(22, 6, c.ink, BorderRadius.circular(3)))),
                  Positioned(
                    left: 34,
                    top: 0,
                    child: Part('ar-bar$i',
                        origin: Alignment.centerLeft,
                        child: _box(rows[i].$2, 12, rows[i].$1 ? c.accent : cmix(c.ink, .24, c.bg), BorderRadius.circular(6))),
                  ),
                ]),
              ),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'ar', font: 'sans', size: 44, gap: 28);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('ar-time$i', const [Kf(o: 0), Kf(o: .35)], dur: 240, ease: Ease.out, delay: i * 70),
      for (var i = 0; i < 4; i++)
        Tk('ar-bar$i', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 380, ease: Ease.inOut, delay: 40 + i * 70),
      _popIn('ar-mark', 380, .9),
      ..._nameIn('ar', 460),
    ],
  ),

  // 8 — Keynote Iris -----------------------------------------------------------
  SplashDef(
    id: 'evt-keynote-iris',
    cat: 'events',
    sub: 'conference',
    name: 'Keynote Iris',
    line: 'A soft round light opens slowly from the centre like a stage coming up, and the logo is waiting in it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Keynotely', 'tagline': 'Take your seat for the talk', 'mark': 'star', 'bg': '#15111f', 'ink': '#f3effa', 'accent': '#ab86f5', 'homeBg': '#f8f6fc', 'homeInk': '#15111f'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      // The halo's inline opacity .4 is the end of its track (0 → .4).
      final art = SizedBox(
        width: 196,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -12,
            top: -12,
            right: -12,
            bottom: -12,
            child: Part('ki-halo',
                child: Builder(
                  builder: (context) => DecoratedBox(
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: cssBorderWidth(context, 1.5))),
                  ),
                )),
          ),
          Positioned.fill(
            child: Part('ki-disc',
                child: ClipOval(
                  child: RadialGlow.circleAt(
                    colors: [cmix(c.accent, .70, white), c.accent, cmix(c.accent, .45, c.bg)],
                    stops: const [0, .48, 1],
                    at: const Offset(.5, .42),
                  ),
                )),
          ),
          Positioned(left: 58, top: 58, child: Part('ki-mark', child: c.mark(size: 80, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'ki', size: 46, gap: 32);
    },
    intro: (c) => [
      // A round mask opens from the centre, its edge softened by a short blur.
      Tk('ki-disc', const [Kf(clip: ClipCircle(Len.pct(0)), blur: 8), Kf(clip: ClipCircle(Len.pct(.5)), blur: 0)], dur: 680, ease: Ease.inOut),
      Tk('ki-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 240),
      Tk('ki-halo', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: .4, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 420),
      ..._nameIn('ki', 450),
    ],
  ),

  // 9 — Hall Grid --------------------------------------------------------------
  SplashDef(
    id: 'evt-hall-grid',
    cat: 'events',
    sub: 'conference',
    name: 'Hall Grid',
    line: 'A dotted floor plan of the expo hall fades in from the middle, booth squares fill the centre and merge into the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Boothmap', 'tagline': 'Every stand, easy to find', 'mark': 'pin', 'bg': '#edf4f0', 'ink': '#132a22', 'accent': '#1d7f5c', 'homeBg': '#f8fbf9', 'homeInk': '#132a22'},
    build: (c) {
      final dot = c.ink.withValues(alpha: .3);
      final art = SizedBox(
        width: 240,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('hg-dots',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 168), shapes: [
                  for (var r = 0; r < 6; r++)
                    for (var k = 0; k < 9; k++) SvgShape.circle(12 + k * 27.0, 14 + r * 28.0, 2.3, fill: dot),
                ])),
          ),
          for (var i = 0; i < 9; i++)
            Positioned(
              left: 83 + (i % 3) * 26.0,
              top: 47 + (i ~/ 3) * 26.0,
              child: Part('hg-cell$i', child: _box(22, 22, _tint(c, i.isOdd ? 40 : 70), BorderRadius.circular(5))),
            ),
          Positioned(
            left: 78,
            top: 42,
            child: Part('hg-tile',
                child: Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(20)),
                  child: c.mark(size: 50, color: c.bg),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'hg', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) => [
      // The floor plan spreads out from the hall's centre.
      Tk('hg-dots', const [Kf(o: 0, clip: ClipCircle(Len.pct(0))), Kf(o: 1, clip: ClipCircle(Len.pct(.75)))], dur: 520, ease: Ease.out),
      // Booth cells pop in, then give way to the tile (one opacity track each).
      for (var i = 0; i < 9; i++)
        Tk('hg-cell$i', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .4),
          Kf(o: 1, t: Tf(s: 1), off: .75, ease: Ease.exit),
          Kf(o: 0, t: Tf(s: .9), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 110 + i * 22),
      Tk('hg-tile', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 400),
      ..._nameIn('hg', 450),
    ],
  ),

  // 10 — Connect Arcs ----------------------------------------------------------
  SplashDef(
    id: 'evt-connect-arcs',
    cat: 'events',
    sub: 'conference',
    name: 'Connect Arcs',
    line: 'The logo appears in a circle and three arcs on each side draw outward from it, like people connecting, and stay.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Meetarc', 'tagline': 'Meet the people worth meeting', 'mark': 'chat', 'bg': '#0b2030', 'ink': '#e9f6ff', 'accent': '#36b9e0', 'homeBg': '#f4fafd', 'homeInk': '#0b2030'},
    build: (c) {
      const cx = 120.0, cy = 80.0, span = 35 * math.pi / 180, vb = Rect.fromLTWH(0, 0, 240, 160);
      const alphas = [1.0, .7, .45];
      // Per radius: the right arc (sweep 1) then the left (sweep 0); x / y
      // toFixed(1) as the HTML writes them. Parts ca-arc0 … ca-arc5 in DOM order.
      final arcs = <Widget>[];
      for (var k = 0; k < 3; k++) {
        final r = [52.0, 72.0, 92.0][k];
        final x = toFixed(r * math.cos(span)), y = toFixed(r * math.sin(span));
        final col = c.accent.withValues(alpha: alphas[k]);
        final ds = ['M${cx + x} ${cy - y}A$r $r 0 0 1 ${cx + x} ${cy + y}', 'M${cx - x} ${cy - y}A$r $r 0 0 0 ${cx - x} ${cy + y}'];
        for (var s = 0; s < 2; s++) {
          arcs.add(Positioned.fill(
            child: Part.builder('ca-arc${2 * k + s}',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(ds[s], stroke: col, width: 4)])),
          ));
        }
      }
      final art = SizedBox(
        width: 240,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          ...arcs,
          Positioned(
            left: 86,
            top: 46,
            child: Part('ca-hub',
                child: Container(
                  width: 68,
                  height: 68,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  child: c.mark(size: 38, color: c.bg),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ca', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      _popIn('ca-hub', 0, .88),
      // Inner arcs first, outer last: the reach spreads out from the logo.
      for (var i = 0; i < 6; i++) _draw('ca-arc$i', 220 + (i ~/ 2) * 110, 360, Ease.out),
      ..._nameIn('ca', 450),
    ],
  ),
];
