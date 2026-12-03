// Learning splashes B (variants/lrn-b.js) — kids (playful, bouncy, never
// flashing) and homework (studious, calm: ease-out only, no overshoot).
// Every object is drawn (flat SVG / CSS in the args colours).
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

// ---- Local helpers (the lrn-b.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// lrn-b.js `fadeUp(c, el, delay, dur = 300, dy = 10)`.
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// lrn-b.js `fadeIn(c, el, delay, dur = 260)`.
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// lrn-b.js `draw(c, el, delay, dur, ease = E.inOut)`.
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// `inset(0px 100% 0px 0px)`: hidden from the right.
const _fromRight = ClipInset(Len(0), Len.pct(1), Len(0), Len(0));

/// lrn-b.js `reveal`: a clip-path reveal, the element also held at opacity 0
/// until the reveal starts.
List<Tk> _reveal(String part, num delay, int dur, {ClipShape? from, Curve ease = Ease.inOut}) => [
      Tk(part, [Kf(clip: from ?? _fromRight), Kf(clip: ClipInset.full)], dur: dur, ease: ease, delay: delay),
      Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: delay),
    ];

/// `WRITE = cubic-bezier(.45,.05,.55,.95)`.
const Curve _write = Cubic(.45, .05, .55, .95);

/// lrn-b.js `nameBlock(c, top, size = 52, gap = 14)`: an absolute `.sp-col`
/// (left 0, right 0) with the name and the tagline.
Widget _nameBlock(SplashCtx c, double top, {double size = 52, double gap = 14}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('lb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        SizedBox(height: gap),
        Part('lb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// lrn-b.js `nameIn(c, delay)`.
List<Tk> _nameIn(num delay) => [_fadeUp('lb-word', delay, 300, 12), _fadeUp('lb-tag', delay + 60, 240, 6)];

/// The splash root: `<div style="position:absolute;inset:0;overflow:hidden">`
/// on the 390 × 844 phone.
Widget _stage(List<Widget> children) => StageBox(children: [
      Positioned.fill(child: ClipRect(child: Stack(clipBehavior: Clip.none, children: children))),
    ]);

/// A tagline on its own row: absolute, full width, centred text.
Widget _tagAt(SplashCtx c, String part, double top) =>
    Positioned(left: 0, right: 0, top: top, child: Part(part, child: Line(c.a.tagline, SplashFonts.tag(c.muted))));

Widget _box(Color color, {double r = 0, BorderRadius? radius, BoxShape shape = BoxShape.rectangle, List<BoxShadow>? shadow}) => DecoratedBox(
      decoration: BoxDecoration(color: color, shape: shape, borderRadius: shape == BoxShape.circle ? null : (radius ?? BorderRadius.circular(r)), boxShadow: shadow),
    );

/// lrn-b.js `tool(inner)`: a writing tool drawn with its tip at the svg
/// origin (`viewBox="-55 -108 110 116"`, overflow visible), leaning 35°
/// (`<g transform="rotate(35)">`, about the tip).
Widget _tool(List<SvgShape> shapes) =>
    SvgPaint(viewBox: const Rect.fromLTWH(-55, -108, 110, 116), width: 110, height: 116, transform: const SvgXf.rotate(35), shapes: shapes);

/// `PENCIL`.
Widget _pencil(SplashCtx c) => _tool([
      const SvgShape.path('M0 0L-8 -18H8Z', fill: Color(0xFFEFD3A2)),
      SvgShape.path('M0 0L-2.8 -6.3H2.8Z', fill: c.ink),
      SvgShape.rect(-8, -84, 16, 66, fill: c.accent),
      const SvgShape.rect(-2.5, -84, 5, 66, fill: _white, opacity: .24),
      const SvgShape.rect(-8, -92, 16, 8, fill: Color(0xFFA9ADB5)),
      const SvgShape.rect(-8, -103, 16, 12, rx: 3.5, fill: Color(0xFFE88A84)),
    ]);

/// `MARKER`.
Widget _marker(SplashCtx c) => _tool([
      SvgShape.path('M-5 0L5 -3L7 -14H-7Z', fill: c.accent),
      const SvgShape.rect(-9, -22, 18, 9, rx: 2, fill: Color(0xFF4A4A52)),
      const SvgShape.rect(-11, -80, 22, 60, rx: 5, fill: Color(0xFF2B2B30)),
      const SvgShape.rect(-6, -74, 4, 46, rx: 2, fill: _white, opacity: .14),
      SvgShape.rect(-11, -95, 22, 17, rx: 6, fill: c.accent),
    ]);

/// A round bead: `radial-gradient(circle at 34% 30%, color-mix(#fff p, col),
/// col 62%)` clipped round. The circle's size is the default farthest-corner:
/// from (34 %, 30 %) to the bottom-right corner, √(.66² + .70²) of the side.
Widget _bead(Color col, double p) {
  final k = math.sqrt(.66 * .66 + .70 * .70);
  return ClipOval(child: RadialGlow(colors: [cmix(_white, p, col), col], stops: const [0, .62], at: const Offset(.34, .30), size: Size(k, k)));
}

/// The balloon body: `border-radius: 50% 50% 47% 47% / 54% 54% 46% 46%` on
/// 58 × 66, its colour and `box-shadow: inset -6px -8px 0 rgba(0,0,0,.06)`.
final BorderRadius _balloonR = cssEllipticalRadii(58, 66, const [29, 29, 27.26, 27.26], const [35.64, 35.64, 30.36, 30.36]);

/// The letters of the name (`[...c.a.brand].slice(0, 6)`).
List<String> _letters(SplashCtx c) => c.a.brand.runes.map(String.fromCharCode).take(6).toList();

/// The equation's terms (`String(c.a.sale || 'x + 2 = 5').trim().split(/\s+/)`).
List<String> _terms(SplashCtx c) {
  final s = c.a.sale ?? '';
  return (s.trim().isEmpty ? 'x + 2 = 5' : s).trim().split(RegExp(r'\s+'));
}

const _eqGap = 14.0, _eqSize = 42.0;

/// lrn-b.js measures each term's `offsetLeft` / `offsetWidth` (whole px) in
/// the centred flex row (gap 14) on a 390 px stage: the same numbers here,
/// from the measured term widths.
List<double> _eqShifts(List<String> toks) {
  final ws = [for (final t in toks) SplashFonts.measure(t, face: SplashFace.grotesk, size: _eqSize, weight: FontWeight.w600)];
  final total = ws.fold<double>(0, (a, b) => a + b) + _eqGap * (toks.length - 1);
  var x = (390 - total) / 2;
  final out = <double>[];
  for (final w in ws) {
    final ol = x.roundToDouble(), ow = w.roundToDouble();
    out.add(toFixed(195 - (ol + ow / 2), 1));
    x += w + _eqGap;
  }
  return out;
}

final List<SplashDef> learningB = [
  // ===================== KIDS ================================================

  // 1 — Jigsaw snap
  SplashDef(
    id: 'lrn-jigsaw-snap',
    cat: 'learning',
    sub: 'kids',
    name: 'Jigsaw snap',
    line: 'Four puzzle pieces slide in from the corners and click together into the logo tile; a star draws on its hub and the name rises below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Snapsy',
      'tagline': 'Puzzles that grow with them',
      'mark': 'star',
      'bg': '#d4ecff',
      'ink': '#13294b',
      'accent': '#ff6b4a',
      'categories': ['Puzzles', 'Shapes', 'Letters', 'Numbers'],
      'sale': 'Ages 3–6',
      'homeBg': '#f6fbff',
      'homeInk': '#13294b',
    },
    build: (c) {
      const pieces = [
        ('M0 0H64V24A9 9 0 1 1 64 40V64H40A9 9 0 1 0 24 64H0Z', Color(0xFFFF6B4A)),
        ('M64 0H128V64H104A9 9 0 1 1 88 64H64V40A9 9 0 1 0 64 24Z', Color(0xFFFFC53D)),
        ('M0 64H24A9 9 0 1 1 40 64H64V88A9 9 0 1 0 64 104V128H0Z', Color(0xFF35C48A)),
        ('M128 64V128H64V104A9 9 0 1 1 64 88V64H88A9 9 0 1 0 104 64Z', Color(0xFF5B8CFF)),
      ];
      // Each piece: a 132 px svg (viewBox 128) whose path is clipped to a
      // rx 26 rounded square (26 × 132 / 128 on screen), stroked in the bg.
      Widget piece(int i) => Positioned.fill(
            child: Part(
              'jg-p$i',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26 * 132 / 128),
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 128, 128),
                  width: 132,
                  height: 132,
                  shapes: [SvgShape.path(pieces[i].$1, fill: pieces[i].$2, stroke: c.bg, width: 2.5)],
                ),
              ),
            ),
          );
      return _stage([
        Positioned(
          left: 129,
          top: 272,
          width: 132,
          height: 132,
          child: Part(
            'jg-tile',
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 4; i++) piece(i),
              Positioned(
                left: 38,
                top: 38,
                width: 56,
                height: 56,
                child: Part(
                  'jg-hub',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: _white, shape: BoxShape.circle, boxShadow: [cssShadow(0, 4, 10, const Color.fromRGBO(19, 41, 75, .18))]),
                    child: Center(child: Part.builder('jg-star', builder: (_, v) => c.mark(size: 34, color: c.ink, kind: 'star', draw: v.draw))),
                  ),
                ),
              ),
            ]),
          ),
        ),
        _nameBlock(c, 434),
      ]);
    },
    intro: (c) {
      const off = [(-80.0, -66.0, -14.0), (80.0, -66.0, 12.0), (-80.0, 66.0, 10.0), (80.0, 66.0, -12.0)];
      return [
        for (var i = 0; i < 4; i++) ...[
          Tk('jg-p$i', [Kf(t: Tf(x: off[i].$1, y: off[i].$2, rot: off[i].$3)), const Kf(t: Tf())], spring: Spring.soft, delay: i * 70),
          Tk('jg-p$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 70),
        ],
        // The click: the tile gives a little as the last piece seats.
        Tk(
            'jg-tile',
            const [
              Kf(t: Tf(), off: 0, ease: Ease.out),
              Kf(t: Tf(s: .95), off: .35, ease: Ease.out),
              Kf(t: Tf(), off: 1),
            ],
            dur: 320,
            ease: Ease.linear,
            delay: 500),
        Tk('jg-hub', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.pop, delay: 600),
        _draw('jg-star', 660, 300, Ease.out),
        ..._nameIn(640),
      ];
    },
  ),

  // 2 — Balloon letters
  SplashDef(
    id: 'lrn-balloon-letters',
    cat: 'learning',
    sub: 'kids',
    name: 'Balloon letters',
    line: 'Each letter of the name floats up on its own balloon, sways, and bobs to a stop in a line.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Pipit',
      'tagline': 'Little minds, big wonder',
      'mark': 'star',
      'bg': '#fff3da',
      'ink': '#2a1d3a',
      'accent': '#ff7a8a',
      'categories': ['Stories', 'Sounds', 'Shapes', 'Colours'],
      'sale': 'Ages 2–5',
      'homeBg': '#fffaf0',
      'homeInk': '#2a1d3a',
    },
    build: (c) {
      final ls = _letters(c);
      const b = 58.0, g = 8.0;
      final n = ls.length, w = n * b + (n - 1) * g;
      const cols = [Color(0xFFFFB3BA), Color(0xFFFFD27A), Color(0xFFA6E3C4), Color(0xFFA9C8FF), Color(0xFFD7B9FF), Color(0xFFFFC9A8)];
      Widget balloon(int i) {
        final col = cols[i % cols.length];
        return Positioned(
          left: i * (b + g),
          top: 0,
          width: b,
          height: 112,
          child: Part(
            'bl-b$i',
            child: Part(
              'bl-r$i',
              origin: const Alignment(0, .24), // transform-origin: 50% 62%
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(
                  width: b,
                  height: 66,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: col, borderRadius: _balloonR),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: InsetShadow(color: const Color.fromRGBO(0, 0, 0, .06), x: -6, y: -8, radii: _balloonR)),
                      Positioned(
                        left: 12,
                        top: 10,
                        width: 10,
                        height: 16,
                        child: Transform.rotate(angle: 24 * math.pi / 180, child: Opacity(opacity: .55, child: _box(_white, shape: BoxShape.circle))),
                      ),
                      Positioned.fill(
                        child: Center(child: Text(ls[i], style: SplashFonts.display(size: 32, weight: FontWeight.w700, color: c.ink, height: 1))),
                      ),
                    ]),
                  ),
                ),
                SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 58, 46),
                  width: b,
                  height: 46,
                  shapes: [
                    SvgShape.path('M24.5 0h9l-4.5 6z', fill: col),
                    SvgShape.path('M29 6c-6 8 6 14 0 22s5 12 0 18', stroke: c.ink.withValues(alpha: .35), width: 1.5),
                  ],
                ),
              ]),
            ),
          ),
        );
      }

      return _stage([
        Positioned(
          left: 195 - w / 2,
          top: 350,
          width: w,
          height: 112,
          child: Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < n; i++) balloon(i)]),
        ),
        _tagAt(c, 'bl-tag', 476),
      ]);
    },
    intro: (c) {
      final n = _letters(c).length;
      return [
        for (var i = 0; i < n; i++) ...[
          Tk(
              'bl-b$i',
              const [
                Kf(t: Tf(y: 540), off: 0, ease: Cubic(.3, .7, .4, 1)),
                Kf(t: Tf(y: -14), off: .7, ease: Ease.inOut),
                Kf(t: Tf(y: 5), off: .86, ease: Ease.inOut),
                Kf(t: Tf(), off: 1),
              ],
              dur: 700,
              ease: Ease.linear,
              delay: i * 60),
          Tk('bl-b$i', const [Kf(o: 0), Kf(o: 1)], dur: 100, ease: Ease.linear, delay: i * 60),
          Tk(
              'bl-r$i',
              [
                Kf(t: Tf(rot: i.isOdd ? 9 : -9), off: 0, ease: Ease.inOut),
                Kf(t: Tf(rot: i.isOdd ? -5 : 5), off: .55, ease: Ease.inOut),
                Kf(t: Tf(rot: i.isOdd ? 2 : -2), off: .8, ease: Ease.inOut),
                const Kf(t: Tf(), off: 1),
              ],
              dur: 700,
              ease: Ease.linear,
              delay: i * 60),
        ],
        _fadeUp('bl-tag', 720, 240, 6),
      ];
    },
  ),

  // 3 — Counting beads
  SplashDef(
    id: 'lrn-counting-beads',
    cat: 'learning',
    sub: 'kids',
    name: 'Counting beads',
    line: 'Beads slide along an abacus wire, one, two, three; the frame clears and the third bead rolls to the centre and becomes the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Numbo',
      'tagline': 'Counting made playful',
      'mark': 'star',
      'bg': '#e4f4ec',
      'ink': '#123b2c',
      'accent': '#ff7442',
      'categories': ['Numbers', 'Counting', 'Shapes', 'Puzzles'],
      'sale': 'Ages 3–6',
      'homeBg': '#f7fcf9',
      'homeInk': '#123b2c',
    },
    build: (c) {
      const y = 352.0;
      Widget post(double x) => Positioned(left: x, top: y - 56, width: 10, height: 112, child: _box(cmix(c.ink, .22, c.bg), r: 5));
      Widget bead(String part, double x, Color col) => Positioned(left: x - 32, top: y - 32, width: 64, height: 64, child: Part(part, child: _bead(col, .4)));
      Widget num(String part, double x, int n) => Positioned(
            left: x - 20,
            top: y + 42,
            width: 40,
            child: Part(part, child: Text('$n', textAlign: TextAlign.center, style: SplashFonts.grotesk(size: 18, weight: FontWeight.w600, color: c.muted, height: 1))),
          );
      return _stage([
        Positioned.fill(
          child: Part(
            'cb-count',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('cb-frame', child: Stack(clipBehavior: Clip.none, children: [post(44), post(336)]))),
              Positioned.fill(
                child: Part.builder(
                  'cb-wire',
                  builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 390, 844),
                    width: 390,
                    height: 844,
                    draw: v.draw,
                    shapes: [SvgShape.path('M54 ${y.toInt()}H336', stroke: cmix(c.ink, .4, c.bg), width: 4)],
                  ),
                ),
              ),
              bead('cb-b0', 125, const Color(0xFFFFC53D)),
              bead('cb-b1', 195, const Color(0xFF33B7A5)),
              num('cb-n0', 125, 1),
              num('cb-n1', 195, 2),
              num('cb-n2', 265, 3),
            ]),
          ),
        ),
        Positioned(
          left: 155,
          top: y - 40,
          width: 80,
          height: 80,
          child: Part(
            'cb-l',
            child: Part(
              'cb-ls',
              child: Stack(fit: StackFit.expand, children: [
                _bead(c.accent, .36),
                Center(child: Part('cb-mk', child: c.mark(size: 42, color: _white, kind: 'star'))),
              ]),
            ),
          ),
        ),
        _nameBlock(c, 424),
      ]);
    },
    intro: (c) => [
      _fadeIn('cb-frame', 0, 240),
      _draw('cb-wire', 0, 320, Ease.out),
      // One, two: each bead slides in from the right post and taps into place.
      Tk('cb-b0', const [Kf(t: Tf(x: 175)), Kf(t: Tf())], dur: 320, ease: Ease.pop, delay: 40),
      Tk('cb-b0', const [Kf(o: 0), Kf(o: 1)], dur: 100, ease: Ease.linear, delay: 40),
      Tk('cb-b1', const [Kf(t: Tf(x: 105)), Kf(t: Tf())], dur: 320, ease: Ease.pop, delay: 160),
      Tk('cb-b1', const [Kf(o: 0), Kf(o: 1)], dur: 100, ease: Ease.linear, delay: 160),
      // Three: it taps in beside them, then rolls to the centre and grows into the logo.
      Tk(
          'cb-l',
          const [
            Kf(t: Tf(x: 105), off: 0, ease: Ease.pop),
            Kf(t: Tf(x: 70), off: .5),
            Kf(t: Tf(x: 70), off: .56, ease: Ease.inOut),
            Kf(t: Tf(), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 280),
      Tk('cb-l', const [Kf(o: 0), Kf(o: 1)], dur: 100, ease: Ease.linear, delay: 280),
      Tk(
          'cb-ls',
          const [
            Kf(t: Tf(s: .8), off: 0),
            Kf(t: Tf(s: .8), off: .56, ease: Ease.out),
            Kf(t: Tf(), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 280),
      _fadeUp('cb-n0', 280, 200, 6),
      _fadeUp('cb-n1', 400, 200, 6),
      _fadeUp('cb-n2', 520, 200, 6),
      Tk('cb-count', const [Kf(o: 1), Kf(o: 0)], dur: 220, ease: Ease.out, delay: 600),
      _fadeIn('cb-mk', 660, 240),
      ..._nameIn(680),
    ],
  ),

  // ===================== HOMEWORK ============================================

  // 4 — Pencil writes
  SplashDef(
    id: 'lrn-pencil-writes',
    cat: 'learning',
    sub: 'homework',
    name: 'Pencil writes',
    line: 'A pencil traces the wordmark left to right as an outline drawing, lifts away, and the name settles in solid ink.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Penwise',
      'tagline': 'Homework, one step at a time',
      'mark': 'book',
      'bg': '#f6f1e6',
      'ink': '#1c2536',
      'accent': '#e3a92b',
      'categories': ['Maths', 'English', 'Science', 'History'],
      'sale': 'Step by step',
      'homeBg': '#fbf9f4',
      'homeInk': '#1c2536',
    },
    build: (c) {
      final outline = SplashFonts.display(size: 60, weight: FontWeight.w600, height: 1, ls: -.02).copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = c.ink);
      return _stage([
        Positioned(
          left: 0,
          right: 0,
          top: 372,
          child: Align(
            alignment: Alignment.topCenter,
            child: Stack(clipBehavior: Clip.none, children: [
              Part('pw-o', child: Part('pw-ow', child: Line(c.a.brand, outline))),
              Positioned(left: 0, top: 0, child: Part('pw-s', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 60)))),
              Positioned(left: -55, top: 36 - 108, child: Part('pw-px', child: Part('pw-py', child: Part('pw-pl', child: _pencil(c))))),
            ]),
          ),
        ),
        _tagAt(c, 'pw-tag', 450),
      ]);
    },
    intro: (c) {
      // `.pw-box` offsetWidth: the 60 px word's width, whole px.
      final w = SplashFonts.measure(c.a.brand, size: 60, ls: -.02).roundToDouble();
      const d = 80, t = 600;
      return [
        Tk('pw-px', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 20),
        Tk('pw-px', [const Kf(t: Tf()), Kf(t: Tf(x: w))], dur: t, ease: _write, delay: d),
        Tk(
            'pw-py',
            const [
              Kf(t: Tf(y: 6), off: 0, ease: Ease.inOut),
              Kf(t: Tf(y: -12), off: .18, ease: Ease.inOut),
              Kf(t: Tf(y: 9), off: .36, ease: Ease.inOut),
              Kf(t: Tf(y: -10), off: .54, ease: Ease.inOut),
              Kf(t: Tf(y: 8), off: .72, ease: Ease.inOut),
              Kf(t: Tf(y: -6), off: .88, ease: Ease.inOut),
              Kf(t: Tf(), off: 1),
            ],
            dur: t,
            ease: Ease.linear,
            delay: d),
        ..._reveal('pw-o', d, t, ease: _write),
        Tk('pw-pl', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: 18, y: -24))], dur: 220, ease: Ease.out, delay: 690),
        Tk('pw-s', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 660),
        Tk('pw-ow', const [Kf(o: 1), Kf(o: 0)], dur: 260, ease: Ease.out, delay: 700),
        _fadeUp('pw-tag', 740, 240, 6),
      ];
    },
  ),

  // 5 — Equation solve
  SplashDef(
    id: 'lrn-equation-solve',
    cat: 'learning',
    sub: 'homework',
    name: 'Equation solve',
    line: 'An equation writes itself term by term, then folds into its centre as a check circle draws around it; the check is the logo.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Mathwell',
      'tagline': 'Every step, explained',
      'mark': 'check',
      'bg': '#14213d',
      'ink': '#f4f1ea',
      'accent': '#7bdcb5',
      'sale': 'x + 2 = 5',
      'categories': ['Algebra', 'Geometry', 'Calculus', 'Statistics'],
      'homeBg': '#f6f7fb',
      'homeInk': '#14213d',
    },
    build: (c) {
      final toks = _terms(c);
      final letter = RegExp(r'^[a-z]$', caseSensitive: false);
      return _stage([
        Positioned(
          left: 0,
          right: 0,
          top: 334,
          height: 52,
          child: Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < toks.length; i++) ...[
                if (i > 0) const SizedBox(width: _eqGap),
                Part(
                  'eq-o$i',
                  child: Part(
                    'eq-t$i',
                    child: Text(toks[i],
                        style: SplashFonts.grotesk(size: _eqSize, weight: FontWeight.w600, color: letter.hasMatch(toks[i]) ? c.accent : c.ink, height: 1)),
                  ),
                ),
              ],
            ]),
          ),
        ),
        Positioned(
          left: 153,
          top: 318,
          width: 84,
          height: 84,
          child: Builder(builder: (ctx) {
            final ring = Part.valuesOf(ctx, 'eq-ring'), tick = Part.valuesOf(ctx, 'eq-tick');
            return c.mark(size: 84, color: c.accent, kind: 'check', drawEach: [ring.draw, tick.draw]);
          }),
        ),
        _nameBlock(c, 430),
      ]);
    },
    intro: (c) {
      final toks = _terms(c);
      final dx = _eqShifts(toks);
      return [
        for (var i = 0; i < toks.length; i++) ...[
          _fadeUp('eq-t$i', i * 60, 260, 10),
          Tk('eq-o$i', [const Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: dx[i], s: .6))], dur: 260, ease: Ease.inOut, delay: 500),
        ],
        _draw('eq-ring', 540, 360, Ease.out),
        _draw('eq-tick', 720, 240, Ease.out),
        ..._nameIn(680),
      ];
    },
  ),

  // 6 — Scan line
  SplashDef(
    id: 'lrn-scan-line',
    cat: 'learning',
    sub: 'homework',
    name: 'Scan line',
    line: 'A page outline draws with lines of a question; a scan bar sweeps down it and leaves the logo where the text was.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Brightpage',
      'tagline': 'Scan a question, see the steps',
      'mark': 'book',
      'bg': '#0f1c2e',
      'ink': '#eef3fb',
      'accent': '#4fd1c5',
      'categories': ['Maths', 'Physics', 'Chemistry', 'Biology'],
      'sale': 'Step by step',
      'homeBg': '#f5f8fc',
      'homeInk': '#0f1c2e',
    },
    build: (c) {
      const ws = [1.0, .82, .94, .58, .88, .72, .46];
      // `.sc-lines`: padding 30 24, a grid of 8 px rows 16 apart, each
      // a fraction of the 122 px content width.
      return _stage([
        Positioned(
          left: 110,
          top: 236,
          width: 170,
          height: 220,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part.builder(
                'sc-out',
                builder: (_, v) => SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 170, 220),
                  width: 170,
                  height: 220,
                  draw: v.draw,
                  shapes: [SvgShape.rect(1, 1, 168, 218, rx: 14, stroke: cmix(c.ink, .45, c.bg), width: 2)],
                ),
              ),
            ),
            Positioned.fill(
              child: Part(
                'sc-lines',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < ws.length; i++)
                    Positioned(left: 24, top: 30 + i * 24.0, width: ws[i] * 122, height: 8, child: Part('sc-ln$i', child: _box(cmix(c.ink, .22, transparent), r: 4))),
                ]),
              ),
            ),
            Positioned.fill(child: Part('sc-logo', child: Center(child: c.mark(size: 88, color: c.accent, kind: 'book')))),
            Positioned(
              left: -14,
              right: -14,
              top: -34,
              height: 36,
              child: Part(
                'sc-bar',
                child: Part(
                  'sc-bari',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SizedBox(
                      height: 33,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [c.accent.withValues(alpha: 0), cmix(c.accent, .26, transparent)],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 3, child: _box(c.accent, r: 2)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        _nameBlock(c, 490),
      ]);
    },
    intro: (c) {
      const s0 = 420, t = 380;
      return [
        _draw('sc-out', 0, 420, Ease.inOut),
        for (var i = 0; i < 7; i++) _fadeIn('sc-ln$i', 100 + i * 30, 200),
        Tk('sc-lines', [Kf(clip: ClipInset.full), Kf(clip: ClipInset.pct(1, 0, 0, 0))], dur: t, ease: Ease.inOut, delay: s0),
        ..._reveal('sc-logo', s0, t, from: ClipInset.pct(0, 0, 1, 0)),
        Tk('sc-bar', const [Kf(t: Tf()), Kf(t: Tf(y: 220))], dur: t, ease: Ease.inOut, delay: s0),
        Tk(
            'sc-bari',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .12),
              Kf(o: 1, off: .82, ease: Ease.out),
              Kf(o: 0, off: 1),
            ],
            dur: 500,
            ease: Ease.linear,
            delay: s0 - 40),
        ..._nameIn(680),
      ];
    },
  ),

  // 7 — Chalkboard wipe
  SplashDef(
    id: 'lrn-chalkboard-wipe',
    cat: 'learning',
    sub: 'homework',
    name: 'Chalkboard wipe',
    line: 'A formula is chalked onto the board; a felt eraser wipes across it and the logo is underneath, then the name settles below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Chalkwell',
      'tagline': 'Revise smarter, stress less',
      'mark': 'spark',
      'bg': '#1f3a2e',
      'ink': '#f3f0e6',
      'accent': '#f2c14e',
      'sale': 'a² + b² = c²',
      'categories': ['Maths', 'Physics', 'History', 'English'],
      'homeBg': '#f7f8f4',
      'homeInk': '#1f3a2e',
    },
    build: (c) {
      final s = c.a.sale ?? '';
      final formula = s.isEmpty ? 'a² + b² = c²' : s;
      final chalk = SplashFonts.display(size: 40, weight: FontWeight.w400, color: c.ink, height: 1)
          .copyWith(shadows: cssTextShadows([(0, 0, 1.5, cmix(c.ink, .55, transparent))]));
      return _stage([
        Positioned(
          left: 55,
          top: 300,
          width: 280,
          height: 80,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('ck-logo', child: Center(child: c.mark(size: 72, color: c.accent, kind: 'spark')))),
            Positioned.fill(
              child: Part(
                'ck-wipe',
                child: Part('ck-chalk', child: Center(child: Opacity(opacity: .86, child: Line(formula, chalk)))),
              ),
            ),
          ]),
        ),
        Positioned(
          left: 55 - 46,
          top: 318,
          width: 92,
          height: 44,
          child: Part(
            'ck-er',
            child: Part(
              'ck-eri',
              child: Transform.rotate(
                angle: -5 * math.pi / 180,
                child: Container(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), boxShadow: [cssShadow(0, 6, 14, const Color.fromRGBO(0, 0, 0, .28))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      SizedBox(height: 30, child: ColoredBox(color: c.accent)),
                      SizedBox(height: 14, child: ColoredBox(color: cmix(c.ink, .72, c.bg))),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        _nameBlock(c, 412),
      ]);
    },
    intro: (c) {
      const w0 = 470, t = 330;
      return [
        ..._reveal('ck-chalk', 40, 400, ease: _write),
        Tk(
            'ck-er',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .17),
              Kf(o: 1, off: .8, ease: Ease.out),
              Kf(o: 0, off: 1),
            ],
            dur: 520,
            ease: Ease.linear,
            delay: 380),
        Tk('ck-eri', const [Kf(t: Tf()), Kf(t: Tf(x: 280))], dur: t, ease: Ease.inOut, delay: w0),
        Tk('ck-wipe', [Kf(clip: ClipInset.full), Kf(clip: ClipInset.pct(0, 0, 0, 1))], dur: t, ease: Ease.inOut, delay: w0),
        ..._reveal('ck-logo', w0, t),
        ..._nameIn(700),
      ];
    },
  ),

  // 8 — Ruler measure
  SplashDef(
    id: 'lrn-ruler-measure',
    cat: 'learning',
    sub: 'homework',
    name: 'Ruler measure',
    line: 'A ruler extends, its tick marks stagger in, and two markers slide out to measure the name as it appears beneath them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Inchwise',
      'tagline': 'Homework help, step by step',
      'mark': 'monogram',
      'bg': '#fdf6e7',
      'ink': '#1d2b3a',
      'accent': '#2f6f9f',
      'categories': ['Maths', 'Geometry', 'Physics', 'Art'],
      'sale': 'Measure up',
      'homeBg': '#fffcf5',
      'homeInk': '#1d2b3a',
    },
    build: (c) {
      final tickC = cmix(c.ink, .72, c.bg);
      Widget marker(int k) => Positioned(
            left: 189,
            top: 374,
            width: 12,
            height: 26,
            child: Part(
              'ru-m$k',
              child: Part(
                'ru-mi$k',
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 12, 26),
                  width: 12,
                  height: 26,
                  shapes: [
                    SvgShape.path('M6 0L12 10H0Z', fill: c.accent),
                    SvgShape.path('M6 12V26', stroke: c.accent, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: const [3, 3]),
                  ],
                ),
              ),
            ),
          );
      return _stage([
        Positioned(
          left: 45,
          top: 322,
          width: 300,
          height: 48,
          child: Part(
            'ru-r',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _box(cmix(c.accent, .13, c.bg), r: 8)),
              // box-shadow: inset 0 0 0 1.5px — a 1.5 px ring inside the box.
              Positioned.fill(child: InsetShadow(color: cmix(c.accent, .55, c.bg), spread: 1.5, radius: 8)),
              for (var k = 0; k < 29; k++)
                Positioned(
                  left: (k + 1) * 10 - .75,
                  top: 0,
                  width: 1.5,
                  height: (k + 1) % 10 == 0 ? 22 : ((k + 1) % 5 == 0 ? 15 : 8),
                  child: Part(
                    'ru-t$k',
                    child: _box(tickC, radius: const BorderRadius.vertical(bottom: Radius.circular(1))),
                  ),
                ),
              for (final (j, n) in const [(29, 10), (30, 20)])
                Positioned(
                  left: n * 10 - 15,
                  top: 26,
                  width: 30,
                  child: Part('ru-t$j', child: Text('$n', textAlign: TextAlign.center, style: SplashFonts.grotesk(size: 12, weight: FontWeight.w600, color: c.muted, height: 1))),
                ),
            ]),
          ),
        ),
        marker(0),
        marker(1),
        Positioned(
          left: 0,
          right: 0,
          top: 396,
          child: Align(
            alignment: Alignment.topCenter,
            child: Part(
              'ru-c',
              child: Padding(padding: const EdgeInsets.fromLTRB(6, 8, 6, 18), child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
            ),
          ),
        ),
        _tagAt(c, 'ru-tag', 472),
      ]);
    },
    intro: (c) {
      // `.ru-n` offsetWidth: the 54 px word's width, whole px.
      final w = SplashFonts.measure(c.a.brand, size: 54, ls: -.02).roundToDouble();
      return [
        ..._reveal('ru-r', 0, 440, ease: Ease.out),
        for (var i = 0; i < 31; i++) Tk('ru-t$i', const [Kf(o: 0, t: Tf(y: -5)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: 80 + math.min(i, 28) * 14),
        for (final (k, s) in const [(0, -1), (1, 1)]) ...[
          Tk('ru-m$k', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 580),
          Tk('ru-mi$k', [const Kf(t: Tf()), Kf(t: Tf(x: s * w / 2))], dur: 340, ease: Ease.inOut, delay: 600),
        ],
        ..._reveal('ru-c', 600, 340, from: ClipInset.pct(0, .5, 0, .5)),
        _fadeUp('ru-tag', 740, 240, 6),
      ];
    },
  ),

  // 9 — Notebook lines
  SplashDef(
    id: 'lrn-notebook-lines',
    cat: 'learning',
    sub: 'homework',
    name: 'Notebook lines',
    line: 'Ruled lines draw across the page, the red margin line drops, and the name is written in on a line with the tagline beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Quillby',
      'tagline': 'Homework, neatly done',
      'mark': 'book',
      'bg': '#fbfaf5',
      'ink': '#1f2a44',
      'accent': '#de4b4b',
      'categories': ['Notes', 'Maths', 'Essays', 'Revision'],
      'sale': 'Due Friday',
      'homeBg': '#fdfcf8',
      'homeInk': '#1f2a44',
    },
    build: (c) {
      const ys = [290, 338, 386, 434, 482, 530, 578];
      final rule = cmix(const Color(0xFF4F86D0), .42, c.bg);
      final shapes = [
        for (final y in ys) SvgShape.path('M24 ${y}H366', stroke: rule, width: 1.5),
        SvgShape.path('M72 262V606', stroke: c.accent, width: 2),
      ];
      return _stage([
        Positioned.fill(
          child: Builder(
            builder: (ctx) => SvgPaint(
              viewBox: const Rect.fromLTWH(0, 0, 390, 844),
              width: 390,
              height: 844,
              shapes: shapes,
              drawEach: [for (var i = 0; i < ys.length; i++) Part.valuesOf(ctx, 'nb-l$i').draw, Part.valuesOf(ctx, 'nb-m').draw],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 381,
          child: Align(
            alignment: Alignment.topCenter,
            child: Part('nb-n', child: Padding(padding: const EdgeInsets.fromLTRB(6, 8, 6, 18), child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52)))),
          ),
        ),
        _tagAt(c, 'nb-tag', 450),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) _draw('nb-l$i', i * 30, 380, Ease.out),
      _draw('nb-m', 260, 400, Ease.inOut),
      ..._reveal('nb-n', 440, 440, ease: _write),
      _fadeUp('nb-tag', 760, 220, 4),
    ],
  ),

  // 10 — Highlighter
  SplashDef(
    id: 'lrn-highlighter',
    cat: 'learning',
    sub: 'homework',
    name: 'Highlighter',
    line: 'The name settles, then a chisel marker sweeps a highlight under it left to right and lifts away.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Markwell',
      'tagline': 'Find the key points, fast',
      'mark': 'monogram',
      'bg': '#f6f5f0',
      'ink': '#16161a',
      'accent': '#ffe14d',
      'categories': ['Notes', 'Summaries', 'Flashcards', 'Quizzes'],
      'sale': 'Key points',
      'homeBg': '#fdfcf8',
      'homeInk': '#16161a',
    },
    build: (c) => _stage([
      Positioned(
        left: 0,
        right: 0,
        top: 384,
        child: Align(
          alignment: Alignment.topCenter,
          child: Stack(clipBehavior: Clip.none, children: [
            // left/right −12, top 23, bottom −1; radius 7 3 8 4; rotate(−1.2deg)
            // (the clip-path reveal turns with it).
            Positioned(
              left: -12,
              right: -12,
              top: 23,
              bottom: -1,
              child: Transform.rotate(
                angle: -1.2 * math.pi / 180,
                child: Part(
                  'hl-band',
                  child: _box(c.accent,
                      radius: const BorderRadius.only(
                          topLeft: Radius.circular(7), topRight: Radius.circular(3), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(4))),
                ),
              ),
            ),
            Part('hl-n', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56))),
            Positioned(left: -12 - 55, top: 40 - 108, child: Part('hl-mx', child: Part('hl-ml', child: Part('hl-svg', child: _marker(c))))),
          ]),
        ),
      ),
      _tagAt(c, 'hl-tag', 458),
    ]),
    intro: (c) {
      // `.hl-box` offsetWidth (the 56 px word, whole px) + 24.
      final w = SplashFonts.measure(c.a.brand, size: 56, ls: -.02).roundToDouble() + 24;
      const d = 280, t = 480;
      return [
        Moves.blurIn('hl-n', 0, 340, 8, 5),
        Tk('hl-mx', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 170),
        Tk('hl-ml', [const Kf(t: Tf()), Kf(t: Tf(x: w))], dur: t, ease: _write, delay: d),
        ..._reveal('hl-band', d, t, ease: _write),
        Tk('hl-svg', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: 16, y: -22))], dur: 200, ease: Ease.out, delay: 760),
        _fadeUp('hl-tag', 720, 240, 6),
      ];
    },
  ),
];
