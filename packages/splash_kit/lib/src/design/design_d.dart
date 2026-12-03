// Design and art splashes D (variants/dsn-d.js) — fonts & type, interior
// design. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Type splashes play with the letters themselves; interior splashes draw a
// room in flat plan or isometric shapes. Every colour comes from the args
// (accent, bg, ink and mixes of them).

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

// ---- Local helpers (the dsn-d.js helpers) ---------------------------------------

/// dsn-d.js `fadeUp` (default 280 ms, dy 6).
Tk _fadeUp(String part, num delay, [int dur = 280, double dy = 6]) => Moves.fadeUp(part, delay, dur, dy);

/// dsn-d.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// dsn-d.js `blurIn` (default 340 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `mix(a, p, b = var(--sp-bg))`.
Color _mix(SplashCtx c, Color a, double p, [Color? b]) => cmix(a, p / 100, b ?? c.bg);

const _white = Color(0xFFFFFFFF);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) {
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

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 320), _fadeUp('$pre-tag', d + 80, 260)];

/// `spans()`: the brand split as JS `[...str]` does (code points); a space
/// is kept as a fixed gap (`&nbsp;`).
List<String> _letters(SplashCtx c) => [for (final r in c.a.brand.runes) r == 0x20 ? ' ' : String.fromCharCode(r)];

/// `step(n, want, most)`: an even stagger that keeps a long name inside the intro.
double _step(int n, double want, double most) => n > 1 ? math.min(want, most / (n - 1)) : 0;

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _disc(double size, Color color) => SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// A line of rich text that never wraps, its glyphs placed as CSS places
/// them (the same −ls / 2 shift [Line] makes).
Widget _rich(TextSpan span, TextStyle style) {
  final t = Text.rich(span, style: style, maxLines: 1, softWrap: false, overflow: TextOverflow.visible, textAlign: TextAlign.center);
  final ls = style.letterSpacing ?? 0;
  return ls == 0 ? t : Transform.translate(offset: Offset(-ls / 2, 0), child: t);
}

final List<SplashDef> designD = [
  // ===================== FONTS & TYPE =========================================

  // 1 — Baseline Drop ----------------------------------------------------------
  SplashDef(
    id: 'dsn-baseline-drop',
    cat: 'design',
    sub: 'typeface',
    name: 'Baseline Drop',
    line: 'A baseline draws across, then the letters of the name fall onto it one after another and settle.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fontfall', 'tagline': 'Type that lands just right', 'mark': 'monogram', 'sale': 'Aa', 'bg': '#f6f2ea', 'ink': '#1f1b16', 'accent': '#c8452f', 'homeBg': '#fbf8f3', 'homeInk': '#1f1b16'},
    build: (c) {
      final l = _letters(c);
      final st = SplashFonts.word(c.ink, size: 58);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": the row and its baseline (18 px past each side,
          // which fitName counts in its extent) zoomed down as one piece.
          NameZoom(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Stack(clipBehavior: Clip.none, children: [
                // top: .87em of 58 px.
                Positioned(
                    left: -18,
                    right: -18,
                    top: .87 * 58,
                    height: 3,
                    child: Part('bd-base', origin: Alignment.centerLeft, child: _box(double.infinity, 3, c.accent, BorderRadius.circular(2)))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < l.length; i++) Part('bd-l$i', child: Line(l[i], st))]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          Part('bd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length;
      final st = _step(n, 40, 300);
      final last = 150 + (n - 1) * st;
      return [
        Tk('bd-base', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 380, ease: Ease.inOut),
        for (var i = 0; i < n; i++) ...[
          Tk('bd-l$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 150 + i * st),
          Tk('bd-l$i', const [Kf(t: Tf(y: -54)), Kf(t: Tf())], spring: Spring.soft, delay: 150 + i * st),
        ],
        _fadeUp('bd-tag', last + 220, 260),
      ];
    },
  ),

  // 2 — Specimen Flip ----------------------------------------------------------
  SplashDef(
    id: 'dsn-specimen-flip',
    cat: 'design',
    sub: 'typeface',
    name: 'Specimen Flip',
    line: 'A big “Aa” shows in a serif, then a sans, then a grotesk, each leaving a small swatch in a row above; the last one turns into the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Specimo', 'tagline': 'Every typeface, side by side', 'mark': 'monogram', 'sale': 'Aa', 'bg': '#16161d', 'ink': '#f4f1ea', 'accent': '#f2c14e', 'homeBg': '#f7f5f0', 'homeInk': '#16161d'},
    build: (c) {
      final s = c.a.sale;
      final aa = s == null || s.isEmpty ? 'Aa' : s;
      final first = aa.isEmpty ? '' : aa.substring(0, 1), rest = aa.length > 1 ? aa.substring(1) : '';
      // A 240 × 140 box centred on the word's centre, the "Aa" centred in it.
      Widget spec(String part, TextStyle style) => Positioned.fill(
            child: OverflowBox(
              minWidth: 240,
              maxWidth: 240,
              minHeight: 140,
              maxHeight: 140,
              child: Part(part, child: Center(child: _rich(TextSpan(text: first, children: [TextSpan(text: rest, style: TextStyle(color: c.accent))]), style))),
            ),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // The swatch row: each face's "Aa" at 22 px, the last in the accent.
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (final (i, st) in [
              SplashFonts.display(size: 22, weight: FontWeight.w600, color: c.muted, height: 1, ls: -.02),
              SplashFonts.sans(size: 22, weight: FontWeight.w700, color: c.muted, height: 1, ls: -.02),
              SplashFonts.grotesk(size: 22, weight: FontWeight.w700, color: c.accent, height: 1, ls: -.02),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 18),
              Part('sf-c$i', child: Line(aa.length > 2 ? aa.substring(0, 2) : aa, st)),
            ],
          ]),
          const SizedBox(height: 34),
          Stack(clipBehavior: Clip.none, children: [
            spec('sf-serif', SplashFonts.display(size: 112, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.03)),
            spec('sf-sans', SplashFonts.sans(size: 112, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.03)),
            spec('sf-grot', SplashFonts.grotesk(size: 112, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.03)),
            Part('sf-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 54))),
          ]),
          const SizedBox(height: 14),
          Part('sf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      // One opacity-and-scale track per specimen: in, hold, out (crossfades).
      Tk show(String part, int delay, bool last) => Tk(
          part,
          last
              ? const [
                  Kf(o: 0, t: Tf(s: .96), off: 0, ease: Ease.out),
                  Kf(o: 1, t: Tf(s: 1), off: .3, ease: Ease.out),
                  Kf(o: 1, t: Tf(s: 1), off: .55, ease: Ease.out),
                  Kf(o: 0, t: Tf(s: .52), off: 1),
                ]
              : const [
                  Kf(o: 0, t: Tf(s: .96), off: 0, ease: Ease.out),
                  Kf(o: 1, t: Tf(s: 1), off: .35, ease: Ease.out),
                  Kf(o: 1, t: Tf(s: 1), off: .65, ease: Ease.exit),
                  Kf(o: 0, t: Tf(s: 1), off: 1),
                ],
          dur: last ? 400 : 260,
          ease: Ease.linear,
          delay: delay);
      return [
        // Each face leaves its swatch in the row above as it shows.
        for (final (i, d) in const [40, 230, 420].indexed) _fadeUp('sf-c$i', d, 240, 6),
        show('sf-serif', 40, false),
        show('sf-sans', 230, false),
        show('sf-grot', 420, true),
        Tk('sf-word', const [Kf(o: 0, t: Tf(s: 1.5), blur: 6), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 340, ease: Ease.out, delay: 560),
        _fadeUp('sf-tag', 660, 260),
      ];
    },
  ),

  // 3 — Kerning Close ----------------------------------------------------------
  SplashDef(
    id: 'dsn-kerning-close',
    cat: 'design',
    sub: 'typeface',
    name: 'Kerning Close',
    line: 'The letters of the name start widely spread with small marks in the gaps, then slide together to tight spacing.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Kernwell', 'tagline': 'Spacing, set by hand', 'mark': 'monogram', 'sale': 'Aa', 'bg': '#eef1f6', 'ink': '#121826', 'accent': '#3550d0', 'homeBg': '#f7f8fb', 'homeInk': '#121826'},
    build: (c) {
      final l = _letters(c), n = l.length;
      final st = SplashFonts.wordSans(c.ink, size: 56);
      Widget letter(int i) {
        final t = Line(l[i], st);
        if (i >= n - 1) return Part('kc-l$i', child: t);
        // The gap mark: left 100 %, margin-left −1, top .14em, height .72em.
        return Part('kc-l$i',
            child: Stack(clipBehavior: Clip.none, children: [
              t,
              Positioned(right: -1, top: .14 * 56, width: 2, height: .72 * 56, child: Part('kc-m$i', child: _box(2, .72 * 56, c.accent, BorderRadius.circular(1)))),
            ]));
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": zoomed down as one piece when it does not fit.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < n; i++) letter(i)])),
          const SizedBox(height: 16),
          Part('kc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length, m = (n - 1) / 2, sp = _step(n, 20, 150);
      const t = 320, d = 520;
      return [
        for (var i = 0; i < n; i++) ...[
          Tk('kc-l$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: jsRound((i - m).abs() * 24)),
          Tk('kc-l$i', [Kf(t: Tf(x: toFixed((i - m) * sp))), const Kf(t: Tf())], dur: d, ease: Ease.out, delay: t),
          // The gap mark rides in the middle of its gap and fades as it closes.
          if (i < n - 1)
            Tk('kc-m$i', [
              Kf(o: 0, t: Tf(x: toFixed(sp / 2), sy: .6), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(x: toFixed(sp / 2), sy: 1), off: .4, ease: Ease.out),
              const Kf(o: 0, t: Tf(x: 0, sy: 1), off: 1),
            ], dur: 560, ease: Ease.linear, delay: 100),
        ],
        _fadeUp('kc-tag', 660, 260),
      ];
    },
  ),

  // 4 — Metric Lines -----------------------------------------------------------
  SplashDef(
    id: 'dsn-metric-lines',
    cat: 'design',
    sub: 'typeface',
    name: 'Metric Lines',
    line: 'Cap-height, x-height and baseline lines draw across one by one, then the name settles exactly onto them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Ascender', 'tagline': 'Fonts measured to the line', 'mark': 'monogram', 'sale': 'Aa', 'bg': '#0f2a2e', 'ink': '#f0f5f2', 'accent': '#6fd6b4', 'homeBg': '#f3f7f5', 'homeInk': '#0f2a2e'},
    build: (c) {
      // Fraunces 600 at line-height 1: cap line ≈ 16 %, x-height ≈ 37 %,
      // baseline ≈ 86 % of the box (the HTML's constants: 16.5, 38, 86 %).
      final faint = cmix(c.ink, .34, transparent);
      Widget line(String part, double top, double h, Color color, double boxH) => Positioned(
          left: -22,
          right: -22,
          top: top * boxH - h / 2,
          height: h,
          child: Part(part, origin: Alignment.centerLeft, child: _box(double.infinity, h, color, BorderRadius.circular(1))));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: LayoutBuilder(
                builder: (_, box) => Stack(clipBehavior: Clip.none, children: [
                  line('ml-cap', .165, 1.5, faint, box.maxHeight),
                  line('ml-x', .38, 1.5, faint, box.maxHeight),
                  line('ml-base', .86, 2.5, c.accent, box.maxHeight),
                ]),
              ),
            ),
            Part('ml-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 60))),
          ]),
          const SizedBox(height: 22),
          Part('ml-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      for (final (i, s) in const ['ml-cap', 'ml-x', 'ml-base'].indexed)
        Tk(s, const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 420, ease: Ease.inOut, delay: i * 90),
      Tk('ml-word', const [Kf(o: 0, t: Tf(y: -14)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 440),
      _fadeUp('ml-tag', 600, 260),
    ],
  ),

  // 5 — Letter Sticker ---------------------------------------------------------
  SplashDef(
    id: 'dsn-letter-sticker',
    cat: 'design',
    sub: 'typeface',
    name: 'Letter Sticker',
    line: 'The name’s first letter pops in as a tilted sticker, then the name slides out from behind it and sets beside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Letterpop', 'tagline': 'Fonts with personality', 'mark': 'monogram', 'sale': 'Aa', 'bg': '#fff4e8', 'ink': '#2a1a12', 'accent': '#6c44d8', 'homeBg': '#fffaf4', 'homeInk': '#2a1a12'},
    build: (c) {
      final t = c.a.brand.trim();
      final first = (t.isEmpty ? 'A' : t.substring(0, 1)).toUpperCase();
      final sticker = Part('ls-st',
          child: SizedBox(
            width: 72,
            height: 72,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _mix(c, _white, 70), width: 3),
                    boxShadow: [cssShadow(0, 8, 18, cmix(c.ink, .22, transparent))],
                  ),
                ),
              ),
              Line(first, SplashFonts.display(size: 46, weight: FontWeight.w700, color: c.bg, height: 1)),
            ]),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // The sticker is z-index 1 over the name: laid out in the row as an
          // empty 72 px slot, painted over it.
          Stack(clipBehavior: Clip.none, children: [
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const SizedBox(width: 72, height: 72),
                const SizedBox(width: 16),
                // .ls-clip: padding 6 4 10 cancelled by its margins, so it
                // lays out at the word's size; its clip box reaches 4 px
                // left / right, 6 up and 10 down of the word. inset(0 100%
                // 0 0) of that box, in the word's own px: right = W + 4
                // (Len(4, 100 %)) → −4.
                Part('ls-clip', child: Part('ls-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 46)))),
              ]),
            ),
            Positioned(left: 5, top: 0, child: sticker),
          ]),
          const SizedBox(height: 18),
          Part('ls-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('ls-st', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 40),
      Tk('ls-st', const [Kf(t: Tf(rot: -26, s: .55)), Kf(t: Tf(rot: -8, s: 1))], spring: Spring.pop, delay: 40),
      // The name slides out from behind the sticker.
      Tk('ls-clip', const [Kf(clip: ClipInset(Len(-6), Len(4, 1), Len(-10), Len(-4))), Kf(clip: ClipInset(Len(-6), Len(-4), Len(-10), Len(-4)))], dur: 460, ease: Ease.out, delay: 360),
      Tk('ls-word', const [Kf(o: 0, t: Tf(x: -28)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 360),
      _fadeUp('ls-tag', 600, 260),
    ],
  ),

  // ===================== INTERIOR DESIGN ======================================

  // 6 — Floor Plan -------------------------------------------------------------
  SplashDef(
    id: 'dsn-floor-plan',
    cat: 'design',
    sub: 'interior',
    name: 'Floor Plan',
    line: 'The walls of a two-room plan draw on in thick lines, then the door swings open along its arc.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Planloft', 'tagline': 'Plan every room first', 'mark': 'arch', 'sale': '42 m²', 'bg': '#f1ede6', 'ink': '#2e2a26', 'accent': '#b5653c', 'homeBg': '#f8f5f0', 'homeInk': '#2e2a26'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 160);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 200,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('fp-floor', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(12, 12, 176, 138, fill: _mix(c, c.accent, 12))]))),
          drawn('fp-wall', SvgShape.path('M62 150H12V12H188V150H112', stroke: c.ink, width: 8, join: StrokeJoin.miter, cap: StrokeCap.square)),
          drawn('fp-part', SvgShape.path('M188 84H136', stroke: c.ink, width: 6, cap: StrokeCap.square, join: StrokeJoin.miter)),
          drawn('fp-arc', SvgShape.path('M62 150A50 50 0 0 1 112 100', stroke: c.accent, width: 2.5, join: StrokeJoin.miter)),
          // The door leaf turns on its hinge at (112, 150).
          Positioned.fill(
              child: Part('fp-door',
                  origin: svgOrigin(const Size(200, 160), vb, 112, 150),
                  child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M112 150H62', stroke: c.accent, width: 5, join: StrokeJoin.miter)]))),
        ]),
      );
      return _col(c, art, pre: 'fp', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) => [
      _fadeIn('fp-floor', 0, 360),
      Moves.draw('fp-wall', 0, 520, Ease.inOut),
      Moves.draw('fp-part', 300, 260, Ease.out),
      _fadeIn('fp-door', 440, 120),
      // The door leaf swings 90° on its hinge; its arc draws with it.
      Tk('fp-door', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 90))], dur: 460, ease: Ease.out, delay: 460),
      Moves.draw('fp-arc', 460, 460, Ease.out),
      ..._nameIn('fp', 580),
    ],
  ),

  // 7 — Room Extrude -----------------------------------------------------------
  SplashDef(
    id: 'dsn-room-extrude',
    cat: 'design',
    sub: 'interior',
    name: 'Room Extrude',
    line: 'A flat square floor plan turns and tilts into an isometric floor, then two walls rise from its back edges into a room.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Isoroom', 'tagline': 'See the room before you build', 'mark': 'arch', 'sale': '3D view', 'bg': '#e6edef', 'ink': '#1d2a30', 'accent': '#3f7385', 'homeBg': '#f3f6f7', 'homeInk': '#1d2a30'},
    build: (c) {
      // Floor: a 120 px square → rotate 45° and squash to tan 30° = an
      // isometric diamond centred on (110, 140): corners at x ± 84.85,
      // y ± 49. Walls are skewed ±30° on those edges.
      const h = 74.0, hw = 84.85, hh = 49.0, cx = 110.0, cy = 140.0;
      Widget wall(String part, double left, double top, double skew, Color fill, Widget? win) => Positioned(
            left: left,
            top: top,
            width: hw,
            height: h,
            // transform-origin 0 100%; skewY only (2D).
            child: Transform(
              alignment: Alignment.bottomLeft,
              transform: Matrix4.skewY(skew * math.pi / 180),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: Part(part, origin: Alignment.bottomCenter, child: ColoredBox(color: fill))),
                ?win,
              ]),
            ),
          );
      final win = Positioned(left: 24, top: 16, width: 36, height: 30, child: Part('re-win', child: _box(36, 30, _mix(c, _white, 55, c.accent), BorderRadius.circular(3))));
      final floor = Container(
        decoration: BoxDecoration(border: Border.all(color: c.ink, width: 4), color: _mix(c, c.accent, 18)),
        // Container puts its child inside the border (the padding box), as CSS.
        child: Stack(children: [Positioned(left: 28, top: 28, child: _box(56, 56, _mix(c, c.accent, 45), BorderRadius.circular(6)))]),
      );
      final art = SizedBox(
        width: 220,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: cx - 60,
            top: cy - 60,
            width: 120,
            height: 120,
            // `scaleY(s) rotate(a)`: scale outside the turn (Tf turns
            // outside its scale), so the one track carries its progress in
            // `v` and the matrix is built here: S(1, 1 → .5774) · R(0 → 45°).
            child: Part.builder('re-floor', builder: (_, v) {
              final p = v.v ?? 0;
              final m = Matrix4.diagonal3Values(1, 1 + (.5774 - 1) * p, 1)..rotateZ(45 * p * math.pi / 180);
              return Transform(alignment: Alignment.center, transform: m, child: floor);
            }),
          ),
          wall('re-wl', cx - hw, cy - h, -30, c.accent, null),
          wall('re-wr', cx, cy - hh - h, 30, _mix(c, c.accent, 68), win),
        ]),
      );
      return _col(c, art, pre: 're', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      _fadeIn('re-floor', 0, 220),
      Tk('re-floor', const [Kf(v: 0), Kf(v: 1)], dur: 480, ease: Ease.inOut, delay: 40),
      for (final (i, s) in const ['re-wl', 're-wr'].indexed) ...[
        Tk(s, const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 420 + i * 80),
        Tk(s, const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 380, ease: Ease.out, delay: 420 + i * 80),
      ],
      // The window opens in the risen wall.
      Tk('re-win', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: 640),
      ..._nameIn('re', 600),
    ],
  ),

  // 8 — Furniture Drop ---------------------------------------------------------
  SplashDef(
    id: 'dsn-furniture-drop',
    cat: 'design',
    sub: 'interior',
    name: 'Furniture Drop',
    line: 'A room outline draws, then a rug, a sofa, a table and a plant drop into the plan one after another.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Arrangely', 'tagline': 'Try the layout first', 'mark': 'arch', 'sale': 'Living room', 'bg': '#f4f0e6', 'ink': '#283126', 'accent': '#5f8a4f', 'homeBg': '#faf8f2', 'homeInk': '#283126'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 166);
      Widget it(int i, double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: Part('fd-it$i', child: child));
      final art = SizedBox(
        width: 220,
        height: 166,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('fd-room',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.rect(3, 3, 214, 160, rx: 10, stroke: c.ink, width: 5)]))),
          // Rug.
          it(0, 44, 58, 132, 80, _box(132, 80, _mix(c, c.accent, 22), BorderRadius.circular(10))),
          // Sofa: the frame, its cushion and the seam between the seats.
          it(
              1,
              52,
              18,
              116,
              36,
              Stack(children: [
                Positioned.fill(child: _box(116, 36, c.accent, BorderRadius.circular(12))),
                Positioned(left: 10, right: 10, top: 10, bottom: 6, child: _box(double.infinity, double.infinity, _mix(c, _white, 22, c.accent), BorderRadius.circular(7))),
                Positioned(left: 57, top: 10, bottom: 6, width: 2, child: ColoredBox(color: c.accent)),
              ])),
          // Table.
          it(2, 90, 80, 40, 40, _disc(40, _mix(c, c.ink, 78))),
          // Plant.
          it(
              3,
              170,
              116,
              34,
              34,
              Stack(children: [
                _disc(34, _mix(c, c.accent, 70, c.ink)),
                Positioned(left: 10, top: 10, child: _disc(14, _mix(c, c.accent, 60))),
              ])),
        ]),
      );
      return _col(c, art, pre: 'fd', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      Moves.draw('fd-room', 0, 420, Ease.inOut),
      for (var i = 0; i < 4; i++) ...[
        Tk('fd-it$i', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 200 + i * 100),
        Tk('fd-it$i', const [Kf(t: Tf(y: -16, s: 1.18)), Kf(t: Tf())], dur: 360, ease: Ease.out, delay: 200 + i * 100),
      ],
      ..._nameIn('fd', 560),
    ],
  ),

  // 9 — Pendant Glow -----------------------------------------------------------
  SplashDef(
    id: 'dsn-pendant-glow',
    cat: 'design',
    sub: 'interior',
    name: 'Pendant Glow',
    line: 'A dim arched room appears; a pendant lamp lowers in and its warm glow spreads until the room is lit.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Glowroom', 'tagline': 'Light your space well', 'mark': 'arch', 'sale': '2700 K', 'bg': '#1a1512', 'ink': '#f6ecdf', 'accent': '#f0b15a', 'homeBg': '#faf6f0', 'homeInk': '#1a1512'},
    build: (c) {
      final room0 = _mix(c, c.ink, 7), floor0 = _mix(c, c.ink, 10), side0 = _mix(c, c.ink, 22), bulb0 = _mix(c, c.ink, 40);
      Widget painted(String part, Color base, double w, double h, [BorderRadius? r]) =>
          Part.builder(part, builder: (_, v) => _box(w, h, v.color ?? base, r));
      final art = Part.builder('pg-room',
          builder: (_, v) => ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(92), topRight: Radius.circular(92), bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10)),
                child: SizedBox(
                  width: 184,
                  height: 196,
                  child: ColoredBox(
                    color: v.color ?? room0,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 0, right: 0, bottom: 0, height: 40, child: painted('pg-floor', floor0, double.infinity, 40)),
                      Positioned(
                        left: -58,
                        top: 6,
                        width: 300,
                        height: 300,
                        child: Part('pg-glow',
                            origin: const Alignment(0, .22 * 2 - 1),
                            child: RadialGlow(premul: true, colors: [cmix(c.accent, .62, transparent), cmix(c.accent, .20, transparent), c.accent.withValues(alpha: 0)], stops: const [0, .55, 1])),
                      ),
                      Positioned(
                          left: 40, bottom: 40, width: 104, height: 30, child: painted('pg-side', side0, 104, 30, const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)))),
                      Positioned(left: 91, top: 0, width: 2, height: 62, child: Part('pg-cord', origin: Alignment.topCenter, child: ColoredBox(color: _mix(c, c.ink, 45)))),
                      Positioned(
                        left: 62,
                        top: 60,
                        width: 60,
                        height: 40,
                        child: Part('pg-lamp',
                            child: Stack(clipBehavior: Clip.none, children: [
                              Positioned.fill(child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 60, 40), shapes: [SvgShape.path('M4 30A26 26 0 0 1 56 30Z', fill: c.accent)])),
                              Positioned(
                                  left: 22,
                                  top: 24,
                                  width: 16,
                                  height: 16,
                                  child: Part.builder('pg-bulb', builder: (_, b) => _disc(16, b.color ?? bulb0))),
                            ])),
                      ),
                    ]),
                  ),
                ),
              ));
      return _col(c, art, pre: 'pg', size: 46, gap: 30);
    },
    intro: (c) {
      final ink = c.ink, accent = c.accent;
      return [
        _fadeIn('pg-room', 0, 300),
        Tk('pg-cord', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: 60),
        Tk('pg-lamp', const [Kf(o: 0, t: Tf(y: -16)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 140),
        // The bulb lights, the glow spreads and the room warms with it.
        Tk('pg-bulb', [Kf(color: _mix(c, ink, 40)), Kf(color: cmix(_white, .7, accent))], dur: 240, ease: Ease.out, delay: 380, oklab: true),
        Tk('pg-glow', const [Kf(o: 0, t: Tf(s: .3)), Kf(o: 1, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 380),
        Tk('pg-room', [Kf(color: _mix(c, ink, 7)), Kf(color: _mix(c, accent, 24))], dur: 560, ease: Ease.out, delay: 380, oklab: true),
        Tk('pg-floor', [Kf(color: _mix(c, ink, 10)), Kf(color: _mix(c, accent, 30))], dur: 560, ease: Ease.out, delay: 400, oklab: true),
        // The sideboard turns to a silhouette against the light.
        Tk('pg-side', [Kf(color: _mix(c, ink, 22)), Kf(color: _mix(c, ink, 4))], dur: 560, ease: Ease.out, delay: 400, oklab: true),
        ..._nameIn('pg', 600),
      ];
    },
  ),

  // 10 — Paint Wall ------------------------------------------------------------
  SplashDef(
    id: 'dsn-paint-wall',
    cat: 'design',
    sub: 'interior',
    name: 'Paint Wall',
    line: 'A paint roller rolls across a bare wall from left to right, leaving it in the brand colour, then lifts away.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Coatwell', 'tagline': 'Pick the colour, see the wall', 'mark': 'arch', 'sale': 'Sage green', 'bg': '#f7f4ef', 'ink': '#1e2433', 'accent': '#2f7a6a', 'homeBg': '#fbfaf7', 'homeInk': '#1e2433'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, width: 220, height: 150, child: Part('pw-wall', child: _box(220, 150, _mix(c, c.ink, 9), BorderRadius.circular(6)))),
          Positioned(left: 0, top: 0, width: 220, height: 150, child: Part('pw-paint', child: _box(220, 150, c.accent, BorderRadius.circular(6)))),
          Positioned(left: -10, right: -10, top: 158, height: 4, child: Part('pw-skirt', child: _box(double.infinity, 4, _mix(c, c.ink, 30), BorderRadius.circular(2)))),
          Positioned(
            left: -13,
            top: -14,
            width: 60,
            height: 200,
            child: Part('pw-roller',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 60, 200), shapes: [
                  // SVG's own default cap (butt); the join is round.
                  SvgShape.path('M13 4H44V96', stroke: _mix(c, c.ink, 70), width: 4, cap: StrokeCap.butt),
                  SvgShape.rect(0, 12, 26, 154, rx: 10, fill: _mix(c, c.accent, 82, c.ink)),
                  SvgShape.rect(5, 16, 6, 146, rx: 3, fill: _mix(c, _white, 26, c.accent)),
                  SvgShape.rect(38, 96, 12, 62, rx: 6, fill: c.ink),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'pw', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('pw-wall', 0, 240),
      _fadeIn('pw-skirt', 40, 240),
      // Roller in, one even pass, then away (one opacity track).
      Tk('pw-roller', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .82, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 760, ease: Ease.linear, delay: 60),
      Tk('pw-roller', const [
        Kf(t: Tf(x: 0, y: -8), off: 0, ease: Ease.out),
        Kf(t: Tf(x: 0, y: 0), off: .18, ease: Ease.inOut),
        Kf(t: Tf(x: 220, y: 0), off: .82, ease: Ease.out),
        Kf(t: Tf(x: 238, y: -14), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 60),
      Tk('pw-paint', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 6)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 6))], dur: 486, ease: Ease.inOut, delay: 197),
      ..._nameIn('pw', 600),
    ],
  ),
];
