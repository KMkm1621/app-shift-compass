// News splashes C (variants/nws-c.js) — magazines, newsletters and markets.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Newsletters are calm and personal; markets precise and trustworthy — lines
// and bars in the brand colours that never imply a move; a typed caret blinks
// once at most and is gone before the intro ends.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the nws-c.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);

/// nws-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// nws-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// nws-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// One key of `tl()`: an absolute time plus the properties at it.
typedef _K = At;

/// nws-c.js `tl(c, el, keys)`: one multi-step animation from absolute times
/// (each segment eases [Ease.out] unless its key says otherwise).
Tk _tl(String part, List<_K> keys) => Tk.tl(part, keys);

/// nws-c.js `cut`: switches a part on at [on] (and off at [off]) — a hard
/// cut, no fade; one linear track from 0 to [end].
Tk _cut(String part, double on, double? off, double end) => Tk.cut(part, on, off, end);

/// nws-c.js `col`: an object, the name (margin-top [gap]), the tagline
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

/// nws-c.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// An absolutely placed bar (`<i style="position:absolute;left;right;top;height">`) in a box [w] wide.
Widget _bar(double w, double left, double right, double top, double h, Color color, double r) =>
    Positioned(left: left, top: top, width: w - left - right, height: h, child: _box(w - left - right, h, color, BorderRadius.circular(r)));

/// The pull-quote comma ("9"), drawn in a 46 × 36 box at x 0 and x 24.
const _commaD = 'M1 11a10 10 0 1 1 20 1c0 11-6 19-15 23l-2-3.4c5-3 8-7 8.6-11.4A10 10 0 0 1 1 11z';

/// The level sparkline of Market Line: it starts and ends on the same level.
const _lineD = 'M4 44C18 44 22 30 34 30S50 52 64 52S80 24 94 24S112 46 124 46S140 36 150 40S164 44 176 44';

/// Terminal's set sequence: letters and figures, never a price.
const _seq = 'K7R2M9X4T1V8N3Z6H5';

List<String> _chars(String s) => [for (final r in s.runes) String.fromCharCode(r)];

final List<SplashDef> newsC = [
  // ===================== MAGAZINES ============================================

  // 1 — Pull Quotes ------------------------------------------------------------
  SplashDef(
    id: 'nws-pull-quotes',
    cat: 'news',
    sub: 'magazines',
    name: 'Pull Quotes',
    line: 'Two large quote marks slide in from the sides and close on the corners of the name and tagline, like a pull quote.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Parlance', 'tagline': 'Long reads, beautifully made', 'mark': 'book', 'bg': '#f3eee6', 'ink': '#141210', 'accent': '#8b1e3f', 'homeBg': '#faf7f2', 'homeInk': '#141210'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 46, 36);
      // The svg (46 × 36 drawn at 57.5 × 45); the opening pair is the
      // closing one turned half round (about its centre). The marks sit on
      // rows of their own, top left and bottom right of a 264 px block.
      Widget pair(bool flip) {
        Widget svg = SvgPaint(viewBox: vb, width: 57.5, height: 45, shapes: [
          SvgShape.path(_commaD, fill: c.accent),
          SvgShape.path(_commaD, fill: c.accent, xf: const SvgXf(x: 24)),
        ]);
        if (flip) svg = Transform.rotate(angle: math.pi, child: svg);
        return svg;
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 264, child: Align(alignment: Alignment.centerLeft, child: Part('pq-l', child: pair(true)))),
          const SizedBox(height: 10),
          Part('pq-word', child: Line(c.a.brand, SplashFonts.display(size: 50, color: c.ink, height: 1.05, ls: -.02))),
          const SizedBox(height: 16),
          Part('pq-rule', child: _box(56, 2, c.accent)),
          const SizedBox(height: 12),
          Part('pq-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 12),
          SizedBox(width: 264, child: Align(alignment: Alignment.centerRight, child: Part('pq-r', child: pair(false)))),
        ]),
      );
    },
    intro: (c) => [
      // The marks travel in from wide apart and close on the name.
      Tk('pq-l', const [Kf(o: 0, t: Tf(x: -70)), Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out),
      Tk('pq-r', const [Kf(o: 0, t: Tf(x: 70)), Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out, delay: 60),
      _blurIn('pq-word', 300, 420, 6),
      Tk('pq-rule', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 380, ease: Ease.inOut, delay: 420),
      _fadeUp('pq-tag', 480, 320, 6),
    ],
  ),

  // ===================== NEWSLETTERS ==========================================

  // 2 — Envelope ---------------------------------------------------------------
  SplashDef(
    id: 'nws-envelope',
    cat: 'news',
    sub: 'newsletters',
    name: 'Envelope',
    line: 'An envelope fades in, its flap folds open and a letter rises out of it bearing the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkwell', 'tagline': 'Your newsletters, in one place', 'mark': 'paper', 'bg': '#fff8ee', 'ink': '#2a2118', 'accent': '#c2410c', 'homeBg': '#fffdf8', 'homeInk': '#2a2118'},
    build: (c) {
      const w = 200.0, h = 128.0, lt = 70.0; // envelope box; letter top above it
      Color tint(double p) => cmix(c.accent, p / 100, c.bg);
      const lineC = Color.fromRGBO(0, 0, 0, .09);
      final art = SizedBox(
        width: w,
        height: h + lt,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: lt, width: w, height: h, child: Part('en-env', child: _box(w, h, tint(30), BorderRadius.circular(10)))),
          Positioned(
            left: 0,
            top: lt,
            width: w,
            height: 74,
            child: Part('en-flap',
                origin: Alignment.topCenter,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 74), width: 200, height: 74, shapes: [SvgShape.path('M4 0H196L108 68Q100 74 92 68Z', fill: tint(46))])),
          ),
          Positioned(
            left: 22,
            top: 0,
            width: 156,
            height: lt + 96,
            child: Part('en-letter',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _white,
                    borderRadius: BorderRadius.circular(8),
                    // CSS order: the first is on top (Flutter paints the first at the bottom).
                    boxShadow: [cssShadow(0, 6, 18, const Color.fromRGBO(0, 0, 0, .08)), cssShadow(0, 1, 0, const Color.fromRGBO(0, 0, 0, .06))],
                  ),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: 46, top: 14, child: Part('en-mark', child: c.mark(size: 64, color: c.accent))),
                    _bar(156, 30, 30, 94, 4, lineC, 2),
                    _bar(156, 30, 56, 106, 4, lineC, 2),
                  ]),
                )),
          ),
          Positioned(
            left: 0,
            top: lt,
            width: w,
            height: h,
            child: Part('en-front',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 128), width: 200, height: 128, shapes: [
                  SvgShape.path('M0 18L100 78L200 18V118Q200 128 190 128H10Q0 128 0 118Z', fill: tint(38)),
                  // No stroke-linecap: SVG's butt.
                  SvgShape.path('M0 128L84 70M200 128L116 70', stroke: tint(52), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'en', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeUp('en-env', 0, 300, 8),
      _fadeUp('en-front', 0, 300, 8),
      // The flap: closed (pointing down), folds back over the top edge.
      _tl('en-flap', [
        const _K(0, o: 0, t: Tf(y: 8, sy: 1)),
        const _K(300, o: 1, t: Tf(y: 0, sy: 1), ease: Ease.inOut),
        const _K(560, o: 1, t: Tf(y: 0, sy: -1)),
      ]),
      // The letter rises out of the pocket (it starts hidden inside).
      Tk('en-letter', const [Kf(o: 0, t: Tf(y: 84)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 400),
      Tk('en-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 500),
      ..._nameIn('en', 460),
    ],
  ),

  // 3 — Inbox Stack ------------------------------------------------------------
  SplashDef(
    id: 'nws-inbox-stack',
    cat: 'news',
    sub: 'newsletters',
    name: 'Inbox Stack',
    line: 'Three cards slide up one after another and fan out; the top card holds the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dispatchly', 'tagline': 'Every letter worth opening', 'mark': 'chat', 'bg': '#eef1f7', 'ink': '#1b2236', 'accent': '#4f5bd5', 'homeBg': '#f8f9fc', 'homeInk': '#1b2236'},
    build: (c) {
      const lineC = Color.fromRGBO(27, 34, 54, .12);
      Widget card(int i, bool top) => Positioned(
            left: 30,
            top: 10,
            width: 128,
            height: 156,
            // transform-origin: 50% 150%.
            child: Part('is-card$i',
                origin: const Alignment(0, 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: top ? _white : cmix(c.accent, .14, _white),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [cssShadow(0, 8, 20, const Color.fromRGBO(20, 30, 60, .08)), cssShadow(0, 1, 2, const Color.fromRGBO(20, 30, 60, .08))],
                  ),
                  child: Stack(clipBehavior: Clip.none, children: [
                    if (top) Positioned(left: 32, top: 24, child: Part('is-mark', child: c.mark(size: 64, color: c.accent))),
                    // height 5, radius 3 → clamped to 2.5.
                    _bar(128, 20, 20, top ? 108 : 26, 5, lineC, 2.5),
                    _bar(128, 20, 44, top ? 122 : 40, 5, lineC, 2.5),
                  ]),
                )),
          );
      final art = SizedBox(width: 188, height: 176, child: Stack(clipBehavior: Clip.none, children: [card(0, false), card(1, false), card(2, true)]));
      return _col(c, art, pre: 'is', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      const fan = [-11.0, 11.0, 0.0], dx = [-16.0, 16.0, 0.0];
      return [
        for (var i = 0; i < 3; i++)
          _tl('is-card$i', [
            _K(i * 90.0, o: 0, t: const Tf(y: 40)),
            _K(i * 90.0 + 340, o: 1, t: const Tf(), ease: Ease.inOut),
            _K(640, o: 1, t: Tf(x: dx[i], rot: fan[i])),
          ]),
        Tk('is-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 360),
        ..._nameIn('is', 460),
      ];
    },
  ),

  // 4 — Highlighter ------------------------------------------------------------
  SplashDef(
    id: 'nws-highlighter',
    cat: 'news',
    sub: 'newsletters',
    name: 'Highlighter',
    line: 'A marker stroke sweeps left to right behind the name, as if someone underlined it by hand.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Marginalia', 'tagline': 'The best of what you read', 'mark': 'paper', 'bg': '#fbfaf6', 'ink': '#1d1a14', 'accent': '#ffd54d', 'homeBg': '#fffefb', 'homeInk': '#1d1a14'},
    build: (c) {
      // The wrapper is the name's line box (52 px) plus 4 px a side; the mark
      // runs from 46 % of it to 4 % below it (top 23.92, height 30.16) and
      // 12 px past each side, turned −1.5° about its centre.
      const lh = 52.0;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -12,
              right: -12,
              top: lh * .46,
              height: lh - lh * .46 + lh * .04,
              child: Transform.rotate(
                angle: -1.5 * math.pi / 180,
                child: Part('hl-mark',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(14), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(12)),
                      ),
                    )),
              ),
            ),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Part('hl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52)))),
          ]),
          const SizedBox(height: 18),
          Part('hl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('hl-mark', const [
        Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 8), o: 0, off: 0),
        Kf(o: 1, off: .12),
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 8), o: 1, off: 1),
      ], dur: 520, ease: Ease.inOut, delay: 40),
      Tk('hl-word', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 260),
      _fadeUp('hl-tag', 420, 320, 6),
    ],
  ),

  // 5 — Byline Type ------------------------------------------------------------
  SplashDef(
    id: 'nws-byline-type',
    cat: 'news',
    sub: 'newsletters',
    name: 'Byline Type',
    line: 'A caret types the name out letter by letter, blinks once, then fades away; the tagline follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Penline', 'tagline': 'Letters from writers you love', 'mark': 'paper', 'bg': '#f6f1ea', 'ink': '#24201b', 'accent': '#b4532a', 'homeBg': '#fcfaf6', 'homeInk': '#24201b'},
    build: (c) {
      const size = 52.0;
      final st = SplashFonts.word(c.ink, size: size);
      final chars = _chars(c.a.brand);
      // A caret: top .08em, 3 px wide, .9em tall, radius 2.
      Widget caret(String part) => Part(part, child: _box(3, .9 * size, c.accent, BorderRadius.circular(2)));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Each letter an inline-block span (position:relative) holding its
          // caret at right −3 px; the start caret sits at left −3 px.
          FitWidth(
            child: Stack(clipBehavior: Clip.none, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < chars.length; i++)
                  Stack(clipBehavior: Clip.none, children: [
                    Part('bt-g$i', child: Line(chars[i] == ' ' ? ' ' : chars[i], st)),
                    Positioned(right: -3, top: .08 * size, child: caret('bt-c$i')),
                  ]),
              ]),
              Positioned(left: -3, top: .08 * size, child: caret('bt-start')),
            ]),
          ),
          const SizedBox(height: 16),
          Part('bt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = c.a.brand.runes.length;
      const t0 = 140.0;
      final step = math.min(56.0, 460 / math.max(1, n - 1));
      double at(int i) => jsRound(t0 + i * step).toDouble();
      final last = at(n - 1);
      final end = last + 300; // one blink, then the caret fades
      final out = <Tk>[_cut('bt-start', 20, t0, end)];
      for (var i = 0; i < n; i++) {
        out.add(_cut('bt-g$i', at(i), null, end));
        if (i < n - 1) {
          out.add(_cut('bt-c$i', at(i), at(i + 1), end));
        } else {
          out.add(_tl('bt-c$i', [
            const _K(0, o: 0, ease: Ease.linear),
            _K(at(i), o: 0, ease: Ease.linear),
            _K(at(i) + 1, o: 1, ease: Ease.linear),
            _K(last + 120, o: 1, ease: Ease.linear),
            _K(last + 121, o: 0, ease: Ease.linear), // the one blink
            _K(last + 200, o: 0, ease: Ease.linear),
            _K(last + 201, o: 1, ease: Ease.out),
            _K(end, o: 0),
          ]));
        }
      }
      return [...out, _fadeUp('bt-tag', last + 40, 300, 6)];
    },
  ),

  // 6 — Paper Fold -------------------------------------------------------------
  SplashDef(
    id: 'nws-paper-fold',
    cat: 'news',
    sub: 'newsletters',
    name: 'Paper Fold',
    line: 'A folded sheet opens out in three panels, one side then the other, and the name settles below it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foldwise', 'tagline': 'A weekly letter, unfolded', 'mark': 'paper', 'bg': '#e6ecf1', 'ink': '#1a2532', 'accent': '#2f6fb0', 'homeBg': '#f6f8fa', 'homeInk': '#1a2532'},
    build: (c) {
      const pw = 84.0, ph = 116.0;
      const lineC = Color.fromRGBO(26, 37, 50, .13);
      List<Widget> lines(int n) => [for (var i = 0; i < n; i++) _bar(pw, 12, i.isOdd ? 24 : 12, 22 + i * 14.0, 4, lineC, 2)];
      // The fold shade (opacity 0 until its track runs; the centre panel's never does).
      Widget shade(String part) => Positioned.fill(
            child: Part(part,
                child: const DecoratedBox(
                    decoration: BoxDecoration(gradient: LinearGradient(colors: [Color.fromRGBO(26, 37, 50, .18), Color.fromRGBO(26, 37, 50, 0)])))),
          );
      Widget panel(String cls, double x, Alignment origin, List<Widget> inner, String? shadePart) => Positioned(
            left: x,
            top: 0,
            width: pw,
            height: ph,
            child: Part(cls,
                origin: origin,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: _white, boxShadow: [cssShadow(0, 1, 2, const Color.fromRGBO(26, 37, 50, .1))]),
                  child: Stack(clipBehavior: Clip.none, children: [...inner, if (shadePart != null) shade(shadePart)]),
                )),
          );
      // The sheet's `perspective: 700px` (origin its centre); no
      // preserve-3d, so the panels paint in DOM order: centre, right, left.
      final art = SizedBox(
        width: pw * 3,
        height: ph,
        child: Perspective(
          depth: 700,
          child: Stack(clipBehavior: Clip.none, children: [
            panel('pf-c', pw, Alignment.center, [
              Positioned(left: 14, top: 22, child: c.mark(size: 56, color: c.accent)),
              _bar(pw, 16, 16, 92, 4, lineC, 2),
            ], null),
            panel('pf-r', pw * 2, Alignment.centerLeft, lines(6), 'pf-shade-r'),
            panel('pf-l', 0, Alignment.centerRight, lines(6), 'pf-shade-l'),
          ]),
        ),
      );
      return _col(c, art, pre: 'pf', font: 'sans', size: 46, gap: 34);
    },
    intro: (c) {
      Tk shade(String part, double d) => _tl(part, [_K(d, o: .9, ease: Ease.inOut), _K(d + 420, o: 0)]);
      return [
        _fadeIn('pf-c', 0, 200),
        // Folded: the right panel lies on the centre, the left on top of it.
        _tl('pf-r', [
          const _K(0, o: 0, t: Tf(rotY: -178)),
          const _K(120, o: 1, t: Tf(rotY: -178), ease: Ease.inOut),
          const _K(540, o: 1, t: Tf(rotY: 0)),
        ]),
        _tl('pf-l', [
          const _K(0, o: 0, t: Tf(rotY: 178)),
          const _K(120, o: 1, t: Tf(rotY: 178)),
          const _K(260, o: 1, t: Tf(rotY: 178), ease: Ease.inOut),
          const _K(680, o: 1, t: Tf(rotY: 0)),
        ]),
        shade('pf-shade-r', 120),
        shade('pf-shade-l', 260),
        ..._nameIn('pf', 460),
      ];
    },
  ),

  // 7 — Read Progress ----------------------------------------------------------
  SplashDef(
    id: 'nws-read-progress',
    cat: 'news',
    sub: 'newsletters',
    name: 'Read Progress',
    line: 'Under the logo and name, a thin reading bar fills once from left to right and stops.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Slowpost', 'tagline': 'Newsletters, read in peace', 'mark': 'book', 'bg': '#20262e', 'ink': '#f1efe9', 'accent': '#e9b872', 'sale': '6 min read', 'homeBg': '#faf8f4', 'homeInk': '#20262e'},
    build: (c) {
      final sale = c.a.sale;
      final tag = sale != null && sale.isNotEmpty ? '${c.a.tagline} · $sale' : c.a.tagline;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('rp-mark', child: c.mark(size: 60, color: c.accent)),
          const SizedBox(height: 24),
          Part('rp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 20),
          Part('rp-bar',
              child: SizedBox(
                width: 180,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.ink, .16, transparent), borderRadius: BorderRadius.circular(2)),
                  child: Part('rp-fill', origin: Alignment.centerLeft, child: _box(180, 4, c.accent, BorderRadius.circular(2))),
                ),
              )),
          const SizedBox(height: 16),
          Part('rp-tag', child: Line(tag, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('rp-mark', 0, 320, 8),
      _fadeIn('rp-bar', 60, 240),
      Moves.growX('rp-fill', 140, 640, Ease.inOut),
      ..._nameIn('rp', 300),
    ],
  ),

  // 8 — Ribbon -----------------------------------------------------------------
  SplashDef(
    id: 'nws-ribbon',
    cat: 'news',
    sub: 'newsletters',
    name: 'Ribbon',
    line: 'A page appears and a bookmark ribbon drops from its top edge; the logo lands on the ribbon.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Readmark', 'tagline': 'Saved for a quiet hour', 'mark': 'star', 'bg': '#2a1f2d', 'ink': '#f6eef4', 'accent': '#d9506d', 'homeBg': '#fbf7f9', 'homeInk': '#2a1f2d'},
    build: (c) {
      const radii = BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(14), bottomRight: Radius.circular(14), bottomLeft: Radius.circular(6));
      const lineC = Color.fromRGBO(42, 31, 45, .13);
      final art = SizedBox(
        width: 160,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('rb-page',
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Color(0xFFFBF6EF), borderRadius: radii),
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Positioned.fill(child: InsetShadow(x: 6, color: Color.fromRGBO(0, 0, 0, .06), radii: radii)),
                    for (var i = 0; i < 4; i++) _bar(160, 22, i.isOdd ? 40 : 22, 128 + i * 14.0, 4, lineC, 2),
                  ]),
                )),
          ),
          // clip-path: inset(0 −20px −20px −20px): only the top edge cuts.
          Positioned(
            left: 44,
            top: 0,
            width: 72,
            height: 124,
            child: ShapeClip(
              const ClipInset(Len(0), Len(-20), Len(-20), Len(-20)),
              child: Part('rb-ribbon',
                  child: Stack(clipBehavior: Clip.none, children: [
                    SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 72, 124), width: 72, height: 124, shapes: [SvgShape.path('M0 0H72V124L36 104L0 124Z', fill: c.accent)]),
                    Positioned(left: 12, top: 34, child: Part('rb-mark', child: c.mark(size: 48, color: _white))),
                  ])),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'rb', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeUp('rb-page', 0, 320, 6),
      Tk('rb-ribbon', const [Kf(t: Tf(y: -126)), Kf(t: Tf(y: 0))], dur: 520, ease: Ease.out, delay: 160),
      Tk('rb-mark', const [Kf(o: 0, t: Tf(s: .88)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 480),
      ..._nameIn('rb', 460),
    ],
  ),

  // ===================== MARKETS ==============================================

  // 9 — Market Line ------------------------------------------------------------
  SplashDef(
    id: 'nws-market-line',
    cat: 'news',
    sub: 'markets',
    name: 'Market Line',
    line: 'A level sparkline draws from left to right and ends in a dot that grows into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tidemark', 'tagline': 'Markets, minute by minute', 'mark': 'globe', 'bg': '#0b1220', 'ink': '#e8eefc', 'accent': '#7aa2ff', 'homeBg': '#f5f7fc', 'homeInk': '#0b1220'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 248, 88);
      final art = SizedBox(
        width: 248,
        height: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          // stroke-opacity .16, dasharray 3 5, SVG's butt caps.
          Positioned.fill(
              child: Part('ml-base',
                  child: SvgPaint(viewBox: vb, width: 248, height: 88, shapes: [
                    SvgShape.path('M4 44H176', stroke: c.ink, opacity: .16, width: 1.5, dash: const [3, 5], cap: StrokeCap.butt, join: StrokeJoin.miter),
                  ]))),
          Positioned.fill(
              child: Part.builder('ml-line',
                  builder: (_, v) => SvgPaint(viewBox: vb, width: 248, height: 88, draw: v.draw, shapes: [SvgShape.path(_lineD, stroke: c.accent, width: 3.5)]))),
          Positioned(left: 180, top: 12, width: 64, height: 64, child: Part('ml-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
          // `stroke: 6` only changes the bag mark; the globe ignores it.
          Positioned(left: 192, top: 24, child: Part('ml-mark', child: c.mark(size: 40, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'ml', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('ml-base', 0, 260),
      Moves.draw('ml-line', 20, 480, Ease.inOut),
      // The end dot: appears at the line's tip, then grows into the disc.
      _tl('ml-dot', [
        const _K(470, o: 0, t: Tf(x: -28, s: .16)),
        const _K(500, o: 1, t: Tf(x: -28, s: .16), ease: Ease.inOut),
        const _K(800, o: 1, t: Tf(x: 0, s: 1)),
      ]),
      Tk('ml-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 560),
      ..._nameIn('ml', 480),
    ],
  ),

  // 10 — Terminal --------------------------------------------------------------
  SplashDef(
    id: 'nws-terminal',
    cat: 'news',
    sub: 'markets',
    name: 'Terminal',
    line: 'A small terminal screen lights up with rows of fixed-width characters while the name ticks through a set sequence and resolves; the screen stays.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Quotient', 'tagline': 'Business news, to the point', 'mark': 'case', 'bg': '#0e1512', 'ink': '#eaf2ee', 'accent': '#e0b35a', 'homeBg': '#f5f8f6', 'homeInk': '#0e1512'},
    build: (c) {
      final chars = _chars(c.a.brand);
      const cw = 22.0, size = 46.0;
      final st = SplashFonts.wordGrotesk(c.ink, size: size);
      // The glyphs: letter-spacing 0, .74em, line-height 1.35, the accent.
      final gs = SplashFonts.grotesk(size: size * .74, weight: FontWeight.w700, height: 1.35, color: c.accent);
      final rowSt = SplashFonts.grotesk(size: 17, weight: FontWeight.w500, height: 1, color: c.ink);
      // A row of nine fixed-width figures, centred in the screen's 236 px.
      Widget dim(int row) => Part('tm-r$row',
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var j = 0; j < 9; j++) SizedBox(width: cw, height: 17, child: Line(_seq[(j * 3 + row * 7) % _seq.length], rowSt)),
          ]));
      final barC = cmix(c.ink, .28, transparent);
      Widget bar(double w) => _box(w, 3, barC, BorderRadius.circular(2));
      // The screen: 236 px inside a 1 px border, padding 12 / 14; a header
      // (a lit key, two bars; 0 16 px) over two rows of figures.
      final screen = Part('tm-screen',
          child: Container(
            width: 238,
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 14),
            decoration: BoxDecoration(
              color: cmix(c.ink, .05, transparent),
              border: Border.all(color: cmix(c.ink, .18, transparent), width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('tm-head',
                  child: SizedBox(
                    height: 8,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(children: [
                        _box(8, 8, c.accent, BorderRadius.circular(2)),
                        const SizedBox(width: 8),
                        bar(46),
                        const Spacer(),
                        bar(22),
                      ]),
                    ),
                  )),
              const SizedBox(height: 14),
              dim(0),
              const SizedBox(height: 11),
              dim(1),
            ]),
          ));
      var n = 0;
      final slots = <Widget>[];
      for (var j = 0; j < chars.length; j++) {
        final g = 3 + math.min(j, 4);
        final ch = chars[j] == ' ' ? ' ' : chars[j];
        slots.add(Stack(clipBehavior: Clip.none, children: [
          Part.builder('tm-l$j', builder: (_, v) => Line(ch, st.copyWith(color: v.color ?? c.ink))),
          // Each at left 50 % (translateX(−50%)), top 0: centred on the slot.
          for (var q = 0; q < g; q++)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: gs.fontSize! * 1.35,
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                alignment: Alignment.topCenter,
                child: Part('tm-g$j-$q', child: Line(_seq[(n++ * 5) % _seq.length], gs)),
              ),
            ),
        ]));
      }
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          screen,
          const SizedBox(height: 28),
          FitWidth(child: Row(mainAxisSize: MainAxisSize.min, children: slots)),
          const SizedBox(height: 18),
          Part('tm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final out = <Tk>[];
      final n = c.a.brand.runes.length;
      final lag = math.min(36.0, 280 / math.max(1, n));
      for (var j = 0; j < n; j++) {
        var t = 40 + j * lag;
        final g = 3 + math.min(j, 4);
        for (var q = 0; q < g; q++) {
          final step = 40.0 + 5 * q;
          // A spent glyph also folds to nothing, so it never widens the name's box.
          out.add(_tl('tm-g$j-$q', [
            const _K(0, o: 0, t: Tf(), ease: Ease.linear),
            _K(t, o: 0, t: const Tf(), ease: Ease.linear),
            _K(t + 1, o: 1, t: const Tf(), ease: Ease.linear),
            _K(t + step, o: 1, t: const Tf(), ease: Ease.linear),
            _K(t + step + 1, o: 0, t: const Tf(s: 0)),
          ]));
          t += step;
        }
        // min(t + 200, 900) kept after t + 1 (a longer name would give the
        // HTML unsorted offsets, which the browser refuses).
        final settle = math.max(t + 2, math.min(t + 200, 900)).toDouble();
        out.add(_tl('tm-l$j', [
          _K(0, o: 0, color: c.accent, ease: Ease.linear),
          _K(t, o: 0, color: c.accent, ease: Ease.linear),
          _K(t + 1, o: 1, color: c.accent),
          _K(settle, o: 1, color: c.ink),
        ]));
      }
      // The screen lights, its header shows, the rows of figures fill in and stay.
      Tk row(String part, double d) => Tk(part, const [Kf(o: 0, t: Tf(y: 4)), Kf(o: .4, t: Tf())], dur: 240, ease: Ease.out, delay: d);
      return [
        ...out,
        _fadeUp('tm-screen', 0, 320, 8),
        _fadeIn('tm-head', 120, 260),
        row('tm-r0', 160),
        row('tm-r1', 230),
        _fadeUp('tm-tag', 560, 300, 6),
      ];
    },
  ),
];
