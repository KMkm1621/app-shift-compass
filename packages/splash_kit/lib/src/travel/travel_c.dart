// Travel splashes C (variants/trv-c.js) — trip planning and rides.
// Frame 0 is background only, intro ≤ 1000 ms, one idea each, the name lands
// last and holds still. Travel tone: small travel distances, no rushing
// camera, no flashing lights; any ETA is decorative and read from args.sale.
import 'dart:math' as math;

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

// ---- Local helpers (the trv-c.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// The file's `fadeUp` (default 320 ms, 10 px) and `fadeIn` (300 ms).
Tk _fadeUp(String p, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(p, delay, dur, dy);
Tk _fadeIn(String p, num delay, [int dur = 300]) => Moves.fadeIn(p, delay, dur);

/// `pop(c, el, delay, dur = 300, from = .5)`: opacity and scale(from) → 1 on
/// [Ease.out] (not a spring).
Tk _pop(String p, num delay, [int dur = 300, double from = .5]) =>
    Tk(p, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

/// `color-mix(in srgb, c p%, transparent)`.
Color _fade(Color c, double p) => c.withValues(alpha: c.a * p);

/// `nameBlock(c, p, {size, font, style, mark})`: the name (with an optional
/// mark before it, gap 12) over the tagline, a `.sp-col` with gap 8.
Widget _nameBlock(SplashCtx c, String p, TextStyle word, {Widget? mark}) {
  final w = Part('$p-word', child: Line(c.a.brand, word));
  return Column(mainAxisSize: MainAxisSize.min, children: [
    if (mark == null) w else Row(mainAxisSize: MainAxisSize.min, children: [mark, const SizedBox(width: 12), w]),
    const SizedBox(height: 8),
    Part('$p-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// `nameIn(c, p, d)`.
List<Tk> _nameIn(String p, num d) => [_fadeUp('$p-word', d, 320, 10), _fadeUp('$p-tag', d + 80, 280, 6)];

/// `.sp-center` > `.sp-col` with [gap] between [children].
Widget _centerCol(double gap, List<Widget> children) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
      ]),
    );

/// `carTop(w, h, body, glass)`: a top-down car heading right (viewBox 30 × 18).
Widget _carTop(double w, double h, Color body, Color glass) => SvgPaint(
      width: w,
      height: h,
      viewBox: const Rect.fromLTWH(0, 0, 30, 18),
      shapes: [
        SvgShape.rect(1, 1, 28, 16, rx: 6, fill: body),
        SvgShape.rect(18, 3, 5, 12, rx: 2, fill: glass),
        SvgShape.rect(5, 3.5, 3, 11, rx: 1.5, fill: glass, opacity: .7),
      ],
    );

/// `carSide(body, glass)`: a small car seen from the side (72 × 34) — body,
/// cabin with two windows, two wheels ringed in the body colour.
Widget _carSide(Color body, Color glass) => SvgPaint(
      width: 72,
      height: 34,
      viewBox: const Rect.fromLTWH(0, 0, 72, 34),
      shapes: [
        SvgShape.path('M16 16L24 6C25 4.7 26.5 4 28 4H44C45.6 4 47 4.7 48 6L56 16Z', fill: body),
        SvgShape.rect(3, 15, 66, 12, rx: 5, fill: body),
        SvgShape.path('M22 15L27 8H34V15Z', fill: glass),
        SvgShape.path('M38 8H44C44.9 8 45.6 8.4 46 9L51 15H38Z', fill: glass),
        SvgShape.circle(18, 27, 6, fill: glass, stroke: body, width: 3),
        SvgShape.circle(54, 27, 6, fill: glass, stroke: body, width: 3),
      ],
    );

/// `brand.trim().charAt(0).toUpperCase()`.
String _initial(SplashCtx c) {
  final b = c.a.brand.trim();
  return b.isEmpty ? '' : b[0].toUpperCase();
}

/// The mark with each `path` / `circle` drawn on by its own part
/// `[prefix]0`, `[prefix]1`, … (the HTML's `.x path, .x circle` in document
/// order; rects and the monogram letter stay whole).
Widget _drawnMark(SplashCtx c, String prefix, double size, Color color) {
  final shapes = Mark.shapes(c.a.mark, color);
  final drawn = [for (var i = 0; i < shapes.length; i++) if (shapes[i].isPath || shapes[i].circle != null) i];
  Widget nest(int k, List<double> acc) {
    if (k == drawn.length) {
      final each = List<double>.filled(shapes.length, 1);
      for (var j = 0; j < drawn.length; j++) {
        each[drawn[j]] = acc[j];
      }
      return c.mark(size: size, color: color, drawEach: each);
    }
    return Part.builder('$prefix$k', builder: (_, v) => nest(k + 1, [...acc, v.draw]));
  }

  return nest(0, const []);
}

/// How many parts [_drawnMark] gives the mark.
int _drawnCount(SplashCtx c) => Mark.shapes(c.a.mark, _black).where((s) => s.isPath || s.circle != null).length;

// ---- Itinerary dots -------------------------------------------------------------

typedef _Pt = (double, double);

/// The build's `dots(a, k, b, step, skip0, skip1)`: a quadratic route sampled
/// at 201 points, then dots every [step] px of arc length (the same numbers,
/// rounded to .1 like the HTML's `toFixed(1)`).
List<_Pt> _dots(_Pt a, _Pt k, _Pt b, double step, double skip0, double skip1) {
  _Pt quad(double t) => (
        (1 - t) * (1 - t) * a.$1 + 2 * (1 - t) * t * k.$1 + t * t * b.$1,
        (1 - t) * (1 - t) * a.$2 + 2 * (1 - t) * t * k.$2 + t * t * b.$2,
      );
  final pts = [for (var i = 0; i <= 200; i++) quad(i / 200)];
  var len = 0.0;
  final acc = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    final dx = pts[i].$1 - pts[i - 1].$1, dy = pts[i].$2 - pts[i - 1].$2;
    len += math.sqrt(dx * dx + dy * dy);
    acc.add(len);
  }
  final out = <_Pt>[];
  for (var s = skip0; s <= len - skip1; s += step) {
    final i = acc.indexWhere((v) => v >= s);
    out.add((toFixed(pts[i].$1, 1), toFixed(pts[i].$2, 1)));
  }
  return out;
}

const _itP1 = (44.0, 150.0), _itP2 = (216.0, 150.0), _itP3 = (130.0, 112.0);
final List<_Pt> _itR1 = _dots(_itP1, (130.0, 204.0), _itP2, 11, 14, 14);
final List<_Pt> _itR2 = _dots(_itP2, (198.0, 116.0), (145.0, 113.0), 11, 14, 4);

// ---- Car loop ---------------------------------------------------------------------

/// The rounded square's arc-length path (half side 60, radius 34), from the
/// top middle, clockwise: `[x, y, heading]` at distance [d] (the HTML's `pos`).
const double _clR = 34, _clL = 26, _clQ = math.pi / 2 * _clR;
List<double> _clAt(int seg, double s) {
  List<double> arc(double cx, double cy, double a0) {
    final a = a0 + s / _clQ * 90;
    return [cx + _clR * math.cos(a * math.pi / 180), cy + _clR * math.sin(a * math.pi / 180), a + 90];
  }

  return switch (seg) {
    0 => [s, -60, 0],
    1 => arc(26, -26, -90),
    2 => [60, -26 + s, 90],
    3 => arc(26, 26, 0),
    4 => [26 - s, 60, 180],
    5 => arc(-26, 26, 90),
    6 => [-60, 26 - s, 270],
    7 => arc(-26, -26, 180),
    _ => [-26 + s, -60, 360],
  };
}

const _clLens = [_clL, _clQ, 52.0, _clQ, 52.0, _clQ, 52.0, _clQ, _clL];

List<double> _clPos(double d) {
  for (var i = 0; i < _clLens.length; i++) {
    if (d <= _clLens[i]) return _clAt(i, d);
    d -= _clLens[i];
  }
  return [0, -60, 360];
}

const _clFrame = 'M80 20H106A34 34 0 0 1 140 54V106A34 34 0 0 1 106 140H54A34 34 0 0 1 20 106V54A34 34 0 0 1 54 20Z';

// ---- ETA tick -----------------------------------------------------------------------

/// The pill's count from args.sale: (the minutes shown, one after another;
/// the words after the number).
(List<int>, String) _etaSeq(SplashCtx c) {
  final s = (c.a.sale == null || c.a.sale!.isEmpty ? '3 min' : c.a.sale!).trim();
  final m = RegExp(r'^(\d+)\s*(.*)$').firstMatch(s);
  final n0 = m == null ? 3 : (int.tryParse(m.group(1)!) ?? 0);
  final n = math.max(1, n0 == 0 ? 3 : n0);
  final rest = m == null ? 'min' : (m.group(2)!.isEmpty ? 'min' : m.group(2)!);
  final seq = n <= 4 ? [for (var i = 0; i < n; i++) n - i] : [n, (n / 2).ceil(), 1];
  return (seq, rest);
}

// ---- Pin bounce -----------------------------------------------------------------------

/// The mark (88 px) with its first circle as its own part `pb2-eye`, scaled
/// about the circle's centre (`transform-box: fill-box`). Null eye = no circle.
(Widget, bool) _pinWithEye(SplashCtx c, double size, Color color) {
  final shapes = Mark.shapes(c.a.mark, color);
  final ci = shapes.indexWhere((s) => s.circle != null);
  if (ci < 0) return (c.mark(size: size, color: color), false);
  final (cx, cy, _) = shapes[ci].circle!;
  return (
    SizedBox.square(
      dimension: size,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: SvgPaint(shapes: shapes.sublist(0, ci))),
        Positioned.fill(child: Part('pb2-eye', origin: Alignment(cx / 32 - 1, cy / 32 - 1), child: SvgPaint(shapes: [shapes[ci]]))),
        Positioned.fill(child: SvgPaint(shapes: shapes.sublist(ci + 1))),
      ]),
    ),
    true
  );
}

final List<SplashDef> travelC = [
  // ===================== TRIP PLANNING ========================================

  // 1 — Itinerary dots
  SplashDef(
    id: 'trv-itinerary-dots',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Itinerary dots',
    line: 'Two stops appear and a dotted route joins them in order; the last stop lands as the logo pin above the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stopover', 'tagline': 'Every day, mapped out', 'mark': 'pin', 'bg': '#f4efe6', 'ink': '#1d2b36', 'accent': '#d9592b', 'homeBg': '#fbf8f2', 'homeInk': '#1d2b36'},
    build: (c) {
      final dotC = cmix(c.ink, .55, c.bg);
      // The SVG's viewBox starts at y 40: a point (x, y) sits at (x, y − 40).
      Widget dot(_Pt p, String name) => _at(p.$1 - 2.6, p.$2 - 40 - 2.6, 5.2, 5.2, Part(name, child: DecoratedBox(decoration: BoxDecoration(color: dotC, shape: BoxShape.circle))));
      Widget stop(_Pt p, String name) => Positioned.fill(
            child: Part(name,
                origin: Alignment(p.$1 / 130 - 1, (p.$2 - 40) / 75 - 1),
                child: SvgPaint(
                  width: 260,
                  height: 150,
                  viewBox: const Rect.fromLTWH(0, 40, 260, 150),
                  shapes: [
                    SvgShape.circle(p.$1, p.$2, 9, fill: c.bg, stroke: c.accent, width: 3.5),
                    SvgShape.circle(p.$1, p.$2, 3.5, fill: c.accent),
                  ],
                )),
          );
      return _centerCol(30, [
        SizedBox(
          width: 260,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _itR1.length; i++) dot(_itR1[i], 'it-d1-$i'),
            for (var i = 0; i < _itR2.length; i++) dot(_itR2[i], 'it-d2-$i'),
            stop(_itP1, 'it-s1'),
            stop(_itP2, 'it-s2'),
            Positioned(left: _itP3.$1 - 34, top: _itP3.$2 - 40 - 62, child: Part('it-pin', origin: Alignment.bottomCenter, child: c.mark(size: 68, color: c.accent, kind: 'pin'))),
          ]),
        ),
        _nameBlock(c, 'it', SplashFonts.word(c.ink, size: 44)),
      ]);
    },
    intro: (c) => [
      _pop('it-s1', 0, 280),
      for (var i = 0; i < _itR1.length; i++) _fadeIn('it-d1-$i', 120 + i * (300 / _itR1.length), 120),
      _pop('it-s2', 400, 280),
      for (var i = 0; i < _itR2.length; i++) _fadeIn('it-d2-$i', 480 + i * (150 / _itR2.length), 120),
      Tk('it-pin', const [Kf(o: 0, t: Tf(y: -14, s: .85)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 600),
      ..._nameIn('it', 620),
    ],
  ),

  // 2 — Suitcase pack
  SplashDef(
    id: 'trv-suitcase-pack',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Suitcase pack',
    line: 'A suitcase lid swings shut, two latches click down, and the logo sticker lands on the lid.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Carryall', 'tagline': 'Pack the plan, not the stress', 'mark': 'globe', 'bg': '#1b3947', 'ink': '#fdf5e8', 'accent': '#f0b442', 'homeBg': '#f6f8f8', 'homeInk': '#14303c'},
    build: (c) {
      final shade = cmix(c.accent, .78, _black);
      const vb = Rect.fromLTWH(0, 0, 220, 166);
      Widget latch(String name, double x) => _at(x, 82, 14, 20, Part(name, child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3.5)))));
      return _centerCol(30, [
        Part(
          'sc-case',
          child: SizedBox(
            width: 220,
            height: 166,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: vb, shapes: [
                  const SvgShape.ellipse(110, 160, 92, 6, fill: _black, opacity: .22),
                  SvgShape.path('M20 92H200V136a18 18 0 0 1-18 18H38a18 18 0 0 1-18-18Z', fill: c.accent),
                  SvgShape.path('M58 98V148M162 98V148', stroke: shade, width: 3, opacity: .55),
                ]),
              ),
              // The lid turns about (20, 92) of the view box.
              Positioned.fill(
                child: Part('sc-lid',
                    origin: const Alignment(20 / 110 - 1, 92 / 83 - 1),
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M84 34V22a6 6 0 0 1 6-6h40a6 6 0 0 1 6 6V34', stroke: shade, width: 7),
                      SvgShape.path('M20 92V52a18 18 0 0 1 18-18H182a18 18 0 0 1 18 18V92Z', fill: c.accent),
                      SvgShape.path('M58 42V88M162 42V88', stroke: shade, width: 3, opacity: .55),
                      SvgShape.path('M20 90H200', stroke: shade, width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    ])),
              ),
              latch('sc-l1', 70),
              latch('sc-l2', 136),
              _at(
                  88,
                  41,
                  44,
                  44,
                  Part('sc-sticker',
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle, boxShadow: [BoxShadow(color: shade, offset: const Offset(0, 2))]),
                        child: Center(child: c.mark(size: 28, color: c.bg)),
                      ))),
            ]),
          ),
        ),
        _nameBlock(c, 'sc', SplashFonts.word(c.ink, size: 44)),
      ]);
    },
    intro: (c) => [
      _fadeUp('sc-case', 0, 300, 10),
      Tk('sc-lid', const [Kf(t: Tf(rot: -38)), Kf(t: Tf(rot: 0))], dur: 420, ease: Ease.inOut, delay: 100),
      // The click: the case settles 2 px as the latches drop.
      Tk('sc-case', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(y: 2), off: .35, ease: Ease.out), Kf(t: Tf())], dur: 240, ease: Ease.linear, delay: 520, add: true),
      Tk('sc-l1', const [Kf(o: 0, t: Tf(y: -7)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 500),
      Tk('sc-l2', const [Kf(o: 0, t: Tf(y: -7)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 580),
      Tk('sc-sticker', const [Kf(o: 0, t: Tf(rot: -22, s: .85)), Kf(o: 1, t: Tf(rot: -8, s: 1))], dur: 320, ease: Ease.out, delay: 640),
      ..._nameIn('sc', 600),
    ],
  ),

  // 3 — Packing list
  SplashDef(
    id: 'trv-packing-list',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Packing list',
    line: 'Three list lines tick off one by one; the third tick hands over to the check logo beside the name.',
    uses: const ['brand', 'tagline', 'categories[3]', 'mark', 'colours'],
    args: const {
      'brand': 'Packwise',
      'tagline': 'Ready before you go',
      'mark': 'check',
      'bg': '#f6f1e7',
      'ink': '#25211b',
      'accent': '#2c7a69',
      'categories': ['Passport', 'Chargers', 'Sunscreen', 'Tickets'],
      'homeBg': '#fbf8f2',
      'homeInk': '#25211b',
    },
    build: (c) {
      final items = c.a.categories.take(3).toList();
      const vb = Rect.fromLTWH(0, 0, 26, 26);
      final text = SplashFonts.sans(size: 17, weight: FontWeight.w500, height: SplashFonts.normalHeight(SplashFace.sans, 17));
      Widget row(int i) => Part(
            'pl-row$i',
            child: SizedBox(
              height: 40,
              child: Row(children: [
                SizedBox(
                  width: 26,
                  height: 26,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(1.5, 1.5, 23, 23, rx: 7, stroke: cmix(c.ink, .3, c.bg), width: 2)])),
                    Positioned.fill(child: Part('pl-box$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(1.5, 1.5, 23, 23, rx: 7, fill: c.accent)]))),
                    Positioned.fill(
                      child: Part.builder('pl-tick$i',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: const [SvgShape.path('M7.5 13.5l4 4 7.5-8.5', stroke: _white, width: 2.6)])),
                    ),
                  ]),
                ),
                const SizedBox(width: 14),
                Part.builder('pl-t$i', builder: (_, v) => Text(items[i], maxLines: 1, softWrap: false, style: text.copyWith(color: v.color ?? c.ink))),
              ]),
            ),
          );
      return _centerCol(34, [
        Part(
          'pl-card',
          child: Container(
            width: 228,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(22),
              // CSS paints the first shadow on top; Flutter the last.
              boxShadow: [cssShadow(0, 10, 30, const Color.fromRGBO(40, 30, 10, .18), spread: -12), cssShadow(0, 1, 0, const Color.fromRGBO(0, 0, 0, .04))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [for (var i = 0; i < items.length; i++) row(i)]),
          ),
        ),
        _nameBlock(c, 'pl', SplashFonts.word(c.ink, size: 42), mark: _drawnMark(c, 'pl-m', 40, c.accent)),
      ]);
    },
    intro: (c) {
      const at = [240, 380, 520];
      final n = math.min(3, c.a.categories.length);
      return [
        _fadeUp('pl-card', 0, 320, 12),
        for (var i = 0; i < n; i++) _fadeIn('pl-row$i', 60 + i * 50, 240),
        for (var i = 0; i < n; i++) _pop('pl-box$i', at[i], 180, .7),
        for (var i = 0; i < n; i++) Moves.draw('pl-tick$i', at[i] + 60, 200, Ease.out),
        for (var i = 0; i < n; i++) Tk('pl-t$i', [Kf(color: c.ink), Kf(color: c.muted)], dur: 240, ease: Ease.out, delay: at[i] + 80),
        for (var i = 0; i < _drawnCount(c); i++) Moves.draw('pl-m$i', 600 + i * 90, 280, Ease.out),
        ..._nameIn('pl', 620),
      ];
    },
  ),

  // 4 — Sun horizon
  SplashDef(
    id: 'trv-sun-horizon',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Sun horizon',
    line: 'A horizon line draws and a sun rises slowly over it; the sun’s disc carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Daybreak', 'tagline': 'Trips that start at first light', 'mark': 'globe', 'bg': '#fdeedc', 'ink': '#3a1c12', 'accent': '#e8652b', 'homeBg': '#fff9f2', 'homeInk': '#3a1c12'},
    build: (c) {
      Widget bar(String name, double l, double t, double w, double h, Color color) =>
          _at(l, t, w, h, Part(name, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(h)))));
      return _centerCol(30, [
        SizedBox(
          width: 260,
          height: 168,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
                0,
                0,
                260,
                146,
                ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    _at(40, 6, 180, 200, Part('sh-glow', child: RadialGlow(colors: [_fade(c.accent, .26), _fade(c.accent, 0)]))),
                    _at(
                        72,
                        22,
                        116,
                        116,
                        Part('sh-sun',
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                              child: Center(child: Part('sh-mark', child: c.mark(size: 58, color: c.bg))),
                            ))),
                  ]),
                )),
            bar('sh-line', 0, 145, 260, 2, c.ink),
            bar('sh-r1', 78, 155, 104, 3, cmix(c.accent, .55, c.bg)),
            bar('sh-r2', 104, 164, 52, 3, cmix(c.accent, .4, c.bg)),
          ]),
        ),
        _nameBlock(c, 'sh', SplashFonts.word(c.ink, size: 44)),
      ]);
    },
    intro: (c) => [
      Tk('sh-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 460, ease: Ease.out),
      Tk('sh-sun', const [Kf(t: Tf(y: 128)), Kf(t: Tf(y: 0))], dur: 720, ease: Ease.out, delay: 100),
      _fadeIn('sh-glow', 240, 600),
      _fadeIn('sh-mark', 420, 360),
      Tk('sh-r1', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 400, ease: Ease.out, delay: 340),
      Tk('sh-r2', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 400, ease: Ease.out, delay: 420),
      ..._nameIn('sh', 600),
    ],
  ),

  // ===================== RIDES ==================================================

  // 5 — Pin bounce
  SplashDef(
    id: 'trv-pin-bounce',
    cat: 'travel',
    sub: 'rides',
    name: 'Pin bounce',
    line: 'A pickup pin drops onto a road, bounces once softly, and the logo winks.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kurbo', 'tagline': 'Rides around the corner', 'mark': 'pin', 'bg': '#12161c', 'ink': '#ffffff', 'accent': '#ffc83d', 'homeBg': '#f7f7f5', 'homeInk': '#12161c'},
    build: (c) {
      final (pin, _) = _pinWithEye(c, 88, c.accent);
      return _centerCol(30, [
        SizedBox(
          width: 280,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
                0,
                86,
                280,
                64,
                Part('pb2-road',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: const Color(0xFF252C36), borderRadius: BorderRadius.circular(32)),
                      child: Stack(clipBehavior: Clip.none, children: [
                        for (var i = 0; i < 6; i++)
                          _at(30 + i * 40.0, 30, 22, 4,
                              Part('pb2-dash$i', child: DecoratedBox(decoration: BoxDecoration(color: const Color.fromRGBO(255, 255, 255, .4), borderRadius: BorderRadius.circular(2))))),
                      ]),
                    ))),
            _at(122, 113, 36, 10,
                const Part('pb2-shadow', child: DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .55), borderRadius: BorderRadius.all(Radius.elliptical(18, 5)))))),
            // The pin's tip (y 58 / 64) sits on the road's centre line: top 118 − 88·58/64.
            _at(96, 118 - 88 * 58 / 64, 88, 88, Part('pb2-pin', origin: Alignment.bottomCenter, child: Part('pb2-pin-in', origin: Alignment.bottomCenter, child: pin))),
          ]),
        ),
        _nameBlock(c, 'pb2', SplashFonts.wordGrotesk(c.ink, size: 46)),
      ]);
    },
    intro: (c) {
      final fall = Ease.cb(.45, 0, .85, .55);
      final hasEye = Mark.shapes(c.a.mark, _black).any((s) => s.circle != null);
      return [
        _fadeIn('pb2-road', 0, 260),
        for (var i = 0; i < 6; i++) Tk('pb2-dash$i', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 60 + i * 40),
        _fadeIn('pb2-pin', 140, 120),
        Tk(
            'pb2-pin',
            [
              Kf(t: const Tf(y: -58), off: 0, ease: fall),
              const Kf(t: Tf(y: 0), off: .46, ease: Ease.out),
              Kf(t: const Tf(y: -11), off: .7, ease: fall),
              const Kf(t: Tf(y: 0), off: 1),
            ],
            dur: 560,
            ease: Ease.linear,
            delay: 140),
        Tk(
            'pb2-pin-in',
            const [
              Kf(t: Tf(), off: 0),
              Kf(t: Tf(), off: .44, ease: Ease.out),
              Kf(t: Tf(sx: 1.06, sy: .92), off: .54, ease: Ease.out),
              Kf(t: Tf(), off: .7),
              Kf(t: Tf(), off: .96, ease: Ease.out),
              Kf(t: Tf(sx: 1.03, sy: .96), off: .985, ease: Ease.out),
              Kf(t: Tf(), off: 1),
            ],
            dur: 560,
            ease: Ease.linear,
            delay: 140),
        Tk(
            'pb2-shadow',
            [
              Kf(o: 0, t: const Tf(s: .5), off: 0, ease: fall),
              const Kf(o: 1, t: Tf(s: 1), off: .46, ease: Ease.out),
              Kf(o: .7, t: const Tf(s: .8), off: .7, ease: fall),
              const Kf(o: 1, t: Tf(s: 1), off: 1),
            ],
            dur: 560,
            ease: Ease.linear,
            delay: 140),
        // The wink: the pin's eye closes once and opens.
        if (hasEye)
          Tk('pb2-eye', const [Kf(t: Tf(sy: 1), ease: Ease.inOut), Kf(t: Tf(sy: .12), off: .4, ease: Ease.out), Kf(t: Tf(sy: 1))], dur: 240, ease: Ease.linear, delay: 720),
        ..._nameIn('pb2', 600),
      ];
    },
  ),

  // 6 — Car loop
  SplashDef(
    id: 'trv-car-loop',
    cat: 'travel',
    sub: 'rides',
    name: 'Car loop',
    line: 'A small car drives once around a rounded square; its trail becomes the icon frame and the initial settles inside.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Orbo', 'tagline': 'Around town, on time', 'mark': 'monogram', 'bg': '#1c1442', 'ink': '#ffffff', 'accent': '#ff8f6b', 'homeBg': '#f7f5fc', 'homeInk': '#1c1442'},
    build: (c) => _centerCol(28, [
      SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('cl-frame',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 160), draw: v.draw, shapes: [SvgShape.path(_clFrame, stroke: c.accent, width: 7)])),
          ),
          // `inset:0; display:grid; place-items:center; padding-bottom:6px`.
          Positioned.fill(
            child: Part('cl-letter',
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Center(child: Text(_initial(c), maxLines: 1, softWrap: false, style: SplashFonts.display(size: 64, weight: FontWeight.w600, color: c.ink, height: 1))),
                )),
          ),
          _at(65, 11, 30, 18, Part('cl-car', child: _carTop(30, 18, c.ink, c.bg))),
        ]),
      ),
      _nameBlock(c, 'cl', SplashFonts.word(c.ink, size: 44)),
    ]),
    intro: (c) {
      final total = _clLens.fold<double>(0, (a, b) => a + b);
      double ease(double t) => (1 - math.cos(math.pi * t)) / 2;
      const n = 60;
      final car = <Kf>[], dash = <Kf>[];
      for (var i = 0; i <= n; i++) {
        final p = ease(i / n), xyr = _clPos(p * total);
        car.add(Kf(t: Tf(x: toFixed(xyr[0], 2), y: toFixed(xyr[1] + 60, 2), rot: toFixed(xyr[2], 2))));
        // dasharray '1 1', offset 1 − p (4 places); engine.js starts 1 at 1.02.
        final off = toFixed(1 - p, 4);
        dash.add(Kf(draw: off >= 1 ? -.02 : 1 - off));
      }
      car[n] = const Kf(t: Tf(x: 0, y: 0, rot: 360));
      return [
        Tk('cl-car', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .16), Kf(o: 1, off: .82, ease: Ease.out), Kf(o: 0, off: 1)], dur: 860, ease: Ease.linear),
        Tk('cl-car', car, dur: 700, ease: Ease.linear, delay: 40, add: true),
        Tk('cl-frame', dash, dur: 700, ease: Ease.linear, delay: 40),
        Tk('cl-letter', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 640),
        ..._nameIn('cl', 600),
      ];
    },
  ),

  // 7 — ETA tick
  SplashDef(
    id: 'trv-eta-tick',
    cat: 'travel',
    sub: 'rides',
    name: 'ETA tick',
    line: 'A pickup pill counts its minutes down (from args.sale), then the logo and name settle under it.',
    uses: const ['brand', 'tagline', 'sale', 'mark', 'colours'],
    args: const {'brand': 'Nearo', 'tagline': 'Closer than you think', 'mark': 'pin', 'sale': '3 min away', 'bg': '#f1f3f6', 'ink': '#0f141b', 'accent': '#1f4fe0', 'homeBg': '#ffffff', 'homeInk': '#0f141b'},
    build: (c) {
      final (seq, rest) = _etaSeq(c);
      final font = SplashFonts.grotesk(size: 22, weight: FontWeight.w600, color: _white, height: 28 / 22);
      return _centerCol(30, [
        Part(
          'et-pill',
          child: Container(
            height: 56,
            padding: const EdgeInsets.only(left: 18, right: 24),
            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(28), boxShadow: [cssShadow(0, 10, 26, _fade(c.accent, .7), spread: -12)]),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(color: Color.fromRGBO(255, 255, 255, .18), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: _carTop(16, 10, _white, c.accent),
              ),
              const SizedBox(width: 12),
              // A 28 px window over the column of numbers.
              RollWindow(
                height: 28,
                child: Part(
                  'et-col',
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    for (final k in seq) SizedBox(height: 28, child: Text('$k', maxLines: 1, softWrap: false, textAlign: TextAlign.center, style: font)),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              Text(rest, maxLines: 1, softWrap: false, style: font),
            ]),
          ),
        ),
        _nameBlock(c, 'et', SplashFonts.wordSans(c.ink, size: 44), mark: Part('et-mark', child: c.mark(size: 40, color: c.accent))),
      ]);
    },
    intro: (c) {
      final k = _etaSeq(c).$1.length - 1;
      final frames = <Kf>[const Kf(t: Tf(y: 0), off: 0)];
      const t0 = .1;
      final span = .9 / math.max(1, k);
      for (var i = 1; i <= k; i++) {
        frames.add(Kf(t: Tf(y: -(i - 1) * 28.0), off: toFixed(t0 + (i - 1) * span, 3), ease: Ease.out));
        frames.add(Kf(t: Tf(y: -i * 28.0), off: toFixed(t0 + (i - 1) * span + span * .5, 3)));
      }
      frames.add(Kf(t: Tf(y: -k * 28.0), off: 1));
      return [
        Tk('et-pill', const [Kf(o: 0, t: Tf(y: 8, s: .94)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        if (k > 0) Tk('et-col', frames, dur: 440, ease: Ease.linear, delay: 240),
        Tk('et-mark', const [Kf(o: 0, t: Tf(y: -8, s: .85)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 620),
        ..._nameIn('et', 640),
      ];
    },
  ),

  // 8 — Pickup ring
  SplashDef(
    id: 'trv-pickup-ring',
    cat: 'travel',
    sub: 'rides',
    name: 'Pickup ring',
    line: 'Two rings pulse out from a pickup dot, a car seen from the side rolls up to the kerb below it, and the dot becomes the logo badge.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Curbie', 'tagline': 'Pickups, pinpointed', 'mark': 'monogram', 'bg': '#0c2b25', 'ink': '#effff7', 'accent': '#5ef0b4', 'homeBg': '#f4fbf8', 'homeInk': '#0c2b25'},
    build: (c) {
      Widget ring(String name) =>
          _at(46, 6, 128, 128, Part(name, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))));
      return _centerCol(30, [
        SizedBox(
          width: 220,
          height: 196,
          child: Stack(clipBehavior: Clip.none, children: [
            ring('pr-r1'),
            ring('pr-r2'),
            _at(101, 61, 18, 18, Part('pr-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))),
            _at(
                76,
                36,
                68,
                68,
                Part('pr-badge',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                      child: Center(child: Text(_initial(c), maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 34, weight: FontWeight.w700, color: c.bg, height: 1))),
                    ))),
            _at(50, 183, 120, 3, Part('pr-kerb', child: Opacity(opacity: .4, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1.5)))))),
            _at(74, 148, 72, 34, Part('pr-car', child: _carSide(c.ink, c.bg))),
          ]),
        ),
        _nameBlock(c, 'pr', SplashFonts.word(c.ink, size: 44)),
      ]);
    },
    intro: (c) {
      Tk ring(String p, num delay) => Tk(
          p,
          const [
            Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
            Kf(o: .9, t: Tf(s: .62), off: .12, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.35), off: 1),
          ],
          dur: 640,
          ease: Ease.linear,
          delay: delay);
      return [
        _pop('pr-dot', 0, 220, .6),
        ring('pr-r1', 80),
        ring('pr-r2', 300),
        Tk('pr-kerb', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: 160), // .4 is the part's own opacity
        Tk('pr-car', const [Kf(o: 0, t: Tf(x: -64)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.drawer, delay: 240),
        Tk('pr-badge', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.pop, delay: 600),
        ..._nameIn('pr', 620),
      ];
    },
  ),

  // 9 — Headlights
  SplashDef(
    id: 'trv-headlights',
    cat: 'travel',
    sub: 'rides',
    name: 'Headlights',
    line: 'Two headlamps come on once in the dark and their beams sweep up to light the wordmark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'NIGHTLINE', 'tagline': 'Late rides, safely home', 'mark': 'pin', 'bg': '#08090e', 'ink': '#ffffff', 'accent': '#ffe6a6', 'homeBg': '#f6f6f8', 'homeInk': '#0d0e14'},
    build: (c) {
      // `linear-gradient(to top, accent 26%, accent 7% 55%, transparent 90%)`
      // (each fade keeps the accent's hue: premultiplied).
      final beamFill = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [_fade(c.accent, .26), _fade(c.accent, .07), _fade(c.accent, 0)],
            stops: const [0, .55, .9],
          ),
        ),
      );
      final shape = ClipPoly.pct(const [(.46, 1), (.54, 1), (1, 0), (0, 0)]);
      Widget beam(String name, double x) => _at(x - 90, 0, 180, 250, Part(name, origin: Alignment.bottomCenter, child: ShapeClip(shape, child: beamFill)));
      Widget lamp(String name, double x) => _at(
          x - 15,
          244,
          30,
          10,
          Part(name,
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(5), boxShadow: [cssShadow(0, 0, 14, _fade(c.accent, .45), spread: 2)]),
              )));
      return Center(
        child: SizedBox(
          width: 320,
          height: 300,
          child: Stack(clipBehavior: Clip.none, children: [
            beam('hd-b1', 112),
            beam('hd-b2', 208),
            Positioned.fill(
              child: Part.builder('hd-hood',
                  builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 320, 300),
                      draw: v.draw,
                      shapes: const [SvgShape.path('M70 276C90 256 116 250 160 250s70 6 90 26', stroke: Color(0xFF2A2E3A), width: 3)])),
            ),
            lamp('hd-l1', 112),
            lamp('hd-l2', 208),
            Positioned(
              left: 0,
              right: 0,
              top: 58,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part.builder('hd-word', builder: (_, v) => Line(c.a.brand, SplashFonts.wordGrotesk(v.color ?? c.ink, size: 46, ls: .06))),
                const SizedBox(height: 8),
                Part('hd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
              ]),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      Tk sweep(String p, double from, double to, num delay) => Tk(p, [Kf(o: 0, t: Tf(rot: from)), Kf(o: 1, t: Tf(rot: to))], dur: 560, ease: Ease.out, delay: delay);
      const dim = Color(0xFF3A3E4A);
      return [
        Moves.draw('hd-hood', 0, 420, Ease.out),
        _fadeIn('hd-l1', 100, 200),
        _fadeIn('hd-l2', 100, 200),
        sweep('hd-b1', -34, 9, 180),
        sweep('hd-b2', 34, -9, 180),
        Tk('hd-word', const [Kf(o: 0, color: dim, off: 0), Kf(o: 1, color: dim, off: .35, ease: Ease.out), Kf(o: 1, color: _white, off: 1)], dur: 520, ease: Ease.linear, delay: 380),
        _fadeUp('hd-tag', 680, 300, 6),
      ];
    },
  ),

  // 10 — Super-app tiles
  SplashDef(
    id: 'trv-superapp-tiles',
    cat: 'travel',
    sub: 'rides',
    name: 'Super-app tiles',
    line: 'Car, scooter and bag tiles line up, then slide together and tuck behind the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Omnio', 'tagline': 'Ride, scoot, deliver', 'mark': 'spark', 'bg': '#f6f2ea', 'ink': '#1b1530', 'accent': '#6247f0', 'homeBg': '#fcfaf6', 'homeInk': '#1b1530'},
    build: (c) {
      final ink = c.ink;
      const vb = Rect.fromLTWH(0, 0, 40, 40);
      final icons = [
        SvgPaint(width: 40, height: 40, viewBox: vb, shapes: [
          SvgShape.path('M5 27v-6l4.5-8a3 3 0 0 1 2.6-1.5h15.8a3 3 0 0 1 2.6 1.5l4.5 8v6z', fill: ink),
          const SvgShape.path('M12 14.5h16l3 6H9z', fill: Color(0xFFFFE2D4)),
          SvgShape.circle(12, 28, 4.5, fill: ink, stroke: const Color(0xFFFFD9C6), width: 2.5),
          SvgShape.circle(28, 28, 4.5, fill: ink, stroke: const Color(0xFFFFD9C6), width: 2.5),
        ]),
        SvgPaint(width: 40, height: 40, viewBox: vb, shapes: [
          SvgShape.circle(9, 29, 5, stroke: ink, width: 3),
          SvgShape.circle(31, 29, 5, stroke: ink, width: 3),
          SvgShape.path('M9 29h15l5-19h-6M14 29l-2-6', stroke: ink, width: 3),
        ]),
        c.mark(size: 40, color: ink, kind: 'bag'),
      ];
      const tints = [Color(0xFFFFD9C6), Color(0xFFCDEEDD), Color(0xFFDCD5FF)];
      Widget tile(int i) => _at(
          82 + (i - 1) * 96.0,
          12,
          76,
          76,
          Part('st-t$i',
              child: DecoratedBox(
                decoration: BoxDecoration(color: tints[i], borderRadius: BorderRadius.circular(22)),
                child: Center(child: icons[i]),
              )));
      return _centerCol(30, [
        SizedBox(
          width: 240,
          height: 100,
          child: Stack(clipBehavior: Clip.none, children: [
            tile(0),
            tile(2),
            tile(1),
            _at(
                78,
                8,
                84,
                84,
                Part('st-logo',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 12, 28, _fade(c.accent, .8), spread: -12)]),
                      child: Center(child: c.mark(size: 48, color: _white)),
                    ))),
          ]),
        ),
        _nameBlock(c, 'st', SplashFonts.wordSans(c.ink, size: 44)),
      ]);
    },
    intro: (c) {
      // Each tile: appear in its row slot, hold, then slide to the stack,
      // ending fully tucked under the logo tile.
      const rest = [Tf(x: 96, y: 4, s: .8), Tf(x: 0, y: 4, s: .8), Tf(x: -96, y: 4, s: .8)];
      Tk tile(int i) => Tk(
          'st-t$i',
          [
            const Kf(o: 0, t: Tf(y: 12), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .38),
            const Kf(o: 1, t: Tf(), off: .5, ease: Ease.inOut),
            Kf(o: 1, t: rest[i], off: .9),
            Kf(o: 0, t: rest[i], off: 1),
          ],
          dur: 760,
          ease: Ease.linear,
          delay: i * 60);
      return [
        tile(0),
        tile(1),
        tile(2),
        Tk('st-logo', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.pop, delay: 600),
        ..._nameIn('st', 640),
      ];
    },
  ),
];
