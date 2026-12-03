// Music and audio splashes A (variants/mus-a.js) — music streaming and
// podcasts. Splashes are silent, so the rhythm lives in the motion: staggers
// of 40–80 ms, a little overshoot, then damped to rest. Frame 0 is background
// only, the name lands last and holds still.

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

// ---- Local helpers (the mus-a.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);

/// mus-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// mus-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// mus-a.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// mus-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// mus-a.js `damp`: start → past the rest → a little back → rest (one track).
List<Kf> _damp(Tf from, Tf over, Tf back, Tf to) => [
      Kf(t: from, off: 0, ease: Ease.out),
      Kf(t: over, off: .5, ease: Ease.inOut),
      Kf(t: back, off: .78, ease: Ease.inOut),
      Kf(t: to, off: 1),
    ];

/// mus-a.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// mus-a.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

// ---- Play to pause shapes ---------------------------------------------------

// Play: one triangle cut at x = 40 into two four-point pieces; pause: two
// bars (the left piece overlaps the right by 1 px so no seam shows).
final _ppL0 = ClipPoly.px(const [(10, 2), (41, 19.5), (41, 56.5), (10, 74)]);
final _ppR0 = ClipPoly.px(const [(40, 19), (70, 38), (70, 38), (40, 57)]);
final _ppL1 = ClipPoly.px(const [(12, 4), (32, 4), (32, 72), (12, 72)]);
final _ppR1 = ClipPoly.px(const [(44, 4), (64, 4), (64, 72), (44, 72)]);

// ---- Wave ribbon path ---------------------------------------------------------

/// Eight half-waves across 240 px, amplitude 22.
final String _waveD = () {
  final b = StringBuffer('M0 30');
  for (var i = 0; i < 8; i++) {
    final x = i * 30, y = i.isOdd ? 52 : 8;
    b.write(' Q${x + 15} $y ${x + 30} 30');
  }
  return b.toString();
}();

final List<SplashDef> musicA = [
  // ===================== MUSIC STREAMING ======================================

  // 1 — Bars to Mark -----------------------------------------------------------
  SplashDef(
    id: 'mus-bars-to-mark',
    cat: 'music',
    sub: 'musicstream',
    name: 'Bars to Mark',
    line: 'Five equalizer bars jump up one after another, bounce once and settle level with the logo beside them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hummly', 'tagline': 'Your day, on shuffle', 'mark': 'note', 'bg': '#15111f', 'ink': '#ffffff', 'accent': '#ff7a59', 'homeBg': '#f7f5fb', 'homeInk': '#15111f'},
    build: (c) {
      const hs = [.5, .78, 1.0, .78, .5];
      final art = SizedBox(
        height: 64,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Part('bm-mark', child: SizedBox(width: 64, height: 64, child: c.mark(size: 64, color: c.ink))),
          const SizedBox(width: 22),
          SizedBox(
            height: 64,
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var i = 0; i < hs.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                // Math.round(64 * k): 32, 50, 64, 50, 32.
                Part('bm-bar$i', origin: Alignment.bottomCenter, child: _box(12, jsRound(64 * hs[i]).toDouble(), c.accent, BorderRadius.circular(6))),
              ],
            ]),
          ),
        ]),
      );
      return _col(c, art, pre: 'bm', size: 50);
    },
    intro: (c) {
      const peaks = [1.5, 1.35, 1.22, 1.4, 1.6];
      return [
        // Each bar jumps past its rest, dips under, then sits (60 ms apart).
        for (var i = 0; i < peaks.length; i++)
          Tk('bm-bar$i', [
            const Kf(t: Tf(sy: 0), o: 0, off: 0, ease: Ease.out),
            Kf(t: Tf(sy: peaks[i]), o: 1, off: .42, ease: Ease.inOut),
            const Kf(t: Tf(sy: .86), o: 1, off: .72, ease: Ease.inOut),
            const Kf(t: Tf(sy: 1), o: 1, off: 1),
          ], dur: 520, ease: Ease.linear, delay: 20 + i * 60),
        Moves.scaleIn('bm-mark', 300, from: .9, spring: Spring.soft),
        ..._nameIn('bm', 460),
      ];
    },
  ),

  // 2 — Vinyl Slide ------------------------------------------------------------
  SplashDef(
    id: 'mus-vinyl-slide',
    cat: 'music',
    sub: 'musicstream',
    name: 'Vinyl Slide',
    line: 'A record slides out of its sleeve, turning three quarters, and stops with the logo upright on its label.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sidegroove', 'tagline': 'Albums, front to back', 'mark': 'note', 'bg': '#f3ebdf', 'ink': '#231b15', 'accent': '#d9553a', 'homeBg': '#fbf7f1', 'homeInk': '#231b15'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 140);
      // Sleeve 132, record 128: it stops with its label just clear of the sleeve.
      final art = SizedBox(
        width: 230,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 102,
            top: 2,
            width: 128,
            height: 128,
            child: Part('vs-rec',
                child: Part('vs-spin',
                    child: Stack(clipBehavior: Clip.none, children: [
                      SvgPaint(viewBox: vb, width: 128, height: 128, shapes: [
                        SvgShape.circle(70, 70, 70, fill: c.ink),
                        for (final r in const [62.0, 54.0, 46.0, 38.0]) SvgShape.circle(70, 70, r, stroke: _white, width: 1.2, opacity: .09),
                        SvgShape.circle(70, 70, 27, fill: c.bg),
                      ]),
                      Positioned(left: 48, top: 48, child: c.mark(size: 32, color: c.ink)),
                    ]))),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 132,
            height: 132,
            child: Part('vs-sleeve',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: c.accent, borderRadius: BorderRadius.circular(6), boxShadow: [cssShadow(4, 0, 10, const Color.fromRGBO(0, 0, 0, .18))]))),
                  Positioned(left: 18, bottom: 18, child: _box(46, 6, c.bg.withValues(alpha: c.bg.a * .75), BorderRadius.circular(3))),
                  Positioned(left: 18, bottom: 30, child: _box(28, 6, c.bg.withValues(alpha: c.bg.a * .5), BorderRadius.circular(3))),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'vs', size: 46);
    },
    intro: (c) => [
      Moves.fadeUp('vs-sleeve', 0, 300, 10),
      // The record starts tucked inside the sleeve and slides out right.
      Tk('vs-rec', const [
        Kf(o: 0, t: Tf(x: -98), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -98), off: .12, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 4), off: .8, ease: Ease.inOut),
        Kf(o: 1, t: Tf(x: 0), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 120),
      // Three quarters of a turn, a hair past, back to upright.
      Tk('vs-spin', const [
        Kf(t: Tf(rot: -270), off: 0, ease: Ease.out),
        Kf(t: Tf(rot: 6), off: .78, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 700, ease: Ease.linear, delay: 160),
      ..._nameIn('vs', 520),
    ],
  ),

  // 3 — Cover Grid -------------------------------------------------------------
  SplashDef(
    id: 'mus-cover-grid',
    cat: 'music',
    sub: 'musicstream',
    name: 'Cover Grid',
    line: 'Nine album-cover tiles flip in across a loose grid, then close up into one rounded square with the logo on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tilebeat', 'tagline': 'Every album, one tap away', 'mark': 'note', 'bg': '#0e1a2b', 'ink': '#f4f7ff', 'accent': '#4f8cff', 'homeBg': '#f4f7fd', 'homeInk': '#0e1a2b'},
    build: (c) {
      const shades = [1.0, .72, .86, .64, 1.0, .78, .9, .68, .82];
      const r18 = Radius.circular(18);
      const corner = {
        0: BorderRadius.only(topLeft: r18),
        2: BorderRadius.only(topRight: r18),
        6: BorderRadius.only(bottomLeft: r18),
        8: BorderRadius.only(bottomRight: r18),
      };
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < shades.length; i++)
            Positioned(
              left: (i % 3) * 40.0,
              top: (i ~/ 3) * 40.0,
              width: 40,
              height: 40,
              child: Part('cg-pos$i', child: Part('cg-tile$i', child: _box(40, 40, cmix(c.accent, shades[i], c.bg), corner[i] ?? BorderRadius.zero))),
            ),
          Positioned(left: 26, top: 26, child: Part('cg-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cg', size: 48, gap: 30);
    },
    intro: (c) {
      final out = <Tk>[];
      for (var i = 0; i < 9; i++) {
        final r = i ~/ 3, k = i % 3, d = (r + k) * 45;
        // Flip in on the diagonal, 45 ms apart (the parent's perspective:
        // 300px, written on the tile; same box, so the same origin) …
        out.add(Tk('cg-tile$i', const [Kf(o: 0, t: Tf(persp: 300, rotY: -90)), Kf(o: 1, t: Tf(persp: 300, rotY: 0))], dur: 340, ease: Ease.out, delay: d));
        // … then the gaps close (a tiny overshoot inward, then rest).
        final dx = (k - 1) * 14.0, dy = (r - 1) * 14.0;
        out.add(Tk('cg-pos$i', [
          Kf(t: Tf(x: dx, y: dy), off: 0, ease: Ease.inOut),
          Kf(t: Tf(x: -dx * .08, y: -dy * .08), off: .75, ease: Ease.inOut),
          const Kf(t: Tf(), off: 1),
        ], dur: 420, ease: Ease.linear, delay: 320));
      }
      out.add(Moves.scaleIn('cg-mark', 500, from: .9, spring: Spring.soft));
      out.addAll(_nameIn('cg', 520));
      return out;
    },
  ),

  // 4 — Play to Pause ----------------------------------------------------------
  SplashDef(
    id: 'mus-play-to-pause',
    cat: 'music',
    sub: 'musicstream',
    name: 'Play to Pause',
    line: 'A play triangle splits down the middle and squares off into two pause bars, then the name takes over.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pausa', 'tagline': 'Pick up where you left off', 'mark': 'play', 'bg': '#0c2a24', 'ink': '#effaf5', 'accent': '#5fe3b0', 'homeBg': '#f3faf7', 'homeInk': '#0c2a24'},
    build: (c) {
      final art = Part('pp-icon',
          child: SizedBox(
            width: 76,
            height: 76,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('pp-l', child: ColoredBox(color: c.accent))),
              Positioned.fill(child: Part('pp-r', child: ColoredBox(color: c.accent))),
            ]),
          ));
      return _col(c, art, pre: 'pp', font: 'sans', size: 50, gap: 32);
    },
    intro: (c) => [
      Moves.scaleIn('pp-icon', 0, from: .9, spring: Spring.soft),
      Tk('pp-l', [Kf(clip: _ppL0), Kf(clip: _ppL1)], dur: 360, ease: Ease.inOut, delay: 300),
      Tk('pp-r', [Kf(clip: _ppR0), Kf(clip: _ppR1)], dur: 360, ease: Ease.inOut, delay: 340),
      // A small nod as the bars land (squash, back up).
      Tk('pp-icon', _damp(const Tf(sy: 1), const Tf(sy: .9), const Tf(sy: 1.03), const Tf(sy: 1)), dur: 300, ease: Ease.linear, delay: 640, add: true),
      ..._nameIn('pp', 560),
    ],
  ),

  // 5 — Wave Ribbon ------------------------------------------------------------
  SplashDef(
    id: 'mus-wave-ribbon',
    cat: 'music',
    sub: 'musicstream',
    name: 'Wave Ribbon',
    line: 'One sine line draws across from left to right; its swing dies down until it lies flat as an underline under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Driftwave', 'tagline': 'Sound that carries you', 'mark': 'wave', 'bg': '#101a3a', 'ink': '#f2f4ff', 'accent': '#7fd1ff', 'homeBg': '#f4f6fd', 'homeInk': '#101a3a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 60);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('wr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          SizedBox(
            width: 240,
            height: 4,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                top: -28,
                width: 240,
                height: 60,
                child: Part('wr-wave',
                    child: Part.builder('wr-sine',
                        builder: (_, v) => SvgPaint(viewBox: vb, width: 240, height: 60, draw: v.draw, shapes: [SvgShape.path(_waveD, stroke: c.accent, width: 4)]))),
              ),
              Positioned.fill(child: Part('wr-line', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2))))),
            ]),
          ),
          const SizedBox(height: 12),
          Part('wr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _draw('wr-sine', 0, 520, Ease.inOut),
      // The swing dies down: full, flipped smaller, smaller again, flat.
      Tk('wr-wave', const [
        Kf(t: Tf(sy: 1), o: 1, off: 0, ease: Ease.inOut),
        Kf(t: Tf(sy: 1), o: 1, off: .3, ease: Ease.inOut),
        Kf(t: Tf(sy: -.55), o: 1, off: .55, ease: Ease.inOut),
        Kf(t: Tf(sy: .25), o: 1, off: .78, ease: Ease.inOut),
        Kf(t: Tf(sy: 0), o: 0, off: 1),
      ], dur: 820, ease: Ease.linear, delay: 100),
      Tk('wr-line', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 700),
      _blurIn('wr-word', 520, 380),
      _fadeUp('wr-tag', 640, 300, 6),
    ],
  ),

  // 6 — Shuffle ----------------------------------------------------------------
  SplashDef(
    id: 'mus-shuffle',
    cat: 'music',
    sub: 'musicstream',
    name: 'Shuffle',
    line: 'Two arrows draw across each other in an X, their heads snap on, and the pair settles beside the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mixwell', 'tagline': 'Never the same order twice', 'mark': 'note', 'bg': '#fff4e6', 'ink': '#2a1a0f', 'accent': '#e8590c', 'homeBg': '#fffaf3', 'homeInk': '#2a1a0f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 52, 44);
      SvgShape sw(String d) => SvgShape.path(d, stroke: c.accent, width: 5);
      Widget drawn(String part, String d) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, width: 52, height: 44, draw: v.draw, shapes: [sw(d)])));
      Widget still(String part, String d) => Positioned.fill(child: Part(part, child: SvgPaint(viewBox: vb, width: 52, height: 44, shapes: [sw(d)])));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Part('sh-icon',
                child: SizedBox(
                  width: 52,
                  height: 44,
                  child: Stack(clipBehavior: Clip.none, children: [
                    drawn('sh-a', 'M3 9H12C26 9 24 35 38 35H47'),
                    drawn('sh-b', 'M3 35H12C26 35 24 9 38 9H47'),
                    still('sh-ha', 'M41 29 47 35 41 41'),
                    still('sh-hb', 'M41 3 47 9 41 15'),
                  ]),
                )),
            const SizedBox(width: 16),
            Part('sh-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 46))),
          ]),
          const SizedBox(height: 12),
          Part('sh-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      Tk head(String part, num d) => Tk(part, const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: d);
      return [
        _draw('sh-a', 0, 380, Ease.out),
        _draw('sh-b', 70, 380, Ease.out),
        head('sh-ha', 300),
        head('sh-hb', 360),
        // The icon starts a little right of its place and settles beside the name.
        Tk('sh-icon', _damp(const Tf(x: 40), const Tf(x: 40), const Tf(x: -4), const Tf(x: 0)), dur: 760, ease: Ease.linear, delay: 0),
        Tk('sh-word', const [Kf(o: 0, t: Tf(x: -10), blur: 5), Kf(o: 1, t: Tf(), blur: 0)], dur: 380, ease: Ease.out, delay: 480),
        _fadeUp('sh-tag', 580, 300, 6),
      ];
    },
  ),

  // 7 — Colour Bloom -----------------------------------------------------------
  SplashDef(
    id: 'mus-colour-bloom',
    cat: 'music',
    sub: 'musicstream',
    name: 'Colour Bloom',
    line: 'The now-playing colour spreads out from the centre into a soft disc, and the logo appears in the middle of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowtune', 'tagline': 'Colour to every song', 'mark': 'note', 'bg': '#141018', 'ink': '#fff8ee', 'accent': '#f2a541', 'homeBg': '#fbf8f3', 'homeInk': '#141018'},
    build: (c) {
      // `radial-gradient(circle at 40% 36%, …)` = farthest-corner circle
      // (`RadialGlow.circleAt`): from (80, 72) to the far corner, ≈ 175.45 px.
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned(
            left: -18,
            top: -18,
            right: -18,
            bottom: -18,
            child: Part('cb-halo', child: RadialGlow(colors: [cmix(c.accent, .4, transparent), transparent], premul: true)),
          ),
          Positioned.fill(
            child: Part('cb-disc',
                child: ClipOval(
                    child: RadialGlow.circleAt(colors: [cmix(c.accent, .78, _white), c.accent], stops: const [0, .7], at: const Offset(.4, .36)))),
          ),
          Part('cb-mark', child: c.mark(size: 76, color: c.bg)),
        ]),
      );
      return _col(c, art, pre: 'cb', size: 50, gap: 36);
    },
    intro: (c) => [
      // The disc spreads from a point, a touch past its edge, then back.
      Tk('cb-disc', const [
        Kf(clip: ClipCircle(Len.pct(0)), o: 0, off: 0, ease: Ease.out),
        Kf(clip: ClipCircle(Len.pct(.06)), o: 1, off: .08, ease: Ease.out),
        Kf(clip: ClipCircle(Len.pct(.53)), o: 1, off: .72, ease: Ease.inOut),
        Kf(clip: ClipCircle(Len.pct(.5)), o: 1, off: 1),
      ], dur: 640, ease: Ease.linear),
      Tk('cb-halo', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 700, ease: Ease.linear, delay: 80),
      Tk('cb-mark', const [Kf(o: 0, t: Tf(s: .9, rot: -8)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 320),
      ..._nameIn('cb', 480),
    ],
  ),

  // ===================== PODCASTS =============================================

  // 8 — Mic Wake ---------------------------------------------------------------
  SplashDef(
    id: 'mus-mic-wake',
    cat: 'music',
    sub: 'podcasts',
    name: 'Mic Wake',
    line: 'A microphone’s grille dots light up row by row from the top, a ring draws round it, and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Onair', 'tagline': 'Conversations worth keeping', 'mark': 'wave', 'bg': '#2b1250', 'ink': '#ffffff', 'accent': '#ffb86b', 'homeBg': '#f8f4fd', 'homeInk': '#2b1250'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 152, 152);
      final art = SizedBox(
        width: 152,
        height: 152,
        child: Stack(clipBehavior: Clip.none, children: [
          // No stroke-linecap on the ring: SVG's butt.
          Positioned.fill(
              child: Part.builder('mw-ring',
                  builder: (_, v) =>
                      SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(76, 76, 72, stroke: c.accent, width: 3, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
          Positioned.fill(child: Part('mw-body', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(48, 18, 56, 94, rx: 28, stroke: c.ink, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
          // Five rows of three, r 4 at (62 + k·14, 34 + r·13); each scales
          // about its own centre (transform-box: fill-box).
          for (var i = 0; i < 15; i++)
            Positioned(left: 62 + (i % 3) * 14 - 4.0, top: 34 + (i ~/ 3) * 13 - 4.0, width: 8, height: 8, child: Part('mw-dot$i', child: _dot(8, c.accent))),
          Positioned.fill(child: Part('mw-stand', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M76 112V132M64 134H88', stroke: c.ink, width: 5)]))),
        ]),
      );
      return _col(c, art, pre: 'mw', size: 50);
    },
    intro: (c) => [
      Moves.fadeUp('mw-body', 0, 300, 6),
      _fadeIn('mw-stand', 60, 260),
      // Rows wake top to bottom, 55 ms apart, each with a small pop.
      for (var i = 0; i < 15; i++)
        Tk('mw-dot$i', const [
          Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.25), off: .55, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 120 + (i ~/ 3) * 55),
      _draw('mw-ring', 400, 420, Ease.inOut),
      ..._nameIn('mw', 560),
    ],
  ),

  // 9 — Talk Bubbles -----------------------------------------------------------
  SplashDef(
    id: 'mus-talk-bubbles',
    cat: 'music',
    sub: 'podcasts',
    name: 'Talk Bubbles',
    line: 'Two speech bubbles pop up in turn, like two hosts talking, then slide together and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Backchat', 'tagline': 'Two voices, every morning', 'mark': 'chat', 'bg': '#fdf1ec', 'ink': '#2c1320', 'accent': '#e8436f', 'homeBg': '#fffaf8', 'homeInk': '#2c1320'},
    build: (c) {
      Widget dots(Color col) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 3; i++) ...[if (i > 0) const SizedBox(width: 6), _dot(7, col)],
          ]);
      Widget bubble(Color fill, BorderRadius r) => Container(
            width: 96,
            height: 64,
            decoration: BoxDecoration(color: fill, borderRadius: r),
            alignment: Alignment.center,
            child: dots(c.bg),
          );
      const r24 = Radius.circular(24), r6 = Radius.circular(6);
      final art = SizedBox(
        width: 200,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 96,
            height: 64,
            child: Part('tb-ma',
                child: Part('tb-a',
                    origin: Alignment.bottomLeft, child: bubble(c.accent, const BorderRadius.only(topLeft: r24, topRight: r24, bottomRight: r24, bottomLeft: r6)))),
          ),
          Positioned(
            left: 104,
            top: 40,
            width: 96,
            height: 64,
            child: Part('tb-mb',
                child: Part('tb-b',
                    origin: Alignment.bottomRight, child: bubble(c.ink, const BorderRadius.only(topLeft: r24, topRight: r24, bottomRight: r6, bottomLeft: r24)))),
          ),
          Positioned(left: 58, top: 13, child: Part('tb-mark', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'tb', size: 50, gap: 24);
    },
    intro: (c) {
      Tk pop(String part, num d) => Moves.scaleIn(part, d, from: .6, spring: Spring.pop);
      // The wrapper slides to the middle and shrinks away (one track from 0:
      // hold, then merge); the bubble inside pops, so frame 0 stays empty.
      Tk merge(String part, double dx, double dy) => Tk(part, [
            const Kf(o: 1, t: Tf(), off: 0, ease: Ease.linear),
            const Kf(o: 1, t: Tf(), off: .62, ease: Ease.inOut),
            Kf(o: 0, t: Tf(x: dx, y: dy, s: .5), off: 1),
          ], dur: 740, ease: Ease.linear);
      return [
        pop('tb-a', 0),
        pop('tb-b', 160),
        merge('tb-ma', 52, 23),
        merge('tb-mb', -52, -17),
        Moves.scaleIn('tb-mark', 540, from: .7, spring: Spring.pop),
        ..._nameIn('tb', 580),
      ];
    },
  ),

  // 10 — Episode Bar -----------------------------------------------------------
  SplashDef(
    id: 'mus-episode-bar',
    cat: 'music',
    sub: 'podcasts',
    name: 'Episode Bar',
    line: 'A thin progress bar fills to a marker, the knob lands on it with a small bounce, and the episode length shows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Listenly', 'tagline': 'Shows for the long way home', 'mark': 'wave', 'sale': '42 min', 'bg': '#0f2233', 'ink': '#eef6ff', 'accent': '#ffcf5c', 'homeBg': '#f3f7fb', 'homeInk': '#0f2233'},
    build: (c) {
      const w = 240.0, at = .64;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: w,
            height: 44,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                  right: 0,
                  top: 0,
                  child: Part('eb-len', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, height: 1, color: c.ink), align: TextAlign.left))),
              // Its opacity (.2) comes from its track.
              Positioned(left: 0, right: 0, top: 30, height: 4, child: Part('eb-track', child: _box(w, 4, c.ink, BorderRadius.circular(2)))),
              Positioned(left: 0, width: w * at, top: 30, height: 4, child: Part('eb-fill', origin: Alignment.centerLeft, child: _box(w * at, 4, c.accent, BorderRadius.circular(2)))),
              // Its opacity (.5) comes from its track.
              Positioned(left: w * at - 1, top: 22, width: 2, height: 20, child: Part('eb-tick', child: _box(2, 20, c.ink, BorderRadius.circular(1)))),
              Positioned(left: w * at - 8, top: 24, width: 16, height: 16, child: Part('eb-knob', child: Part('eb-dot', child: _dot(16, c.accent)))),
            ]),
          ),
          const SizedBox(height: 30),
          Part('eb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 12),
          Part('eb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const at = 240 * .64;
      return [
        Tk('eb-track', const [Kf(o: 0), Kf(o: .2)], dur: 240, ease: Ease.out),
        Tk('eb-tick', const [Kf(o: 0), Kf(o: .5)], dur: 240, ease: Ease.out, delay: 40),
        Tk('eb-fill', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 520, ease: Ease.inOut, delay: 100),
        // The knob rides the fill's edge (same curve) …
        Tk('eb-knob', const [Kf(t: Tf(x: -at)), Kf(t: Tf())], dur: 520, ease: Ease.inOut, delay: 100),
        Tk('eb-dot', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 100),
        // … and gives one small bounce as it lands on the marker.
        Tk('eb-dot', _damp(const Tf(s: 1), const Tf(s: 1.35), const Tf(s: .94), const Tf(s: 1)), dur: 340, ease: Ease.linear, delay: 560),
        _fadeUp('eb-len', 520, 280, 6),
        ..._nameIn('eb', 560),
      ];
    },
  ),
];
