// Music and audio splashes E (variants/mus-e.js) — concerts and beats &
// recording. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Silent; beats & recording are a maker's tools: crisp, rhythmic staggers of
// 40–80 ms, always settling, no strobe, every pattern fixed (no randomness).
// Every object is drawn flat in the args colours.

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

// ---- Local helpers (the mus-e.js helpers) ---------------------------------------

/// mus-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// mus-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// mus-e.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) {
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

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 80, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// A 5 × 7 block letter (rows of five cells) for the piano roll.
const Map<String, List<String>> _glyphs = {
  'A': ['01110', '10001', '10001', '11111', '10001', '10001', '10001'],
  'B': ['11110', '10001', '10001', '11110', '10001', '10001', '11110'],
  'C': ['01111', '10000', '10000', '10000', '10000', '10000', '01111'],
  'D': ['11110', '10001', '10001', '10001', '10001', '10001', '11110'],
  'E': ['11111', '10000', '10000', '11110', '10000', '10000', '11111'],
  'F': ['11111', '10000', '10000', '11110', '10000', '10000', '10000'],
  'G': ['01111', '10000', '10000', '10011', '10001', '10001', '01111'],
  'H': ['10001', '10001', '10001', '11111', '10001', '10001', '10001'],
  'I': ['11111', '00100', '00100', '00100', '00100', '00100', '11111'],
  'J': ['00111', '00010', '00010', '00010', '00010', '10010', '01100'],
  'K': ['10001', '10010', '10100', '11000', '10100', '10010', '10001'],
  'L': ['10000', '10000', '10000', '10000', '10000', '10000', '11111'],
  'M': ['10001', '11011', '10101', '10101', '10001', '10001', '10001'],
  'N': ['10001', '11001', '10101', '10011', '10001', '10001', '10001'],
  'O': ['01110', '10001', '10001', '10001', '10001', '10001', '01110'],
  'P': ['11110', '10001', '10001', '11110', '10000', '10000', '10000'],
  'Q': ['01110', '10001', '10001', '10001', '10101', '10010', '01101'],
  'R': ['11110', '10001', '10001', '11110', '10100', '10010', '10001'],
  'S': ['01111', '10000', '10000', '01110', '00001', '00001', '11110'],
  'T': ['11111', '00100', '00100', '00100', '00100', '00100', '00100'],
  'U': ['10001', '10001', '10001', '10001', '10001', '10001', '01110'],
  'V': ['10001', '10001', '10001', '10001', '10001', '01010', '00100'],
  'W': ['10001', '10001', '10001', '10101', '10101', '10101', '01010'],
  'X': ['10001', '10001', '01010', '00100', '01010', '10001', '10001'],
  'Y': ['10001', '10001', '01010', '00100', '00100', '00100', '00100'],
  'Z': ['11111', '00001', '00010', '00100', '01000', '10000', '11111'],
};

/// `glyph(brand)`: the rows for the brand's first letter (O when it has none).
List<String> _glyph(String brand) {
  final t = brand.trim();
  final ch = (t.isEmpty ? 'S' : t.substring(0, 1)).toUpperCase();
  return _glyphs[ch] ?? _glyphs['O']!;
}

/// One piano-roll note: a run of filled cells in row [y], from column [x]
/// (already shifted by one, as the HTML), [w] cells long.
typedef _Note = ({int x, int y, int w});

/// Each run of filled cells in a row becomes one note block.
List<_Note> _notes(String brand) {
  final notes = <_Note>[];
  final rows = _glyph(brand);
  for (var y = 0; y < rows.length; y++) {
    final r = rows[y];
    var x = 0;
    while (x < 5) {
      if (r[x] == '1') {
        var e = x;
        while (e < 5 && r[e] == '1') {
          e++;
        }
        notes.add((x: x + 1, y: y, w: e - x));
        x = e;
      } else {
        x++;
      }
    }
  }
  return notes;
}

/// Date Tiles: the show date, split into up to three tiles ("Fri 14 Nov",
/// "Fri · 9 pm").
List<String> _tiles(SplashCtx c) {
  final parts = (c.a.sale ?? '').split(RegExp(r'[\s·,]+')).where((s) => s.isNotEmpty).toList();
  if (parts.length > 3) return [parts[0], parts[1], parts.sublist(2).join(' ')];
  return parts.isNotEmpty ? parts : const ['Tonight'];
}

// ---- Crowd Hands geometry -------------------------------------------------------

const _handHeights = [78.0, 92.0, 70.0, 100.0, 84.0, 96.0, 74.0, 90.0, 80.0];

/// One raised hand: forearm, palm, four fingers and a thumb, each its own
/// shape (`fill-opacity` is per shape, so overlaps show darker as in SVG).
/// `translate(x, 120 − h)`, then for [flip] `scale(-1 1) translate(-30 0)`.
List<SvgShape> _hand(double x, double h, bool flip, Color fill) {
  final at = SvgXf(x: x, y: 120 - h, sx: flip ? -1 : 1);
  final g = flip ? at.nest(const SvgXf(x: -30)) : at;
  Path rr(double rx, double ry, double w, double hh, double r) => Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(rx, ry, w, hh), Radius.circular(r)));
  return [
    SvgShape.fromPath(rr(9, 34, 13, h - 20, 6), fill: fill, xf: g),
    SvgShape.fromPath(rr(5, 20, 21, 22, 8), fill: fill, xf: g),
    SvgShape.fromPath(rr(5, 4, 5, 22, 2.5), fill: fill, xf: g),
    SvgShape.fromPath(rr(10.5, 0, 5, 24, 2.5), fill: fill, xf: g),
    SvgShape.fromPath(rr(16, 1, 5, 23, 2.5), fill: fill, xf: g),
    SvgShape.fromPath(rr(21.5, 6, 4.5, 19, 2.25), fill: fill, xf: g),
    // The thumb: `rotate(-28 2 30)` inside the hand's group.
    SvgShape.fromPath(rr(-1, 22, 5, 14, 2.5), fill: fill, xf: g.nest(const SvgXf.rotate(-28, 2, 30))),
  ];
}

// ---- Step Sequencer geometry ----------------------------------------------------

const double _ssW = 16, _ssH = 44, _ssGap = 4, _ssGG = 10;
const _ssActive = [0, 3, 5, 7, 8, 10, 12, 15]; // a fixed groove, mirrored about the bar
double _ssX(int i) => i * (_ssW + _ssGap) + (i ~/ 4) * (_ssGG - _ssGap);
final double _ssRW = _ssX(15) + _ssW; // 334

// ---- Live Wave geometry ---------------------------------------------------------

/// A fixed voice-like envelope (no randomness): bar heights in px.
const _env = [8, 14, 22, 30, 18, 40, 56, 34, 62, 48, 26, 70, 52, 30, 44, 64, 38, 20, 46, 60, 28, 16, 36, 54, 42, 24, 12, 30, 50, 34, 18, 10];
const double _lwBW = 5, _lwBG = 4;
const double _lwW = 284; // env.length (32) × (BW + BG) − BG

List<SvgShape> _lwBars(Color fill) => [
      for (var i = 0; i < _env.length; i++) SvgShape.rect(i * (_lwBW + _lwBG), 40 - _env[i] / 2, _lwBW, _env[i].toDouble(), rx: 2.5, fill: fill),
    ];

final List<SplashDef> musicE = [
  // ===================== CONCERTS =============================================

  // 1 — Date Tiles -------------------------------------------------------------
  SplashDef(
    id: 'mus-date-tiles',
    cat: 'music',
    sub: 'concerts',
    name: 'Date Tiles',
    line: 'Three calendar tiles flip down one after another to show the date of the show, then the name lands under them.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Nightbill',
      'tagline': 'Tickets for tonight',
      'mark': 'pin',
      'sale': 'Fri 14 Nov',
      'bg': '#1b1035',
      'ink': '#fff4e6',
      'accent': '#ffb547',
      'homeBg': '#fbf7f0',
      'homeInk': '#1b1035',
    },
    build: (c) {
      final tiles = _tiles(c);
      Widget peg() => _box(6, 14, c.bg, BorderRadius.circular(3));
      Widget tile(String t, int i) {
        final face = ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minWidth: 84),
            height: 96,
            color: cmix(c.ink, .1, c.bg),
            child: Stack(clipBehavior: Clip.none, fit: StackFit.passthrough, children: [
              Positioned(left: 0, right: 0, top: 0, height: 20, child: ColoredBox(color: c.accent)),
              Positioned(left: 22, top: -5, child: peg()),
              Positioned(right: 22, top: -5, child: peg()),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                child: SizedBox(
                  height: 76,
                  child: Center(
                    widthFactor: 1,
                    child: Line(t, SplashFonts.grotesk(size: i == 1 && tiles.length == 3 ? 36 : 26, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.01), upper: true),
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, top: 58, height: 1, child: Opacity(opacity: .5, child: ColoredBox(color: c.bg))),
            ]),
          ),
        );
        // transform-origin 50% 0, backface-visibility hidden.
        return Part.builder('dt-t$i', origin: Alignment.topCenter, builder: (_, v) => Backface(t: v.t, child: face));
      }

      // The row's own `perspective: 600px` (origin its centre) over each
      // tile's `perspective(600px) rotateX(…)`.
      final art = Perspective(
        depth: 600,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < tiles.length; i++) ...[if (i > 0) const SizedBox(width: 10), tile(tiles[i], i)],
        ]),
      );
      return _col(c, art, pre: 'dt', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < _tiles(c).length; i++)
        Tk('dt-t$i', const [
          Kf(o: 0, t: Tf(persp: 600, rotX: -92), off: 0),
          Kf(o: 1, t: Tf(persp: 600, rotX: -60), off: .2),
          Kf(o: 1, t: Tf(persp: 600, rotX: 0), off: 1),
        ], dur: 440, ease: Ease.out, delay: 20 + i * 80),
      ..._nameIn('dt', 440),
    ],
  ),

  // 2 — Crowd Hands ------------------------------------------------------------
  SplashDef(
    id: 'mus-crowd-hands',
    cat: 'music',
    sub: 'concerts',
    name: 'Crowd Hands',
    line: 'A row of raised hands rises from below in one wave, left to right, under a warm stage glow; the name lands above the crowd.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Roarline',
      'tagline': 'Front row, every night',
      'mark': 'pin',
      'bg': '#140c1f',
      'ink': '#ffffff',
      'accent': '#ff5fa2',
      'homeBg': '#faf6fb',
      'homeInk': '#140c1f',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 316, 150);
      final art = SizedBox(
        width: 316,
        height: 150,
        // clip-path: inset(-40px -8px 0 -8px)
        child: ShapeClip(
          const ClipInset(Len(-40), Len(-8), Len(0), Len(-8)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 28,
              right: 28,
              top: 0,
              height: 150,
              child: Part('ch-glow',
                  child: ClipRRect(
                    // border-radius: 50% 50% 0 0 on 260 × 150.
                    borderRadius: const BorderRadius.only(topLeft: Radius.elliptical(130, 75), topRight: Radius.elliptical(130, 75)),
                    child: RadialGlow(
                      colors: [c.accent.withValues(alpha: .55), c.accent.withValues(alpha: 0)],
                      stops: const [0, .72],
                      size: const Size(.6, .8),
                      at: const Offset(.5, 1),
                      premul: true,
                    ),
                  )),
            ),
            for (var i = 0; i < _handHeights.length; i++)
              Positioned(
                left: 0,
                top: 30,
                width: 316,
                height: 150,
                child: Part('ch-h$i',
                    child: SvgPaint(
                      shapes: _hand(8 + i * 33.0, _handHeights[i], i.isOdd, c.ink.withValues(alpha: i.isOdd ? .62 : .9)),
                      viewBox: vb,
                      width: 316,
                      height: 150,
                    )),
              ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ch', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('ch-glow', 0, 520),
      for (var i = 0; i < _handHeights.length; i++) Tk('ch-h$i', const [Kf(t: Tf(y: 130)), Kf(t: Tf())], dur: 460, ease: Ease.out, delay: 40 + i * 45),
      ..._nameIn('ch', 500),
    ],
  ),

  // ===================== BEATS & RECORDING ====================================

  // 3 — Pad Grid ---------------------------------------------------------------
  SplashDef(
    id: 'mus-pad-grid',
    cat: 'music',
    sub: 'studio',
    name: 'Pad Grid',
    line: 'A 4 × 4 pad grid lights in a short fixed pattern — one chase round the edge — and ends on the four centre pads, which carry the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Padhouse',
      'tagline': 'Beats at your fingertips',
      'mark': 'monogram',
      'bg': '#16161b',
      'ink': '#f3f1ec',
      'accent': '#ff7a3d',
      'homeBg': '#f6f4f0',
      'homeInk': '#16161b',
    },
    build: (c) {
      const p = 50.0, g = 8.0, w = 4 * p + 3 * g, m = 2 * p + g;
      final r10 = BorderRadius.circular(10);
      final art = SizedBox(
        width: w,
        height: w,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 16; i++)
            Positioned(
              left: (i % 4) * (p + g),
              top: (i ~/ 4) * (p + g),
              width: p,
              height: p,
              child: Stack(children: [
                Positioned.fill(child: Part('pg-b$i', child: _box(p, p, cmix(c.ink, .12, c.bg), r10))),
                Positioned.fill(child: Part('pg-l$i', child: _box(p, p, c.accent, r10))),
              ]),
            ),
          Positioned(left: p + g, top: p + g, width: m, height: m, child: Part('pg-plate', child: _box(m, m, c.accent, BorderRadius.circular(12)))),
          Positioned(left: p + g, top: p + g, width: m, height: m, child: Part('pg-mark', child: Center(child: c.mark(size: 76, color: c.bg)))),
        ]),
      );
      return _col(c, art, pre: 'pg', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      // Fixed pattern: a chase round the edge, 40 ms a pad, then the centre four.
      const ring = [0, 1, 2, 3, 7, 11, 15, 14, 13, 12, 8, 4];
      return [
        for (var i = 0; i < 16; i++) _fadeIn('pg-b$i', (i % 4 + i ~/ 4) * 15, 220),
        for (var i = 0; i < 16; i++)
          if (!ring.contains(i))
            Tk('pg-l$i', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 600)
          else
            // A tap: lights fast, then fades back to the dim pad.
            Tk('pg-l$i', const [
              Kf(o: 0, t: Tf(s: .92), off: 0, ease: Ease.out),
              Kf(o: .9, t: Tf(s: 1), off: .25, ease: Ease.out),
              Kf(o: 0, t: Tf(s: 1), off: 1),
            ], dur: 300, ease: Ease.linear, delay: 100 + ring.indexOf(i) * 40),
        // The four centre pads merge into one pad that carries the logo.
        Tk('pg-plate', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 680),
        Tk('pg-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 700),
        ..._nameIn('pg', 560),
      ];
    },
  ),

  // 4 — Step Sequencer ---------------------------------------------------------
  SplashDef(
    id: 'mus-step-sequencer',
    cat: 'music',
    sub: 'studio',
    name: 'Step Sequencer',
    line: 'A playhead runs once across sixteen steps; each active step pops as it passes, the tempo shows above, and the name lands.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Stepgrid',
      'tagline': 'Sixteen steps to a groove',
      'mark': 'monogram',
      'sale': '90 BPM',
      'bg': '#f2efe8',
      'ink': '#1b1b1f',
      'accent': '#e5482a',
      'homeBg': '#fbfaf7',
      'homeInk': '#1b1b1f',
    },
    build: (c) {
      final r5 = BorderRadius.circular(5);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        // Its own `opacity: .75` is overridden by the fadeIn track (fill
        // both), so it never shows: the track's 0 → 1 is all there is.
        Part('ss-bpm', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 14, weight: FontWeight.w600, color: c.ink, height: 1, ls: .06))),
        const SizedBox(height: 14),
        SizedBox(
          width: _ssRW,
          height: _ssH,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 16; i++)
              Positioned(
                left: _ssX(i),
                top: 0,
                width: _ssW,
                height: _ssH,
                child: Stack(children: [
                  Positioned.fill(child: Part('ss-b$i', child: _box(_ssW, _ssH, c.ink, r5))),
                  if (_ssActive.contains(i)) Positioned.fill(child: Part('ss-on$i', child: _box(_ssW, _ssH, c.accent, r5))),
                ]),
              ),
            Positioned(left: -4, top: -8, width: 3, height: _ssH + 16, child: Part('ss-head', child: _box(3, _ssH + 16, c.ink, BorderRadius.circular(2)))),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'ss', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) {
      const t0 = 120, run = 560; // the playhead's constant-speed pass
      final rw = _ssRW + 4;
      double at(int i) => t0 + ((_ssX(i) + _ssW / 2) / rw) * run;
      return [
        for (var i = 0; i < 16; i++)
          Tk('ss-b$i', [const Kf(o: 0, t: Tf(sy: .6)), Kf(o: i % 4 != 0 ? .12 : .2, t: const Tf(sy: 1))], dur: 260, ease: Ease.out, delay: (i ~/ 4) * 40),
        // fadeIn over the element's own .75: the track ends at 1, as in the HTML.
        _fadeIn('ss-bpm', 60, 280),
        Tk('ss-head', [
          const Kf(o: 0, t: Tf(x: 0), off: 0),
          Kf(o: 1, t: Tf(x: rw * .06), off: .06),
          Kf(o: 1, t: Tf(x: rw * .9), off: .9),
          Kf(o: 0, t: Tf(x: rw), off: 1),
        ], dur: run, ease: Ease.linear, delay: t0),
        for (final i in _ssActive) Moves.scaleIn('ss-on$i', at(i), from: .6, spring: Spring.snappy),
        ..._nameIn('ss', 560),
      ];
    },
  ),

  // 5 — Cassette ---------------------------------------------------------------
  SplashDef(
    id: 'mus-cassette',
    cat: 'music',
    sub: 'studio',
    name: 'Cassette',
    line: 'A cassette sets down; its two reels turn, tape winds from the left spool to the right one, and both come to a stop.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Tapedeck',
      'tagline': 'Record the rough take',
      'mark': 'monogram',
      'bg': '#efe6d6',
      'ink': '#2a211b',
      'accent': '#d9633a',
      'homeBg': '#faf6ef',
      'homeInk': '#2a211b',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 252, 160);
      const box = Size(252, 160);
      final tapeC = cmix(c.accent, .35, c.ink);
      Widget layer(List<SvgShape> shapes) => SvgPaint(shapes: shapes, viewBox: vb, width: 252, height: 160);
      List<SvgShape> reel(double cx) => [
            SvgShape.circle(cx, 70, 13.5, fill: c.bg, stroke: c.ink, width: 2),
            SvgShape.path('M$cx 58v6M$cx 76v6M${toFixed(cx - 10.4)} 64l5.2 3M${toFixed(cx + 5.2)} 73l5.2 3M${toFixed(cx - 10.4)} 76l5.2-3M${toFixed(cx + 5.2)} 67l5.2-3',
                stroke: c.ink, width: 4),
            SvgShape.circle(cx, 70, 5, fill: c.ink),
          ];
      Widget spun(String part, double cx, List<SvgShape> shapes) =>
          Positioned.fill(child: Part(part, origin: svgOrigin(box, vb, cx, 70), child: layer(shapes)));
      final art = Part('cs-art',
          child: SizedBox(
            width: 252,
            height: 160,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: layer([
                  SvgShape.rect(2, 2, 248, 156, rx: 14, fill: c.ink),
                  SvgShape.rect(18, 16, 216, 94, rx: 8, fill: c.accent),
                  SvgShape.rect(18, 16, 216, 16, fill: c.ink.withValues(alpha: .14)),
                  SvgShape.rect(60, 48, 132, 44, rx: 22, fill: c.bg),
                  SvgShape.path('M70 158 82 128h88l12 30', fill: c.bg.withValues(alpha: .16)),
                  SvgShape.circle(98, 146, 4, fill: c.bg.withValues(alpha: .4)),
                  SvgShape.circle(154, 146, 4, fill: c.bg.withValues(alpha: .4)),
                ]),
              ),
              // clip-path: inset(48px 60px 68px 60px round 22px) — the window.
              Positioned.fill(
                child: ShapeClip(
                  const ClipInset(Len(48), Len(60), Len(68), Len(60), radius: 22),
                  child: Stack(children: [
                    spun('cs-tapeL', 82, [SvgShape.circle(82, 70, 22, fill: tapeC)]),
                    spun('cs-tapeR', 170, [SvgShape.circle(170, 70, 22, fill: tapeC)]),
                    Positioned.fill(
                      child: Part.builder('cs-tape',
                          builder: (_, v) => layer([SvgShape.path('M84 89H168', stroke: tapeC, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: const [6, 6], dashOffset: v.v ?? 0)])),
                    ),
                    spun('cs-reelL', 82, reel(82)),
                    spun('cs-reelR', 170, reel(170)),
                  ]),
                ),
              ),
            ]),
          ));
      return _col(c, art, pre: 'cs', size: 48, gap: 30);
    },
    intro: (c) {
      const turn = Cubic(.3, .6, .35, 1); // spins up quickly, winds down to a stop
      return [
        Tk('cs-art', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        Tk('cs-reelL', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 540))], dur: 760, ease: turn, delay: 120),
        Tk('cs-reelR', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 540))], dur: 760, ease: turn, delay: 120),
        // The tape pack shrinks on the left spool and grows on the right.
        Tk('cs-tapeL', const [Kf(t: Tf(s: 1.15)), Kf(t: Tf(s: .8))], dur: 760, ease: turn, delay: 120),
        Tk('cs-tapeR', const [Kf(t: Tf(s: .8)), Kf(t: Tf(s: 1.15))], dur: 760, ease: turn, delay: 120),
        Moves.dashMove('cs-tape', 0, -48, 120, 760, turn),
        ..._nameIn('cs', 480),
      ];
    },
  ),

  // 6 — Record Dot -------------------------------------------------------------
  SplashDef(
    id: 'mus-record-dot',
    cat: 'music',
    sub: 'studio',
    name: 'Record Dot',
    line: 'A red record dot fades in, one ring ripples out from it, and a timer under it reads 00:00; the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Takeone',
      'tagline': 'Hit record, keep the take',
      'mark': 'monogram',
      'bg': '#101012',
      'ink': '#f5f5f2',
      'accent': '#ff3b3b',
      'homeBg': '#f7f7f5',
      'homeInk': '#101012',
    },
    build: (c) {
      const tab = [FontFeature.tabularFigures()];
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 132,
          height: 132,
          child: Stack(alignment: Alignment.center, children: [
            Positioned.fill(
              child: Part('rd-ring',
                  child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
            ),
            Positioned.fill(
              left: 14,
              top: 14,
              right: 14,
              bottom: 14,
              child: Part('rd-rim',
                  child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.ink, .22, c.bg), width: 3)))),
            ),
            Part('rd-dot', child: SizedBox(width: 76, height: 76, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
          ]),
        ),
        const SizedBox(height: 18),
        Part('rd-time',
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              // `vertical-align: 3px`: raised 3 px off the baseline.
              Transform.translate(
                offset: const Offset(0, -3),
                child: Line('REC', SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.accent, height: 1, ls: .12).copyWith(fontFeatures: tab)),
              ),
              const SizedBox(width: 10),
              Line('00:00', SplashFonts.grotesk(size: 22, weight: FontWeight.w600, color: c.ink, height: 1, ls: .08).copyWith(fontFeatures: tab)),
            ])),
      ]);
      return _col(c, art, pre: 'rd', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('rd-rim', 0, 300),
      Tk('rd-dot', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 60),
      // One ripple, once: leaves the dot and fades (≤ 40 % opacity).
      Tk('rd-ring', const [
        Kf(o: 0, t: Tf(s: .6), off: 0),
        Kf(o: .4, t: Tf(s: .75), off: .15),
        Kf(o: 0, t: Tf(s: 1.5), off: 1),
      ], dur: 620, ease: Ease.out, delay: 260),
      _fadeUp('rd-time', 340, 300, 6),
      ..._nameIn('rd', 480),
    ],
  ),

  // 7 — Metronome --------------------------------------------------------------
  SplashDef(
    id: 'mus-metronome',
    cat: 'music',
    sub: 'studio',
    name: 'Metronome',
    line: 'A metronome arm swings out for two ticks, each lighting a mark on its side, then damps and stops upright at the centre.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Steadytime',
      'tagline': 'Practise in time',
      'mark': 'monogram',
      'bg': '#f4efe6',
      'ink': '#23201c',
      'accent': '#c2572e',
      'homeBg': '#fbf8f3',
      'homeInk': '#23201c',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 180);
      Widget layer(List<SvgShape> shapes) => Positioned.fill(child: SvgPaint(shapes: shapes, viewBox: vb, width: 160, height: 180));
      final mark = c.bg.withValues(alpha: .35);
      final art = Part('mt-art',
          child: SizedBox(
            width: 160,
            height: 180,
            child: Stack(clipBehavior: Clip.none, children: [
              layer([
                SvgShape.path('M58 8h44l38 168H20z', fill: c.ink),
                SvgShape.path('M64 22h32l26 118H38z', fill: c.bg.withValues(alpha: .14)),
                for (final y in const [36.0, 52.0, 68.0, 84.0, 100.0]) SvgShape.rect(76, y, 8, 2.5, rx: 1, fill: mark),
              ]),
              Positioned.fill(child: Part('mt-tickL', child: SvgPaint(shapes: [SvgShape.rect(34, 148, 18, 5, rx: 2.5, fill: c.accent)], viewBox: vb, width: 160, height: 180))),
              Positioned.fill(child: Part('mt-tickR', child: SvgPaint(shapes: [SvgShape.rect(108, 148, 18, 5, rx: 2.5, fill: c.accent)], viewBox: vb, width: 160, height: 180))),
              layer([SvgShape.rect(20, 158, 120, 18, rx: 4, fill: c.ink)]),
              // transform-origin: 80px 150px.
              Positioned.fill(
                child: Part('mt-arm',
                    origin: const Alignment(0, 150 / 180 * 2 - 1),
                    child: SvgPaint(shapes: [
                      SvgShape.rect(77.5, 18, 5, 134, rx: 2.5, fill: c.accent),
                      SvgShape.rect(69, 54, 22, 16, rx: 4, fill: c.accent),
                      SvgShape.circle(80, 150, 6, fill: c.accent),
                    ], viewBox: vb, width: 160, height: 180)),
              ),
            ]),
          ));
      return _col(c, art, pre: 'mt', size: 46, gap: 28);
    },
    intro: (c) {
      const sw = Ease.inOut, st = Cubic(.45, 0, .25, 1);
      // A side mark: fades in dim, lights as the arm reaches it, settles dim.
      List<Kf> tick(double o) => [
            const Kf(o: 0, off: 0, ease: Ease.out),
            const Kf(o: .22, off: .12),
            Kf(o: .22, off: o, ease: Ease.out),
            Kf(o: 1, off: o + .04, ease: Ease.out),
            Kf(o: .22, off: o + .3),
            const Kf(o: .22, off: 1),
          ];
      return [
        Tk('mt-art', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        // Tick left, tick right, then damp to rest upright.
        Tk('mt-arm', const [
          Kf(t: Tf(rot: 0), off: 0, ease: Ease.out),
          Kf(t: Tf(rot: -26), off: .22, ease: sw),
          Kf(t: Tf(rot: 26), off: .56, ease: st),
          Kf(t: Tf(rot: -8), off: .8, ease: st),
          Kf(t: Tf(rot: 0), off: 1),
        ], dur: 760, ease: Ease.linear, delay: 80),
        Tk('mt-tickL', tick(.2), dur: 760, ease: Ease.linear, delay: 80),
        Tk('mt-tickR', tick(.54), dur: 760, ease: Ease.linear, delay: 80),
        ..._nameIn('mt', 540),
      ];
    },
  ),

  // 8 — Live Wave --------------------------------------------------------------
  SplashDef(
    id: 'mus-live-wave',
    cat: 'music',
    sub: 'studio',
    name: 'Live Wave',
    line: 'A waveform grows in from the right edge as if being recorded, the record head slows, and the wave freezes in place.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Voxroom',
      'tagline': 'Your voice, captured clean',
      'mark': 'wave',
      'bg': '#0f1418',
      'ink': '#eef3f6',
      'accent': '#4fd1c5',
      'homeBg': '#f5f8f9',
      'homeInk': '#0f1418',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, _lwW, 80);
      final art = SizedBox(
        width: _lwW,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 47, height: 2, child: Part('lw-axis', child: ColoredBox(color: c.ink))),
          Positioned(
            left: 0,
            top: 8,
            width: _lwW,
            height: 80,
            child: ClipRect(
              child: Part('lw-strip',
                  child: Stack(children: [
                    SvgPaint(shapes: _lwBars(c.accent), viewBox: vb, width: _lwW, height: 80),
                    Part('lw-done', child: SvgPaint(shapes: _lwBars(c.ink), viewBox: vb, width: _lwW, height: 80)),
                  ])),
            ),
          ),
          // right: -8px / right: -12px on the 284 px box.
          Positioned(left: _lwW + 8 - 2, top: 0, width: 2, height: 96, child: Part('lw-head', child: _box(2, 96, c.accent, BorderRadius.circular(1)))),
          Positioned(
            left: _lwW + 12 - 10,
            top: -6,
            width: 10,
            height: 10,
            child: Part('lw-dot', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'lw', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) {
      const rec = Cubic(.25, .45, .3, 1); // records steadily, slows to a stop
      return [
        Tk('lw-axis', const [Kf(o: 0), Kf(o: .14)], dur: 260, ease: Ease.out),
        // The record head: shows, holds while recording, leaves as the take
        // freezes (one opacity track each, so frame 0 stays background only).
        for (final s in const ['lw-head', 'lw-dot'])
          Tk(s, const [
            Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1), off: .25),
            Kf(o: 1, t: Tf(s: 1), off: .75, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1), off: 1),
          ], dur: 920, ease: Ease.linear),
        Tk('lw-strip', const [Kf(t: Tf(x: _lwW)), Kf(t: Tf(x: 0))], dur: 720, ease: rec, delay: 60),
        // Freezes: the fresh accent bars hand over to the ink take.
        Tk('lw-done', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 640),
        ..._nameIn('lw', 520),
      ];
    },
  ),

  // 9 — Level Meter ------------------------------------------------------------
  SplashDef(
    id: 'mus-level-meter',
    cat: 'music',
    sub: 'studio',
    name: 'Level Meter',
    line: 'Two stereo level meters rise segment by segment to the top of the safe zone and hold there, under the dim hot zone.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Gainstage',
      'tagline': 'Mix to the right level',
      'mark': 'wave',
      'bg': '#111614',
      'ink': '#eaf2ec',
      'accent': '#5ee08a',
      'homeBg': '#f4f8f5',
      'homeInk': '#111614',
    },
    build: (c) {
      const n = 14, sh = 9.0, sg = 4.0, mw = 34.0;
      const h = n * (sh + sg) - sg;
      final r3 = BorderRadius.circular(3);
      List<Widget> meter(String side, double x, int lit) => [
            for (var k = 0; k < n; k++) ...[
              Positioned(
                left: x,
                top: (n - 1 - k) * (sh + sg),
                width: mw,
                height: sh,
                child: Part('lm-b$side$k', child: _box(mw, sh, cmix(c.ink, k >= n - 3 ? .26 : .12, c.bg), r3)),
              ),
              if (k < lit) Positioned(left: x, top: (n - 1 - k) * (sh + sg), width: mw, height: sh, child: Part('lm-$side$k', child: _box(mw, sh, c.accent, r3))),
            ],
          ];
      final art = SizedBox(
        width: mw * 2 + 14,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [...meter('L', 0, 11), ...meter('R', mw + 14, 10)]),
      );
      return _col(c, art, pre: 'lm', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) => [
      for (final side in const ['L', 'R'])
        for (var k = 0; k < 14; k++) _fadeIn('lm-b$side$k', 0, 240),
      // Segment by segment, 40 ms apart; the right channel trails by 20 ms.
      for (var k = 0; k < 11; k++) Tk('lm-L$k', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 80 + k * 40),
      for (var k = 0; k < 10; k++) Tk('lm-R$k', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 80 + k * 40 + 20),
      ..._nameIn('lm', 540),
    ],
  ),

  // 10 — Piano Roll ------------------------------------------------------------
  SplashDef(
    id: 'mus-piano-roll',
    cat: 'music',
    sub: 'studio',
    name: 'Piano Roll',
    line: 'Note blocks slide into a piano-roll grid row by row and, together, form the first letter of the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Rollform',
      'tagline': 'Write melodies by the block',
      'mark': 'monogram',
      'bg': '#1a1730',
      'ink': '#f1eefc',
      'accent': '#9d8cff',
      'homeBg': '#f7f6fc',
      'homeInk': '#1a1730',
    },
    build: (c) {
      const cw = 24.0, ch = 20.0, cols = 7, rows = 7, kw = 26.0, gx = kw + 8;
      final notes = _notes(c.a.brand);
      final art = Padding(
        padding: const EdgeInsets.only(left: 24),
        child: SizedBox(
          width: gx + cols * cw,
          height: rows * ch,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var x = 0; x <= cols; x++) Positioned(left: gx + x * cw, top: 0, width: 1, height: rows * ch, child: Part('pr-v$x', child: ColoredBox(color: c.ink))),
            for (var y = 0; y <= rows; y++) Positioned(left: gx, top: y * ch, width: cols * cw, height: 1, child: Part('pr-h$y', child: ColoredBox(color: c.ink))),
            for (var y = 0; y < rows; y++)
              Positioned(
                left: 0,
                top: y * ch + 1,
                width: kw,
                height: ch - 2,
                child: Part('pr-k$y',
                    child: _box(kw, ch - 2, c.ink,
                        const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(6), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(3)))),
              ),
            for (var i = 0; i < notes.length; i++)
              Positioned(
                left: gx + notes[i].x * cw + 1,
                top: notes[i].y * ch + 2,
                width: notes[i].w * cw - 2,
                height: ch - 4,
                child: Part('pr-n$i', child: _box(notes[i].w * cw - 2, ch - 4, c.accent, BorderRadius.circular(4))),
              ),
          ]),
        ),
      );
      return _col(c, art, pre: 'pr', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) {
      const black = [1, 3, 5];
      final notes = _notes(c.a.brand);
      return [
        for (var x = 0; x <= 7; x++) Tk('pr-v$x', [const Kf(o: 0), Kf(o: x % 4 != 0 ? .1 : .22)], dur: 260, ease: Ease.out),
        for (var y = 0; y <= 7; y++) Tk('pr-h$y', const [Kf(o: 0), Kf(o: .1)], dur: 260, ease: Ease.out),
        for (var i = 0; i < 7; i++)
          Tk('pr-k$i', [const Kf(o: 0, t: Tf(x: -8)), Kf(o: black.contains(i) ? .35 : .85, t: const Tf())], dur: 280, ease: Ease.out, delay: i * 20),
        // Row by row, 50 ms apart: each note slides in from the right and snaps.
        for (var i = 0; i < notes.length; i++)
          Tk('pr-n$i', const [Kf(o: 0, t: Tf(x: 120)), Kf(o: 1, t: Tf(x: 0))], spring: Spring.snappy, delay: 100 + notes[i].y * 50),
        ..._nameIn('pr', 540),
      ];
    },
  ),
];
