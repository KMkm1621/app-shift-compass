// Dating splashes E (variants/dat-e.js) — friend finder (3), couples (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Friend finders are upbeat and platonic (no hearts anywhere); couples are
// tender and calm. Pairs are two equal shapes, never a gendered pair; no
// photos or faces, no promises or percentages — the only readout is `sale`.

import 'dart:math' as math;
import 'dart:ui' as ui;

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

// ---- Local helpers (the dat-e.js helpers) ------------------------------------

/// dat-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dat-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dat-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// dat-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// dat-e.js `calm`: a soft in-out for slow light and gentle turns.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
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

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// A box of one colour ([oval]: `border-radius: 50%`).
Widget _box(double w, double h, Color color, {BorderRadius? radius, bool oval = false, List<BoxShadow>? shadow}) => SizedBox(
      width: w,
      height: h,
      child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: oval ? BoxShape.circle : BoxShape.rectangle, borderRadius: oval ? null : radius, boxShadow: shadow)),
    );

/// A round ring: `border-radius: 50%; border: [w]px solid [color];
/// box-sizing: border-box` (the border inside the box).
Widget _ring(Color color, double w) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w)));

// ---- Braid: two waves of opposite phase -------------------------------------

const _brA = 20.0, _brP = 40.0, _brCy = 32.0, _brSegs = 6;

/// dat-braid-lines' `seg(k, sign)`: one half-period of a wave, 15 points
/// (each `toFixed(1)`), shifted 6 px right.
Path _brSeg(int k, int sign) {
  final p = Path();
  for (var j = 0; j <= 14; j++) {
    final x = k * _brP + (_brP * j) / 14;
    final px = toFixed(x + 6), py = toFixed(_brCy + sign * _brA * math.cos(math.pi * x / _brP));
    j == 0 ? p.moveTo(px, py) : p.lineTo(px, py);
  }
  return p;
}

final List<SplashDef> datingE = [
  // ===================== FRIEND FINDER =======================================

  // 1 — Nearby Sweep ------------------------------------------------------------
  SplashDef(
    id: 'dat-nearby-sweep',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Nearby Sweep',
    line: 'A soft light sweeps once round a faint circle behind the logo, and three friend dots light up as it passes them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Waveby', 'tagline': 'Friends around the corner', 'mark': 'pin', 'bg': '#10302b', 'ink': '#eefaf5', 'accent': '#5fe3b4', 'homeBg': '#f3fbf8', 'homeInk': '#10302b'},
    build: (c) {
      // Dots sit clockwise from 12 o'clock at 130°, 230° and 330°: left / top
      // = 100 + r·sin a − s/2, 100 − r·cos a − s/2, each `toFixed(1)`.
      Widget dot(int i, double deg, double r, double s) {
        final a = deg * math.pi / 180;
        return Positioned(
          left: toFixed(100 + r * math.sin(a) - s / 2),
          top: toFixed(100 - r * math.cos(a) - s / 2),
          child: Part('nb-dot$i', child: _box(s, s, c.accent, oval: true)),
        );
      }

      final light = cmix(c.accent, .34, transparent);
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('nb-ring', child: _ring(cmix(c.ink, .16, transparent), 2))),
          Positioned(left: 40, top: 40, right: 40, bottom: 40, child: Part('nb-ring2', child: _ring(cmix(c.ink, .10, transparent), 2))),
          // The light: the top-right quarter, a fade to bottom, turned about
          // the centre inside a round clip.
          Positioned.fill(
            child: ClipOval(
              child: Part(
                'nb-sweep',
                child: Stack(children: [
                  Positioned(
                    left: 100,
                    top: 0,
                    width: 100,
                    height: 100,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [light.withValues(alpha: 0), light]))),
                  ),
                ]),
              ),
            ),
          ),
          dot(0, 130, 78, 14),
          dot(1, 230, 66, 12),
          dot(2, 330, 84, 16),
          Positioned(left: 66, top: 66, child: Part('nb-mark', child: c.mark(size: 68, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'nb', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('nb-ring', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      Tk('nb-ring2', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 60),
      Tk('nb-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 40),
      // One track: a constant 0.47°/ms turn; the light fades in, passes,
      // fades away.
      Tk('nb-sweep', const [
        Kf(o: 0, t: Tf(rot: 0), off: 0),
        Kf(o: 1, t: Tf(rot: 47.25), off: .14),
        Kf(o: 1, t: Tf(rot: 243), off: .72, ease: Ease.exit),
        Kf(o: 0, t: Tf(rot: 337.5), off: 1),
      ], dur: 720, ease: Ease.linear),
      // Each dot lights the moment the leading edge reaches it.
      for (var i = 0; i < 3; i++)
        Tk('nb-dot$i', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: const [85, 300, 512][i]),
      ..._nameIn('nb', 540),
    ],
  ),

  // 2 — Table Seats -------------------------------------------------------------
  SplashDef(
    id: 'dat-table-seats',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Table Seats',
    line: 'A round table settles in with the logo on it, and six seats pop up round it one after another.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tablefolk', 'tagline': 'Dinners with new friends', 'mark': 'cup', 'bg': '#fff4e4', 'ink': '#33210d', 'accent': '#e8742a', 'homeBg': '#fffaf3', 'homeInk': '#33210d'},
    build: (c) {
      // Six seats at 30°, 90° … 330°: left / top = 92 + 82·sin a − 15,
      // 92 − 82·cos a − 15, each `toFixed(1)`.
      final art = SizedBox(
        width: 184,
        height: 184,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 6; i++)
            Positioned(
              left: toFixed(92 + 82 * math.sin((i * 60 + 30) * math.pi / 180) - 15),
              top: toFixed(92 - 82 * math.cos((i * 60 + 30) * math.pi / 180) - 15),
              child: Part('ts-seat$i', child: _box(30, 30, c.accent, oval: true)),
            ),
          Positioned(
            left: 32,
            top: 32,
            child: Part(
              'ts-table',
              child: SizedBox(
                width: 120,
                height: 120,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.ink, .09, c.bg), shape: BoxShape.circle),
                  child: Center(child: Part('ts-mark', child: c.mark(size: 60, color: c.ink))),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ts', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('ts-table', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out),
      Tk('ts-mark', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 160),
      // Seats join clockwise, 60 ms apart, each with a small bounce.
      for (var i = 0; i < 6; i++) Tk('ts-seat$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 140 + i * 60),
      ..._nameIn('ts', 540),
    ],
  ),

  // 3 — Chat Trio ---------------------------------------------------------------
  SplashDef(
    id: 'dat-chat-trio',
    cat: 'dating',
    sub: 'friendfind',
    name: 'Chat Trio',
    line: 'Three chat bubbles pop up in turn, left, right, left, like a group chat coming alive; the middle one carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Groupwave', 'tagline': 'Your crew, one chat away', 'mark': 'chat', 'bg': '#eaf3ff', 'ink': '#10223f', 'accent': '#2f7bf6', 'homeBg': '#f6faff', 'homeInk': '#10223f'},
    build: (c) {
      final soft = cmix(c.ink, .10, c.bg);
      final ink30 = cmix(c.ink, .28, transparent);
      Widget line(double w, Color col) => _box(w, 7, col, radius: BorderRadius.circular(4));
      // A bubble: min-height 40, padding 12 / 14, its lines 6 px apart and
      // centred down it (`align-content: center`), left-aligned; one corner
      // 6 px, the others 18 px; it grows from that corner.
      Widget bubble(String part, bool left, double top, double w, Color bg, List<Widget> inner) {
        const r = Radius.circular(18), k = Radius.circular(6);
        final box = Container(
          width: w,
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.only(topLeft: r, topRight: r, bottomLeft: left ? k : r, bottomRight: left ? r : k),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (var i = 0; i < inner.length; i++) ...[if (i > 0) const SizedBox(height: 6), inner[i]],
          ]),
        );
        final p = Part(part, origin: left ? Alignment.bottomLeft : Alignment.bottomRight, child: box);
        return left ? Positioned(left: 0, top: top, child: p) : Positioned(right: 0, top: top, child: p);
      }

      final art = SizedBox(
        width: 212,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          bubble('ct-b0', true, 0, 124, soft, [line(84, ink30), line(56, ink30)]),
          bubble('ct-b1', false, 52, 112, c.accent, [
            Row(mainAxisSize: MainAxisSize.min, children: [
              c.mark(size: 28, color: c.bg),
              const SizedBox(width: 10),
              line(46, cmix(c.bg, .70, transparent)),
            ]),
          ]),
          bubble('ct-b2', true, 112, 96, soft, [line(62, ink30)]),
        ]),
      );
      return _col(c, art, pre: 'ct', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) => [
      // `scale(.6) translateY(10px)`: the 10 px are in the scaled axes.
      for (var i = 0; i < 3; i++) Tk('ct-b$i', const [Kf(o: 0, t: Tf(s: .6, y2: 10)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: i * 150),
      ..._nameIn('ct', 520),
    ],
  ),

  // ===================== COUPLES =============================================

  // 4 — Day Count ---------------------------------------------------------------
  SplashDef(
    id: 'dat-day-count',
    cat: 'dating',
    sub: 'couples',
    name: 'Day Count',
    line: 'The digits of the couple’s day count roll up like a little counter and stop on today; the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Ourdays',
      'tagline': 'Every day, counted together',
      'mark': 'rings',
      'sale': 'Day 214 together',
      'bg': '#2a1622',
      'ink': '#fbeef2',
      'accent': '#f29bb2',
      'homeBg': '#fff6f8',
      'homeInk': '#2a1622'
    },
    build: (c) {
      // Each digit is a short column (5, 7, 9 … rows of 36 px) that ends on
      // its own value; other characters of the readout stay put. Every
      // character is its own flex item (no kerning across them, as in Chrome).
      final st = SplashFonts.sans(size: 26, weight: FontWeight.w700, color: c.accent, height: 36 / 26).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      var n = 0;
      final chars = <Widget>[];
      for (final ch in (c.a.sale ?? '').characters) {
        final d = int.tryParse(ch);
        if (d == null || !RegExp(r'^[0-9]$').hasMatch(ch)) {
          chars.add(SizedBox(height: 36, child: Text(ch, style: st, softWrap: false)));
          continue;
        }
        final i = n, k = 5 + 2 * n++;
        chars.add(RollWindow(
          height: 36,
          child: Part(
            'dc-roll$i',
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (var j = 0; j < k; j++) SizedBox(height: 36, child: Text('${((d - (k - 1) + j) % 10 + 10) % 10}', style: st, softWrap: false)),
            ]),
          ),
        ));
      }
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('dc-mark', child: c.mark(size: 64, color: c.accent)),
        const SizedBox(height: 22),
        Part('dc-count', child: SizedBox(height: 36, child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: chars))),
      ]);
      return _col(c, art, pre: 'dc', size: 46, gap: 26);
    },
    intro: (c) {
      // The digit columns' lengths, as the build lays them out.
      var n = 0;
      final ks = <int>[for (final ch in (c.a.sale ?? '').characters) if (RegExp(r'^[0-9]$').hasMatch(ch)) 5 + 2 * n++];
      return [
        Tk('dc-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out),
        _fadeIn('dc-count', 80, 240),
        // Later digits roll further, so they all land together, gently.
        for (var i = 0; i < ks.length; i++) Tk('dc-roll$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -(ks[i] - 1) * 36.0))], dur: 560, ease: Ease.out, delay: 80),
        ..._nameIn('dc', 520),
      ];
    },
  ),

  // 5 — Braid -------------------------------------------------------------------
  SplashDef(
    id: 'dat-braid-lines',
    cat: 'dating',
    sub: 'couples',
    name: 'Braid',
    line: 'Two equal lines draw in side by side from the left, crossing over and under each other like a braid.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Plaitly', 'tagline': 'Two lives, woven', 'mark': 'knot', 'bg': '#f3efe6', 'ink': '#2a2620', 'accent': '#8a6bd1', 'homeBg': '#fbf9f4', 'homeInk': '#2a2620'},
    build: (c) {
      // Two waves of opposite phase; each half-period between peaks holds one
      // crossing. Unders paint first, then each over gets a background halo.
      // The polylines join with SVG's own miter (no stroke-linejoin set).
      const vb = Rect.fromLTWH(0, 0, 252, 64);
      Color col(int s) => s == 1 ? c.accent : c.ink;
      Widget path(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 252,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var k = 0; k < _brSegs; k++)
            path('br-u$k', SvgShape.fromPath(_brSeg(k, -(k.isEven ? 1 : -1)), stroke: col(-(k.isEven ? 1 : -1)), width: 6, join: StrokeJoin.miter)),
          for (var k = 0; k < _brSegs; k++) ...[
            path('br-h$k', SvgShape.fromPath(_brSeg(k, k.isEven ? 1 : -1), stroke: c.bg, width: 14, cap: StrokeCap.butt, join: StrokeJoin.miter)),
            path('br-o$k', SvgShape.fromPath(_brSeg(k, k.isEven ? 1 : -1), stroke: col(k.isEven ? 1 : -1), width: 6, join: StrokeJoin.miter)),
          ],
        ]),
      );
      return _col(c, art, pre: 'br', size: 50, gap: 34);
    },
    intro: (c) => [
      // One continuous draw left to right, 80 ms a half-turn.
      for (var k = 0; k < _brSegs; k++) _draw('br-u$k', k * 80, 80, Ease.linear),
      for (var k = 0; k < _brSegs; k++) ...[_draw('br-h$k', k * 80, 80, Ease.linear), _draw('br-o$k', k * 80, 80, Ease.linear)],
      ..._nameIn('br', 500),
    ],
  ),

  // 6 — Calendar Flip -----------------------------------------------------------
  SplashDef(
    id: 'dat-calendar-flip',
    cat: 'dating',
    sub: 'couples',
    name: 'Calendar Flip',
    line: 'A small calendar comes up, its page flips down into place, and a ring marks one day on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Datesake', 'tagline': 'Plans for the two of you', 'mark': 'heart', 'bg': '#f1f4fb', 'ink': '#1e2440', 'accent': '#ef6f8e', 'homeBg': '#fafbfe', 'homeInk': '#1e2440'},
    build: (c) {
      final card = cmix(c.ink, .03, const Color(0xFFFFFFFF));
      final dotCol = cmix(c.ink, .26, transparent);
      const r16 = Radius.circular(16);
      final page = SizedBox(
        width: 132,
        height: 100,
        child: DecoratedBox(
          decoration: BoxDecoration(color: card, borderRadius: const BorderRadius.only(bottomLeft: r16, bottomRight: r16)),
          child: Stack(clipBehavior: Clip.none, children: [
            for (var r = 0; r < 4; r++)
              for (var q = 0; q < 5; q++)
                Positioned(
                  left: 17.0 + q * 22,
                  top: 16.0 + r * 20,
                  child: r == 2 && q == 3
                      ? Part.builder('cf-day', builder: (_, v) => _box(8, 8, v.color ?? dotCol, oval: true))
                      : _box(8, 8, dotCol, oval: true),
                ),
            Positioned(
              left: 17.0 + 3 * 22 - 8,
              top: 16.0 + 2 * 20 - 8,
              child: Part(
                'cf-ring',
                child: SizedBox(width: 24, height: 24, child: Builder(builder: (ctx) => _ring(c.accent, cssBorderWidth(ctx, 2.5)))),
              ),
            ),
          ]),
        ),
      );
      // `perspective: 500px` on the calendar (origin its centre); the page
      // hangs from its top edge.
      final art = Part(
        'cf-cal',
        child: Perspective(
          depth: 500,
          child: SizedBox(
            width: 132,
            height: 136,
            child: DecoratedBox(
              decoration: BoxDecoration(color: cmix(c.ink, .12, c.bg), borderRadius: const BorderRadius.all(r16)),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 36,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.only(topLeft: r16, topRight: r16)),
                    child: Center(child: c.mark(size: 22, color: const Color(0xFFFFFFFF))),
                  ),
                ),
                Positioned(left: 0, top: 36, child: Part('cf-page', origin: Alignment.topCenter, child: page)),
              ]),
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'cf', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('cf-cal', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // The page swings down on its top hinge and comes to rest.
      Tk('cf-page', const [Kf(o: 0, t: Tf(rotX: -85)), Kf(o: 1, t: Tf(rotX: 0))], dur: 460, ease: Ease.out, delay: 160),
      Tk('cf-day', [Kf(color: cmix(c.ink, .26, transparent)), Kf(color: c.accent)], dur: 220, ease: Ease.out, delay: 480, oklab: true),
      Tk('cf-ring', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 480),
      ..._nameIn('cf', 560),
    ],
  ),

  // 7 — Candle Glow -------------------------------------------------------------
  SplashDef(
    id: 'dat-candle-glow',
    cat: 'dating',
    sub: 'couples',
    name: 'Candle Glow',
    line: 'A small candle’s teardrop flame fades up with a soft warm halo around it, then the name appears below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Softlight', 'tagline': 'Evenings, just us', 'mark': 'rings', 'bg': '#1d1426', 'ink': '#fdf1e4', 'accent': '#ffc779', 'homeBg': '#fdf8f2', 'homeInk': '#1d1426'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 36, 56);
      final art = SizedBox(
        width: 160,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          // `radial-gradient(circle at 50% 50%, …)`: out to the farthest
          // corner; transparent by 70 %, inside the round box.
          Positioned(
            left: 0,
            top: 0,
            width: 160,
            height: 160,
            child: Part(
              'cg-halo',
              child: ClipOval(
                child: RadialGlow.circleAt(
                  colors: [cmix(c.accent, .34, transparent), cmix(c.accent, .10, transparent), c.accent.withValues(alpha: 0)],
                  stops: const [0, .45, .7],
                  premul: true,
                ),
              ),
            ),
          ),
          Positioned(
            left: 62,
            top: 36,
            child: Part(
              'cg-flame',
              origin: Alignment.bottomCenter,
              child: SvgPaint(viewBox: vb, width: 36, height: 56, shapes: [
                SvgShape.path('M18 2C24 16 32 24 32 36a14 14 0 0 1-28 0C4 24 12 16 18 2z', fill: c.accent),
                SvgShape.path('M18 24c3 6 6 9 6 14a6 6 0 0 1-12 0c0-5 3-8 6-14z', fill: cmix(c.ink, .75, c.accent)),
              ]),
            ),
          ),
          // The wick's inline `opacity: .6` is overridden by its fade (0 → 1,
          // fill both): it rests at 1.
          Positioned(left: 79, top: 92, child: Part('cg-wick', child: _box(2, 8, c.ink, radius: BorderRadius.circular(1)))),
          Positioned(
            left: 58,
            top: 100,
            child: Part(
              'cg-candle',
              child: _box(44, 68, cmix(c.ink, .88, c.bg),
                  radius: const BorderRadius.only(
                      topLeft: Radius.circular(8), topRight: Radius.circular(8), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(6))),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'cg', size: 50, gap: 26);
    },
    intro: (c) => [
      Tk('cg-candle', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      _fadeIn('cg-wick', 80, 200),
      Tk('cg-flame', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 480, ease: Ease.out, delay: 180),
      // The halo grows a touch past its rest and eases back — one soft glow.
      Tk('cg-halo', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.06), off: .6, ease: _calm),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 680, ease: Ease.linear, delay: 220),
      ..._nameIn('cg', 520),
    ],
  ),

  // 8 — Photo Pair --------------------------------------------------------------
  SplashDef(
    id: 'dat-photo-pair',
    cat: 'dating',
    sub: 'couples',
    name: 'Photo Pair',
    line: 'Two blank photo frames drop in one after the other and come to rest overlapping at slight, opposite angles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Duofolio', 'tagline': 'Memories, side by side', 'mark': 'rings', 'bg': '#e9f1ec', 'ink': '#1f2b25', 'accent': '#3f8f6b', 'homeBg': '#f7fbf8', 'homeInk': '#1f2b25'},
    build: (c) {
      const white = Color(0xFFFFFFFF);
      Widget frame(String part, double x, [Widget? inner]) => Positioned(
            left: x,
            top: 8,
            child: Part(
              part,
              child: SizedBox(
                width: 104,
                height: 124,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: white, borderRadius: BorderRadius.circular(8), boxShadow: [cssShadow(0, 6, 18, cmix(c.ink, .16, transparent))]),
                  child: Stack(children: [
                    Positioned(
                      left: 9,
                      right: 9,
                      top: 9,
                      height: 84,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: cmix(c.accent, .22, white), borderRadius: BorderRadius.circular(4)),
                        child: inner == null ? null : Center(child: inner),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          );
      final art = SizedBox(
        width: 200,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          frame('pp-f0', 18),
          frame('pp-f1', 78, Part('pp-mark', child: c.mark(size: 40, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pp', size: 48, gap: 30);
    },
    intro: (c) {
      Tk drop(String part, double rot, int delay) =>
          Tk(part, [Kf(o: 0, t: Tf(y: -46, rot: rot * 2)), Kf(o: 1, t: Tf(y: 0, rot: rot))], spring: Spring.soft, delay: delay);
      return [
        drop('pp-f0', -7, 0),
        drop('pp-f1', 6, 140),
        Tk('pp-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 380),
        ..._nameIn('pp', 520),
      ];
    },
  ),

  // 9 — Orbit Pair --------------------------------------------------------------
  SplashDef(
    id: 'dat-orbit-pair',
    cat: 'dating',
    sub: 'couples',
    name: 'Orbit Pair',
    line: 'Two equal dots circle a shared centre for half a turn, drawing closer, and come to rest side by side.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pairloop', 'tagline': 'Closer, every day', 'mark': 'rings', 'bg': '#f4eefc', 'ink': '#2a1d40', 'accent': '#9b6cf0', 'homeBg': '#fbf8fe', 'homeInk': '#2a1d40'},
    build: (c) {
      // `border: 2px dashed` on an 80 px circle: Chrome strokes the round
      // border on its centre line (r 39) with dashes of 3 × 2 and gaps near
      // 2 × 2, spread evenly round the ring: 25 of them on 2π · 39 ≈ 245 px
      // (gaps 3.80; 24 would leave 4.21), the first at 12 o'clock.
      const rr = 39.0, n = 25;
      const per = 2 * math.pi * rr / n;
      final path = SvgPaint(
          viewBox: const Rect.fromLTWH(0, 0, 80, 80),
          width: 80,
          height: 80,
          shapes: [SvgShape.circle(40, 40, rr, stroke: cmix(c.ink, .30, transparent), width: 2, cap: StrokeCap.butt, start: -90, dash: const [6, per - 6])]);
      // Dot centres sit 40 px either side of the box centre (the orbit path).
      Widget dot(String wrap, int i, double x) => Positioned.fill(
            child: Part(wrap,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: x, top: 42, child: Part('op-d$i', child: _box(40, 40, c.accent, oval: true))),
                ])),
          );
      final art = SizedBox(
        width: 124,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 22, top: 22, width: 80, height: 80, child: Part('op-path', child: path)),
          Positioned.fill(
            child: Part('op-spin', child: Stack(clipBehavior: Clip.none, children: [dot('op-l', 0, 2), dot('op-r', 1, 82)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'op', font: 'sans', size: 46, gap: 14);
    },
    intro: (c) => [
      // The faint path shows the orbit, then gives way (one track).
      Tk('op-path', const [
        Kf(o: 0, off: 0),
        Kf(o: 1, off: .25),
        Kf(o: 1, off: .55, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 760, ease: Ease.linear),
      for (var i = 0; i < 2; i++) Tk('op-d$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out),
      Tk('op-spin', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 180))], dur: 720, ease: _calm, delay: 40),
      // Each dot draws in toward the centre while they turn (4 px apart at rest).
      Tk('op-l', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 18))], dur: 560, ease: Ease.out, delay: 260),
      Tk('op-r', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: -18))], dur: 560, ease: Ease.out, delay: 260),
      ..._nameIn('op', 560),
    ],
  ),

  // 10 — Rings Link -------------------------------------------------------------
  SplashDef(
    id: 'dat-rings-link',
    cat: 'dating',
    sub: 'couples',
    name: 'Rings Link',
    line: 'The logo draws itself stroke by stroke — with the rings mark, one ring and then the other, so they link — and settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bothly', 'tagline': 'Two of us, one plan', 'mark': 'rings', 'bg': '#fbf3ea', 'ink': '#3b2a1e', 'accent': '#c9894a', 'homeBg': '#fffaf5', 'homeInk': '#3b2a1e'},
    build: (c) => _col(c, Part('rl-mark', child: c.markPieces('rl-p', size: 112, color: c.accent)), pre: 'rl', size: 48, gap: 22),
    intro: (c) {
      // `.rl-mark svg path, circle, rect`: every shape of the mark (filled
      // ones too — a dash on a fill changes nothing, so they show
      // throughout), drawn in DOM order [step] apart; a monogram's letter
      // fades in.
      final k = c.a.mark;
      final image = Mark.isImageLogo(k);
      final shapes = Mark.shapes(k, c.accent);
      final n = image ? 0 : shapes.length;
      final step = math.min(220.0, 440 / math.max(1, n - 1));
      return [
        if (image) _draw('rl-p0', 0, 360),
        for (var i = 0; i < n; i++)
          if (Mark.drawsOn(shapes[i])) _draw('rl-p$i', i * step, 360),
        if (Mark.isMonogram(k)) _fadeIn('rl-pL', 300, 260),
        Tk('rl-mark', const [Kf(t: Tf(s: .94)), Kf(t: Tf(s: 1))], spring: Spring.soft, delay: 420),
        ..._nameIn('rl', 560),
      ];
    },
  ),
];
