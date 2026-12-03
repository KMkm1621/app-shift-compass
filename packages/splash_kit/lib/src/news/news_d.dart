// News and magazines splashes D (variants/nws-d.js) — business & markets,
// sports news. Markets are precise and neutral: candles and bars in the
// brand's own tones, never a red/green up-down meaning. Sports news is
// energetic but clean. Frame 0 is background only, the name lands last and
// holds still.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the nws-d.js helpers) -----------------------------------

/// nws-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// nws-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// nws-d.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// nws-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// nws-d.js `col`: an object, the name (margin-top [gap]), the tagline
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

/// nws-d.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

Color _alpha(Color c, double a) => c.withValues(alpha: c.a * a);

const _tnum = [ui.FontFeature.tabularFigures()];

/// `{opacity: 0, transform: scale(.9)} → {opacity: 1, transform: scale(1)}`,
/// 340 ms ease-out (the mark's arrival in most of this file).
Tk _markIn(String part, num delay) => Tk(part, const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: delay);

// ---- Goal net path ------------------------------------------------------------

final String _netD = () {
  final b = StringBuffer();
  for (var x = 40; x <= 180; x += 20) {
    b.write('M$x 22V138');
  }
  for (var y = 42; y <= 122; y += 20) {
    b.write('M22 ${y}H198');
  }
  return b.toString();
}();

final List<SplashDef> newsD = [
  // ===================== BUSINESS & MARKETS ===================================

  // 1 — Candles ----------------------------------------------------------------
  SplashDef(
    id: 'nws-candles',
    cat: 'news',
    sub: 'markets',
    name: 'Candles',
    line: 'Five candles in the brand’s tones grow one after another, then slide together into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ledgerly', 'tagline': 'Markets, read calmly', 'mark': 'book', 'bg': '#0e1524', 'ink': '#e9eef8', 'accent': '#9db7e8', 'homeBg': '#f5f7fb', 'homeInk': '#0e1524'},
    build: (c) {
      // [body height, body centre y] — shapes only; colour alternates brand tones.
      const cs = [(46.0, 70.0), (70.0, 58.0), (40.0, 74.0), (88.0, 52.0), (60.0, 62.0)];
      final art = SizedBox(
        width: 220,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < cs.length; i++)
            Positioned(
              left: 12 + i * 44.0,
              top: 0,
              width: 20,
              height: 130,
              child: Part('cd-c$i',
                  child: Part(
                    'cd-g$i',
                    // transform-origin: 10px y on the 20 × 130 box.
                    origin: Alignment(0, cs[i].$2 / 65 - 1),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 9,
                        top: cs[i].$2 - cs[i].$1 / 2 - 14,
                        child: _box(2, cs[i].$1 + 28, _alpha(i.isOdd ? c.ink : c.accent, .55), BorderRadius.circular(1)),
                      ),
                      Positioned(left: 0, top: cs[i].$2 - cs[i].$1 / 2, child: _box(20, cs[i].$1, i.isOdd ? c.ink : c.accent, BorderRadius.circular(4))),
                    ]),
                  )),
            ),
          Positioned(left: 74, top: 29, child: Part('cd-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'cd', size: 48, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...[
        Tk('cd-g$i', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: i * 55),
        // They gather toward the centre and hand over to the mark.
        Tk('cd-c$i', [const Kf(o: 1, t: Tf(x: 0, s: 1)), Kf(o: 0, t: Tf(x: 110 - (12 + i * 44 + 10), s: .5))], dur: 300, ease: Ease.out, delay: 470),
      ],
      _markIn('cd-mark', 560),
      ..._nameIn('cd', 560),
    ],
  ),

  // 2 — Index Roll -------------------------------------------------------------
  SplashDef(
    id: 'nws-index-roll',
    cat: 'news',
    sub: 'markets',
    name: 'Index Roll',
    line: 'The digits of an index value roll into place like a counter, then the number steps aside for the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Plumbline', 'tagline': 'The day’s numbers, plainly', 'mark': 'globe', 'sale': '4,812.60', 'bg': '#f4f2ec', 'ink': '#14181f', 'accent': '#3c5a8a', 'homeBg': '#ffffff', 'homeInk': '#14181f'},
    build: (c) {
      const fs = 52.0;
      // font: 700 52px/1 Inter, −.02em, tabular figures, accent.
      final st = SplashFonts.sans(size: fs, weight: FontWeight.w700, height: 1, ls: -.02, color: c.accent).copyWith(fontFeatures: _tnum);
      var di = 0;
      final chars = <Widget>[];
      for (final ch in (c.a.sale ?? '').split('')) {
        if (RegExp(r'\d').hasMatch(ch)) {
          // A 52 px window (overflow: hidden) over a strip of 0–9, 0–9.
          chars.add(RollWindow(
            height: fs,
            child: Part('ir-strip${di++}',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (var k = 0; k < 20; k++) SizedBox(height: fs, child: Line('${k % 10}', st)),
                ])),
          ));
        } else {
          chars.add(SizedBox(height: fs, child: Line(ch, st)));
        }
      }
      final art = SizedBox(
        width: 300,
        height: 76,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            right: 0,
            top: 12,
            height: fs,
            child: Part('ir-num', child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: chars)),
          ),
          Positioned(left: 114, top: 2, child: Part('ir-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'ir', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) {
      const fs = 52.0;
      final digits = [for (final m in RegExp(r'\d').allMatches(c.a.sale ?? '')) int.parse(m.group(0)!)];
      return [
        // One track for the number: in, hold while it rolls, then up and out.
        Tk('ir-num', const [
          Kf(o: 0, t: Tf(y: 6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0), off: .22),
          Kf(o: 1, t: Tf(y: 0), off: .78, ease: Ease.exit),
          Kf(o: 0, t: Tf(y: -14), off: 1),
        ], dur: 760, ease: Ease.linear),
        for (var i = 0; i < digits.length; i++)
          Tk('ir-strip$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -(10 + digits[i]) * fs))], dur: 440 + i * 30, ease: Ease.out, delay: 20 + i * 25),
        Tk('ir-mark', const [Kf(o: 0, t: Tf(y: 10, s: .94)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 640),
        ..._nameIn('ir', 560),
      ];
    },
  ),

  // 3 — Symbol Ticker ----------------------------------------------------------
  SplashDef(
    id: 'nws-symbol-ticker',
    cat: 'news',
    sub: 'markets',
    name: 'Symbol Ticker',
    line: 'Under a still logo, a thin ticker band slides a few made-up symbols past and comes to rest.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'categories'],
    args: const {
      'brand': 'Tapewise',
      'tagline': 'Every symbol, one feed',
      'mark': 'monogram',
      'categories': ['ARVO', 'LUMN', 'KESTR'],
      'bg': '#101418',
      'ink': '#eef1f4',
      'accent': '#c9b37e',
      'homeBg': '#f6f6f4',
      'homeInk': '#101418',
    },
    build: (c) {
      final syms = c.a.categories.take(3).toList();
      final run = [...syms, ...syms, ...syms, ...syms];
      final line = cmix(c.ink, .22, transparent);
      // display:flex; align-items:center; gap:16px — a symbol, then a dot.
      final row = <Widget>[];
      for (var i = 0; i < run.length; i++) {
        if (i > 0) row.add(const SizedBox(width: 16));
        row.add(Line(run[i], SplashFonts.grotesk(size: 14, weight: FontWeight.w700, height: 1, ls: .08, color: i % syms.length == 0 ? c.accent : c.ink)));
        row.add(const SizedBox(width: 16));
        row.add(_dot(4, _alpha(c.ink, .4)));
      }
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('st-mark', child: c.mark(size: 72, color: c.ink)),
        const SizedBox(height: 22),
        Part(
          'st-band',
          child: SizedBox(
            width: 300,
            height: 38,
            child: Stack(clipBehavior: Clip.none, children: [
              // The run is placed in the padding box (inside the 1 px
              // borders, box-sizing: border-box) and clipped to it.
              Positioned(
                left: 0,
                right: 0,
                top: 1,
                bottom: 1,
                child: ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      height: 38,
                      child: Part('st-run', child: Row(mainAxisSize: MainAxisSize.min, children: row)),
                    ),
                  ]),
                ),
              ),
              Positioned(left: 0, right: 0, top: 0, height: 1, child: ColoredBox(color: line)),
              Positioned(left: 0, right: 0, bottom: 0, height: 1, child: ColoredBox(color: line)),
            ]),
          ),
        ),
      ]);
      return _col(c, art, pre: 'st', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('st-mark', 0, 260),
      Tk('st-band', [Kf(o: 0, clip: ClipInset.pct(0, .5, 0, .5)), Kf(o: 1, clip: ClipInset.full)], dur: 320, ease: Ease.out, delay: 60),
      // The tape passes and slows to rest (no loop, no flicker).
      Tk('st-run', const [Kf(t: Tf(x: 60)), Kf(t: Tf(x: -150))], dur: 760, ease: Ease.out, delay: 60),
      ..._nameIn('st', 480),
    ],
  ),

  // 4 — Bar Rise ---------------------------------------------------------------
  SplashDef(
    id: 'nws-bar-rise',
    cat: 'news',
    sub: 'markets',
    name: 'Bar Rise',
    line: 'Three bars grow up in turn; the tallest carries the name up on its top and stops.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Halvard', 'tagline': 'Business news that adds up', 'mark': 'monogram', 'bg': '#f2efe8', 'ink': '#1b2433', 'accent': '#b08d57', 'homeBg': '#faf8f3', 'homeInk': '#1b2433'},
    build: (c) {
      const r = BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6), bottomRight: Radius.circular(2), bottomLeft: Radius.circular(2));
      Widget bar(String part, double h, Color bg) => Part(part, origin: Alignment.bottomCenter, child: _box(52, h, bg, r));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('br2-ride',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part('br2-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
                const SizedBox(height: 12),
                Part('br2-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ])),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
              bar('br2-l', 70, cmix(c.accent, .45, c.bg)),
              const SizedBox(width: 14),
              bar('br2-m', 150, c.ink),
              const SizedBox(width: 14),
              bar('br2-r', 104, c.accent),
            ]),
          ),
        ]),
      );
    },
    intro: (c) {
      Tk grow(String part, num delay, int dur) => Tk(part, const [
            Kf(o: 0, t: Tf(sy: 0), off: 0),
            Kf(o: 1, t: Tf(sy: .04), off: .04),
            Kf(o: 1, t: Tf(sy: 1), off: 1),
          ], dur: dur, ease: Ease.out, delay: delay);
      return [
        grow('br2-l', 0, 420),
        grow('br2-r', 90, 460),
        grow('br2-m', 200, 600),
        // The text rides on the middle bar's top: same start, length and curve.
        Tk('br2-ride', const [Kf(t: Tf(y: 170)), Kf(t: Tf(y: 0))], dur: 600, ease: Ease.out, delay: 200),
        Tk('br2-word', const [Kf(o: 0), Kf(o: 1)], dur: 360, ease: Ease.out, delay: 300),
        _fadeUp('br2-tag', 640, 300, 6),
      ];
    },
  ),

  // 5 — Paper Wash -------------------------------------------------------------
  SplashDef(
    id: 'nws-paper-wash',
    cat: 'news',
    sub: 'markets',
    name: 'Paper Wash',
    line: 'A warm paper tone in the brand’s tint wipes across the screen and a serif masthead settles between two rules.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Inkwell Weekly', 'tagline': 'Business, at reading pace', 'mark': 'paper', 'bg': '#2a241d', 'ink': '#231e18', 'accent': '#eadfc6', 'homeBg': '#f7f2e6', 'homeInk': '#231e18'},
    build: (c) {
      // height 0 + border-top 2 + padding-top 3 + border-bottom 1 = 6 px.
      Widget rule(String part) => Part(part,
          child: SizedBox(
            height: 6,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: 2, child: ColoredBox(color: c.ink)),
              const SizedBox(height: 3),
              SizedBox(height: 1, child: ColoredBox(color: c.ink)),
            ]),
          ));
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(child: Part('pw-paper', child: ColoredBox(color: c.accent))),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // display:grid; gap:18px; min-width:260px — the rules span the
            // column (the wider of 260 and the name), the name centred in it.
            Stack(clipBehavior: Clip.none, children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 260),
                  child: Part('pw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
                ),
              ),
              Positioned(left: 0, right: 0, top: 0, child: rule('pw-r1')),
              Positioned(left: 0, right: 0, bottom: 0, child: rule('pw-r2')),
            ]),
            const SizedBox(height: 6),
            Part('pw-tag', child: Line(c.a.tagline, SplashFonts.tag(cmix(c.ink, .8, c.accent)))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('pw-paper', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.full)], dur: 520, ease: Ease.inOut),
      Tk('pw-paper', const [Kf(o: 0), Kf(o: 1)], dur: 80, ease: Ease.out),
      Tk('pw-r1', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 380, ease: Ease.inOut, delay: 360),
      Tk('pw-r2', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 380, ease: Ease.inOut, delay: 420),
      _blurIn('pw-word', 460, 400, 6),
      _fadeUp('pw-tag', 600, 320, 6),
    ],
  ),

  // ===================== SPORTS NEWS ==========================================

  // 6 — Goal Net ---------------------------------------------------------------
  SplashDef(
    id: 'nws-goal-net',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Goal Net',
    line: 'A ball arcs up from below into a drawn goal, the net gives once, and the name lands under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Netbound', 'tagline': 'Every goal, as it lands', 'mark': 'monogram', 'bg': '#0b3326', 'ink': '#ffffff', 'accent': '#d8ff4a', 'homeBg': '#f4f8f5', 'homeInk': '#0b3326'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 146);
      final art = SizedBox(
        width: 220,
        height: 146,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin: 110px 22px.
          Positioned.fill(
            child: Part('gn-net',
                origin: const Alignment(0, 22 / 73 - 1),
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_netD, stroke: c.ink, width: 1.5, opacity: .32, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(
            child: Part.builder('gn-frame', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M20 142V20H200V142', stroke: c.ink, width: 6)])),
          ),
          Positioned(
            left: 97,
            top: 84,
            width: 26,
            height: 26,
            child: Part('gn-bx',
                child: Part('gn-by',
                    child: Part('gn-ball',
                        child: Stack(children: [
                          _dot(26, c.accent),
                          Positioned.fill(child: InsetShadow(x: -4, y: -4, color: cmix(c.bg, .22, transparent), oval: true)),
                        ])))),
          ),
        ]),
      );
      return _col(c, art, pre: 'gn', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('gn-frame', 0, 380, Ease.out),
      _fadeIn('gn-net', 80, 300),
      // The arc: x eases out, y rises then settles into the net.
      Tk('gn-bx', const [Kf(t: Tf(x: -150)), Kf(t: Tf(x: 0))], dur: 480, ease: Ease.out, delay: 140),
      Tk('gn-by', const [
        Kf(t: Tf(y: 170, s: 1.35), off: 0, ease: Ease.out),
        Kf(t: Tf(y: -34, s: 1.1), off: .55, ease: Ease.inOut),
        Kf(t: Tf(y: 0, s: 1), off: 1),
      ], dur: 480, ease: Ease.linear, delay: 140),
      Tk('gn-ball', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 140),
      // The net gives once, back and out.
      Tk('gn-net', const [
        Kf(t: Tf(sx: 1, sy: 1), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: .95, sy: 1.04), off: .35, ease: Ease.inOut),
        Kf(t: Tf(sx: 1, sy: 1), off: 1),
      ], dur: 420, ease: Ease.linear, delay: 560),
      ..._nameIn('gn', 560),
    ],
  ),

  // 7 — Pitch Lines ------------------------------------------------------------
  SplashDef(
    id: 'nws-pitch-lines',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Pitch Lines',
    line: 'Pitch markings draw on, then fade away and leave the centre circle as the ring round the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Midfield', 'tagline': 'Matchday, start to finish', 'mark': 'monogram', 'bg': '#11402c', 'ink': '#f4fff6', 'accent': '#e6ff70', 'homeBg': '#f5faf6', 'homeInk': '#11402c'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 280, 176);
      // stroke-linecap: round on the <svg>; stroke-linejoin is SVG's miter.
      // The group's stroke-opacity .7 is inherited by each line on its own.
      final lines = [
        SvgShape.rect(4, 4, 272, 168, rx: 4, stroke: c.ink, width: 3, opacity: .7, join: StrokeJoin.miter),
        SvgShape.path('M140 4V172', stroke: c.ink, width: 3, opacity: .7, join: StrokeJoin.miter),
        SvgShape.path('M4 48H40V128H4', stroke: c.ink, width: 3, opacity: .7, join: StrokeJoin.miter),
        SvgShape.path('M276 48H240V128H276', stroke: c.ink, width: 3, opacity: .7, join: StrokeJoin.miter),
      ];
      final art = SizedBox(
        width: 280,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('pl-field',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < lines.length; i++)
                    Positioned.fill(child: Part.builder('pl-d$i', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [lines[i]]))),
                ])),
          ),
          Positioned.fill(
            child: Part.builder('pl-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(140, 88, 46, stroke: c.accent, width: 4, start: -90, join: StrokeJoin.miter)])),
          ),
          Positioned(left: 112, top: 60, child: Part('pl-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pl', font: 'grotesk', size: 48, gap: 20);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) _draw('pl-d$i', i * 50, 380, Ease.inOut),
      _draw('pl-ring', 160, 420, Ease.inOut),
      Tk('pl-field', const [Kf(o: 1), Kf(o: 0)], dur: 280, ease: Ease.exit, delay: 560),
      _markIn('pl-mark', 520),
      ..._nameIn('pl', 560),
    ],
  ),

  // 8 — Shot Clock -------------------------------------------------------------
  SplashDef(
    id: 'nws-shot-clock',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Shot Clock',
    line: 'A shot-clock box counts 3, 2, 1 with each digit sliding up, and the logo takes its place on zero.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Buzzer', 'tagline': 'Scores before the horn', 'mark': 'monogram', 'bg': '#14161c', 'ink': '#ffffff', 'accent': '#ff8a3d', 'homeBg': '#f7f7f8', 'homeInk': '#14161c'},
    build: (c) {
      final st = SplashFonts.grotesk(size: 68, weight: FontWeight.w700, height: 1, color: c.accent).copyWith(fontFeatures: _tnum);
      final art = Part(
        'sc-box',
        child: SizedBox(
          width: 128,
          height: 104,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: ColoredBox(color: cmix(c.ink, .07, transparent))),
              Positioned.fill(child: InsetShadow(spread: 2, color: cmix(c.ink, .22, transparent), radius: 18)),
              for (var i = 0; i < 3; i++) Positioned.fill(child: Part('sc-d$i', child: Center(child: Line('${3 - i}', st)))),
              Positioned(left: 32, top: 20, child: Part('sc-mark', child: c.mark(size: 64, color: c.ink))),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'sc', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) {
      Tk step(String part, num delay) => Tk(part, const [
            Kf(o: 0, t: Tf(y: 22), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(y: 0), off: .36),
            Kf(o: 1, t: Tf(y: 0), off: .66, ease: Ease.exit),
            Kf(o: 0, t: Tf(y: -22), off: 1),
          ], dur: 300, ease: Ease.linear, delay: delay);
      return [
        _fadeIn('sc-box', 0, 200),
        for (var i = 0; i < 3; i++) step('sc-d$i', 20 + i * 200),
        Tk('sc-mark', const [Kf(o: 0, t: Tf(y: 16, s: .92)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 600),
        ..._nameIn('sc', 560),
      ];
    },
  ),

  // 9 — Ball Arc ---------------------------------------------------------------
  SplashDef(
    id: 'nws-ball-arc',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Ball Arc',
    line: 'A ball flies over the name leaving a dotted arc and lands at its end as a full stop.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lobline', 'tagline': 'Sport, the moment it happens', 'mark': 'monogram', 'bg': '#f6f4ee', 'ink': '#151a22', 'accent': '#ff6a2b', 'homeBg': '#ffffff', 'homeInk': '#151a22'},
    build: (c) {
      // The arc is a quadratic Bézier with its control point midway, so its x is
      // linear in t: a horizontal clip reveal and an x slide stay on the ball.
      const w = 240.0, h = 120.0;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // The box is the name's own width (a grid item, justify-items:
          // center): the arc at left calc(100% + 11px − 240px) = right −11,
          // the ball at left calc(100% + 2px) = right −20 (18 wide).
          Stack(clipBehavior: Clip.none, children: [
            Positioned(
              right: -11,
              top: 36 - h,
              width: w,
              height: h,
              child: Part('ba-arc',
                  child: SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, w, h),
                      width: w,
                      height: h,
                      shapes: [SvgShape.path('M0 ${h}Q${w / 2} ${-h} $w $h', stroke: c.accent, width: 3, dash: const [0, 9])])),
            ),
            Part('ba-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
            Positioned(
              right: -20,
              top: 27,
              width: 18,
              height: 18,
              child: Part('ba-bx', child: Part('ba-by', child: Part('ba-ball', child: _dot(18, c.accent)))),
            ),
          ]),
          const SizedBox(height: 14),
          Part('ba-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const w = 240.0, h = 120.0, dur = 620, d0 = 60;
      final ys = [
        for (var i = 0; i <= 12; i++) Kf(t: Tf(y: toFixed(h * ((1 - 2 * i / 12) * (1 - 2 * i / 12)) - h, 1)), off: i / 12),
      ];
      return [
        Tk('ba-arc', const [Kf(clip: ClipInset(Len(-10), Len.pct(1), Len(-10), Len(0))), Kf(clip: ClipInset(Len(-10), Len(0), Len(-10), Len(0)))], dur: dur, ease: Ease.inOut, delay: d0),
        Tk('ba-arc', const [Kf(o: 1, off: 0), Kf(o: 1, off: .55, ease: Ease.out), Kf(o: 0, off: 1)], dur: 900, ease: Ease.linear, delay: d0),
        Tk('ba-bx', const [Kf(t: Tf(x: -w)), Kf(t: Tf(x: 0))], dur: dur, ease: Ease.inOut, delay: d0),
        Tk('ba-by', ys, dur: dur, ease: Ease.inOut, delay: d0),
        // Lands: a small squash, then rests as the full stop.
        Tk('ba-ball', const [
          Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .1),
          Kf(o: 1, t: Tf(s: 1), off: .74, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 2, sx: .72, sy: .5), off: .84, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0, s: .56), off: 1),
        ], dur: 840, ease: Ease.linear, delay: d0),
        _blurIn('ba-word', 360, 420, 6),
        _fadeUp('ba-tag', 520, 320, 6),
      ];
    },
  ),

  // 10 — Jersey Number ---------------------------------------------------------
  SplashDef(
    id: 'nws-jersey-number',
    cat: 'news',
    sub: 'sportsnews',
    name: 'Jersey Number',
    line: 'A big block shirt number slides in, pauses at the centre and slides on, leaving the logo in its place.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Kitroom', 'tagline': 'Your team, every day', 'mark': 'monogram', 'sale': '10', 'bg': '#1a2a6c', 'ink': '#ffffff', 'accent': '#ffd23f', 'homeBg': '#f6f7fb', 'homeInk': '#1a2a6c'},
    build: (c) {
      final st = SplashFonts.grotesk(size: 170, weight: FontWeight.w700, height: 1, ls: -.04, color: c.accent).copyWith(shadows: cssTextShadows([(7, 7, 0, cmix(c.ink, .22, transparent))]));
      final art = SizedBox(
        width: 300,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: -46, height: 188, child: Part('jn-num', child: Center(child: Line(c.a.sale ?? '', st)))),
          Positioned(left: 114, top: 12, child: Part('jn-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'jn', font: 'grotesk', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('jn-num', const [
        Kf(o: 0, t: Tf(x: 110), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 0), off: .46),
        Kf(o: 1, t: Tf(x: 0), off: .6, ease: Ease.exit),
        Kf(o: 0, t: Tf(x: -110), off: 1),
      ], dur: 780, ease: Ease.linear),
      _markIn('jn-mark', 560),
      ..._nameIn('jn', 560),
    ],
  ),
];
