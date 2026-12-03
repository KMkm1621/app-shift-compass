// Jobs & work splashes D (variants/job-d.js) — CV builder (6) and interview
// prep (4). Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Jobs is calm, steady and respectful: pages, lines, rings and brackets only —
// no people, no outcomes, no scores, no pressure; overshoot ≤ 1.06, no loops.

import 'dart:math' as math;
import 'dart:ui' as ui;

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

// ---- Local helpers (the job-d.js helpers) -------------------------------------

/// job-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// job-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// job-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// job-d.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// job-d.js `calm`: a soft in-out for breathing.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in 8 px up over 380 ms, the tagline
/// rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, [double radius = 0]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// Caret: the CSS `zoom` engine.js `fitName` gives `.ct-name` (a
/// `data-role="name"` row of letter spans). Its extent is the name box
/// ([w] wide, centred at 195) plus what spills out of it: the caret 2 px
/// left of it and the full stop 14 px right of it. engine.js's rounds of
/// measure-and-zoom ([fitNameRounds]) on that uneven extent.
double _caretZoom(String brand, String sample, double w) =>
    brand == sample ? 1 : fitNameRounds(1, (z) => (195 - z * (w / 2 + 2), 195 + z * (w / 2 + 14)));

/// Skill Chips' chip text style (`font: 600 13px/1 Inter`).
TextStyle _chipStyle(Color ink) => SplashFonts.sans(size: 13, weight: FontWeight.w600, color: ink, height: 1);

final List<SplashDef> jobsD = [
  // ===================== CV BUILDER ===========================================

  // 1 — Text Rows ----------------------------------------------------------------
  SplashDef(
    id: 'job-text-rows',
    cat: 'jobs',
    sub: 'resume',
    name: 'Text Rows',
    line: 'Three accent rows wipe in left to right like lines of text, then fade as the name takes their place.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linewright', 'tagline': 'Your CV, one line at a time', 'mark': 'paper', 'bg': '#f7f6f1', 'ink': '#1c2420', 'accent': '#2f7a68', 'homeBg': '#fbfaf6', 'homeInk': '#1c2420'},
    build: (c) {
      const rows = [(0.0, 210.0), (22.0, 172.0), (44.0, 118.0)];
      // `.tx-rows` (210 × 54) is centred on the name's box, under it.
      final rowsBox = Part(
        'tx-rows',
        child: SizedBox(
          width: 210,
          height: 54,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < rows.length; i++)
              Positioned(left: 0, top: rows[i].$1, width: rows[i].$2, height: 10, child: Part('tx-row$i', child: _box(rows[i].$2, 10, c.accent, 5))),
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('tx-mark', child: c.mark(size: 60, color: c.ink)),
          const SizedBox(height: 26),
          Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Positioned.fill(child: OverflowBox(minWidth: 210, maxWidth: 210, minHeight: 54, maxHeight: 54, child: rowsBox)),
            Part('tx-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          ]),
          const SizedBox(height: 12),
          Part('tx-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('tx-mark', 0, 340, 8),
      for (var i = 0; i < 3; i++)
        Tk('tx-row$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 5)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 5))], dur: 300, ease: Ease.out, delay: 60 + i * 110),
      // The rows give way to the name (one opacity track on their wrapper).
      Tk('tx-rows', const [Kf(o: 1, blur: 0, off: 0), Kf(o: 1, blur: 0, off: .45, ease: Ease.out), Kf(o: 0, blur: 4, off: 1)], dur: 720, ease: Ease.linear),
      ..._nameIn('tx', 500),
    ],
  ),

  // 2 — Template Flick -----------------------------------------------------------
  SplashDef(
    id: 'job-template-flick',
    cat: 'jobs',
    sub: 'resume',
    name: 'Template Flick',
    line: 'Three blank page layouts flick past from right to left; the last one stays and carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Folioform', 'tagline': 'Pick a layout, make it yours', 'mark': 'monogram', 'bg': '#eef1f6', 'ink': '#17203a', 'accent': '#4c63d9', 'homeBg': '#f7f8fb', 'homeInk': '#17203a'},
    build: (c) {
      Widget line(double x, double y, double w, [double o = .16]) =>
          Positioned(left: x, top: y, width: w, height: 6, child: Opacity(opacity: o, child: _box(w, 6, c.ink, 3)));
      Widget page(String name, List<Widget> inner) => Positioned.fill(
            child: Part(
              name,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [cssShadow(0, 10, 26, const Color.fromRGBO(23, 32, 58, .12))],
                ),
                child: Stack(clipBehavior: Clip.none, children: inner),
              ),
            ),
          );
      final p1 = page('tf-p1', [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 40,
          child: Opacity(
            opacity: .22,
            child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(12)))),
          ),
        ),
        line(16, 56, 100),
        line(16, 72, 80),
        line(16, 98, 100),
        line(16, 114, 64),
        line(16, 140, 92),
      ]);
      final p2 = page('tf-p2', [
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 40,
          child: Opacity(
            opacity: .18,
            child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)))),
          ),
        ),
        line(52, 20, 64),
        line(52, 36, 50),
        line(52, 62, 64),
        line(52, 78, 40),
        line(52, 104, 60),
        line(52, 120, 46),
      ]);
      final p3 = page('tf-p3', [
        Positioned(left: 44, top: 18, child: Part('tf-mark', child: c.mark(size: 44, color: c.accent))),
        line(26, 82, 80, .2),
        line(36, 98, 60),
        line(26, 124, 80),
        line(36, 140, 60),
      ]);
      final art = SizedBox(width: 132, height: 172, child: Stack(clipBehavior: Clip.none, children: [p1, p2, p3]));
      return _col(c, art, pre: 'tf', font: 'grotesk', size: 46);
    },
    intro: (c) {
      Tk pass(String part, num delay) => Tk(
          part,
          const [
            Kf(o: 0, t: Tf(x: 96, rot: 6), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(), off: .45, ease: Ease.exit),
            Kf(o: 0, t: Tf(x: -96, rot: -6), off: 1),
          ],
          dur: 400,
          ease: Ease.linear,
          delay: delay);
      return [
        pass('tf-p1', 0),
        pass('tf-p2', 180),
        Tk('tf-p3', const [Kf(o: 0, t: Tf(x: 96, rot: 6)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 360),
        Tk('tf-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 560),
        ..._nameIn('tf', 560),
      ];
    },
  ),

  // 3 — Caret --------------------------------------------------------------------
  SplashDef(
    id: 'job-caret',
    cat: 'jobs',
    sub: 'resume',
    name: 'Caret',
    line: 'A text caret blinks once, the name types in behind it, and the caret settles into a small full stop.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Quillmark', 'tagline': 'Write it in your own words', 'mark': 'paper', 'bg': '#15201e', 'ink': '#eef6f2', 'accent': '#7fd1b9', 'homeBg': '#f5faf8', 'homeInk': '#15201e'},
    build: (c) {
      const size = 50.0, ls = -.03;
      final style = SplashFonts.wordSans(c.ink, size: size);
      final chars = [for (final r in c.a.brand.runes) String.fromCharCode(r)];
      // The letters are inline spans of one line: one paragraph (shaped and
      // kerned as one run, as Chrome does), each letter's opacity its own
      // part, applied as its colour's alpha.
      final letters = Builder(builder: (ctx) {
        final spans = <TextSpan>[
          for (var i = 0; i < chars.length; i++) TextSpan(text: chars[i], style: TextStyle(color: c.ink.withValues(alpha: c.ink.a * Part.valuesOf(ctx, 'ct-ch$i').o.clamp(0.0, 1.0)))),
        ];
        // CSS puts the letter-spacing after each glyph, Flutter half before
        // (as `Line`): shift the paint back, the layout unchanged.
        return Transform.translate(
          offset: const Offset(-ls * size / 2, 0),
          child: Text.rich(TextSpan(style: style, children: spans), textAlign: TextAlign.center, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
        );
      });
      final name = Stack(clipBehavior: Clip.none, children: [
        letters,
        // The caret rides a full-width track: 0 → 100 % is the name's width.
        Positioned.fill(
          child: Part(
            'ct-track',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: -2, top: 6, width: 4, height: 40, child: Part('ct-caret', child: _box(4, 40, c.accent, 2))),
            ]),
          ),
        ),
        // left: 100 %; margin-left: 5 px.
        Positioned(right: -14, top: 35, width: 9, height: 9, child: Part('ct-dot', child: _box(9, 9, c.accent, 4.5))),
      ]);
      // `data-role="name"`: zoomed by fitName as one piece (spills included).
      final w = SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: size, weight: FontWeight.w700, ls: ls);
      final k = _caretZoom(c.a.brand, 'Quillmark', w);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          k == 1 ? name : CssZoom(k: k, width: w, height: size, child: name),
          const SizedBox(height: 14),
          Part('ct-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = math.max(1, c.a.brand.runes.length), count = c.a.brand.runes.length;
      const t0 = 300, type = 380; // typing starts after one blink
      return [
        // Caret: shows, blinks once, types, then fades as the dot takes over.
        Tk('ct-caret', const [
          Kf(o: 0, off: 0),
          Kf(o: 1, off: .04),
          Kf(o: 1, off: .18),
          Kf(o: 0, off: .24),
          Kf(o: 1, off: .32),
          Kf(o: 1, off: .76, ease: Ease.out),
          Kf(o: 0, off: .9),
          Kf(o: 0, off: 1),
        ], dur: 840, ease: Ease.linear),
        Tk('ct-track', const [Kf(t: Tf()), Kf(t: Tf(xp: 1))], dur: type, ease: Ease.linear, delay: t0),
        Tk('ct-caret', const [Kf(t: Tf(x: 0, y: 0, sx: 1, sy: 1)), Kf(t: Tf(x: 7, y: 13, sx: 1.4, sy: .2))], dur: 160, ease: Ease.out, delay: t0 + type),
        for (var i = 0; i < count; i++) Tk('ct-ch$i', const [Kf(o: 0), Kf(o: 1)], dur: 50, ease: Ease.out, delay: t0 + type * i / n),
        Tk('ct-dot', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: t0 + type + 60),
        _fadeUp('ct-tag', 620, 300, 6),
      ];
    },
  ),

  // 4 — Paper Rise ---------------------------------------------------------------
  SplashDef(
    id: 'job-paper-rise',
    cat: 'jobs',
    sub: 'resume',
    name: 'Paper Rise',
    line: 'A clean sheet of paper rises gently over a soft shadow, carrying the logo; its lines settle in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sheetlift', 'tagline': 'One page, at its best', 'mark': 'paper', 'bg': '#e8efec', 'ink': '#16302a', 'accent': '#2c7a66', 'homeBg': '#f6f9f8', 'homeInk': '#16302a'},
    build: (c) {
      const lines = [(66.0, 92.0), (82.0, 76.0), (106.0, 92.0), (122.0, 60.0), (146.0, 84.0)];
      final art = SizedBox(
        width: 140,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          // An ink ellipse under `filter: blur(10px)` (σ 10).
          Positioned(
            left: 10,
            right: 10,
            bottom: -8,
            height: 22,
            child: Part(
              'pr-shadow',
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10, tileMode: TileMode.decal),
                child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(60, 11)))),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 140,
            height: 180,
            child: Part(
              'pr-sheet',
              child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xFFFFFDF8), borderRadius: BorderRadius.circular(10)),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 52, top: 16, child: Part('pr-mark', child: c.mark(size: 36, color: c.accent))),
                  for (var i = 0; i < lines.length; i++)
                    Positioned(
                      left: 24,
                      top: lines[i].$1,
                      width: lines[i].$2,
                      height: 6,
                      child: Part('pr-line$i', child: Opacity(opacity: .16, child: _box(lines[i].$2, 6, c.ink, 3))),
                    ),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'pr', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('pr-sheet', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out),
      Tk('pr-shadow', const [Kf(o: 0, t: Tf(s: .7)), Kf(o: .28, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 40),
      _fadeIn('pr-mark', 240, 300),
      for (var i = 0; i < 5; i++) Tk('pr-line$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 260, ease: Ease.out, delay: 300 + i * 50),
      ..._nameIn('pr', 460),
    ],
  ),

  // 5 — Skill Chips --------------------------------------------------------------
  SplashDef(
    id: 'job-skill-chips',
    cat: 'jobs',
    sub: 'resume',
    name: 'Skill Chips',
    line: 'A row of skill chips fades in; the first one lights up and a dot rises from it into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'categories'],
    args: const {
      'brand': 'Skillrow',
      'tagline': 'Show what you can do',
      'mark': 'spark',
      'bg': '#102826',
      'ink': '#e8f5f1',
      'accent': '#62d2b4',
      'homeBg': '#f4faf8',
      'homeInk': '#102826',
      'categories': ['Writing', 'Design', 'Support', 'Data'],
    },
    build: (c) {
      final cats = c.a.ownCategories.take(4).toList();
      final edge = cmix(c.ink, .3, transparent);
      Widget chip(int i) => Builder(builder: (ctx) {
            final b = cssBorderWidth(ctx, 1.5);
            Widget body(Color border) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: border, width: b)),
                  child: Text(cats[i], style: _chipStyle(c.ink), maxLines: 1, softWrap: false),
                );
            // Only the first chip's border lights up.
            return i == 0 ? Part.builder('sk-chip$i', builder: (_, v) => body(v.color ?? edge)) : Part('sk-chip$i', child: body(edge));
          });
      final col = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 64, height: 64, child: Part('sk-mark', child: c.mark(size: 64, color: c.accent))),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (var i = 0; i < cats.length; i++) chip(i)]),
        ),
        const SizedBox(height: 26),
        Part('sk-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
        const SizedBox(height: 12),
        Part('sk-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
      return Center(
        child: Stack(clipBehavior: Clip.none, children: [
          col,
          // `.sk-ghost` (12 px, margin −6) hangs here on the column's top
          // centre; the intro moves it from the first chip to the mark. With
          // no chips the HTML has no track for it either: not drawn.
          if (cats.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              top: -6,
              height: 12,
              child: OverflowBox(minWidth: 12, maxWidth: 12, child: Part('sk-ghost', child: _box(12, 12, c.accent, 6))),
            ),
        ]),
      );
    },
    intro: (c) {
      final cats = c.a.ownCategories.take(4).toList();
      final out = <Tk>[for (var i = 0; i < cats.length; i++) _fadeUp('sk-chip$i', i * 70, 300, 6)];
      if (cats.isNotEmpty) {
        // Measured in the HTML (getBoundingClientRect); computed here from
        // the layout, relative to the column's top centre. A chip is its
        // text + 2 × 12 padding + 2 borders wide, 13 + 2 × 7 + 2 borders
        // tall; the chips' first line (gap 8, at most 340) is centred, so
        // the first chip's centre is half a line left of the centre plus
        // half the chip. The mark's centre is 32 px down.
        final b = cssBorderWidthAt(1.5);
        final ws = [for (final t in cats) SplashFonts.measure(t, face: SplashFace.sans, size: 13, weight: FontWeight.w600) + 24 + 2 * b];
        var lineW = ws[0];
        for (var i = 1; i < ws.length && lineW + 8 + ws[i] <= 340; i++) {
          lineW += 8 + ws[i];
        }
        final x0 = -lineW / 2 + ws[0] / 2, y0 = 64 + 22 + (13 + 14 + 2 * b) / 2;
        const x1 = 0.0, y1 = 32.0;
        out.add(Tk('sk-chip0', [Kf(color: cmix(c.ink, .3, transparent)), Kf(color: c.accent)], dur: 240, ease: Ease.out, delay: 220, oklab: true));
        out.add(Tk(
            'sk-ghost',
            [
              Kf(o: 0, t: Tf(x: x0, y: y0, s: .6), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(x: x0, y: y0, s: 1), off: .25, ease: Ease.inOut),
              const Kf(o: 1, t: Tf(x: x1, y: y1, s: 1), off: .8, ease: Ease.out),
              const Kf(o: 0, t: Tf(x: x1, y: y1, s: 1.6), off: 1),
            ],
            dur: 420,
            ease: Ease.linear,
            delay: 260));
      }
      out.add(Tk('sk-mark', const [Kf(o: 0, t: Tf(s: .9), off: 0), Kf(o: 1, t: Tf(s: 1.03), off: .6, ease: Ease.out), Kf(o: 1, t: Tf(s: 1), off: 1)], dur: 340, ease: Ease.out, delay: 560));
      out.addAll(_nameIn('sk', 560));
      return out;
    },
  ),

  // 6 — Seal Page ----------------------------------------------------------------
  SplashDef(
    id: 'job-seal-page',
    cat: 'jobs',
    sub: 'resume',
    name: 'Seal Page',
    line: 'A page outline draws on with its lines, then a round seal carrying the logo presses gently onto its corner.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkhold', 'tagline': 'Finished, and ready to send', 'mark': 'monogram', 'bg': '#f5f1ea', 'ink': '#2a2118', 'accent': '#a4552f', 'homeBg': '#fbf8f3', 'homeInk': '#2a2118'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 196);
      const lines = [(34.0, 74.0), (50.0, 58.0), (76.0, 74.0), (92.0, 46.0), (118.0, 66.0)];
      // `inset: 5px` in the 68 px seal: a 58 px circle. Its `border: 1.5px
      // dashed`: Chrome does not follow its best-gap rule for borders this
      // thin (PORTING, est-stamp-settle / games_e); matched by eye on the
      // frame — dashes of 3 px spread evenly, a period near 5 px. Its
      // width is Chrome's whole-device-pixel border (1 px at 1×), inside
      // the circle's edge.
      const n = 36;
      final dashed = Builder(builder: (ctx) {
        final bw = cssBorderWidth(ctx, 1.5), rr = 29 - bw / 2, per = 2 * math.pi * rr / n;
        return SvgPaint(
            viewBox: const Rect.fromLTWH(0, 0, 58, 58),
            width: 58,
            height: 58,
            shapes: [SvgShape.circle(29, 29, rr, stroke: cmix(c.bg, .7, transparent), width: bw, cap: StrokeCap.butt, start: -90, dash: [3, per - 3])]);
      });
      final art = SizedBox(
        width: 168,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          // The rect's own butt cap at the drawn end (no stroke-linecap).
          Positioned.fill(
            child: Part.builder('sl-page',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.rect(14, 6, 128, 166, rx: 10, stroke: c.ink, width: 3.5, cap: StrokeCap.butt)])),
          ),
          // The lines in `<g transform="translate(14 6)">`.
          for (var i = 0; i < lines.length; i++)
            Positioned.fill(
              child: Part.builder('sl-line$i',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.path('M40 ${lines[i].$1 + 6}h${lines[i].$2}', stroke: c.ink.withValues(alpha: c.ink.a * .3), width: 5),
                      ])),
            ),
          Positioned(
            left: 96,
            top: 124,
            width: 68,
            height: 68,
            child: Part(
              'sl-seal',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 4)]),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(left: 5, top: 5, width: 58, height: 58, child: dashed),
                  c.mark(size: 36, color: c.bg),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 48, gap: 24);
    },
    intro: (c) => [
      _draw('sl-page', 0, 460, Ease.out),
      for (var i = 0; i < 5; i++) _draw('sl-line$i', 160 + i * 50, 240, Ease.out),
      Tk('sl-seal', const [
        Kf(o: 0, t: Tf(y: -8, s: 1.14), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, s: .97), off: .6, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, s: 1), off: 1),
      ], dur: 420, ease: Ease.linear, delay: 420),
      ..._nameIn('sl', 540),
    ],
  ),

  // ===================== INTERVIEW PREP =======================================

  // 7 — Voice Bars ---------------------------------------------------------------
  SplashDef(
    id: 'job-voice-bars',
    cat: 'jobs',
    sub: 'interview',
    name: 'Voice Bars',
    line: 'Five soft voice bars rise and fall once above the name, then settle into a calm, steady level.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Speakease', 'tagline': 'Practise out loud', 'mark': 'chat', 'bg': '#1b1530', 'ink': '#f6f2ff', 'accent': '#ffcf5c', 'homeBg': '#f8f6fd', 'homeInk': '#1b1530'},
    build: (c) {
      // Five 10 px bars, 8 px apart, growing from a shared baseline.
      final art = SizedBox(
        width: 82,
        height: 60,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 5; i++)
            Positioned(left: i * 18.0, bottom: 0, width: 10, height: 60, child: Part('vb-bar$i', origin: Alignment.bottomCenter, child: _box(10, 60, c.accent, 5))),
        ]),
      );
      return _col(c, art, pre: 'vb', size: 52, gap: 26);
    },
    intro: (c) {
      // Speak once (peak, dip), then rest at a quiet, even shape.
      const peaks = [.5, .85, 1.0, .75, .45], lows = [.2, .35, .45, .3, .18], rest = [.3, .55, .8, .55, .3], low = 6 / 60;
      return [
        for (var i = 0; i < 5; i++)
          Tk('vb-bar$i', [
            const Kf(o: 0, t: Tf(sy: low), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(sy: peaks[i]), off: .34, ease: _calm),
            Kf(o: 1, t: Tf(sy: lows[i]), off: .64, ease: Ease.out),
            Kf(o: 1, t: Tf(sy: rest[i]), off: 1),
          ], dur: 720, ease: Ease.linear, delay: i * 40),
        ..._nameIn('vb', 520),
      ];
    },
  ),

  // 8 — Speech Bubble ------------------------------------------------------------
  SplashDef(
    id: 'job-speech-bubble',
    cat: 'jobs',
    sub: 'interview',
    name: 'Speech Bubble',
    line: 'A speech bubble outline draws on and softly fills; the name and tagline appear inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Replyroom', 'tagline': 'Answers in your own words', 'mark': 'chat', 'bg': '#1f2340', 'ink': '#f3f4ff', 'accent': '#9fb3ff', 'homeBg': '#f6f7ff', 'homeInk': '#1f2340'},
    build: (c) {
      // A roomier bubble: 330 × 200 (body 172 tall, tail below), the words
      // 34 px in from each side with ~50 px of air above and below them.
      const d = 'M34 2H296A32 32 0 0 1 328 34V140A32 32 0 0 1 296 172H92L56 198V172H34A32 32 0 0 1 2 140V34A32 32 0 0 1 34 2Z';
      const vb = Rect.fromLTWH(0, 0, 330, 200);
      return Center(
        child: SizedBox(
          width: 330,
          height: 200,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('sb-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(d, fill: c.accent.withValues(alpha: c.accent.a * .1))]))),
            // No stroke-linecap: SVG's butt at the drawn end; round joins.
            Positioned.fill(
              child: Part.builder('sb-edge',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 3, cap: StrokeCap.butt, join: StrokeJoin.round)])),
            ),
            // `data-fit-box` (330 wide, padding 0 34): engine.js keeps a
            // long name, and the nowrap tagline, within the inner 262 px.
            // The lines get exactly that room; `Line` sets a longer name
            // smaller to fit it (not a FitWidth).
            Positioned(
              left: 34,
              right: 34,
              top: 0,
              height: 174,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Part('sb-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 38))),
                const SizedBox(height: 12),
                Part('sb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ]),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      _draw('sb-edge', 0, 560, Ease.inOut),
      _fadeIn('sb-fill', 260, 420),
      ..._nameIn('sb', 460),
    ],
  ),

  // 9 — Breath Ring --------------------------------------------------------------
  SplashDef(
    id: 'job-breath-ring',
    cat: 'jobs',
    sub: 'interview',
    name: 'Breath Ring',
    line: 'A thin ring widens slowly, like one calm breath, and the logo fades in at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Calmprep', 'tagline': 'Steady before you speak', 'mark': 'chat', 'bg': '#211a36', 'ink': '#f4f0ff', 'accent': '#c8b6ff', 'homeBg': '#f8f6ff', 'homeInk': '#211a36'},
    build: (c) {
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          // radial-gradient(circle, accent 22 % → transparent 70 %): a
          // farthest-corner circle on the 144 px disc.
          Positioned(
            left: 12,
            top: 12,
            right: 12,
            bottom: 12,
            child: Part(
              'bh-disc',
              child: ClipOval(child: RadialGlow.circleAt(colors: [cmix(c.accent, .22, transparent), c.accent.withValues(alpha: 0)], stops: const [0, .7])),
            ),
          ),
          Positioned.fill(
            child: Part('bh-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          ),
          Part('bh-mark', child: c.mark(size: 60, color: c.ink)),
        ]),
      );
      return _col(c, art, pre: 'bh', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('bh-ring', [const Kf(o: 0, t: Tf(s: .72)), const Kf(o: 1, t: Tf(s: 1))], dur: 820, ease: _calm),
      Tk('bh-disc', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 760, ease: Ease.out, delay: 60),
      Tk('bh-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 280),
      ..._nameIn('bh', 460),
    ],
  ),

  // 10 — Frame Brackets ----------------------------------------------------------
  SplashDef(
    id: 'job-frame-brackets',
    cat: 'jobs',
    sub: 'interview',
    name: 'Frame Brackets',
    line: 'Four corner brackets glide in from wide apart and close round the logo, like framing a question.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Askframe', 'tagline': 'See each question clearly', 'mark': 'chat', 'bg': '#fbf7ef', 'ink': '#2a1f3d', 'accent': '#7a4fd6', 'homeBg': '#fdfbf6', 'homeInk': '#2a1f3d'},
    build: (c) {
      Widget corner(String name, double x, double y, String d) => Positioned(
            left: x,
            top: y,
            width: 30,
            height: 30,
            child: Part(name, child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 30, 30), width: 30, height: 30, shapes: [SvgShape.path(d, stroke: c.accent, width: 4.5)])),
          );
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          corner('fb-tl', 0, 0, 'M2 28V2H28'),
          corner('fb-tr', 102, 0, 'M2 2H28V28'),
          corner('fb-bl', 0, 102, 'M2 2V28H28'),
          corner('fb-br', 102, 102, 'M28 2V28H2'),
          Part('fb-mark', child: c.mark(size: 62, color: c.ink)),
        ]),
      );
      return _col(c, art, pre: 'fb', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) {
      const move = [('tl', -28.0, -28.0), ('tr', 28.0, -28.0), ('bl', -28.0, 28.0), ('br', 28.0, 28.0)];
      return [
        for (var i = 0; i < move.length; i++)
          Tk('fb-${move[i].$1}', [Kf(o: 0, t: Tf(x: move[i].$2, y: move[i].$3)), const Kf(o: 1, t: Tf(x: 0, y: 0))], dur: 540, ease: Ease.out, delay: i * 30),
        Tk('fb-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 240),
        ..._nameIn('fb', 440),
      ];
    },
  ),
];
