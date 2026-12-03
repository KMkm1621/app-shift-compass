// Photo and video splashes D (variants/pho-d.js) — filters & film, collage &
// stories. Frame 0 is background only, intro ≤ 1000 ms, one idea each, the
// name lands last and holds still. Crafted and quiet, like a good camera:
// precise mechanics and warm film looks, no flash, no confetti, no
// bounce-heavy springs. Everything is drawn flat in the args colours (never a
// photo); any number shown is `sale`.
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

// ---- Local helpers (the pho-d.js helpers) ---------------------------------------

/// pho-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pho-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pho-d.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for drifts.
const Curve _calm = Cubic(.45, 0, .25, 1);

const _white = Color(0xFFFFFFFF);

/// The word style for `col`'s [font] ('' = Fraunces, 'sans', 'grotesk').
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name ([gap] below
/// it), the tagline 12 px under the name — centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

// ---- Hex colour helpers (the negative needs real inverted colours) ---------------

/// `rgb(hex)`: the 8-bit channels of an args colour.
List<int> _rgb(Color c) => [(c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round()];

/// `hex(p)`: channels rounded (JS `Math.round`) and clamped to 0–255.
Color _hex(List<num> p) {
  int ch(num v) => jsRound(v).clamp(0, 255);
  return Color.fromARGB(255, ch(p[0]), ch(p[1]), ch(p[2]));
}

/// `inv(a)`: the inverted colour (255 − each channel).
Color _inv(Color a) => _hex([for (final v in _rgb(a)) 255 - v]);

Widget _box(Color color, {BorderRadius radius = BorderRadius.zero, List<BoxShadow>? shadow}) =>
    DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius, boxShadow: shadow));

// ---- Grain Settle: 760 fixed specks ------------------------------------------------

/// The HTML's seeded specks (Park–Miller, seed 7, `seed / 2147483647`), with
/// its `toFixed` roundings: (x, y, r, opacity) in the 390 × 844 viewBox.
final List<(double, double, double, double)> _specks = () {
  var seed = 7;
  double rnd() {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  }

  return List.generate(760, (_) {
    final x = toFixed(rnd() * 390, 1), y = toFixed(rnd() * 844, 1), r = toFixed(.5 + rnd() * .9, 2), o = toFixed(.25 + rnd() * .6, 2);
    return (x, y, r, o);
  });
}();

/// The grain SVG (`viewBox 0 0 390 844`, `preserveAspectRatio xMidYMid
/// slice`, 100 % × 100 %) as one painter.
class _GrainPainter extends CustomPainter {
  const _GrainPainter(this.ink);
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final s = math.max(size.width / 390, size.height / 844);
    canvas.save();
    canvas.translate((size.width - 390 * s) / 2, (size.height - 844 * s) / 2);
    canvas.scale(s);
    final p = Paint()..isAntiAlias = true;
    for (final (x, y, r, o) in _specks) {
      p.color = ink.withValues(alpha: ink.a * o);
      canvas.drawCircle(Offset(x, y), r, p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GrainPainter o) => o.ink != ink;
}

// ---- Preset Carousel: the 1fr auto 1fr grid ----------------------------------------

const double _pcGap = 10, _pcW = 340;

/// The three chip labels (`(categories || []).concat([…]).slice(0, 3)`).
List<String> _pcCats(SplashCtx c) => c.a.wordsOr(3, const ['Dune', 'Golden', 'Slate']);

/// A chip's width: its label (Inter 600 15) and 18 px padding each side.
double _pcChipW(String t) => SplashFonts.measure(t, face: SplashFace.sans, size: 15, weight: FontWeight.w600) + 36;

/// The left edge of each chip in `grid-template-columns: 1fr auto 1fr; gap:
/// 10px; width: 340px` (justify-self end / center / start): the fr tracks
/// share what the middle leaves, but neither goes below its chip (CSS's
/// `1fr` = `minmax(auto, 1fr)`; a track whose chip is wider than its share
/// is sized to the chip and the other takes the rest).
List<double> _pcLefts(List<double> w) {
  final free = _pcW - 2 * _pcGap - w[1];
  final fr = free / 2;
  // The left track (the right one only sizes the grid's overflow).
  final c0 = w[0] > fr ? w[0] : (w[2] > fr ? math.max(w[0], free - w[2]) : fr);
  return [c0 - w[0], c0 + _pcGap, c0 + w[1] + 2 * _pcGap];
}

// ---- Frame Counter: the frames rolled through --------------------------------------

/// The counter's rows: the last number in `sale` and the five before it
/// (zero-padded to its width), or `sale` alone when it has no number.
List<String> _fcItems(SplashCtx c) {
  final sale = c.a.sale ?? '';
  final m = RegExp(r'\d+(?!.*\d)').firstMatch(sale);
  if (m == null) return [sale];
  final n = int.parse(m.group(0)!), from = math.max(0, n - 5);
  return [for (var k = from; k <= n; k++) sale.substring(0, m.start) + '$k'.padLeft(m.group(0)!.length, '0') + sale.substring(m.end)];
}

const double _fcH = 46;

// ---- Date Stamp: seven-segment digits ------------------------------------------------

/// Segments as rects (x, y, w, h) in a 14 × 24 cell.
const Map<String, List<double>> _seg = {
  'a': [2, 0, 10, 3],
  'b': [11, 2, 3, 9.5],
  'c': [11, 12.5, 3, 9.5],
  'd': [2, 21, 10, 3],
  'e': [0, 12.5, 3, 9.5],
  'f': [0, 2, 3, 9.5],
  'g': [2, 10.5, 10, 3],
};
const List<String> _dig = ['abcdef', 'bc', 'abged', 'abgcd', 'fgbc', 'afgcd', 'afgedc', 'abc', 'abcdefg', 'abcdfg'];

/// One character of the date (`ch(x)`): a digit, a gap, a dot / tick /
/// slash, or the character set in Space Grotesk.
Widget _dsChar(SplashCtx c, String x) {
  if (RegExp(r'\d').hasMatch(x)) {
    return SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 14, 24), width: 14, height: 24, shapes: [
      for (final s in _dig[int.parse(x)].split(''))
        SvgShape.rect(_seg[s]![0], _seg[s]![1], _seg[s]![2], _seg[s]![3], rx: 1.2, fill: c.accent),
    ]);
  }
  if (x == ' ') return const SizedBox(width: 8, height: 0);
  if (x == '.' || x == ':' || x == '·' || x == '/' || x == "'") {
    return SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 6, 24), width: 6, height: 24, shapes: [
      SvgShape.rect(1.5, x == "'" ? 0 : 20, 3, x == '/' ? 24 : 4, rx: 1.2, fill: c.accent),
    ]);
  }
  return Line(x, SplashFonts.grotesk(size: 22, weight: FontWeight.w700, color: c.accent, height: 24 / 22));
}

/// The date's characters (JS `[...str]`: by code point).
List<String> _dsChars(SplashCtx c) => (c.a.sale ?? '').runes.map(String.fromCharCode).toList();

final List<SplashDef> photoD = [
  // ===================== FILTERS & FILM =======================================

  // 1 — Light Leak ----------------------------------------------------------------
  SplashDef(
    id: 'pho-light-leak',
    cat: 'photo',
    sub: 'filters',
    name: 'Light Leak',
    line: 'Two soft warm glows drift across the screen like light on film, fade away, and leave the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowroll', 'tagline': 'Warm film, every frame', 'mark': 'lens', 'bg': '#24150f', 'ink': '#f7ebdf', 'accent': '#ff9058', 'homeBg': '#fbf5ef', 'homeInk': '#24150f'},
    build: (c) {
      // color-mix(accent 70%, transparent) and color-mix(accent 45%,
      // #ffe2a8 30%): the parts sum to 75 %, so the mix is 60 / 40 at alpha .75.
      final tintA = cmix(c.accent, .7, transparent);
      final tintB = cmix(c.accent, .6, const Color(0xFFFFE2A8)).withValues(alpha: .75);
      Widget glow(String cls, double x, double y, double s, Color tint) => Positioned(
            left: x,
            top: y,
            width: s,
            height: s,
            child: Part(cls, child: RadialGlow(colors: [tint, transparent], premul: true)),
          );
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: ClipRect(
            child: Stack(clipBehavior: Clip.none, children: [
              glow('ll-a', -300, 150, 520, tintA),
              glow('ll-b', -240, 380, 380, tintB),
            ]),
          ),
        ),
        _col(c, Part('ll-mark', child: c.mark(size: 64, color: c.accent)), pre: 'll', size: 50, gap: 26),
      ]);
    },
    intro: (c) {
      // Each glow: one track for the drift, one for its fade 0 → peak → 0.
      List<Tk> drift(String el, double dx, double peak, num delay, int dur) => [
            Tk(el, [const Kf(t: Tf(x: 0)), Kf(t: Tf(x: dx))], dur: dur, ease: _calm, delay: delay),
            Tk(el, [const Kf(o: 0, off: 0, ease: Ease.out), Kf(o: peak, off: .35, ease: _calm), const Kf(o: 0, off: 1)], dur: dur, ease: Ease.linear, delay: delay),
          ];
      return [
        ...drift('ll-a', 620, .85, 0, 900),
        ...drift('ll-b', 560, .7, 90, 820),
        Tk('ll-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 200),
        ..._nameIn('ll', 420),
      ];
    },
  ),

  // 2 — Grain Settle --------------------------------------------------------------
  SplashDef(
    id: 'pho-grain-settle',
    cat: 'photo',
    sub: 'filters',
    name: 'Grain Settle',
    line: 'A layer of film grain shows over the screen and fades to a faint texture as the name settles into focus.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Siltgrain', 'tagline': 'Real grain, gently', 'mark': 'sun', 'bg': '#ebe3d4', 'ink': '#2b241c', 'accent': '#9a5b2e', 'homeBg': '#f8f4ec', 'homeInk': '#2b241c'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      Positioned.fill(child: Part('gs-grain', child: CustomPaint(painter: _GrainPainter(c.ink), size: Size.infinite))),
      _col(c, Part('gs-mark', child: c.mark(size: 68, color: c.accent)), pre: 'gs', size: 50, gap: 26),
    ]),
    intro: (c) => [
      // One track: in fast, then settle down to a faint texture.
      Tk('gs-grain', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: .8, off: .16, ease: Ease.out), Kf(o: .12, off: 1)], dur: 880, ease: Ease.linear),
      Tk('gs-mark', const [Kf(o: 0, t: Tf(s: .92), blur: 4), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 460, ease: Ease.out, delay: 140),
      Tk('gs-word', const [Kf(o: 0, blur: 8), Kf(o: 1, blur: 0)], dur: 480, ease: Ease.out, delay: 340),
      _fadeUp('gs-tag', 480, 320, 6),
    ],
  ),

  // 3 — Preset Carousel -----------------------------------------------------------
  SplashDef(
    id: 'pho-preset-carousel',
    cat: 'photo',
    sub: 'filters',
    name: 'Preset Carousel',
    line: 'A row of film preset chips slides in from the right and slows; the centre preset locks in, filled with the accent.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Tonewell',
      'tagline': 'Pick a look, keep the light',
      'mark': 'lens',
      'categories': ['Dune', 'Golden', 'Slate', 'Faded'],
      'bg': '#1d2a2b',
      'ink': '#eef3ef',
      'accent': '#e8b56c',
      'homeBg': '#f4f7f5',
      'homeInk': '#1d2a2b'
    },
    build: (c) {
      final cats = _pcCats(c);
      final w = [for (final t in cats) _pcChipW(t)];
      final lefts = _pcLefts(w);
      final ring = cmix(c.ink, .28, transparent);
      Widget chip(int i) {
        final label = Line(cats[i], SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.ink, height: 1));
        return Part(
          'pc-c$i',
          child: SizedBox(
            width: w[i],
            height: 38,
            child: Stack(fit: StackFit.expand, children: [
              InsetShadow(color: ring, spread: 1.5, radius: 19),
              if (i == 1) Part('pc-on', child: _box(c.accent, radius: BorderRadius.circular(19))),
              Center(
                child: i == 1
                    ? Part.builder('pc-t1',
                        builder: (_, v) => Line(cats[i], SplashFonts.sans(size: 15, weight: FontWeight.w600, color: v.color ?? c.ink, height: 1)))
                    : label,
              ),
            ]),
          ),
        );
      }

      final art = Part(
        'pc-row',
        child: SizedBox(
          width: _pcW,
          height: 38,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++) Positioned(left: lefts[i], top: 0, child: chip(i)),
          ]),
        ),
      );
      return _col(c, art, pre: 'pc', size: 50, gap: 36);
    },
    intro: (c) => [
      // The row slides in and slows to a stop with the chosen chip centred.
      Tk('pc-row', const [Kf(t: Tf(x: 120)), Kf(t: Tf(x: 0))], dur: 640, ease: Ease.out),
      _fadeIn('pc-row', 0, 220),
      // Side chips step back; the centre one locks in.
      for (final i in const [0, 2]) Tk('pc-c$i', const [Kf(o: 1), Kf(o: .45)], dur: 300, ease: Ease.out, delay: 460),
      Tk('pc-on', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 440),
      Tk('pc-t1', [Kf(color: c.ink), Kf(color: c.bg)], dur: 240, ease: Ease.out, delay: 460),
      ..._nameIn('pc', 480),
    ],
  ),

  // 4 — Frame Counter -------------------------------------------------------------
  SplashDef(
    id: 'pho-frame-counter',
    cat: 'photo',
    sub: 'filters',
    name: 'Frame Counter',
    line: 'In a film camera’s little counter window the frame numbers roll up and stop on the shot count.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Rollmark', 'tagline': 'Every frame counts', 'mark': 'lens', 'sale': '24', 'bg': '#121a22', 'ink': '#e9eef2', 'accent': '#f2b84b', 'homeBg': '#f4f6f8', 'homeInk': '#121a22'},
    build: (c) {
      final items = _fcItems(c);
      final font = SplashFonts.grotesk(size: 30, weight: FontWeight.w700, color: c.ink, height: 1).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
      final win = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minWidth: 76),
          color: c.bg,
          child: Stack(children: [
            const Positioned.fill(child: InsetShadow(color: Color.fromRGBO(0, 0, 0, .45), y: 2, blur: 6, radius: 12)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: RollWindow(
                height: _fcH,
                child: Part(
                  'fc-col',
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    for (final t in items) SizedBox(height: _fcH, child: Center(widthFactor: 1, child: Line(t, font))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
      final plate = Part(
        'fc-plate',
        child: DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.ink, .08, c.bg), borderRadius: BorderRadius.circular(22)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: InsetShadow(color: cmix(c.ink, .16, transparent), spread: 1.5, radius: 22)),
            Padding(padding: const EdgeInsets.fromLTRB(30, 22, 30, 20), child: win),
            // The index: a 12 × 8 triangle pointing down, centred, 8 px from the top.
            Positioned(
              left: 0,
              right: 0,
              top: 8,
              child: Center(
                child: Part('fc-idx', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 12, 8), width: 12, height: 8, shapes: [SvgShape.path('M0 0H12L6 8Z', fill: c.accent)])),
              ),
            ),
          ]),
        ),
      );
      return _col(c, plate, pre: 'fc', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) {
      final n = _fcItems(c).length;
      return [
        Tk('fc-plate', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        // Roll: one frame per detent, slowing into the count.
        Tk('fc-col', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -(n - 1) * _fcH))], dur: 680, ease: const Cubic(.3, .7, .2, 1), delay: 120),
        Tk('fc-idx', const [Kf(o: 0, t: Tf(y: -4)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 640),
        ..._nameIn('fc', 500),
      ];
    },
  ),

  // 5 — Develop -------------------------------------------------------------------
  SplashDef(
    id: 'pho-develop',
    cat: 'photo',
    sub: 'filters',
    name: 'Develop',
    line: 'A drawn scene appears as a film negative, inverted colours, and develops into its true colours.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fixbath', 'tagline': 'Develop every shot by hand', 'mark': 'sun', 'bg': '#f2e9dc', 'ink': '#2c2119', 'accent': '#c9553b', 'homeBg': '#fbf7f1', 'homeInk': '#2c2119'},
    build: (c) {
      final bg = c.bg, ink = c.ink, accent = c.accent;
      // The positive (sky, sun, far hills, near hills, edge) and its negative.
      final pos = [hexMix(bg, accent, .22), accent, hexMix(ink, accent, .35), hexMix(ink, bg, .1), hexMix(ink, bg, .75)];
      final neg = [for (final v in pos) _inv(v)];
      Widget scene(String cls, List<Color> p) => Positioned.fill(
            child: Part(cls,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 150), width: 220, height: 150, shapes: [
                  SvgShape.rect(0, 0, 220, 150, rx: 14, fill: p[0]),
                  SvgShape.circle(152, 54, 22, fill: p[1]),
                  SvgShape.path('M0 112 52 70l40 30 44-44 84 62v18a14 14 0 0 1-14 14H14A14 14 0 0 1 0 136z', fill: p[2]),
                  SvgShape.path('M0 128c40-18 86-22 130-10s70 6 90-4v22a14 14 0 0 1-14 14H14A14 14 0 0 1 0 136z', fill: p[3]),
                  SvgShape.rect(1, 1, 218, 148, rx: 13, stroke: p[4], width: 2),
                ])),
          );
      final art = Part('dv-card', child: SizedBox(width: 220, height: 150, child: Stack(children: [scene('dv-pos', pos), scene('dv-neg', neg)])));
      return _col(c, art, pre: 'dv', size: 50, gap: 32);
    },
    intro: (c) => [
      Tk('dv-card', const [Kf(t: Tf(s: .95)), Kf(t: Tf(s: 1))], dur: 700, ease: Ease.out),
      // The negative shows, holds, then gives way to the positive under it.
      Tk('dv-neg', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .2), Kf(o: 1, off: .42, ease: _calm), Kf(o: 0, off: 1)], dur: 760, ease: Ease.linear),
      Tk('dv-pos', const [Kf(o: 0), Kf(o: 1)], dur: 380, ease: _calm, delay: 260),
      ..._nameIn('dv', 480),
    ],
  ),

  // 6 — Date Stamp ----------------------------------------------------------------
  SplashDef(
    id: 'pho-date-stamp',
    cat: 'photo',
    sub: 'filters',
    name: 'Date Stamp',
    line: 'Inside a viewfinder frame a segment-style date types in near the top left, in the accent, then the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Timestrip', 'tagline': 'The day stays on the shot', 'mark': 'lens', 'sale': '26 11 13', 'bg': '#162019', 'ink': '#ecf0e6', 'accent': '#7fd3c4', 'homeBg': '#f3f6f1', 'homeInk': '#162019'},
    build: (c) {
      final chars = _dsChars(c);
      final art = Part(
        'ds-frame',
        child: SizedBox(
          width: 250,
          height: 166,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: _box(cmix(c.ink, .07, c.bg), radius: BorderRadius.circular(12))),
            Positioned.fill(
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 250, 166), width: 250, height: 166, shapes: [
                SvgShape.path('M2 26V14A12 12 0 0 1 14 2h12M224 2h12a12 12 0 0 1 12 12v12M248 140v12a12 12 0 0 1-12 12h-12M26 164H14A12 12 0 0 1 2 152v-12',
                    stroke: c.ink, width: 2.5, opacity: .5),
                SvgShape.path('M30 116c40-16 80-18 120-8s52 6 70-2', stroke: c.ink, width: 2.5, opacity: .28),
              ]),
            ),
            Positioned(
              left: 20,
              top: 20,
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
                for (var i = 0; i < chars.length; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Part('ds-ch$i', child: _dsChar(c, chars[i])),
                ],
              ]),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ds', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      final n = _dsChars(c).length;
      final step = math.min(50, 380 / math.max(1, n));
      return [
        Tk('ds-frame', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out),
        // Typed: each character switches on after the last.
        for (var i = 0; i < n; i++) Tk('ds-ch$i', const [Kf(o: 0), Kf(o: 1)], dur: 70, ease: Ease.out, delay: 220 + i * step),
        ..._nameIn('ds', 520),
      ];
    },
  ),

  // ===================== COLLAGE & STORIES ====================================

  // 7 — Panel Split ---------------------------------------------------------------
  SplashDef(
    id: 'pho-panel-split',
    cat: 'photo',
    sub: 'collage',
    name: 'Panel Split',
    line: 'One coloured square appears, two gutters cut it into a 2×2 collage, and each panel takes its own shade.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Quadframe', 'tagline': 'Four shots, one layout', 'mark': 'spark', 'bg': '#fbf3ea', 'ink': '#2a1b2e', 'accent': '#7b4bd6', 'homeBg': '#fffaf5', 'homeInk': '#2a1b2e'},
    build: (c) {
      const double W = 200, h = W / 2;
      final tints = [c.accent, cmix(c.accent, .45, c.bg), cmix(c.ink, .82, c.accent), cmix(c.accent, .72, c.ink)];
      const r = Radius.circular(16);
      const rad = [BorderRadius.only(topLeft: r), BorderRadius.only(topRight: r), BorderRadius.only(bottomLeft: r), BorderRadius.only(bottomRight: r)];
      final art = SizedBox(
        width: W,
        height: W,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ps-base', child: _box(c.accent, radius: BorderRadius.circular(16)))),
          for (var i = 0; i < 4; i++)
            Positioned(left: (i % 2) * h, top: (i ~/ 2) * h, width: h, height: h, child: Part('ps-t$i', child: _box(tints[i], radius: rad[i]))),
          Positioned(left: -1, right: -1, top: h - 4, height: 8, child: Part('ps-gh', child: _box(c.bg))),
          Positioned(top: -1, bottom: -1, left: h - 4, width: 8, child: Part('ps-gv', child: _box(c.bg))),
          Positioned(left: h / 2 - 22, top: h / 2 - 22, child: Part('ps-mark', child: c.mark(size: 44, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'ps', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) => [
      Tk('ps-base', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out),
      // Two gutters cut from the centre outwards.
      Tk('ps-gh', [Kf(clip: ClipInset.pct(0, .5, 0, .5)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 340, ease: Ease.inOut, delay: 260),
      Tk('ps-gv', [Kf(clip: ClipInset.pct(.5, 0, .5, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 340, ease: Ease.inOut, delay: 340),
      // Each panel takes its own shade, one after another.
      for (final (k, t) in const [0, 1, 3, 2].indexed) _fadeIn('ps-t$t', 480 + k * 60, 260),
      Tk('ps-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 560),
      ..._nameIn('ps', 540),
    ],
  ),

  // 8 — Story Bars ----------------------------------------------------------------
  SplashDef(
    id: 'pho-story-bars',
    cat: 'photo',
    sub: 'collage',
    name: 'Story Bars',
    line: 'Four progress segments under the status bar fill one after another in the accent while the logo and name arrive.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Storyloft', 'tagline': 'Stories that hold together', 'mark': 'star', 'bg': '#1c1530', 'ink': '#fbf5ff', 'accent': '#ffb38a', 'homeBg': '#faf7fd', 'homeInk': '#1c1530'},
    build: (c) {
      const br = BorderRadius.all(Radius.circular(2));
      Widget seg(int i) => Expanded(
            child: ClipRRect(
              borderRadius: br,
              child: Stack(fit: StackFit.expand, children: [
                _box(cmix(c.ink, .22, transparent), radius: br),
                Part('sb-fill$i', origin: Alignment.centerLeft, child: _box(c.accent, radius: br)),
              ]),
            ),
          );
      return Stack(fit: StackFit.expand, children: [
        Positioned(
          left: 16,
          right: 16,
          top: 62,
          height: 4,
          child: Part('sb-bars', child: Row(children: [for (var i = 0; i < 4; i++) ...[if (i > 0) const SizedBox(width: 6), seg(i)]])),
        ),
        // `.sp-center` with padding-top 140: centred in what is below it.
        Padding(
          padding: const EdgeInsets.only(top: 140),
          child: _col(c, Part('sb-mark', child: c.mark(size: 76, color: c.accent)), pre: 'sb', size: 50, gap: 26),
        ),
      ]);
    },
    intro: (c) => [
      _fadeIn('sb-bars', 0, 200),
      // Segments fill in turn, each a steady pass.
      for (var i = 0; i < 4; i++) Moves.growX('sb-fill$i', 100 + i * 190, 190, i == 3 ? Ease.out : Ease.linear),
      Tk('sb-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 160),
      ..._nameIn('sb', 440),
    ],
  ),

  // 9 — Sticker Slap --------------------------------------------------------------
  SplashDef(
    id: 'pho-sticker-slap',
    cat: 'photo',
    sub: 'collage',
    name: 'Sticker Slap',
    line: 'A die-cut sticker with the logo lands on the screen at a slight tilt and presses flat, its shadow tightening.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stickwell', 'tagline': 'Stick it on any story', 'mark': 'star', 'bg': '#fdeee0', 'ink': '#2a1a12', 'accent': '#2f7a5b', 'homeBg': '#fffaf5', 'homeInk': '#2a1a12'},
    build: (c) {
      final art = SizedBox(
        width: 156,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            left: 8,
            top: 8,
            right: 8,
            bottom: 8,
            // box-shadow: 0 10px 22px …22, 0 2px 4px …16 (CSS first on top;
            // Flutter's list paints first at the bottom).
            child: Part('ss-shadow',
                child: OuterShadow(oval: true, shadows: [
                  cssShadow(0, 2, 4, const Color.fromRGBO(40, 20, 10, .16)),
                  cssShadow(0, 10, 22, const Color.fromRGBO(40, 20, 10, .22)),
                ])),
          ),
          Positioned.fill(
            child: Part(
              'ss-stk',
              child: DecoratedBox(
                decoration: const BoxDecoration(color: _white, shape: BoxShape.circle),
                child: Center(
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: c.mark(size: 70, color: _white),
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) => [
      Tk('ss-stk', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      Tk('ss-stk', const [Kf(t: Tf(rot: -3, s: .9, y2: -10)), Kf(t: Tf(rot: 6, s: 1, y2: 0))], spring: Spring.snappy),
      // The shadow: wide and soft while lifted, close and firm once pressed.
      Tk('ss-shadow', const [Kf(o: 0, t: Tf(rot: 6, s: .86)), Kf(o: 1, t: Tf(rot: 6, s: 1))], dur: 360, ease: Ease.out, delay: 140),
      ..._nameIn('ss', 400),
    ],
  ),

  // 10 — Tape Corners -------------------------------------------------------------
  SplashDef(
    id: 'pho-tape-corners',
    cat: 'photo',
    sub: 'collage',
    name: 'Tape Corners',
    line: 'A blank print settles on the page and four strips of tape land on its corners, one after another.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scrapnook', 'tagline': 'Pin your days in place', 'mark': 'sun', 'bg': '#e6edf1', 'ink': '#1d2a35', 'accent': '#e0a43a', 'homeBg': '#f6f9fb', 'homeInk': '#1d2a35'},
    build: (c) {
      const double W = 220, H = 160;
      final tapeColor = cmix(c.accent, .62, transparent);
      Widget tape(int i) {
        final x = i.isOdd ? W - 30 : -26.0, y = i < 2 ? -8.0 : H - 12;
        return Positioned(
          left: x,
          top: y,
          width: 56,
          height: 20,
          child: Part('tc-tp$i', child: _box(tapeColor, radius: BorderRadius.circular(2))),
        );
      }

      final art = SizedBox(
        width: W,
        height: H,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'tc-card',
              child: Container(
                decoration: BoxDecoration(
                  color: cmix(c.bg, .25, _white),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [cssShadow(0, 6, 16, const Color.fromRGBO(20, 30, 40, .14))],
                ),
                alignment: Alignment.center,
                child: c.mark(size: 56, color: c.ink),
              ),
            ),
          ),
          // DOM order 0, 1, 3, 2.
          for (final i in const [0, 1, 3, 2]) tape(i),
        ]),
      );
      return _col(c, art, pre: 'tc', size: 50, gap: 36);
    },
    intro: (c) => [
      Tk('tc-card', const [Kf(o: 0, t: Tf(y: 10, rot: -1.5)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      // The tapes in DOM order (0, 1, 3, 2), each at its own turn.
      for (final (k, i) in const [0, 1, 3, 2].indexed)
        Tk('tc-tp$i', [Kf(o: 0, t: Tf(rot: _tapeR[i], s: 1.18)), Kf(o: 1, t: Tf(rot: _tapeR[i], s: 1))], dur: 260, ease: Ease.out, delay: 220 + k * 90),
      ..._nameIn('tc', 500),
    ],
  ),
];

/// Tape Corners: each strip's turn (`data-r`), by corner.
const List<double> _tapeR = [-38, 38, 38, -38];
