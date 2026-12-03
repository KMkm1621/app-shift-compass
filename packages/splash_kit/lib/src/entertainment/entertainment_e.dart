// Entertainment splashes E (variants/ent-e.js) — watchlists & reviews, comics
// & webtoons. Watchlists are calm (no bounce, ~850 ms); comics are playful
// and graphic: flat colour, bold ink gutters, halftone dots, one neutral
// sound word. Frame 0 is background only, the name lands last and holds still.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the ent-e.js helpers) ---------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _box(Color color, {BorderRadius? radius, BoxShape shape = BoxShape.rectangle, List<BoxShadow>? shadow}) =>
    DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius, shape: shape, boxShadow: shadow), child: const SizedBox.expand());

/// ent-e.js `col(c, art, {pre, font, size, gap})`: the art, the name
/// [gap] below it, the tagline 12 below that — centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, SplashFace face = SplashFace.display, double size = 48, double gap = 28}) {
  final st = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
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

/// ent-e.js `nameIn(c, pre, d, dur)`: the name blurs in (8 px), the tagline
/// rises 6 px 80 ms after.
List<Tk> _nameIn(String pre, num d, [int dur = 360]) => [
      Moves.blurIn('$pre-word', d, dur, 8),
      Moves.fadeUp('$pre-tag', d + 80, 280, 6),
    ];

/// The mark's shapes the HTML draws on in Ink to Colour:
/// `.ic-mark path[pathLength], .ic-mark circle[pathLength]` — every stroked
/// path or circle; not the monogram's `<rect>` nor the filled dots. Index i
/// of the result is the shape's draw slot (null = not drawn, stays whole).
List<int?> _drawSlots(SplashCtx c) => Mark.drawSlots(c.a.mark, rects: false);

final List<SplashDef> entertainmentE = [
  // ===================== WATCHLISTS ===========================================

  // 1 — Card Stack -------------------------------------------------------------
  SplashDef(
    id: 'ent-card-stack',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Card Stack',
    line: 'Five logged film cards appear fanned out, then gather into one neat stack; the top card carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Reelbook', 'tagline': 'Every film, logged', 'mark': 'check', 'bg': '#141821', 'ink': '#f1f3f7', 'accent': '#f2b84b', 'homeBg': '#f6f6f8', 'homeInk': '#141821'},
    build: (c) {
      final fills = [cmix(c.accent, .34, c.bg), cmix(c.ink, .22, c.bg), cmix(c.accent, .58, c.bg), cmix(c.ink, .34, c.bg), c.accent];
      return _col(
        c,
        SizedBox(
          width: 220,
          height: 158,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 5; i++)
              _at(
                58,
                8,
                104,
                148,
                Part(
                  'cs-card$i',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: fills[i], borderRadius: BorderRadius.circular(12), boxShadow: [cssShadow(0, 6, 18, const Color.fromRGBO(0, 0, 0, .28))]),
                    child: i == 4
                        ? Center(child: Part('cs-mark', child: c.mark(size: 60, color: c.bg)))
                        : Stack(children: [
                            Positioned(left: 12, right: 12, bottom: 14, height: 6, child: _box(c.bg.withValues(alpha: .22), radius: BorderRadius.circular(3))),
                          ]),
                  ),
                ),
              ),
          ]),
        ),
        pre: 'cs',
        size: 48,
        gap: 22,
      );
    },
    intro: (c) {
      const slot = [-2, -1, 1, 2, 0];
      const rest = [
        [-4.0, -7.0],
        [4.0, 5.0],
        [-2.0, -3.0],
        [2.0, 3.0],
        [0.0, 0.0],
      ];
      Tf fan(int i, [double dy = 0]) => Tf(x: slot[i] * 46.0, y: slot[i].abs() * 10.0 + dy, rot: slot[i] * 13.0);
      Tf stack(int i) => Tf(x: rest[i][0], rot: rest[i][1]);
      return [
        for (var i = 0; i < 5; i++)
          Tk('cs-card$i', [
            Kf(o: 0, t: fan(i, 14), off: 0, ease: Ease.out),
            Kf(o: 1, t: fan(i), off: .36),
            Kf(o: 1, t: fan(i), off: .44, ease: Ease.inOut),
            Kf(o: 1, t: stack(i), off: 1),
          ], dur: 620, ease: Ease.linear, delay: i * 30),
        Moves.scaleIn('cs-mark', 460, from: .9, dur: 320),
        ..._nameIn('cs', 500, 340),
      ];
    },
  ),

  // 2 — Reel Counter -----------------------------------------------------------
  SplashDef(
    id: 'ent-reel-counter',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Reel Counter',
    line: 'A film reel turns once while a counter rolls its digits up to the number of films logged; the name lands under it.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {
      'brand': 'Filmtally',
      'tagline': 'Films logged this year',
      'mark': 'play',
      'sale': '1,284',
      'bg': '#0f1d24',
      'ink': '#eef4f5',
      'accent': '#5fd0c0',
      'homeBg': '#f4f8f8',
      'homeInk': '#0f1d24'
    },
    build: (c) {
      const lh = 48.0;
      const cell = .62 * 44; // width: .62em at 44 px
      final chars = (c.a.sale ?? '').characters.toList();
      bool isDigit(String ch) => RegExp(r'^\d$').hasMatch(ch);
      // digitsRight[i]: the digit's place from the right (0 = units), −1 for others.
      final digitsRight = List.filled(chars.length, -1);
      var r = 0;
      for (var i = chars.length - 1; i >= 0; i--) {
        if (isDigit(chars[i])) digitsRight[i] = r++;
      }
      final font = SplashFonts.grotesk(size: 44, weight: FontWeight.w700, color: c.accent, height: lh / 44).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      var strip = 0;
      final counter = <Widget>[];
      for (var i = 0; i < chars.length; i++) {
        final ch = chars[i];
        if (!isDigit(ch)) {
          counter.add(SizedBox(height: lh, child: Text(ch, maxLines: 1, softWrap: false, style: font)));
          continue;
        }
        final d = int.parse(ch);
        final seq = [if (digitsRight[i] == 0) ...List.generate(10, (k) => k), ...List.generate(d + 1, (k) => k)];
        counter.add(RollWindow(
          height: lh,
          width: cell,
          child: Part('rc-strip${strip++}',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final n in seq) SizedBox(width: cell, height: lh, child: Text('$n', maxLines: 1, softWrap: false, textAlign: TextAlign.center, style: font)),
              ])),
        ));
      }
      final holes = [
        for (var i = 0; i < 5; i++)
          SvgShape.circle(toFixed(48 + math.sin(i / 5 * math.pi * 2) * 24), toFixed(48 - math.cos(i / 5 * math.pi * 2) * 24), 9, fill: c.bg),
      ];
      return _col(
        c,
        Column(mainAxisSize: MainAxisSize.min, children: [
          Part('rc-reel',
              child: SvgPaint(
                width: 96,
                height: 96,
                viewBox: const Rect.fromLTWH(0, 0, 96, 96),
                shapes: [SvgShape.circle(48, 48, 44, fill: c.ink.withValues(alpha: .9)), ...holes, SvgShape.circle(48, 48, 6, fill: c.bg)],
              )),
          const SizedBox(height: 20),
          Part('rc-count', child: SizedBox(height: lh, child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: counter))),
        ]),
        pre: 'rc',
        size: 46,
        gap: 22,
      );
    },
    intro: (c) {
      // Each strip's steps (the HTML's data-steps), digits in DOM order.
      final chars = (c.a.sale ?? '').characters.toList();
      bool isDigit(String ch) => RegExp(r'^\d$').hasMatch(ch);
      final steps = <int>[];
      var units = true;
      for (var i = chars.length - 1; i >= 0; i--) {
        if (!isDigit(chars[i])) continue;
        final d = int.parse(chars[i]);
        steps.insert(0, (units ? 10 : 0) + d);
        units = false;
      }
      return [
        Moves.fadeIn('rc-reel', 0, 260),
        Tk('rc-reel', const [Kf(t: Tf(rot: -150)), Kf(t: Tf(rot: 0))], dur: 780, ease: Ease.out),
        Moves.fadeIn('rc-count', 60, 220),
        for (var i = 0; i < steps.length; i++) Tk('rc-strip$i', [const Kf(t: Tf()), Kf(t: Tf(y: -48.0 * steps[i]))], dur: 600, ease: Ease.out, delay: 80 + i * 25),
        ..._nameIn('rc', 500, 340),
      ];
    },
  ),

  // ===================== COMICS ===============================================

  // 3 — Panel Gutters ----------------------------------------------------------
  SplashDef(
    id: 'ent-panel-gutters',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Panel Gutters',
    line: 'Ink lines draw a three-panel comic page, the panels fill with flat colour, and the logo pops into the last panel.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkline', 'tagline': 'Comics, panel by panel', 'mark': 'book', 'bg': '#fff4dc', 'ink': '#1d1a16', 'accent': '#e8431f', 'homeBg': '#fffaf0', 'homeInk': '#1d1a16'},
    build: (c) {
      const p = [
        [10.0, 10.0, 200.0, 108.0],
        [10.0, 130.0, 94.0, 120.0],
        [116.0, 130.0, 94.0, 120.0],
      ];
      final fills = [cmix(c.accent, .30, c.bg), c.accent, c.ink];
      Widget inner(int i) => switch (i) {
            0 => Stack(children: [
                _at(200 - 26 - 56, 22, 56, 56, _box(c.accent, shape: BoxShape.circle)),
                Positioned(left: 0, right: 0, bottom: 0, height: 30, child: _box(cmix(c.accent, .55, c.bg))),
              ]),
            1 => SvgPaint(
                width: 94,
                height: 120,
                viewBox: const Rect.fromLTWH(0, 0, 94, 120),
                shapes: [SvgShape.path('M-6 92 100 18M-6 112 100 38', stroke: c.bg.withValues(alpha: .55), width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter)],
              ),
            _ => Part('pg-mark', child: Center(child: c.mark(size: 58, color: c.bg))),
          };
      return _col(
        c,
        SizedBox(
          width: 220,
          height: 260,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++)
              _at(p[i][0], p[i][1], p[i][2], p[i][3], Part('pg-fill$i', child: ClipRect(child: ColoredBox(color: fills[i], child: SizedBox.expand(child: inner(i)))))),
            for (var i = 0; i < 3; i++)
              Positioned.fill(
                child: Part.builder('pg-line$i',
                    builder: (_, v) => SvgPaint(
                          viewBox: const Rect.fromLTWH(0, 0, 220, 260),
                          draw: v.draw,
                          shapes: [SvgShape.rect(p[i][0], p[i][1], p[i][2], p[i][3], stroke: c.ink, width: 5, cap: StrokeCap.butt)],
                        )),
              ),
          ]),
        ),
        pre: 'pg',
        face: SplashFace.grotesk,
        size: 46,
        gap: 26,
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Moves.draw('pg-line$i', i * 90, 320),
      for (var i = 0; i < 3; i++)
        Tk('pg-fill$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 260, ease: Ease.out, delay: 260 + i * 80),
      for (var i = 0; i < 3; i++) Moves.fadeIn('pg-fill$i', 260 + i * 80, 120),
      Tk('pg-mark', const [Kf(o: 0, t: Tf(s: .6, rot: -12)), Kf(o: 1, t: Tf(s: 1, rot: 0))], spring: Spring.pop, delay: 520),
      ..._nameIn('pg', 600, 340),
    ],
  ),

  // 4 — Speech Bubble ----------------------------------------------------------
  SplashDef(
    id: 'ent-speech-bubble',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Speech Bubble',
    line: 'A comic speech bubble pops up from its tail, the tail wobbles once, and the name is written inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Bubblepop',
      'tagline': 'Webtoons you can’t put down',
      'mark': 'chat',
      'bg': '#ffd23f',
      'ink': '#1a1612',
      'accent': '#e8431f',
      'homeBg': '#fffbea',
      'homeInk': '#1a1612'
    },
    build: (c) {
      final fill = cmix(c.bg, .18, _white);
      final bubble = Container(
        padding: const EdgeInsets.fromLTRB(46, 44, 46, 46), // + the 4 px border (the shape's own padding),
        decoration: ShapeDecoration(
          color: fill,
          shape: OvalBorder(side: BorderSide(color: c.ink, width: 4)),
          shadows: [BoxShadow(offset: const Offset(7, 7), color: c.ink)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('sb-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 42))),
          const SizedBox(height: 10),
          Part('sb-tag',
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Text(c.a.tagline, textAlign: TextAlign.center, style: SplashFonts.tag(cmix(c.ink, .8, _white))),
              )),
        ]),
      );
      final tail = SvgPaint(
        width: 40,
        height: 38,
        viewBox: const Rect.fromLTWH(0, 0, 40, 38),
        shapes: [
          SvgShape.path('M0 0H38L6 36Z', fill: fill),
          SvgShape.path('M0 1 6 36 38 1', stroke: c.ink, width: 4, cap: StrokeCap.butt),
        ],
      );
      // margin-top: −30px on a grid item centred on the stage: its box sits 15 px above centre.
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -15),
          child: Part('sb-bub',
              origin: const Alignment(-.4, 1), // transform-origin: 30% 100%
              child: Stack(clipBehavior: Clip.none, children: [
                bubble,
                // The tail: left 26 %, bottom −32 px (top = height + 32 − 38), turned about (20, 0).
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (_, box) => Stack(clipBehavior: Clip.none, children: [
                      _at(box.maxWidth * .26, box.maxHeight - 6, 40, 38, Part('sb-tail', origin: Alignment.topCenter, child: tail)),
                    ]),
                  ),
                ),
              ])),
        ),
      );
    },
    intro: (c) => [
      Tk('sb-bub', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out),
      Tk('sb-bub', const [Kf(t: Tf(s: .55)), Kf(t: Tf(s: 1))], spring: Spring.pop),
      Tk('sb-tail', const [
        Kf(t: Tf(rot: 0), off: 0, ease: Ease.out),
        Kf(t: Tf(rot: -16), off: .3, ease: Ease.inOut),
        Kf(t: Tf(rot: 8), off: .65, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 160),
      Moves.blurIn('sb-word', 260, 340, 6),
      Moves.fadeUp('sb-tag', 360, 280, 6),
    ],
  ),

  // 5 — Vertical Scroll --------------------------------------------------------
  SplashDef(
    id: 'ent-vertical-scroll',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Vertical Scroll',
    line: 'Tall webtoon panels race up through a reading window and slow to a stop on the panel with the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scrollpanel', 'tagline': 'One swipe, one chapter', 'mark': 'book', 'bg': '#16131f', 'ink': '#f6f1ff', 'accent': '#ff6b8b', 'homeBg': '#faf8ff', 'homeInk': '#16131f'},
    build: (c) {
      const w = 240.0, h = 300.0, g = 14.0;
      const vb = Rect.fromLTWH(0, 0, 240, 300);
      Widget panel(Widget inner, Color bg) => Padding(
            padding: const EdgeInsets.only(bottom: g),
            child: SizedBox(width: w, height: h, child: ClipRect(child: ColoredBox(color: bg, child: SizedBox.expand(child: inner)))),
          );
      final panels = [
        panel(
            Stack(children: [
              _at(60, 70, 120, 120, _box(c.accent, shape: BoxShape.circle)),
              Positioned(left: 0, right: 0, bottom: 0, height: 90, child: _box(cmix(c.ink, .18, c.bg))),
            ]),
            cmix(c.accent, .22, c.bg)),
        panel(
            SvgPaint(viewBox: vb, width: w, height: h, shapes: [
              SvgShape.path('M-10 60 250 0M-10 140 250 80M-10 220 250 160M-10 300 250 240', stroke: c.accent, width: 18, cap: StrokeCap.butt, join: StrokeJoin.miter),
            ]),
            cmix(c.ink, .12, c.bg)),
        panel(Stack(children: [Positioned(left: 30, right: 30, top: 40, bottom: 40, child: _box(cmix(c.ink, .26, c.bg), radius: const BorderRadius.all(Radius.elliptical(90, 110))))]), cmix(c.accent, .40, c.bg)),
        panel(
            SvgPaint(viewBox: vb, width: w, height: h, shapes: [
              SvgShape.path('M120 150 0 20M120 150 240 20M120 150 0 280M120 150 240 280M120 150 120 0M120 150 120 300',
                  stroke: c.bg.withValues(alpha: .5), width: 10, cap: StrokeCap.butt, join: StrokeJoin.miter),
            ]),
            c.accent),
        panel(Center(child: c.mark(size: 96, color: c.bg)), c.accent),
      ];
      return _col(
        c,
        Part('vs-win',
            child: SizedBox(
              width: w,
              height: h,
              child: Stack(clipBehavior: Clip.none, children: [
                // box-shadow: 0 0 0 3px ink on a window with no background: outside only.
                Positioned.fill(child: OuterShadow(shadows: [BoxShadow(color: c.ink, spreadRadius: 3)], radius: BorderRadius.circular(18))),
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: RollWindow(height: h, width: w, child: Part('vs-strip', child: Column(mainAxisSize: MainAxisSize.min, children: panels))),
                  ),
                ),
              ]),
            )),
        pre: 'vs',
        face: SplashFace.grotesk,
        size: 44,
        gap: 28,
      );
    },
    intro: (c) => [
      Moves.fadeIn('vs-win', 0, 180),
      Tk('vs-strip', const [Kf(t: Tf()), Kf(t: Tf(y: -4.0 * 314))], dur: 760, ease: Ease.out, delay: 40),
      ..._nameIn('vs', 560, 340),
    ],
  ),

  // 6 — Halftone Bloom ---------------------------------------------------------
  SplashDef(
    id: 'ent-halftone-bloom',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Halftone Bloom',
    line: 'A ring of print-style halftone dots blooms outward around the logo, big dots close to it, small ones at the edge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dotwork', 'tagline': 'Comics with a classic feel', 'mark': 'star', 'bg': '#fff1e6', 'ink': '#211a1a', 'accent': '#e63b4c', 'homeBg': '#fffaf5', 'homeInk': '#211a1a'},
    build: (c) => _col(
      c,
      SizedBox(
        width: 240,
        height: 240,
        child: Stack(clipBehavior: Clip.none, children: [
          // Each dot scales about its own centre (transform-box: fill-box).
          for (final (i, d) in _halftone.indexed) _at(120 + d.x - d.r, 120 + d.y - d.r, 2 * d.r, 2 * d.r, Part('hb-dot$i', child: _box(c.accent, shape: BoxShape.circle))),
          _at(
              68,
              68,
              104,
              104,
              Part('hb-disc',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    child: Center(child: Part('hb-mark', child: c.mark(size: 60, color: c.bg))),
                  ))),
        ]),
      ),
      pre: 'hb',
      face: SplashFace.grotesk,
      size: 48,
      gap: 22,
    ),
    intro: (c) => [
      Moves.scaleIn('hb-disc', 0, from: .9, spring: Spring.soft),
      Moves.scaleIn('hb-mark', 160, from: .9, dur: 300),
      for (final (i, d) in _halftone.indexed)
        Tk('hb-dot$i', const [Kf(o: 0, t: Tf(s: .25)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 60 + jsRound(d.k * 320)),
      ..._nameIn('hb', 540, 340),
    ],
  ),

  // 7 — SFX Slam ---------------------------------------------------------------
  SplashDef(
    id: 'ent-sfx-slam',
    cat: 'entertainment',
    sub: 'comics',
    name: 'SFX Slam',
    line: 'A big comic sound word, POP!, slams onto a starburst and tilts, then gives way to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Popframe',
      'tagline': 'Daily comics, loud and bright',
      'mark': 'book',
      'sfx': 'POP!',
      'bg': '#2b59ff',
      'ink': '#ffffff',
      'accent': '#ffd23f',
      'homeBg': '#f5f7ff',
      'homeInk': '#14203f'
    },
    build: (c) {
      const n = 14;
      final pts = [
        for (var i = 0; i < n * 2; i++)
          (
            toFixed(50 + math.sin(i / (n * 2) * math.pi * 2) * (i.isOdd ? 36 : 50)) / 100,
            toFixed(50 - math.cos(i / (n * 2) * math.pi * 2) * (i.isOdd ? 36 : 50)) / 100,
          ),
      ];
      final sfx = (c.a['sfx'] as String?) ?? '';
      final word = SplashFonts.grotesk(size: 84, weight: FontWeight.w700, color: c.bg, height: 1)
          .copyWith(shadows: cssTextShadows([(5, 5, 0, cmix(c.bg, .45, _black))]));
      return _col(
        c,
        SizedBox(
          width: 260,
          height: 176,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(20, -10, 220, 220, Part('sf-burst', child: ShapeClip(ClipPoly.pct(pts), child: ColoredBox(color: c.accent, child: const SizedBox.expand())))),
            // inset: 0 0 −24px 0 → 260 × 200.
            _at(0, 0, 260, 200, Part('sf-pop', child: Center(child: Part('sf-tilt', child: Line(sfx.isEmpty ? 'POP!' : sfx, word))))),
            _at(
                66,
                36,
                128,
                128,
                Part('sf-logo',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(offset: const Offset(6, 6), color: cmix(c.bg, .55, _black))]),
                      child: Center(child: c.mark(size: 72, color: c.bg)),
                    ))),
          ]),
        ),
        pre: 'sf',
        face: SplashFace.grotesk,
        size: 46,
        gap: 26,
      );
    },
    intro: (c) => [
      Tk('sf-burst', const [
        Kf(o: 0, t: Tf(s: .7, rot: -12), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1, rot: 0), off: .32),
        Kf(o: 1, t: Tf(s: 1, rot: 0), off: .66, ease: Ease.exit),
        Kf(o: 0, t: Tf(s: .8, rot: 6), off: 1),
      ], dur: 700, ease: Ease.linear),
      Tk('sf-pop', const [Kf(t: Tf(s: 1.9)), Kf(t: Tf(s: 1))], spring: Spring.pop, delay: 40),
      Tk('sf-pop', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .14),
        Kf(o: 1, off: .7, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 640, ease: Ease.linear, delay: 40),
      Tk('sf-tilt', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -9))], dur: 260, ease: Ease.out, delay: 220),
      Moves.scaleIn('sf-logo', 540, from: .6, spring: Spring.pop),
      ..._nameIn('sf', 620, 320),
    ],
  ),

  // 8 — Ink to Colour ----------------------------------------------------------
  SplashDef(
    id: 'ent-ink-to-colour',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Ink to Colour',
    line: 'The logo is inked as line art first, then flat colour floods up behind the lines like a page being coloured.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linework', 'tagline': 'From sketch to story', 'mark': 'book', 'bg': '#f7f3ea', 'ink': '#1b1814', 'accent': '#3a7bd5', 'homeBg': '#fcfaf5', 'homeInk': '#1b1814'},
    build: (c) {
      final slots = _drawSlots(c);
      return _col(
        c,
        SizedBox(
          width: 156,
          height: 156,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(3, 3, 150, 150, Part('ic-fill', child: _box(c.accent, radius: BorderRadius.circular(30)))),
            Positioned.fill(
              child: Part.builder('ic-frame',
                  builder: (_, v) => SvgPaint(
                        viewBox: const Rect.fromLTWH(0, 0, 156, 156),
                        draw: v.draw,
                        shapes: [SvgShape.rect(3, 3, 150, 150, rx: 30, stroke: c.ink, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter)],
                      )),
            ),
            _at(
                32,
                32,
                92,
                92,
                Builder(
                    builder: (ctx) => c.mark(size: 92, color: c.ink, drawEach: [
                          for (final s in slots) s == null ? 1.0 : Part.valuesOf(ctx, 'ic-m$s').draw,
                        ]))),
          ]),
        ),
        pre: 'ic',
        face: SplashFace.grotesk,
        size: 48,
        gap: 28,
      );
    },
    intro: (c) {
      final n = _drawSlots(c).whereType<int>().length;
      return [
        Moves.draw('ic-frame', 0, 400),
        for (var i = 0; i < n; i++) Moves.draw('ic-m$i', 80 + i * 60, 380),
        Tk('ic-fill', const [Kf(clip: ClipInset(Len.pct(1), Len(0), Len(0), Len(0), radius: 30)), Kf(clip: ClipInset(Len.pct(0), Len(0), Len(0), Len(0), radius: 30))],
            dur: 380, ease: Ease.inOut, delay: 420),
        Moves.fadeIn('ic-fill', 420, 120),
        ..._nameIn('ic', 560, 340),
      ];
    },
  ),

  // 9 — Corner Fold ------------------------------------------------------------
  SplashDef(
    id: 'ent-corner-fold',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Corner Fold',
    line: 'A comic page’s corner folds back diagonally, flat like paper, and keeps folding until the logo underneath shows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pagecurl', 'tagline': 'Turn the page tonight', 'mark': 'book', 'bg': '#1e2433', 'ink': '#f5f1e8', 'accent': '#ff8a3d', 'homeBg': '#faf8f3', 'homeInk': '#1e2433'},
    build: (c) {
      const w = _cfW;
      final lines = c.bg.withValues(alpha: .28);
      SvgShape r(double x, double y, double rw, double rh) => SvgShape.rect(x, y, rw, rh, stroke: lines, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter);
      return _col(
        c,
        SizedBox(
          width: w,
          height: w,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
                child: Part('cf-tile',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(4)),
                      child: Center(child: c.mark(size: 100, color: c.bg)),
                    ))),
            Positioned.fill(
                child: Part('cf-page',
                    child: ColoredBox(
                      color: c.ink,
                      child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 200), width: w, height: w, shapes: [r(16, 16, 168, 78), r(16, 106, 78, 78), r(106, 106, 78, 78)]),
                    ))),
            _at(
                -w,
                -w,
                w * 2,
                w * 2,
                Part('cf-flapw',
                    child: DropShadow(
                      x: -3,
                      y: -3,
                      blur: 6,
                      color: const Color.fromRGBO(0, 0, 0, .3),
                      child: Part('cf-flap',
                          child: DecoratedBox(
                            decoration: BoxDecoration(gradient: cssLinear(315, const Size(w * 2, w * 2), [cmix(c.ink, .94, c.bg), cmix(c.ink, .66, c.bg)])),
                            child: const SizedBox.expand(),
                          )),
                    ))),
          ]),
        ),
        pre: 'cf',
        size: 48,
        gap: 30,
      );
    },
    intro: (c) => [
      Moves.fadeIn('cf-tile', 0, 160),
      Moves.fadeIn('cf-page', 0, 160),
      Tk('cf-page', [Kf(clip: _cfPage(0)), Kf(clip: _cfPage(1), off: .5), Kf(clip: _cfPage(2))], dur: 640, ease: Ease.inOut, delay: 180),
      Tk('cf-flap', [Kf(clip: _cfFlap(0)), Kf(clip: _cfFlap(1), off: .5), Kf(clip: _cfFlap(2))], dur: 640, ease: Ease.inOut, delay: 180),
      Tk('cf-flapw', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .08),
        Kf(o: 1, off: .62, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 640, ease: Ease.linear, delay: 180),
      ..._nameIn('cf', 560, 340),
    ],
  ),

  // 10 — Panel Push ------------------------------------------------------------
  SplashDef(
    id: 'ent-panel-push',
    cat: 'entertainment',
    sub: 'comics',
    name: 'Panel Push',
    line: 'The view pushes through a comic panel full of speed lines and lands in the next panel, which holds the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nextpanel', 'tagline': 'Read on, panel to panel', 'mark': 'book', 'bg': '#fdf6e9', 'ink': '#1c1915', 'accent': '#7a4cff', 'homeBg': '#fffbf3', 'homeInk': '#1c1915'},
    build: (c) {
      final lines = StringBuffer();
      for (var i = 0; i < 16; i++) {
        final a = i / 16 * math.pi * 2;
        String f(double v) => v.toStringAsFixed(1);
        lines.write('M${f(110 + math.cos(a) * 34)} ${f(125 + math.sin(a) * 34)}L${f(110 + math.cos(a) * 170)} ${f(125 + math.sin(a) * 170)}');
      }
      // border: 5px solid ink; border-radius: 8px; overflow: hidden (the
      // content clipped to the padding box, inner radius 3).
      Widget frame(Color bg, Widget child) => DecoratedBox(
            decoration: BoxDecoration(color: bg, border: Border.all(color: c.ink, width: 5), borderRadius: BorderRadius.circular(8)),
            child: Padding(padding: const EdgeInsets.all(5), child: ClipRRect(borderRadius: BorderRadius.circular(3), child: SizedBox.expand(child: child))),
          );
      return _col(
        c,
        SizedBox(
          width: 220,
          height: 250,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('pp-b', child: frame(c.accent, Center(child: c.mark(size: 96, color: c.bg))))),
            Positioned.fill(
              child: Part('pp-a',
                  child: frame(
                    cmix(c.accent, .22, c.bg),
                    // The svg at inset −5px of the padding box = the border box.
                    Stack(clipBehavior: Clip.none, children: [
                      _at(
                          -5,
                          -5,
                          220,
                          250,
                          SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 250), width: 220, height: 250, shapes: [
                            SvgShape.path(lines.toString(), stroke: c.ink.withValues(alpha: .7), width: 5),
                            SvgShape.circle(110, 125, 22, fill: c.accent),
                          ])),
                    ]),
                  )),
            ),
          ]),
        ),
        pre: 'pp',
        face: SplashFace.grotesk,
        size: 46,
        gap: 28,
      );
    },
    intro: (c) => [
      Tk('pp-a', const [
        Kf(o: 0, t: Tf(s: .92), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .3),
        Kf(o: 1, t: Tf(s: 1), off: .4, ease: Ease.inOut),
        Kf(o: 0, t: Tf(s: 2.6), off: 1),
      ], dur: 700, ease: Ease.linear),
      Moves.scaleIn('pp-b', 380, from: .78, dur: 440),
      ..._nameIn('pp', 600, 340),
    ],
  ),
];

// ---- Halftone Bloom dots (built in the HTML's loop) -------------------------------

/// One halftone dot: its offset from the centre, radius (`toFixed(2)`) and
/// `data-k` (`toFixed(3)`), in the HTML's DOM order.
typedef _Dot = ({double x, double y, double r, double k});

final List<_Dot> _halftone = [
  for (var gy = -7; gy <= 7; gy++)
    for (var gx = -7; gx <= 7; gx++)
      if (math.sqrt(gx * gx * 256 + gy * gy * 256) case final d when d >= 62 && d <= 118)
        (x: gx * 16.0, y: gy * 16.0, r: toFixed(6.4 - 5 * (d - 62) / 56, 2), k: toFixed((d - 62) / 56, 3)),
];

// ---- Corner Fold geometry (ent-e.js `page` / `flap`) -------------------------------

const double _cfW = 200;

/// The page's outline at fold [f] (0 … 2): five points in px.
ClipPoly _cfPage(double f) {
  const w = _cfW;
  if (f <= 1) {
    final k = f * w;
    return ClipPoly.px([(0, 0), (w, 0), (w, w - k), (w - k, w), (0, w)]);
  }
  final s = (2 - f) * w;
  return ClipPoly.px([(0, 0), (s, 0), (s, 0), (0, s), (0, s)]);
}

/// The flap's outline at fold [f], in its 2W box (shifted by W).
ClipPoly _cfFlap(double f) {
  const w = _cfW;
  final s = (2 - f) * w;
  ClipPoly o(List<(double, double)> pts) => ClipPoly.px([for (final (x, y) in pts) (x + w, y + w)]);
  if (f <= 1) return o([(w, s - w), (w, s - w), (s - w, s - w), (s - w, w), (s - w, w)]);
  return o([(s, 0), (s, s - w), (s - w, s - w), (s - w, s), (0, s)]);
}
