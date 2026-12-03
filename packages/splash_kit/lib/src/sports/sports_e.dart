// Sports splashes E (variants/spt-e.js) — cycling (3), team fan app (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Cycling is steady (no bounce, even pacing); fan apps are confident and
// warm. No real crests, kits, scores or chants; club colours come from the
// args; lights come up slowly (no flash) and nothing streaks or blurs by.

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

// ---- Local helpers (the spt-e.js helpers) -------------------------------------

/// spt-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// spt-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// spt-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// spt-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// spt-e.js `calm`: a soft in-out for slow light and steady pulses.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// `col(c, art, {pre, size, gap, after})`: an object, the name (Fraunces,
/// margin-top [gap]) and the tagline (12 px under it), centred on screen;
/// [after] below the tagline. [tagColor] overrides `.sp-tag`'s muted.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28, Widget? after, Color? tagColor}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(tagColor ?? c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

const _black = Color(0xFF000000);

// ---- Chain Line: nine links and their pins -------------------------------------

const _clN = 9, _clW = 26.0, _clStep = 20.0;
const _clVbW = _clStep * (_clN - 1) + _clW; // 186

// ---- Scarf Stripes: the scarf ----------------------------------------------------

const _ssL = 540.0, _ssH = 92.0, _ssSw = 30.0;

// ---- Crest Draw: a generic heater shape -----------------------------------------

const _crD = 'M70 6 128 22v44c0 40-26 66-58 82C38 132 12 106 12 66V22z';

final List<SplashDef> sportsE = [
  // ===================== CYCLING =============================================

  // 1 — Climb Band --------------------------------------------------------------
  SplashDef(
    id: 'spt-climb-band',
    cat: 'sports',
    sub: 'cycling',
    name: 'Climb Band',
    line: 'A wide diagonal band climbs in from the lower left like a road up a hill, and the logo rides up it to the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hillward', 'tagline': 'Every climb, logged', 'mark': 'wave', 'bg': '#f3f6ee', 'ink': '#1c2a18', 'accent': '#4f8f2a', 'homeBg': '#fafcf7', 'homeInk': '#1c2a18'},
    build: (c) {
      // The band: a pale tint of the accent with a thin accent edge on top
      // (the climb), 1120 × 300 centred on the stage's centre (a 0 × 0 box
      // there turned −24°, the band at −560, −150 in it), clipped by the
      // full-screen `.sp-center`.
      final band = Positioned.fill(
        child: ClipRect(
          child: Center(
            child: SizedBox(
              width: 0,
              height: 0,
              child: OverflowBox(
                minWidth: 1120,
                maxWidth: 1120,
                minHeight: 300,
                maxHeight: 300,
                child: Transform.rotate(
                  angle: -24 * math.pi / 180,
                  child: Part(
                    'cb-band',
                    child: Container(
                      width: 1120,
                      height: 300,
                      decoration: BoxDecoration(color: cmix(c.accent, .08, c.bg), border: Border(top: BorderSide(color: c.accent, width: 5))),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return Stack(fit: StackFit.expand, children: [
        band,
        // The muted tagline colour is tuned to the bare background; on the
        // band's tint it takes a step more ink to stay ≥ 4.5:1.
        _col(c, Part('cb-mark', child: c.mark(size: 84, color: c.ink)), pre: 'cb', size: 50, gap: 24, tagColor: cmix(c.ink, .3, c.muted)),
      ]);
    },
    intro: (c) => [
      Tk('cb-band', const [Kf(o: 0, t: Tf(x: -760)), Kf(o: 1, t: Tf())], dur: 640, ease: Ease.out),
      // along(70): translate((−70 × .914).toFixed(1), (70 × .407).toFixed(1))
      // = (−64.0, 28.5) — along the band's own slope.
      _fadeUpAlong('cb-mark', 180, 520),
      ..._nameIn('cb', 460),
    ],
  ),

  // 2 — Cadence -----------------------------------------------------------------
  SplashDef(
    id: 'spt-cadence',
    cat: 'sports',
    sub: 'cycling',
    name: 'Cadence',
    line: 'A thin ring draws round the logo, then the logo pulses twice in an even rhythm, like a steady pedal stroke, and holds.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cranklight', 'tagline': 'Ride at your own rhythm', 'mark': 'wave', 'bg': '#10222e', 'ink': '#eef6fa', 'accent': '#36c2d6', 'homeBg': '#f4f9fb', 'homeInk': '#10222e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // rotate(-90 75 75): the ring starts at 12 o'clock.
          Positioned.fill(
            child: Part.builder('cd-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(75, 75, 70, stroke: c.accent, width: 4, start: -90)])),
          ),
          Positioned(left: 33, top: 33, child: Part('cd-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cd', size: 48, gap: 24);
    },
    intro: (c) => [
      _draw('cd-ring', 0, 460, Ease.out),
      Tk('cd-mark', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 60),
      // Two even beats, 1.00 → 1.06 → 1.00, then hold.
      Tk('cd-mark', const [
        Kf(t: Tf(s: 1), off: 0, ease: _calm),
        Kf(t: Tf(s: 1.06), off: .25, ease: _calm),
        Kf(t: Tf(s: 1), off: .5, ease: _calm),
        Kf(t: Tf(s: 1.06), off: .75, ease: _calm),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 480, ease: Ease.linear, delay: 260),
      ..._nameIn('cd', 520),
    ],
  ),

  // 3 — Chain Line --------------------------------------------------------------
  SplashDef(
    id: 'spt-chain-line',
    cat: 'sports',
    sub: 'cycling',
    name: 'Chain Line',
    line: 'A row of small chain links draws on one after another along a line under the name, left to right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linkroll', 'tagline': 'Rides with your club', 'mark': 'pin', 'bg': '#fbf3e6', 'ink': '#2a1a0e', 'accent': '#c8461a', 'homeBg': '#fefaf4', 'homeInk': '#2a1a0e'},
    build: (c) {
      // Nine links, each a rounded outline overlapping the next by 6 px, with
      // a pin dot at each joint: a plain bike chain seen from the side. No
      // linecap / linejoin: SVG's own butt / miter.
      const vb = Rect.fromLTWH(0, 0, _clVbW, 18);
      final chain = SizedBox(
        width: _clVbW,
        height: 18,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _clN; i++)
            Positioned.fill(
              child: Part.builder('cl-link$i',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.rect(i * _clStep + 2, i.isOdd ? 3 : 2, _clW - 4, i.isOdd ? 12 : 14,
                            rx: i.isOdd ? 6 : 7, stroke: c.accent, width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter),
                      ])),
            ),
          for (var i = 0; i < _clN - 1; i++)
            Positioned.fill(child: Part('cl-pin$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(i * _clStep + _clW - 3, 9, 2, fill: c.ink)]))),
        ]),
      );
      return _col(c, Part('cl-mark', child: c.mark(size: 72, color: c.ink)),
          pre: 'cl', size: 50, gap: 24, after: Padding(padding: const EdgeInsets.only(top: 22), child: chain));
    },
    intro: (c) => [
      Tk('cl-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      for (var i = 0; i < _clN; i++) _draw('cl-link$i', 80 + i * 56, 240, Ease.out),
      for (var i = 0; i < _clN - 1; i++) _fadeIn('cl-pin$i', 220 + i * 56, 160),
      ..._nameIn('cl', 420),
    ],
  ),

  // ===================== TEAM FAN APP ========================================

  // 4 — Colour Curtain ----------------------------------------------------------
  SplashDef(
    id: 'spt-colour-curtain',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Colour Curtain',
    line: 'Two panels in the club\'s colours open out from a seam in the middle, then part to either side to show the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Northstand', 'tagline': 'Matchday, in your pocket', 'mark': 'star', 'bg': '#0b2a1c', 'ink': '#ffffff', 'accent': '#e8c547', 'homeBg': '#f5f8f6', 'homeInk': '#0b2a1c'},
    build: (c) {
      Widget half(String part, Alignment side, Color color) => Positioned.fill(
            child: Align(
              alignment: side,
              child: FractionallySizedBox(widthFactor: .5, heightFactor: 1, child: Part(part, child: ColoredBox(color: color))),
            ),
          );
      return Stack(fit: StackFit.expand, children: [
        _col(c, Part('cc-mark', child: c.mark(size: 92, color: c.accent)), pre: 'cc', size: 48, gap: 26),
        Positioned.fill(
          child: ClipRect(
            child: Stack(fit: StackFit.expand, children: [
              half('cc-l', Alignment.centerLeft, c.accent),
              half('cc-r', Alignment.centerRight, cmix(c.ink, .82, c.bg)),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) => [
      // The colour opens out from the centre seam to the edges…
      Tk('cc-l', [Kf(clip: ClipInset.pct(0, 0, 0, 1)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 300, ease: Ease.out),
      Tk('cc-r', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 300, ease: Ease.out),
      // …then the two panels part, each to its own side (the parting
      // overlaps the opening).
      Tk('cc-l', const [Kf(t: Tf(x: 0)), Kf(t: Tf(xp: -1.01))], dur: 580, ease: Ease.inOut, delay: 220),
      Tk('cc-r', const [Kf(t: Tf(x: 0)), Kf(t: Tf(xp: 1.01))], dur: 580, ease: Ease.inOut, delay: 220),
      Tk('cc-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 360),
      ..._nameIn('cc', 560),
    ],
  ),

  // 5 — Lights Up ---------------------------------------------------------------
  SplashDef(
    id: 'spt-lights-up',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Lights Up',
    line: 'A bank of floodlights comes on one lamp at a time, slowly, and the logo below brightens from dark to full.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Floodline', 'tagline': 'Every match, under the lights', 'mark': 'monogram', 'bg': '#080d1f', 'ink': '#f3f6ff', 'accent': '#a9c8ff', 'homeBg': '#f5f7fc', 'homeInk': '#080d1f'},
    build: (c) {
      final lamp = Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [cssShadow(0, 0, 14, cmix(c.accent, .6, transparent), spread: 2)]),
      );
      final bank = Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
        decoration: BoxDecoration(color: cmix(c.ink, .08, c.bg), borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Part('lu-lamp$i', child: lamp),
          ],
        ]),
      );
      final art = SizedBox(
        width: 200,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          // radial-gradient(closest-side at 50% 42%, accent 30% → transparent),
          // mixed premultiplied as CSS.
          Positioned(
            left: -60,
            top: -40,
            width: 320,
            height: 280,
            child: Part('lu-glow', child: RadialGlow(colors: [cmix(c.accent, .3, transparent), transparent], at: const Offset(.5, .42), premul: true)),
          ),
          // The flex column (align-items: center) from the top.
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('lu-bank', child: bank),
              const SizedBox(height: 36),
              Part('lu-mark', child: c.mark(size: 86, color: c.ink)),
            ]),
          ),
        ]),
      );
      return _col(c, art, pre: 'lu', size: 48, gap: 22);
    },
    intro: (c) => [
      _fadeIn('lu-bank', 0, 300),
      // Each lamp warms up over 360 ms, 90 ms apart: slow, never a flash.
      for (var i = 0; i < 5; i++) Tk('lu-lamp$i', const [Kf(o: 0), Kf(o: 1)], dur: 360, ease: _calm, delay: 60 + i * 90),
      Tk('lu-glow', const [Kf(o: 0), Kf(o: 1)], dur: 760, ease: _calm, delay: 100),
      // The logo: barely there, then up to full over the same slow curve.
      Tk('lu-mark', const [Kf(o: 0, off: 0), Kf(o: .2, off: .18), Kf(o: 1, off: 1)], dur: 760, ease: _calm, delay: 40),
      ..._nameIn('lu', 540),
    ],
  ),

  // 6 — Scarf Stripes -----------------------------------------------------------
  SplashDef(
    id: 'spt-scarf-stripes',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Scarf Stripes',
    line: 'A striped scarf in the club\'s colours sweeps across the screen and out the other side, leaving the logo where it passed.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scarfday', 'tagline': 'Sing with the whole stand', 'mark': 'monogram', 'bg': '#2b0c16', 'ink': '#fff3e6', 'accent': '#f0b43c', 'homeBg': '#fdf8f3', 'homeInk': '#2b0c16'},
    build: (c) {
      // Stripes accent / ink / accent / bg-deep …, with a short fringe at each end.
      final n = (_ssL / _ssSw).ceil();
      final fills = [c.accent, c.ink, c.accent, cmix(c.accent, .45, c.bg)];
      List<SvgShape> fringe(double x0, double dir) => [for (var i = 0; i < 8; i++) SvgShape.path('M$x0 ${8 + i * 11}h${dir * 14}', stroke: c.accent, width: 4)];
      final scarf = SvgPaint(
        viewBox: const Rect.fromLTWH(-16, 0, _ssL + 32, _ssH),
        width: _ssL + 32,
        height: _ssH,
        shapes: [
          ...fringe(0, -1),
          ...fringe(_ssL, 1),
          for (var i = 0; i < n; i++) SvgShape.rect(i * _ssSw, 0, math.min(_ssSw, _ssL - i * _ssSw), _ssH, fill: fills[i % 4]),
        ],
      );
      // The scarf rides inside the logo's box (centred on screen): left
      // 50% − 195 px = 46 − 195 = −149 is the screen's left edge; top
      // 50% − 46 = 0. The phone clips the rest.
      final art = SizedBox(
        width: 92,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 4, top: 4, child: Part('ss-mark', child: c.mark(size: 84, color: c.accent))),
          Positioned(left: -149, top: 0, child: Part('ss-scarf', child: scarf)),
        ]),
      );
      return _col(c, art, pre: 'ss', size: 48, gap: 24);
    },
    intro: (c) {
      const w = 572.0; // the scarf's full width, fringe included
      return [
        Tk('ss-scarf', const [Kf(t: Tf(x: -w)), Kf(t: Tf(x: 400))], dur: 860, ease: Ease.inOut),
        // The logo appears while the scarf covers it, so it is left behind.
        Tk('ss-mark', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 330),
        ..._nameIn('ss', 560),
      ];
    },
  ),

  // 7 — Crest Draw --------------------------------------------------------------
  SplashDef(
    id: 'spt-crest-draw',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Crest Draw',
    line: 'A plain crest outline draws round, fills with the club colour, and the logo draws itself on top of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crestfield', 'tagline': 'Your club, up close', 'mark': 'star', 'bg': '#0d1b3a', 'ink': '#ffffff', 'accent': '#f2c14e', 'homeBg': '#f5f7fb', 'homeInk': '#0d1b3a'},
    build: (c) {
      // A generic heater shape (no real club's crest), the mark in the bg colour.
      // The fill's clip-path box is the path's own box (an SVG element's
      // reference box): x 12…128, y 6…148.
      final art = SizedBox(
        width: 140,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 12,
            top: 6,
            width: 116,
            height: 142,
            child: Part('cr-fill', child: SvgPaint(viewBox: const Rect.fromLTWH(12, 6, 116, 142), shapes: [SvgShape.path(_crD, fill: c.accent)])),
          ),
          Positioned.fill(
            child: Part.builder('cr-line',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 156), draw: v.draw, shapes: [SvgShape.path(_crD, stroke: c.accent, width: 5)])),
          ),
          Positioned(left: 34, top: 30, child: c.markPieces('cr-p', size: 72, color: c.bg)),
        ]),
      );
      return _col(c, art, pre: 'cr', size: 48, gap: 24);
    },
    intro: (c) {
      // `.cr-mark .sp-mark [pathLength]`: each piece that draws on, 60 ms apart.
      final k = c.a.mark;
      final slots = Mark.isImageLogo(k) ? const <int?>[0] : Mark.drawSlots(k);
      return [
        _draw('cr-line', 0, 520, Ease.inOut),
        // Fills from the bottom up, like colour poured into the outline.
        Tk('cr-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 340, ease: Ease.out, delay: 420),
        for (var i = 0; i < slots.length; i++)
          if (slots[i] != null) _draw('cr-p$i', 560 + slots[i]! * 60, 320, Ease.out),
        ..._nameIn('cr', 580),
      ];
    },
  ),

  // 8 — Chant Pop ---------------------------------------------------------------
  SplashDef(
    id: 'spt-chant-pop',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Chant Pop',
    line: 'The logo pops in with a firm overshoot, two short sound arcs open beside it, and the name types out below letter by letter.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Loudend', 'tagline': 'Louder together', 'mark': 'note', 'bg': '#ffd23f', 'ink': '#1a1405', 'accent': '#1d3fbf', 'homeBg': '#fffbea', 'homeInk': '#1a1405'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 30, 80);
      const ds = ['M22 22a26 26 0 0 0 0 36', 'M12 12a40 40 0 0 0 0 56'];
      Widget arcs(int side) => SizedBox(
            width: 30,
            height: 80,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var j = 0; j < 2; j++)
                Positioned.fill(
                  child: Part.builder('cp-arc${side * 2 + j}',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(ds[j], stroke: c.accent, width: 5)])),
                ),
            ]),
          );
      // A 180 × 100 flex row (justify-content: center): the 100 px mark at
      // x 40; the arcs absolute, left −6 and right −6 (x 156, scaleX(−1)).
      final art = SizedBox(
        width: 180,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -6, top: 10, child: arcs(0)),
          Positioned(left: 156, top: 10, child: Transform.flip(flipX: true, child: arcs(1))),
          Positioned(left: 40, top: 0, child: Part('cp-mark', child: c.mark(size: 100, color: c.accent))),
        ]),
      );
      final letters = _cpLetters(c);
      final word = SplashFonts.wordSans(c.ink, size: 46);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 24),
          // data-role="name": zoomed as one piece by engine.js `fitName`.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < letters.length; i++) Part('cp-l$i', child: Line(letters[i], word))])),
          const SizedBox(height: 12),
          Part('cp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _cpLetters(c).length;
      final double step = n > 1 ? math.min(55, 300 / (n - 1)) : 0;
      const start = 400;
      final last = start + step * (n - 1);
      return [
        // Firm pop: 0.6 → 1.07 → 0.99 → 1 (overshoot within 1.08).
        Tk('cp-mark', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.07), off: .5, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: .99), off: .78, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: 1),
        ], dur: 520, ease: Ease.linear),
        for (var i = 0; i < 4; i++) _draw('cp-arc$i', 220 + (i % 2) * 70, 260, Ease.out),
        for (var i = 0; i < n; i++) Tk('cp-l$i', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 140, ease: Ease.out, delay: start + i * step),
        _fadeUp('cp-tag', math.min(680, last + 120), 260, 6),
      ];
    },
  ),

  // 9 — Banner Unfurl -----------------------------------------------------------
  SplashDef(
    id: 'spt-banner-unfurl',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Banner Unfurl',
    line: 'A rod appears and a swallow-tailed banner unrolls down from it, carrying the logo, then sways once to rest.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bannerway', 'tagline': 'Matchday starts here', 'mark': 'shield', 'bg': '#f5efe2', 'ink': '#1b2540', 'accent': '#1f4fa8', 'homeBg': '#fbf8f2', 'homeInk': '#1b2540'},
    build: (c) {
      final cloth = SizedBox(
        width: 140,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 200), shapes: [
              SvgShape.path('M0 0H140V200L70 168 0 200z', fill: c.accent),
              // No linecap: SVG's own butt.
              SvgShape.path('M10 0V184M130 0V184', stroke: c.bg.withValues(alpha: .35), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
            ]),
          ),
          Positioned(left: 30, top: 44, child: c.mark(size: 80, color: c.bg)),
        ]),
      );
      // transform-origin: 92px 6px of the 184 × 208 box.
      final art = Part(
        'bu-sway',
        origin: const Alignment(0, 6 / 104 - 1),
        child: SizedBox(
          width: 184,
          height: 208,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 22, top: 8, child: Part('bu-cloth', child: cloth)),
            Positioned(
              left: 18,
              top: 2,
              child: Part('bu-roll',
                  child: Container(width: 148, height: 14, decoration: BoxDecoration(color: cmix(c.accent, .7, c.ink), borderRadius: BorderRadius.circular(7)))),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Part('bu-rod', child: Container(width: 184, height: 10, decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(5)))),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'bu', size: 48, gap: 26);
    },
    intro: (c) {
      const t = 560, d = 140;
      return [
        Tk('bu-rod', const [Kf(o: 0, t: Tf(sx: .9)), Kf(o: 1, t: Tf(sx: 1))], dur: 280, ease: Ease.out),
        // The cloth is revealed top-down while the roll travels with its edge.
        Tk('bu-cloth', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: t, ease: Ease.out, delay: d),
        Tk('bu-roll', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: 196))], dur: t, ease: Ease.out, delay: d),
        Tk('bu-roll', const [Kf(o: 0, off: 0), Kf(o: 1, off: .12), Kf(o: 1, off: .62, ease: Ease.exit), Kf(o: 0, off: 1)], dur: t + 120, ease: Ease.linear, delay: d - 40),
        // One small sway from the rod, then rest.
        Tk('bu-sway', const [Kf(t: Tf(rot: 0), off: 0, ease: _calm), Kf(t: Tf(rot: 1.6), off: .4, ease: _calm), Kf(t: Tf(rot: 0), off: 1)], dur: 560, ease: Ease.linear, delay: 360),
        ..._nameIn('bu', 560),
      ];
    },
  ),

  // 10 — Tunnel Ring ------------------------------------------------------------
  SplashDef(
    id: 'spt-tunnel-ring',
    cat: 'sports',
    sub: 'fanapp',
    name: 'Tunnel Ring',
    line: 'A dark ring opens outward from the centre like the end of the players\' tunnel, and the logo sharpens in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tunnelside', 'tagline': 'Walk out with your team', 'mark': 'trophy', 'bg': '#1d3b2c', 'ink': '#f2f7f3', 'accent': '#9be3b5', 'homeBg': '#f5faf7', 'homeInk': '#1d3b2c'},
    build: (c) {
      // The ring is centred on the logo (it opens from behind it): 240 px at
      // 46 − 120 = −74; the phone clips it.
      final art = SizedBox(
        width: 92,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -74,
            top: -74,
            child: Part('tn-ring',
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.bg, .38, _black), width: 54)),
                )),
          ),
          Positioned(left: 0, top: 0, child: Part('tn-mark', child: c.mark(size: 92, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'tn', size: 48, gap: 24);
    },
    intro: (c) => [
      // Opens from a small ring to well past the screen's corners.
      Tk('tn-ring', const [Kf(t: Tf(s: .3)), Kf(t: Tf(s: 8))], dur: 900, ease: _calm),
      Tk('tn-ring', const [Kf(o: 0, off: 0), Kf(o: 1, off: .14), Kf(o: 1, off: .7, ease: Ease.exit), Kf(o: 0, off: 1)], dur: 900, ease: Ease.linear),
      Tk('tn-mark', const [Kf(o: 0, t: Tf(s: .94), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 520, ease: Ease.out, delay: 200),
      ..._nameIn('tn', 540),
    ],
  ),
];

/// Climb Band's logo: opacity 0 → 1 and along(70) → none on [Ease.out].
Tk _fadeUpAlong(String part, num delay, int dur) => Tk(part, const [Kf(o: 0, t: Tf(x: -64.0, y: 28.5)), Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

/// Chant Pop's `[...c.a.brand]`: one span per code point, a space as `&nbsp;`.
List<String> _cpLetters(SplashCtx c) => [for (final r in c.a.brand.runes) r == 32 ? ' ' : String.fromCharCode(r)];
