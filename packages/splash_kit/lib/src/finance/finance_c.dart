// Finance splashes C (variants/fin-c.js) — investing and crypto. Calm and
// trustworthy: no bounce, no casino feel, no live prices, no red.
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

// ---- Local helpers (the fin-c.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// A calm deceleration (no overshoot) for things that travel.
const Curve _calm = Cubic(.2, .75, .25, 1);

/// `rise(c, el, delay, dur = 340, dy = 8)`.
Tk _rise(String part, num delay, [int dur = 340, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// One key of `tl()`: an absolute time plus the properties at it.
typedef _K = At;

/// `tl(c, el, keys)`: one multi-step animation from absolute times (each
/// segment eases [Ease.out] unless its key says otherwise).
Tk _tl(String part, List<_K> keys) => Tk.tl(part, keys);

/// The column every splash here uses: `.sp-center > .sp-col` with gap 0.
Widget _col(List<Widget> kids) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: kids));

/// One SVG layer the size of its box.
Widget _svg(List<SvgShape> shapes, Rect vb, {double draw = 1}) => SvgPaint(shapes: shapes, viewBox: vb, draw: draw, width: vb.width, height: vb.height);

/// A path filled with `linearGradient x1=0 y1=0 x2=0 y2=1` (objectBoundingBox:
/// top → bottom of the path's own box) of [color] at [a0] → [a1] opacity.
SvgShape _gradPath(String d, Color color, double a0, double a1) =>
    SvgShape.path(d, gradient: SvgGradient([color.withValues(alpha: a0), color.withValues(alpha: a1)], x2: 0, y2: 1));

/// One donut wedge: `<circle r=74 stroke-width=24 pathLength=100
/// stroke-dasharray="len gap" stroke-dashoffset=-start>` (butt caps), with
/// the svg's rotate(-90deg) folded in (it starts at 12 o'clock).
SvgShape _wedge(double start, double len, Color color) => SvgShape.circle(100, 100, 74,
    stroke: color, width: 24, cap: StrokeCap.butt, start: -90, pathLength: 100, dash: [len, 100 - len], dashOffset: -start);

/// `cube(size, base)` of Block chain: three faces in a 60 × 64 viewBox.
Widget _cube(double size, Color base) => SvgPaint(
      width: size,
      height: size * 64 / 60,
      viewBox: const Rect.fromLTWH(0, 0, 60, 64),
      shapes: [
        SvgShape.path('M30 4 56 18 30 32 4 18Z', fill: hexMix(base, _white, .32)),
        SvgShape.path('M4 18 30 32V60L4 46Z', fill: base),
        SvgShape.path('M56 18 30 32V60L56 46Z', fill: hexMix(base, _black, .35)),
      ],
    );

// ---- Fixed geometry -----------------------------------------------------------

const _ldLine = 'M6 112C40 110 56 88 86 90S132 72 158 62S206 42 236 20';

/// Compound curve: (e^{3x} − 1) / (e^3 − 1) sampled at 41 points (toFixed(1)).
final String _cuCurve = () {
  final pts = <String>[];
  for (var i = 0; i <= 40; i++) {
    final x = i / 40, y = (math.exp(3 * x) - 1) / (math.exp(3) - 1);
    pts.add('${(10 + 240 * x).toStringAsFixed(1)} ${(140 - 120 * y).toStringAsFixed(1)}');
  }
  return 'M${pts.join('L')}';
}();

const _ccH = [40.0, 58.0, 76.0, 94.0, 112.0];

/// Candle bodies (top, bottom) on the 150 px tall stage: a gentle up-trend.
const _ccC = [(100.0, 126.0), (82.0, 106.0), (86.0, 98.0), (58.0, 88.0), (36.0, 66.0)];

const _ttSym = ['IDX', 'BND', 'ETF', 'GLD', 'TBL', 'REIT', 'CSH', 'MUNI', 'DIV'];
const _ttW = 104.0, _ttK = 9;

const _paParts = [30.0, 24.0, 18.0, 16.0, 12.0];

const _hdHex = '3f9a0c7e1b84d26f5a0e93c7b18d4f62a';

const _nmN = [(140.0, 110.0), (64.0, 46.0), (150.0, 22.0), (232.0, 52.0), (262.0, 128.0), (214.0, 196.0), (120.0, 204.0), (30.0, 150.0), (92.0, 112.0), (196.0, 116.0), (168.0, 70.0), (110.0, 160.0)];
const _nmL = [(0, 8), (0, 9), (0, 10), (0, 11), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 1), (1, 8), (2, 10), (3, 10), (4, 9), (5, 9), (6, 11), (7, 8), (8, 11), (9, 10)];

final List<SplashDef> financeC = [
  // 1 — Line draw [investing] -----------------------------------------------------
  SplashDef(
    id: 'fin-line-draw',
    cat: 'finance',
    sub: 'investing',
    name: 'Line draw',
    line: 'A smooth upward chart line draws; its end dot lifts off and becomes the dot after the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tidewell', 'tagline': 'Invest for the long run', 'mark': 'spark', 'bg': '#0c1a2b', 'ink': '#eef4ff', 'accent': '#4fd1a5'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 130);
      return _col([
        SizedBox(
          width: 260,
          height: 130,
          child: Stack(clipBehavior: Clip.none, children: [
            // transform-box: fill-box; transform-origin: 0 50% → x 6 of the svg.
            Part('ld-base', origin: const Alignment(6 / 260 * 2 - 1, 0), child: _svg([SvgShape.path('M6 129.5H254', stroke: c.ink, width: 1, opacity: .18, cap: StrokeCap.butt)], vb)),
            Part('ld-area', child: _svg([_gradPath('${_ldLine}L236 130L6 130Z', c.accent, .26, 0)], vb)),
            Part.builder('ld-line', builder: (_, v) => _svg([SvgShape.path(_ldLine, stroke: c.accent, width: 3.5)], vb, draw: v.draw)),
          ]),
        ),
        const SizedBox(height: 40),
        Stack(clipBehavior: Clip.none, children: [
          Part('ld-letters', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
          // left: 100%; margin-left: 4px; bottom: 9px (11 × 11).
          Positioned(
            right: -15,
            bottom: 9,
            width: 11,
            height: 11,
            child: Part('ld-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
          ),
        ]),
        const SizedBox(height: 14),
        Part('ld-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) {
      // Where the chart's end point (236, 20) is, relative to the dot's resting
      // centre. The column (130 + 40 + 46 + 14 + 19.5 = 249.5) is centred on
      // the 844 stage, so the chart's top is 297.25 and its left 65: the end
      // point is (301, 317.25); the dot's centre is (195 + W/2 + 9.5, 498.75)
      // with W the name's width (HTML: W 177.5 → 7.8, −181.5).
      final w = SplashFonts.measure(c.a.brand, size: 46, ls: -.02);
      final dx = toFixed(96.5 - w / 2), dy = toFixed(-181.5);
      return [
        Tk('ld-base', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out),
        Moves.draw('ld-line', 20, 600, Ease.cb(.45, 0, .2, 1)),
        // clip-path inset on the area's own box (x 6…236): right 100 % → 0 %.
        Tk('ld-area', [
          const Kf(clip: ClipInset(Len(0), Len(254), Len(0), Len(0)), o: 0),
          const Kf(clip: ClipInset(Len(0), Len(24), Len(0), Len(0)), o: 1),
        ], dur: 620, ease: Ease.cb(.45, 0, .2, 1), delay: 60),
        _tl('ld-dot', [
          _K(480, o: 0, t: Tf(x: dx, y: dy, s: .6)),
          _K(600, o: 1, t: Tf(x: dx, y: dy, s: 1.3), ease: Ease.inOut),
          const _K(980, o: 1, t: Tf()),
        ]),
        _rise('ld-letters', 600, 360),
        _rise('ld-tag', 660, 320, 6),
      ];
    },
  ),

  // 2 — Candle cascade [investing] ------------------------------------------------
  SplashDef(
    id: 'fin-candle-cascade',
    cat: 'finance',
    sub: 'investing',
    name: 'Candle cascade',
    line: 'Five neutral candlesticks rise one after another, drop their wicks and line up into the logo bars.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pillar', 'tagline': 'Steady investing, step by step', 'mark': 'monogram', 'bg': '#f3f0e9', 'ink': '#1c1e23', 'accent': '#2f6b5a'},
    build: (c) {
      final ink = c.ink, bg = c.bg;
      final fin = [hexMix(ink, bg, .66), hexMix(ink, bg, .5), hexMix(ink, bg, .32), hexMix(ink, bg, .12), c.accent];
      final wick = hexMix(ink, bg, .55);
      return _col([
        SizedBox(
          width: 130,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 5; i++) ...[
              Positioned(
                left: i * 28 + 8,
                top: _ccC[i].$1 - 12,
                width: 2,
                height: _ccC[i].$2 - _ccC[i].$1 + 22,
                child: Part('cc-wick$i', child: DecoratedBox(decoration: BoxDecoration(color: wick, borderRadius: BorderRadius.circular(1)))),
              ),
              Positioned(
                left: i * 28.0,
                bottom: 0,
                width: 18,
                height: _ccH[i],
                child: Part.builder('cc-bar$i',
                    origin: Alignment.bottomCenter,
                    builder: (_, v) => DecoratedBox(decoration: BoxDecoration(color: v.color ?? fin[i], borderRadius: BorderRadius.circular(4)))),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 36),
        Part('cc-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
        const SizedBox(height: 12),
        Part('cc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) {
      final ink = c.ink, bg = c.bg;
      final tone = [hexMix(ink, bg, .5), hexMix(ink, bg, .2), hexMix(ink, bg, .5), hexMix(ink, bg, .2), hexMix(ink, bg, .2)];
      final fin = [hexMix(ink, bg, .66), hexMix(ink, bg, .5), hexMix(ink, bg, .32), hexMix(ink, bg, .12), c.accent];
      final out = <Tk>[];
      for (var i = 0; i < 5; i++) {
        final d = i * 60.0, h = _ccH[i];
        final (t, bot) = _ccC[i];
        final s = toFixed((bot - t) / h, 3), y = bot - 150;
        final s0 = toFixed(s * .4, 3);
        out.add(_tl('cc-bar$i', [
          _K(d, o: 0, t: Tf(y: y + 16, sy: s0), color: tone[i]),
          _K(d + 260, o: 1, t: Tf(y: y, sy: s), color: tone[i], ease: Ease.inOut),
          _K(540, o: 1, t: Tf(y: y, sy: s), color: tone[i], ease: Ease.inOut),
          _K(860, o: 1, t: const Tf(sy: 1), color: fin[i]),
        ]));
        out.add(_tl('cc-wick$i', [
          _K(d + 40, o: 0, t: const Tf(sy: .4)),
          _K(d + 280, o: 1, t: const Tf(sy: 1)),
          const _K(540, o: 1, t: Tf(sy: 1), ease: Ease.exit),
          const _K(700, o: 0, t: Tf(sy: .6)),
        ]));
      }
      return [...out, _rise('cc-word', 600, 340), _rise('cc-tag', 680, 300, 6)];
    },
  ),

  // 3 — Compound curve [investing] ------------------------------------------------
  SplashDef(
    id: 'fin-compound-curve',
    cat: 'finance',
    sub: 'investing',
    name: 'Compound curve',
    line: 'An exponential curve draws across a quiet grid while a small readout fades in at its tip.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Accrue', 'tagline': 'Small sums, given time', 'mark': 'spark', 'bg': '#0f241d', 'ink': '#eefaf3', 'accent': '#86dcae', 'sale': 'Today'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 150);
      const grid = [30.0, 85.0, 140.0];
      return _col([
        SizedBox(
          width: 260,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++)
              // transform-box: fill-box; transform-origin: 0 50% → x 10.
              Part('cu-grid$i',
                  origin: const Alignment(10 / 260 * 2 - 1, 0),
                  child: _svg([SvgShape.path('M10 ${grid[i] + .5}H250', stroke: c.ink, width: 1, opacity: grid[i] == 140 ? .22 : .09, cap: StrokeCap.butt)], vb)),
            Part('cu-area', child: _svg([_gradPath('${_cuCurve}L250 140L10 140Z', c.accent, .24, 0)], vb)),
            Part.builder('cu-line', builder: (_, v) => _svg([SvgShape.path(_cuCurve, stroke: c.accent, width: 3.5)], vb, draw: v.draw)),
            Part('cu-dot', origin: const Alignment(250 / 260 * 2 - 1, 20 / 150 * 2 - 1), child: _svg([SvgShape.circle(250, 20, 5.5, fill: c.accent)], vb)),
            Positioned(
              right: 30,
              top: 8,
              child: Part('cu-pill',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(color: cmix(c.accent, .16, transparent), borderRadius: BorderRadius.circular(999)),
                    child: Line((c.a.sale == null || c.a.sale!.isEmpty) ? 'Today' : c.a.sale!, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.accent, height: 1)),
                  )),
            ),
          ]),
        ),
        const SizedBox(height: 38),
        Part('cu-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
        const SizedBox(height: 14),
        Part('cu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('cu-grid$i', const [Kf(t: Tf(sx: 0), o: 0), Kf(t: Tf(sx: 1), o: 1)], dur: 460, ease: Ease.out, delay: i * 50),
      Moves.draw('cu-line', 80, 680, Ease.cb(.4, 0, .25, 1)),
      // clip-path inset on the area's own box (x 10…250): right 100 % → 0 %.
      Tk('cu-area', [
        const Kf(clip: ClipInset(Len(0), Len(250), Len(0), Len(0)), o: 0),
        const Kf(clip: ClipInset(Len(0), Len(10), Len(0), Len(0)), o: 1),
      ], dur: 700, ease: Ease.cb(.4, 0, .25, 1), delay: 100),
      Tk('cu-dot', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 700),
      Tk('cu-pill', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 560),
      _rise('cu-word', 600, 360),
      _rise('cu-tag', 680, 300, 6),
    ],
  ),

  // 4 — Ticker tape [investing] ---------------------------------------------------
  SplashDef(
    id: 'fin-ticker-tape',
    cat: 'finance',
    sub: 'investing',
    name: 'Ticker tape',
    line: 'A row of generic fund symbols glides past, slows down calmly and stops on the brand mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kestrel', 'tagline': 'Markets, minus the noise', 'mark': 'spark', 'bg': '#f4f2ed', 'ink': '#16181d', 'accent': '#2a59d1'},
    build: (c) {
      final symStyle = SplashFonts.grotesk(size: 16, weight: FontWeight.w600, color: c.ink, height: 1, ls: .06);
      Widget cell(Widget inner, {bool divider = false}) => SizedBox(
            width: _ttW,
            height: 72,
            child: Stack(clipBehavior: Clip.none, children: [
              Center(child: inner),
              if (divider) Positioned(right: 0, top: 27, height: 18, width: 1, child: ColoredBox(color: cmix(c.ink, .14, transparent))),
            ]),
          );
      Widget sym(String s, int i) {
        final w = cell(Line(s, symStyle), divider: i < _ttK - 1);
        return i == _ttK - 1 || i == _ttK + 1 ? Part('tt-side$i', child: w) : w;
      }

      final cells = [
        for (var i = 0; i < _ttSym.length; i++) sym(_ttSym[i], i),
        cell(Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
          child: c.mark(size: 34, color: _white),
        )),
        sym('ETF', _ttK + 1),
      ];
      return _col([
        Part('tt-win',
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(colors: [Color(0x00000000), _black, _black, Color(0x00000000)], stops: [0, .13, .87, 1]).createShader(r),
              child: ClipRect(
                child: SizedBox(
                  width: _ttW * 3,
                  height: 72,
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: _ttW * cells.length,
                    maxWidth: _ttW * cells.length,
                    child: Part('tt-strip', child: Row(mainAxisSize: MainAxisSize.min, children: cells)),
                  ),
                ),
              ),
            )),
        const SizedBox(height: 40),
        Part('tt-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
        const SizedBox(height: 12),
        Part('tt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      Tk('tt-win', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out),
      Tk('tt-strip', const [Kf(t: Tf(x: 0), blur: 2, ease: _calm), Kf(t: Tf(x: -(_ttK - 1) * _ttW), blur: 0)], dur: 820, ease: Ease.linear),
      for (final i in const [_ttK - 1, _ttK + 1]) Tk('tt-side$i', const [Kf(o: 1), Kf(o: .42)], dur: 260, ease: Ease.out, delay: 640),
      _rise('tt-word', 600, 340),
      _rise('tt-tag', 680, 300, 6),
    ],
  ),

  // 5 — Feather lift [investing] --------------------------------------------------
  SplashDef(
    id: 'fin-feather-lift',
    cat: 'finance',
    sub: 'investing',
    name: 'Feather lift',
    line: 'A feather rises on a soft sine drift and settles above the name as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Plume', 'tagline': 'Investing that feels light', 'mark': 'leaf', 'bg': '#f2efe8', 'ink': '#232842', 'accent': '#5b6fd8'},
    build: (c) => _col([
      Part('fl-wrap',
          child: SizedBox(
            width: 120,
            height: 150,
            child: Center(
              child: Transform.rotate(
                angle: -16 * math.pi / 180,
                child: SvgPaint(
                  width: 94,
                  height: 150,
                  viewBox: const Rect.fromLTWH(0, 0, 100, 160),
                  shapes: [
                    SvgShape.path('M50 8C70 24 80 60 74 100C70 120 60 132 52 140H48C38 130 26 112 24 92C20 58 32 26 50 8Z', fill: c.accent),
                    SvgShape.path('M50 8C64 26 70 56 68 92C66 112 60 126 52 140H50Z', fill: hexMix(c.accent, c.ink, .22)),
                    SvgShape.path('M74 66L56 76M76 92L57 102M26 80L45 90M28 104L46 113', stroke: c.bg, width: 2.6),
                    SvgShape.path('M50 158C50 120 51 62 50 10', stroke: c.ink, width: 2.6),
                  ],
                ),
              ),
            ),
          )),
      const SizedBox(height: 30),
      Part('fl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
      const SizedBox(height: 14),
      Part('fl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
    intro: (c) {
      // Rises with an ease-out, drifting on a decaying sine (x and tilt).
      const n = 16;
      final frames = [
        for (var i = 0; i <= n; i++)
          if (i == n)
            const Kf(o: 1, t: Tf())
          else
            () {
              final t = i / n, p = 1 - math.pow(1 - t, 3).toDouble(), dec = 1 - t;
              final y = 230 * (1 - p), x = 20 * math.sin(2 * math.pi * 1.15 * t) * dec, r = 12 * math.sin(2 * math.pi * 1.15 * t + .7) * dec;
              return Kf(o: math.min(1.0, t / .18), t: Tf(x: toFixed(x, 2), y: toFixed(y, 2), rot: toFixed(r, 2)));
            }(),
      ];
      return [
        Tk('fl-wrap', frames, dur: 900, ease: Ease.linear),
        _rise('fl-word', 600, 360),
        _rise('fl-tag', 680, 300, 6),
      ];
    },
  ),

  // 6 — Pie assemble [investing] --------------------------------------------------
  SplashDef(
    id: 'fin-pie-assemble',
    cat: 'finance',
    sub: 'investing',
    name: 'Pie assemble',
    line: 'Portfolio wedges sweep round into a donut; the logo settles in its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Allot', 'tagline': 'A portfolio that fits you', 'mark': 'spark', 'bg': '#14171f', 'ink': '#f2f3f7', 'accent': '#7fa7ff'},
    build: (c) {
      final ink = c.ink, bg = c.bg, accent = c.accent;
      final cols = [accent, hexMix(accent, ink, .5), hexMix(accent, bg, .3), hexMix(accent, bg, .52), hexMix(ink, bg, .62)];
      var s = 0.0;
      final wedges = <Widget>[];
      for (var i = 0; i < _paParts.length; i++) {
        final p = _paParts[i];
        wedges.add(Part('pa-w$i', child: _svg([_wedge(s, p - 1.6, cols[i])], const Rect.fromLTWH(0, 0, 200, 200))));
        s += p;
      }
      return _col([
        SizedBox(
          width: 200,
          height: 200,
          child: Stack(clipBehavior: Clip.none, children: [
            ...wedges,
            Positioned.fill(child: Part('pa-mark', child: Center(child: c.mark(size: 54, color: ink)))),
          ]),
        ),
        const SizedBox(height: 34),
        Part('pa-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
        const SizedBox(height: 14),
        Part('pa-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < _paParts.length; i++)
        Tk('pa-w$i', [Kf(o: 0, t: Tf(rot: -150.0 + i * 18, s: .9)), const Kf(o: 1, t: Tf(rot: 0, s: 1))], dur: 680, ease: _calm, delay: i * 55),
      Tk('pa-mark', const [Kf(o: 0, t: Tf(s: .82, rot: -30)), Kf(o: 1, t: Tf(s: 1, rot: 0))], dur: 440, ease: Ease.out, delay: 480),
      _rise('pa-word', 600, 360),
      _rise('pa-tag', 680, 300, 6),
    ],
  ),

  // 7 — Block chain [crypto] ------------------------------------------------------
  SplashDef(
    id: 'fin-block-chain',
    cat: 'finance',
    sub: 'crypto',
    name: 'Block chain',
    line: 'Two blocks appear and link toward the centre; the last block turns on its axis and shows the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linkwise', 'tagline': 'Crypto, calmly held', 'mark': 'knot', 'bg': '#0c0e1d', 'ink': '#ffffff', 'accent': '#6f63ff'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 104);
      final side = hexMix(c.accent, c.bg, .38);
      const links = ['M66 52H104', 'M234 52H196'];
      return _col([
        SizedBox(
          width: 300,
          height: 104,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 2; i++)
              Part.builder('bc-link$i', builder: (_, v) => _svg([SvgShape.path(links[i], stroke: c.ink, width: 2.5, opacity: .38)], vb, draw: v.draw)),
            Positioned(left: 16, top: 26, child: Part('bc-side0', child: _cube(48, side))),
            Positioned(right: 16, top: 26, child: Part('bc-side1', child: _cube(48, side))),
            Positioned(
              left: 106,
              top: 4,
              width: 88,
              height: 96,
              child: Part('bc-mid',
                  // perspective: 520px (origin: the centre, where both faces turn).
                  child: Perspective(
                    depth: 520,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: Part('bc-cube', child: Center(child: _cube(84, c.accent)))),
                      Positioned(
                        left: 0,
                        top: 4,
                        width: 88,
                        height: 88,
                        child: Part('bc-tile',
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
                              child: c.mark(size: 50, color: _white),
                            )),
                      ),
                    ]),
                  )),
            ),
          ]),
        ),
        const SizedBox(height: 36),
        Part('bc-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 44))),
        const SizedBox(height: 12),
        Part('bc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) Tk('bc-side$i', const [Kf(o: 0, t: Tf(y: 10, s: .9)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: i * 80),
      for (var i = 0; i < 2; i++) Moves.draw('bc-link$i', 260 + i * 40, 240),
      Tk('bc-mid', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 400),
      _tl('bc-cube', [
        _K(620, o: 1, t: const Tf(rotY: 0), ease: Ease.cb(.5, 0, .75, .4)),
        const _K(760, o: 1, t: Tf(rotY: 90)),
        const _K(761, o: 0, t: Tf(rotY: 90)),
      ]),
      _tl('bc-tile', const [
        _K(759, o: 0, t: Tf(rotY: -90)),
        _K(760, o: 1, t: Tf(rotY: -90)),
        _K(920, o: 1, t: Tf(rotY: 0)),
      ]),
      _rise('bc-word', 620, 340),
      _rise('bc-tag', 700, 290, 6),
    ],
  ),

  // 8 — Hash decode [crypto] ------------------------------------------------------
  SplashDef(
    id: 'fin-hash-decode',
    cat: 'finance',
    sub: 'crypto',
    name: 'Hash decode',
    line: 'Hex characters scramble in each letter slot and resolve left to right, slowing down, into the wordmark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tessera', 'tagline': 'Digital assets, kept clear', 'mark': 'spark', 'bg': '#0e1015', 'ink': '#f3f4f7', 'accent': '#f0c45a'},
    build: (c) {
      final style = SplashFonts.wordGrotesk(c.ink, size: 52, ls: .01);
      final letters = c.a.brand.characters.toList();
      var n = 0;
      final slots = <Widget>[];
      for (var j = 0; j < letters.length; j++) {
        final g = 4 + j; // later letters scramble longer (the decode slows down)
        final glyphs = <Widget>[];
        for (var k = 0; k < g; k++) {
          final ch = _hdHex[n++ % _hdHex.length];
          glyphs.add(Positioned.fill(
            child: OverflowBox(
              maxWidth: double.infinity,
              alignment: Alignment.topCenter,
              child: Part('hd-g$j-$k', child: Line(ch, style.copyWith(color: c.accent))),
            ),
          ));
        }
        slots.add(Stack(clipBehavior: Clip.none, children: [
          Part.builder('hd-l$j', builder: (_, v) => Line(letters[j] == ' ' ? ' ' : letters[j], style.copyWith(color: v.color ?? c.ink))),
          ...glyphs,
        ]));
      }
      return _col([
        FitWidth(child: Row(mainAxisSize: MainAxisSize.min, children: slots)),
        const SizedBox(height: 20),
        Part('hd-rule',
            origin: Alignment.centerLeft,
            child: SizedBox(width: 140, height: 2, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2))))),
        const SizedBox(height: 16),
        Part('hd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) {
      final out = <Tk>[];
      final count = c.a.brand.characters.length;
      for (var j = 0; j < count; j++) {
        var t = 10.0 + j * 25;
        for (var k = 0; k < 4 + j; k++) {
          final step = 34.0 + 6 * k + 2 * j;
          out.add(_tl('hd-g$j-$k', [_K(t, o: 0), _K(t + 1, o: .9), _K(t + step, o: .9), _K(t + step, o: 0)]));
          t += step;
        }
        out.add(_tl('hd-l$j', [_K(t - 1, o: 0, color: c.accent), _K(t, o: 1, color: c.accent), _K(math.min(t + 180, 990), o: 1, color: c.ink)]));
      }
      return [
        ...out,
        Tk('hd-rule', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 760, ease: Ease.out, delay: 80),
        _rise('hd-tag', 640, 320, 6),
      ];
    },
  ),

  // 9 — Coin spin [crypto] --------------------------------------------------------
  SplashDef(
    id: 'fin-coin-spin',
    cat: 'finance',
    sub: 'crypto',
    name: 'Coin spin',
    line: 'A coin spins on its vertical axis, slows down and comes to rest facing front with the mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ostro', 'tagline': 'Your coins, in quiet hands', 'mark': 'spark', 'bg': '#15131c', 'ink': '#f5f2ea', 'accent': '#c9cfe8'},
    build: (c) {
      final accent = c.accent, bg = c.bg, deep = hexMix(accent, bg, .55), markC = hexMix(bg, _black, .1);
      // radial-gradient(circle at 34% 28%, …): farthest-corner radius from
      // (47.6, 39.2) to (140, 140) = 136.74 px of the 140 px face.
      final r = math.sqrt(math.pow(140 - 47.6, 2) + math.pow(140 - 39.2, 2)) / 140;
      Widget face(Widget inner) => DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(center: const Alignment(-.32, -.44), radius: r, colors: [hexMix(accent, _white, .6), accent, deep], stops: const [0, .46, 1]),
            ),
            child: Stack(fit: StackFit.expand, children: [
              Padding(
                padding: const EdgeInsets.all(9),
                child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: hexMix(accent, bg, .3), width: 2))),
              ),
              Center(child: inner),
            ]),
          );
      final front = face(c.mark(size: 64, color: markC));
      final back = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationY(math.pi),
        child: face(SizedBox(
          width: 52,
          height: 52,
          child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: hexMix(accent, bg, .35), width: 2))),
        )),
      );
      return _col([
        Part('cs-wrap',
            child: Perspective(
              depth: 640,
              child: SizedBox(
                width: 140,
                height: 156,
                child: Stack(clipBehavior: Clip.none, children: [
                  const Positioned(
                    left: 30,
                    right: 30,
                    bottom: 0,
                    height: 10,
                    child: Part('cs-shadow', child: RadialGlow(colors: [Color.fromRGBO(0, 0, 0, .55), Color.fromRGBO(0, 0, 0, 0)])),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 140,
                    height: 140,
                    // backface-visibility: hidden — the face turned to the
                    // viewer shows (the eye is on the axis: cos θ decides).
                    child: Part.builder('cs-coin', builder: (_, v) => Backface(t: v.t, back: back, child: front)),
                  ),
                ]),
              ),
            )),
        const SizedBox(height: 30),
        Part('cs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
        const SizedBox(height: 14),
        Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      Tk('cs-wrap', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      Tk('cs-coin', const [Kf(t: Tf(rotY: -900)), Kf(t: Tf(rotY: 0))], dur: 900, ease: Ease.cb(.16, .6, .24, 1)),
      Tk('cs-shadow', const [Kf(o: 0, t: Tf(sx: .7)), Kf(o: 1, t: Tf(sx: 1))], dur: 700, ease: Ease.out, delay: 100),
      _rise('cs-word', 600, 360),
      _rise('cs-tag', 680, 300, 6),
    ],
  ),

  // 10 — Node mesh [crypto] -------------------------------------------------------
  SplashDef(
    id: 'fin-node-mesh',
    cat: 'finance',
    sub: 'crypto',
    name: 'Node mesh',
    line: 'Dots appear and connect into a network, which contracts into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lattice', 'tagline': 'One wallet, every chain', 'mark': 'globe', 'bg': '#08131f', 'ink': '#e9f4ff', 'accent': '#4cc3f0'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 292, 224);
      return _col([
        SizedBox(
          width: 84,
          height: 84,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -104,
              top: -70,
              width: 292,
              height: 224,
              // transform-origin: 146px 110px.
              child: Part('nm-net',
                  origin: const Alignment(0, 110 / 224 * 2 - 1),
                  child: Stack(clipBehavior: Clip.none, children: [
                    for (var i = 0; i < _nmL.length; i++)
                      Part.builder('nm-l$i', builder: (_, v) {
                        final a = _nmN[_nmL[i].$1], b = _nmN[_nmL[i].$2];
                        return _svg([SvgShape.path('M${a.$1} ${a.$2}L${b.$1} ${b.$2}', stroke: c.accent, width: 1.6, opacity: .42)], vb, draw: v.draw);
                      }),
                    for (var i = 0; i < _nmN.length; i++)
                      Part('nm-d$i',
                          origin: Alignment(_nmN[i].$1 / 292 * 2 - 1, _nmN[i].$2 / 224 * 2 - 1),
                          child: _svg([SvgShape.circle(_nmN[i].$1, _nmN[i].$2, i == 0 ? 6 : 4.5, fill: i == 0 ? c.accent : c.ink)], vb)),
                  ])),
            ),
            Positioned.fill(child: Part('nm-mark', child: Center(child: c.mark(size: 80, color: c.accent)))),
          ]),
        ),
        const SizedBox(height: 32),
        Part('nm-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
        const SizedBox(height: 12),
        Part('nm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < _nmN.length; i++) Tk('nm-d$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: i * 22),
      for (var i = 0; i < _nmL.length; i++) Moves.draw('nm-l$i', 120 + i * 14, 260),
      _tl('nm-net', [
        const _K(0, o: 1, t: Tf(s: 1)),
        const _K(560, o: 1, t: Tf(s: 1), ease: Ease.inOut),
        const _K(800, o: 0, t: Tf(s: .3)),
      ]),
      Tk('nm-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 640),
      _rise('nm-word', 620, 340),
      _rise('nm-tag', 700, 290, 6),
    ],
  ),
];
