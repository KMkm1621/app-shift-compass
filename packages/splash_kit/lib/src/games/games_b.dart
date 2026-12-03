// Games splashes B (variants/gam-b.js) — word games and trivia & quiz.
// Word games are clever (letters that rearrange, tiles that gather), trivia
// is bright and quick; every splash is still by about 850 ms, with no flash,
// no strobe and no randomness (fixed patterns only). Frame 0 is background
// only, the name lands last and holds still.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the gam-b.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// gam-b.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// gam-b.js `fadeIn` (default 240 ms).
Tk _fadeIn(String part, num delay, [int dur = 240]) => Moves.fadeIn(part, delay, dur);

/// gam-b.js `blurIn` (default 320 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 320, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// gam-b.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// gam-b.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12), then [after] — `.sp-col` with gap 0, centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 46, double gap = 28, List<Widget> after = const []}) {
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
      ...after,
    ]),
  );
}

/// gam-b.js `nameIn`: the name blurs in, the tagline rises 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 320), _fadeUp('$pre-tag', d + 80, 260, 6)];

/// gam-b.js `letters`: the brand's letters (spaces dropped), by code point.
List<String> _letters(SplashCtx c) => [for (final r in c.a.brand.replaceAll(RegExp(r'\s+'), '').runes) String.fromCharCode(r)];

/// gam-b.js `scramble`: a fixed scramble of 0..n-1 (sorted by a fixed key;
/// no randomness). A short name that would map to itself is rotated by one.
List<int> _scramble(int n) {
  var p = List<int>.generate(n, (i) => i)
    ..sort((a, b) {
      final k = ((a * 5 + 2) % 7) - ((b * 5 + 2) % 7);
      return k != 0 ? k : a - b;
    });
  var same = true;
  for (var i = 0; i < n; i++) {
    if (p[i] != i) same = false;
  }
  if (n > 1 && same) p = [for (var i = 0; i < n; i++) (i + 1) % n];
  return p;
}

/// JS `toFixed(n)` as a string.
String _fx(double v, [int n = 1]) => v.toStringAsFixed(n);

Widget _disc(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));

Tk _scaleFade(String part, double from, int dur, [num delay = 0]) => Tk(part, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

// ---- Swipe Trace geometry -----------------------------------------------------

/// The wheel letters' centres (unrounded, as the HTML keeps them for the
/// path lengths): letter i at wheel position scramble(n)[i], R 74 about 100.
List<(double, double)> _swPts(int n) {
  final order = _scramble(n);
  return [
    for (var i = 0; i < n; i++) (100 + math.cos(order[i] / n * math.pi * 2 - math.pi / 2) * 74, 100 + math.sin(order[i] / n * math.pi * 2 - math.pi / 2) * 74),
  ];
}

/// Where along the path each letter is reached (0..1) — the HTML's
/// `data-at`.
List<double> _swAt(int n) {
  final pts = _swPts(n);
  final seg = [for (var i = 1; i < n; i++) math.sqrt(math.pow(pts[i].$1 - pts[i - 1].$1, 2) + math.pow(pts[i].$2 - pts[i - 1].$2, 2))];
  var total = seg.fold<double>(0, (s, v) => s + v);
  if (total == 0) total = 1;
  var acc = 0.0;
  return [0, for (final v in seg) (acc += v) / total];
}

// ---- Score Tick drums ---------------------------------------------------------

/// The score's digit drums, left to right: (digit, r, steps) with r = 0 for
/// the rightmost digit and steps how far its strip rolls.
List<(int, int, int)> _stDrums(String sale) {
  final chars = [for (final r in sale.runes) String.fromCharCode(r)];
  final nd = chars.where((ch) => RegExp(r'\d').hasMatch(ch)).length;
  var k = 0;
  final out = <(int, int, int)>[];
  for (final ch in chars) {
    if (!RegExp(r'\d').hasMatch(ch)) continue;
    final d = int.parse(ch), r = nd - 1 - k++;
    const table = [9, 7, 5, 4, 3, 3, 2, 2];
    out.add((d, r, table[math.min(r, 7)]));
  }
  return out;
}

final List<SplashDef> gamesB = [
  // ===================== WORD GAMES ===========================================

  // 1 — Group Snap -------------------------------------------------------------
  SplashDef(
    id: 'gam-group-snap',
    cat: 'games',
    sub: 'word',
    name: 'Group Snap',
    line: 'Sixteen scattered word cards fly into four tidy rows; the top row turns the brand colour and joins into one bar carrying the name.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Quadrille',
      'tagline': 'Find the four that belong',
      'mark': 'monogram',
      'categories': ['Amber', 'Honey', 'Ochre', 'Mustard'],
      'bg': '#f3efe6',
      'ink': '#1f1d1a',
      'accent': '#e3a83c',
      'homeBg': '#faf8f3',
      'homeInk': '#1f1d1a',
    },
    build: (c) {
      final top = [...c.a.categories, 'Amber', 'Honey', 'Ochre', 'Mustard'].take(4).toList();
      final rows = [
        top,
        const ['Maple', 'Cedar', 'Birch', 'Alder'],
        const ['Comet', 'Orbit', 'Lunar', 'Nova'],
        const ['Brass', 'Flute', 'Drum', 'Harp'],
      ];
      final base = cmix(c.ink, .07, c.bg);
      final labSt = SplashFonts.grotesk(size: 12, weight: FontWeight.w700, height: 1, ls: .06, color: c.ink);
      Widget card(String w, int r, int i) {
        final lab = Line(w, labSt, upper: true);
        return Part.builder('gs-card${r * 4 + i}',
            builder: (_, v) => Container(
                  width: 76,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: r == 0 ? (v.color ?? base) : base, borderRadius: BorderRadius.circular(10)),
                  child: r == 0 ? Part('gs-lab$i', child: lab) : lab,
                ));
      }

      Widget row(int r) => Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 4; i++) ...[if (i > 0) const SizedBox(width: 6), card(rows[r][i], r, i)],
          ]);
      return Center(
        child: SizedBox(
          width: 322,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              row(0),
              // inset: -5px -2px.
              Positioned(
                left: -2,
                right: -2,
                top: -5,
                bottom: -5,
                child: Part('gs-bar',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Part('gs-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 32))),
                      ]),
                    )),
              ),
            ]),
            const SizedBox(height: 16),
            Part('gs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            const SizedBox(height: 18),
            Column(mainAxisSize: MainAxisSize.min, children: [row(1), const SizedBox(height: 6), row(2), const SizedBox(height: 6), row(3)]),
          ]),
        ),
      );
    },
    intro: (c) {
      final out = <Tk>[];
      for (var i = 0; i < 16; i++) {
        // A fixed scatter (the same every time): offsets from a small table.
        final dx = (((i * 37) % 11) - 5) * 20.0, dy = (((i * 53) % 13) - 6) * 26.0, rot = (((i * 29) % 9) - 4) * 7.0;
        out.add(Tk('gs-card$i', [Kf(o: 0, t: Tf(x: dx, y: dy, rot: rot, s: .92)), const Kf(o: 1, off: .25), const Kf(o: 1, t: Tf())],
            dur: 440, ease: Ease.out, delay: (i % 4) * 14 + (i ~/ 4) * 18));
      }
      final base = cmix(c.ink, .07, c.bg);
      return [
        ...out,
        // The top row takes the accent, then joins into one bar with the name.
        for (var i = 0; i < 4; i++) Tk('gs-card$i', [Kf(color: base), Kf(color: c.accent)], dur: 160, ease: Ease.out, delay: 440 + i * 24, oklab: true),
        for (var i = 0; i < 4; i++) Tk('gs-lab$i', const [Kf(o: 1), Kf(o: 0)], dur: 140, ease: Ease.out, delay: 580),
        Tk('gs-bar', [
          Kf(o: 0, clip: ClipInset.pct(0, .46, 0, .46, radius: 12)),
          const Kf(o: 1, off: .2),
          Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0, radius: 12)),
        ], dur: 260, ease: Ease.out, delay: 560),
        _blurIn('gs-word', 600, 240, 6),
        _fadeUp('gs-tag', 640, 200, 6),
      ];
    },
  ),

  // 2 — Anagram ----------------------------------------------------------------
  SplashDef(
    id: 'gam-anagram',
    cat: 'games',
    sub: 'word',
    name: 'Anagram',
    line: 'Letter tiles sit in a scrambled order, then hop over one another along small arcs until they spell the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mixwit', 'tagline': 'Unscramble something new', 'mark': 'monogram', 'bg': '#1d2a44', 'ink': '#f6f2e8', 'accent': '#f2c14e', 'homeBg': '#f7f5f0', 'homeInk': '#1d2a44'},
    build: (c) {
      final l = _letters(c);
      final st = SplashFonts.wordGrotesk(c.ink, size: 30);
      final fill = cmix(c.ink, .1, c.bg), edge = cmix(c.ink, .06, c.bg);
      Widget tile(int i) => Part.builder('an-t$i',
          builder: (_, v) => SizedBox(
                width: 44,
                height: 52,
                child: Stack(children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(10)))),
                  // box-shadow: inset 0 -3px 0 …
                  Positioned.fill(child: InsetShadow(y: -3, color: edge, radius: 10)),
                  Center(child: Line(l[i].toUpperCase(), st.copyWith(color: v.color2 ?? c.ink))),
                ]),
              ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": zoomed down as one piece when it does not fit.
          NameZoom(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < l.length; i++) ...[if (i > 0) const SizedBox(width: 6), tile(i)],
          ])),
          const SizedBox(height: 12),
          Part('an-rule', child: SizedBox(width: 64, height: 4, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2))))),
          const SizedBox(height: 8),
          Part('an-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length;
      const pitch = 50.0; // tile pitch: 44 + 6
      final p = _scramble(n), stg = math.min(34, 200 / math.max(1, n - 1)); // tile i starts in slot p[i]
      final out = <Tk>[];
      for (var i = 0; i < n; i++) {
        final dx = (p[i] - i) * pitch, lift = math.min(46, 18 + (p[i] - i).abs() * 8) * (i.isOdd ? 1.0 : -1.0);
        out.add(Tk('an-t$i', [Kf(o: 0, t: Tf(x: dx, s: .9)), Kf(o: 1, t: Tf(x: dx), off: .3)], dur: 300, ease: Ease.out, delay: i * 16));
        // The swap: up (or down) along a small arc and into place.
        if (dx != 0) {
          out.add(Tk('an-t$i', [
            Kf(t: Tf(x: dx), ease: Ease.cb(.3, 0, .5, 1)),
            Kf(t: Tf(x: dx / 2, y: lift), off: .5, ease: Ease.cb(.5, 0, .2, 1)),
            const Kf(t: Tf()),
          ], dur: 380, ease: Ease.linear, delay: 240 + i * stg));
        }
        // The letter flashes nothing: its tile warms to the accent once placed.
        out.add(Tk('an-t$i', [Kf(color2: c.ink), Kf(color2: c.accent, off: .4), Kf(color2: c.ink)],
            dur: 260, ease: Ease.out, delay: 500 + i * math.min(16, 100 / math.max(1, n - 1))));
      }
      return [
        ...out,
        Tk('an-rule', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 280, ease: Ease.out, delay: 540),
        _fadeUp('an-tag', 600, 220, 6),
      ];
    },
  ),

  // 3 — Swipe Trace ------------------------------------------------------------
  SplashDef(
    id: 'gam-swipe-trace',
    cat: 'games',
    sub: 'word',
    name: 'Swipe Trace',
    line: 'A finger path draws through a wheel of letters; each letter it touches lights and lifts up into the name above.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Wordrun', 'tagline': 'Swipe a word, find a word', 'mark': 'monogram', 'bg': '#fbf5ec', 'ink': '#24201b', 'accent': '#e07a5f', 'homeBg': '#fffaf4', 'homeInk': '#24201b'},
    build: (c) {
      final l = _letters(c), n = l.length;
      final pts = _swPts(n);
      final fs = math.max(14.0, math.min(24.0, 150 / n));
      // The SVG's numbers are written with toFixed(1).
      final xs = [for (final q in pts) double.parse(_fx(q.$1))], ys = [for (final q in pts) double.parse(_fx(q.$2))];
      final d = [for (var i = 0; i < n; i++) '${i > 0 ? 'L' : 'M'}${_fx(pts[i].$1)} ${_fx(pts[i].$2)}'].join();
      final r = double.parse(_fx(fs * .82)), fsr = double.parse(_fx(fs));
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      final lab = SplashFonts.grotesk(size: fsr, weight: FontWeight.w700, color: c.ink);
      final wheel = Part('sw-wheel',
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(100, 100, 100, fill: cmix(c.ink, .06, c.bg))])),
              // Each dot scales about its own centre (transform-box: fill-box).
              for (var i = 0; i < n; i++) Positioned(left: xs[i] - r, top: ys[i] - r, width: 2 * r, height: 2 * r, child: Part('sw-dot$i', child: _disc(c.accent))),
              Positioned.fill(
                  child: Part.builder('sw-path',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 9, opacity: .55)]))),
              for (var i = 0; i < n; i++) SvgText(l[i].toUpperCase(), x: xs[i], y: double.parse(_fx(pts[i].$2 + fs * .36)), style: lab),
            ]),
          ));
      final word = SplashFonts.word(c.ink, size: 46);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": zoomed down as one piece when it does not fit.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < n; i++) Part('sw-l$i', child: Line(l[i], word))])),
          const SizedBox(height: 12),
          Part('sw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 32),
          wheel,
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length;
      final at = _swAt(n);
      const t0 = 160, td = 400;
      return [
        _scaleFade('sw-wheel', .94, 260),
        // Constant-speed finger: the path draws linearly between the letters.
        _draw('sw-path', t0, td, Ease.linear),
        for (var i = 0; i < n; i++) Tk('sw-dot$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 160, ease: Ease.out, delay: t0 + at[i] * td),
        for (var i = 0; i < n; i++) Tk('sw-l$i', const [Kf(o: 0, t: Tf(y: 34, s: .9)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: t0 + at[i] * td + 30),
        _fadeUp('sw-tag', 640, 200, 6),
      ];
    },
  ),

  // 4 — Daily Stamp ------------------------------------------------------------
  SplashDef(
    id: 'gam-daily-stamp',
    cat: 'games',
    sub: 'word',
    name: 'Daily Stamp',
    line: 'The logo and name settle, then today\'s puzzle number presses in below like a rubber stamp, squashing slightly as it lands.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Clueboard',
      'tagline': 'Today\'s crossword is ready',
      'mark': 'monogram',
      'sale': 'No. 318',
      'bg': '#f2ede3',
      'ink': '#1b1a17',
      'accent': '#b8432f',
      'homeBg': '#faf7f1',
      'homeInk': '#1b1a17',
    },
    build: (c) {
      final stamp = Transform.rotate(
        angle: -7 * math.pi / 180,
        child: Part('ds-stamp',
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 9),
              decoration: BoxDecoration(border: Border.all(color: c.accent, width: 3), borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Line('DAILY', SplashFonts.grotesk(size: 12, weight: FontWeight.w700, height: 1, ls: .22, color: c.accent)),
                const SizedBox(height: 5),
                Line(c.a.sale ?? '', SplashFonts.grotesk(size: 24, weight: FontWeight.w700, height: 1, ls: .04, color: c.accent)),
              ]),
            )),
      );
      return _col(c, Part('ds-mark', child: c.mark(size: 60, color: c.ink)), pre: 'ds', size: 46, gap: 22, after: [const SizedBox(height: 28), stamp]);
    },
    intro: (c) => [
      _fadeUp('ds-mark', 0, 300, 10),
      ..._nameIn('ds', 110),
      // The press: down from a little above, a squash on contact, a settle.
      Tk('ds-stamp', const [
        Kf(o: 0, t: Tf(s: 1.45), ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.1, sy: .88), off: .45, ease: Ease.out),
        Kf(t: Tf(sx: .97, sy: 1.03), off: .72, ease: Ease.out),
        Kf(o: 1, t: Tf()),
      ], dur: 380, ease: Ease.linear, delay: 420),
    ],
  ),

  // ===================== TRIVIA & QUIZ ========================================

  // 5 — Question to Check ------------------------------------------------------
  SplashDef(
    id: 'gam-question-check',
    cat: 'games',
    sub: 'trivia',
    name: 'Question to Check',
    line: 'A question mark draws itself, then unwinds as a bright disc opens with a check mark; the name fades up below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Knowbit', 'tagline': 'Ten quick questions a day', 'mark': 'check', 'bg': '#2b1a6b', 'ink': '#ffffff', 'accent': '#4fe3a1', 'homeBg': '#f6f4ff', 'homeInk': '#2b1a6b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 140);
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // circle r 62 at (70, 70), scaled about its own centre.
          Positioned(left: 8, top: 8, width: 124, height: 124, child: Part('qc-disc', child: _disc(c.accent))),
          // A moving `1 2` dash on pathLength 1: the offset is the track's value.
          Positioned.fill(
              child: Part.builder('qc-q',
                  builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                        SvgShape.path('M48 50a22 22 0 1 1 31 20c-7 3-9 7-9 15', stroke: c.accent, width: 11, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1),
                      ]))),
          // circle r 7 at (70, 106).
          Positioned(left: 63, top: 99, width: 14, height: 14, child: Part('qc-dot', child: _disc(c.accent))),
          Positioned.fill(
              child: Part.builder('qc-check', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M43 72 61 90 98 52', stroke: c.bg, width: 11)]))),
        ]),
      );
      return _col(c, art, pre: 'qc', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      // One track: draws in, holds, then unwinds from its start.
      Moves.drawErase('qc-q', 520, holdFrom: .55, holdTo: .62),
      Tk('qc-dot', const [
        Kf(o: 0, t: Tf(s: .4), ease: Ease.out),
        Kf(o: 1, t: Tf(), off: .45),
        Kf(o: 1, t: Tf(), off: .65, ease: Ease.out),
        Kf(o: 0, t: Tf(s: .6)),
      ], dur: 380, ease: Ease.linear, delay: 200),
      Moves.scaleIn('qc-disc', 400, from: .9, spring: Spring.soft),
      _draw('qc-check', 470, 260, Ease.out),
      ..._nameIn('qc', 500),
    ],
  ),

  // 6 — Timer Pie --------------------------------------------------------------
  SplashDef(
    id: 'gam-timer-pie',
    cat: 'games',
    sub: 'trivia',
    name: 'Timer Pie',
    line: 'A full countdown pie sweeps shut like a question timer running out, and the logo appears in its empty centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tickwise', 'tagline': 'Beat the clock, every round', 'mark': 'spark', 'bg': '#16324f', 'ink': '#ffffff', 'accent': '#ffb000', 'homeBg': '#f4f7fb', 'homeInk': '#16324f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 180);
      final art = Part('tp-art',
          child: SizedBox(
            width: 180,
            height: 180,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: SvgPaint(viewBox: vb, shapes: [
                SvgShape.circle(90, 90, 84, fill: cmix(c.ink, .09, c.bg)),
                SvgShape.circle(90, 90, 84, stroke: c.ink, width: 3, opacity: .22, cap: StrokeCap.butt, join: StrokeJoin.miter),
              ])),
              // r 38, stroke 76, turned −90°: a `1 2` dash whose offset runs 0 → −1.
              Positioned.fill(
                  child: Part.builder('tp-pie',
                      builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                            SvgShape.circle(90, 90, 38,
                                stroke: c.accent, width: 76, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: Moves.lineDash, dashOffset: v.v ?? 0, pathLength: 1),
                          ]))),
              Positioned(left: 58, top: 58, child: Part('tp-mark', child: c.mark(size: 64, color: c.ink))),
            ]),
          ));
      return _col(c, art, pre: 'tp', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _scaleFade('tp-art', .94, 240),
      // The sweep: full to empty, clockwise.
      Moves.dashMove('tp-pie', 0, -1, 120, 480),
      Moves.scaleIn('tp-mark', 480, from: .9, dur: 300),
      ..._nameIn('tp', 500),
    ],
  ),

  // 7 — Answer Grid ------------------------------------------------------------
  SplashDef(
    id: 'gam-answer-grid',
    cat: 'games',
    sub: 'trivia',
    name: 'Answer Grid',
    line: 'Four answer blocks pop in one after another; one lights up as the right answer and the other three step back.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Quizlark',
      'tagline': 'Pick fast, think faster',
      'mark': 'spark',
      'categories': ['Venus', 'Mars', 'Saturn', 'Jupiter'],
      'bg': '#3d1f8f',
      'ink': '#ffffff',
      'accent': '#ffd23f',
      'homeBg': '#f7f4ff',
      'homeInk': '#3d1f8f',
    },
    build: (c) {
      final words = [...c.a.categories, 'Venus', 'Mars', 'Saturn', 'Jupiter'].take(4).toList();
      final base = cmix(c.ink, .13, c.bg), key = cmix(c.ink, .16, transparent);
      Widget block(int i) => Part('ag-w$i',
          child: Part.builder('ag-b$i', builder: (_, v) {
            final fg = v.color2 ?? c.ink;
            return Container(
              width: 150,
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: v.color ?? base, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: key, shape: BoxShape.circle),
                  child: Line('ABCD'[i], SplashFonts.grotesk(size: 13, weight: FontWeight.w700, height: 1, color: fg)),
                ),
                const SizedBox(width: 10),
                Flexible(
                    child: Text(words[i],
                        style: SplashFonts.sans(size: 15, weight: FontWeight.w600, height: 1, color: fg), maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis)),
              ]),
            );
          }));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [block(0), const SizedBox(width: 10), block(1)]),
        const SizedBox(height: 10),
        Row(mainAxisSize: MainAxisSize.min, children: [block(2), const SizedBox(width: 10), block(3)]),
      ]);
      return _col(c, art, pre: 'ag', font: 'sans', size: 44, gap: 34);
    },
    intro: (c) {
      const right = 1;
      final base = cmix(c.ink, .13, c.bg);
      // Entrance on the wrapper; the light-up / step-back on the block itself.
      final out = [for (var i = 0; i < 4; i++) Moves.scaleIn('ag-w$i', i * 60, from: .9, spring: Spring.snappy)];
      for (var i = 0; i < 4; i++) {
        if (i == right) {
          // background-color from a color-mix() (Oklab); color hex → hex (sRGB).
          out.add(Tk('ag-b$i', [Kf(color: base), Kf(color: c.accent)], dur: 200, ease: Ease.out, delay: 440, oklab: true));
          out.add(Tk('ag-b$i', [Kf(color2: c.ink), Kf(color2: c.bg)], dur: 200, ease: Ease.out, delay: 440));
          out.add(Tk('ag-b$i', const [Kf(t: Tf()), Kf(t: Tf(s: 1.04), off: .4), Kf(t: Tf())], dur: 320, ease: Ease.out, delay: 440));
        } else {
          out.add(Tk('ag-b$i', const [Kf(o: 1), Kf(o: .55)], dur: 240, ease: Ease.out, delay: 470));
        }
      }
      return [...out, ..._nameIn('ag', 500)];
    },
  ),

  // 8 — Topic Wheel ------------------------------------------------------------
  SplashDef(
    id: 'gam-topic-wheel',
    cat: 'games',
    sub: 'trivia',
    name: 'Topic Wheel',
    line: 'A wheel of quiz topics turns about one and a quarter turns, slows down and stops with the brand-coloured slice under the pointer.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Spinquiz',
      'tagline': 'Spin a topic, start a round',
      'mark': 'spark',
      'categories': ['Science', 'Movies', 'History', 'Sport'],
      'bg': '#0f2a3f',
      'ink': '#ffffff',
      'accent': '#ff8a5c',
      'homeBg': '#f3f7fa',
      'homeInk': '#0f2a3f',
    },
    build: (c) {
      final topics = [...c.a.categories, 'Science', 'Movies', 'History', 'Sport'].take(4).toList();
      const n = 8, r = 118.0, cc = 120.0, hit = 6; // slice 6 ends at the top after 450°
      String pt(double deg, double rr) {
        final a = (deg - 90) * math.pi / 180;
        return '${_fx(cc + math.cos(a) * rr, 2)} ${_fx(cc + math.sin(a) * rr, 2)}';
      }

      final tones = [cmix(c.ink, .18, c.bg), cmix(c.ink, .3, c.bg)];
      const vb = Rect.fromLTWH(0, 0, 240, 240);
      final slices = <Widget>[];
      for (var i = 0; i < n; i++) {
        final a0 = i * 45 - 22.5, a1 = a0 + 45, isHit = i == hit;
        final label = topics[i % 4].toUpperCase();
        // SVG order: each slice, then its label (a later slice paints over).
        slices.add(Positioned.fill(
            child: SvgPaint(viewBox: vb, shapes: [
          SvgShape.path('M120 120L${pt(a0, r)}A118 118 0 0 1 ${pt(a1, r)}Z',
              fill: isHit ? c.accent : tones[i % 2], stroke: c.bg, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
        ])));
        slices.add(Positioned.fill(
            child: Transform.rotate(
          angle: i * 45 * math.pi / 180,
          child: Stack(clipBehavior: Clip.none, children: [
            SvgText(label.length > 9 ? label.substring(0, 9) : label,
                x: cc, y: cc - 70, style: SplashFonts.grotesk(size: 12, weight: FontWeight.w700, ls: .04, color: isHit ? c.bg : c.ink)),
          ]),
        )));
      }
      final art = Part('tw-art',
          child: SizedBox(
            width: 240,
            height: 252,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                top: 12,
                width: 240,
                height: 240,
                child: Part('tw-rot',
                    child: Stack(clipBehavior: Clip.none, children: [
                      ...slices,
                      Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(cc, cc, 22, fill: c.bg), SvgShape.circle(cc, cc, 8, fill: c.accent)])),
                    ])),
              ),
              Positioned(
                left: 106,
                top: 0,
                width: 28,
                height: 26,
                child: Part('tw-ptr',
                    child: SvgPaint(
                        viewBox: const Rect.fromLTWH(0, 0, 28, 26),
                        shapes: [SvgShape.path('M3 2h22L14 24z', fill: c.ink, stroke: c.bg, width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.round)])),
              ),
            ]),
          ));
      return _col(c, art, pre: 'tw', font: 'grotesk', size: 44, gap: 26);
    },
    intro: (c) => [
      _scaleFade('tw-art', .94, 220),
      // 1¼ turns, decelerating to a stop (no wobble).
      Tk('tw-rot', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 450))], dur: 740, ease: Ease.cb(.2, .6, .25, 1), delay: 40),
      Tk('tw-ptr', const [Kf(t: Tf(y: -6)), Kf(t: Tf())], dur: 260, ease: Ease.out, delay: 120),
      ..._nameIn('tw', 520),
    ],
  ),

  // 9 — Buzzer -----------------------------------------------------------------
  SplashDef(
    id: 'gam-buzzer',
    cat: 'games',
    sub: 'trivia',
    name: 'Buzzer',
    line: 'A big round buzzer presses down and springs back, one ring pushes out from it, and the name pops in below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Buzzly', 'tagline': 'First to buzz, first to score', 'mark': 'spark', 'bg': '#1c1340', 'ink': '#ffffff', 'accent': '#ff3d6e', 'homeBg': '#f7f5ff', 'homeInk': '#1c1340'},
    build: (c) {
      final side = cmix(c.accent, .62, _black);
      // `radial-gradient(circle at 40% 34%, …)` = farthest-corner circle
      // (`RadialGlow.circleAt`): from (51.2, 43.52) to the far corner, ≈ 114.17 px.
      final art = Part('bz-art',
          child: SizedBox(
            width: 180,
            height: 180,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                  left: 6,
                  top: 6,
                  width: 168,
                  height: 168,
                  child: Part('bz-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3))))),
              Positioned(left: 6, top: 6, width: 168, height: 168, child: _disc(cmix(c.ink, .12, c.bg))),
              Positioned(left: 26, top: 34, width: 128, height: 128, child: _disc(side)),
              Positioned(
                left: 26,
                top: 22,
                width: 128,
                height: 128,
                child: Part('bz-cap',
                    child: ClipOval(
                        child: RadialGlow.circleAt(colors: [cmix(c.accent, .7, _white), c.accent], stops: const [0, .58], at: const Offset(.4, .34)))),
              ),
            ]),
          ));
      return _col(c, art, pre: 'bz', font: 'sans', size: 48, gap: 26);
    },
    intro: (c) => [
      _scaleFade('bz-art', .92, 220),
      // Press (quick, eased) and release (a soft spring back up).
      Tk('bz-cap', const [
        Kf(t: Tf(), ease: Ease.out),
        Kf(t: Tf(y: 10, s: .98), off: .3, ease: Ease.pop),
        Kf(t: Tf()),
      ], dur: 360, ease: Ease.linear, delay: 200),
      Tk('bz-ring', const [
        Kf(o: 0, t: Tf(s: 1)),
        Kf(o: .7, t: Tf(s: 1.04), off: .12),
        Kf(o: 0, t: Tf(s: 1.5)),
      ], dur: 480, ease: Ease.out, delay: 290),
      Moves.scaleIn('bz-word', 400, from: .9, spring: Spring.pop),
      _fadeUp('bz-tag', 500, 260, 6),
    ],
  ),

  // 10 — Score Tick ------------------------------------------------------------
  SplashDef(
    id: 'gam-score-tick',
    cat: 'games',
    sub: 'trivia',
    name: 'Score Tick',
    line: 'A score rolls up digit by digit like a counter and stops on the number; the name lands as it stops.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Pointly', 'tagline': 'Every answer counts', 'mark': 'star', 'sale': '12,480', 'bg': '#101820', 'ink': '#f5f7fa', 'accent': '#3ddc97', 'homeBg': '#f4f7f6', 'homeInk': '#101820'},
    build: (c) {
      const h = 58.0;
      final sale = c.a.sale ?? '0';
      final drums = _stDrums(sale);
      final st = SplashFonts.grotesk(size: 56, weight: FontWeight.w700, height: h / 56, ls: .01, color: c.accent).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
      final cells = <Widget>[];
      var k = 0;
      for (final r in sale.runes) {
        final ch = String.fromCharCode(r);
        if (!RegExp(r'\d').hasMatch(ch)) {
          cells.add(SizedBox(height: h, child: Line(ch, st)));
          continue;
        }
        final (d, _, steps) = drums[k];
        final seq = [for (var j = 0; j <= steps; j++) (d - steps + j + 100) % 10];
        // A 58 px window (clip-path: inset(0 -8px)) over the strip.
        cells.add(RollWindow(
          height: h,
          overflowX: 8,
          child: Part('st-strip$k',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final v in seq) SizedBox(height: h, child: Line('$v', st)),
              ])),
        ));
        k++;
      }
      final art = Part('st-box',
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Line('SCORE', SplashFonts.grotesk(size: 12, weight: FontWeight.w700, height: 1, ls: .24, color: c.muted)),
            const SizedBox(height: 6),
            Row(mainAxisSize: MainAxisSize.min, children: cells),
          ]));
      return _col(c, art, pre: 'st', font: 'grotesk', size: 44, gap: 24);
    },
    intro: (c) {
      const h = 58.0;
      final drums = _stDrums(c.a.sale ?? '0');
      return [
        _fadeIn('st-box', 0, 180),
        // Each drum decelerates onto its digit; the rightmost spins most and lands last.
        for (var k = 0; k < drums.length; k++)
          Tk('st-strip$k', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -h * drums[k].$3))],
              dur: drums[k].$2 == 0 ? 640 : math.max(460, 580 - drums[k].$2 * 30), ease: Ease.out, delay: 40),
        ..._nameIn('st', 520),
      ];
    },
  ),
];
