// News splashes E (variants/nws-e.js) — sports news and the daily briefing.
// Sports is clean and quick; the briefing is a calm, optimistic morning — no
// ringing, no shake. Frame 0 is background only, the name lands last and
// holds still. Every word shown comes from args (`sale` for a score, date or
// edition).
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

// ---- Local helpers (the nws-e.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);

/// nws-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// nws-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// nws-e.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// nws-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `cubic-bezier(.45,0,.25,1)`: a soft in-out for the sky warming.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// nws-e.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'; [tagColor] the `tagStyle` colour.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28, Color? tagColor}) {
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
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(tagColor ?? c.muted))),
    ]),
  );
}

/// nws-e.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// A drawn-on SVG stroke ([part] carries `draw`).
Widget _drawn(String part, Rect vb, double w, double h, SvgShape shape) =>
    Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, width: w, height: h, draw: v.draw, shapes: [shape]));

const _shield = 'M39 2 74 12v30c0 24-15 40-35 48C19 82 4 66 4 42V12z';

final List<SplashDef> newsE = [
  // ===================== SPORTS NEWS ==========================================

  // 1 — Fixture Card -----------------------------------------------------------
  SplashDef(
    id: 'nws-fixture-card',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Fixture Card',
    line: 'Two plain team badges slide in from the sides and meet either side of a small "vs"; the name lands below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Matchline', 'tagline': 'Every fixture, first', 'mark': 'monogram', 'bg': '#0c2a1f', 'ink': '#ffffff', 'accent': '#c8f53c', 'homeBg': '#f3f7f4', 'homeInk': '#0c2a1f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 78, 92);
      final art = SizedBox(
        width: 268,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 14,
            top: 0,
            child: Part('fx-l',
                child: SvgPaint(viewBox: vb, width: 78, height: 92, shapes: [
                  SvgShape.path(_shield, fill: c.accent),
                  SvgShape.path('M14 70 64 20', stroke: c.bg, width: 10),
                ])),
          ),
          Positioned(
            right: 14,
            top: 0,
            child: Part('fx-r',
                child: SvgPaint(viewBox: vb, width: 78, height: 92, shapes: [
                  SvgShape.path(_shield, stroke: c.ink, width: 5),
                  SvgShape.path('M20 40 39 56 58 40', stroke: c.ink, width: 6),
                ])),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 30,
            child: Part('fx-vs', child: Line('vs', SplashFonts.grotesk(size: 24, weight: FontWeight.w700, height: 1, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'fx', font: 'grotesk', size: 48, gap: 32);
    },
    intro: (c) => [
      Tk('fx-l', const [Kf(o: 0, t: Tf(x: -96)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out),
      Tk('fx-r', const [Kf(o: 0, t: Tf(x: 96)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 40),
      Tk('fx-vs', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 300),
      ..._nameIn('fx', 380),
    ],
  ),

  // 2 — Score Pill -------------------------------------------------------------
  SplashDef(
    id: 'nws-score-pill',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Score Pill',
    line: 'A bright pill with the score pops in from 0.9 to full size; the name and tagline follow under it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Halftime',
      'tagline': 'Scores the second they land',
      'mark': 'monogram',
      'sale': '2–1 FT',
      'bg': '#111827',
      'ink': '#ffffff',
      'accent': '#ff6a3d',
      'homeBg': '#f6f6f8',
      'homeInk': '#111827'
    },
    build: (c) {
      final art = Part('sv-pill',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _dot(10, c.bg),
              const SizedBox(width: 12),
              Line(c.a.sale ?? '', SplashFonts.grotesk(size: 32, weight: FontWeight.w700, height: 1, ls: -.01, color: c.bg)),
            ]),
          ));
      return _col(c, art, pre: 'sv', font: 'grotesk', size: 48, gap: 32);
    },
    intro: (c) => [
      Tk('sv-pill', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out),
      Tk('sv-pill', const [Kf(t: Tf(s: .9)), Kf(t: Tf(s: 1))], spring: Spring.soft),
      ..._nameIn('sv', 320),
    ],
  ),

  // ===================== DAILY BRIEFING =======================================

  // 3 — Window Light -----------------------------------------------------------
  SplashDef(
    id: 'nws-window-light',
    cat: 'news',
    sub: 'briefing',
    name: 'Window Light',
    line: 'A window frame appears and a soft square of morning light falls from it onto the floor; the name lands in the light.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sunroom', 'tagline': 'The morning, gently', 'mark': 'check', 'bg': '#1c2033', 'ink': '#f7f1e6', 'accent': '#ffd59a', 'homeBg': '#faf7f1', 'homeInk': '#1c2033'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 110, 124);
      final win = SizedBox(
        width: 110,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('wl-glass', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(6, 6, 98, 112, rx: 6, fill: c.accent, opacity: .14)]))),
          // No stroke-linecap: SVG's butt (it shows at the drawn end).
          Positioned.fill(
              child: _drawn('wl-frame', vb, 110, 124,
                  SvgShape.path('M10 6H100A4 4 0 0 1 104 10V114A4 4 0 0 1 100 118H10A4 4 0 0 1 6 114V10A4 4 0 0 1 10 6Z',
                      stroke: c.ink, opacity: .7, width: 5, cap: StrokeCap.butt))),
          Positioned.fill(
              child: Part('wl-bars',
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M55 8V116M8 62H102', stroke: c.ink, opacity: .7, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
        ]),
      );
      // padding 40 0 38 round the name (48) and tagline (12 + 15 × 1.3).
      final light = SizedBox(
        width: 270,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 22,
            right: 22,
            top: 0,
            bottom: 0,
            child: Transform(
              alignment: Alignment.center,
              transform: const Tf(skewX: -10).matrix(Size.zero),
              child: Part('wl-light',
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cmix(c.accent, .3, transparent), cmix(c.accent, .1, transparent)]),
                  ))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 40, bottom: 38),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part('wl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
                const SizedBox(height: 12),
                Part('wl-tag', child: Line(c.a.tagline, SplashFonts.tag(cmix(c.ink, .86, c.bg)))),
              ]),
            ),
          ),
        ]),
      );
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [win, const SizedBox(height: 20), light]));
    },
    intro: (c) => [
      _draw('wl-frame', 0, 420, Ease.out),
      _fadeIn('wl-bars', 120, 300),
      _fadeIn('wl-glass', 160, 360),
      // The light falls: revealed from the top down, a little soft.
      Tk('wl-light', [Kf(o: 0, clip: ClipInset.pct(0, 0, 1, 0)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 520, ease: Ease.out, delay: 200),
      ..._nameIn('wl', 440),
    ],
  ),

  // 4 — Coffee Steam -----------------------------------------------------------
  SplashDef(
    id: 'nws-coffee-steam',
    cat: 'news',
    sub: 'briefing',
    name: 'Coffee Steam',
    line: 'A cup settles and three thin curls of steam draw up from it, one after another; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'First Cup', 'tagline': 'The news with your coffee', 'mark': 'cup', 'bg': '#f5efe6', 'ink': '#2b211b', 'accent': '#b5562b', 'homeBg': '#fbf8f3', 'homeInk': '#2b211b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 132);
      const xs = [40, 58, 76];
      final art = SizedBox(
        width: 120,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < xs.length; i++)
            Positioned.fill(child: _drawn('cs-steam$i', vb, 120, 132, SvgShape.path('M${xs[i]} 58c-7-7 7-13 0-21s7-13 0-21', stroke: c.accent, width: 4.5))),
          Positioned.fill(
              child: Part('cs-cup',
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M18 70h74v22a30 30 0 0 1-30 30H48a30 30 0 0 1-30-30z', fill: c.ink),
                    SvgShape.path('M92 78h6a12 12 0 0 1 0 24h-8', stroke: c.ink, width: 6, join: StrokeJoin.miter),
                  ]))),
        ]),
      );
      return _col(c, art, pre: 'cs', size: 48, gap: 26);
    },
    intro: (c) => [
      _fadeUp('cs-cup', 0, 340, 10),
      for (var i = 0; i < 3; i++) _draw('cs-steam$i', 120 + i * 80, 440),
      ..._nameIn('cs', 440),
    ],
  ),

  // 5 — Tear-off Date ----------------------------------------------------------
  SplashDef(
    id: 'nws-tear-off-date',
    cat: 'news',
    sub: 'briefing',
    name: 'Tear-off Date',
    line: 'A tear-off calendar appears and its top sheet peels away to show today\'s date; the name settles below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Daysheet',
      'tagline': 'Today, in one page',
      'mark': 'paper',
      'sale': 'Nov 14',
      'bg': '#fbf6ee',
      'ink': '#1d2433',
      'accent': '#d9503a',
      'homeBg': '#fffdf9',
      'homeInk': '#1d2433'
    },
    build: (c) {
      const line = Color.fromRGBO(29, 36, 51, .1);
      const bottomR = BorderRadius.vertical(bottom: Radius.circular(12));
      const pad = EdgeInsets.fromLTRB(26, 22, 26, 24);
      // Both sheets share one grid cell: the date sheet (22 + 40 + 24 = 86)
      // sets the height, the top sheet (22 + 39 + 24 = 85) stretches to it.
      final date = Container(
        padding: pad,
        decoration: const BoxDecoration(color: _white, borderRadius: bottomR),
        alignment: Alignment.center,
        child: Line(c.a.sale ?? '', SplashFonts.display(size: 40, weight: FontWeight.w600, height: 1, ls: -.02, color: c.ink)),
      );
      final top = Part('td-top',
          origin: Alignment.topLeft,
          child: Container(
            padding: pad,
            decoration: BoxDecoration(color: _white, borderRadius: bottomR, boxShadow: [cssShadow(0, 1, 0, const Color.fromRGBO(29, 36, 51, .08))]),
            alignment: Alignment.center,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              _box(double.infinity, 7, line, BorderRadius.circular(4)),
              const SizedBox(height: 9),
              FractionallySizedBox(widthFactor: .64, child: _box(double.infinity, 7, line, BorderRadius.circular(4))),
              const SizedBox(height: 9),
              FractionallySizedBox(widthFactor: .8, child: _box(double.infinity, 7, line, BorderRadius.circular(4))),
            ]),
          ));
      final art = Part('td-cal',
          child: DropShadow(
            y: 10,
            blur: 18,
            color: const Color.fromRGBO(29, 36, 51, .12),
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 176),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                    decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(12))),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_dot(10, c.bg), _dot(10, c.bg)]),
                  ),
                  Stack(clipBehavior: Clip.none, children: [date, Positioned.fill(child: top)]),
                ]),
              ),
            ),
          ));
      return _col(c, art, pre: 'td', size: 46, gap: 30);
    },
    intro: (c) => [
      _fadeUp('td-cal', 0, 320, 10),
      // The sheet lifts at a corner, then comes away up and to the left.
      Tk('td-top', const [
        Kf(t: Tf(), off: 0, ease: Ease.out),
        Kf(t: Tf(rot: -5, x2: -2, y2: -3), off: .3, ease: Ease.inOut),
        Kf(t: Tf(rot: -20, x2: -36, y2: -34), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 220),
      Tk('td-top', const [Kf(o: 1, off: 0), Kf(o: 1, off: .45, ease: Ease.out), Kf(o: 0, off: 1)], dur: 460, ease: Ease.linear, delay: 220),
      ..._nameIn('td', 440),
    ],
  ),

  // 6 — Five Things ------------------------------------------------------------
  SplashDef(
    id: 'nws-five-things',
    cat: 'news',
    sub: 'briefing',
    name: 'Five Things',
    line: 'Five short lines draw in one after another, each with a small tick in front; the name lands under the list.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fivefold', 'tagline': 'Five things before nine', 'mark': 'check', 'bg': '#14213d', 'ink': '#f4f6fb', 'accent': '#7fd1ae', 'homeBg': '#f5f7fb', 'homeInk': '#14213d'},
    build: (c) {
      const ws = [150.0, 118.0, 140.0, 104.0, 128.0];
      const tvb = Rect.fromLTWH(0, 0, 22, 22);
      Widget row(int i) {
        final w = ws[i];
        return SizedBox(
          height: 22,
          child: Row(children: [
            Part('ft-tick$i',
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: SvgPaint(viewBox: tvb, shapes: [SvgShape.circle(11, 11, 11, fill: c.accent)])),
                    Positioned.fill(child: _drawn('ft-chk$i', tvb, 22, 22, SvgShape.path('M6.5 11.5 9.5 14.5 15.5 8', stroke: c.bg, width: 2.6))),
                  ]),
                )),
            const SizedBox(width: 14),
            _drawn('ft-line$i', Rect.fromLTWH(0, 0, w, 8), w, 8, SvgShape.path('M4 4H${toFixed(w - 4, 0)}', stroke: c.ink, opacity: .4, width: 7)),
          ]),
        );
      }

      final art = SizedBox(
        width: 186,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < ws.length; i++) ...[if (i > 0) const SizedBox(height: 12), row(i)],
        ]),
      );
      return _col(c, art, pre: 'ft', font: 'sans', size: 46, gap: 34);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...[
        Tk('ft-tick$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: i * 70),
        _draw('ft-chk$i', i * 70 + 80, 220, Ease.out),
        _draw('ft-line$i', i * 70 + 60, 320),
      ],
      ..._nameIn('ft', 460),
    ],
  ),

  // 7 — Dawn Sky ---------------------------------------------------------------
  SplashDef(
    id: 'nws-dawn-sky',
    cat: 'news',
    sub: 'briefing',
    name: 'Dawn Sky',
    line: 'The night sky slowly warms to dawn from the horizon up while the logo fades up; the name stays clear throughout.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'First Light', 'tagline': 'Good news to start the day', 'mark': 'spark', 'bg': '#151a33', 'ink': '#fbf7f2', 'accent': '#ffb27a', 'homeBg': '#fbf8f4', 'homeInk': '#151a33'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      const Positioned.fill(
        child: Part('ds-sky',
            child: DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
              Color(0xFF1B2144),
              Color(0xFF2F2D58),
              Color(0xFF4A3A68),
              Color(0xFF8A5670),
              Color(0xFFD98A68),
            ], stops: [
              0,
              .42,
              .62,
              .84,
              1
            ])))),
      ),
      Positioned.fill(
        child: Part('ds-glow',
            child: RadialGlow(colors: [cmix(c.accent, .55, transparent), transparent], at: const Offset(.5, 1), size: const Size(.8, .2), premul: true)),
      ),
      _col(c, Part('ds-mark', child: c.mark(size: 64, color: c.accent)), pre: 'ds', size: 50, gap: 24, tagColor: cmix(c.ink, .86, c.bg)),
    ]),
    intro: (c) => [
      Tk('ds-sky', const [Kf(o: 0), Kf(o: 1)], dur: 850, ease: _calm),
      Tk('ds-glow', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 800, ease: _calm, delay: 50),
      _fadeUp('ds-mark', 120, 520, 12),
      ..._nameIn('ds', 420),
    ],
  ),

  // 8 — Folded Brief -----------------------------------------------------------
  SplashDef(
    id: 'nws-folded-brief',
    cat: 'news',
    sub: 'briefing',
    name: 'Folded Brief',
    line: 'A folded sheet opens once to show "Today" and the date; the logo and the name settle under it.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Foldout',
      'tagline': 'Your brief, ready',
      'mark': 'paper',
      'sale': 'Friday, 14 Nov',
      'bg': '#e9eef5',
      'ink': '#16202e',
      'accent': '#2f6fde',
      'homeBg': '#f7f9fc',
      'homeInk': '#16202e'
    },
    build: (c) {
      // The top half: padding 20 24 10 round "Today" (13 / 1) = 43 tall; it
      // sits above the lower half (z-index 1), so it is painted last.
      const topH = 43.0;
      final top = Part('fb-top',
          origin: Alignment.bottomCenter,
          child: Container(
            decoration: const BoxDecoration(color: _white, borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
            alignment: Alignment.center,
            child: Part('fb-today', child: Line('Today', SplashFonts.sans(size: 13, weight: FontWeight.w700, height: 1, ls: .16, color: c.accent), upper: true)),
          ));
      // The lower half: border-top 1 + padding 10 24 22 round the date (24 / 1.1).
      final bottom = DecoratedBox(
        decoration: const BoxDecoration(color: _white, borderRadius: BorderRadius.vertical(bottom: Radius.circular(12))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 1, child: ColoredBox(color: Color.fromRGBO(22, 32, 46, .08))),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
            child: Center(child: Line(c.a.sale ?? '', SplashFonts.display(size: 24, weight: FontWeight.w600, height: 1.1, ls: -.01, color: c.ink))),
          ),
        ]),
      );
      final sheet = Part('fb-sheet',
          child: DropShadow(
            y: 8,
            blur: 16,
            color: const Color.fromRGBO(22, 32, 46, .12),
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 210),
                child: Stack(clipBehavior: Clip.none, children: [
                  Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [const SizedBox(height: topH), bottom]),
                  Positioned(left: 0, right: 0, top: 0, height: topH, child: top),
                ]),
              ),
            ),
          ));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        sheet,
        const SizedBox(height: 28),
        Part('fb-mark', child: c.mark(size: 52, color: c.accent)),
      ]);
      return _col(c, art, pre: 'fb', size: 46, gap: 24);
    },
    intro: (c) => [
      _fadeIn('fb-sheet', 0, 220),
      // One unfold, about the crease; the top half's face shows once it is past upright.
      Tk('fb-top', const [Kf(t: Tf(persp: 700, rotX: -180)), Kf(t: Tf(persp: 700, rotX: 0))], dur: 560, ease: Ease.out, delay: 100),
      Tk('fb-today', const [Kf(o: 0, off: 0), Kf(o: 0, off: .3), Kf(o: 1, off: .5), Kf(o: 1, off: 1)], dur: 560, ease: Ease.linear, delay: 100),
      _fadeUp('fb-mark', 380, 320, 8),
      ..._nameIn('fb', 460),
    ],
  ),

  // 9 — Edition Stamp ----------------------------------------------------------
  SplashDef(
    id: 'nws-edition-stamp',
    cat: 'news',
    sub: 'briefing',
    name: 'Edition Stamp',
    line: 'A press line: two rules draw out from "Edition", then an ink roller runs across and prints today\'s number between them; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Daybook',
      'tagline': 'Today\'s edition is in',
      'mark': 'paper',
      'sale': 'No. 214',
      'bg': '#f6f0e4',
      'ink': '#231c16',
      'accent': '#a8322d',
      'homeBg': '#fcf9f3',
      'homeInk': '#231c16'
    },
    build: (c) {
      // A printer's folio line: a split top rule round "Edition", the number
      // printed level between it and a double bottom rule. The art is
      // min-width 248, or the number's box (text + 6 px a side) if wider.
      final sale = c.a.sale ?? '';
      final numSt = SplashFonts.display(size: 36, weight: FontWeight.w600, height: 1.1, ls: -.01, color: c.accent);
      final numW = SplashFonts.measure(sale, size: 36, weight: FontWeight.w600, ls: -.01) + 12;
      final artW = math.max(248.0, numW);
      const numH = 36 * 1.1;
      Widget rule(String part, Alignment origin) => Expanded(child: Part(part, origin: origin, child: _box(double.infinity, 2, c.accent)));
      final art = SizedBox(
        width: artW,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            rule('es-rl', Alignment.centerRight),
            const SizedBox(width: 12),
            Part('es-label', child: Line('Edition', SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1, ls: .22, color: c.accent), upper: true)),
            const SizedBox(width: 12),
            rule('es-rr', Alignment.centerLeft),
          ]),
          const SizedBox(height: 14),
          Stack(clipBehavior: Clip.none, children: [
            Part('es-num', child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: SizedBox(height: numH, child: Line(sale, numSt)))),
            // The roller: a wrapper as wide as the number moved by its own
            // width; the bar at its right edge (left 100 %, margin −3).
            Positioned.fill(
              child: Part('es-run',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      right: -3,
                      top: -6,
                      bottom: -6,
                      width: 6,
                      child: Part('es-roller', child: _box(6, numH + 12, c.accent, BorderRadius.circular(3))),
                    ),
                  ])),
            ),
          ]),
          const SizedBox(height: 12),
          Part('es-base',
              child: SizedBox(
                width: artW,
                height: 5,
                child: Stack(children: [
                  Positioned(left: 0, right: 0, top: 0, height: 2, child: _box(artW, 2, c.accent)),
                  Positioned(left: 0, right: 0, top: 4, height: 1, child: _box(artW, 1, c.accent)),
                ]),
              )),
        ]),
      );
      return _col(c, art, pre: 'es', size: 48, gap: 34);
    },
    intro: (c) {
      Tk grow(String part, num delay) => Tk(part, const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.inOut, delay: delay.toDouble());
      return [
        _fadeIn('es-label', 20, 240),
        grow('es-rl', 60),
        grow('es-rr', 60),
        grow('es-base', 160),
        // The roller crosses left to right and the number is printed behind it.
        Tk('es-num', const [Kf(clip: ClipInset(Len(-8), Len(0, 1), Len(-8), Len(0))), Kf(clip: ClipInset(Len(-8), Len(0), Len(-8), Len(0)))], dur: 440, ease: Ease.inOut, delay: 260),
        Tk('es-run', const [Kf(t: Tf(xp: -1)), Kf(t: Tf())], dur: 440, ease: Ease.inOut, delay: 260),
        Tk('es-roller', const [Kf(o: 0, off: 0), Kf(o: 1, off: .1), Kf(o: 1, off: .7), Kf(o: 0, off: 1)], dur: 440, ease: Ease.linear, delay: 260),
        ..._nameIn('es', 520),
      ];
    },
  ),

  // 10 — Seven O'Clock ---------------------------------------------------------
  SplashDef(
    id: 'nws-seven-oclock',
    cat: 'news',
    sub: 'briefing',
    name: 'Seven O\'Clock',
    line: 'A clock face appears and its two hands sweep round to seven, settling with a soft overshoot; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Earlylight', 'tagline': 'Your seven o\'clock briefing', 'mark': 'check', 'bg': '#1e2a3a', 'ink': '#f5f1e8', 'accent': '#f2b56b', 'homeBg': '#f8f6f1', 'homeInk': '#1e2a3a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      // Four ticks at 12, 3, 6, 9: r 58 → 66 about (75, 75), toFixed(1).
      const ticks = 'M75 17L75 9M133 75L141 75M75 133L75 141M17 75L9 75';
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // No stroke-linecap on the face: SVG's butt.
          Positioned.fill(
              child: _drawn('so7-face', vb, 150, 150,
                  SvgShape.circle(75, 75, 72, stroke: c.ink, opacity: .3, width: 4, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter))),
          Positioned.fill(child: Part('so7-ticks', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(ticks, stroke: c.ink, opacity: .55, width: 4)]))),
          // transform-origin 3.5px 40px / 2px 58px: both turn about (75, 75).
          // border-radius 4 on a 7 px width is scaled to 3.5 (CSS).
          Positioned(
              left: 71.5,
              top: 35,
              width: 7,
              height: 46,
              child: Part('so7-h', origin: const Alignment(0, 40 / 46 * 2 - 1), child: _box(7, 46, c.ink, BorderRadius.circular(3.5)))),
          Positioned(
              left: 73,
              top: 17,
              width: 4,
              height: 64,
              child: Part('so7-m', origin: const Alignment(0, 58 / 64 * 2 - 1), child: _box(4, 64, c.accent, BorderRadius.circular(2)))),
          Positioned(left: 68, top: 68, child: Part('so7-hub', child: _dot(14, c.accent))),
        ]),
      );
      return _col(c, art, pre: 'so7', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('so7-face', 0, 420, Ease.out),
      _fadeIn('so7-ticks', 80, 300),
      _fadeIn('so7-hub', 60, 220),
      _fadeIn('so7-h', 60, 200),
      _fadeIn('so7-m', 60, 200),
      // Seven: the hour hand at 210°, the minute hand at twelve; a soft spring.
      Tk('so7-h', const [Kf(t: Tf(rot: 140)), Kf(t: Tf(rot: 210))], spring: Spring.soft, delay: 100),
      Tk('so7-m', const [Kf(t: Tf(rot: -160)), Kf(t: Tf(rot: 0))], spring: Spring.soft, delay: 140),
      ..._nameIn('so7', 440),
    ],
  ),
];
