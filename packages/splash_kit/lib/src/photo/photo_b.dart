// Photo and video splashes B (variants/pho-b.js) — photo editing and video
// editing. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Photo & video is crafted and quiet, like a good camera: precise mechanics,
// eased stops, no bounce-heavy springs, no flash. Every object is drawn flat
// in the args colours (no photos, no faces); any number shown is `sale`.

import 'dart:math' as math;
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

// ---- Local helpers (the pho-b.js helpers) ---------------------------------------

/// pho-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pho-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pho-b.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// pho-b.js `mix(p, a, b)`: `color-mix(in srgb, a p%, b)` (accent over bg by default).
Color _mix(SplashCtx c, double p, [Color? a, Color? b]) => cmix(a ?? c.accent, p / 100, b ?? c.bg);

TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// An SVG drawn 1:1 into a [w] × [h] box (viewBox = the box), overflow visible.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw);

String _n2(double v) => v.toStringAsFixed(2);

// ---- Histogram geometry ---------------------------------------------------------

double _hill(double x) => 12 + 74 * math.exp(-math.pow((x - 11.5) / 5.4, 2) / 2) + 10 * math.exp(-math.pow((x - 18.5) / 2.2, 2) / 2);

/// The hill polyline: 47 points at half-bar steps (`toFixed(1)` as the HTML).
Path _hillLine() {
  final p = Path();
  for (var k = 0; k < 47; k++) {
    final x = k / 2;
    final px = toFixed(x * 8 + 3, 1), py = toFixed(96 - _hill(x) - 3, 1);
    k == 0 ? p.moveTo(px, py) : p.lineTo(px, py);
  }
  return p;
}

// ---- Hue Ring geometry ----------------------------------------------------------

String _huePt(double deg) {
  const r = 72.0;
  final a = (deg - 90) * math.pi / 180;
  return '${_n2(90 + r * math.cos(a))} ${_n2(90 + r * math.sin(a))}';
}

final List<SplashDef> photoB = [
  // ===================== PHOTO EDITING ========================================

  // 1 — Tone Curve -------------------------------------------------------------
  SplashDef(
    id: 'pho-tone-curve',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Tone Curve',
    line: 'A straight tone line draws corner to corner across a small graph, then its two points ease apart and it bends into a gentle S.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Curvewell',
      'tagline': 'Tones, gently shaped',
      'mark': 'sun',
      'bg': '#1b1714',
      'ink': '#f5efe6',
      'accent': '#f0a95b',
      'homeBg': '#faf6f0',
      'homeInk': '#1b1714',
    },
    build: (c) {
      final grid = c.ink.withValues(alpha: .1);
      // The S's two midpoints sit 21 px off the diagonal (shadows down, highlights up).
      Widget dot(String cls, double x, double y) =>
          Positioned.fill(child: Part(cls, child: _svg(168, 168, [SvgShape.circle(x, y, 6, fill: c.bg, stroke: c.accent, width: 3)])));
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('tc-box',
                child: _svg(168, 168, [
                  SvgShape.rect(4, 4, 160, 160, rx: 10, stroke: c.ink.withValues(alpha: .28), width: 2, join: StrokeJoin.miter),
                  for (final v in const [42, 84, 126]) SvgShape.path('M$v 4V164M4 ${v}H164', stroke: grid, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          Positioned.fill(
            child: Part.builder('tc-line',
                builder: (_, v) => _svg(168, 168, [SvgShape.path('M8 160L160 8', stroke: c.ink.withValues(alpha: .7), width: 3)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part('tc-s', child: _svg(168, 168, [SvgShape.path('M8 160C64 160 56 112 84 84S104 8 160 8', stroke: c.accent, width: 4)])),
          ),
          dot('tc-d1', 56.5, 111.5),
          dot('tc-d2', 111.5, 56.5),
        ]),
      );
      return _col(c, art, pre: 'tc', size: 48);
    },
    intro: (c) {
      Tk bend(String part, double dy) => Tk(part, [
            const Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .45, ease: Ease.inOut),
            Kf(o: 1, t: Tf(y: dy), off: 1),
          ], dur: 620, ease: Ease.linear, delay: 300);
      return [
        _fadeIn('tc-box', 0, 320),
        Moves.draw('tc-line', 80, 360),
        bend('tc-d1', 21),
        bend('tc-d2', -21),
        // The straight line hands over to the S as the points move.
        Tk('tc-line', const [Kf(o: 1), Kf(o: 0)], dur: 340, ease: Ease.out, delay: 580),
        Tk('tc-s', const [Kf(o: 0), Kf(o: 1)], dur: 340, ease: Ease.out, delay: 560),
        ..._nameIn('tc', 540),
      ];
    },
  ),

  // 2 — Crop Snap --------------------------------------------------------------
  SplashDef(
    id: 'pho-crop-snap',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Crop Snap',
    line: 'Crop handles pull in from the sides of a wide frame and snap it to a tall 4:5 crop with the logo inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Cropline',
      'tagline': 'Frame it, then keep it',
      'mark': 'lens',
      'bg': '#f4f1ec',
      'ink': '#1f1d1a',
      'accent': '#2f6f62',
      'homeBg': '#fbfaf7',
      'homeInk': '#1f1d1a',
    },
    build: (c) {
      Widget scene() => Stack(fit: StackFit.expand, children: [
            CssBackground([CssLinearLayer(165, [_mix(c, 78, c.accent, _white), c.accent], const [0, .7])]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 64,
              child: ShapeClip(
                ClipPoly.pct(const [(0, .6), (.3, .1), (.52, .55), (.72, .25), (1, .7), (1, 1), (0, 1)]),
                child: ColoredBox(color: _mix(c, 70, c.accent, _black)),
              ),
            ),
          ]);
      Widget corner(double x, double y, String d) =>
          Positioned(left: x, top: y, width: 24, height: 24, child: _svg(24, 24, [SvgShape.path(d, stroke: c.ink, width: 4)]));
      final thirds = _svg(240, 200, [
        SvgShape.path('M93.3 0V200M146.7 0V200M40 66.7H200M40 133.3H200', stroke: _white.withValues(alpha: .45), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ]);
      final art = SizedBox(
        width: 240,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('cs-dim', child: scene())),
          Positioned.fill(
            child: Part('cs-crop',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: Part('cs-pic', child: scene())),
                  Positioned.fill(child: Part('cs-thirds', child: thirds)),
                  Positioned(left: 88, top: 68, child: Part('cs-mark', child: c.mark(size: 64, color: _white))),
                ])),
          ),
          Positioned.fill(
            child: Part('cs-l',
                child: Stack(clipBehavior: Clip.none, children: [corner(-4, -4, 'M2 22V2H22'), corner(-4, 180, 'M2 2V22H22')])),
          ),
          Positioned.fill(
            child: Part('cs-r',
                child: Stack(clipBehavior: Clip.none, children: [corner(220, -4, 'M2 2H22V22'), corner(220, 180, 'M22 2V22H2')])),
          ),
        ]),
      );
      return _col(c, art, pre: 'cs', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) => [
      // The wide frame shows dimmed, then only the crop stays.
      Tk('cs-dim', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: .32, off: .4, ease: Ease.out),
        Kf(o: .32, off: .7, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 820, ease: Ease.linear),
      _fadeIn('cs-pic', 0, 280),
      Tk('cs-crop', const [
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
        Kf(clip: ClipInset(Len(0), Len(40), Len(0), Len(40))),
      ], spring: Spring.snappy, delay: 330),
      Tk('cs-l', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 80),
      Tk('cs-r', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 80),
      Tk('cs-l', const [Kf(t: Tf()), Kf(t: Tf(x: 40))], spring: Spring.snappy, delay: 330),
      Tk('cs-r', const [Kf(t: Tf()), Kf(t: Tf(x: -40))], spring: Spring.snappy, delay: 330),
      Tk('cs-thirds', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 520),
      Tk('cs-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 420),
      ..._nameIn('cs', 540),
    ],
  ),

  // 3 — Histogram --------------------------------------------------------------
  SplashDef(
    id: 'pho-histogram',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Histogram',
    line: 'Twenty-four bars grow left to right at uneven heights and settle into a smooth hill under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Tonehill',
      'tagline': 'Read the light in every shot',
      'mark': 'sun',
      'bg': '#10161c',
      'ink': '#eef3f7',
      'accent': '#7fc4e8',
      'homeBg': '#f4f8fb',
      'homeInk': '#10161c',
    },
    build: (c) {
      final line = _hillLine();
      final art = SizedBox(
        width: 190,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 24; i++)
            Positioned(
              left: i * 8.0,
              bottom: 0,
              width: 6,
              height: jsRound(_hill(i.toDouble())).toDouble(),
              child: Part('hg-bar$i',
                  origin: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: toFixed(.55 + .4 * _hill(i.toDouble()) / 90, 2),
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(2))),
                    ),
                  )),
            ),
          Positioned.fill(
            child: Part.builder('hg-base',
                builder: (_, v) => _svg(190, 96, [SvgShape.path('M-6 96.5H196', stroke: c.ink.withValues(alpha: .3), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part.builder('hg-line', builder: (_, v) => _svg(190, 96, [SvgShape.fromPath(line, stroke: c.ink, width: 2)], draw: v.draw)),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('hg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          Part('hg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 30),
          art,
        ]),
      );
    },
    intro: (c) {
      double jit(int i) => 1 + .38 * math.sin(i * 2.3 + 1);
      return [
        Moves.draw('hg-base', 0, 320, Ease.out),
        for (var i = 0; i < 24; i++)
          Tk('hg-bar$i', [
            const Kf(t: Tf(sy: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(sy: toFixed(jit(i), 2)), off: .55, ease: Ease.inOut),
            const Kf(t: Tf(sy: 1), off: 1),
          ], dur: 440, ease: Ease.linear, delay: 20 + i * 14),
        Moves.draw('hg-line', 480, 360),
        ..._nameIn('hg', 520),
      ];
    },
  ),

  // 4 — Mask Brush -------------------------------------------------------------
  SplashDef(
    id: 'pho-mask-brush',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Mask Brush',
    line: 'A round brush paints three strokes back and forth, and each stroke reveals a band of the logo tile beneath it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Maskwork',
      'tagline': 'Paint where the edit goes',
      'mark': 'brush',
      'bg': '#221a2b',
      'ink': '#f6eef8',
      'accent': '#e58fb0',
      'homeBg': '#faf6fb',
      'homeInk': '#221a2b',
    },
    build: (c) {
      Widget tile(String cls) => Positioned.fill(
            child: Part(cls,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30)),
                  child: Center(child: c.mark(size: 92, color: c.bg)),
                )),
          );
      final art = SizedBox(
        width: 156,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          tile('mb-full'),
          for (var k = 0; k < 3; k++) tile('mb-b$k'),
          Positioned(
            left: -24,
            top: -24,
            width: 48,
            height: 48,
            child: Part('mb-brush',
                child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 2.5)))),
          ),
        ]),
      );
      return _col(c, art, pre: 'mb', size: 48, gap: 30);
    },
    intro: (c) {
      const d = 640, d0 = 60;
      // Stroke k: [start, end] as fractions of D; strokes run L→R, R→L, L→R.
      const st = [(0.0, .28), (.36, .64), (.72, 1.0)];
      final bands = [
        for (var k = 0; k < 3; k++)
          () {
            final (a, b) = st[k];
            final t = k * 52.0, bt = 156.0 - (k + 1) * 52;
            final from = k == 1
                ? ClipInset(Len(t), const Len(0), Len(bt), const Len.pct(1), radius: 26)
                : ClipInset(Len(t), const Len.pct(1), Len(bt), const Len(0), radius: 26);
            return Tk('mb-b$k', [Kf(clip: from), Kf(clip: ClipInset(Len(t), const Len(0), Len(bt), const Len(0), radius: 26))],
                dur: jsRound(d * (b - a)), ease: Ease.inOut, delay: d0 + jsRound(d * a));
          }(),
      ];
      Tf p(double x, double y) => Tf(x: x, y: y);
      return [
        Tk('mb-brush', [
          Kf(t: p(0, 26), o: 0, off: 0, ease: Ease.inOut),
          const Kf(o: 1, off: .06),
          Kf(t: p(156, 26), off: .28, ease: Ease.inOut),
          Kf(t: p(156, 78), off: .36, ease: Ease.inOut),
          Kf(t: p(0, 78), off: .64, ease: Ease.inOut),
          Kf(t: p(0, 130), off: .72, ease: Ease.inOut),
          const Kf(o: 1, off: .9),
          Kf(t: p(156, 130), o: 0, off: 1),
        ], dur: d, ease: Ease.linear, delay: d0),
        ...bands,
        // The painted bands merge into one clean tile.
        Tk('mb-full', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: d0 + d - 20),
        ..._nameIn('mb', 560),
      ];
    },
  ),

  // 5 — Hue Ring ---------------------------------------------------------------
  SplashDef(
    id: 'pho-hue-ring',
    cat: 'photo',
    sub: 'photoedit',
    name: 'Hue Ring',
    line: 'A ring of twelve colour steps turns a third of a turn and stops with the brand colour under the pointer at the top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Huewise',
      'tagline': 'Colour, tuned by eye',
      'mark': 'sun',
      'bg': '#13131a',
      'ink': '#f3f2f7',
      'accent': '#ff6f61',
      'homeBg': '#f7f7fa',
      'homeInk': '#13131a',
    },
    build: (c) {
      // Step 0 is the accent; the others turn its hue in 30° steps
      // (`hsl(from var(--sp-accent) calc(h + N) s l)`).
      final segs = [
        for (var i = 0; i < 12; i++)
          SvgShape.path('M${_huePt(i * 30 - 12.5)}A72 72 0 0 1 ${_huePt(i * 30 + 12.5)}',
              stroke: i == 0 ? c.accent : hueShift(c.accent, i * 30.0), width: 16, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ];
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('hr-turn', child: Part('hr-ring', child: _svg(180, 180, segs)))),
          Positioned.fill(
            child: Part('hr-pin',
                child: _svg(180, 180, [
                  SvgShape.circle(90, 18, 12, stroke: c.ink, width: 3),
                  SvgShape.path('M83 -6H97L90 3Z', fill: c.ink),
                ])),
          ),
          Positioned(left: 62, top: 62, child: Part('hr-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'hr', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('hr-ring', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out),
      Tk('hr-turn', const [Kf(t: Tf(rot: -120)), Kf(t: Tf(rot: 0))], dur: 760, ease: Ease.inOut, delay: 40),
      Tk('hr-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 260),
      Tk('hr-pin', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 620),
      ..._nameIn('hr', 540),
    ],
  ),

  // ===================== VIDEO EDITING ========================================

  // 6 — Playhead ---------------------------------------------------------------
  SplashDef(
    id: 'pho-playhead',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Playhead',
    line: 'A playhead runs along a timeline ruler and four clip blocks rise onto the track just behind it; the clip length shows at the end.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {
      'brand': 'Reelpath',
      'tagline': 'Cut your story together',
      'mark': 'play',
      'sale': '0:15',
      'bg': '#0f1117',
      'ink': '#f2f4f8',
      'accent': '#ffb547',
      'homeBg': '#f6f7fa',
      'homeInk': '#0f1117',
    },
    build: (c) {
      final tick = c.ink.withValues(alpha: .35);
      const blocks = [(0.0, 64.0, 100.0), (68.0, 80.0, 74.0), (152.0, 48.0, 88.0), (204.0, 76.0, 64.0)];
      final art = SizedBox(
        width: 280,
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ph-ruler',
                child: _svg(280, 92, [
                  for (var i = 0; i < 21; i++) SvgShape.path('M${i * 14} ${i % 5 != 0 ? 20 : 14}V26', stroke: tick, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          Positioned(
            right: 14,
            top: -6,
            child: Part('ph-len',
                child: Line(c.a.sale ?? '',
                    SplashFonts.sans(size: 13, weight: FontWeight.w600, color: c.ink, height: 1).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]))),
          ),
          for (var k = 0; k < blocks.length; k++)
            Positioned(
              left: blocks[k].$1,
              top: 38,
              width: blocks[k].$2,
              height: 44,
              child: Part('ph-clip$k', origin: Alignment.bottomCenter, child: _box(blocks[k].$2, 44, _mix(c, blocks[k].$3), BorderRadius.circular(7))),
            ),
          Positioned(
            left: -1,
            top: 6,
            width: 2,
            height: 84,
            child: Part('ph-head',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: -5,
                    top: 0,
                    child: _box(12, 12, c.ink,
                        const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(3), bottomRight: Radius.circular(6), bottomLeft: Radius.circular(6))),
                  ),
                  Positioned(left: 0, top: 10, child: _box(2, 76, c.ink)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ph', font: 'sans', size: 46, gap: 34);
    },
    intro: (c) {
      const d = 660, d0 = 60;
      int when(double x) => d0 + jsRound((math.min(x, 240) / 240) * .8 * d);
      const xs = [0.0, 68.0, 152.0, 204.0];
      return [
        _fadeIn('ph-ruler', 0, 300),
        Tk('ph-head', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: d0),
        // Constant speed along the timeline, easing out to a stop at the end.
        Tk('ph-head', const [
          Kf(t: Tf(), off: 0, ease: Ease.linear),
          Kf(t: Tf(x: 240), off: .8, ease: Ease.out),
          Kf(t: Tf(x: 280), off: 1),
        ], dur: d, ease: Ease.linear, delay: d0),
        for (var k = 0; k < xs.length; k++)
          Tk('ph-clip$k', const [Kf(o: 0, t: Tf(sy: .2)), Kf(o: 1, t: Tf(sy: 1))], dur: 280, ease: Ease.out, delay: when(xs[k] + 10)),
        _fadeUp('ph-len', 640, 260, 4),
        ..._nameIn('ph', 540),
      ];
    },
  ),

  // 7 — Clip Snap --------------------------------------------------------------
  SplashDef(
    id: 'pho-clip-snap',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Clip Snap',
    line: 'Three clip blocks slide in from apart and magnet together into one strip; a small accent tick lights at each join.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Splicely',
      'tagline': 'Clips that fit together',
      'mark': 'play',
      'bg': '#eef0f6',
      'ink': '#191c2a',
      'accent': '#4d5bff',
      'homeBg': '#fafbfd',
      'homeInk': '#191c2a',
    },
    build: (c) {
      final thumb = DecoratedBox(decoration: BoxDecoration(color: _white.withValues(alpha: .3), borderRadius: BorderRadius.circular(3)));
      Widget clip(String cls, double x, double w, double p, int n) => Positioned(
            left: x,
            top: 10,
            width: w,
            height: 52,
            child: Part(cls,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: _mix(c, p), borderRadius: BorderRadius.circular(8)),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var i = 0; i < n; i++) ...[if (i > 0) const SizedBox(width: 4), Expanded(child: thumb)],
                    ]),
                  ),
                )),
          );
      Widget tick(String cls, double x) =>
          Positioned(left: x - 1.5, top: 0, width: 3, height: 72, child: Part(cls, child: _box(3, 72, c.accent, BorderRadius.circular(2))));
      // 70 + 2 + 84 + 2 + 70 = 228 wide; joins at 71 and 157.
      final art = SizedBox(
        width: 228,
        height: 72,
        child: Stack(clipBehavior: Clip.none, children: [
          tick('cn-t1', 71),
          tick('cn-t2', 157),
          clip('cn-a', 0, 70, 46, 2),
          clip('cn-b', 72, 84, 64, 3),
          clip('cn-c', 158, 70, 38, 2),
        ]),
      );
      return _col(c, art, pre: 'cn', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      // Slide most of the way, then the last few px close fast and ease out (the magnet).
      Tk slide(String part, double x, double y, int delay) => Tk(part, [
            Kf(o: 0, t: Tf(x: x, y: y), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: toFixed(x * .16, 1), y: toFixed(y * .16, 1)), off: .72, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 520, ease: Ease.linear, delay: delay);
      Tk tick(String part, int delay) => Tk(part, const [Kf(o: 0, t: Tf(sy: .4)), Kf(o: .8, t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: delay);
      return [
        slide('cn-b', 0, 14, 0),
        slide('cn-a', -44, 0, 100),
        slide('cn-c', 44, 0, 180),
        tick('cn-t1', 560),
        tick('cn-t2', 640),
        ..._nameIn('cn', 540),
      ];
    },
  ),

  // 8 — Keyframes --------------------------------------------------------------
  SplashDef(
    id: 'pho-keyframes',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Keyframes',
    line: 'Three keyframe diamonds drop onto a track on three beats, then an accent line draws from the first to the last.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Framekey',
      'tagline': 'Motion, one key at a time',
      'mark': 'play',
      'bg': '#1a1f1c',
      'ink': '#eef4ef',
      'accent': '#b4e36b',
      'homeBg': '#f6f9f6',
      'homeInk': '#1a1f1c',
    },
    build: (c) {
      final tickC = c.ink.withValues(alpha: .3);
      // `rotate(45deg) scale(.72)` about the centre; the 3 px bg ring
      // (`box-shadow: 0 0 0 3px`) turns and scales with it.
      Widget dia(int k, double x) => Positioned(
            left: x - 11,
            top: 29,
            width: 22,
            height: 22,
            child: Part('kf-d$k',
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationZ(math.pi / 4)..scaleByDouble(.72, .72, 1, 1),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(3),
                      boxShadow: [BoxShadow(color: c.bg, spreadRadius: 3)],
                    ),
                  ),
                )),
          );
      final art = SizedBox(
        width: 280,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('kf-ticks',
                child: _svg(280, 64, [
                  for (var i = 0; i < 14; i++) SvgShape.path('M${10 + i * 20} ${i.isOdd ? 10 : 6}V14', stroke: tickC, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          ),
          Positioned.fill(
            child: Part.builder('kf-track', builder: (_, v) => _svg(280, 64, [SvgShape.path('M0 40H280', stroke: c.ink.withValues(alpha: .28), width: 2)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part.builder('kf-join', builder: (_, v) => _svg(280, 64, [SvgShape.path('M44 40H236', stroke: c.accent, width: 4)], draw: v.draw)),
          ),
          dia(0, 44),
          dia(1, 140),
          dia(2, 236),
        ]),
      );
      return _col(c, art, pre: 'kf', size: 48, gap: 32);
    },
    intro: (c) => [
      Moves.draw('kf-track', 0, 360, Ease.out),
      _fadeIn('kf-ticks', 60, 300),
      for (var k = 0; k < 3; k++) Tk('kf-d$k', const [Kf(o: 0, t: Tf(y: -26)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 80 + k * 150),
      Moves.draw('kf-join', 560, 300),
      ..._nameIn('kf', 540),
    ],
  ),

  // 9 — Clapper ----------------------------------------------------------------
  SplashDef(
    id: 'pho-clapper',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Clapper',
    line: 'A clapper board sits open over the name; its striped arm swings shut, lifts a hair once and rests closed.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Slatecut',
      'tagline': 'Scene one, take one',
      'mark': 'play',
      'bg': '#f5efe3',
      'ink': '#1d1a17',
      'accent': '#d6452f',
      'homeBg': '#fbf8f2',
      'homeInk': '#1d1a17',
    },
    build: (c) {
      // repeating-linear-gradient(-58deg, ink 0 14px, accent 14px 28px).
      Widget stripes() => CssBackground([CssLinearLayer(-58, [c.ink, c.ink, c.accent, c.accent], const [0, 14, 14, 28], period: 28)]);
      Widget bar(Widget child) => ClipRRect(borderRadius: BorderRadius.circular(4), child: SizedBox(width: 196, height: 22, child: child));
      Widget line(double l, double t, double w, double h) => Positioned(left: l, top: t, child: _box(w, h, c.bg.withValues(alpha: .25)));
      final art = Part('cl-all',
          child: SizedBox(
            width: 196,
            height: 146,
            child: Stack(clipBehavior: Clip.none, children: [
              // transform-origin: 4px 22px.
              Positioned(left: 0, top: 0, child: Part('cl-arm', origin: const Alignment(4 / 196 * 2 - 1, 1), child: bar(stripes()))),
              // background-position: 9px 0 — the 196 × 22 image tiled from x = 9.
              Positioned(
                left: 0,
                top: 24,
                child: bar(Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 9 - 196, top: 0, width: 196, height: 22, child: stripes()),
                  Positioned(left: 9, top: 0, width: 196, height: 22, child: stripes()),
                ])),
              ),
              Positioned(left: 0, top: 48, child: _box(196, 98, c.ink, BorderRadius.circular(10))),
              Positioned(
                left: 0,
                top: 48,
                width: 196,
                height: 98,
                child: Stack(clipBehavior: Clip.none, children: [
                  line(16, 32, 164, 2),
                  line(16, 64, 164, 2),
                  line(98, 34, 2, 30),
                  Positioned(left: 16, top: 14, child: _box(40, 8, c.accent, BorderRadius.circular(4))),
                ]),
              ),
            ]),
          ));
      return _col(c, art, pre: 'cl', size: 48, gap: 28);
    },
    intro: (c) => [
      _fadeUp('cl-all', 0, 320, 10),
      // Open → shut (in-out) → a 4° lift → closed, easing out.
      Tk('cl-arm', const [
        Kf(t: Tf(rot: -26), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: .5, ease: Ease.out),
        Kf(t: Tf(rot: -4), off: .72, ease: Ease.out),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 200),
      ..._nameIn('cl', 540),
    ],
  ),

  // 10 — Trim Handles ----------------------------------------------------------
  SplashDef(
    id: 'pho-trim-handles',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Trim Handles',
    line: 'Two trim brackets close in from the ends of a clip strip, the cut-off ends dim, and the kept span shows its length above the name.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {
      'brand': 'Trimfold',
      'tagline': 'Keep only the best part',
      'mark': 'play',
      'sale': '0:15',
      'bg': '#101820',
      'ink': '#f1f5f9',
      'accent': '#3ad1b8',
      'homeBg': '#f5f8fa',
      'homeInk': '#101820',
    },
    build: (c) {
      Widget handle(String cls, double x, BorderRadius r) => Positioned(
            left: x,
            top: -4,
            width: 14,
            height: 72,
            child: Part(cls,
                child: Stack(clipBehavior: Clip.none, children: [
                  _box(14, 72, c.accent, r),
                  Positioned(left: 5, top: 28, child: _box(4, 16, c.bg.withValues(alpha: .7), BorderRadius.circular(2))),
                ])),
          );
      final dim = c.bg.withValues(alpha: .66);
      final art = SizedBox(
        width: 280,
        height: 64,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('tr-strip',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < 8; i++)
                    Positioned(left: i * 35.0 + 1, top: 4, child: _box(33, 56, _mix(c, i.isOdd ? 34 : 48), BorderRadius.circular(4))),
                ])),
          ),
          Positioned(left: 0, top: 0, width: 56, height: 64, child: Part('tr-dl', origin: Alignment.centerLeft, child: ColoredBox(color: dim))),
          Positioned(right: 0, top: 0, width: 56, height: 64, child: Part('tr-dr', origin: Alignment.centerRight, child: ColoredBox(color: dim))),
          Positioned(
            left: 0,
            right: 0,
            top: -4,
            height: 72,
            child: Part('tr-frame',
                child: Column(children: [
                  SizedBox(height: 3, width: double.infinity, child: ColoredBox(color: c.accent)),
                  const Spacer(),
                  SizedBox(height: 3, width: double.infinity, child: ColoredBox(color: c.accent)),
                ])),
          ),
          handle('tr-l', -7, const BorderRadius.only(topLeft: Radius.circular(7), topRight: Radius.circular(2), bottomRight: Radius.circular(2), bottomLeft: Radius.circular(7))),
          handle('tr-r', 273, const BorderRadius.only(topLeft: Radius.circular(2), topRight: Radius.circular(7), bottomRight: Radius.circular(7), bottomLeft: Radius.circular(2))),
          Positioned(
            left: 0,
            right: 0,
            top: -30,
            child: Part('tr-len',
                child: Center(
                  child: Line(c.a.sale ?? '',
                      SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.accent, height: 1).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()])),
                )),
          ),
        ]),
      );
      return _col(c, Padding(padding: const EdgeInsets.only(top: 26), child: art), pre: 'tm', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) {
      Tk close(String part, List<Kf> frames) => Tk(part, frames, dur: 460, ease: Ease.inOut, delay: 260);
      return [
        Tk('tr-strip', const [
          Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))),
          Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
        ], dur: 380, ease: Ease.inOut),
        Tk('tr-l', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 140),
        Tk('tr-r', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 140),
        close('tr-frame', const [Kf(o: 0, t: Tf(sx: 1)), Kf(o: 1, t: Tf(sx: 1), off: .2), Kf(o: 1, t: Tf(sx: .6))]),
        close('tr-l', const [Kf(t: Tf()), Kf(t: Tf(x: 56))]),
        close('tr-r', const [Kf(t: Tf()), Kf(t: Tf(x: -56))]),
        close('tr-dl', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))]),
        close('tr-dr', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))]),
        _fadeUp('tr-len', 640, 280, 4),
        ..._nameIn('tm', 560),
      ];
    },
  ),
];
